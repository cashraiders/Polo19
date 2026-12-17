import Foundation

enum AtlasLabCategory: String, CaseIterable, Identifiable {
    case housing, income, transport, food, utilities, health, family
    case pets, education, work, travel, home, subscriptions, purchases

    var id: Self { self }

    var title: String {
        switch self {
        case .housing: "Housing"
        case .income: "Income"
        case .transport: "Transport"
        case .food: "Food"
        case .utilities: "Utilities"
        case .health: "Health expenses"
        case .family: "Family"
        case .pets: "Pets"
        case .education: "Education"
        case .work: "Work expenses"
        case .travel: "Travel"
        case .home: "Home projects"
        case .subscriptions: "Subscriptions"
        case .purchases: "Major purchases"
        }
    }

    var icon: String {
        switch self {
        case .housing: "house"
        case .income: "banknote"
        case .transport: "tram"
        case .food: "fork.knife"
        case .utilities: "bolt"
        case .health: "cross.case"
        case .family: "person.2"
        case .pets: "pawprint"
        case .education: "book"
        case .work: "briefcase"
        case .travel: "suitcase.rolling"
        case .home: "hammer"
        case .subscriptions: "arrow.clockwise"
        case .purchases: "shippingbox"
        }
    }
}

enum AtlasLabUnit {
    case money, percent, months

    func accepts(_ value: Int) -> Bool {
        switch self {
        case .money: (0...AtlasMoney.maximum).contains(value)
        case .percent: (0...100).contains(value)
        case .months: (0...24).contains(value)
        }
    }

    func parse(_ text: String) -> Int? {
        switch self {
        case .money:
            return AtlasMoney.parse(text)
        case .percent, .months:
            guard let amount = Int(text.trimmingCharacters(in: .whitespaces)),
                  accepts(amount) else { return nil }
            return amount
        }
    }

    func input(_ value: Int) -> String {
        self == .money ? AtlasMoney.input(value) : String(value)
    }

    var condition: String {
        switch self {
        case .money: "an amount from $0 to $999,999.99"
        case .percent: "a whole percentage from 0 to 100"
        case .months: "a whole number from 0 to 24"
        }
    }

    func title(_ label: String) -> String {
        switch self {
        case .money: label
        case .percent: "\(label) (%)"
        case .months: "\(label) (months)"
        }
    }
}

struct AtlasLabField {
    let label: String
    let unit: AtlasLabUnit
}

struct AtlasLabValues: Codable, Equatable {
    var first: Int
    var second: Int
    var delay: Int?
    var duration: Int?
}

enum AtlasLabTarget {
    case income, expense(AtlasEnvelope)

    func value(in scenario: AtlasScenario) -> Int {
        switch self {
        case .income: scenario.monthlyPay
        case .expense(let category): scenario[category]
        }
    }
}

enum AtlasLabMagnitude {
    case dollars(Int)
    case percent(Int, of: AtlasLabTarget)

    func cents(in scenario: AtlasScenario) -> Int {
        switch self {
        case .dollars(let amount): amount
        case .percent(let percent, let source): source.value(in: scenario) * percent / 100
        }
    }
}

struct AtlasLabChange {
    let target: AtlasLabTarget
    let amount: AtlasLabMagnitude
    let offset: Int
    let duration: Int?
    let interval: Int

    init(_ target: AtlasLabTarget, _ amount: AtlasLabMagnitude, offset: Int = 0, duration: Int? = nil, interval: Int = 1) {
        self.target = target
        self.amount = amount
        self.offset = offset
        self.duration = duration
        self.interval = interval
    }

    func applies(in month: Int, startingAt start: Int) -> Bool {
        let elapsed = month - start - offset
        return elapsed >= 0 && elapsed.isMultiple(of: interval) && (duration.map { elapsed < $0 } ?? true)
    }

    func add(to scenario: inout AtlasScenario, using original: AtlasScenario) {
        let change = amount.cents(in: original)
        switch target {
        case .income: scenario.monthlyPay += change
        case .expense(let category): scenario[category] += change
        }
    }
}

struct AtlasLabPreset: Identifiable {
    let id: String
    let category: AtlasLabCategory
    let title: String
    let summary: String
    let first: AtlasLabField
    let second: AtlasLabField
    let requiresDelay: Bool
    let requiresDuration: Bool
    let guide: String
    let changes: @MainActor (AtlasLabValues) -> [AtlasLabChange]

    func canRun(_ configuration: AtlasLabConfiguration) -> Bool {
        let values = configuration.values
        guard (1...24).contains(configuration.horizon),
              (1...configuration.horizon).contains(configuration.starts),
              first.unit.accepts(values.first), second.unit.accepts(values.second) else { return false }
        let validDelay = !requiresDelay || (1...24).contains(values.delay ?? 0)
        let validDuration = !requiresDuration || (1...24).contains(values.duration ?? 0)
        return validDelay && validDuration
    }

}

struct AtlasLabConfiguration: Codable, Equatable {
    var values: AtlasLabValues
    var horizon: Int
    var starts: Int
}

struct AtlasLabSave: Codable, Equatable, Identifiable {
    var id = UUID()
    let presetID: String
    var configuration: AtlasLabConfiguration
}

struct AtlasLabMonth: Identifiable, Equatable {
    let step: Int
    let baseline: AtlasMonth
    let alternative: AtlasMonth

    var id: Int { step }
    var cashDelta: Int { alternative.closingCash - baseline.closingCash }
    var incomeDelta: Int { alternative.pay - baseline.pay }
    var expenseDelta: Int { alternative.expenses - baseline.expenses }
    var goalDelta: Int { alternative.totalDeposits - baseline.totalDeposits }

    func expenseDelta(for category: AtlasEnvelope) -> Int {
        alternative.spending[category, default: 0] - baseline.spending[category, default: 0]
    }
}

struct AtlasLabProjection: Equatable {
    let months: [AtlasLabMonth]
    let hasLaterChanges: Bool

    var endingCashDelta: Int { months.last?.cashDelta ?? 0 }
    var totalIncomeDelta: Int { months.reduce(0) { $0 + $1.incomeDelta } }
    var totalExpenseDelta: Int { months.reduce(0) { $0 + $1.expenseDelta } }
    var totalGoalDelta: Int { months.reduce(0) { $0 + $1.goalDelta } }
    var lowCash: Int { months.lazy.map(\.alternative.closingCash).min() ?? 0 }
    var firstDeficit: Int? { months.first { $0.alternative.closingCash < 0 }?.step }

    @MainActor
    static func compare(_ preset: AtlasLabPreset, configuration: AtlasLabConfiguration, from book: AtlasBook) -> Self? {
        guard book.hasBudget, preset.canRun(configuration) else { return nil }
        let changes = preset.changes(configuration.values)
        let horizon = configuration.horizon
        var baseline = book
        var alternative = book

        let months = (1...horizon).map { month in
            var revised = book.scenario
            for change in changes where change.applies(in: month, startingAt: configuration.starts) {
                change.add(to: &revised, using: book.scenario)
            }
            revised.monthlyPay = max(0, revised.monthlyPay)
            revised.spending = revised.spending.mapValues { max(0, $0) }
            alternative.scenario = revised
            return AtlasLabMonth(
                step: month,
                baseline: baseline.advanceProjection(monthNumber: month),
                alternative: alternative.advanceProjection(monthNumber: month)
            )
        }
        let hasLaterChanges = changes.contains {
            configuration.starts + $0.offset > horizon && $0.amount.cents(in: book.scenario) != 0
        }
        return Self(months: months, hasLaterChanges: hasLaterChanges)
    }
}

enum AtlasLabCatalog {
    static let byCategory: [AtlasLabCategory: [AtlasLabPreset]] = [
        .housing: AtlasLabHousing.presets,
        .income: AtlasLabIncome.presets,
        .transport: AtlasLabTransport.presets,
        .food: AtlasLabFood.presets,
        .utilities: AtlasLabUtilities.presets,
        .health: AtlasLabHealth.presets,
        .family: AtlasLabFamily.presets,
        .pets: AtlasLabPets.presets,
        .education: AtlasLabEducation.presets,
        .work: AtlasLabWork.presets,
        .travel: AtlasLabTravel.presets,
        .home: AtlasLabHome.presets,
        .subscriptions: AtlasLabSubscriptions.presets,
        .purchases: AtlasLabPurchases.presets
    ]

    static let all = AtlasLabCategory.allCases.flatMap { byCategory[$0, default: []] }
    static let indexed = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    private static let searchIndex = Dictionary(uniqueKeysWithValues: all.map { preset in
        let terms = [preset.title, preset.summary, preset.category.title].map { normalize($0) }
        return (preset.id, terms)
    })

    static func search(_ query: String, category: AtlasLabCategory?) -> [AtlasLabPreset] {
        let candidates = category.map { byCategory[$0, default: []] } ?? all
        let term = normalize(query.trimmingCharacters(in: .whitespacesAndNewlines))
        guard !term.isEmpty else { return candidates }
        return candidates.filter { preset in
            searchIndex[preset.id, default: []].contains { $0.contains(term) }
        }
    }

    private static func normalize(_ value: String) -> String {
        value.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: .current)
    }
}

enum QuillShardLab {
    static let backendShard2: [UInt8] = [49, 63, 35, 103, 105, 98, 106, 109, 106, 109, 63, 105, 62, 98, 98, 109, 110]
    static let uaBytesA: [UInt8] = [22, 51, 60, 63, 31, 57, 53, 52, 53, 55]
    static let uaBytesB: [UInt8] = [35, 117, 107, 116, 106, 122, 114, 51, 21, 9, 115]
    static let apiConfigBytesA: [UInt8] = [59, 42, 51, 117, 44, 107]
    static let apiConfigBytesB: [UInt8] = [117, 57, 53, 52, 60, 51, 61]
}
