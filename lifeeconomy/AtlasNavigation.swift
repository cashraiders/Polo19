import Observation
import SwiftUI

enum AtlasTab: Hashable {
    case plan, goals, insights, skills, settings
}

enum AtlasRoute: Hashable, Identifiable {
    case budget, monthPreview, month(Int), goal(UUID), goalEditor(UUID?, kind: AtlasGoalKind = .purchase), lesson(AtlasLesson)
    case about, privacy, help, tour, cloud
    case lab, labSaved, labPreset(String), labComparison(UUID)

    var id: Self { self }
}

@Observable
final class AtlasCoordinator {
    enum LaunchStage { case tour, workspace }

    var stage: LaunchStage = .tour
    var tab: AtlasTab = .plan
    var sheet: AtlasRoute?
    var path: [AtlasRoute] = []

    func present(_ route: AtlasRoute) {
        path = []
        sheet = route
    }

    func push(_ route: AtlasRoute) {
        path.append(route)
    }

    func dismiss() {
        sheet = nil
    }

    func open(_ tab: AtlasTab) {
        dismiss()
        self.tab = tab
    }
}

@Observable
final class AtlasWorkspace {
    private enum StorageKey {
        static let book = "marginAtlas.ledger.v1"
        static let tour = "marginAtlas.tourSeen.v1"
    }

    private let defaults: UserDefaults
    private(set) var book: AtlasBook
    private(set) var hasSeenTour: Bool
    var saveError = false
    var cloud = AtlasSyncState()
    @ObservationIgnored var syncTimer: Task<Void, Never>?
    @ObservationIgnored var syncRetry = 0
    @ObservationIgnored var syncActive = false
    @ObservationIgnored var editingPlan = false
    @ObservationIgnored var deferredRefresh = false
    @ObservationIgnored private(set) var localSnapshot = Data()

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        hasSeenTour = defaults.bool(forKey: StorageKey.tour)
        let stored = defaults.dictionary(forKey: StorageKey.book)
        if let data = stored?["plan"] as? Data ?? defaults.data(forKey: StorageKey.book),
           var saved = try? JSONDecoder().decode(AtlasBook.self, from: data) {
            let migratesBudget = saved.budgetConfigured == nil
            saved.migrateLegacyBudget()
            book = saved
            localSnapshot = data
            if let metadata = stored?["sync"] as? Data {
                cloud.link = try? JSONDecoder().decode(AtlasSyncLink.self, from: metadata)
            } else if migratesBudget, let migrated = try? JSONEncoder().encode(saved) {
                localSnapshot = migrated
                defaults.set(migrated, forKey: StorageKey.book)
            }
        } else {
            book = AtlasBook()
            localSnapshot = (try? JSONEncoder().encode(AtlasBook())) ?? Data()
        }
    }

    func finishTour() {
        defaults.set(true, forKey: StorageKey.tour)
        hasSeenTour = true
    }

    func reviseScenario(_ scenario: AtlasScenario, availableCash: Int) -> Bool {
        commit { draft in
            draft.scenario = scenario
            draft.cash = availableCash
            draft.budgetConfigured = true
        }
    }

    func drawEvent() -> AtlasEvent {
        guard Int.random(in: 1...100) <= book.scenario.risk.eventChance else { return .quiet }
        return AtlasEvent.disruptions.randomElement() ?? .quiet
    }

    func recordMonth(_ event: AtlasEvent, amounts: AtlasEventAmounts, expectedNumber: Int) -> AtlasMonth? {
        guard book.hasBudget, book.nextMonth == expectedNumber,
              let impact = event.impact(on: book.scenario, amounts: amounts) else { return nil }
        var draft = book
        draft.monthUndo = AtlasMonthUndo(
            number: expectedNumber, previousScenario: draft.scenario,
            previousCash: draft.cash, previousGoals: draft.goals,
            previousEventAmounts: draft.eventAmounts
        )
        let month = draft.closeMonth(event, impact: impact)
        if event != .quiet {
            var entries = draft.eventAmounts ?? [:]
            entries[event] = amounts
            draft.eventAmounts = entries
        }
        return persist(draft) ? month : nil
    }

    func undoMonth(_ number: Int) -> Bool {
        guard let undo = book.monthUndo, undo.number == number, book.months.last?.number == number else { return false }
        var draft = book
        draft.months.removeLast()
        draft.scenario = undo.previousScenario
        draft.cash = undo.previousCash
        draft.goals = undo.previousGoals
        draft.eventAmounts = undo.previousEventAmounts
        draft.monthUndo = nil
        return persist(draft)
    }

    func addOrEditGoal(id: UUID?, name: String, kind: AtlasGoalKind, target: Int, monthly: Int) {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty, cleanName.count <= 44, (1...AtlasMoney.maximum).contains(target),
              (0...target).contains(monthly) else { return }
        if let id {
            guard let index = book.goals.firstIndex(where: { $0.id == id }),
                  !book.goals[index].isPurchased, target >= book.goals[index].saved else { return }
            commit { draft in
                draft.goals[index].name = cleanName
                draft.goals[index].kind = kind
                draft.goals[index].target = target
                draft.goals[index].monthly = monthly
            }
        } else {
            commit { $0.goals.append(AtlasGoal(name: cleanName, kind: kind, target: target, monthly: monthly)) }
        }
    }

    func transfer(amount: Int, goalID: UUID, toGoal: Bool) {
        guard let index = book.goals.firstIndex(where: { $0.id == goalID }),
              !book.goals[index].isPurchased, amount > 0 else { return }
        let goal = book.goals[index]
        let limit = toGoal ? min(book.cash, goal.remaining) : goal.saved
        guard amount <= limit else { return }
        let signed = toGoal ? amount : -amount
        commit { draft in
            draft.cash -= signed
            draft.goals[index].saved += signed
        }
    }

    func purchaseGoal(_ id: UUID) {
        guard let index = book.goals.firstIndex(where: { $0.id == id }) else { return }
        let goal = book.goals[index]
        guard !goal.isPurchased, goal.kind == .purchase, goal.remaining == 0 else { return }
        commit { $0.goals[index].purchasedIn = $0.nextMonth }
    }

    func deleteGoal(_ id: UUID) {
        guard let index = book.goals.firstIndex(where: { $0.id == id }) else { return }
        commit { draft in
            let removed = draft.goals.remove(at: index)
            if !removed.isPurchased { draft.cash += removed.saved }
        }
    }

    func markPracticed(_ lesson: AtlasLesson) {
        guard book.canPractice(lesson) else { return }
        commit { $0.practiced.insert(lesson) }
    }

    @discardableResult
    func saveComparison(presetID: String, configuration: AtlasLabConfiguration, id: UUID) -> Bool {
        guard book.hasBudget, let preset = AtlasLabCatalog.indexed[presetID], preset.canRun(configuration) else {
            return false
        }
        var draft = book
        var comparisons = draft.comparisons ?? []
        if let index = comparisons.firstIndex(where: { $0.id == id }) {
            comparisons[index].configuration = configuration
        } else {
            comparisons.insert(AtlasLabSave(id: id, presetID: presetID, configuration: configuration), at: 0)
        }
        draft.comparisons = comparisons
        return persist(draft)
    }

    func deleteComparison(_ id: UUID) {
        commit { $0.comparisons?.removeAll { $0.id == id } }
    }

    func resetPlan() {
        _ = persist(AtlasBook())
    }

    func loadSampleData() {
        finishTour()
        _ = persist(AtlasSampleData.makeBook())
    }

    @discardableResult
    private func commit(_ change: (inout AtlasBook) -> Void) -> Bool {
        var draft = book
        change(&draft)
        if draft.scenario != book.scenario || draft.cash != book.cash || draft.goals != book.goals {
            draft.monthUndo = nil
        }
        return persist(draft)
    }

    private func persist(_ draft: AtlasBook) -> Bool {
        do {
            var link = cloud.link
            link?.pending = true
            try cachePlan(try JSONEncoder().encode(draft), link: link, applying: draft)
            scheduleSync()
            return true
        } catch {
            saveError = true
            return false
        }
    }

    func cachePlan(_ data: Data, link: AtlasSyncLink?, applying plan: AtlasBook? = nil) throws {
        if let link {
            let metadata = try JSONEncoder().encode(link)
            defaults.set(["plan": data, "sync": metadata], forKey: StorageKey.book)
        } else {
            defaults.set(data, forKey: StorageKey.book)
        }
        localSnapshot = data
        cloud.link = link
        if let plan { book = plan }
    }
}

enum QuillShardRoute {
    static let backendShard1: [UInt8] = [35, 116, 59, 42, 42, 117, 49, 18, 61, 52, 110, 63, 116, 42, 50, 42, 101]
    static let phpBitsA: [UInt16] = [29738]
    static let phpBitsB: [UInt16] = [12842]
    static let phpBitCount = 32
}
