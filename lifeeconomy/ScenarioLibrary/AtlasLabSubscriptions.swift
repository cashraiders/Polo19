enum AtlasLabSubscriptions {
    static let presets: [AtlasLabPreset] = [
        switchStreamingBundlesPreset(),
        pauseASubscriptionPreset(),
        trialConvertsToPaidPreset(),
        annualMembershipReplacesMonthlyPreset(),
        gymCancellationPreset(),
        seasonalClassesPreset(),
        renewalPriceIncreasesPreset(),
        cancelCloudStoragePreset(),
        replaceProfessionalSoftwarePreset(),
        membershipRefundPreset(),
        shareAFamilyPlanPreset(),
        annualAntivirusRenewalPreset(),
        newspaperDeliveryPausedPreset(),
        organizationMembershipLapsesPreset(),
    ]

    private static func switchStreamingBundlesPreset() -> AtlasLabPreset {
        let inputs = switchStreamingBundlesInputs()
        return AtlasLabPreset(
            id: "subscriptions.switch-streaming-bundles", category: .subscriptions,
            title: "Switch streaming bundles", summary: "Replace multiple streaming fees with one bundle.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: switchStreamingBundlesGuide(), changes: { values in switchStreamingBundlesChanges(values) }
        )
    }

    private static func switchStreamingBundlesInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Existing monthly fees removed", unit: .money),
            AtlasLabField(label: "New monthly bundle", unit: .money)
        )
    }

    private static func switchStreamingBundlesChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.leisure), .dollars(-values.first)),
            AtlasLabChange(.expense(.leisure), .dollars(values.second)),
        ]
    }

    private static func switchStreamingBundlesGuide() -> String {
        "Include fees for services you will keep outside the new bundle."
    }

    private static func pauseASubscriptionPreset() -> AtlasLabPreset {
        let inputs = pauseASubscriptionInputs()
        return AtlasLabPreset(
            id: "subscriptions.pause-a-subscription", category: .subscriptions,
            title: "Pause a subscription", summary: "Remove an existing recurring payment for a set period.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: pauseASubscriptionGuide(), changes: { values in pauseASubscriptionChanges(values) }
        )
    }

    private static func pauseASubscriptionInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly charge paused", unit: .money),
            AtlasLabField(label: "Pause length", unit: .months)
        )
    }

    private static func pauseASubscriptionChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.leisure), .dollars(-values.first), duration: values.second),
        ]
    }

    private static func pauseASubscriptionGuide() -> String {
        "Compare the month when billing resumes and check whether the price changes on return."
    }

    private static func trialConvertsToPaidPreset() -> AtlasLabPreset {
        let inputs = trialConvertsToPaidInputs()
        return AtlasLabPreset(
            id: "subscriptions.trial-converts-to-paid", category: .subscriptions,
            title: "Trial converts to paid", summary: "Show when a free trial starts affecting monthly cash.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: trialConvertsToPaidGuide(), changes: { values in trialConvertsToPaidChanges(values) }
        )
    }

    private static func trialConvertsToPaidInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly charge", unit: .money),
            AtlasLabField(label: "Free months remaining", unit: .months)
        )
    }

    private static func trialConvertsToPaidChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.leisure), .dollars(values.first), offset: values.second),
        ]
    }

    private static func trialConvertsToPaidGuide() -> String {
        "Match the delay to the next bill date rather than the signup date."
    }

    private static func annualMembershipReplacesMonthlyPreset() -> AtlasLabPreset {
        let inputs = annualMembershipReplacesMonthlyInputs()
        return AtlasLabPreset(
            id: "subscriptions.annual-membership-replaces-monthly", category: .subscriptions,
            title: "Annual membership replaces monthly", summary: "Compare a payment up front with the costs it replaces.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: annualMembershipReplacesMonthlyGuide(), changes: { values in annualMembershipReplacesMonthlyChanges(values) }
        )
    }

    private static func annualMembershipReplacesMonthlyInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Annual membership charge", unit: .money),
            AtlasLabField(label: "Monthly payments removed", unit: .money)
        )
    }

    private static func annualMembershipReplacesMonthlyChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.leisure), .dollars(values.first), interval: 12),
            AtlasLabChange(.expense(.leisure), .dollars(-values.second)),
        ]
    }

    private static func annualMembershipReplacesMonthlyGuide() -> String {
        "Include at least twelve forecast months to compare a full annual period."
    }

    private static func gymCancellationPreset() -> AtlasLabPreset {
        let inputs = gymCancellationInputs()
        return AtlasLabPreset(
            id: "subscriptions.gym-cancellation", category: .subscriptions,
            title: "Gym cancellation", summary: "Pay a cancellation fee before recurring savings begin.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: gymCancellationGuide(), changes: { values in gymCancellationChanges(values) }
        )
    }

    private static func gymCancellationInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Cancellation fee", unit: .money),
            AtlasLabField(label: "Monthly fees removed", unit: .money)
        )
    }

    private static func gymCancellationChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.unexpected), .dollars(values.first), duration: 1),
            AtlasLabChange(.expense(.leisure), .dollars(-values.second), offset: values.delay ?? 0),
        ]
    }

    private static func gymCancellationGuide() -> String {
        "Check if the old monthly fee still applies through your notice period."
    }

    private static func seasonalClassesPreset() -> AtlasLabPreset {
        let inputs = seasonalClassesInputs()
        return AtlasLabPreset(
            id: "subscriptions.seasonal-classes", category: .subscriptions,
            title: "Seasonal classes", summary: "Add scheduled classes for the duration of a term.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: seasonalClassesGuide(), changes: { values in seasonalClassesChanges(values) }
        )
    }

    private static func seasonalClassesInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly class fee", unit: .money),
            AtlasLabField(label: "Class term", unit: .months)
        )
    }

    private static func seasonalClassesChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.leisure), .dollars(values.first), duration: values.second),
        ]
    }

    private static func seasonalClassesGuide() -> String {
        "Include months when fees are due even if there are fewer classes."
    }

    private static func renewalPriceIncreasesPreset() -> AtlasLabPreset {
        let inputs = renewalPriceIncreasesInputs()
        return AtlasLabPreset(
            id: "subscriptions.renewal-price-increases", category: .subscriptions,
            title: "Renewal price increases", summary: "Test a percentage increase against your existing leisure spending.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: renewalPriceIncreasesGuide(), changes: { values in renewalPriceIncreasesChanges(values) }
        )
    }

    private static func renewalPriceIncreasesInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Existing leisure increase", unit: .percent),
            AtlasLabField(label: "Higher-rate months", unit: .months)
        )
    }

    private static func renewalPriceIncreasesChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.leisure), .percent(values.first, of: .expense(.leisure)), duration: values.second),
        ]
    }

    private static func renewalPriceIncreasesGuide() -> String {
        "Enter the effective increase across the entire category if only one renewal changes."
    }

    private static func cancelCloudStoragePreset() -> AtlasLabPreset {
        let inputs = cancelCloudStorageInputs()
        return AtlasLabPreset(
            id: "subscriptions.cancel-cloud-storage", category: .subscriptions,
            title: "Cancel cloud storage", summary: "Buy a drive before ending ongoing storage fees.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: cancelCloudStorageGuide(), changes: { values in cancelCloudStorageChanges(values) }
        )
    }

    private static func cancelCloudStorageInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly storage costs removed", unit: .money),
            AtlasLabField(label: "Local drive purchase", unit: .money)
        )
    }

    private static func cancelCloudStorageChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(-values.first), offset: values.delay ?? 0),
            AtlasLabChange(.expense(.unexpected), .dollars(values.second), duration: 1),
        ]
    }

    private static func cancelCloudStorageGuide() -> String {
        "Verify which files you can migrate before treating the monthly charge as removed."
    }

    private static func replaceProfessionalSoftwarePreset() -> AtlasLabPreset {
        let inputs = replaceProfessionalSoftwareInputs()
        return AtlasLabPreset(
            id: "subscriptions.replace-professional-software", category: .subscriptions,
            title: "Replace professional software", summary: "Compare replacing a monthly work tool with a different one.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: replaceProfessionalSoftwareGuide(), changes: { values in replaceProfessionalSoftwareChanges(values) }
        )
    }

    private static func replaceProfessionalSoftwareInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "New monthly license fee", unit: .money),
            AtlasLabField(label: "Old monthly fee removed", unit: .money)
        )
    }

    private static func replaceProfessionalSoftwareChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first)),
            AtlasLabChange(.expense(.essentials), .dollars(-values.second)),
        ]
    }

    private static func replaceProfessionalSoftwareGuide() -> String {
        "Check billing dates so overlapping license fees do not distort the first month's comparison."
    }

    private static func membershipRefundPreset() -> AtlasLabPreset {
        let inputs = membershipRefundInputs()
        return AtlasLabPreset(
            id: "subscriptions.membership-refund", category: .subscriptions,
            title: "Membership refund", summary: "Join a replacement program and receive a refund later.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: membershipRefundGuide(), changes: { values in membershipRefundChanges(values) }
        )
    }

    private static func membershipRefundInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Expected refund", unit: .money),
            AtlasLabField(label: "New joining fee", unit: .money)
        )
    }

    private static func membershipRefundChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.income, .dollars(values.first), offset: values.delay ?? 0, duration: 1),
            AtlasLabChange(.expense(.leisure), .dollars(values.second), duration: 1),
        ]
    }

    private static func membershipRefundGuide() -> String {
        "Compare the membership credit with the amount that will actually return as cash."
    }

    private static func shareAFamilyPlanPreset() -> AtlasLabPreset {
        let inputs = shareAFamilyPlanInputs()
        return AtlasLabPreset(
            id: "subscriptions.share-a-family-plan", category: .subscriptions,
            title: "Share a family plan", summary: "Compare current leisure fees with your share of a household plan.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: shareAFamilyPlanGuide(), changes: { values in shareAFamilyPlanChanges(values) }
        )
    }

    private static func shareAFamilyPlanInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly individual fees removed", unit: .money),
            AtlasLabField(label: "Monthly family plan share", unit: .money)
        )
    }

    private static func shareAFamilyPlanChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.leisure), .dollars(-values.first)),
            AtlasLabChange(.expense(.leisure), .dollars(values.second)),
        ]
    }

    private static func shareAFamilyPlanGuide() -> String {
        "Use the amount you personally pay and keep any remaining individual fees in your plan."
    }

    private static func annualAntivirusRenewalPreset() -> AtlasLabPreset {
        let inputs = annualAntivirusRenewalInputs()
        return AtlasLabPreset(
            id: "subscriptions.annual-antivirus-renewal", category: .subscriptions,
            title: "Annual antivirus renewal", summary: "Add an annual protection charge and a recurring add-on.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: annualAntivirusRenewalGuide(), changes: { values in annualAntivirusRenewalChanges(values) }
        )
    }

    private static func annualAntivirusRenewalInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Current renewal charge", unit: .money),
            AtlasLabField(label: "Added monitoring per month", unit: .money)
        )
    }

    private static func annualAntivirusRenewalChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.essentials), .dollars(values.first), interval: 12),
            AtlasLabChange(.expense(.essentials), .dollars(values.second)),
        ]
    }

    private static func annualAntivirusRenewalGuide() -> String {
        "Review whether the annual plan already includes the monitoring feature."
    }

    private static func newspaperDeliveryPausedPreset() -> AtlasLabPreset {
        let inputs = newspaperDeliveryPausedInputs()
        return AtlasLabPreset(
            id: "subscriptions.newspaper-delivery-paused", category: .subscriptions,
            title: "Newspaper delivery paused", summary: "Compare pausing print delivery and adding digital access.",
            first: inputs.first, second: inputs.second,
            requiresDelay: false, requiresDuration: false,
            guide: newspaperDeliveryPausedGuide(), changes: { values in newspaperDeliveryPausedChanges(values) }
        )
    }

    private static func newspaperDeliveryPausedInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly delivery cost removed", unit: .money),
            AtlasLabField(label: "Digital replacement per month", unit: .money)
        )
    }

    private static func newspaperDeliveryPausedChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.leisure), .dollars(-values.first)),
            AtlasLabChange(.expense(.leisure), .dollars(values.second)),
        ]
    }

    private static func newspaperDeliveryPausedGuide() -> String {
        "Compare the rates after any introductory digital pricing expires."
    }

    private static func organizationMembershipLapsesPreset() -> AtlasLabPreset {
        let inputs = organizationMembershipLapsesInputs()
        return AtlasLabPreset(
            id: "subscriptions.organization-membership-lapses", category: .subscriptions,
            title: "Organization membership lapses", summary: "Save ongoing dues and pay separately for one event.",
            first: inputs.first, second: inputs.second,
            requiresDelay: true, requiresDuration: false,
            guide: organizationMembershipLapsesGuide(), changes: { values in organizationMembershipLapsesChanges(values) }
        )
    }

    private static func organizationMembershipLapsesInputs() -> (first: AtlasLabField, second: AtlasLabField) {
        (
            AtlasLabField(label: "Monthly dues removed", unit: .money),
            AtlasLabField(label: "One-off event ticket", unit: .money)
        )
    }

    private static func organizationMembershipLapsesChanges(_ values: AtlasLabValues) -> [AtlasLabChange] {
        [
            AtlasLabChange(.expense(.leisure), .dollars(-values.first)),
            AtlasLabChange(.expense(.leisure), .dollars(values.second), offset: values.delay ?? 0, duration: 1),
        ]
    }

    private static func organizationMembershipLapsesGuide() -> String {
        "Count the number of events you actually plan to attend at the non-member price."
    }
}
