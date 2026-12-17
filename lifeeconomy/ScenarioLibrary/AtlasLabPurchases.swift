enum AtlasLabPurchases {
    static let presets: [AtlasLabPreset] = [
        laptopUpgradePreset(),
        phoneTradeInPreset(),
        usedCarPurchasePreset(),
        vehicleFinancePlanPreset(),
        furnitureInstallmentPlanPreset(),
        replaceAWasherAndDryerPreset(),
        emergencyGeneratorSetupPreset(),
        homeOfficeOverhaulPreset(),
        saveByDelayingPurchasePreset(),
        cashPaymentWithDiscountPreset(),
        mobilityEquipmentPurchasePreset(),
        musicInstrumentUpgradePreset(),
        weddingPhotographyPreset(),
        householdApplianceFinancePreset(),
    ]

    private static func laptopUpgradePreset() -> AtlasLabPreset {
        let inputs = laptopUpgradeInputs()
        return AtlasLabPreset(
            id: "purchases.laptop-upgrade", category: .purchases,
            title: "Laptop upgrade", summary: "Pay for a replacement laptop before counting resale proceeds.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: laptopUpgradeGuide(), changes: { values in laptopUpgradeChanges(values) }
        )
    }

    private static func laptopUpgradeInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "New laptop and warranty", unit: .money),
            AtlasLabField(label: "Sale of old laptop", unit: .money)
        )
    }

    private static func laptopUpgradeChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.income, .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func laptopUpgradeGuide() -> String {
        "Use a realistic resale price and check cash in the month you pay for the new laptop."
    }

    private static func phoneTradeInPreset() -> AtlasLabPreset {
        let inputs = phoneTradeInInputs()
        return AtlasLabPreset(
            id: "purchases.phone-trade-in", category: .purchases,
            title: "Phone trade-in", summary: "Compare the full phone price with a later trade-in credit.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: phoneTradeInGuide(), changes: { values in phoneTradeInChanges(values) }
        )
    }

    private static func phoneTradeInInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Replacement phone", unit: .money),
            AtlasLabField(label: "Trade-in credit", unit: .money)
        )
    }

    private static func phoneTradeInChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.income, .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func phoneTradeInGuide() -> String {
        "Check whether your trade-in comes as cash or statement credit before entering it as income."
    }

    private static func usedCarPurchasePreset() -> AtlasLabPreset {
        let inputs = usedCarPurchaseInputs()
        return AtlasLabPreset(
            id: "purchases.used-car-purchase", category: .purchases,
            title: "Used car purchase", summary: "Put the payment and initial ownership charges in the same month.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: usedCarPurchaseGuide(), changes: { values in usedCarPurchaseChanges(values) }
        )
    }

    private static func usedCarPurchaseInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Vehicle price", unit: .money),
            AtlasLabField(label: "Tax and registration costs", unit: .money)
        )
    }

    private static func usedCarPurchaseChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.transport), .dollars(values.second), duration: 1),
        ]
    }

    private static func usedCarPurchaseGuide() -> String {
        "Check the complete out-the-door price before comparing the purchase with your savings."
    }

    private static func vehicleFinancePlanPreset() -> AtlasLabPreset {
        let inputs = vehicleFinancePlanInputs()
        return AtlasLabPreset(
            id: "purchases.vehicle-finance-plan", category: .purchases,
            title: "Vehicle finance plan", summary: "Compare the upfront payment with subsequent vehicle installments.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: vehicleFinancePlanGuide(), changes: { values in vehicleFinancePlanChanges(values) }
        )
    }

    private static func vehicleFinancePlanInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Down payment", unit: .money),
            AtlasLabField(label: "Monthly installment", unit: .money)
        )
    }

    private static func vehicleFinancePlanChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.transport), .dollars(values.second), offset: values.delay ?? 0),
        ]
    }

    private static func vehicleFinancePlanGuide() -> String {
        "Use the lender's quoted payment and add running costs to your ordinary transport budget."
    }

    private static func furnitureInstallmentPlanPreset() -> AtlasLabPreset {
        let inputs = furnitureInstallmentPlanInputs()
        return AtlasLabPreset(
            id: "purchases.furniture-installment-plan", category: .purchases,
            title: "Furniture installment plan", summary: "Spread a furniture payment over the chosen number of months.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: furnitureInstallmentPlanGuide(), changes: { values in furnitureInstallmentPlanChanges(values) }
        )
    }

    private static func furnitureInstallmentPlanInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly payment", unit: .money),
            AtlasLabField(label: "Number of payments", unit: .months)
        )
    }

    private static func furnitureInstallmentPlanChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: values.second),
        ]
    }

    private static func furnitureInstallmentPlanGuide() -> String {
        "Include any interest or fees in the monthly amount and check the final month."
    }

    private static func replaceAWasherAndDryerPreset() -> AtlasLabPreset {
        let inputs = replaceAWasherAndDryerInputs()
        return AtlasLabPreset(
            id: "purchases.replace-a-washer-and-dryer", category: .purchases,
            title: "Replace a washer and dryer", summary: "Include the purchase and replacement services.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: replaceAWasherAndDryerGuide(), changes: { values in replaceAWasherAndDryerChanges(values) }
        )
    }

    private static func replaceAWasherAndDryerInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Appliances", unit: .money),
            AtlasLabField(label: "Delivery and old-unit removal", unit: .money)
        )
    }

    private static func replaceAWasherAndDryerChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func replaceAWasherAndDryerGuide() -> String {
        "Check whether the quote includes required hoses, fittings and installation."
    }

    private static func emergencyGeneratorSetupPreset() -> AtlasLabPreset {
        let inputs = emergencyGeneratorSetupInputs()
        return AtlasLabPreset(
            id: "purchases.emergency-generator-setup", category: .purchases,
            title: "Emergency generator setup", summary: "Compare equipment and installation costs before purchase.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: emergencyGeneratorSetupGuide(), changes: { values in emergencyGeneratorSetupChanges(values) }
        )
    }

    private static func emergencyGeneratorSetupInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Power equipment", unit: .money),
            AtlasLabField(label: "Installation and supplies", unit: .money)
        )
    }

    private static func emergencyGeneratorSetupChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func emergencyGeneratorSetupGuide() -> String {
        "Use complete installation quotes and check if regular maintenance belongs in your base budget."
    }

    private static func homeOfficeOverhaulPreset() -> AtlasLabPreset {
        let inputs = homeOfficeOverhaulInputs()
        return AtlasLabPreset(
            id: "purchases.home-office-overhaul", category: .purchases,
            title: "Home office overhaul", summary: "Buy new office equipment and account for later resale.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: homeOfficeOverhaulGuide(), changes: { values in homeOfficeOverhaulChanges(values) }
        )
    }

    private static func homeOfficeOverhaulInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Furniture and monitor", unit: .money),
            AtlasLabField(label: "Resale proceeds", unit: .money)
        )
    }

    private static func homeOfficeOverhaulChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.income, .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func homeOfficeOverhaulGuide() -> String {
        "Check the low point in available cash without relying on the resale."
    }

    private static func saveByDelayingPurchasePreset() -> AtlasLabPreset {
        let inputs = saveByDelayingPurchaseInputs()
        return AtlasLabPreset(
            id: "purchases.save-by-delaying-purchase", category: .purchases,
            title: "Save by delaying purchase", summary: "Move a large purchase later and see cash before it comes due.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: saveByDelayingPurchaseGuide(), changes: { values in saveByDelayingPurchaseChanges(values) }
        )
    }

    private static func saveByDelayingPurchaseInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Purchase set for later", unit: .money),
            AtlasLabField(label: "Months to delay", unit: .months)
        )
    }

    private static func saveByDelayingPurchaseChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), offset: values.second, duration: 1),
        ]
    }

    private static func saveByDelayingPurchaseGuide() -> String {
        "Compare month one and the purchase month to see whether the delay preserves enough cash."
    }

    private static func cashPaymentWithDiscountPreset() -> AtlasLabPreset {
        let inputs = cashPaymentWithDiscountInputs()
        return AtlasLabPreset(
            id: "purchases.cash-payment-with-discount", category: .purchases,
            title: "Cash payment with discount", summary: "Compare an immediate purchase with additional one-time charges.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: cashPaymentWithDiscountGuide(), changes: { values in cashPaymentWithDiscountChanges(values) }
        )
    }

    private static func cashPaymentWithDiscountInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Quoted cash price", unit: .money),
            AtlasLabField(label: "Add-on charges", unit: .money)
        )
    }

    private static func cashPaymentWithDiscountChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func cashPaymentWithDiscountGuide() -> String {
        "Include taxes, installation and shipping if those are outside the cash quote."
    }

    private static func mobilityEquipmentPurchasePreset() -> AtlasLabPreset {
        let inputs = mobilityEquipmentPurchaseInputs()
        return AtlasLabPreset(
            id: "purchases.mobility-equipment-purchase", category: .purchases,
            title: "Mobility equipment purchase", summary: "Compare an upfront mobility purchase and recurring maintenance.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: mobilityEquipmentPurchaseGuide(), changes: { values in mobilityEquipmentPurchaseChanges(values) }
        )
    }

    private static func mobilityEquipmentPurchaseInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Equipment and delivery", unit: .money),
            AtlasLabField(label: "Maintenance each month", unit: .money)
        )
    }

    private static func mobilityEquipmentPurchaseChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), offset: values.delay ?? 0),
        ]
    }

    private static func mobilityEquipmentPurchaseGuide() -> String {
        "Check whether maintenance begins under warranty or after it ends."
    }

    private static func musicInstrumentUpgradePreset() -> AtlasLabPreset {
        let inputs = musicInstrumentUpgradeInputs()
        return AtlasLabPreset(
            id: "purchases.music-instrument-upgrade", category: .purchases,
            title: "Music instrument upgrade", summary: "Budget for the purchase and a possible sale later.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: musicInstrumentUpgradeGuide(), changes: { values in musicInstrumentUpgradeChanges(values) }
        )
    }

    private static func musicInstrumentUpgradeInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Instrument price", unit: .money),
            AtlasLabField(label: "Sale of previous instrument", unit: .money)
        )
    }

    private static func musicInstrumentUpgradeChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.income, .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func musicInstrumentUpgradeGuide() -> String {
        "Test a lower resale amount or extend the forecast if the item may take longer to sell."
    }

    private static func weddingPhotographyPreset() -> AtlasLabPreset {
        let inputs = weddingPhotographyInputs()
        return AtlasLabPreset(
            id: "purchases.wedding-photography", category: .purchases,
            title: "Wedding photography", summary: "Plan a booking deposit and schedule the remaining invoice.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: weddingPhotographyGuide(), changes: { values in weddingPhotographyChanges(values) }
        )
    }

    private static func weddingPhotographyInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Booking deposit", unit: .money),
            AtlasLabField(label: "Remaining invoice", unit: .money)
        )
    }

    private static func weddingPhotographyChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.leisure), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.leisure), .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func weddingPhotographyGuide() -> String {
        "Choose a forecast that reaches the final payment deadline."
    }

    private static func householdApplianceFinancePreset() -> AtlasLabPreset {
        let inputs = householdApplianceFinanceInputs()
        return AtlasLabPreset(
            id: "purchases.household-appliance-finance", category: .purchases,
            title: "Household appliance finance", summary: "Compare the setup charge and subsequent installment payments.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: true,
            guide: householdApplianceFinanceGuide(), changes: { values in householdApplianceFinanceChanges(values) }
        )
    }

    private static func householdApplianceFinanceInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Initial setup charge", unit: .money),
            AtlasLabField(label: "Monthly finance payment", unit: .money)
        )
    }

    private static func householdApplianceFinanceChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), offset: values.delay ?? 0, duration: values.duration ?? 0),
        ]
    }

    private static func householdApplianceFinanceGuide() -> String {
        "Compare the full cost of all installments with the advertised one-off purchase price."
    }
}
