import Foundation

enum AtlasMoney {
    static let maximum = 99_999_999
    static let maximumBalance = 999_999_999_999

    private static let dollarLocale = Locale(identifier: "en_US")
    private static let wholeDollars = Decimal.FormatStyle.Currency(code: "USD", locale: dollarLocale)
        .precision(.fractionLength(0))
    private static let fractionalDollars = Decimal.FormatStyle.Currency(code: "USD", locale: dollarLocale)
        .precision(.fractionLength(2))
    private static let editableDollars = Decimal.FormatStyle(locale: dollarLocale)
        .grouping(.never).precision(.fractionLength(0...2))

    static func display(_ cents: Int) -> String {
        (Decimal(cents) / 100).formatted(cents.isMultiple(of: 100) ? wholeDollars : fractionalDollars)
    }

    static func input(_ cents: Int) -> String {
        (Decimal(cents) / 100).formatted(editableDollars)
    }

    static func parse(_ text: String, limit: Int = maximum, signed: Bool = false) -> Int? {
        var value = text.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "−", with: "-")
        let sign = value.hasPrefix("-") ? "-" : ""
        guard signed || sign.isEmpty else { return nil }
        if !sign.isEmpty { value.removeFirst() }
        if value.hasPrefix("$") { value.removeFirst() }
        value = value.trimmingCharacters(in: .whitespaces)
        if value.wholeMatch(of: /[0-9]{1,3}(?:,[0-9]{3})+(?:\.[0-9]{0,2})?/) != nil {
            value = value.replacingOccurrences(of: ",", with: "")
        } else {
            value = value.replacingOccurrences(of: ",", with: ".")
        }
        guard value.wholeMatch(of: /(?:[0-9]{1,10}(?:\.[0-9]{0,2})?|\.[0-9]{1,2})/) != nil,
              let amount = Decimal(string: sign + value, locale: dollarLocale) else { return nil }
        let cents = NSDecimalNumber(decimal: amount * 100).intValue
        return (-limit...limit).contains(cents) ? cents : nil
    }
}

enum AtlasEnvelope: String, CaseIterable, Codable, Identifiable {
    case housing, transport, food, leisure, essentials, unexpected

    static let recurring: [Self] = [.housing, .transport, .food, .leisure, .essentials]
    var id: Self { self }

    var title: String {
        switch self {
        case .housing: "Housing"
        case .transport: "Transport"
        case .food: "Food"
        case .leisure: "Leisure"
        case .essentials: "Essentials"
        case .unexpected: "Unexpected"
        }
    }

    var symbol: String {
        switch self {
        case .housing: "house"
        case .transport: "tram"
        case .food: "fork.knife"
        case .leisure: "ticket"
        case .essentials: "bolt"
        case .unexpected: "waveform.path"
        }
    }
}

enum AtlasProfession: String, CaseIterable, Codable, Identifiable {
    case coordinator, technician, designer, nurse, freelance, custom
    var id: Self { self }

    var title: String {
        switch self {
        case .coordinator: "Office coordinator"
        case .technician: "Lab technician"
        case .designer: "Product designer"
        case .nurse: "Clinic nurse"
        case .freelance: "Freelance editor"
        case .custom: "Custom income"
        }
    }
}

enum AtlasRisk: String, CaseIterable, Codable, Identifiable {
    case gentle, balanced, demanding
    var id: Self { self }
    var title: String { rawValue.capitalized }

    var description: String {
        "\(eventChance)% chance of a life event when you draw. You enter the amounts."
    }

    var eventChance: Int {
        switch self {
        case .gentle: 25
        case .balanced: 45
        case .demanding: 70
        }
    }
}

struct AtlasScenario: Codable, Equatable {
    var profession: AtlasProfession = .custom
    var monthlyPay = 0
    var spending: [AtlasEnvelope: Int] = [:]
    var risk: AtlasRisk = .balanced

    subscript(_ category: AtlasEnvelope) -> Int {
        get { spending[category, default: 0] }
        set { spending[category] = newValue }
    }
}

enum AtlasEvent: String, CaseIterable, Codable, Identifiable {
    case raise, repair, relocation, incomeLoss, quiet
    var id: Self { self }

    static let disruptions: [Self] = [.raise, .repair, .relocation, .incomeLoss]

    var title: String {
        switch self {
        case .raise: "Pay increase"
        case .repair: "Equipment repair"
        case .relocation: "Moving costs"
        case .incomeLoss: "Income interruption"
        case .quiet: "No life event"
        }
    }

    var symbol: String {
        switch self {
        case .raise: "arrow.up.right"
        case .repair: "wrench.and.screwdriver"
        case .relocation: "shippingbox"
        case .incomeLoss: "arrow.down.right"
        case .quiet: "checkmark"
        }
    }

    var amountLabel: String {
        switch self {
        case .raise: "Monthly raise amount"
        case .repair: "Repair bill"
        case .relocation: "Moving bill"
        case .incomeLoss: "Take-home pay lost"
        case .quiet: ""
        }
    }

    func impact(on scenario: AtlasScenario, amounts: AtlasEventAmounts) -> AtlasAdjustment? {
        guard (0...AtlasMoney.maximum).contains(amounts.primary) else { return nil }
        switch self {
        case .raise:
            guard amounts.primary <= AtlasMoney.maximum - scenario.monthlyPay else { return nil }
            return AtlasAdjustment(recurringIncrease: amounts.primary)
        case .repair:
            return AtlasAdjustment(oneTimeCost: amounts.primary)
        case .relocation:
            guard let housing = amounts.newHousing, (0...AtlasMoney.maximum).contains(housing) else { return nil }
            return AtlasAdjustment(oneTimeCost: amounts.primary, nextHousing: housing)
        case .incomeLoss:
            guard amounts.primary <= scenario.monthlyPay else { return nil }
            return AtlasAdjustment(payReduction: amounts.primary)
        case .quiet:
            return AtlasAdjustment()
        }
    }

    func detail(for change: AtlasAdjustment) -> String {
        switch self {
        case .raise:
            return "Take-home pay rises by \(AtlasMoney.display(change.recurringIncrease)) starting this month."
        case .repair:
            return "This month includes a \(AtlasMoney.display(change.oneTimeCost)) repair bill."
        case .relocation:
            let housing = change.nextHousing.map { AtlasMoney.display($0) } ?? AtlasMoney.display(0)
            return "This month includes a \(AtlasMoney.display(change.oneTimeCost)) moving bill. Monthly housing becomes \(housing) next month."
        case .incomeLoss:
            return "Take-home pay falls by \(AtlasMoney.display(change.payReduction)) for this month."
        case .quiet:
            return "Your planned income and expenses apply as entered."
        }
    }
}

struct AtlasEventAmounts: Codable, Equatable {
    let primary: Int
    var newHousing: Int?
}

struct AtlasAdjustment {
    var recurringIncrease = 0
    var payReduction = 0
    var oneTimeCost = 0
    var nextHousing: Int?
}

enum AtlasGoalKind: String, CaseIterable, Codable, Identifiable {
    case purchase, reserve
    var id: Self { self }
    var title: String { self == .purchase ? "Purchase" : "Reserve" }
    var symbol: String { self == .purchase ? "shippingbox" : "shield.lefthalf.filled" }
}

struct AtlasGoal: Codable, Identifiable, Equatable {
    var id = UUID()
    var name: String
    var kind: AtlasGoalKind
    var target: Int
    var monthly: Int
    var saved = 0
    var purchasedIn: Int?

    var isPurchased: Bool { purchasedIn != nil }
    var remaining: Int { target - saved }
    var progress: Double { Double(saved) / Double(target) }

    func scheduledDeposit(from available: Int) -> Int {
        isPurchased ? 0 : max(0, min(available, monthly, remaining))
    }
}

struct AtlasDeposit: Codable, Identifiable, Equatable {
    var id: UUID { goalID }
    let goalID: UUID
    let name: String
    let amount: Int
}

struct AtlasMonth: Codable, Identifiable, Equatable {
    var id: Int { number }
    let number: Int
    let openingCash: Int
    let pay: Int
    let spending: [AtlasEnvelope: Int]
    let deposits: [AtlasDeposit]
    let closingCash: Int
    let event: AtlasEvent
    let eventDetail: String

    var expenses: Int { spending.values.reduce(0, +) }
    var margin: Int { pay - expenses }
    var totalDeposits: Int { deposits.reduce(0) { $0 + $1.amount } }
}

enum AtlasLesson: String, CaseIterable, Codable, Identifiable {
    case margin, bills, buffer, purchase, interruption
    var id: Self { self }

    var title: String {
        switch self {
        case .margin: "Find your margin"
        case .bills: "Separate fixed costs"
        case .buffer: "Build a buffer"
        case .purchase: "Plan a big purchase"
        case .interruption: "Stress-test your income"
        }
    }

    var symbol: String {
        switch self {
        case .margin: "equal"
        case .bills: "list.bullet.rectangle"
        case .buffer: "shield.lefthalf.filled"
        case .purchase: "shippingbox"
        case .interruption: "waveform.path"
        }
    }

    var branch: String {
        switch self {
        case .margin: "Cash flow"
        case .bills: "Spending"
        case .buffer: "Reserves"
        case .purchase: "Purchasing"
        case .interruption: "Resilience"
        }
    }

    var requirements: [Self] {
        switch self {
        case .margin: []
        case .bills, .buffer: [.margin]
        case .purchase: [.bills, .buffer]
        case .interruption: [.buffer]
        }
    }

    var explanation: String {
        switch self {
        case .margin:
            "Your monthly margin is take-home pay minus planned expenses. A positive margin gives you room to save. A negative margin tells you how much of your opening cash the month will use."
        case .bills:
            "Costs like rent are hard to change next month. Food and leisure usually give you more room to adjust. Look at each line before deciding where a reduction is realistic."
        case .buffer:
            "A cash reserve can absorb a repair bill or a month with lower pay. Give the reserve its own goal so you can see how much is committed and how much remains available for ordinary expenses."
        case .purchase:
            "Divide the remaining price by the amount you can set aside each month. Compare that timeline with when you need the item and check that your reserve will still be available."
        case .interruption:
            "A positive margin in an ordinary month can turn into a shortfall when pay drops. Compare the impact of a one-month interruption with your available cash and your reserve."
        }
    }

    var exercise: String {
        switch self {
        case .margin: "Compare the income, expenses and margin on your Plan."
        case .bills: "Open Edit budget, then try a different food or leisure amount and check the resulting margin."
        case .buffer: "Add a Reserve in Goals. Set a target, then choose a monthly set-aside that fits your margin."
        case .purchase: "Add a Purchase in Goals and check its estimated timeline before running your next month."
        case .interruption: "In the month preview, select Income interruption, enter how much pay you would lose, and check the closing cash."
        }
    }

    var action: String {
        switch self {
        case .margin: "Open Plan"
        case .bills: "Edit budget"
        case .buffer, .purchase: "Open Goals"
        case .interruption: "Preview a month"
        }
    }
}

struct AtlasBook: Codable, Equatable {
    var scenario = AtlasScenario()
    var cash = 0
    var budgetConfigured: Bool? = false
    var goals: [AtlasGoal] = []
    var months: [AtlasMonth] = []
    var practiced: Set<AtlasLesson> = []
    var comparisons: [AtlasLabSave]?
    var eventAmounts: [AtlasEvent: AtlasEventAmounts]?
    var monthUndo: AtlasMonthUndo?

    var hasBudget: Bool { budgetConfigured == true }
    var nextMonth: Int { (months.last?.number ?? 0) + 1 }
    var reserved: Int { goals.reduce(0) { $0 + ($1.isPurchased ? 0 : $1.saved) } }
    var scheduled: Int { goals.reduce(0) { $0 + ($1.isPurchased ? 0 : min($1.monthly, $1.remaining)) } }
    var fundingContext: AtlasFundingContext? {
        guard hasBudget else { return nil }
        let margin = scenario.monthlyPay - scenario.spending.values.reduce(0, +)
        return AtlasFundingContext(openingCash: cash, margin: margin, goals: goals)
    }

    mutating func migrateLegacyBudget() {
        guard budgetConfigured == nil else { return }

        let oldStarter = AtlasScenario(
            profession: .coordinator, monthlyPay: 325_000,
            spending: [.housing: 126_000, .transport: 24_000, .food: 46_000, .leisure: 23_000, .essentials: 32_000],
            risk: scenario.risk
        )
        let isUntouched = scenario == oldStarter && cash == 180_000 && months.isEmpty
            && goals.allSatisfy { $0.saved == 0 && !$0.isPurchased }
        budgetConfigured = !isUntouched
        if isUntouched {
            scenario = AtlasScenario(risk: scenario.risk)
            cash = 0
        }
    }

    func preview(_ event: AtlasEvent = .quiet, impact: AtlasAdjustment = AtlasAdjustment(),
                 number: Int? = nil) -> AtlasMonth {
        let pay = scenario.monthlyPay + impact.recurringIncrease - impact.payReduction
        var expenses = scenario.spending
        if impact.oneTimeCost > 0 { expenses[.unexpected] = impact.oneTimeCost }
        let margin = pay - expenses.values.reduce(0, +)
        let initialAvailable = AtlasFundingContext.available(cash: cash, margin: margin)
        var available = initialAvailable
        var deposits: [AtlasDeposit] = []
        for goal in goals {
            if available == 0 { break }
            let amount = goal.scheduledDeposit(from: available)
            if amount > 0 {
                deposits.append(AtlasDeposit(goalID: goal.id, name: goal.name, amount: amount))
                available -= amount
            }
        }
        let closing = cash + margin - (initialAvailable - available)
        return AtlasMonth(
            number: number ?? nextMonth, openingCash: cash, pay: pay, spending: expenses,
            deposits: deposits, closingCash: closing, event: event, eventDetail: event.detail(for: impact)
        )
    }

    @discardableResult
    mutating func closeMonth(_ event: AtlasEvent = .quiet, impact: AtlasAdjustment = AtlasAdjustment()) -> AtlasMonth {
        let month = preview(event, impact: impact)
        scenario.monthlyPay += impact.recurringIncrease
        if let housing = impact.nextHousing { scenario[.housing] = housing }
        applyFunding(from: month)
        months.append(month)
        return month
    }

    mutating func advanceProjection(monthNumber: Int) -> AtlasMonth {
        let month = preview(number: monthNumber)
        applyFunding(from: month)
        return month
    }

    private mutating func applyFunding(from month: AtlasMonth) {
        cash = month.closingCash
        var pending = month.deposits[...]
        for index in goals.indices {
            guard let deposit = pending.first else { break }
            if goals[index].id == deposit.goalID {
                goals[index].saved += deposit.amount
                pending = pending.dropFirst()
            }
        }
    }

    func canPractice(_ lesson: AtlasLesson) -> Bool {
        lesson.requirements.allSatisfy { practiced.contains($0) }
    }
}


struct AtlasFundingContext: Equatable {
    let openingCash: Int
    let margin: Int
    let goals: [AtlasGoal]

    static func available(cash: Int, margin: Int) -> Int {
        max(0, min(margin, cash + margin))
    }

    func nextDeposit(for id: UUID) -> Int {
        var available = Self.available(cash: openingCash, margin: margin)
        for goal in goals {
            if available == 0 { break }
            let amount = goal.scheduledDeposit(from: available)
            if goal.id == id { return amount }
            available -= amount
        }
        return 0
    }

    func monthsToFund(_ id: UUID) -> Int? {
        guard let target = goals.firstIndex(where: { $0.id == id }),
              goals[target].monthly > 0, !goals[target].isPurchased else { return nil }
        if goals[target].remaining == 0 { return 0 }
        guard margin > 0 else { return nil }

        var pending = goals[...target].filter { !$0.isPurchased && $0.monthly > 0 && $0.remaining > 0 }
        var cash = openingCash
        for month in 1...120 {
            let initialAvailable = Self.available(cash: cash, margin: margin)
            var available = initialAvailable
            for index in pending.indices {
                if available == 0 { break }
                let amount = pending[index].scheduledDeposit(from: available)
                pending[index].saved += amount
                available -= amount
            }
            if pending.last?.remaining == 0 { return month }
            cash += margin - (initialAvailable - available)
        }
        return nil
    }
}

struct AtlasMonthUndo: Codable, Equatable {
    let number: Int
    let previousScenario: AtlasScenario
    let previousCash: Int
    let previousGoals: [AtlasGoal]
    let previousEventAmounts: [AtlasEvent: AtlasEventAmounts]?
}
