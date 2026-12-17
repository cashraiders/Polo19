enum AtlasLabFamily {
    static let presets: [AtlasLabPreset] = [
        childcareStartsPreset(),
        afterSchoolProgramPreset(),
        holidayChildcarePreset(),
        familySupportPaymentPreset(),
        newBabyBudgetPreset(),
        splitHouseholdBillsPreset(),
        schoolUniformAndSuppliesPreset(),
        familyMemberMovesInPreset(),
        familyMemberMovesOutPreset(),
        elderCareChangePreset(),
        parentReturnsToWorkPreset(),
        summerCampPreset(),
        sharedCustodyTravelPreset(),
        familyCelebrationPreset(),
    ]

    private static func childcareStartsPreset() -> AtlasLabPreset {
        let inputs = childcareStartsInputs()
        return AtlasLabPreset(
            id: "family.childcare-starts", category: .family,
            title: "Childcare starts", summary: "Add regular childcare and the first payment due at enrollment.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: childcareStartsGuide(), changes: { values in childcareStartsChanges(values) }
        )
    }

    private static func childcareStartsInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly childcare", unit: .money),
            AtlasLabField(label: "Enrollment deposit", unit: .money)
        )
    }

    private static func childcareStartsChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func childcareStartsGuide() -> String {
        "Ask whether the deposit will later be credited against care."
    }

    private static func afterSchoolProgramPreset() -> AtlasLabPreset {
        let inputs = afterSchoolProgramInputs()
        return AtlasLabPreset(
            id: "family.after-school-program", category: .family,
            title: "After-school program", summary: "Add an after-school program and its first month's fees.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: afterSchoolProgramGuide(), changes: { values in afterSchoolProgramChanges(values) }
        )
    }

    private static func afterSchoolProgramInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly tuition", unit: .money),
            AtlasLabField(label: "Supplies and enrollment", unit: .money)
        )
    }

    private static func afterSchoolProgramChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func afterSchoolProgramGuide() -> String {
        "Check whether payments continue during school holidays."
    }

    private static func holidayChildcarePreset() -> AtlasLabPreset {
        let inputs = holidayChildcareInputs()
        return AtlasLabPreset(
            id: "family.holiday-childcare", category: .family,
            title: "Holiday childcare", summary: "Add temporary care over a school break.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: holidayChildcareGuide(), changes: { values in holidayChildcareChanges(values) }
        )
    }

    private static func holidayChildcareInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly care cost", unit: .money),
            AtlasLabField(label: "Months needed", unit: .months)
        )
    }

    private static func holidayChildcareChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: values.second),
        ]
    }

    private static func holidayChildcareGuide() -> String {
        "Count only the periods that regular childcare or school does not cover."
    }

    private static func familySupportPaymentPreset() -> AtlasLabPreset {
        let inputs = familySupportPaymentInputs()
        return AtlasLabPreset(
            id: "family.family-support-payment", category: .family,
            title: "Family support payment", summary: "Forecast regular support plus an extra first-month transfer.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: familySupportPaymentGuide(), changes: { values in familySupportPaymentChanges(values) }
        )
    }

    private static func familySupportPaymentInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly support", unit: .money),
            AtlasLabField(label: "One-time transfer", unit: .money)
        )
    }

    private static func familySupportPaymentChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func familySupportPaymentGuide() -> String {
        "Choose a horizon that matches how long you expect to make the ongoing payments."
    }

    private static func newBabyBudgetPreset() -> AtlasLabPreset {
        let inputs = newBabyBudgetInputs()
        return AtlasLabPreset(
            id: "family.new-baby-budget", category: .family,
            title: "New baby budget", summary: "Add everyday supplies and the initial household purchases.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: newBabyBudgetGuide(), changes: { values in newBabyBudgetChanges(values) }
        )
    }

    private static func newBabyBudgetInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly supplies", unit: .money),
            AtlasLabField(label: "Cot and initial supplies", unit: .money)
        )
    }

    private static func newBabyBudgetChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first)),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func newBabyBudgetGuide() -> String {
        "Enter only equipment you still need to buy before comparing monthly costs."
    }

    private static func splitHouseholdBillsPreset() -> AtlasLabPreset {
        let inputs = splitHouseholdBillsInputs()
        return AtlasLabPreset(
            id: "family.split-household-bills", category: .family,
            title: "Split household bills", summary: "Replace part of the shared budget with bills you pay directly.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: splitHouseholdBillsGuide(), changes: { values in splitHouseholdBillsChanges(values) }
        )
    }

    private static func splitHouseholdBillsInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly shared expenses removed", unit: .money),
            AtlasLabField(label: "New direct payments", unit: .money)
        )
    }

    private static func splitHouseholdBillsChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(-values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second)),
        ]
    }

    private static func splitHouseholdBillsGuide() -> String {
        "Verify which bills move to your name and which ones are still shared."
    }

    private static func schoolUniformAndSuppliesPreset() -> AtlasLabPreset {
        let inputs = schoolUniformAndSuppliesInputs()
        return AtlasLabPreset(
            id: "family.school-uniform-and-supplies", category: .family,
            title: "School uniform and supplies", summary: "Include school supplies and uniform costs in the same month.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: schoolUniformAndSuppliesGuide(), changes: { values in schoolUniformAndSuppliesChanges(values) }
        )
    }

    private static func schoolUniformAndSuppliesInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Uniform cost", unit: .money),
            AtlasLabField(label: "School materials", unit: .money)
        )
    }

    private static func schoolUniformAndSuppliesChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func schoolUniformAndSuppliesGuide() -> String {
        "Check what can carry over from the previous school year before setting the amounts."
    }

    private static func familyMemberMovesInPreset() -> AtlasLabPreset {
        let inputs = familyMemberMovesInInputs()
        return AtlasLabPreset(
            id: "family.family-member-moves-in", category: .family,
            title: "Family member moves in", summary: "Add household food costs and one-time room preparation.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: familyMemberMovesInGuide(), changes: { values in familyMemberMovesInChanges(values) }
        )
    }

    private static func familyMemberMovesInInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly food increase", unit: .money),
            AtlasLabField(label: "Room preparation", unit: .money)
        )
    }

    private static func familyMemberMovesInChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.food), .dollars(values.first)),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func familyMemberMovesInGuide() -> String {
        "Estimate groceries separately from household items already in the room."
    }

    private static func familyMemberMovesOutPreset() -> AtlasLabPreset {
        let inputs = familyMemberMovesOutInputs()
        return AtlasLabPreset(
            id: "family.family-member-moves-out", category: .family,
            title: "Family member moves out", summary: "Pay moving support before ongoing grocery costs fall.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: familyMemberMovesOutGuide(), changes: { values in familyMemberMovesOutChanges(values) }
        )
    }

    private static func familyMemberMovesOutInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly grocery savings", unit: .money),
            AtlasLabField(label: "Moving support", unit: .money)
        )
    }

    private static func familyMemberMovesOutChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.food), .dollars(-values.first), offset: values.delay ?? 0),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func familyMemberMovesOutGuide() -> String {
        "Look for the month when lower grocery spending offsets the moving support."
    }

    private static func elderCareChangePreset() -> AtlasLabPreset {
        let inputs = elderCareChangeInputs()
        return AtlasLabPreset(
            id: "family.elder-care-change", category: .family,
            title: "Elder care change", summary: "Compare an ongoing care expense with the initial equipment bill.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: elderCareChangeGuide(), changes: { values in elderCareChangeChanges(values) }
        )
    }

    private static func elderCareChangeInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly care costs", unit: .money),
            AtlasLabField(label: "Equipment and setup", unit: .money)
        )
    }

    private static func elderCareChangeChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first)),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func elderCareChangeGuide() -> String {
        "Check which new supplies are covered by the service and which you need to buy."
    }

    private static func parentReturnsToWorkPreset() -> AtlasLabPreset {
        let inputs = parentReturnsToWorkInputs()
        return AtlasLabPreset(
            id: "family.parent-returns-to-work", category: .family,
            title: "Parent returns to work", summary: "Put incremental take-home pay and childcare in the same plan.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: parentReturnsToWorkGuide(), changes: { values in parentReturnsToWorkChanges(values) }
        )
    }

    private static func parentReturnsToWorkInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Added take-home pay", unit: .money),
            AtlasLabField(label: "Added childcare cost", unit: .money)
        )
    }

    private static func parentReturnsToWorkChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second)),
        ]
    }

    private static func parentReturnsToWorkGuide() -> String {
        "Add commuting and other work costs to your base budget if they will change too."
    }

    private static func summerCampPreset() -> AtlasLabPreset {
        let inputs = summerCampInputs()
        return AtlasLabPreset(
            id: "family.summer-camp", category: .family,
            title: "Summer camp", summary: "Compare the first payment for camp plus related travel and gear.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: summerCampGuide(), changes: { values in summerCampChanges(values) }
        )
    }

    private static func summerCampInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Camp tuition", unit: .money),
            AtlasLabField(label: "Transport and gear", unit: .money)
        )
    }

    private static func summerCampChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.transport), .dollars(values.second), duration: 1),
        ]
    }

    private static func summerCampGuide() -> String {
        "Check whether a deposit was already paid so the full tuition is not counted twice."
    }

    private static func sharedCustodyTravelPreset() -> AtlasLabPreset {
        let inputs = sharedCustodyTravelInputs()
        return AtlasLabPreset(
            id: "family.shared-custody-travel", category: .family,
            title: "Shared custody travel", summary: "Forecast recurring travel over a defined period.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: sharedCustodyTravelGuide(), changes: { values in sharedCustodyTravelChanges(values) }
        )
    }

    private static func sharedCustodyTravelInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Added monthly travel", unit: .money),
            AtlasLabField(label: "Extra travel months", unit: .months)
        )
    }

    private static func sharedCustodyTravelChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first), duration: values.second),
        ]
    }

    private static func sharedCustodyTravelGuide() -> String {
        "Set the horizon to include the dates you know and use typical monthly trip costs."
    }

    private static func familyCelebrationPreset() -> AtlasLabPreset {
        let inputs = familyCelebrationInputs()
        return AtlasLabPreset(
            id: "family.family-celebration", category: .family,
            title: "Family celebration", summary: "Put venue, food and other expenses in one planned month.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: familyCelebrationGuide(), changes: { values in familyCelebrationChanges(values) }
        )
    }

    private static func familyCelebrationInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Venue and food", unit: .money),
            AtlasLabField(label: "Gifts and extras", unit: .money)
        )
    }

    private static func familyCelebrationChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.food), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.leisure), .dollars(values.second), duration: 1),
        ]
    }

    private static func familyCelebrationGuide() -> String {
        "Identify bills due before the celebration, such as a venue deposit."
    }
}
