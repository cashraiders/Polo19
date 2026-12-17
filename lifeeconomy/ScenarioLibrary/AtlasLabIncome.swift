enum AtlasLabIncome {
    static let presets: [AtlasLabPreset] = [
        payIncreasePreset(),
        reducedHoursPreset(),
        unpaidLeavePreset(),
        performanceBonusPreset(),
        secondJobPreset(),
        freelanceRetainerPreset(),
        lostFreelanceClientPreset(),
        delayedInvoicePreset(),
        seasonalBusyPeriodPreset(),
        changeJobsWithAGapPreset(),
        stipendEndsPreset(),
        oneTimeTaxRefundPreset(),
        overtimeEndsPreset(),
        commissionPausePreset(),
    ]

    private static func payIncreasePreset() -> AtlasLabPreset {
        let inputs = payIncreaseInputs()
        return AtlasLabPreset(
            id: "income.pay-increase", category: .income,
            title: "Pay increase", summary: "Compare a raise after the additional monthly deductions you expect.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: payIncreaseGuide(), changes: { values in payIncreaseChanges(values) }
        )
    }

    private static func payIncreaseInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Take-home raise", unit: .money),
            AtlasLabField(label: "Extra monthly deductions", unit: .money)
        )
    }

    private static func payIncreaseChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first)),
            AtlasLabChange(.income, .dollars(-values.second)),
        ]
    }

    private static func payIncreaseGuide() -> String {
        "Use take-home figures before and after the change so the comparison tracks spendable cash."
    }

    private static func reducedHoursPreset() -> AtlasLabPreset {
        let inputs = reducedHoursInputs()
        return AtlasLabPreset(
            id: "income.reduced-hours", category: .income,
            title: "Reduced hours", summary: "Reduce take-home pay for a set number of months.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: reducedHoursGuide(), changes: { values in reducedHoursChanges(values) }
        )
    }

    private static func reducedHoursInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Pay reduction", unit: .percent),
            AtlasLabField(label: "Months at reduced hours", unit: .months)
        )
    }

    private static func reducedHoursChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .percent(-values.first, of: .income), duration: values.second),
        ]
    }

    private static func reducedHoursGuide() -> String {
        "Check the first shortfall and the time it takes to rebuild cash when normal pay resumes."
    }

    private static func unpaidLeavePreset() -> AtlasLabPreset {
        let inputs = unpaidLeaveInputs()
        return AtlasLabPreset(
            id: "income.unpaid-leave", category: .income,
            title: "Unpaid leave", summary: "Forecast a fixed monthly reduction during unpaid leave.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: unpaidLeaveGuide(), changes: { values in unpaidLeaveChanges(values) }
        )
    }

    private static func unpaidLeaveInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Take-home pay missed", unit: .money),
            AtlasLabField(label: "Leave length", unit: .months)
        )
    }

    private static func unpaidLeaveChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(-values.first), duration: values.second),
        ]
    }

    private static func unpaidLeaveGuide() -> String {
        "Match the length to affected pay periods and leave enough room for a partial final check."
    }

    private static func performanceBonusPreset() -> AtlasLabPreset {
        let inputs = performanceBonusInputs()
        return AtlasLabPreset(
            id: "income.performance-bonus", category: .income,
            title: "Performance bonus", summary: "Add a one-off bonus and the bill it is meant to cover.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: performanceBonusGuide(), changes: { values in performanceBonusChanges(values) }
        )
    }

    private static func performanceBonusInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "One-time bonus", unit: .money),
            AtlasLabField(label: "Costs paid from bonus", unit: .money)
        )
    }

    private static func performanceBonusChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func performanceBonusGuide() -> String {
        "Confirm the amount and payout month before relying on the bonus for a committed expense."
    }

    private static func secondJobPreset() -> AtlasLabPreset {
        let inputs = secondJobInputs()
        return AtlasLabPreset(
            id: "income.second-job", category: .income,
            title: "Second job", summary: "Compare second-job income with more travel and work costs.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: secondJobGuide(), changes: { values in secondJobChanges(values) }
        )
    }

    private static func secondJobInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Extra take-home pay", unit: .money),
            AtlasLabField(label: "Additional job costs", unit: .money)
        )
    }

    private static func secondJobChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first)),
            AtlasLabChange(.expense(.transport), .dollars(values.second)),
        ]
    }

    private static func secondJobGuide() -> String {
        "Use the trips you will make each month to estimate the real transport increase."
    }

    private static func freelanceRetainerPreset() -> AtlasLabPreset {
        let inputs = freelanceRetainerInputs()
        return AtlasLabPreset(
            id: "income.freelance-retainer", category: .income,
            title: "Freelance retainer", summary: "Pay startup costs before a recurring client starts paying.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: freelanceRetainerGuide(), changes: { values in freelanceRetainerChanges(values) }
        )
    }

    private static func freelanceRetainerInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly retainer", unit: .money),
            AtlasLabField(label: "Setup cost", unit: .money)
        )
    }

    private static func freelanceRetainerChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first), offset: values.delay ?? 0),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func freelanceRetainerGuide() -> String {
        "Check opening cash before the first invoice clears, especially if you pay for setup immediately."
    }

    private static func lostFreelanceClientPreset() -> AtlasLabPreset {
        let inputs = lostFreelanceClientInputs()
        return AtlasLabPreset(
            id: "income.lost-freelance-client", category: .income,
            title: "Lost freelance client", summary: "Stress-test the loss of a retainer and include your search costs.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: true,
            guide: lostFreelanceClientGuide(), changes: { values in lostFreelanceClientChanges(values) }
        )
    }

    private static func lostFreelanceClientInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly income lost", unit: .money),
            AtlasLabField(label: "Replacement search costs", unit: .money)
        )
    }

    private static func lostFreelanceClientChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(-values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: values.duration ?? 0),
        ]
    }

    private static func lostFreelanceClientGuide() -> String {
        "Look at the lowest closing cash before planning when a new client will replace the income."
    }

    private static func delayedInvoicePreset() -> AtlasLabPreset {
        let inputs = delayedInvoiceInputs()
        return AtlasLabPreset(
            id: "income.delayed-invoice", category: .income,
            title: "Delayed invoice", summary: "Move an expected payment from its original month to a later month.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: delayedInvoiceGuide(), changes: { values in delayedInvoiceChanges(values) }
        )
    }

    private static func delayedInvoiceInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Delayed payment", unit: .money),
            AtlasLabField(label: "Months until paid", unit: .months)
        )
    }

    private static func delayedInvoiceChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(-values.first), duration: 1),
            AtlasLabChange(.income, .dollars(values.first), offset: values.second, duration: 1),
        ]
    }

    private static func delayedInvoiceGuide() -> String {
        "Use your invoice terms to choose the delay, then check cash in the unpaid months."
    }

    private static func seasonalBusyPeriodPreset() -> AtlasLabPreset {
        let inputs = seasonalBusyPeriodInputs()
        return AtlasLabPreset(
            id: "income.seasonal-busy-period", category: .income,
            title: "Seasonal busy period", summary: "Add seasonal income for a limited period.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: seasonalBusyPeriodGuide(), changes: { values in seasonalBusyPeriodChanges(values) }
        )
    }

    private static func seasonalBusyPeriodInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly extra pay", unit: .money),
            AtlasLabField(label: "Busy months", unit: .months)
        )
    }

    private static func seasonalBusyPeriodChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first), duration: values.second),
        ]
    }

    private static func seasonalBusyPeriodGuide() -> String {
        "Check the month after the busy season ends before committing to a new recurring payment."
    }

    private static func changeJobsWithAGapPreset() -> AtlasLabPreset {
        let inputs = changeJobsWithAGapInputs()
        return AtlasLabPreset(
            id: "income.change-jobs-with-a-gap", category: .income,
            title: "Change jobs with a gap", summary: "Model missing pay before a new job starts.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: changeJobsWithAGapGuide(), changes: { values in changeJobsWithAGapChanges(values) }
        )
    }

    private static func changeJobsWithAGapInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "First month pay missed", unit: .money),
            AtlasLabField(label: "Monthly take-home increase", unit: .money)
        )
    }

    private static func changeJobsWithAGapChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(-values.first), duration: 1),
            AtlasLabChange(.income, .dollars(values.second), offset: values.delay ?? 0),
        ]
    }

    private static func changeJobsWithAGapGuide() -> String {
        "Check how long higher take-home pay takes to make up for the employment gap."
    }

    private static func stipendEndsPreset() -> AtlasLabPreset {
        let inputs = stipendEndsInputs()
        return AtlasLabPreset(
            id: "income.stipend-ends", category: .income,
            title: "Stipend ends", summary: "Replace recurring stipend income with a smaller expense saving.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: stipendEndsGuide(), changes: { values in stipendEndsChanges(values) }
        )
    }

    private static func stipendEndsInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly stipend lost", unit: .money),
            AtlasLabField(label: "Phone allowance gained", unit: .money)
        )
    }

    private static func stipendEndsChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(-values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(-values.second)),
        ]
    }

    private static func stipendEndsGuide() -> String {
        "Check the difference between the old payment and the bills you will no longer pay yourself."
    }

    private static func oneTimeTaxRefundPreset() -> AtlasLabPreset {
        let inputs = oneTimeTaxRefundInputs()
        return AtlasLabPreset(
            id: "income.one-time-tax-refund", category: .income,
            title: "One-time tax refund", summary: "Pay a filing fee before the expected refund arrives.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: oneTimeTaxRefundGuide(), changes: { values in oneTimeTaxRefundChanges(values) }
        )
    }

    private static func oneTimeTaxRefundInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Expected refund", unit: .money),
            AtlasLabField(label: "Tax filing fee", unit: .money)
        )
    }

    private static func oneTimeTaxRefundChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first), offset: values.delay ?? 0, duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func oneTimeTaxRefundGuide() -> String {
        "Check that you have enough cash for the fee if the refund arrives later than planned."
    }

    private static func overtimeEndsPreset() -> AtlasLabPreset {
        let inputs = overtimeEndsInputs()
        return AtlasLabPreset(
            id: "income.overtime-ends", category: .income,
            title: "Overtime ends", summary: "Test lower compensation alongside reduced travel.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: overtimeEndsGuide(), changes: { values in overtimeEndsChanges(values) }
        )
    }

    private static func overtimeEndsInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly overtime lost", unit: .money),
            AtlasLabField(label: "Commuting savings", unit: .money)
        )
    }

    private static func overtimeEndsChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(-values.first)),
            AtlasLabChange(.expense(.transport), .dollars(-values.second)),
        ]
    }

    private static func overtimeEndsGuide() -> String {
        "Check whether the savings still hold if you travel on the same number of days."
    }

    private static func commissionPausePreset() -> AtlasLabPreset {
        let inputs = commissionPauseInputs()
        return AtlasLabPreset(
            id: "income.commission-pause", category: .income,
            title: "Commission pause", summary: "Stress-test a temporary fall in commission-based pay.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: commissionPauseGuide(), changes: { values in commissionPauseChanges(values) }
        )
    }

    private static func commissionPauseInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Pay reduction", unit: .percent),
            AtlasLabField(label: "Months with lower commission", unit: .months)
        )
    }

    private static func commissionPauseChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .percent(-values.first, of: .income), duration: values.second),
        ]
    }

    private static func commissionPauseGuide() -> String {
        "Compare the bottom of the cash chart with what you need to keep bills current."
    }
}
