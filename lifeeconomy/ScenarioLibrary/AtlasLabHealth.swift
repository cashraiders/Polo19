enum AtlasLabHealth {
    static let presets: [AtlasLabPreset] = [
        newMonthlyPremiumPreset(),
        dentalBillInInstallmentsPreset(),
        replacePrescriptionGlassesPreset(),
        physiotherapyAppointmentsPreset(),
        medicationPriceChangePreset(),
        familyCoverageEnrollmentPreset(),
        healthExpenseReimbursementPreset(),
        visionCoverageEndsPreset(),
        orthodonticDownPaymentPreset(),
        hearingDeviceReplacementPreset(),
        homeSupportVisitsPreset(),
        medicalTravelPreset(),
        specialistFollowUpsPreset(),
        disabilityBenefitDelayPreset(),
    ]

    private static func newMonthlyPremiumPreset() -> AtlasLabPreset {
        let inputs = newMonthlyPremiumInputs()
        return AtlasLabPreset(
            id: "health.new-monthly-premium", category: .health,
            title: "New monthly premium", summary: "Test a higher recurring premium and an initial charge.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: newMonthlyPremiumGuide(), changes: { values in newMonthlyPremiumChanges(values) }
        )
    }

    private static func newMonthlyPremiumInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly premium increase", unit: .money),
            AtlasLabField(label: "Enrollment charge", unit: .money)
        )
    }

    private static func newMonthlyPremiumChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func newMonthlyPremiumGuide() -> String {
        "Compare what comes out of your take-home pay with what you pay separately to avoid counting a premium twice."
    }

    private static func dentalBillInInstallmentsPreset() -> AtlasLabPreset {
        let inputs = dentalBillInInstallmentsInputs()
        return AtlasLabPreset(
            id: "health.dental-bill-in-installments", category: .health,
            title: "Dental bill in installments", summary: "Spread an agreed dental expense across a fixed number of months.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: dentalBillInInstallmentsGuide(), changes: { values in dentalBillInInstallmentsChanges(values) }
        )
    }

    private static func dentalBillInInstallmentsInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly installment", unit: .money),
            AtlasLabField(label: "Number of installments", unit: .months)
        )
    }

    private static func dentalBillInInstallmentsChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: values.second),
        ]
    }

    private static func dentalBillInInstallmentsGuide() -> String {
        "Use the provider's payment schedule and include any last payment that differs from the others."
    }

    private static func replacePrescriptionGlassesPreset() -> AtlasLabPreset {
        let inputs = replacePrescriptionGlassesInputs()
        return AtlasLabPreset(
            id: "health.replace-prescription-glasses", category: .health,
            title: "Replace prescription glasses", summary: "Add the glasses and the exam to one month's budget.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: replacePrescriptionGlassesGuide(), changes: { values in replacePrescriptionGlassesChanges(values) }
        )
    }

    private static func replacePrescriptionGlassesInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Frames and lenses", unit: .money),
            AtlasLabField(label: "Exam charge", unit: .money)
        )
    }

    private static func replacePrescriptionGlassesChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func replacePrescriptionGlassesGuide() -> String {
        "Check which amount your coverage or allowance already pays before entering the costs."
    }

    private static func physiotherapyAppointmentsPreset() -> AtlasLabPreset {
        let inputs = physiotherapyAppointmentsInputs()
        return AtlasLabPreset(
            id: "health.physiotherapy-appointments", category: .health,
            title: "Physiotherapy appointments", summary: "Budget for a planned series of appointments.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: physiotherapyAppointmentsGuide(), changes: { values in physiotherapyAppointmentsChanges(values) }
        )
    }

    private static func physiotherapyAppointmentsInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly appointment cost", unit: .money),
            AtlasLabField(label: "Treatment months", unit: .months)
        )
    }

    private static func physiotherapyAppointmentsChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: values.second),
        ]
    }

    private static func physiotherapyAppointmentsGuide() -> String {
        "Use your expected out-of-pocket share and count months with multiple appointments."
    }

    private static func medicationPriceChangePreset() -> AtlasLabPreset {
        let inputs = medicationPriceChangeInputs()
        return AtlasLabPreset(
            id: "health.medication-price-change", category: .health,
            title: "Medication price change", summary: "Compare higher refill costs and an extra first-month payment.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: medicationPriceChangeGuide(), changes: { values in medicationPriceChangeChanges(values) }
        )
    }

    private static func medicationPriceChangeInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Added monthly cost", unit: .money),
            AtlasLabField(label: "First supply charge", unit: .money)
        )
    }

    private static func medicationPriceChangeChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func medicationPriceChangeGuide() -> String {
        "Check whether the first supply is already part of the monthly refill cost."
    }

    private static func familyCoverageEnrollmentPreset() -> AtlasLabPreset {
        let inputs = familyCoverageEnrollmentInputs()
        return AtlasLabPreset(
            id: "health.family-coverage-enrollment", category: .health,
            title: "Family coverage enrollment", summary: "Add coverage for a household member.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: familyCoverageEnrollmentGuide(), changes: { values in familyCoverageEnrollmentChanges(values) }
        )
    }

    private static func familyCoverageEnrollmentInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly coverage premium", unit: .money),
            AtlasLabField(label: "One-time enrollment cost", unit: .money)
        )
    }

    private static func familyCoverageEnrollmentChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func familyCoverageEnrollmentGuide() -> String {
        "Use the household's additional cost after any employer contribution or deduction."
    }

    private static func healthExpenseReimbursementPreset() -> AtlasLabPreset {
        let inputs = healthExpenseReimbursementInputs()
        return AtlasLabPreset(
            id: "health.health-expense-reimbursement", category: .health,
            title: "Health expense reimbursement", summary: "Pay the bill this month and receive the estimated reimbursement later.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: healthExpenseReimbursementGuide(), changes: { values in healthExpenseReimbursementChanges(values) }
        )
    }

    private static func healthExpenseReimbursementInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Reimbursement", unit: .money),
            AtlasLabField(label: "Bill paid upfront", unit: .money)
        )
    }

    private static func healthExpenseReimbursementChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first), offset: values.delay ?? 0, duration: 1),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func healthExpenseReimbursementGuide() -> String {
        "Check whether your cash can cover the full bill before reimbursement."
    }

    private static func visionCoverageEndsPreset() -> AtlasLabPreset {
        let inputs = visionCoverageEndsInputs()
        return AtlasLabPreset(
            id: "health.vision-coverage-ends", category: .health,
            title: "Vision coverage ends", summary: "Add recurring costs and schedule a larger appointment.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: visionCoverageEndsGuide(), changes: { values in visionCoverageEndsChanges(values) }
        )
    }

    private static func visionCoverageEndsInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "New monthly out-of-pocket cost", unit: .money),
            AtlasLabField(label: "Upcoming appointment cost", unit: .money)
        )
    }

    private static func visionCoverageEndsChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func visionCoverageEndsGuide() -> String {
        "Confirm which scheduled visits remain covered before planning out-of-pocket amounts."
    }

    private static func orthodonticDownPaymentPreset() -> AtlasLabPreset {
        let inputs = orthodonticDownPaymentInputs()
        return AtlasLabPreset(
            id: "health.orthodontic-down-payment", category: .health,
            title: "Orthodontic down payment", summary: "Pay an initial amount and start monthly payments afterward.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: orthodonticDownPaymentGuide(), changes: { values in orthodonticDownPaymentChanges(values) }
        )
    }

    private static func orthodonticDownPaymentInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Down payment", unit: .money),
            AtlasLabField(label: "Monthly payment", unit: .money)
        )
    }

    private static func orthodonticDownPaymentChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), offset: values.delay ?? 0),
        ]
    }

    private static func orthodonticDownPaymentGuide() -> String {
        "Compare the down payment with your available cash and verify when installments begin."
    }

    private static func hearingDeviceReplacementPreset() -> AtlasLabPreset {
        let inputs = hearingDeviceReplacementInputs()
        return AtlasLabPreset(
            id: "health.hearing-device-replacement", category: .health,
            title: "Hearing device replacement", summary: "Budget for equipment and the matching setup costs together.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: hearingDeviceReplacementGuide(), changes: { values in hearingDeviceReplacementChanges(values) }
        )
    }

    private static func hearingDeviceReplacementInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Replacement cost", unit: .money),
            AtlasLabField(label: "Fitting and supplies", unit: .money)
        )
    }

    private static func hearingDeviceReplacementChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func hearingDeviceReplacementGuide() -> String {
        "Check the quote for services or supplies that might already be included."
    }

    private static func homeSupportVisitsPreset() -> AtlasLabPreset {
        let inputs = homeSupportVisitsInputs()
        return AtlasLabPreset(
            id: "health.home-support-visits", category: .health,
            title: "Home support visits", summary: "Forecast temporary paid help at home.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: homeSupportVisitsGuide(), changes: { values in homeSupportVisitsChanges(values) }
        )
    }

    private static func homeSupportVisitsInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Added monthly visits", unit: .money),
            AtlasLabField(label: "Months of support", unit: .months)
        )
    }

    private static func homeSupportVisitsChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: values.second),
        ]
    }

    private static func homeSupportVisitsGuide() -> String {
        "Use the full visit cost and run the forecast one month past the final planned visit."
    }

    private static func medicalTravelPreset() -> AtlasLabPreset {
        let inputs = medicalTravelInputs()
        return AtlasLabPreset(
            id: "health.medical-travel", category: .health,
            title: "Medical travel", summary: "Plan separate travel and overnight expenses for an appointment.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: medicalTravelGuide(), changes: { values in medicalTravelChanges(values) }
        )
    }

    private static func medicalTravelInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Return travel", unit: .money),
            AtlasLabField(label: "Accommodation", unit: .money)
        )
    }

    private static func medicalTravelChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.housing), .dollars(values.second), duration: 1),
        ]
    }

    private static func medicalTravelGuide() -> String {
        "Check if the appointment dates require more than the overnight stay you entered."
    }

    private static func specialistFollowUpsPreset() -> AtlasLabPreset {
        let inputs = specialistFollowUpsInputs()
        return AtlasLabPreset(
            id: "health.specialist-follow-ups", category: .health,
            title: "Specialist follow-ups", summary: "Pay for an initial visit and recurring follow-ups.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: specialistFollowUpsGuide(), changes: { values in specialistFollowUpsChanges(values) }
        )
    }

    private static func specialistFollowUpsInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly follow-up cost", unit: .money),
            AtlasLabField(label: "First visit cost", unit: .money)
        )
    }

    private static func specialistFollowUpsChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), offset: values.delay ?? 0),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func specialistFollowUpsGuide() -> String {
        "Choose a horizon that covers your planned follow-up visits and compare the early cash dip."
    }

    private static func disabilityBenefitDelayPreset() -> AtlasLabPreset {
        let inputs = disabilityBenefitDelayInputs()
        return AtlasLabPreset(
            id: "health.disability-benefit-delay", category: .health,
            title: "Disability benefit delay", summary: "Model lower pay while you wait for a benefit payment.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: disabilityBenefitDelayGuide(), changes: { values in disabilityBenefitDelayChanges(values) }
        )
    }

    private static func disabilityBenefitDelayInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly take-home pay missed", unit: .money),
            AtlasLabField(label: "One-time benefit payment", unit: .money)
        )
    }

    private static func disabilityBenefitDelayChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(-values.first), duration: values.delay ?? 0),
            AtlasLabChange(.income, .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func disabilityBenefitDelayGuide() -> String {
        "Check the lowest cash balance before the benefit arrives."
    }
}
