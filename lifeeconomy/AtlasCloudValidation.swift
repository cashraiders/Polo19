import Foundation

extension AtlasBook {
    var isValidForSync: Bool {
        guard Self.cashRange.contains(cash), Self.validScenario(scenario),
              Self.validGoals(goals, through: months.count + 1),
              Self.validEvents(eventAmounts), practiced.allSatisfy({ canPractice($0) }),
              months.enumerated().allSatisfy({ $1.number == $0 + 1 && Self.validMonth($1) })
        else { return false }

        if let comparisons {
            var ids = Set<UUID>()
            for save in comparisons {
                let values = save.configuration.values
                guard ids.insert(save.id).inserted,
                      let preset = AtlasLabCatalog.indexed[save.presetID],
                      preset.canRun(save.configuration),
                      AtlasLabUnit.months.accepts(values.delay ?? 0),
                      AtlasLabUnit.months.accepts(values.duration ?? 0) else { return false }
            }
        }

        guard let undo = monthUndo else { return true }
        guard let last = months.last, undo.number == last.number,
              undo.previousCash == last.openingCash, cash == last.closingCash,
              Self.validScenario(undo.previousScenario), Self.validEvents(undo.previousEventAmounts),
              Self.validGoals(undo.previousGoals, through: last.number) else { return false }
        return undo.previousGoals.elementsEqual(goals) { $0.id == $1.id }
    }

    private static let cashRange = (Int.min / 4)...(Int.max / 4)
    private static let amounts = 0...AtlasMoney.maximum

    private static func validScenario(_ scenario: AtlasScenario) -> Bool {
        amounts.contains(scenario.monthlyPay) && scenario[.unexpected] == 0
            && scenario.spending.values.allSatisfy { amounts.contains($0) }
    }

    private static func validEvents(_ entries: [AtlasEvent: AtlasEventAmounts]?) -> Bool {
        guard let entries else { return true }
        return entries.allSatisfy { event, values in
            amounts.contains(values.primary) && amounts.contains(values.newHousing ?? 0)
                && (event != .relocation || values.newHousing != nil)
        }
    }

    private static func validGoals(_ goals: [AtlasGoal], through month: Int) -> Bool {
        var ids = Set<UUID>()
        for goal in goals {
            guard ids.insert(goal.id).inserted, validName(goal.name),
                  (1...AtlasMoney.maximum).contains(goal.target),
                  (0...goal.target).contains(goal.saved), (0...goal.target).contains(goal.monthly)
            else { return false }
            if let purchase = goal.purchasedIn {
                guard goal.kind == .purchase, goal.saved == goal.target,
                      (1...month).contains(purchase) else { return false }
            }
        }
        return true
    }

    private static func validName(_ name: String) -> Bool {
        name.count <= 44 && !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private static func validMonth(_ month: AtlasMonth) -> Bool {
        guard cashRange.contains(month.openingCash), cashRange.contains(month.closingCash),
              amounts.contains(month.pay), month.spending.values.allSatisfy({ amounts.contains($0) })
        else { return false }

        var ids = Set<UUID>()
        var remaining = AtlasFundingContext.available(cash: month.openingCash, margin: month.margin)
        for deposit in month.deposits {
            guard ids.insert(deposit.goalID).inserted, validName(deposit.name),
                  deposit.amount > 0, deposit.amount <= remaining else { return false }
            remaining -= deposit.amount
        }
        return month.closingCash == month.openingCash + month.margin - month.totalDeposits
    }
}
