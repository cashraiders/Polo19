enum AtlasLabTravel {
    static let presets: [AtlasLabPreset] = [
        weekendTripPreset(),
        flightsBookedEarlyPreset(),
        refundableHotelDepositPreset(),
        passportRenewalPreset(),
        travelInsurancePreset(),
        tripCancelledPreset(),
        roadTripPreset(),
        multiMonthStayPreset(),
        visitFamilyAbroadPreset(),
        vacationSavingsSubstitutionPreset(),
        replaceAFlightPreset(),
        seasonalRailCardPreset(),
        campingEquipmentRentalPreset(),
        workAbroadPayChangePreset(),
    ]

    private static func weekendTripPreset() -> AtlasLabPreset {
        let inputs = weekendTripInputs()
        return AtlasLabPreset(
            id: "travel.weekend-trip", category: .travel,
            title: "Weekend trip", summary: "Include booking expenses and the spending at your destination.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: weekendTripGuide(), changes: { values in weekendTripChanges(values) }
        )
    }

    private static func weekendTripInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Transport and lodging", unit: .money),
            AtlasLabField(label: "Meals and activities", unit: .money)
        )
    }

    private static func weekendTripChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.leisure), .dollars(values.second), duration: 1),
        ]
    }

    private static func weekendTripGuide() -> String {
        "Check whether any bookings are refundable and when the balance is due."
    }

    private static func flightsBookedEarlyPreset() -> AtlasLabPreset {
        let inputs = flightsBookedEarlyInputs()
        return AtlasLabPreset(
            id: "travel.flights-booked-early", category: .travel,
            title: "Flights booked early", summary: "Buy flights now for a trip you schedule later.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: flightsBookedEarlyGuide(), changes: { values in flightsBookedEarlyChanges(values) }
        )
    }

    private static func flightsBookedEarlyInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Airfare paid now", unit: .money),
            AtlasLabField(label: "Spending at destination", unit: .money)
        )
    }

    private static func flightsBookedEarlyChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.leisure), .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func flightsBookedEarlyGuide() -> String {
        "Expand both months to check that the separate payments fit the budget."
    }

    private static func refundableHotelDepositPreset() -> AtlasLabPreset {
        let inputs = refundableHotelDepositInputs()
        return AtlasLabPreset(
            id: "travel.refundable-hotel-deposit", category: .travel,
            title: "Refundable hotel deposit", summary: "Reserve a hotel and model a later partial deposit return.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: refundableHotelDepositGuide(), changes: { values in refundableHotelDepositChanges(values) }
        )
    }

    private static func refundableHotelDepositInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Deposit paid", unit: .money),
            AtlasLabField(label: "Deposit returned", unit: .money)
        )
    }

    private static func refundableHotelDepositChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.housing), .dollars(values.first), duration: 1),
            AtlasLabChange(.income, .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func refundableHotelDepositGuide() -> String {
        "Compare the lowest closing cash with the period you will wait for the deposit."
    }

    private static func passportRenewalPreset() -> AtlasLabPreset {
        let inputs = passportRenewalInputs()
        return AtlasLabPreset(
            id: "travel.passport-renewal", category: .travel,
            title: "Passport renewal", summary: "Budget for a passport renewal and supporting expenses.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: passportRenewalGuide(), changes: { values in passportRenewalChanges(values) }
        )
    }

    private static func passportRenewalInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Passport and shipping", unit: .money),
            AtlasLabField(label: "Photos and transport", unit: .money)
        )
    }

    private static func passportRenewalChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.transport), .dollars(values.second), duration: 1),
        ]
    }

    private static func passportRenewalGuide() -> String {
        "Include only fees for the service speed you need."
    }

    private static func travelInsurancePreset() -> AtlasLabPreset {
        let inputs = travelInsuranceInputs()
        return AtlasLabPreset(
            id: "travel.travel-insurance", category: .travel,
            title: "Travel insurance", summary: "Add a policy purchase and other booking charges.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: travelInsuranceGuide(), changes: { values in travelInsuranceChanges(values) }
        )
    }

    private static func travelInsuranceInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Insurance policy", unit: .money),
            AtlasLabField(label: "Change in booking fees", unit: .money)
        )
    }

    private static func travelInsuranceChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.leisure), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.transport), .dollars(values.second), duration: 1),
        ]
    }

    private static func travelInsuranceGuide() -> String {
        "Keep the policy price separate from any reimbursement that depends on a claim."
    }

    private static func tripCancelledPreset() -> AtlasLabPreset {
        let inputs = tripCancelledInputs()
        return AtlasLabPreset(
            id: "travel.trip-cancelled", category: .travel,
            title: "Trip cancelled", summary: "Model a cancellation charge before the refund arrives.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: tripCancelledGuide(), changes: { values in tripCancelledChanges(values) }
        )
    }

    private static func tripCancelledInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Refund expected", unit: .money),
            AtlasLabField(label: "Cancellation costs", unit: .money)
        )
    }

    private static func tripCancelledChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first), offset: values.delay ?? 0, duration: 1),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func tripCancelledGuide() -> String {
        "Distinguish a cash refund from a travel credit; only use cash here."
    }

    private static func roadTripPreset() -> AtlasLabPreset {
        let inputs = roadTripInputs()
        return AtlasLabPreset(
            id: "travel.road-trip", category: .travel,
            title: "Road trip", summary: "Add transport and destination spending for a road trip.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: roadTripGuide(), changes: { values in roadTripChanges(values) }
        )
    }

    private static func roadTripInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Fuel and tolls", unit: .money),
            AtlasLabField(label: "Lodging and activities", unit: .money)
        )
    }

    private static func roadTripChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.leisure), .dollars(values.second), duration: 1),
        ]
    }

    private static func roadTripGuide() -> String {
        "Estimate fuel from route distance and include stops that require a night's stay."
    }

    private static func multiMonthStayPreset() -> AtlasLabPreset {
        let inputs = multiMonthStayInputs()
        return AtlasLabPreset(
            id: "travel.multi-month-stay", category: .travel,
            title: "Multi-month stay", summary: "Forecast extra housing costs while away for several months.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: multiMonthStayGuide(), changes: { values in multiMonthStayChanges(values) }
        )
    }

    private static func multiMonthStayInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Added housing per month", unit: .money),
            AtlasLabField(label: "Months staying", unit: .months)
        )
    }

    private static func multiMonthStayChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.housing), .dollars(values.first), duration: values.second),
        ]
    }

    private static func multiMonthStayGuide() -> String {
        "Check whether your regular rent still runs while the extra housing is due."
    }

    private static func visitFamilyAbroadPreset() -> AtlasLabPreset {
        let inputs = visitFamilyAbroadInputs()
        return AtlasLabPreset(
            id: "travel.visit-family-abroad", category: .travel,
            title: "Visit family abroad", summary: "Book travel first and budget for expenses when you arrive.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: visitFamilyAbroadGuide(), changes: { values in visitFamilyAbroadChanges(values) }
        )
    }

    private static func visitFamilyAbroadInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Flight and airport transfers", unit: .money),
            AtlasLabField(label: "Gifts and meals", unit: .money)
        )
    }

    private static func visitFamilyAbroadChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.food), .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func visitFamilyAbroadGuide() -> String {
        "Make sure the forecast includes the month when you arrive and spend locally."
    }

    private static func vacationSavingsSubstitutionPreset() -> AtlasLabPreset {
        let inputs = vacationSavingsSubstitutionInputs()
        return AtlasLabPreset(
            id: "travel.vacation-savings-substitution", category: .travel,
            title: "Vacation savings substitution", summary: "Reduce leisure spending in the months before a trip.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: vacationSavingsSubstitutionGuide(), changes: { values in vacationSavingsSubstitutionChanges(values) }
        )
    }

    private static func vacationSavingsSubstitutionInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Existing leisure costs removed", unit: .money),
            AtlasLabField(label: "Vacation costs added", unit: .money)
        )
    }

    private static func vacationSavingsSubstitutionChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.leisure), .dollars(-values.first), duration: values.delay ?? 0),
            AtlasLabChange(.expense(.leisure), .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func vacationSavingsSubstitutionGuide() -> String {
        "Check whether the earlier savings offset any of the trip cost without reducing essential spending."
    }

    private static func replaceAFlightPreset() -> AtlasLabPreset {
        let inputs = replaceAFlightInputs()
        return AtlasLabPreset(
            id: "travel.replace-a-flight", category: .travel,
            title: "Replace a flight", summary: "Compare a higher replacement fare and later compensation.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: replaceAFlightGuide(), changes: { values in replaceAFlightChanges(values) }
        )
    }

    private static func replaceAFlightInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Ticket difference", unit: .money),
            AtlasLabField(label: "Compensation expected", unit: .money)
        )
    }

    private static func replaceAFlightChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first), duration: 1),
            AtlasLabChange(.income, .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func replaceAFlightGuide() -> String {
        "Test the plan without compensation if the amount is still uncertain."
    }

    private static func seasonalRailCardPreset() -> AtlasLabPreset {
        let inputs = seasonalRailCardInputs()
        return AtlasLabPreset(
            id: "travel.seasonal-rail-card", category: .travel,
            title: "Seasonal rail card", summary: "Compare the card's upfront cost with lower fares afterward.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: seasonalRailCardGuide(), changes: { values in seasonalRailCardChanges(values) }
        )
    }

    private static func seasonalRailCardInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Annual card cost", unit: .money),
            AtlasLabField(label: "Monthly trip savings", unit: .money)
        )
    }

    private static func seasonalRailCardChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.transport), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.transport), .dollars(-values.second), offset: values.delay ?? 0),
        ]
    }

    private static func seasonalRailCardGuide() -> String {
        "Use the number of journeys you will actually take to estimate savings."
    }

    private static func campingEquipmentRentalPreset() -> AtlasLabPreset {
        let inputs = campingEquipmentRentalInputs()
        return AtlasLabPreset(
            id: "travel.camping-equipment-rental", category: .travel,
            title: "Camping equipment rental", summary: "Put the rental and campsite into one forecast month.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: campingEquipmentRentalGuide(), changes: { values in campingEquipmentRentalChanges(values) }
        )
    }

    private static func campingEquipmentRentalInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Rental and deposit", unit: .money),
            AtlasLabField(label: "Campsite fees", unit: .money)
        )
    }

    private static func campingEquipmentRentalChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.leisure), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.housing), .dollars(values.second), duration: 1),
        ]
    }

    private static func campingEquipmentRentalGuide() -> String {
        "Include only the deposit portion you expect to have tied up during the forecast."
    }

    private static func workAbroadPayChangePreset() -> AtlasLabPreset {
        let inputs = workAbroadPayChangeInputs()
        return AtlasLabPreset(
            id: "travel.work-abroad-pay-change", category: .travel,
            title: "Work abroad pay change", summary: "Compare additional take-home pay with higher living costs abroad.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: workAbroadPayChangeGuide(), changes: { values in workAbroadPayChangeChanges(values) }
        )
    }

    private static func workAbroadPayChangeInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly take-home change", unit: .money),
            AtlasLabField(label: "Added monthly living costs", unit: .money)
        )
    }

    private static func workAbroadPayChangeChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first)),
            AtlasLabChange(.expense(.housing), .dollars(values.second)),
        ]
    }

    private static func workAbroadPayChangeGuide() -> String {
        "Convert both amounts to USD at the same rate before comparing."
    }
}
