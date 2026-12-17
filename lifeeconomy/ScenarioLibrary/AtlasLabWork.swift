enum AtlasLabWork {
    static let presets: [AtlasLabPreset] = [
        returnToTheOfficePreset(),
        goFullyRemotePreset(),
        coworkingMembershipPreset(),
        professionalAssociationPreset(),
        uniformReplacementPreset(),
        temporaryAssignmentTravelPreset(),
        employerTravelReimbursementPreset(),
        renewWorkLicensePreset(),
        businessEquipmentAllowancePreset(),
        workCommunicationsPlanPreset(),
        startASideBusinessPreset(),
        replaceWorkVehicleToolsPreset(),
        unreimbursedTrainingTripPreset(),
        transitBenefitPreset(),
    ]

    private static func returnToTheOfficePreset() -> AtlasLabPreset {
        let inputs = returnToTheOfficeInputs()
        return AtlasLabPreset(
            id: "work.return-to-the-office", category: .work,
            title: "Return to the office", summary: "Add transport and an initial work wardrobe.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: returnToTheOfficeGuide(), changes: { values in returnToTheOfficeChanges(values) }
        )
    }

    private static func returnToTheOfficeInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly commuter cost", unit: .money),
            AtlasLabField(label: "Work clothes", unit: .money)
        )
    }

    private static func returnToTheOfficeChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func returnToTheOfficeGuide() -> String {
        "Check expected on-site days and reuse clothing you already have when estimating."
    }

    private static func goFullyRemotePreset() -> AtlasLabPreset {
        let inputs = goFullyRemoteInputs()
        return AtlasLabPreset(
            id: "work.go-fully-remote", category: .work,
            title: "Go fully remote", summary: "Compare saved transport with the cost of setting up at home.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: goFullyRemoteGuide(), changes: { values in goFullyRemoteChanges(values) }
        )
    }

    private static func goFullyRemoteInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly commute savings", unit: .money),
            AtlasLabField(label: "Desk setup", unit: .money)
        )
    }

    private static func goFullyRemoteChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(-values.first)),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func goFullyRemoteGuide() -> String {
        "Add any extra utilities to your regular budget before evaluating the result."
    }

    private static func coworkingMembershipPreset() -> AtlasLabPreset {
        let inputs = coworkingMembershipInputs()
        return AtlasLabPreset(
            id: "work.coworking-membership", category: .work,
            title: "Coworking membership", summary: "Add desk membership and a one-time activation charge.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: coworkingMembershipGuide(), changes: { values in coworkingMembershipChanges(values) }
        )
    }

    private static func coworkingMembershipInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly desk fee", unit: .money),
            AtlasLabField(label: "Activation charge", unit: .money)
        )
    }

    private static func coworkingMembershipChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func coworkingMembershipGuide() -> String {
        "Compare the monthly price with expected days of use rather than full-time access."
    }

    private static func professionalAssociationPreset() -> AtlasLabPreset {
        let inputs = professionalAssociationInputs()
        return AtlasLabPreset(
            id: "work.professional-association", category: .work,
            title: "Professional association", summary: "Add dues today and reduce a planned conference expense later.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: professionalAssociationGuide(), changes: { values in professionalAssociationChanges(values) }
        )
    }

    private static func professionalAssociationInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "First-year dues", unit: .money),
            AtlasLabField(label: "Conference discount", unit: .money)
        )
    }

    private static func professionalAssociationChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.leisure), .dollars(-values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func professionalAssociationGuide() -> String {
        "Include the undiscounted conference in your Leisure budget before applying the discount."
    }

    private static func uniformReplacementPreset() -> AtlasLabPreset {
        let inputs = uniformReplacementInputs()
        return AtlasLabPreset(
            id: "work.uniform-replacement", category: .work,
            title: "Uniform replacement", summary: "Include workwear and its recurring upkeep.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: uniformReplacementGuide(), changes: { values in uniformReplacementChanges(values) }
        )
    }

    private static func uniformReplacementInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Replacement workwear", unit: .money),
            AtlasLabField(label: "Maintenance each month", unit: .money)
        )
    }

    private static func uniformReplacementChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second)),
        ]
    }

    private static func uniformReplacementGuide() -> String {
        "Check if your employer reimburses either amount before entering it."
    }

    private static func temporaryAssignmentTravelPreset() -> AtlasLabPreset {
        let inputs = temporaryAssignmentTravelInputs()
        return AtlasLabPreset(
            id: "work.temporary-assignment-travel", category: .work,
            title: "Temporary assignment travel", summary: "Forecast travel costs during a temporary assignment.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: temporaryAssignmentTravelGuide(), changes: { values in temporaryAssignmentTravelChanges(values) }
        )
    }

    private static func temporaryAssignmentTravelInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "New travel cost per month", unit: .money),
            AtlasLabField(label: "Assignment length", unit: .months)
        )
    }

    private static func temporaryAssignmentTravelChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first), duration: values.second),
        ]
    }

    private static func temporaryAssignmentTravelGuide() -> String {
        "Count the actual assignment months and check whether reimbursements arrive after those costs."
    }

    private static func employerTravelReimbursementPreset() -> AtlasLabPreset {
        let inputs = employerTravelReimbursementInputs()
        return AtlasLabPreset(
            id: "work.employer-travel-reimbursement", category: .work,
            title: "Employer travel reimbursement", summary: "Model paying for work travel before reimbursement.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: employerTravelReimbursementGuide(), changes: { values in employerTravelReimbursementChanges(values) }
        )
    }

    private static func employerTravelReimbursementInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Trip expenses paid", unit: .money),
            AtlasLabField(label: "Reimbursement received", unit: .money)
        )
    }

    private static func employerTravelReimbursementChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first), duration: 1),
            AtlasLabChange(.income, .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func employerTravelReimbursementGuide() -> String {
        "Use the eligible expenses instead of the full amount when they differ."
    }

    private static func renewWorkLicensePreset() -> AtlasLabPreset {
        let inputs = renewWorkLicenseInputs()
        return AtlasLabPreset(
            id: "work.renew-work-license", category: .work,
            title: "Renew work license", summary: "Schedule the renewal fee and associated education separately.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: renewWorkLicenseGuide(), changes: { values in renewWorkLicenseChanges(values) }
        )
    }

    private static func renewWorkLicenseInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "License fee", unit: .money),
            AtlasLabField(label: "Required continuing education", unit: .money)
        )
    }

    private static func renewWorkLicenseChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func renewWorkLicenseGuide() -> String {
        "Set the gap between the payments to match their deadlines."
    }

    private static func businessEquipmentAllowancePreset() -> AtlasLabPreset {
        let inputs = businessEquipmentAllowanceInputs()
        return AtlasLabPreset(
            id: "work.business-equipment-allowance", category: .work,
            title: "Business equipment allowance", summary: "Pay for equipment and include a later employer allowance.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: businessEquipmentAllowanceGuide(), changes: { values in businessEquipmentAllowanceChanges(values) }
        )
    }

    private static func businessEquipmentAllowanceInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Equipment purchase", unit: .money),
            AtlasLabField(label: "Allowance reimbursement", unit: .money)
        )
    }

    private static func businessEquipmentAllowanceChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.income, .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func businessEquipmentAllowanceGuide() -> String {
        "Compare your share after reimbursement with the upfront charge you need to cover."
    }

    private static func workCommunicationsPlanPreset() -> AtlasLabPreset {
        let inputs = workCommunicationsPlanInputs()
        return AtlasLabPreset(
            id: "work.work-communications-plan", category: .work,
            title: "Work communications plan", summary: "Compare an additional recurring work bill with its allowance.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: workCommunicationsPlanGuide(), changes: { values in workCommunicationsPlanChanges(values) }
        )
    }

    private static func workCommunicationsPlanInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Added phone expense", unit: .money),
            AtlasLabField(label: "Employer allowance", unit: .money)
        )
    }

    private static func workCommunicationsPlanChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first)),
            AtlasLabChange(.income, .dollars(values.second)),
        ]
    }

    private static func workCommunicationsPlanGuide() -> String {
        "Check whether the allowance is already included in the take-home pay in your plan."
    }

    private static func startASideBusinessPreset() -> AtlasLabPreset {
        let inputs = startASideBusinessInputs()
        return AtlasLabPreset(
            id: "work.start-a-side-business", category: .work,
            title: "Start a side business", summary: "Pay for setup and choose when regular income starts.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: startASideBusinessGuide(), changes: { values in startASideBusinessChanges(values) }
        )
    }

    private static func startASideBusinessInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Initial equipment and fees", unit: .money),
            AtlasLabField(label: "Net monthly income", unit: .money)
        )
    }

    private static func startASideBusinessChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.income, .dollars(values.second), offset: values.delay ?? 0),
        ]
    }

    private static func startASideBusinessGuide() -> String {
        "Use income after ongoing business costs and test a pessimistic estimate as well."
    }

    private static func replaceWorkVehicleToolsPreset() -> AtlasLabPreset {
        let inputs = replaceWorkVehicleToolsInputs()
        return AtlasLabPreset(
            id: "work.replace-work-vehicle-tools", category: .work,
            title: "Replace work vehicle tools", summary: "Include replacement tools and a recurring maintenance budget.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: replaceWorkVehicleToolsGuide(), changes: { values in replaceWorkVehicleToolsChanges(values) }
        )
    }

    private static func replaceWorkVehicleToolsInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Tools and storage", unit: .money),
            AtlasLabField(label: "Added monthly maintenance", unit: .money)
        )
    }

    private static func replaceWorkVehicleToolsChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second)),
        ]
    }

    private static func replaceWorkVehicleToolsGuide() -> String {
        "Confirm which tools you must supply yourself and which can be borrowed."
    }

    private static func unreimbursedTrainingTripPreset() -> AtlasLabPreset {
        let inputs = unreimbursedTrainingTripInputs()
        return AtlasLabPreset(
            id: "work.unreimbursed-training-trip", category: .work,
            title: "Unreimbursed training trip", summary: "Forecast an out-of-pocket training trip.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: unreimbursedTrainingTripGuide(), changes: { values in unreimbursedTrainingTripChanges(values) }
        )
    }

    private static func unreimbursedTrainingTripInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Travel and lodging", unit: .money),
            AtlasLabField(label: "Meals and registration", unit: .money)
        )
    }

    private static func unreimbursedTrainingTripChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.food), .dollars(values.second), duration: 1),
        ]
    }

    private static func unreimbursedTrainingTripGuide() -> String {
        "Set the start to the statement month with the largest share of trip expenses."
    }

    private static func transitBenefitPreset() -> AtlasLabPreset {
        let inputs = transitBenefitInputs()
        return AtlasLabPreset(
            id: "work.transit-benefit", category: .work,
            title: "Transit benefit", summary: "Compare a temporary employer commuting benefit.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: transitBenefitGuide(), changes: { values in transitBenefitChanges(values) }
        )
    }

    private static func transitBenefitInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly commuter savings", unit: .money),
            AtlasLabField(label: "Months of benefit", unit: .months)
        )
    }

    private static func transitBenefitChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(-values.first), duration: values.second),
        ]
    }

    private static func transitBenefitGuide() -> String {
        "Look at the first month without the benefit to check whether transport still fits."
    }
}
