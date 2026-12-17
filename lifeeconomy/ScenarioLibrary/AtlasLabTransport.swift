enum AtlasLabTransport {
    static let presets: [AtlasLabPreset] = [
        transitInsteadOfDrivingPreset(),
        carRepairPreset(),
        bikeCommutePreset(),
        newCarInsurancePremiumPreset(),
        longerCommutePreset(),
        parkingBecomesFreePreset(),
        carSharingPreset(),
        electricChargingSetupPreset(),
        replaceTiresPreset(),
        temporaryCarRentalPreset(),
        sellASecondCarPreset(),
        trainPassRefundPreset(),
        schoolRunRidesharePreset(),
        vehicleRegistrationPreset(),
    ]

    private static func transitInsteadOfDrivingPreset() -> AtlasLabPreset {
        let inputs = transitInsteadOfDrivingInputs()
        return AtlasLabPreset(
            id: "transport.transit-instead-of-driving", category: .transport,
            title: "Transit instead of driving", summary: "Swap recurring driving costs for a transit pass.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: transitInsteadOfDrivingGuide(), changes: { values in transitInsteadOfDrivingChanges(values) }
        )
    }

    private static func transitInsteadOfDrivingInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly driving costs removed", unit: .money),
            AtlasLabField(label: "Monthly transit pass", unit: .money)
        )
    }

    private static func transitInsteadOfDrivingChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(-values.first)),
            AtlasLabChange(.expense(.transport), .dollars(values.second)),
        ]
    }

    private static func transitInsteadOfDrivingGuide() -> String {
        "Subtract only the driving costs that actually disappear, such as fuel or parking."
    }

    private static func carRepairPreset() -> AtlasLabPreset {
        let inputs = carRepairInputs()
        return AtlasLabPreset(
            id: "transport.car-repair", category: .transport,
            title: "Car repair", summary: "Cover a repair and the transport you need while the car is away.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: carRepairGuide(), changes: { values in carRepairChanges(values) }
        )
    }

    private static func carRepairInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Repair quote", unit: .money),
            AtlasLabField(label: "Temporary transport", unit: .money)
        )
    }

    private static func carRepairChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.transport), .dollars(values.second), duration: 1),
        ]
    }

    private static func carRepairGuide() -> String {
        "Check the first month's balance even if some of the repair may be reimbursed later."
    }

    private static func bikeCommutePreset() -> AtlasLabPreset {
        let inputs = bikeCommuteInputs()
        return AtlasLabPreset(
            id: "transport.bike-commute", category: .transport,
            title: "Bike commute", summary: "Pay for the bike before commuting savings begin.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: bikeCommuteGuide(), changes: { values in bikeCommuteChanges(values) }
        )
    }

    private static func bikeCommuteInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Bike and lock", unit: .money),
            AtlasLabField(label: "Monthly commute savings", unit: .money)
        )
    }

    private static func bikeCommuteChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.transport), .dollars(-values.second), offset: values.delay ?? 0),
        ]
    }

    private static func bikeCommuteGuide() -> String {
        "Use the break-even month to judge whether the upfront purchase fits your cash plan."
    }

    private static func newCarInsurancePremiumPreset() -> AtlasLabPreset {
        let inputs = newCarInsurancePremiumInputs()
        return AtlasLabPreset(
            id: "transport.new-car-insurance-premium", category: .transport,
            title: "New car insurance premium", summary: "Compare a higher auto premium with the policy change fee.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: newCarInsurancePremiumGuide(), changes: { values in newCarInsurancePremiumChanges(values) }
        )
    }

    private static func newCarInsurancePremiumInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly premium increase", unit: .money),
            AtlasLabField(label: "Policy service charge", unit: .money)
        )
    }

    private static func newCarInsurancePremiumChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first)),
            AtlasLabChange(.expense(.transport), .dollars(values.second), duration: 1),
        ]
    }

    private static func newCarInsurancePremiumGuide() -> String {
        "Use the monthly difference between the new and old quotes, including coverage changes."
    }

    private static func longerCommutePreset() -> AtlasLabPreset {
        let inputs = longerCommuteInputs()
        return AtlasLabPreset(
            id: "transport.longer-commute", category: .transport,
            title: "Longer commute", summary: "Test the fuel and toll cost of a longer route.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: longerCommuteGuide(), changes: { values in longerCommuteChanges(values) }
        )
    }

    private static func longerCommuteInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Extra monthly fuel", unit: .money),
            AtlasLabField(label: "New monthly tolls", unit: .money)
        )
    }

    private static func longerCommuteChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first)),
            AtlasLabChange(.expense(.transport), .dollars(values.second)),
        ]
    }

    private static func longerCommuteGuide() -> String {
        "Estimate tolls from your actual commuting days and flag routes with variable pricing."
    }

    private static func parkingBecomesFreePreset() -> AtlasLabPreset {
        let inputs = parkingBecomesFreeInputs()
        return AtlasLabPreset(
            id: "transport.parking-becomes-free", category: .transport,
            title: "Parking becomes free", summary: "Remove an existing parking bill and cover the last leg by transit.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: parkingBecomesFreeGuide(), changes: { values in parkingBecomesFreeChanges(values) }
        )
    }

    private static func parkingBecomesFreeInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly parking removed", unit: .money),
            AtlasLabField(label: "Extra monthly transit", unit: .money)
        )
    }

    private static func parkingBecomesFreeChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(-values.first)),
            AtlasLabChange(.expense(.transport), .dollars(values.second)),
        ]
    }

    private static func parkingBecomesFreeGuide() -> String {
        "Check whether the cheaper arrangement still works on weekends and late shifts."
    }

    private static func carSharingPreset() -> AtlasLabPreset {
        let inputs = carSharingInputs()
        return AtlasLabPreset(
            id: "transport.car-sharing", category: .transport,
            title: "Car sharing", summary: "Replace existing car costs with pay-per-use transport.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: carSharingGuide(), changes: { values in carSharingChanges(values) }
        )
    }

    private static func carSharingInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly car costs removed", unit: .money),
            AtlasLabField(label: "Monthly car-share fees", unit: .money)
        )
    }

    private static func carSharingChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(-values.first)),
            AtlasLabChange(.expense(.transport), .dollars(values.second)),
        ]
    }

    private static func carSharingGuide() -> String {
        "Add membership and travel charges together before comparing with the costs you can drop."
    }

    private static func electricChargingSetupPreset() -> AtlasLabPreset {
        let inputs = electricChargingSetupInputs()
        return AtlasLabPreset(
            id: "transport.electric-charging-setup", category: .transport,
            title: "Electric charging setup", summary: "Pay to install charging before saving on transportation.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: electricChargingSetupGuide(), changes: { values in electricChargingSetupChanges(values) }
        )
    }

    private static func electricChargingSetupInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Charger installation", unit: .money),
            AtlasLabField(label: "Monthly fuel savings", unit: .money)
        )
    }

    private static func electricChargingSetupChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.transport), .dollars(-values.second), offset: values.delay ?? 0),
        ]
    }

    private static func electricChargingSetupGuide() -> String {
        "Use net fuel savings after home or public charging costs."
    }

    private static func replaceTiresPreset() -> AtlasLabPreset {
        let inputs = replaceTiresInputs()
        return AtlasLabPreset(
            id: "transport.replace-tires", category: .transport,
            title: "Replace tires", summary: "Include the tires and wheel alignment in the same forecast month.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: replaceTiresGuide(), changes: { values in replaceTiresChanges(values) }
        )
    }

    private static func replaceTiresInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Tire and fitting bill", unit: .money),
            AtlasLabField(label: "Alignment charge", unit: .money)
        )
    }

    private static func replaceTiresChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.transport), .dollars(values.second), duration: 1),
        ]
    }

    private static func replaceTiresGuide() -> String {
        "Ask whether mounting, disposal and balancing are already included in the first amount."
    }

    private static func temporaryCarRentalPreset() -> AtlasLabPreset {
        let inputs = temporaryCarRentalInputs()
        return AtlasLabPreset(
            id: "transport.temporary-car-rental", category: .transport,
            title: "Temporary car rental", summary: "Add temporary rental costs for a set period.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: temporaryCarRentalGuide(), changes: { values in temporaryCarRentalChanges(values) }
        )
    }

    private static func temporaryCarRentalInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Rental cost per month", unit: .money),
            AtlasLabField(label: "Months needed", unit: .months)
        )
    }

    private static func temporaryCarRentalChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first), duration: values.second),
        ]
    }

    private static func temporaryCarRentalGuide() -> String {
        "Confirm the expected return date before choosing how many months to model."
    }

    private static func sellASecondCarPreset() -> AtlasLabPreset {
        let inputs = sellASecondCarInputs()
        return AtlasLabPreset(
            id: "transport.sell-a-second-car", category: .transport,
            title: "Sell a second car", summary: "Add sale proceeds and then remove the costs of keeping the spare car.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: sellASecondCarGuide(), changes: { values in sellASecondCarChanges(values) }
        )
    }

    private static func sellASecondCarInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Sale proceeds", unit: .money),
            AtlasLabField(label: "Monthly running costs removed", unit: .money)
        )
    }

    private static func sellASecondCarChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.transport), .dollars(-values.second), offset: values.delay ?? 0),
        ]
    }

    private static func sellASecondCarGuide() -> String {
        "Use expected proceeds after transaction costs and subtract only bills that will stop."
    }

    private static func trainPassRefundPreset() -> AtlasLabPreset {
        let inputs = trainPassRefundInputs()
        return AtlasLabPreset(
            id: "transport.train-pass-refund", category: .transport,
            title: "Train pass refund", summary: "Compare replacing a pass before its refund arrives.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: trainPassRefundGuide(), changes: { values in trainPassRefundChanges(values) }
        )
    }

    private static func trainPassRefundInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Refund", unit: .money),
            AtlasLabField(label: "Replacement tickets", unit: .money)
        )
    }

    private static func trainPassRefundChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first), offset: values.delay ?? 0, duration: 1),
            AtlasLabChange(.expense(.transport), .dollars(values.second), duration: 1),
        ]
    }

    private static func trainPassRefundGuide() -> String {
        "Check that the refund is payable after any cancellation or handling fees."
    }

    private static func schoolRunRidesharePreset() -> AtlasLabPreset {
        let inputs = schoolRunRideshareInputs()
        return AtlasLabPreset(
            id: "transport.school-run-rideshare", category: .transport,
            title: "School-run rideshare", summary: "Model an extra set of rides during a temporary schedule.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: schoolRunRideshareGuide(), changes: { values in schoolRunRideshareChanges(values) }
        )
    }

    private static func schoolRunRideshareInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly rideshare charge", unit: .money),
            AtlasLabField(label: "Months required", unit: .months)
        )
    }

    private static func schoolRunRideshareChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first), duration: values.second),
        ]
    }

    private static func schoolRunRideshareGuide() -> String {
        "Count school holidays and other weeks when the rides will not be needed."
    }

    private static func vehicleRegistrationPreset() -> AtlasLabPreset {
        let inputs = vehicleRegistrationInputs()
        return AtlasLabPreset(
            id: "transport.vehicle-registration", category: .transport,
            title: "Vehicle registration", summary: "Budget for registration and a related inspection together.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: vehicleRegistrationGuide(), changes: { values in vehicleRegistrationChanges(values) }
        )
    }

    private static func vehicleRegistrationInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Registration charge", unit: .money),
            AtlasLabField(label: "Inspection charge", unit: .money)
        )
    }

    private static func vehicleRegistrationChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.transport), .dollars(values.second), duration: 1),
        ]
    }

    private static func vehicleRegistrationGuide() -> String {
        "Check whether the fees fall in the same statement month before setting the start."
    }
}
