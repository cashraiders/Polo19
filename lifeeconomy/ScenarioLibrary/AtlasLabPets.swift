enum AtlasLabPets {
    static let presets: [AtlasLabPreset] = [
        firstMonthWithADogPreset(),
        firstMonthWithACatPreset(),
        routineVetVisitPreset(),
        emergencyVeterinaryBillPreset(),
        petInsuranceSignupPreset(),
        petInsuranceReimbursementPreset(),
        boardingDuringATripPreset(),
        petFriendlyApartmentPreset(),
        dogWalkerPreset(),
        recurringPetMedicationPreset(),
        groomingPlanPreset(),
        petTrainingClassesPreset(),
        saferPetTransportPreset(),
        specialPetFoodPreset(),
    ]

    private static func firstMonthWithADogPreset() -> AtlasLabPreset {
        let inputs = firstMonthWithADogInputs()
        return AtlasLabPreset(
            id: "pets.first-month-with-a-dog", category: .pets,
            title: "First month with a dog", summary: "Include the starting costs and monthly supplies.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: firstMonthWithADogGuide(), changes: { values in firstMonthWithADogChanges(values) }
        )
    }

    private static func firstMonthWithADogInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Setup and adoption", unit: .money),
            AtlasLabField(label: "Monthly pet spending", unit: .money)
        )
    }

    private static func firstMonthWithADogChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second)),
        ]
    }

    private static func firstMonthWithADogGuide() -> String {
        "Estimate food and ongoing care separately from the supplies you can buy once."
    }

    private static func firstMonthWithACatPreset() -> AtlasLabPreset {
        let inputs = firstMonthWithACatInputs()
        return AtlasLabPreset(
            id: "pets.first-month-with-a-cat", category: .pets,
            title: "First month with a cat", summary: "Plan essentials for a cat and its recurring costs.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: firstMonthWithACatGuide(), changes: { values in firstMonthWithACatChanges(values) }
        )
    }

    private static func firstMonthWithACatInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Adoption and supplies", unit: .money),
            AtlasLabField(label: "Monthly litter and food", unit: .money)
        )
    }

    private static func firstMonthWithACatChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second)),
        ]
    }

    private static func firstMonthWithACatGuide() -> String {
        "Check whether an adoption fee already covers initial care or equipment."
    }

    private static func routineVetVisitPreset() -> AtlasLabPreset {
        let inputs = routineVetVisitInputs()
        return AtlasLabPreset(
            id: "pets.routine-vet-visit", category: .pets,
            title: "Routine vet visit", summary: "Budget for a routine appointment and optional testing from your quote.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: routineVetVisitGuide(), changes: { values in routineVetVisitChanges(values) }
        )
    }

    private static func routineVetVisitInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Exam and vaccines", unit: .money),
            AtlasLabField(label: "Lab work", unit: .money)
        )
    }

    private static func routineVetVisitChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func routineVetVisitGuide() -> String {
        "Replace estimates with the planned exam and testing prices if you have them."
    }

    private static func emergencyVeterinaryBillPreset() -> AtlasLabPreset {
        let inputs = emergencyVeterinaryBillInputs()
        return AtlasLabPreset(
            id: "pets.emergency-veterinary-bill", category: .pets,
            title: "Emergency veterinary bill", summary: "Put treatment and its follow-up in separate payments.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: emergencyVeterinaryBillGuide(), changes: { values in emergencyVeterinaryBillChanges(values) }
        )
    }

    private static func emergencyVeterinaryBillInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Urgent treatment", unit: .money),
            AtlasLabField(label: "Follow-up appointment", unit: .money)
        )
    }

    private static func emergencyVeterinaryBillChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func emergencyVeterinaryBillGuide() -> String {
        "Look at cash after the initial treatment, before any follow-up payment is due."
    }

    private static func petInsuranceSignupPreset() -> AtlasLabPreset {
        let inputs = petInsuranceSignupInputs()
        return AtlasLabPreset(
            id: "pets.pet-insurance-signup", category: .pets,
            title: "Pet insurance signup", summary: "Add a pet insurance premium and policy charge.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: petInsuranceSignupGuide(), changes: { values in petInsuranceSignupChanges(values) }
        )
    }

    private static func petInsuranceSignupInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly premium", unit: .money),
            AtlasLabField(label: "Initial policy fee", unit: .money)
        )
    }

    private static func petInsuranceSignupChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func petInsuranceSignupGuide() -> String {
        "Check when coverage starts before assuming the premium will cover an upcoming bill."
    }

    private static func petInsuranceReimbursementPreset() -> AtlasLabPreset {
        let inputs = petInsuranceReimbursementInputs()
        return AtlasLabPreset(
            id: "pets.pet-insurance-reimbursement", category: .pets,
            title: "Pet insurance reimbursement", summary: "Pay the invoice before the expected insurance reimbursement.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: petInsuranceReimbursementGuide(), changes: { values in petInsuranceReimbursementChanges(values) }
        )
    }

    private static func petInsuranceReimbursementInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Reimbursement", unit: .money),
            AtlasLabField(label: "Invoice paid upfront", unit: .money)
        )
    }

    private static func petInsuranceReimbursementChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first), offset: values.delay ?? 0, duration: 1),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func petInsuranceReimbursementGuide() -> String {
        "Use the expected eligible amount rather than the full invoice when estimating reimbursement."
    }

    private static func boardingDuringATripPreset() -> AtlasLabPreset {
        let inputs = boardingDuringATripInputs()
        return AtlasLabPreset(
            id: "pets.boarding-during-a-trip", category: .pets,
            title: "Boarding during a trip", summary: "Include boarding costs and both transportation trips.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: boardingDuringATripGuide(), changes: { values in boardingDuringATripChanges(values) }
        )
    }

    private static func boardingDuringATripInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Boarding reservation", unit: .money),
            AtlasLabField(label: "Drop-off and pickup", unit: .money)
        )
    }

    private static func boardingDuringATripChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.transport), .dollars(values.second), duration: 1),
        ]
    }

    private static func boardingDuringATripGuide() -> String {
        "Check whether a deposit is charged in an earlier month than the actual stay."
    }

    private static func petFriendlyApartmentPreset() -> AtlasLabPreset {
        let inputs = petFriendlyApartmentInputs()
        return AtlasLabPreset(
            id: "pets.pet-friendly-apartment", category: .pets,
            title: "Pet-friendly apartment", summary: "Compare ongoing pet rent and the first deposit.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: petFriendlyApartmentGuide(), changes: { values in petFriendlyApartmentChanges(values) }
        )
    }

    private static func petFriendlyApartmentInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Pet rent increase", unit: .money),
            AtlasLabField(label: "Additional deposit", unit: .money)
        )
    }

    private static func petFriendlyApartmentChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.housing), .dollars(values.first)),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func petFriendlyApartmentGuide() -> String {
        "Determine which amounts are refundable before deciding how much cash to keep available."
    }

    private static func dogWalkerPreset() -> AtlasLabPreset {
        let inputs = dogWalkerInputs()
        return AtlasLabPreset(
            id: "pets.dog-walker", category: .pets,
            title: "Dog walker", summary: "Add scheduled walking costs for a fixed period.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: dogWalkerGuide(), changes: { values in dogWalkerChanges(values) }
        )
    }

    private static func dogWalkerInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly walking service", unit: .money),
            AtlasLabField(label: "Months of service", unit: .months)
        )
    }

    private static func dogWalkerChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), duration: values.second),
        ]
    }

    private static func dogWalkerGuide() -> String {
        "Estimate the actual number of days the walker will visit."
    }

    private static func recurringPetMedicationPreset() -> AtlasLabPreset {
        let inputs = recurringPetMedicationInputs()
        return AtlasLabPreset(
            id: "pets.recurring-pet-medication", category: .pets,
            title: "Recurring pet medication", summary: "Combine new refill costs with pre-treatment lab work.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: recurringPetMedicationGuide(), changes: { values in recurringPetMedicationChanges(values) }
        )
    }

    private static func recurringPetMedicationInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly medicine", unit: .money),
            AtlasLabField(label: "One-time lab check", unit: .money)
        )
    }

    private static func recurringPetMedicationChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first)),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func recurringPetMedicationGuide() -> String {
        "Check how often you will pay for a refill before translating it to a monthly cost."
    }

    private static func groomingPlanPreset() -> AtlasLabPreset {
        let inputs = groomingPlanInputs()
        return AtlasLabPreset(
            id: "pets.grooming-plan", category: .pets,
            title: "Grooming plan", summary: "Add regular grooming and the first appointment charge.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: groomingPlanGuide(), changes: { values in groomingPlanChanges(values) }
        )
    }

    private static func groomingPlanInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly service charge", unit: .money),
            AtlasLabField(label: "First appointment extras", unit: .money)
        )
    }

    private static func groomingPlanChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func groomingPlanGuide() -> String {
        "Use the typical appointment interval when estimating a monthly budget entry."
    }

    private static func petTrainingClassesPreset() -> AtlasLabPreset {
        let inputs = petTrainingClassesInputs()
        return AtlasLabPreset(
            id: "pets.pet-training-classes", category: .pets,
            title: "Pet training classes", summary: "Pay for initial classes and budget for follow-up sessions.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: true,
            guide: petTrainingClassesGuide(), changes: { values in petTrainingClassesChanges(values) }
        )
    }

    private static func petTrainingClassesInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Initial class package", unit: .money),
            AtlasLabField(label: "Monthly follow-up", unit: .money)
        )
    }

    private static func petTrainingClassesChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), offset: values.delay ?? 0, duration: values.duration ?? 0),
        ]
    }

    private static func petTrainingClassesGuide() -> String {
        "Confirm which follow-ups are included in the initial class price."
    }

    private static func saferPetTransportPreset() -> AtlasLabPreset {
        let inputs = saferPetTransportInputs()
        return AtlasLabPreset(
            id: "pets.safer-pet-transport", category: .pets,
            title: "Safer pet transport", summary: "Buy a carrier or harness and cover a transport charge.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: saferPetTransportGuide(), changes: { values in saferPetTransportChanges(values) }
        )
    }

    private static func saferPetTransportInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Carrier or harness", unit: .money),
            AtlasLabField(label: "Transport fare", unit: .money)
        )
    }

    private static func saferPetTransportChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.transport), .dollars(values.second), duration: 1),
        ]
    }

    private static func saferPetTransportGuide() -> String {
        "Check whether the transport provider charges per trip or per carrier."
    }

    private static func specialPetFoodPreset() -> AtlasLabPreset {
        let inputs = specialPetFoodInputs()
        return AtlasLabPreset(
            id: "pets.special-pet-food", category: .pets,
            title: "Special pet food", summary: "Add the ongoing food difference and initial supplies.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: specialPetFoodGuide(), changes: { values in specialPetFoodChanges(values) }
        )
    }

    private static func specialPetFoodInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Extra food per month", unit: .money),
            AtlasLabField(label: "Starter supplies", unit: .money)
        )
    }

    private static func specialPetFoodChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.food), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func specialPetFoodGuide() -> String {
        "Use the difference from the pet food you will replace, not the full price of both foods."
    }
}
