enum AtlasLabFood {
    static let presets: [AtlasLabPreset] = [
        mealPrepPreset(),
        groceryInflationPreset(),
        bulkPantryPurchasePreset(),
        mealDeliveryTrialPreset(),
        officeLunchesPreset(),
        hostVisitorsPreset(),
        largerHouseholdGroceriesPreset(),
        coffeeAtHomePreset(),
        freeMealsAtWorkPreset(),
        convenienceFoodDuringAMovePreset(),
        pantryReplacementPreset(),
        foodCoOpSignupPreset(),
        dietaryGroceryChangePreset(),
        deliveryFeesRemovedPreset(),
    ]

    private static func mealPrepPreset() -> AtlasLabPreset {
        let inputs = mealPrepInputs()
        return AtlasLabPreset(
            id: "food.meal-prep", category: .food,
            title: "Meal prep", summary: "Replace part of your takeout budget with groceries.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: mealPrepGuide(), changes: { values in mealPrepChanges(values) }
        )
    }

    private static func mealPrepInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly takeout savings", unit: .money),
            AtlasLabField(label: "Additional groceries", unit: .money)
        )
    }

    private static func mealPrepChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.food), .dollars(-values.first)),
            AtlasLabChange(.expense(.food), .dollars(values.second)),
        ]
    }

    private static func mealPrepGuide() -> String {
        "Compare actual spending for a few weeks to check whether both assumptions hold."
    }

    private static func groceryInflationPreset() -> AtlasLabPreset {
        let inputs = groceryInflationInputs()
        return AtlasLabPreset(
            id: "food.grocery-inflation", category: .food,
            title: "Grocery inflation", summary: "Test higher food prices across a selected number of months.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: groceryInflationGuide(), changes: { values in groceryInflationChanges(values) }
        )
    }

    private static func groceryInflationInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Grocery budget increase", unit: .percent),
            AtlasLabField(label: "Temporary increase months", unit: .months)
        )
    }

    private static func groceryInflationChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.food), .percent(values.first, of: .expense(.food)), duration: values.second),
        ]
    }

    private static func groceryInflationGuide() -> String {
        "Base the percentage on the budget category you currently use for all food."
    }

    private static func bulkPantryPurchasePreset() -> AtlasLabPreset {
        let inputs = bulkPantryPurchaseInputs()
        return AtlasLabPreset(
            id: "food.bulk-pantry-purchase", category: .food,
            title: "Bulk pantry purchase", summary: "Buy a bulk restock and compare savings as you use it.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: true,
            guide: bulkPantryPurchaseGuide(), changes: { values in bulkPantryPurchaseChanges(values) }
        )
    }

    private static func bulkPantryPurchaseInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "One-time pantry restock", unit: .money),
            AtlasLabField(label: "Monthly grocery savings", unit: .money)
        )
    }

    private static func bulkPantryPurchaseChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.food), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.food), .dollars(-values.second), offset: values.delay ?? 0, duration: values.duration ?? 0),
        ]
    }

    private static func bulkPantryPurchaseGuide() -> String {
        "Check that items can be used before they expire or need replacing."
    }

    private static func mealDeliveryTrialPreset() -> AtlasLabPreset {
        let inputs = mealDeliveryTrialInputs()
        return AtlasLabPreset(
            id: "food.meal-delivery-trial", category: .food,
            title: "Meal delivery trial", summary: "Test a delivery trial while keeping the groceries it does not replace.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: true,
            guide: mealDeliveryTrialGuide(), changes: { values in mealDeliveryTrialChanges(values) }
        )
    }

    private static func mealDeliveryTrialInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Delivery charge each month", unit: .money),
            AtlasLabField(label: "Grocery spending replaced", unit: .money)
        )
    }

    private static func mealDeliveryTrialChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.food), .dollars(values.first), duration: values.duration ?? 0),
            AtlasLabChange(.expense(.food), .dollars(-values.second), duration: values.duration ?? 0),
        ]
    }

    private static func mealDeliveryTrialGuide() -> String {
        "Include delivery, service charges, tips and skipped weeks in the delivery amount."
    }

    private static func officeLunchesPreset() -> AtlasLabPreset {
        let inputs = officeLunchesInputs()
        return AtlasLabPreset(
            id: "food.office-lunches", category: .food,
            title: "Office lunches", summary: "Compare bought lunches with the ingredients you would otherwise use.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: officeLunchesGuide(), changes: { values in officeLunchesChanges(values) }
        )
    }

    private static func officeLunchesInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Added lunch spending", unit: .money),
            AtlasLabField(label: "Packed lunches removed", unit: .money)
        )
    }

    private static func officeLunchesChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.food), .dollars(values.first)),
            AtlasLabChange(.expense(.food), .dollars(-values.second)),
        ]
    }

    private static func officeLunchesGuide() -> String {
        "Count the days you actually work onsite before estimating a monthly amount."
    }

    private static func hostVisitorsPreset() -> AtlasLabPreset {
        let inputs = hostVisitorsInputs()
        return AtlasLabPreset(
            id: "food.host-visitors", category: .food,
            title: "Host visitors", summary: "Put home meals and dining out for guests in the same month.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: hostVisitorsGuide(), changes: { values in hostVisitorsChanges(values) }
        )
    }

    private static func hostVisitorsInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "One-time groceries", unit: .money),
            AtlasLabField(label: "One-time dining", unit: .money)
        )
    }

    private static func hostVisitorsChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.food), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.food), .dollars(values.second), duration: 1),
        ]
    }

    private static func hostVisitorsGuide() -> String {
        "Separate costs you pay from anything visitors intend to reimburse."
    }

    private static func largerHouseholdGroceriesPreset() -> AtlasLabPreset {
        let inputs = largerHouseholdGroceriesInputs()
        return AtlasLabPreset(
            id: "food.larger-household-groceries", category: .food,
            title: "Larger household groceries", summary: "Forecast additional groceries and the first stock-up on supplies.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: largerHouseholdGroceriesGuide(), changes: { values in largerHouseholdGroceriesChanges(values) }
        )
    }

    private static func largerHouseholdGroceriesInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Extra monthly groceries", unit: .money),
            AtlasLabField(label: "One-time kitchen supplies", unit: .money)
        )
    }

    private static func largerHouseholdGroceriesChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.food), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func largerHouseholdGroceriesGuide() -> String {
        "Check the ongoing amount after the first stock-up has passed."
    }

    private static func coffeeAtHomePreset() -> AtlasLabPreset {
        let inputs = coffeeAtHomeInputs()
        return AtlasLabPreset(
            id: "food.coffee-at-home", category: .food,
            title: "Coffee at home", summary: "Compare the setup cost with future savings on café visits.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: coffeeAtHomeGuide(), changes: { values in coffeeAtHomeChanges(values) }
        )
    }

    private static func coffeeAtHomeInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly café spending removed", unit: .money),
            AtlasLabField(label: "Equipment and first supplies", unit: .money)
        )
    }

    private static func coffeeAtHomeChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.food), .dollars(-values.first), offset: values.delay ?? 0),
            AtlasLabChange(.expense(.essentials), .dollars(values.second), duration: 1),
        ]
    }

    private static func coffeeAtHomeGuide() -> String {
        "Include beans, filters or pods when calculating the net café savings."
    }

    private static func freeMealsAtWorkPreset() -> AtlasLabPreset {
        let inputs = freeMealsAtWorkInputs()
        return AtlasLabPreset(
            id: "food.free-meals-at-work", category: .food,
            title: "Free meals at work", summary: "Test temporary food savings from a workplace meal program.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: freeMealsAtWorkGuide(), changes: { values in freeMealsAtWorkChanges(values) }
        )
    }

    private static func freeMealsAtWorkInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly food savings", unit: .money),
            AtlasLabField(label: "Offset months", unit: .months)
        )
    }

    private static func freeMealsAtWorkChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.food), .dollars(-values.first), duration: values.second),
        ]
    }

    private static func freeMealsAtWorkGuide() -> String {
        "Count meals the program actually replaces, especially if you also buy snacks or dinner."
    }

    private static func convenienceFoodDuringAMovePreset() -> AtlasLabPreset {
        let inputs = convenienceFoodDuringAMoveInputs()
        return AtlasLabPreset(
            id: "food.convenience-food-during-a-move", category: .food,
            title: "Convenience food during a move", summary: "Add more prepared meals while regular cooking is interrupted.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: convenienceFoodDuringAMoveGuide(), changes: { values in convenienceFoodDuringAMoveChanges(values) }
        )
    }

    private static func convenienceFoodDuringAMoveInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Extra food per month", unit: .money),
            AtlasLabField(label: "Months affected", unit: .months)
        )
    }

    private static func convenienceFoodDuringAMoveChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.food), .dollars(values.first), duration: values.second),
        ]
    }

    private static func convenienceFoodDuringAMoveGuide() -> String {
        "Set the duration to the time your kitchen is unavailable or hard to use."
    }

    private static func pantryReplacementPreset() -> AtlasLabPreset {
        let inputs = pantryReplacementInputs()
        return AtlasLabPreset(
            id: "food.pantry-replacement", category: .food,
            title: "Pantry replacement", summary: "Replace spoiled food and budget for temporary cooling.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: pantryReplacementGuide(), changes: { values in pantryReplacementChanges(values) }
        )
    }

    private static func pantryReplacementInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Groceries lost", unit: .money),
            AtlasLabField(label: "Cooler and ice", unit: .money)
        )
    }

    private static func pantryReplacementChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.food), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func pantryReplacementGuide() -> String {
        "Check if purchases are necessary before any refund or reimbursement is available."
    }

    private static func foodCoOpSignupPreset() -> AtlasLabPreset {
        let inputs = foodCoOpSignupInputs()
        return AtlasLabPreset(
            id: "food.food-co-op-signup", category: .food,
            title: "Food co-op signup", summary: "Compare a membership fee with the next months of lower grocery costs.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: foodCoOpSignupGuide(), changes: { values in foodCoOpSignupChanges(values) }
        )
    }

    private static func foodCoOpSignupInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Membership fee", unit: .money),
            AtlasLabField(label: "Monthly savings", unit: .money)
        )
    }

    private static func foodCoOpSignupChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.food), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.food), .dollars(-values.second), offset: values.delay ?? 0),
        ]
    }

    private static func foodCoOpSignupGuide() -> String {
        "Look for the month when the accumulated grocery savings catch up with the fee."
    }

    private static func dietaryGroceryChangePreset() -> AtlasLabPreset {
        let inputs = dietaryGroceryChangeInputs()
        return AtlasLabPreset(
            id: "food.dietary-grocery-change", category: .food,
            title: "Dietary grocery change", summary: "Compare a recurring grocery change and the first pantry refresh.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: dietaryGroceryChangeGuide(), changes: { values in dietaryGroceryChangeChanges(values) }
        )
    }

    private static func dietaryGroceryChangeInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Extra monthly grocery cost", unit: .money),
            AtlasLabField(label: "One-time pantry replacements", unit: .money)
        )
    }

    private static func dietaryGroceryChangeChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.food), .dollars(values.first)),
            AtlasLabChange(.expense(.food), .dollars(values.second), duration: 1),
        ]
    }

    private static func dietaryGroceryChangeGuide() -> String {
        "Use prices for the substitutions you actually plan to buy."
    }

    private static func deliveryFeesRemovedPreset() -> AtlasLabPreset {
        let inputs = deliveryFeesRemovedInputs()
        return AtlasLabPreset(
            id: "food.delivery-fees-removed", category: .food,
            title: "Delivery fees removed", summary: "Switch to grocery pickup and factor in the added trips.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: deliveryFeesRemovedGuide(), changes: { values in deliveryFeesRemovedChanges(values) }
        )
    }

    private static func deliveryFeesRemovedInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly fees avoided", unit: .money),
            AtlasLabField(label: "Extra pickup travel", unit: .money)
        )
    }

    private static func deliveryFeesRemovedChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.food), .dollars(-values.first)),
            AtlasLabChange(.expense(.transport), .dollars(values.second)),
        ]
    }

    private static func deliveryFeesRemovedGuide() -> String {
        "Check whether pickup combines with an existing trip, which may reduce the travel amount."
    }
}
