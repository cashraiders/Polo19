enum AtlasLabUtilities {
    static let presets: [AtlasLabPreset] = [
        winterHeatingPreset(),
        summerCoolingPreset(),
        switchInternetProviderPreset(),
        electricityPriceIncreasePreset(),
        waterLeakBillPreset(),
        payAUtilityDepositPreset(),
        lowerPhonePlanPreset(),
        addASecondPhoneLinePreset(),
        cancelEquipmentRentalPreset(),
        utilityRebatePreset(),
        billingCorrectionPreset(),
        annualServiceFeePreset(),
        renegotiateBundledServicesPreset(),
        replaceEnergyHungryAppliancePreset(),
    ]

    private static func winterHeatingPreset() -> AtlasLabPreset {
        let inputs = winterHeatingInputs()
        return AtlasLabPreset(
            id: "utilities.winter-heating", category: .utilities,
            title: "Winter heating", summary: "Add a seasonal heating increase for a chosen duration.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: winterHeatingGuide(), changes: { values in winterHeatingChanges(values) }
        )
    }

    private static func winterHeatingInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Extra monthly heating", unit: .money),
            AtlasLabField(label: "Cold months", unit: .months)
        )
    }

    private static func winterHeatingChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: values.second),
        ]
    }

    private static func winterHeatingGuide() -> String {
        "Use your winter bill difference to estimate the increase above your regular utilities."
    }

    private static func summerCoolingPreset() -> AtlasLabPreset {
        let inputs = summerCoolingInputs()
        return AtlasLabPreset(
            id: "utilities.summer-cooling", category: .utilities,
            title: "Summer cooling", summary: "Add a temporary rise in electricity use.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: summerCoolingGuide(), changes: { values in summerCoolingChanges(values) }
        )
    }

    private static func summerCoolingInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Extra monthly electricity", unit: .money),
            AtlasLabField(label: "Cooling months", unit: .months)
        )
    }

    private static func summerCoolingChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: values.second),
        ]
    }

    private static func summerCoolingGuide() -> String {
        "Check the number of billing cycles that include heavy cooling."
    }

    private static func switchInternetProviderPreset() -> AtlasLabPreset {
        let inputs = switchInternetProviderInputs()
        return AtlasLabPreset(
            id: "utilities.switch-internet-provider", category: .utilities,
            title: "Switch internet provider", summary: "Pay a connection charge before the monthly reduction starts.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: switchInternetProviderGuide(), changes: { values in switchInternetProviderChanges(values) }
        )
    }

    private static func switchInternetProviderInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly price reduction", unit: .money),
            AtlasLabField(label: "Activation charge", unit: .money)
        )
    }

    private static func switchInternetProviderChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(-values.first), offset: values.delay ?? 0),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func switchInternetProviderGuide() -> String {
        "Include equipment rental in the comparison, and verify the first bill date."
    }

    private static func electricityPriceIncreasePreset() -> AtlasLabPreset {
        let inputs = electricityPriceIncreaseInputs()
        return AtlasLabPreset(
            id: "utilities.electricity-price-increase", category: .utilities,
            title: "Electricity price increase", summary: "Compare a percentage rise against your existing essentials budget.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: electricityPriceIncreaseGuide(), changes: { values in electricityPriceIncreaseChanges(values) }
        )
    }

    private static func electricityPriceIncreaseInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Utilities increase", unit: .percent),
            AtlasLabField(label: "Months at higher rate", unit: .months)
        )
    }

    private static func electricityPriceIncreaseChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .percent(values.first, of: .expense(.essentials)), duration: values.second),
        ]
    }

    private static func electricityPriceIncreaseGuide() -> String {
        "If your essentials category is broader than electricity, enter the equivalent share of that category."
    }

    private static func waterLeakBillPreset() -> AtlasLabPreset {
        let inputs = waterLeakBillInputs()
        return AtlasLabPreset(
            id: "utilities.water-leak-bill", category: .utilities,
            title: "Water leak bill", summary: "Compare the surprise water bill and the plumber's visit.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: waterLeakBillGuide(), changes: { values in waterLeakBillChanges(values) }
        )
    }

    private static func waterLeakBillInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Higher water bill", unit: .money),
            AtlasLabField(label: "Callout charge", unit: .money)
        )
    }

    private static func waterLeakBillChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func waterLeakBillGuide() -> String {
        "Check whether the callout goes to a separate statement or the same month."
    }

    private static func payAUtilityDepositPreset() -> AtlasLabPreset {
        let inputs = payAUtilityDepositInputs()
        return AtlasLabPreset(
            id: "utilities.pay-a-utility-deposit", category: .utilities,
            title: "Pay a utility deposit", summary: "Pay a deposit to switch to a lower regular bill.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: payAUtilityDepositGuide(), changes: { values in payAUtilityDepositChanges(values) }
        )
    }

    private static func payAUtilityDepositInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Service deposit", unit: .money),
            AtlasLabField(label: "Monthly utility reduction", unit: .money)
        )
    }

    private static func payAUtilityDepositChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(-values.second), offset: values.delay ?? 0),
        ]
    }

    private static func payAUtilityDepositGuide() -> String {
        "Compare the deposit with charges you expect to avoid and check when it may be returned."
    }

    private static func lowerPhonePlanPreset() -> AtlasLabPreset {
        let inputs = lowerPhonePlanInputs()
        return AtlasLabPreset(
            id: "utilities.lower-phone-plan", category: .utilities,
            title: "Lower phone plan", summary: "Factor in a cancellation charge when switching phone plans.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: lowerPhonePlanGuide(), changes: { values in lowerPhonePlanChanges(values) }
        )
    }

    private static func lowerPhonePlanInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly savings", unit: .money),
            AtlasLabField(label: "Cancellation charge", unit: .money)
        )
    }

    private static func lowerPhonePlanChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(-values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func lowerPhonePlanGuide() -> String {
        "Check whether the first bill includes overlapping service or a prorated old plan."
    }

    private static func addASecondPhoneLinePreset() -> AtlasLabPreset {
        let inputs = addASecondPhoneLineInputs()
        return AtlasLabPreset(
            id: "utilities.add-a-second-phone-line", category: .utilities,
            title: "Add a second phone line", summary: "Add service costs plus the first bill's setup charge.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: addASecondPhoneLineGuide(), changes: { values in addASecondPhoneLineChanges(values) }
        )
    }

    private static func addASecondPhoneLineInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly line charge", unit: .money),
            AtlasLabField(label: "Activation and SIM", unit: .money)
        )
    }

    private static func addASecondPhoneLineChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func addASecondPhoneLineGuide() -> String {
        "Check recurring device payments separately from the cost of the new line."
    }

    private static func cancelEquipmentRentalPreset() -> AtlasLabPreset {
        let inputs = cancelEquipmentRentalInputs()
        return AtlasLabPreset(
            id: "utilities.cancel-equipment-rental", category: .utilities,
            title: "Cancel equipment rental", summary: "Buy your own router or similar equipment to drop a recurring fee.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: cancelEquipmentRentalGuide(), changes: { values in cancelEquipmentRentalChanges(values) }
        )
    }

    private static func cancelEquipmentRentalInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly fee removed", unit: .money),
            AtlasLabField(label: "Replacement equipment", unit: .money)
        )
    }

    private static func cancelEquipmentRentalChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(-values.first), offset: values.delay ?? 0),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func cancelEquipmentRentalGuide() -> String {
        "Verify that the provider accepts your equipment and when the old rental will end."
    }

    private static func utilityRebatePreset() -> AtlasLabPreset {
        let inputs = utilityRebateInputs()
        return AtlasLabPreset(
            id: "utilities.utility-rebate", category: .utilities,
            title: "Utility rebate", summary: "Pay upfront and schedule a later rebate.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: utilityRebateGuide(), changes: { values in utilityRebateChanges(values) }
        )
    }

    private static func utilityRebateInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Expected rebate", unit: .money),
            AtlasLabField(label: "Upgrade costs", unit: .money)
        )
    }

    private static func utilityRebateChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first), offset: values.delay ?? 0, duration: 1),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func utilityRebateGuide() -> String {
        "Check cash before the rebate arrives and try a longer delay if processing is uncertain."
    }

    private static func billingCorrectionPreset() -> AtlasLabPreset {
        let inputs = billingCorrectionInputs()
        return AtlasLabPreset(
            id: "utilities.billing-correction", category: .utilities,
            title: "Billing correction", summary: "Add a credit while testing a higher ongoing bill.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: billingCorrectionGuide(), changes: { values in billingCorrectionChanges(values) }
        )
    }

    private static func billingCorrectionInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "One-time credit", unit: .money),
            AtlasLabField(label: "Corrected monthly rate increase", unit: .money)
        )
    }

    private static func billingCorrectionChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second)),
        ]
    }

    private static func billingCorrectionGuide() -> String {
        "Keep the credit separate so it does not hide the increase in later months."
    }

    private static func annualServiceFeePreset() -> AtlasLabPreset {
        let inputs = annualServiceFeeInputs()
        return AtlasLabPreset(
            id: "utilities.annual-service-fee", category: .utilities,
            title: "Annual service fee", summary: "Compare a recurring annual charge with a monthly discount.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: annualServiceFeeGuide(), changes: { values in annualServiceFeeChanges(values) }
        )
    }

    private static func annualServiceFeeInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Annual charge", unit: .money),
            AtlasLabField(label: "Monthly bill reduction", unit: .money)
        )
    }

    private static func annualServiceFeeChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), interval: 12),
            AtlasLabChange(.expense(.essentials), .dollars(-values.second), offset: values.delay ?? 0),
        ]
    }

    private static func annualServiceFeeGuide() -> String {
        "Extend the forecast long enough to see whether the regular discount covers the fee."
    }

    private static func renegotiateBundledServicesPreset() -> AtlasLabPreset {
        let inputs = renegotiateBundledServicesInputs()
        return AtlasLabPreset(
            id: "utilities.renegotiate-bundled-services", category: .utilities,
            title: "Renegotiate bundled services", summary: "Test a temporary reduction from renegotiating bundled utilities.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: renegotiateBundledServicesGuide(), changes: { values in renegotiateBundledServicesChanges(values) }
        )
    }

    private static func renegotiateBundledServicesInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly savings", unit: .money),
            AtlasLabField(label: "Price guarantee months", unit: .months)
        )
    }

    private static func renegotiateBundledServicesChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(-values.first), duration: values.second),
        ]
    }

    private static func renegotiateBundledServicesGuide() -> String {
        "Expand the first month after the guarantee to check the return to your original bill."
    }

    private static func replaceEnergyHungryAppliancePreset() -> AtlasLabPreset {
        let inputs = replaceEnergyHungryApplianceInputs()
        return AtlasLabPreset(
            id: "utilities.replace-energy-hungry-appliance", category: .utilities,
            title: "Replace energy-hungry appliance", summary: "Compare an upfront appliance cost with reduced bills later.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: replaceEnergyHungryApplianceGuide(), changes: { values in replaceEnergyHungryApplianceChanges(values) }
        )
    }

    private static func replaceEnergyHungryApplianceInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Purchase and delivery", unit: .money),
            AtlasLabField(label: "Monthly utility savings", unit: .money)
        )
    }

    private static func replaceEnergyHungryApplianceChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(-values.second), offset: values.delay ?? 0),
        ]
    }

    private static func replaceEnergyHungryApplianceGuide() -> String {
        "Estimate the utility savings using current usage, especially if the old device runs infrequently."
    }
}
