import Foundation

enum AtlasSampleData {
    static func makeBook() -> AtlasBook {
        var book = AtlasBook()
        book.scenario = AtlasScenario(
            profession: .designer,
            monthlyPay: 520_000,
            spending: [
                .housing: 185_000,
                .transport: 28_000,
                .food: 62_000,
                .leisure: 40_000,
                .essentials: 45_000
            ],
            risk: .balanced
        )
        book.cash = 310_000
        book.budgetConfigured = true

        let emergencyID = UUID()
        let laptopID = UUID()
        book.goals = [
            AtlasGoal(
                id: emergencyID,
                name: "Emergency reserve",
                kind: .reserve,
                target: 500_000,
                monthly: 40_000,
                saved: 120_000
            ),
            AtlasGoal(
                id: laptopID,
                name: "Laptop upgrade",
                kind: .purchase,
                target: 180_000,
                monthly: 30_000,
                saved: 60_000
            )
        ]

        book.closeMonth(.quiet, impact: AtlasAdjustment())
        book.closeMonth(.repair, impact: AtlasAdjustment(oneTimeCost: 45_000))
        book.closeMonth(.quiet, impact: AtlasAdjustment())

        book.practiced = [.margin, .bills, .buffer]
        book.eventAmounts = [.repair: AtlasEventAmounts(primary: 45_000)]
        book.comparisons = [
            AtlasLabSave(
                presetID: "work.return-to-the-office",
                configuration: AtlasLabConfiguration(
                    values: AtlasLabValues(first: 18_000, second: 25_000),
                    horizon: 6,
                    starts: max(1, book.nextMonth)
                )
            )
        ]
        book.monthUndo = nil
        return book
    }
}
