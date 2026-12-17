import SwiftUI

struct AtlasGoals: View {
    @Environment(AtlasWorkspace.self) private var workspace
    @Environment(AtlasCoordinator.self) private var navigator

    var body: some View {
        let book = workspace.book
        let portfolio = AtlasGoalPortfolio(book.goals)

        AtlasStack(lazyRows: true, spacing: 18) {
            AtlasPageTitle(title: "Goals", subtitle: "Track your savings and purchases.", symbol: "scope")
            AtlasGoalBalance(saved: portfolio.saved, target: portfolio.target,
                             available: book.hasBudget ? max(0, book.cash) : nil)

            if book.goals.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    AtlasSectionTitle(title: "What are you saving for?")
                    AtlasGoalOptions { kind in
                        navigator.present(.goalEditor(nil, kind: kind))
                    }
                }
            }

            if !portfolio.active.isEmpty {
                AtlasSectionTitle(title: "Active goals", detail: "\(portfolio.active.count)")
                ForEach(portfolio.active) { goal in goalButton(goal) }
                if portfolio.scheduledCount > 1 {
                    Text("When your surplus is limited, older goals receive their monthly contributions first.")
                        .font(.footnote).foregroundStyle(AtlasInk.muting)
                }
            }
            if !portfolio.purchases.isEmpty {
                AtlasSectionTitle(title: "Recorded purchases", detail: "\(portfolio.purchases.count)")
                ForEach(portfolio.purchases.reversed()) { goal in goalButton(goal) }
            }
        }
    }

    private func goalButton(_ goal: AtlasGoal) -> some View {
        Button {
            navigator.present(.goal(goal.id))
        } label: {
            AtlasGoalCard(goal: goal).equatable()
        }
        .accessibilityHint("Opens goal details")
    }
}

private struct AtlasGoalPortfolio {
    var active: [AtlasGoal] = []
    var purchases: [AtlasGoal] = []
    var saved = 0
    var target = 0
    var scheduledCount = 0

    init(_ goals: [AtlasGoal]) {
        for goal in goals {
            if goal.isPurchased {
                purchases.append(goal)
            } else {
                active.append(goal)
                saved += goal.saved
                target += goal.target
                if goal.monthly > 0 && goal.remaining > 0 { scheduledCount += 1 }
            }
        }
    }
}

private struct AtlasGoalBalance: View {
    @Environment(AtlasCoordinator.self) private var navigator
    @ScaledMetric(relativeTo: .largeTitle) private var amountSize: CGFloat = 46
    let saved: Int
    let target: Int
    let available: Int?

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: AtlasMeasure.heroRadius, style: .continuous)
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    AtlasLabel("Total set aside", tint: AtlasInk.paper.opacity(0.9))
                    Text(AtlasMoney.display(saved))
                        .font(.system(size: amountSize, weight: .bold, design: .rounded))
                        .monospacedDigit().lineLimit(1).minimumScaleFactor(0.45)
                        .foregroundStyle(AtlasInk.paper)
                    if target > 0 {
                        Text("of \(AtlasMoney.display(target)) planned")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(AtlasInk.paper.opacity(0.9))
                    }
                }
                .accessibilityElement(children: .combine)
                Spacer(minLength: 18)
                Button {
                    navigator.present(.goalEditor(nil))
                } label: {
                    Label("New goal", systemImage: "plus")
                        .font(.subheadline.bold())
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .frame(minHeight: 44)
                        .foregroundStyle(AtlasInk.night)
                        .background(AtlasInk.lime, in: Capsule())
                }
            }
            .padding(22)
            .frame(maxWidth: .infinity, minHeight: 196, alignment: .leading)
            .background {
                AtlasLandscape(.summit)
                    .overlay {
                        LinearGradient(stops: [
                            .init(color: AtlasInk.night.opacity(0.88), location: 0),
                            .init(color: AtlasInk.night.opacity(0.58), location: 0.39),
                            .init(color: AtlasInk.night.opacity(0.05), location: 0.85)
                        ], startPoint: .leading, endPoint: .trailing)
                    }
                    .accessibilityHidden(true)
            }

            if let available {
                AtlasMoneyRow(title: "Available to move", cents: available, tint: AtlasInk.ice,
                              symbol: "arrow.left.arrow.right")
                    .padding(.horizontal, 19)
                    .padding(.vertical, 17)
            } else {
                Button {
                    navigator.present(.budget)
                } label: {
                    AtlasRowLabel(title: "Set up budget", subtitle: "Add cash to start funding goals.",
                                  icon: "wallet.bifold.fill", tint: AtlasInk.ice)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .background(AtlasInk.surface)
        .clipShape(shape)
        .overlay { shape.strokeBorder(AtlasInk.paper.opacity(0.12)).allowsHitTesting(false) }
    }
}

private extension AtlasGoalKind {
    var tint: Color { self == .purchase ? AtlasInk.lilac : AtlasInk.lime }
    var explanation: String {
        self == .purchase ? "Buy something when you reach your target." : "Set cash aside and release it as needed."
    }
}

private struct AtlasGoalOptions: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var selected: AtlasGoalKind? = nil
    let choose: (AtlasGoalKind) -> Void

    var body: some View {
        let layout = typeSize >= .xxxLarge ? AnyLayout(VStackLayout(spacing: 12)) :
            AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        layout {
            ForEach(AtlasGoalKind.allCases) { kind in
                let picked = selected == kind
                let shape = RoundedRectangle(cornerRadius: AtlasMeasure.radius, style: .continuous)
                Button {
                    choose(kind)
                } label: {
                    VStack(alignment: .leading, spacing: 5) {
                        HStack(alignment: .top, spacing: 4) {
                            AtlasGoalIllustration(kind: kind)
                                .frame(width: 72, height: 62)
                                .accessibilityHidden(true)
                            Spacer(minLength: 0)
                            Image(systemName: selected == nil ? "arrow.up.right" : picked ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: selected == nil ? 14 : 19, weight: .semibold))
                                .foregroundStyle(selected == nil || picked ? kind.tint : AtlasInk.muting)
                                .accessibilityHidden(true)
                        }
                        Text(kind.title)
                            .font(.system(.headline, design: .rounded, weight: .bold))
                            .foregroundStyle(AtlasInk.paper)
                        Text(kind.explanation)
                            .font(.footnote)
                            .foregroundStyle(AtlasInk.muting)
                    }
                    .multilineTextAlignment(.leading)
                    .padding(14)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .background {
                        shape.fill(AtlasInk.surface)
                        shape.fill(LinearGradient(colors: [kind.tint.opacity(picked ? 0.22 : 0.11), .clear],
                                                  startPoint: .topLeading, endPoint: .bottomTrailing))
                    }
                    .overlay { shape.strokeBorder(kind.tint.opacity(picked ? 0.85 : 0.22), lineWidth: picked ? 1.5 : 1) }
                    .contentShape(shape)
                }
                .accessibilityLabel(kind.title)
                .accessibilityHint(kind.explanation)
                .accessibilityAddTraits(picked ? .isSelected : [])
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

private struct AtlasGoalIllustration: View {
    let kind: AtlasGoalKind

    var body: some View {
        Canvas { context, _ in
            func face(_ vertices: [CGPoint], _ colors: [Color]) {
                var path = Path()
                path.addLines(vertices)
                path.closeSubpath()
                let rect = path.boundingRect
                context.fill(path, with: .linearGradient(Gradient(colors: colors),
                    startPoint: rect.origin, endPoint: CGPoint(x: rect.maxX, y: rect.maxY)))
                context.stroke(path, with: .color(AtlasInk.paper.opacity(0.35)), lineWidth: 0.65)
            }
            if kind == .purchase {
                let violet = AtlasInk.violet
                let plum = AtlasInk.plum
                let left = CGPoint(x: 8, y: 17), right = CGPoint(x: 56, y: 17)
                let front = CGPoint(x: 32, y: 29), base = CGPoint(x: 32, y: 56)
                face([left, front, base, CGPoint(x: 8, y: 44)], [AtlasInk.lilac, violet])
                face([front, right, CGPoint(x: 56, y: 44), base], [violet, plum])
                face([left, CGPoint(x: 32, y: 5), right, front], [AtlasInk.paper, AtlasInk.lilac])
                face([CGPoint(x: 16, y: 13), CGPoint(x: 23, y: 9.5), CGPoint(x: 47, y: 21.5),
                      CGPoint(x: 40, y: 25)], [AtlasInk.lilac, violet])
                face([CGPoint(x: 40, y: 25), CGPoint(x: 47, y: 21.5), CGPoint(x: 47, y: 33.5),
                      CGPoint(x: 43.5, y: 32), CGPoint(x: 40, y: 37)], [AtlasInk.paper, AtlasInk.lilac])
            } else {
                var shield = Path()
                shield.move(to: CGPoint(x: 32, y: 5))
                shield.addQuadCurve(to: CGPoint(x: 55, y: 13), control: CGPoint(x: 42, y: 12))
                shield.addCurve(to: CGPoint(x: 32, y: 56), control1: CGPoint(x: 56, y: 35), control2: CGPoint(x: 51, y: 46))
                shield.addCurve(to: CGPoint(x: 9, y: 13), control1: CGPoint(x: 13, y: 46), control2: CGPoint(x: 8, y: 35))
                shield.addQuadCurve(to: CGPoint(x: 32, y: 5), control: CGPoint(x: 22, y: 12))
                context.fill(shield, with: .linearGradient(Gradient(colors: [AtlasInk.lime, AtlasInk.lagoon, AtlasInk.indigo]),
                    startPoint: CGPoint(x: 17, y: 10), endPoint: CGPoint(x: 48, y: 55)))
                context.stroke(shield, with: .color(AtlasInk.lime), lineWidth: 1.5)
                let inset = shield.applying(CGAffineTransform(a: 0.79, b: 0, c: 0, d: 0.79, tx: 6.72, ty: 6))
                context.stroke(inset, with: .color(AtlasInk.paper.opacity(0.48)), lineWidth: 1)
                var check = Path()
                check.addLines([CGPoint(x: 23, y: 29), CGPoint(x: 30, y: 36), CGPoint(x: 42, y: 22)])
                context.stroke(check, with: .color(AtlasInk.paper), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
            }
            let sparkle = context.resolve(Image(systemName: "sparkle"))
            context.draw(sparkle, in: CGRect(x: 58, y: 3, width: 12, height: 15))
            context.draw(sparkle, in: CGRect(x: 1, y: 43, width: 6, height: 8))
        }
        .foregroundStyle(AtlasInk.amber)
    }
}

private struct AtlasGoalRing: View {
    let goal: AtlasGoal
    var prominent = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .caption) private var baseSize: CGFloat = 56

    var body: some View {
        let complete = goal.remaining == 0
        let accent = complete ? AtlasInk.lime : goal.kind.tint
        let width: CGFloat = prominent ? 8 : 5
        let side = prominent ? min(132, baseSize * 1.64) : min(92, baseSize)
        let percent = goal.saved * 100 / max(goal.target, 1)
        ZStack {
            Circle().stroke(accent.opacity(0.16), lineWidth: width)
            Circle()
                .trim(from: 0, to: goal.progress)
                .stroke(LinearGradient(colors: [accent, AtlasInk.ice], startPoint: .topLeading, endPoint: .bottomTrailing),
                        style: StrokeStyle(lineWidth: width, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.38), value: goal.saved)
            if complete {
                Image(systemName: "checkmark").font(.system(size: side * 0.32, weight: .bold))
            } else {
                Text("\(percent)%")
                    .font(.system(size: side * 0.23, weight: .bold, design: .rounded))
                    .monospacedDigit()
            }
        }
        .padding(width / 2)
        .frame(width: side, height: side)
        .foregroundStyle(accent)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(percent)% funded")
        .accessibilityHidden(complete)
    }
}

private struct AtlasGoalCard: View, Equatable {
    let goal: AtlasGoal
    @Environment(\.dynamicTypeSize) private var typeSize

    static func == (lhs: Self, rhs: Self) -> Bool { lhs.goal == rhs.goal }

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) :
            AnyLayout(HStackLayout(spacing: 14))
        AtlasPanel {
            layout {
                AtlasGoalRing(goal: goal)
                VStack(alignment: .leading, spacing: 4) {
                    Text(goal.name).font(.headline)
                    if let month = goal.purchasedIn {
                        Text("Month \(month) · \(AtlasMoney.display(goal.saved))")
                            .font(.subheadline.monospacedDigit()).foregroundStyle(AtlasInk.muting)
                    } else {
                        Text("\(AtlasMoney.display(goal.saved)) of \(AtlasMoney.display(goal.target))")
                            .font(.subheadline.monospacedDigit()).foregroundStyle(AtlasInk.muting)
                        Label(goal.remaining == 0 ? "Funded" : goal.kind.title, systemImage: goal.kind.symbol)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(goal.remaining == 0 ? AtlasInk.lime : goal.kind.tint)
                    }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                if !typeSize.isAccessibilitySize {
                    Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(AtlasInk.muting)
                        .accessibilityHidden(true)
                }
            }
        }
        .contentShape(RoundedRectangle(cornerRadius: AtlasMeasure.radius))
        .accessibilityElement(children: .combine)
    }
}

struct AtlasGoalEditor: View {
    private enum Field { case name, target, monthly }

    @Environment(AtlasWorkspace.self) private var workspace
    @Environment(AtlasCoordinator.self) private var navigator
    @State private var name: String
    @State private var kind: AtlasGoalKind
    @State private var target: String
    @State private var monthly: String
    @State private var error: String?
    @FocusState private var editing: Field?
    private let goal: AtlasGoal?

    init(goal: AtlasGoal?, kind: AtlasGoalKind = .purchase) {
        self.goal = goal
        _name = State(initialValue: goal?.name ?? "")
        _kind = State(initialValue: goal?.kind ?? kind)
        _target = State(initialValue: goal.map { AtlasMoney.input($0.target) } ?? "")
        _monthly = State(initialValue: goal.flatMap { $0.monthly > 0 ? AtlasMoney.input($0.monthly) : nil } ?? "")
    }

    var body: some View {
        AtlasStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 10) {
                AtlasSectionTitle(title: "Goal type")
                AtlasGoalOptions(selected: kind) { kind = $0 }
            }
            AtlasPanel {
                AtlasField(title: "Goal name", hint: "Name your goal", text: $name)
                    .textInputAutocapitalization(.sentences)
                    .focused($editing, equals: .name)
                    .submitLabel(.next)
                    .onSubmit { editing = .target }
                AtlasField(title: "Target amount", hint: "0.00", text: $target, currency: true)
                    .focused($editing, equals: .target)
                if let goal, goal.saved > 0 {
                    AtlasMoneyRow(title: "Already saved", cents: goal.saved, tint: kind.tint)
                }
                AtlasField(title: "Monthly set-aside", hint: "0.00", text: $monthly, currency: true)
                    .focused($editing, equals: .monthly)
                contributionNote
            }
            if let error { Text(error).font(.footnote).foregroundStyle(AtlasInk.coral) }
            Button(goal == nil ? "Create goal" : "Save goal", action: saveGoal)
                .buttonStyle(AtlasActionStyle())
        }
        .navigationTitle(goal == nil ? "New goal" : "Edit goal")
        .navigationBarTitleDisplayMode(.inline)
        .atlasFieldNavigation($editing, fields: [.name, .target, .monthly])
        .onChange(of: name) { error = nil }
        .onChange(of: target) { error = nil }
        .onChange(of: monthly) { error = nil }
    }

    @ViewBuilder private var contributionNote: some View {
        let saved = goal?.saved ?? 0
        if let amount = AtlasMoney.parse(target), amount > saved,
           let deposit = AtlasMoney.parse(monthly), deposit > 0, deposit <= amount {
            let count = (amount - saved + deposit - 1) / deposit
            Label("\(count) monthly \(count == 1 ? "deposit" : "deposits") if your surplus covers each contribution.",
                  systemImage: "calendar")
                .font(.footnote).foregroundStyle(kind.tint)
        } else {
            Text("Monthly contributions come from your surplus. Leave this blank to move cash manually.")
                .font(.footnote).foregroundStyle(AtlasInk.muting)
        }
    }

    private func saveGoal() {
        editing = nil
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard (1...44).contains(cleanName.count) else {
            error = "Enter a goal name of 1 to 44 characters."
            return
        }
        guard let amount = AtlasMoney.parse(target), amount > 0, amount >= (goal?.saved ?? 0) else {
            error = "Enter a positive target that covers the amount already saved."
            return
        }
        let monthlyInput = monthly.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let contribution = monthlyInput.isEmpty ? 0 : AtlasMoney.parse(monthlyInput),
              contribution <= amount else {
            error = "Enter a monthly amount between $0 and the target."
            return
        }
        workspace.addOrEditGoal(id: goal?.id, name: cleanName, kind: kind, target: amount, monthly: contribution)
        if goal == nil || navigator.path.isEmpty {
            navigator.dismiss()
        } else {
            navigator.path.removeLast()
        }
    }
}

struct AtlasGoalDetail: View {
    @Environment(AtlasWorkspace.self) private var workspace
    @Environment(AtlasCoordinator.self) private var navigator
    @State private var deleting = false
    @State private var confirmingPurchase = false
    @FocusState private var exchange: AtlasTransferField?
    let id: UUID

    var body: some View {
        if let goal = workspace.book.goals.first(where: { $0.id == id }) {
            AtlasStack(spacing: 18) {
                AtlasGoalProgress(goal: goal)
                if !goal.isPurchased {
                    if goal.kind == .purchase && goal.remaining == 0 {
                        Button("Record purchase") { confirmingPurchase = true }
                            .buttonStyle(AtlasActionStyle())
                    }
                    if workspace.book.hasBudget {
                        AtlasGoalTransfer(goal: goal, cash: workspace.book.cash, editing: $exchange)
                    } else {
                        AtlasBudgetIntro(title: "Add your available cash",
                                         message: "Set up your budget to fund this goal or see its funding timeline.") {
                            navigator.push(.budget)
                        }
                    }
                    AtlasGoalFundingPanel(goal: goal, funding: workspace.book.fundingContext).equatable()
                    Button("Edit goal") { navigator.push(.goalEditor(id)) }
                        .buttonStyle(AtlasActionStyle(tone: .secondary))
                }
                Button("Delete goal", role: .destructive) { deleting = true }
                    .buttonStyle(AtlasActionStyle(tone: .destructive))
            }
            .atlasFieldNavigation($exchange, fields: [.amount])
            .navigationTitle("Goal details")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Delete this goal?", isPresented: $deleting) {
                Button("Cancel", role: .cancel) {}
                Button("Delete goal", role: .destructive) {
                    workspace.deleteGoal(id)
                    navigator.dismiss()
                }
            } message: {
                Text(goal.isPurchased ? "This removes the purchase record. It does not restore spent cash." :
                      "Any cash saved for this goal will return to your available cash.")
            }
            .alert("Record this purchase?", isPresented: $confirmingPurchase) {
                Button("Cancel", role: .cancel) {}
                Button("Record purchase") { workspace.purchaseGoal(id) }
            } message: {
                Text("\(AtlasMoney.display(goal.saved)) will be spent from this goal’s reserve.")
            }
        }
    }
}

private struct AtlasGoalProgress: View {
    let goal: AtlasGoal
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .title) private var amountSize: CGFloat = 29

    var body: some View {
        let layout = typeSize >= .xxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) :
            AnyLayout(HStackLayout(spacing: 16))
        AtlasPanel {
            layout {
                AtlasGoalRing(goal: goal, prominent: true)
                VStack(alignment: .leading, spacing: 5) {
                    AtlasLabel(goal.isPurchased ? "Purchased" : goal.kind.title, tint: goal.kind.tint)
                    Text(goal.name).font(.headline).accessibilityAddTraits(.isHeader)
                    Text(AtlasMoney.display(goal.saved))
                        .font(.system(size: amountSize, weight: .bold, design: .rounded))
                        .monospacedDigit().lineLimit(1).minimumScaleFactor(0.55)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Divider().overlay(AtlasInk.line.opacity(0.6))
            if let month = goal.purchasedIn {
                Label("Purchase recorded in month \(month)", systemImage: "checkmark.seal.fill")
                    .font(.subheadline.weight(.medium)).foregroundStyle(AtlasInk.lime)
            } else {
                AtlasMoneyRow(title: "Target", cents: goal.target)
                if goal.remaining == 0 {
                    Label("Target reached", systemImage: "checkmark.seal.fill")
                        .font(.subheadline.weight(.medium)).foregroundStyle(AtlasInk.lime)
                } else {
                    AtlasMoneyRow(title: "Still to save", cents: goal.remaining, tint: goal.kind.tint)
                }
            }
        }
    }
}

private enum AtlasTransferField: Hashable { case amount }

private struct AtlasGoalTransfer: View {
    @Environment(AtlasWorkspace.self) private var workspace
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var choice: AtlasTransferDirection
    @State private var amount = ""
    @State private var error: String?
    @FocusState.Binding private var editing: AtlasTransferField?
    let goal: AtlasGoal
    let cash: Int

    init(goal: AtlasGoal, cash: Int, editing: FocusState<AtlasTransferField?>.Binding) {
        _editing = editing
        self.goal = goal
        self.cash = cash
        _choice = State(initialValue: goal.remaining == 0 || (cash <= 0 && goal.saved > 0) ? .release : .deposit)
    }

    private var room: Int {
        choice == .deposit ? max(0, min(goal.remaining, cash)) : goal.saved
    }

    var body: some View {
        let layout = typeSize >= .xxxLarge ? AnyLayout(VStackLayout(spacing: 6)) : AnyLayout(HStackLayout(spacing: 6))
        AtlasPanel {
            AtlasSectionTitle(title: "Move cash")
            layout {
                ForEach(AtlasTransferDirection.allCases) { direction in
                    let selected = choice == direction
                    Button {
                        choice = direction
                    } label: {
                        Label(direction == .deposit ? "Deposit" : "Release",
                              systemImage: direction == .deposit ? "arrow.down.left" : "arrow.up.right")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .foregroundStyle(selected ? AtlasInk.paper : AtlasInk.muting)
                            .background(selected ? AtlasInk.raised : .clear, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .padding(4)
            .background(AtlasInk.night, in: RoundedRectangle(cornerRadius: 16))
            if room > 0 {
                AtlasField(title: "Amount", hint: "0.00", text: $amount, currency: true).focused($editing, equals: .amount)
                layout {
                    Text("\(AtlasMoney.display(room)) available")
                        .font(.footnote.monospacedDigit()).foregroundStyle(AtlasInk.muting)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button("Use max") { amount = AtlasMoney.input(room) }
                        .font(.subheadline.weight(.semibold))
                        .frame(minHeight: 44)
                }
                if let error { Text(error).font(.footnote).foregroundStyle(AtlasInk.coral) }
                Button(choice.title, action: transfer)
                    .buttonStyle(AtlasActionStyle())
            } else {
                Text(unavailableReason).font(.subheadline).foregroundStyle(AtlasInk.muting)
            }
        }
        .onChange(of: choice) {
            amount = ""
            error = nil
            editing = nil
        }
        .onChange(of: amount) { error = nil }
        .onChange(of: goal.remaining) { _, remaining in
            if remaining == 0 { choice = .release }
            if goal.saved == 0 { choice = .deposit }
        }
        .sensoryFeedback(.success, trigger: goal.saved)
    }

    private var unavailableReason: String {
        if choice == .release { return "There’s no cash in this goal to release yet." }
        if goal.remaining == 0 { return "This goal is fully funded." }
        return "You don’t have any available cash to set aside."
    }

    private func transfer() {
        guard let value = AtlasMoney.parse(amount), value > 0, value <= room else {
            error = "Enter an amount above $0 and within the available cash."
            return
        }
        workspace.transfer(amount: value, goalID: goal.id, toGoal: choice == .deposit)
        amount = ""
        editing = nil
    }
}

private struct AtlasGoalFundingPanel: View, Equatable {
    let goal: AtlasGoal
    let funding: AtlasFundingContext?

    var body: some View {
        AtlasPanel {
            AtlasSectionTitle(title: "Funding plan")
            AtlasMoneyRow(title: "Monthly set-aside", cents: goal.monthly)
            if goal.remaining == 0 {
                Text("Monthly deposits stop when the target is reached.")
                    .font(.footnote).foregroundStyle(AtlasInk.muting)
            } else if let funding {
                AtlasMoneyRow(title: "Projected next month", cents: funding.nextDeposit(for: goal.id), tint: AtlasInk.lime)
                if goal.monthly == 0 {
                    Text("This goal is funded with manual transfers.").font(.footnote).foregroundStyle(AtlasInk.muting)
                } else if let months = funding.monthsToFund(goal.id) {
                    Label("About \(months) \(months == 1 ? "month" : "months") with your current budget and scheduled deposits.",
                          systemImage: "calendar")
                        .font(.footnote).foregroundStyle(AtlasInk.ice)
                } else {
                    Text("The current budget and scheduled deposits don’t reach this target within 120 months.")
                        .font(.footnote).foregroundStyle(AtlasInk.muting)
                }
            }
        }
    }
}

private enum AtlasTransferDirection: String, CaseIterable, Identifiable {
    case deposit, release
    var id: Self { self }
    var title: String { self == .deposit ? "Set cash aside" : "Release cash" }
}
