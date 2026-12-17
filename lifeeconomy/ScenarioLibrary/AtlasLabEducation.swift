enum AtlasLabEducation {
    static let presets: [AtlasLabPreset] = [
        eveningCoursePreset(),
        professionalExamPreset(),
        communityCollegeClassesPreset(),
        semesterStudyAbroadPreset(),
        trainingStipendPreset(),
        studentGrantPreset(),
        newTextbooksPreset(),
        onlineCertificatePreset(),
        tutoringPreset(),
        educationCommutePreset(),
        schoolTechnologyPurchasePreset(),
        tuitionInstallmentSwitchPreset(),
        educationReimbursementPreset(),
        internshipRelocationPreset(),
    ]

    private static func eveningCoursePreset() -> AtlasLabPreset {
        let inputs = eveningCourseInputs()
        return AtlasLabPreset(
            id: "education.evening-course", category: .education,
            title: "Evening course", summary: "Plan the tuition and reading materials in the enrollment month.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: eveningCourseGuide(), changes: { values in eveningCourseChanges(values) }
        )
    }

    private static func eveningCourseInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Course fee", unit: .money),
            AtlasLabField(label: "Books and materials", unit: .money)
        )
    }

    private static func eveningCourseChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func eveningCourseGuide() -> String {
        "Check when the tuition and book payments are each due."
    }

    private static func professionalExamPreset() -> AtlasLabPreset {
        let inputs = professionalExamInputs()
        return AtlasLabPreset(
            id: "education.professional-exam", category: .education,
            title: "Professional exam", summary: "Include the exam registration and preparation costs.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: professionalExamGuide(), changes: { values in professionalExamChanges(values) }
        )
    }

    private static func professionalExamInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Registration fee", unit: .money),
            AtlasLabField(label: "Prep materials", unit: .money)
        )
    }

    private static func professionalExamChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func professionalExamGuide() -> String {
        "Verify retake rules before deciding how much extra cash to keep."
    }

    private static func communityCollegeClassesPreset() -> AtlasLabPreset {
        let inputs = communityCollegeClassesInputs()
        return AtlasLabPreset(
            id: "education.community-college-classes", category: .education,
            title: "Community college classes", summary: "Compare tuition installments plus an initial materials bill.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: true,
            guide: communityCollegeClassesGuide(), changes: { values in communityCollegeClassesChanges(values) }
        )
    }

    private static func communityCollegeClassesInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly tuition payment", unit: .money),
            AtlasLabField(label: "First-month materials", unit: .money)
        )
    }

    private static func communityCollegeClassesChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: values.duration ?? 0),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func communityCollegeClassesGuide() -> String {
        "Use the payment count from your enrollment schedule."
    }

    private static func semesterStudyAbroadPreset() -> AtlasLabPreset {
        let inputs = semesterStudyAbroadInputs()
        return AtlasLabPreset(
            id: "education.semester-study-abroad", category: .education,
            title: "Semester study abroad", summary: "Combine temporary rent abroad with travel and registration costs.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: true,
            guide: semesterStudyAbroadGuide(), changes: { values in semesterStudyAbroadChanges(values) }
        )
    }

    private static func semesterStudyAbroadInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly rent increase", unit: .money),
            AtlasLabField(label: "Travel and registration", unit: .money)
        )
    }

    private static func semesterStudyAbroadChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.housing), .dollars(values.first), duration: values.duration ?? 0),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func semesterStudyAbroadGuide() -> String {
        "Look at the first month’s cash before any travel reimbursements or grants arrive."
    }

    private static func trainingStipendPreset() -> AtlasLabPreset {
        let inputs = trainingStipendInputs()
        return AtlasLabPreset(
            id: "education.training-stipend", category: .education,
            title: "Training stipend", summary: "Compare a temporary training stipend against related costs.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: true,
            guide: trainingStipendGuide(), changes: { values in trainingStipendChanges(values) }
        )
    }

    private static func trainingStipendInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly stipend", unit: .money),
            AtlasLabField(label: "Added monthly expenses", unit: .money)
        )
    }

    private static func trainingStipendChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first), duration: values.duration ?? 0),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: values.duration ?? 0),
        ]
    }

    private static func trainingStipendGuide() -> String {
        "Check which costs continue after the stipend ends and budget for them separately."
    }

    private static func studentGrantPreset() -> AtlasLabPreset {
        let inputs = studentGrantInputs()
        return AtlasLabPreset(
            id: "education.student-grant", category: .education,
            title: "Student grant", summary: "Pay tuition before the grant payment clears.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: studentGrantGuide(), changes: { values in studentGrantChanges(values) }
        )
    }

    private static func studentGrantInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Grant payment", unit: .money),
            AtlasLabField(label: "Tuition and fees", unit: .money)
        )
    }

    private static func studentGrantChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first), offset: values.delay ?? 0, duration: 1),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func studentGrantGuide() -> String {
        "Set aside cash for enrollment even if the grant is already approved."
    }

    private static func newTextbooksPreset() -> AtlasLabPreset {
        let inputs = newTextbooksInputs()
        return AtlasLabPreset(
            id: "education.new-textbooks", category: .education,
            title: "New textbooks", summary: "Buy required reading and count a later trade-in credit.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: newTextbooksGuide(), changes: { values in newTextbooksChanges(values) }
        )
    }

    private static func newTextbooksInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Books bought", unit: .money),
            AtlasLabField(label: "Trade-in credit", unit: .money)
        )
    }

    private static func newTextbooksChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: 1),
            AtlasLabChange(.income, .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func newTextbooksGuide() -> String {
        "Use actual resale offers if you are relying on the cash."
    }

    private static func onlineCertificatePreset() -> AtlasLabPreset {
        let inputs = onlineCertificateInputs()
        return AtlasLabPreset(
            id: "education.online-certificate", category: .education,
            title: "Online certificate", summary: "Budget for a subscription-based certificate while you study.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: onlineCertificateGuide(), changes: { values in onlineCertificateChanges(values) }
        )
    }

    private static func onlineCertificateInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly course fee", unit: .money),
            AtlasLabField(label: "Months to finish", unit: .months)
        )
    }

    private static func onlineCertificateChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: values.second),
        ]
    }

    private static func onlineCertificateGuide() -> String {
        "Test a longer finish time if the fee only stops after cancellation."
    }

    private static func tutoringPreset() -> AtlasLabPreset {
        let inputs = tutoringInputs()
        return AtlasLabPreset(
            id: "education.tutoring", category: .education,
            title: "Tutoring", summary: "Add tutoring costs for a chosen period.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: tutoringGuide(), changes: { values in tutoringChanges(values) }
        )
    }

    private static func tutoringInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly tutoring", unit: .money),
            AtlasLabField(label: "Tutoring months", unit: .months)
        )
    }

    private static func tutoringChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: values.second),
        ]
    }

    private static func tutoringGuide() -> String {
        "Count the sessions affected by holidays and school breaks before choosing a monthly amount."
    }

    private static func educationCommutePreset() -> AtlasLabPreset {
        let inputs = educationCommuteInputs()
        return AtlasLabPreset(
            id: "education.education-commute", category: .education,
            title: "Education commute", summary: "Add recurring travel and a one-time equipment bill.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: educationCommuteGuide(), changes: { values in educationCommuteChanges(values) }
        )
    }

    private static func educationCommuteInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly travel pass", unit: .money),
            AtlasLabField(label: "One-time bicycle lock", unit: .money)
        )
    }

    private static func educationCommuteChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first)),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func educationCommuteGuide() -> String {
        "Check for a student discount that would change the travel pass estimate."
    }

    private static func schoolTechnologyPurchasePreset() -> AtlasLabPreset {
        let inputs = schoolTechnologyPurchaseInputs()
        return AtlasLabPreset(
            id: "education.school-technology-purchase", category: .education,
            title: "School technology purchase", summary: "Include the device and any required software charges.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: schoolTechnologyPurchaseGuide(), changes: { values in schoolTechnologyPurchaseChanges(values) }
        )
    }

    private static func schoolTechnologyPurchaseInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Device and warranty", unit: .money),
            AtlasLabField(label: "Initial software cost", unit: .money)
        )
    }

    private static func schoolTechnologyPurchaseChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func schoolTechnologyPurchaseGuide() -> String {
        "Confirm which apps or warranties the school provides before buying them separately."
    }

    private static func tuitionInstallmentSwitchPreset() -> AtlasLabPreset {
        let inputs = tuitionInstallmentSwitchInputs()
        return AtlasLabPreset(
            id: "education.tuition-installment-switch", category: .education,
            title: "Tuition installment switch", summary: "Replace part of an already budgeted tuition payment with installments.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: true,
            guide: tuitionInstallmentSwitchGuide(), changes: { values in tuitionInstallmentSwitchChanges(values) }
        )
    }

    private static func tuitionInstallmentSwitchInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Payment removed this month", unit: .money),
            AtlasLabField(label: "Monthly installments", unit: .money)
        )
    }

    private static func tuitionInstallmentSwitchChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(-values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: values.duration ?? 0),
        ]
    }

    private static func tuitionInstallmentSwitchGuide() -> String {
        "Enter this month's tuition in Essentials first so the removed amount can offset it."
    }

    private static func educationReimbursementPreset() -> AtlasLabPreset {
        let inputs = educationReimbursementInputs()
        return AtlasLabPreset(
            id: "education.education-reimbursement", category: .education,
            title: "Education reimbursement", summary: "Pay for a course and receive a later employer reimbursement.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: educationReimbursementGuide(), changes: { values in educationReimbursementChanges(values) }
        )
    }

    private static func educationReimbursementInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Upfront course payment", unit: .money),
            AtlasLabField(label: "Employer reimbursement", unit: .money)
        )
    }

    private static func educationReimbursementChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.income, .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func educationReimbursementGuide() -> String {
        "Check the employer's submission date and any conditions for receiving reimbursement."
    }

    private static func internshipRelocationPreset() -> AtlasLabPreset {
        let inputs = internshipRelocationInputs()
        return AtlasLabPreset(
            id: "education.internship-relocation", category: .education,
            title: "Internship relocation", summary: "Cover a move before a temporary increase in income.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: true,
            guide: internshipRelocationGuide(), changes: { values in internshipRelocationChanges(values) }
        )
    }

    private static func internshipRelocationInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Moving and travel", unit: .money),
            AtlasLabField(label: "Monthly stipend increase", unit: .money)
        )
    }

    private static func internshipRelocationChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.income, .dollars(values.second), offset: values.delay ?? 0, duration: values.duration ?? 0),
        ]
    }

    private static func internshipRelocationGuide() -> String {
        "Use the cash chart to see whether the stipend is enough to recover the initial expense."
    }
}
