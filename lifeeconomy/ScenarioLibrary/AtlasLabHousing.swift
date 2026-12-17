enum AtlasLabHousing {
    static let presets: [AtlasLabPreset] = [
        roommateMovesInPreset(),
        roommateMovesOutPreset(),
        leaseRenewalPreset(),
        moveToLowerRentPreset(),
        moveCloserToWorkPreset(),
        leaseOverlapPreset(),
        shortTermRentalGapPreset(),
        utilitiesIncludedInRentPreset(),
        parkingLeasePreset(),
        depositReturnPreset(),
        temporaryRentConcessionPreset(),
        storageUnitPreset(),
        leaseBreakPreset(),
        newHomeownersAssociationDuesPreset(),
    ]

    private static func roommateMovesInPreset() -> AtlasLabPreset {
        let inputs = roommateMovesInInputs()
        return AtlasLabPreset(
            id: "housing.roommate-moves-in", category: .housing,
            title: "Roommate moves in", summary: "Set up a room and split housing after the roommate moves in.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: roommateMovesInGuide(), changes: { values in roommateMovesInChanges(values) }
        )
    }

    private static func roommateMovesInInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly contribution", unit: .money),
            AtlasLabField(label: "Room setup", unit: .money)
        )
    }

    private static func roommateMovesInChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.housing), .dollars(-values.first), offset: values.delay ?? 0),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func roommateMovesInGuide() -> String {
        "Compare the first month's setup cost with the months of shared rent it takes to recover it."
    }

    private static func roommateMovesOutPreset() -> AtlasLabPreset {
        let inputs = roommateMovesOutInputs()
        return AtlasLabPreset(
            id: "housing.roommate-moves-out", category: .housing,
            title: "Roommate moves out", summary: "Replace a roommate's share and cover the turnover costs.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: roommateMovesOutGuide(), changes: { values in roommateMovesOutChanges(values) }
        )
    }

    private static func roommateMovesOutInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Lost rent share", unit: .money),
            AtlasLabField(label: "Listing and cleaning", unit: .money)
        )
    }

    private static func roommateMovesOutChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.housing), .dollars(values.first)),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func roommateMovesOutGuide() -> String {
        "Check whether your current plan can cover the entire rent until a replacement moves in."
    }

    private static func leaseRenewalPreset() -> AtlasLabPreset {
        let inputs = leaseRenewalInputs()
        return AtlasLabPreset(
            id: "housing.lease-renewal", category: .housing,
            title: "Lease renewal", summary: "Test a rent change that begins when the lease renews.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: leaseRenewalGuide(), changes: { values in leaseRenewalChanges(values) }
        )
    }

    private static func leaseRenewalInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly rent increase", unit: .money),
            AtlasLabField(label: "Renewal fee", unit: .money)
        )
    }

    private static func leaseRenewalChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.housing), .dollars(values.first)),
            AtlasLabChange(.expense(.housing), .dollars(values.second), duration: 1),
        ]
    }

    private static func leaseRenewalGuide() -> String {
        "Compare the renewal's closing cash with the moving quotes you have for the same period."
    }

    private static func moveToLowerRentPreset() -> AtlasLabPreset {
        let inputs = moveToLowerRentInputs()
        return AtlasLabPreset(
            id: "housing.move-to-lower-rent", category: .housing,
            title: "Move to lower rent", summary: "Pay to move first, then spend less on rent.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: moveToLowerRentGuide(), changes: { values in moveToLowerRentChanges(values) }
        )
    }

    private static func moveToLowerRentInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly rent savings", unit: .money),
            AtlasLabField(label: "Moving and deposits", unit: .money)
        )
    }

    private static func moveToLowerRentChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.housing), .dollars(-values.first), offset: values.delay ?? 0),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func moveToLowerRentGuide() -> String {
        "Look for the first forecast month in which the lower rent makes up for the move."
    }

    private static func moveCloserToWorkPreset() -> AtlasLabPreset {
        let inputs = moveCloserToWorkInputs()
        return AtlasLabPreset(
            id: "housing.move-closer-to-work", category: .housing,
            title: "Move closer to work", summary: "Trade more rent for a shorter commute.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: moveCloserToWorkGuide(), changes: { values in moveCloserToWorkChanges(values) }
        )
    }

    private static func moveCloserToWorkInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly rent premium", unit: .money),
            AtlasLabField(label: "Monthly commute savings", unit: .money)
        )
    }

    private static func moveCloserToWorkChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.housing), .dollars(values.first)),
            AtlasLabChange(.expense(.transport), .dollars(-values.second)),
        ]
    }

    private static func moveCloserToWorkGuide() -> String {
        "Check whether the transport reduction includes parking, tolls and occasional trips."
    }

    private static func leaseOverlapPreset() -> AtlasLabPreset {
        let inputs = leaseOverlapInputs()
        return AtlasLabPreset(
            id: "housing.lease-overlap", category: .housing,
            title: "Lease overlap", summary: "Keep both apartments during a transition.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: leaseOverlapGuide(), changes: { values in leaseOverlapChanges(values) }
        )
    }

    private static func leaseOverlapInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Second apartment rent", unit: .money),
            AtlasLabField(label: "Overlap months", unit: .months)
        )
    }

    private static func leaseOverlapChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.housing), .dollars(values.first), duration: values.second),
        ]
    }

    private static func leaseOverlapGuide() -> String {
        "Count the months in which both leases are payable, including any prorated first or last month."
    }

    private static func shortTermRentalGapPreset() -> AtlasLabPreset {
        let inputs = shortTermRentalGapInputs()
        return AtlasLabPreset(
            id: "housing.short-term-rental-gap", category: .housing,
            title: "Short-term rental gap", summary: "Cover temporary housing and storage for the length of your rental gap.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: true,
            guide: shortTermRentalGapGuide(), changes: { values in shortTermRentalGapChanges(values) }
        )
    }

    private static func shortTermRentalGapInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Temporary housing per month", unit: .money),
            AtlasLabField(label: "Storage per month", unit: .money)
        )
    }

    private static func shortTermRentalGapChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.housing), .dollars(values.first), duration: values.duration ?? 0),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: values.duration ?? 0),
        ]
    }

    private static func shortTermRentalGapGuide() -> String {
        "Extend the forecast beyond the rental gap to see when cash recovers."
    }

    private static func utilitiesIncludedInRentPreset() -> AtlasLabPreset {
        let inputs = utilitiesIncludedInRentInputs()
        return AtlasLabPreset(
            id: "housing.utilities-included-in-rent", category: .housing,
            title: "Utilities included in rent", summary: "Compare a higher rent with fewer separate utility bills.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: utilitiesIncludedInRentGuide(), changes: { values in utilitiesIncludedInRentChanges(values) }
        )
    }

    private static func utilitiesIncludedInRentInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly rent premium", unit: .money),
            AtlasLabField(label: "Bills removed each month", unit: .money)
        )
    }

    private static func utilitiesIncludedInRentChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.housing), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(-values.second)),
        ]
    }

    private static func utilitiesIncludedInRentGuide() -> String {
        "Include only charges your new rent actually covers, and check any usage limits."
    }

    private static func parkingLeasePreset() -> AtlasLabPreset {
        let inputs = parkingLeaseInputs()
        return AtlasLabPreset(
            id: "housing.parking-lease", category: .housing,
            title: "Parking lease", summary: "Add a reserved parking space and a one-time access fee.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: parkingLeaseGuide(), changes: { values in parkingLeaseChanges(values) }
        )
    }

    private static func parkingLeaseInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly parking fee", unit: .money),
            AtlasLabField(label: "Access fee", unit: .money)
        )
    }

    private static func parkingLeaseChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first)),
            AtlasLabChange(.expense(.transport), .dollars(values.second), duration: 1),
        ]
    }

    private static func parkingLeaseGuide() -> String {
        "Check the first invoice for fees that will not repeat after the first month."
    }

    private static func depositReturnPreset() -> AtlasLabPreset {
        let inputs = depositReturnInputs()
        return AtlasLabPreset(
            id: "housing.deposit-return", category: .housing,
            title: "Deposit return", summary: "Pay for cleaning and schedule a later deposit return.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: depositReturnGuide(), changes: { values in depositReturnChanges(values) }
        )
    }

    private static func depositReturnInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Returned deposit", unit: .money),
            AtlasLabField(label: "Cleaning fee", unit: .money)
        )
    }

    private static func depositReturnChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first), offset: values.delay ?? 0, duration: 1),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func depositReturnGuide() -> String {
        "Check closing cash in the first month in case cleaning is due before the refund."
    }

    private static func temporaryRentConcessionPreset() -> AtlasLabPreset {
        let inputs = temporaryRentConcessionInputs()
        return AtlasLabPreset(
            id: "housing.temporary-rent-concession", category: .housing,
            title: "Temporary rent concession", summary: "See the effect of a rent discount that expires.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: temporaryRentConcessionGuide(), changes: { values in temporaryRentConcessionChanges(values) }
        )
    }

    private static func temporaryRentConcessionInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly rent reduction", unit: .money),
            AtlasLabField(label: "Concession months", unit: .months)
        )
    }

    private static func temporaryRentConcessionChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.housing), .dollars(-values.first), duration: values.second),
        ]
    }

    private static func temporaryRentConcessionGuide() -> String {
        "Expand the first month after the concession to check the return to regular rent."
    }

    private static func storageUnitPreset() -> AtlasLabPreset {
        let inputs = storageUnitInputs()
        return AtlasLabPreset(
            id: "housing.storage-unit", category: .housing,
            title: "Storage unit", summary: "Include ongoing storage costs and startup charges.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: storageUnitGuide(), changes: { values in storageUnitChanges(values) }
        )
    }

    private static func storageUnitInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly storage rent", unit: .money),
            AtlasLabField(label: "Setup and lock", unit: .money)
        )
    }

    private static func storageUnitChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.housing), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func storageUnitGuide() -> String {
        "Compare the setup cost with the cost of selling or donating items you rarely use."
    }

    private static func leaseBreakPreset() -> AtlasLabPreset {
        let inputs = leaseBreakInputs()
        return AtlasLabPreset(
            id: "housing.lease-break", category: .housing,
            title: "Lease break", summary: "Model a lease-break payment followed by lower rent.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: leaseBreakGuide(), changes: { values in leaseBreakChanges(values) }
        )
    }

    private static func leaseBreakInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Exit charge", unit: .money),
            AtlasLabField(label: "Replacement rent savings", unit: .money)
        )
    }

    private static func leaseBreakChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.housing), .dollars(-values.second), offset: values.delay ?? 0),
        ]
    }

    private static func leaseBreakGuide() -> String {
        "Check how many months of lower rent it takes to recover the exit charge."
    }

    private static func newHomeownersAssociationDuesPreset() -> AtlasLabPreset {
        let inputs = newHomeownersAssociationDuesInputs()
        return AtlasLabPreset(
            id: "housing.new-homeowners-association-dues", category: .housing,
            title: "New homeowners association dues", summary: "Forecast regular association dues and a special assessment.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: newHomeownersAssociationDuesGuide(), changes: { values in newHomeownersAssociationDuesChanges(values) }
        )
    }

    private static func newHomeownersAssociationDuesInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly dues", unit: .money),
            AtlasLabField(label: "One-time assessment", unit: .money)
        )
    }

    private static func newHomeownersAssociationDuesChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.housing), .dollars(values.first)),
            AtlasLabChange(.expense(.housing), .dollars(values.second), duration: 1),
        ]
    }

    private static func newHomeownersAssociationDuesGuide() -> String {
        "Confirm when the assessment is due and whether it can be paid in installments."
    }
}
