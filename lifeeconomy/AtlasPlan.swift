import SwiftUI

struct AtlasPlan: View {
    @Environment(AtlasWorkspace.self) private var workspace
    @Environment(AtlasCoordinator.self) private var navigator
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var heroSize: CGFloat = 52

    private var book: AtlasBook { workspace.book }

    var body: some View {
        GeometryReader { proxy in
            dashboard(compact: proxy.size.height < 706)
        }
    }

    private func dashboard(compact: Bool) -> some View {
        AtlasStack(spacing: compact ? 12 : 19) {
            HStack(spacing: 8) {
                AtlasWordmark().accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                if book.hasBudget {
                    eventSettingsButton
                } else {
                    Button { navigator.present(.cloud) } label: {
                        Image(systemName: workspace.cloud.needsAttention ? "exclamationmark.icloud" :
                                workspace.cloud.link == nil ? "icloud" : "checkmark.icloud")
                            .font(.title3.weight(.medium))
                            .foregroundStyle(workspace.cloud.needsAttention ? AtlasInk.amber : AtlasInk.paper)
                            .frame(width: 44, height: 44)
                            .background(AtlasInk.raised.opacity(0.65), in: Circle())
                            .overlay { Circle().strokeBorder(AtlasInk.line.opacity(0.7), lineWidth: 0.8) }
                    }
                    .accessibilityLabel("Cloud sync")
                    .accessibilityValue(workspace.cloud.summary)
                }
            }

            if book.hasBudget {
                planSnapshot(book.preview(), compact: compact)
                scenarioLink
                if let last = book.months.last {
                    VStack(alignment: .leading, spacing: 10) {
                        AtlasSectionTitle(title: "Latest month")
                        Button { navigator.present(.month(last.number)) } label: {
                            AtlasPanel {
                                AtlasRowLabel(title: "Month \(last.number) · \(last.event.title)",
                                              subtitle: "\(AtlasMoney.display(last.closingCash)) closing cash",
                                              icon: last.event.symbol, tint: AtlasInk.ice)
                            }
                        }
                    }
                } else {
                    Button { navigator.present(.budget) } label: {
                        AtlasPanel {
                            AtlasRowLabel(title: book.scenario.profession.title,
                                          subtitle: "Adjust your income and bills", icon: "briefcase", trailing: "pencil")
                        }
                    }
                }
            } else {
                AtlasBudgetIntro(title: "Plan your month",
                                 message: "Add your income and bills to see what’s left for spending and savings.", compact: compact) {
                    navigator.present(.budget)
                }
                VStack(alignment: .leading, spacing: compact ? 8 : 13) {
                    AtlasSectionTitle(title: "Explore")
                    let layout = typeSize >= .xxLarge ? AnyLayout(VStackLayout(spacing: 12)) : AnyLayout(HStackLayout(spacing: 12))
                    layout {
                        exploreCard("Scenario library", detail: "\(AtlasLabCatalog.all.count) scenarios", scene: .coast, compact: compact) {
                            navigator.present(.lab)
                        }
                        .accessibilityIdentifier("atlas.scenarioLibrary")
                        exploreCard("Savings goals", detail: book.goals.isEmpty ? "Set a target" : "View your goals", scene: .summit, compact: compact) {
                            navigator.open(.goals)
                        }
                    }
                }
            }
        }
    }

    private var eventSettingsButton: some View {
        Button {
            navigator.present(.budget)
        } label: {
            HStack(spacing: 7) {
                Circle().fill(AtlasInk.lime).frame(width: 6, height: 6)
                Text(book.scenario.risk.title).font(.footnote.weight(.semibold))
                Image(systemName: "chevron.down").font(.caption2.weight(.bold)).foregroundStyle(AtlasInk.muting)
            }
            .foregroundStyle(AtlasInk.paper)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(AtlasInk.raised.opacity(0.7), in: Capsule())
            .overlay { Capsule().strokeBorder(AtlasInk.line.opacity(0.55), lineWidth: 1) }
            .frame(minHeight: 44)
        }
        .accessibilityLabel("Event likelihood, \(book.scenario.risk.title)")
    }

    private func exploreCard(_ title: String, detail: String, scene: AtlasLandscape.Scene, compact: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                AtlasLandscape(scene)
                    .frame(height: compact ? 73 : 107)
                    .overlay(alignment: .topTrailing) {
                        Image(systemName: "arrow.up.right").font(.caption.bold())
                            .frame(width: 28, height: 28)
                            .background(AtlasInk.night.opacity(0.6), in: Circle())
                            .padding(10)
                            .accessibilityHidden(true)
                    }
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.callout.weight(.semibold)).tracking(-0.3)
                    Text(detail).font(.footnote).foregroundStyle(AtlasInk.muting)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(compact ? 11 : 14)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .foregroundStyle(AtlasInk.paper)
            .multilineTextAlignment(.leading)
            .background(AtlasInk.surface)
            .modifier(AtlasHeroFrame(radius: AtlasMeasure.radius))
        }
    }

    private var scenarioLink: some View {
        Button { navigator.present(.lab) } label: {
            HStack(spacing: 14) {
                AtlasLandscape(.coast).frame(width: 68, height: 68)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                VStack(alignment: .leading, spacing: 5) {
                    Text("Scenario library").font(.headline)
                    Text("Compare \(AtlasLabCatalog.all.count) what-ifs").font(.subheadline).foregroundStyle(AtlasInk.muting)
                }
                Spacer(minLength: 0)
                Image(systemName: "arrow.up.right").font(.subheadline.weight(.semibold)).foregroundStyle(AtlasInk.muting)
            }
            .multilineTextAlignment(.leading)
            .padding(12)
            .padding(.trailing, 5)
            .background(AtlasInk.surface)
            .modifier(AtlasHeroFrame(radius: AtlasMeasure.radius))
        }
        .accessibilityIdentifier("atlas.scenarioLibrary")
    }

    @ViewBuilder
    private func planSnapshot(_ baseline: AtlasMonth, compact: Bool) -> some View {
        VStack(spacing: 13) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    AtlasLabel("Month \(book.nextMonth)  ·  Projected margin", tint: AtlasInk.paper)
                    Text(AtlasMoney.display(baseline.margin))
                        .font(.system(size: heroSize, weight: .bold, design: .rounded))
                        .monospacedDigit().tracking(-1.6)
                        .foregroundStyle(baseline.margin >= 0 ? AtlasInk.paper : AtlasInk.coral)
                        .lineLimit(1)
                        .minimumScaleFactor(0.42)
                        .contentTransition(.numericText())
                    Text("After bills, before life events")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(AtlasInk.paper.opacity(0.86))
                }
                .frame(maxWidth: .infinity, minHeight: compact ? 133 : 160, alignment: .topLeading)
                .padding([.horizontal, .top], 22)
                .padding(.bottom, 10)
                .background {
                    AtlasLandscape(.alpine)
                        .overlay {
                            LinearGradient(colors: [AtlasInk.night.opacity(0.5), .clear],
                                           startPoint: .top, endPoint: .center)
                        }
                        .overlay {
                            LinearGradient(stops: [
                                .init(color: AtlasInk.night.opacity(0.88), location: 0),
                                .init(color: AtlasInk.night.opacity(0.55), location: 0.43),
                                .init(color: AtlasInk.night.opacity(typeSize.isAccessibilitySize || AtlasMoney.display(baseline.margin).count > 8 ? 0.64 : 0), location: 0.84)
                            ], startPoint: .leading, endPoint: .trailing)
                        }
                }
                let layout = typeSize >= .xxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 13))
                    : AnyLayout(HStackLayout(spacing: 13))
                layout {
                    heroAmount("Take-home pay", baseline.pay, symbol: "arrow.down.left", tint: AtlasInk.lime)
                    if typeSize < .xxLarge {
                        Rectangle().fill(AtlasInk.line.opacity(0.7)).frame(width: 1, height: 38)
                    }
                    heroAmount("Expenses", baseline.expenses, symbol: "arrow.up.right", tint: AtlasInk.coral)
                }
                .padding(.horizontal, 19)
                .padding(.vertical, 16)
                .background(AtlasInk.surface)
            }
            .modifier(AtlasHeroFrame())

            let layout = typeSize >= .xxLarge ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
            layout {
                Button { navigator.present(.monthPreview) } label: {
                    HStack(spacing: 6) {
                        Text("Preview month")
                        Image(systemName: "arrow.right").font(.subheadline.weight(.bold))
                    }
                }
                .accessibilityIdentifier("atlas.preview")
                .buttonStyle(AtlasActionStyle())
                Button { navigator.present(.budget) } label: {
                    Label("Edit budget", systemImage: "slider.horizontal.3")
                }
                .accessibilityIdentifier("atlas.editBudget")
                .buttonStyle(AtlasActionStyle(tone: .secondary))
            }
        }

        VStack(alignment: .leading, spacing: 11) {
            AtlasSectionTitle(title: "Cash position")
            AtlasPanel {
                cashRow(title: "Available cash", cents: book.cash, symbol: "wallet.bifold.fill",
                        tint: book.cash < 0 ? AtlasInk.coral : AtlasInk.ice)
                Divider().overlay(AtlasInk.line.opacity(0.5))
                cashRow(title: "Set aside for goals", cents: book.reserved, symbol: "scope", tint: AtlasInk.lilac)
                if book.scheduled > 0 {
                    Divider().overlay(AtlasInk.line.opacity(0.5))
                    cashRow(title: "Next goal deposits", cents: baseline.totalDeposits, symbol: "arrow.right.circle.fill", tint: AtlasInk.lime)
                }
                if book.cash < 0 {
                    Text("To cover the shortfall, adjust your budget or release cash from a funded goal.")
                        .font(.footnote).foregroundStyle(AtlasInk.coral)
                }
            }
        }
    }

    private func cashRow(title: String, cents: Int, symbol: String, tint: Color) -> some View {
        HStack(spacing: 10) {
            AtlasBadge(symbol: symbol, tint: tint, side: 32)
            AtlasMoneyRow(title: title, cents: cents, tint: cents < 0 ? AtlasInk.coral : AtlasInk.paper)
        }
    }

    private func heroAmount(_ title: String, _ cents: Int, symbol: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 6) {
                Image(systemName: symbol).font(.caption.weight(.bold)).foregroundStyle(tint).accessibilityHidden(true)
                Text(title).font(.footnote).foregroundStyle(AtlasInk.muting)
            }
            Text(AtlasMoney.display(cents))
                .font(.system(.title3, design: .rounded, weight: .semibold)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.56)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

struct AtlasBudgetIntro: View {
    let title: String
    let message: String
    var compact = false
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            AtlasLandscape(.alpine)
                .aspectRatio(compact ? 2.44 : 1.82, contentMode: .fit)
                .overlay {
                    LinearGradient(colors: [.clear, AtlasInk.surface], startPoint: UnitPoint(x: 0.5, y: 0.65), endPoint: .bottom)
                }
            VStack(alignment: .leading, spacing: 9) {
                Text(title)
                    .font(.system(compact ? .title : .largeTitle, weight: .bold)).tracking(-1.12)
                    .accessibilityAddTraits(.isHeader)
                Text(message)
                    .font(.callout).lineSpacing(2).foregroundStyle(AtlasInk.muting)
                Button(action: action) {
                    HStack(spacing: 10) {
                        Text("Set up budget")
                        Image(systemName: "arrow.right").font(.subheadline.bold())
                    }
                }
                .padding(.top, compact ? 5 : 12)
                .accessibilityIdentifier("atlas.setupBudget")
                .buttonStyle(AtlasActionStyle())
            }
            .padding([.horizontal, .bottom], compact ? 16 : 21)
            .padding(.top, -12)
        }
        .background(AtlasInk.surface)
        .modifier(AtlasHeroFrame())
    }
}

struct AtlasBudgetEditor: View {
    private enum Field: Hashable { case pay, cash, expense(AtlasEnvelope) }

    @Environment(AtlasWorkspace.self) private var workspace
    @Environment(AtlasCoordinator.self) private var navigator
    @FocusState private var editingField: Field?
    @State private var profession: AtlasProfession
    @State private var risk: AtlasRisk
    @State private var pay: String
    @State private var cash: String
    @State private var expenses: [AtlasEnvelope: String]
    @State private var error: String?
    private let isSetup: Bool

    init(book: AtlasBook) {
        isSetup = !book.hasBudget
        _profession = State(initialValue: book.scenario.profession)
        _risk = State(initialValue: book.scenario.risk)
        _pay = State(initialValue: book.hasBudget ? AtlasMoney.input(book.scenario.monthlyPay) : "")
        _cash = State(initialValue: book.hasBudget ? AtlasMoney.input(book.cash) : "")
        _expenses = State(initialValue: book.scenario.spending.mapValues { $0 == 0 ? "" : AtlasMoney.input($0) })
    }

    private var projectedMargin: Int? {
        guard let income = AtlasMoney.parse(pay) else { return nil }
        var result = income
        for category in AtlasEnvelope.recurring {
            let input = expenses[category, default: ""].trimmingCharacters(in: .whitespacesAndNewlines)
            guard !input.isEmpty else { continue }
            guard let amount = AtlasMoney.parse(input) else { return nil }
            result -= amount
        }
        return result
    }

    var body: some View {
        AtlasStack(spacing: 16) {
            AtlasPanel {
                AtlasSectionTitle(title: "Monthly income", detail: "USD")
                AtlasPicker(title: "Income source", selection: $profession, options: AtlasProfession.allCases, label: \.title)
                AtlasField(title: "Take-home pay", hint: "Enter amount", text: $pay, currency: true, icon: "arrow.down.left.circle.fill")
                    .focused($editingField, equals: .pay)
                Text("Enter 0 for a month without regular income.")
                    .font(.footnote).foregroundStyle(AtlasInk.muting)
                AtlasField(title: "Available cash", hint: "Enter balance", text: $cash, currency: true,
                           keyboard: .numbersAndPunctuation, icon: "wallet.bifold.fill", tint: AtlasInk.ice)
                    .focused($editingField, equals: .cash)
                Text("Exclude money already in goals. Use a minus sign for a shortfall.")
                    .font(.footnote).foregroundStyle(AtlasInk.muting)
            }
            AtlasPanel {
                AtlasSectionTitle(title: "Monthly expenses", detail: "USD")
                Text("Leave unused categories blank.")
                    .font(.footnote).foregroundStyle(AtlasInk.muting)
                ForEach(AtlasEnvelope.recurring) { category in
                    AtlasField(title: category.title, hint: "Optional", text: Binding(
                        get: { expenses[category, default: ""] },
                        set: { expenses[category] = $0 }
                    ), currency: true, icon: category.symbol, tint: AtlasInk.tint(for: category))
                    .focused($editingField, equals: .expense(category))
                }
            }
            AtlasPanel {
                AtlasSectionTitle(title: "Life events")
                AtlasPicker(title: "Event likelihood", selection: $risk, options: AtlasRisk.allCases, label: \.title)
                Text(risk.description).font(.footnote).foregroundStyle(AtlasInk.muting)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                if let error {
                    Text(error).font(.footnote).foregroundStyle(AtlasInk.coral)
                        .accessibilityIdentifier("atlas.budgetError")
                } else if let margin = projectedMargin {
                    AtlasMoneyRow(title: "Projected margin", cents: margin, tint: margin < 0 ? AtlasInk.coral : AtlasInk.lime)
                }
                if let field = editingField {
                    AtlasFieldBar(current: field, fields: [.pay, .cash] + AtlasEnvelope.recurring.map { .expense($0) }) {
                        editingField = $0
                    }
                } else {
                    Button("Save budget", action: saveBudget).buttonStyle(AtlasActionStyle())
                }
            }
            .frame(maxWidth: AtlasMeasure.width)
            .padding(.horizontal, AtlasMeasure.gutter)
            .padding(.vertical, editingField == nil ? 12 : 5)
            .background(AtlasInk.night)
        }
        .navigationTitle(isSetup ? "Set up budget" : "Edit budget")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: pay) { error = nil }
        .onChange(of: cash) { error = nil }
        .onChange(of: expenses) { error = nil }
    }

    private func saveBudget() {
        editingField = nil
        guard let income = AtlasMoney.parse(pay) else {
            error = "Enter take-home pay between $0 and \(AtlasMoney.display(AtlasMoney.maximum))."
            return
        }
        guard let balance = AtlasMoney.parse(cash, limit: AtlasMoney.maximumBalance, signed: true) else {
            error = "Enter an available cash balance with up to two decimal places."
            return
        }
        var draft = AtlasScenario(profession: profession, monthlyPay: income, spending: [:], risk: risk)
        for category in AtlasEnvelope.recurring {
            let input = expenses[category, default: ""].trimmingCharacters(in: .whitespacesAndNewlines)
            guard !input.isEmpty else { continue }
            guard let amount = AtlasMoney.parse(input) else {
                error = "Enter a valid nonnegative amount for \(category.title.lowercased())."
                return
            }
            if amount > 0 { draft[category] = amount }
        }
        guard workspace.reviseScenario(draft, availableCash: balance) else {
            error = "The budget could not be saved. Try again."
            return
        }
        if navigator.path.isEmpty {
            navigator.dismiss()
        } else {
            navigator.path.removeLast()
        }
    }
}

private enum AtlasEventMode: String, CaseIterable, Identifiable {
    case random, choose, quiet
    var id: Self { self }

    var title: String {
        switch self {
        case .random: "Draw a life event"
        case .choose: "Compare a life event"
        case .quiet: "Use planned amounts"
        }
    }
}

struct AtlasMonthPreview: View {
    private enum Field: Hashable { case primary, housing }

    private struct Input {
        var primary = ""
        var housing = ""
    }

    @Environment(AtlasWorkspace.self) private var workspace
    @Environment(AtlasCoordinator.self) private var navigator
    @FocusState private var editingField: Field?
    @State private var mode = AtlasEventMode.quiet
    @State private var drawn: AtlasEvent?
    @State private var selected = AtlasEvent.incomeLoss
    @State private var inputs: [AtlasEvent: Input] = [:]
    @State private var saved: AtlasMonth?
    @State private var error: String?

    private var event: AtlasEvent {
        switch mode {
        case .random: drawn ?? .quiet
        case .choose: selected
        case .quiet: .quiet
        }
    }

    var body: some View {
        if workspace.book.hasBudget {
            previewSheet
        } else {
            AtlasStack {
                AtlasBudgetIntro(title: "Start with your budget", message: "Add your own income and bills before previewing a month.") {
                    navigator.push(.budget)
                }
            }
            .navigationTitle("Preview month")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var previewSheet: some View {
        let entry = input(for: event)
        let amounts = enteredAmounts(entry)
        let impact = amounts.flatMap { event.impact(on: workspace.book.scenario, amounts: $0) }
        let month = saved ?? impact.map { workspace.book.preview(event, impact: $0) }
        return AtlasStack {
            AtlasPanel {
                AtlasSectionTitle(title: "Life event")
                if saved == nil {
                    AtlasPicker(title: "Event source", selection: $mode, options: AtlasEventMode.allCases, label: \.title)
                    if mode == .choose {
                        AtlasPicker(title: "Event to compare", selection: $selected, options: AtlasEvent.disruptions, label: \.title)
                    }
                }
                AtlasRowLabel(title: month?.event.title ?? event.title,
                              subtitle: month?.eventDetail ?? "Enter the amount you want to model.",
                              icon: month?.event.symbol ?? event.symbol,
                              tint: (month?.event ?? event) == .quiet ? AtlasInk.lime : AtlasInk.ice, trailing: "")
                if saved == nil && event != .quiet {
                    AtlasField(title: event.amountLabel, hint: "Enter amount", text: entryBinding(\.primary), currency: true)
                        .focused($editingField, equals: .primary)
                    if event == .relocation {
                        AtlasField(title: "New monthly housing", hint: "Enter amount", text: entryBinding(\.housing), currency: true)
                            .focused($editingField, equals: .housing)
                    }
                    if month == nil {
                        Text(eventInputMessage(entry, amounts: amounts)).font(.footnote).foregroundStyle(AtlasInk.muting)
                    }
                }
            }
            if let month {
                AtlasMonthSummary(month: month)
                if saved != nil {
                    Button {
                        navigator.open(.insights)
                    } label: {
                        Label("Open Insights", systemImage: "chart.bar.xaxis")
                    }
                    .buttonStyle(AtlasActionStyle())
                    AtlasUndoMonthButton(number: month.number) { saved = nil }
                } else if let amounts {
                    Text("Recording applies the amounts above and adds this month to Insights.")
                        .font(.footnote).foregroundStyle(AtlasInk.muting)
                    if let error { Text(error).font(.footnote).foregroundStyle(AtlasInk.coral) }
                    Button("Record month \(month.number)") {
                        editingField = nil
                        if let recorded = workspace.recordMonth(event, amounts: amounts, expectedNumber: month.number) {
                            error = nil
                            saved = recorded
                        } else {
                            error = "The month could not be recorded. Check the amounts and try again."
                        }
                    }
                    .accessibilityIdentifier("atlas.recordMonth")
                    .buttonStyle(AtlasActionStyle())
                }
            }
        }
        .navigationTitle(saved.map { "Month \($0.number) recorded" } ?? "Preview month \(workspace.book.nextMonth)")
        .navigationBarTitleDisplayMode(.inline)
        .atlasFieldNavigation($editingField, fields: event == .relocation ? [.primary, .housing] : [.primary])
        .onChange(of: mode) {
            if mode == .random && drawn == nil { drawn = workspace.drawEvent() }
            error = nil
        }
        .onChange(of: selected) { error = nil }
    }

    private func input(for event: AtlasEvent) -> Input {
        if let draft = inputs[event] { return draft }
        guard let previous = workspace.book.eventAmounts?[event] else { return Input() }
        return Input(primary: AtlasMoney.input(previous.primary), housing: previous.newHousing.map { AtlasMoney.input($0) } ?? "")
    }

    private func entryBinding(_ key: WritableKeyPath<Input, String>) -> Binding<String> {
        let selectedEvent = event
        return Binding(
            get: { input(for: selectedEvent)[keyPath: key] },
            set: { value in
                var draft = input(for: selectedEvent)
                draft[keyPath: key] = value
                inputs[selectedEvent] = draft
                error = nil
            }
        )
    }

    private func enteredAmounts(_ entry: Input) -> AtlasEventAmounts? {
        if event == .quiet { return AtlasEventAmounts(primary: 0) }
        guard let primary = AtlasMoney.parse(entry.primary) else { return nil }
        let housing = AtlasMoney.parse(entry.housing)
        guard event != .relocation || housing != nil else { return nil }
        return AtlasEventAmounts(primary: primary, newHousing: event == .relocation ? housing : nil)
    }

    private func eventInputMessage(_ entry: Input, amounts: AtlasEventAmounts?) -> String {
        if amounts != nil && event == .incomeLoss {
            return "Income lost can be at most \(AtlasMoney.display(workspace.book.scenario.monthlyPay)), your planned take-home pay."
        }
        if amounts != nil && event == .raise {
            return "Total monthly take-home pay must be at most \(AtlasMoney.display(AtlasMoney.maximum))."
        }
        if entry.primary.isEmpty || (event == .relocation && entry.housing.isEmpty) {
            return "Enter your amount in each field. Use 0 for an amount that does not apply."
        }
        return "Use a nonnegative amount with up to two decimal places in each field."
    }
}

struct AtlasUndoMonthButton: View {
    @Environment(AtlasWorkspace.self) private var workspace
    @State private var confirming = false
    let number: Int
    let didUndo: () -> Void

    var body: some View {
        if workspace.book.monthUndo?.number == number {
            Button("Undo recorded month", role: .destructive) { confirming = true }
                .buttonStyle(AtlasActionStyle(tone: .destructive))
                .alert("Undo month \(number)?", isPresented: $confirming) {
                    Button("Cancel", role: .cancel) {}
                    Button("Undo month", role: .destructive) {
                        if workspace.undoMonth(number) { didUndo() }
                    }
                } message: {
                    Text("This removes the latest month from Insights and restores the cash, goal balances and budget from before it was recorded.")
                }
        }
    }
}

struct AtlasMonthSummary: View {
    let month: AtlasMonth

    var body: some View {
        AtlasPanel {
            AtlasLabel("Closing cash  ·  Month \(month.number)")
            Text(AtlasMoney.display(month.closingCash))
                .font(.system(.largeTitle, design: .rounded, weight: .bold)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.47)
                .foregroundStyle(month.closingCash < 0 ? AtlasInk.coral : AtlasInk.paper)
                .contentTransition(.numericText())
            Divider().overlay(AtlasInk.line.opacity(0.55))
            AtlasMoneyRow(title: "Opening cash", cents: month.openingCash, symbol: "wallet.bifold")
            AtlasMoneyRow(title: "Take-home pay", cents: month.pay, tint: AtlasInk.lime, symbol: "arrow.down.left")
            AtlasMoneyRow(title: "Total expenses", cents: month.expenses, tint: AtlasInk.coral, symbol: "arrow.up.right")
            AtlasMoneyRow(title: "Cash set aside", cents: month.totalDeposits, tint: AtlasInk.lilac, symbol: "scope")
            if month.closingCash < 0 {
                Label("This month uses more cash than you have available.", systemImage: "exclamationmark.triangle")
                    .font(.footnote).foregroundStyle(AtlasInk.coral)
            }
        }
    }
}

struct AtlasMonthDetail: View {
    @Environment(AtlasCoordinator.self) private var navigator
    let month: AtlasMonth

    var body: some View {
        AtlasStack {
            AtlasPanel {
                AtlasRowLabel(title: month.event.title, subtitle: month.eventDetail, icon: month.event.symbol,
                              tint: AtlasInk.ice, trailing: "")
            }
            AtlasMonthSummary(month: month)
            AtlasPanel {
                AtlasSectionTitle(title: "Itemized expenses")
                ForEach(AtlasEnvelope.allCases.filter { month.spending[$0] != nil }) { category in
                    AtlasMoneyRow(title: category.title, cents: month.spending[category, default: 0],
                                  tint: AtlasInk.tint(for: category), symbol: category.symbol)
                }
            }
            if !month.deposits.isEmpty {
                AtlasPanel {
                    AtlasSectionTitle(title: "Goal deposits")
                    ForEach(month.deposits) { deposit in
                        AtlasMoneyRow(title: deposit.name, cents: deposit.amount, tint: AtlasInk.lime)
                    }
                }
            }
            AtlasUndoMonthButton(number: month.number) { navigator.dismiss() }
        }
        .navigationTitle("Month \(month.number)")
        .navigationBarTitleDisplayMode(.inline)
    }
}
