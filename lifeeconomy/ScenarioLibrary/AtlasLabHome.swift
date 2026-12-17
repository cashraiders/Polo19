enum AtlasLabHome {
    static let presets: [AtlasLabPreset] = [
        replaceARefrigeratorPreset(),
        emergencyPlumbingPreset(),
        paintARoomPreset(),
        roofRepairDepositPreset(),
        homeInsuranceDeductiblePreset(),
        furnitureDeliveryPreset(),
        householdCleaningServicePreset(),
        homeSecuritySetupPreset(),
        replaceApartmentFixturesPreset(),
        stagedKitchenRenovationPreset(),
        heatingMaintenancePlanPreset(),
        sharedRepairReimbursementPreset(),
        equipmentRentalForAProjectPreset(),
        floodCleanupPreset(),
    ]

    private static func replaceARefrigeratorPreset() -> AtlasLabPreset {
        let inputs = replaceARefrigeratorInputs()
        return AtlasLabPreset(
            id: "home.replace-a-refrigerator", category: .home,
            title: "Replace a refrigerator", summary: "Include the new refrigerator and groceries that need replacing.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: replaceARefrigeratorGuide(), changes: { values in replaceARefrigeratorChanges(values) }
        )
    }

    private static func replaceARefrigeratorInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Replacement and delivery", unit: .money),
            AtlasLabField(label: "Food loss", unit: .money)
        )
    }

    private static func replaceARefrigeratorChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.food), .dollars(values.second), duration: 1),
        ]
    }

    private static func replaceARefrigeratorGuide() -> String {
        "Check whether disposal and installation are included in the delivery quote."
    }

    private static func emergencyPlumbingPreset() -> AtlasLabPreset {
        let inputs = emergencyPlumbingInputs()
        return AtlasLabPreset(
            id: "home.emergency-plumbing", category: .home,
            title: "Emergency plumbing", summary: "Budget for an emergency repair and schedule a second payment.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: emergencyPlumbingGuide(), changes: { values in emergencyPlumbingChanges(values) }
        )
    }

    private static func emergencyPlumbingInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Plumbing invoice", unit: .money),
            AtlasLabField(label: "Repair follow-up", unit: .money)
        )
    }

    private static func emergencyPlumbingChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.housing), .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func emergencyPlumbingGuide() -> String {
        "Review the lowest closing cash before scheduling the follow-up."
    }

    private static func paintARoomPreset() -> AtlasLabPreset {
        let inputs = paintARoomInputs()
        return AtlasLabPreset(
            id: "home.paint-a-room", category: .home,
            title: "Paint a room", summary: "Compare supplies and labor for a small paint project.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: paintARoomGuide(), changes: { values in paintARoomChanges(values) }
        )
    }

    private static func paintARoomInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Materials", unit: .money),
            AtlasLabField(label: "Labor", unit: .money)
        )
    }

    private static func paintARoomChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func paintARoomGuide() -> String {
        "Check which materials the labor quote already includes."
    }

    private static func roofRepairDepositPreset() -> AtlasLabPreset {
        let inputs = roofRepairDepositInputs()
        return AtlasLabPreset(
            id: "home.roof-repair-deposit", category: .home,
            title: "Roof repair deposit", summary: "Schedule a deposit and a later invoice.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: roofRepairDepositGuide(), changes: { values in roofRepairDepositChanges(values) }
        )
    }

    private static func roofRepairDepositInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Initial deposit", unit: .money),
            AtlasLabField(label: "Final payment", unit: .money)
        )
    }

    private static func roofRepairDepositChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func roofRepairDepositGuide() -> String {
        "Compare the lowest balance before both payments clear."
    }

    private static func homeInsuranceDeductiblePreset() -> AtlasLabPreset {
        let inputs = homeInsuranceDeductibleInputs()
        return AtlasLabPreset(
            id: "home.home-insurance-deductible", category: .home,
            title: "Home insurance deductible", summary: "Add an insurance deductible and temporary lodging.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: homeInsuranceDeductibleGuide(), changes: { values in homeInsuranceDeductibleChanges(values) }
        )
    }

    private static func homeInsuranceDeductibleInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Deductible", unit: .money),
            AtlasLabField(label: "Temporary accommodation", unit: .money)
        )
    }

    private static func homeInsuranceDeductibleChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.housing), .dollars(values.second), duration: 1),
        ]
    }

    private static func homeInsuranceDeductibleGuide() -> String {
        "Check whether you have to pay for lodging before any reimbursement."
    }

    private static func furnitureDeliveryPreset() -> AtlasLabPreset {
        let inputs = furnitureDeliveryInputs()
        return AtlasLabPreset(
            id: "home.furniture-delivery", category: .home,
            title: "Furniture delivery", summary: "Include the purchase plus delivery and assembly.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: furnitureDeliveryGuide(), changes: { values in furnitureDeliveryChanges(values) }
        )
    }

    private static func furnitureDeliveryInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Furniture price", unit: .money),
            AtlasLabField(label: "Delivery and assembly", unit: .money)
        )
    }

    private static func furnitureDeliveryChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func furnitureDeliveryGuide() -> String {
        "Compare quotes using the total paid, including any delivery fees."
    }

    private static func householdCleaningServicePreset() -> AtlasLabPreset {
        let inputs = householdCleaningServiceInputs()
        return AtlasLabPreset(
            id: "home.household-cleaning-service", category: .home,
            title: "Household cleaning service", summary: "Add a regular service and a first deep clean.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: householdCleaningServiceGuide(), changes: { values in householdCleaningServiceChanges(values) }
        )
    }

    private static func householdCleaningServiceInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly cleaning cost", unit: .money),
            AtlasLabField(label: "Deep-clean visit", unit: .money)
        )
    }

    private static func householdCleaningServiceChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func householdCleaningServiceGuide() -> String {
        "Verify whether the deep clean replaces a regular visit or comes in addition to it."
    }

    private static func homeSecuritySetupPreset() -> AtlasLabPreset {
        let inputs = homeSecuritySetupInputs()
        return AtlasLabPreset(
            id: "home.home-security-setup", category: .home,
            title: "Home security setup", summary: "Set up hardware before monthly monitoring starts.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: homeSecuritySetupGuide(), changes: { values in homeSecuritySetupChanges(values) }
        )
    }

    private static func homeSecuritySetupInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Installation cost", unit: .money),
            AtlasLabField(label: "Monthly monitoring", unit: .money)
        )
    }

    private static func homeSecuritySetupChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), offset: values.delay ?? 0),
        ]
    }

    private static func homeSecuritySetupGuide() -> String {
        "Check the quoted price after introductory rates end."
    }

    private static func replaceApartmentFixturesPreset() -> AtlasLabPreset {
        let inputs = replaceApartmentFixturesInputs()
        return AtlasLabPreset(
            id: "home.replace-apartment-fixtures", category: .home,
            title: "Replace apartment fixtures", summary: "Compare the cost of fixtures with paid installation.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: replaceApartmentFixturesGuide(), changes: { values in replaceApartmentFixturesChanges(values) }
        )
    }

    private static func replaceApartmentFixturesInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Fixtures", unit: .money),
            AtlasLabField(label: "Installer charge", unit: .money)
        )
    }

    private static func replaceApartmentFixturesChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func replaceApartmentFixturesGuide() -> String {
        "Check which parts and materials are included in the installer charge."
    }

    private static func stagedKitchenRenovationPreset() -> AtlasLabPreset {
        let inputs = stagedKitchenRenovationInputs()
        return AtlasLabPreset(
            id: "home.staged-kitchen-renovation", category: .home,
            title: "Staged kitchen renovation", summary: "Forecast two phases of a renovation paid in separate months.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: stagedKitchenRenovationGuide(), changes: { values in stagedKitchenRenovationChanges(values) }
        )
    }

    private static func stagedKitchenRenovationInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "First-stage materials", unit: .money),
            AtlasLabField(label: "Second-stage labor", unit: .money)
        )
    }

    private static func stagedKitchenRenovationChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func stagedKitchenRenovationGuide() -> String {
        "Adjust the forecast to include both invoices before deciding whether to start."
    }

    private static func heatingMaintenancePlanPreset() -> AtlasLabPreset {
        let inputs = heatingMaintenancePlanInputs()
        return AtlasLabPreset(
            id: "home.heating-maintenance-plan", category: .home,
            title: "Heating maintenance plan", summary: "Include the first inspection and ongoing service charge.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: heatingMaintenancePlanGuide(), changes: { values in heatingMaintenancePlanChanges(values) }
        )
    }

    private static func heatingMaintenancePlanInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly service plan", unit: .money),
            AtlasLabField(label: "Initial inspection", unit: .money)
        )
    }

    private static func heatingMaintenancePlanChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func heatingMaintenancePlanGuide() -> String {
        "Check if the plan pays for repairs or only covers inspections."
    }

    private static func sharedRepairReimbursementPreset() -> AtlasLabPreset {
        let inputs = sharedRepairReimbursementInputs()
        return AtlasLabPreset(
            id: "home.shared-repair-reimbursement", category: .home,
            title: "Shared repair reimbursement", summary: "Pay for a shared repair and receive a contribution later.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: sharedRepairReimbursementGuide(), changes: { values in sharedRepairReimbursementChanges(values) }
        )
    }

    private static func sharedRepairReimbursementInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Invoice paid upfront", unit: .money),
            AtlasLabField(label: "Contribution received", unit: .money)
        )
    }

    private static func sharedRepairReimbursementChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.income, .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func sharedRepairReimbursementGuide() -> String {
        "Use a confirmed contribution if you need it to cover later bills."
    }

    private static func equipmentRentalForAProjectPreset() -> AtlasLabPreset {
        let inputs = equipmentRentalForAProjectInputs()
        return AtlasLabPreset(
            id: "home.equipment-rental-for-a-project", category: .home,
            title: "Equipment rental for a project", summary: "Forecast a rental required only during the project.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: equipmentRentalForAProjectGuide(), changes: { values in equipmentRentalForAProjectChanges(values) }
        )
    }

    private static func equipmentRentalForAProjectInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly rental", unit: .money),
            AtlasLabField(label: "Rental period", unit: .months)
        )
    }

    private static func equipmentRentalForAProjectChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: values.second),
        ]
    }

    private static func equipmentRentalForAProjectGuide() -> String {
        "Check return dates and late fees before choosing the duration."
    }

    private static func floodCleanupPreset() -> AtlasLabPreset {
        let inputs = floodCleanupInputs()
        return AtlasLabPreset(
            id: "home.flood-cleanup", category: .home,
            title: "Flood cleanup", summary: "Model a cleanup invoice and a temporary rental.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: true,
            guide: floodCleanupGuide(), changes: { values in floodCleanupChanges(values) }
        )
    }

    private static func floodCleanupInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Initial cleanup", unit: .money),
            AtlasLabField(label: "Dehumidifier rental", unit: .money)
        )
    }

    private static func floodCleanupChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: values.duration ?? 0),
        ]
    }

    private static func floodCleanupGuide() -> String {
        "Check each month the rental is active for a cash shortfall."
    }
}
