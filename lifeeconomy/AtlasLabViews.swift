import Charts
import SwiftUI

private extension AtlasLabCategory {
    var tint: Color {
        switch self {
        case .housing, .education, .purchases: AtlasInk.lilac
        case .travel, .utilities, .transport: AtlasInk.ice
        case .income, .work, .home: AtlasInk.lime
        case .food, .pets, .subscriptions: AtlasInk.amber
        case .family, .health: AtlasInk.coral
        }
    }
}

struct AtlasLabLibrary: View {
    @Environment(AtlasCoordinator.self) private var navigator
    @Environment(AtlasWorkspace.self) private var workspace
    @FocusState private var typingQuery: Bool
    @State private var query = ""
    @State private var category: AtlasLabCategory?
    @State private var matches = AtlasLabCatalog.all

    var body: some View {
        AtlasStack(lazyRows: true, spacing: 10) {
            savedLink.padding(.bottom, 6)
            searchBar
            filters
            AtlasSectionTitle(title: category?.title ?? "All scenarios", detail: "\(matches.count) \(matches.count == 1 ? "match" : "matches")")
                .padding(.top, 6)
            if matches.isEmpty {
                AtlasPanel {
                    Text("No scenarios match these filters.").font(.subheadline)
                    Button("Clear filters") {
                        query = ""
                        category = nil
                    }
                    .buttonStyle(AtlasActionStyle(tone: .secondary))
                }
            } else {
                ForEach(matches) { preset in
                    Button {
                        typingQuery = false
                        navigator.push(.labPreset(preset.id))
                    } label: {
                        AtlasPanel {
                            AtlasRowLabel(title: preset.title, subtitle: preset.summary,
                                          icon: preset.category.icon, tint: preset.category.tint)
                        }
                    }
                }
            }
        }
        .navigationTitle("Scenario library")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: query) { refreshMatches() }
        .onChange(of: category) { refreshMatches() }
    }

    private var savedLink: some View {
        let saved = workspace.book.comparisons?.count ?? 0
        return Button {
            navigator.push(.labSaved)
        } label: {
            VStack(alignment: .leading, spacing: 7) {
                Image(systemName: "bookmark.fill").font(.title3).foregroundStyle(AtlasInk.amber)
                    .padding(.bottom, 6)
                Text("Saved comparisons").font(.headline)
                Text(saved == 0 ? "Revisit your forecasts" : "\(saved) saved")
                    .font(.footnote.weight(.medium)).foregroundStyle(AtlasInk.paper.opacity(0.82))
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .multilineTextAlignment(.leading)
            .background {
                AtlasLandscape(.coast)
                LinearGradient(colors: [AtlasInk.night.opacity(0.94), AtlasInk.night.opacity(0.65), .clear],
                               startPoint: .leading, endPoint: .trailing)
            }
            .overlay(alignment: .trailing) {
                Image(systemName: "arrow.up.right").font(.footnote.bold())
                    .frame(width: 32, height: 32)
                    .background(AtlasInk.night.opacity(0.57), in: Circle()).padding(14)
            }
            .modifier(AtlasHeroFrame(radius: AtlasMeasure.radius))
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(AtlasInk.muting)
            TextField("Search scenarios", text: $query, prompt: Text("Search scenarios").foregroundStyle(AtlasInk.muting))
                .textInputAutocapitalization(.never).autocorrectionDisabled()
                .focused($typingQuery)
                .submitLabel(.search)
                .onSubmit { typingQuery = false }
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(AtlasInk.muting)
                        .frame(width: 42, height: 44)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.leading, 14)
        .padding(.trailing, 5)
        .frame(minHeight: 49)
        .background(AtlasInk.surface, in: RoundedRectangle(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16).strokeBorder(typingQuery ? AtlasInk.lime : AtlasInk.line.opacity(0.7), lineWidth: 1)
                .allowsHitTesting(false)
        }
    }

    private var filters: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                filterChip(nil)
                ForEach(AtlasLabCategory.allCases) { group in filterChip(group) }
            }
        }
        .scrollIndicators(.hidden)
        .sensoryFeedback(.selection, trigger: category)
    }

    private func filterChip(_ group: AtlasLabCategory?) -> some View {
        let active = group == category
        return Button {
            category = active ? nil : group
        } label: {
            HStack(spacing: 6) {
                if let group { Image(systemName: group.icon).accessibilityHidden(true) }
                Text(group?.title ?? "All")
            }
            .font(.footnote.weight(.semibold))
            .foregroundStyle(active ? AtlasInk.night : AtlasInk.paper)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(active ? AtlasInk.lime : AtlasInk.raised, in: Capsule())
            .frame(minHeight: 44)
        }
        .accessibilityAddTraits(active ? .isSelected : [])
    }

    private func refreshMatches() {
        matches = AtlasLabCatalog.search(query, category: category)
    }
}

struct AtlasLabSavedList: View {
    @Environment(AtlasCoordinator.self) private var navigator
    @Environment(AtlasWorkspace.self) private var workspace

    var body: some View {
        let saves = workspace.book.comparisons ?? []
        AtlasStack(lazyRows: true) {
            AtlasPageTitle(title: "Forecasts", subtitle: "Reopen a scenario with your saved amounts and timing.", symbol: "bookmark")
            if saves.isEmpty {
                AtlasPanel {
                    Text("Run a scenario and tap Save comparison to find it here.")
                        .font(.subheadline).foregroundStyle(AtlasInk.muting)
                }
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(saves) { comparison in
                        if let preset = AtlasLabCatalog.indexed[comparison.presetID] {
                            Button {
                                navigator.push(.labComparison(comparison.id))
                            } label: {
                                AtlasPanel {
                                    AtlasRowLabel(title: preset.title,
                                                  subtitle: "\(comparison.configuration.horizon)-month outlook · starts in month \(comparison.configuration.starts)",
                                                  icon: preset.category.icon, tint: preset.category.tint)
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Saved comparisons")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AtlasLabDetail: View {
    private enum AssumptionField: Hashable { case first, second, delay, duration, horizon, start }

    private struct Run {
        let configuration: AtlasLabConfiguration
        let projection: AtlasLabProjection
    }

    @FocusState private var focusedAssumption: AssumptionField?
    @Environment(AtlasCoordinator.self) private var navigator
    @Environment(AtlasWorkspace.self) private var workspace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var inputA: String
    @State private var inputB: String
    @State private var delay: String
    @State private var duration: String
    @State private var horizon: String
    @State private var start: String
    @State private var result: Run?
    @State private var didOpen = false
    @State private var error: String?
    @State private var justSaved = false
    @State private var confirmingDelete = false
    @State private var savedHere = UUID()
    private let preset: AtlasLabPreset
    private let saved: AtlasLabSave?

    init(preset: AtlasLabPreset, saved: AtlasLabSave? = nil) {
        self.preset = preset
        self.saved = saved
        let configuration = saved?.configuration
        _inputA = State(initialValue: configuration.map { preset.first.unit.input($0.values.first) } ?? "")
        _inputB = State(initialValue: configuration.map { preset.second.unit.input($0.values.second) } ?? "")
        _delay = State(initialValue: configuration?.values.delay.map(String.init) ?? "")
        _duration = State(initialValue: configuration?.values.duration.map(String.init) ?? "")
        _horizon = State(initialValue: configuration.map { String($0.horizon) } ?? "")
        _start = State(initialValue: configuration.map { String($0.starts) } ?? "")
    }

    var body: some View {
        ScrollViewReader { scroll in
            AtlasStack {
                AtlasPageTitle(title: preset.title, subtitle: preset.summary, symbol: preset.category.icon)
                if !workspace.book.hasBudget {
                    AtlasBudgetIntro(title: "Add your budget first", message: "The forecast compares these changes with your own income, cash and bills.") {
                        navigator.push(.budget)
                    }
                }
                AtlasPanel {
                    AtlasSectionTitle(title: "Assumptions")
                    AtlasField(title: preset.first.unit.title(preset.first.label), hint: "Enter value", text: $inputA,
                               currency: preset.first.unit == .money, keyboard: preset.first.unit == .money ? .decimalPad : .numberPad)
                        .focused($focusedAssumption, equals: .first)
                    AtlasField(title: preset.second.unit.title(preset.second.label), hint: "Enter value", text: $inputB,
                               currency: preset.second.unit == .money, keyboard: preset.second.unit == .money ? .decimalPad : .numberPad)
                        .focused($focusedAssumption, equals: .second)
                    if preset.requiresDelay {
                        AtlasField(title: "Delay after start (months)", hint: "Enter months", text: $delay, keyboard: .numberPad)
                            .focused($focusedAssumption, equals: .delay)
                    }
                    if preset.requiresDuration {
                        AtlasField(title: "Monthly change length (months)", hint: "Enter months", text: $duration, keyboard: .numberPad)
                            .focused($focusedAssumption, equals: .duration)
                    }
                    AtlasField(title: "Forecast length (months)", hint: "1 to 24", text: $horizon, keyboard: .numberPad)
                        .focused($focusedAssumption, equals: .horizon)
                    AtlasField(title: "Start in forecast month", hint: "1 is next month", text: $start, keyboard: .numberPad)
                        .focused($focusedAssumption, equals: .start)
                    Text("A reduction stops at zero in its category. Use 0 when an amount is known and does not apply.")
                        .font(.footnote).foregroundStyle(AtlasInk.muting)
                }
                if let error {
                    Text(error).font(.footnote).foregroundStyle(AtlasInk.coral).accessibilityAddTraits(.updatesFrequently)
                }
                if workspace.book.hasBudget {
                    Button("Run comparison") {
                        runAndScroll(using: scroll)
                    }
                    .buttonStyle(AtlasActionStyle())
                }

                if let result {
                    AtlasLabResults(projection: result.projection).equatable().id("atlas.projection")
                    Button(saveTitle) { saveProjection(result.configuration) }
                        .buttonStyle(AtlasActionStyle())
                        .disabled(justSaved)
                    AtlasSectionTitle(title: "Month-by-month")
                    LazyVStack(alignment: .leading, spacing: 22) {
                        ForEach(result.projection.months) { month in
                            AtlasLabMonthRow(month: month)
                        }
                    }
                }

                AtlasPanel {
                    AtlasSectionTitle(title: "What to check")
                    Text(preset.guide).font(.subheadline).foregroundStyle(AtlasInk.muting)
                }

                if saved != nil {
                    Button("Delete comparison", role: .destructive) { confirmingDelete = true }
                        .buttonStyle(AtlasActionStyle(tone: .destructive))
                }
            }
        }
        .navigationTitle(preset.category.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(AtlasInk.night, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .atlasFieldNavigation($focusedAssumption, fields: fieldOrder)
        .onChange(of: workspace.book.hasBudget, initial: true) { _, hasBudget in
            guard hasBudget, !didOpen else { return }
            didOpen = true
            if let configuration = saved?.configuration {
                result = forecast(using: configuration)
            }
        }
        .onChange(of: inputA) { clearProjection() }
        .onChange(of: inputB) { clearProjection() }
        .onChange(of: delay) { clearProjection() }
        .onChange(of: duration) { clearProjection() }
        .onChange(of: start) { clearProjection() }
        .onChange(of: horizon) { clearProjection() }
        .alert("Delete this comparison?", isPresented: $confirmingDelete) {
            Button("Cancel", role: .cancel) {}
            Button("Delete comparison", role: .destructive) {
                if let saved {
                    workspace.deleteComparison(saved.id)
                    navigator.path.removeLast()
                }
            }
        }
    }

    private var fieldOrder: [AssumptionField] {
        var fields: [AssumptionField] = [.first, .second]
        if preset.requiresDelay { fields.append(.delay) }
        if preset.requiresDuration { fields.append(.duration) }
        return fields + [.horizon, .start]
    }

    private func runAndScroll(using scroll: ScrollViewProxy) {
        focusedAssumption = nil
        if runProjection() {
            Task { @MainActor in
                await Task.yield()
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
                    scroll.scrollTo("atlas.projection", anchor: .top)
                }
            }
        }
    }

    private var saveTitle: String {
        if justSaved { return "Comparison saved" }
        return saved == nil ? "Save comparison" : "Update saved comparison"
    }

    private func runProjection() -> Bool {
        guard let first = preset.first.unit.parse(inputA) else {
            error = "Enter \(preset.first.unit.condition) for \(preset.first.label.lowercased())."
            return false
        }
        guard let second = preset.second.unit.parse(inputB) else {
            error = "Enter \(preset.second.unit.condition) for \(preset.second.label.lowercased())."
            return false
        }
        let delayMonths = AtlasLabUnit.months.parse(delay)
        let changeMonths = AtlasLabUnit.months.parse(duration)
        if preset.requiresDelay && !(1...24).contains(delayMonths ?? 0) {
            error = "Enter a delay from 1 to 24 months."
            return false
        }
        if preset.requiresDuration && !(1...24).contains(changeMonths ?? 0) {
            error = "Enter a change length from 1 to 24 months."
            return false
        }
        guard let length = AtlasLabUnit.months.parse(horizon), length > 0 else {
            error = "Enter a forecast length from 1 to 24 months."
            return false
        }
        guard let startMonth = AtlasLabUnit.months.parse(start), (1...length).contains(startMonth) else {
            error = "Enter a start month from 1 to \(length)."
            return false
        }
        let configuration = AtlasLabConfiguration(
            values: AtlasLabValues(first: first, second: second, delay: delayMonths, duration: changeMonths),
            horizon: length, starts: startMonth
        )
        guard let newResult = forecast(using: configuration) else { return false }
        result = newResult
        error = nil
        return true
    }

    private func forecast(using configuration: AtlasLabConfiguration) -> Run? {
        guard let projection = AtlasLabProjection.compare(preset, configuration: configuration, from: workspace.book) else {
            return nil
        }
        return Run(configuration: configuration, projection: projection)
    }

    private func clearProjection() {
        didOpen = true
        result = nil
        error = nil
        justSaved = false
    }

    private func saveProjection(_ configuration: AtlasLabConfiguration) {
        justSaved = workspace.saveComparison(presetID: preset.id, configuration: configuration, id: saved?.id ?? savedHere)
    }
}

private struct AtlasLabResults: View, Equatable {
    let projection: AtlasLabProjection

    private let planSeries = "Current plan"
    private let scenarioSeries = "Scenario"

    var body: some View {
        let cashChange = signed(projection.endingCashDelta)
        VStack(alignment: .leading, spacing: 15) {
            AtlasPanel {
                AtlasSectionTitle(title: "Cash impact")
                Text(cashChange)
                    .font(.system(.largeTitle, design: .monospaced, weight: .semibold))
                    .foregroundStyle(projection.endingCashDelta < 0 ? AtlasInk.coral : AtlasInk.lime)
                    .accessibilityLabel("Closing cash change, \(cashChange)")
                Text("Closing cash compared with your current plan.")
                    .font(.footnote).foregroundStyle(AtlasInk.muting)
                AtlasMoneyRow(title: "Lowest closing cash", cents: projection.lowCash)
                if projection.hasLaterChanges {
                    Label("A scheduled change falls outside this forecast. Extend the forecast to see it.", systemImage: "calendar.badge.clock")
                        .font(.footnote).foregroundStyle(AtlasInk.amber)
                }
                if let deficit = projection.firstDeficit {
                    Label("First shortfall in forecast month \(deficit)", systemImage: "exclamationmark.triangle")
                        .font(.footnote).foregroundStyle(AtlasInk.coral)
                }
            }
            AtlasPanel {
                AtlasSectionTitle(title: "Cash outlook", detail: "USD")
                Chart {
                    ForEach(projection.months) { month in
                        cashMark(month.step, cash: month.baseline.closingCash, series: planSeries)
                        cashMark(month.step, cash: month.alternative.closingCash, series: scenarioSeries)
                    }
                }
                .chartForegroundStyleScale([planSeries: AtlasInk.ice, scenarioSeries: AtlasInk.lime])
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 5)) { value in
                        if let month = value.as(Int.self), (1...projection.months.count).contains(month) {
                            AxisValueLabel("M\(month)")
                        }
                    }
                }
                .frame(height: 168)
                .accessibilityLabel("Closing cash for the current plan and the scenario")
            }
            AtlasPanel {
                AtlasSectionTitle(title: "Across the forecast")
                AtlasMoneyRow(title: "Income change", cents: projection.totalIncomeDelta)
                AtlasMoneyRow(title: "Expense change", cents: projection.totalExpenseDelta)
                AtlasMoneyRow(title: "Goal deposits change", cents: projection.totalGoalDelta)
                Text("The forecast uses the current budget and scheduled goal contributions. It leaves your recorded months and live balances intact.")
                    .font(.footnote).foregroundStyle(AtlasInk.muting)
            }
        }
    }

    private func cashMark(_ month: Int, cash: Int, series: String) -> some ChartContent {
        LineMark(x: .value("Month", month), y: .value("Cash", Double(cash) / 100))
            .foregroundStyle(by: .value("Projection", series))
            .symbol(.circle)
            .accessibilityLabel("Month \(month), \(series)")
            .accessibilityValue(AtlasMoney.display(cash))
    }

    private func signed(_ amount: Int) -> String {
        (amount > 0 ? "+" : "") + AtlasMoney.display(amount)
    }
}

private struct AtlasLabMonthRow: View {
    let month: AtlasLabMonth

    var body: some View {
        AtlasPanel {
            DisclosureGroup {
                VStack(spacing: 10) {
                    AtlasMoneyRow(title: "Current plan closing cash", cents: month.baseline.closingCash)
                    AtlasMoneyRow(title: "Scenario closing cash", cents: month.alternative.closingCash)
                    AtlasMoneyRow(title: "Income change", cents: month.incomeDelta)
                    AtlasMoneyRow(title: "Goal deposits change", cents: month.goalDelta)
                    ForEach(AtlasEnvelope.allCases.filter { month.expenseDelta(for: $0) != 0 }) { category in
                        AtlasMoneyRow(title: "\(category.title) expense change", cents: month.expenseDelta(for: category),
                                      tint: AtlasInk.tint(for: category), symbol: category.symbol)
                    }
                }
                .padding(.top, 9)
            } label: {
                HStack {
                    Text("Forecast month \(month.step)").font(.subheadline.weight(.semibold))
                    Spacer(minLength: 9)
                    Text(AtlasMoney.display(month.cashDelta)).font(.subheadline.monospacedDigit())
                        .foregroundStyle(month.cashDelta < 0 ? AtlasInk.coral : AtlasInk.lime)
                }
                .padding(.vertical, 5)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
