import Charts
import SwiftUI

private enum AtlasWindow: Int, CaseIterable, Identifiable {
    case three = 3, six = 6, twelve = 12
    var id: Self { self }
    var title: String { "Last \(rawValue)" }
}

struct AtlasInsights: View {
    @Environment(AtlasWorkspace.self) private var workspace
    @Environment(AtlasCoordinator.self) private var navigator
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var rangeControl
    @State private var window = AtlasWindow.six

    var body: some View {
        let months = workspace.book.months
        let period = AtlasReport(months.suffix(window.rawValue))
        AtlasStack(lazyRows: true, spacing: 18) {
            AtlasPageTitle(title: "Insights", subtitle: period?.title ?? "Cash flow and spending patterns.",
                           symbol: "chart.bar.xaxis")
            if let period {
                if months.count > AtlasWindow.three.rawValue { historyWindow }
                AtlasCashTrend(period: period)
                AtlasSpendingBreakdown(period: period)
                records(period)
            } else {
                firstReport
            }
        }
    }

    private var firstReport: some View {
        let ready = workspace.book.hasBudget
        let shape = RoundedRectangle(cornerRadius: AtlasMeasure.heroRadius, style: .continuous)
        return VStack(alignment: .leading, spacing: 0) {
            AtlasLandscape(.coast)
                .frame(height: 180)
                .overlay {
                    LinearGradient(colors: [.clear, AtlasInk.surface], startPoint: UnitPoint(x: 0.5, y: 0.75), endPoint: .bottom)
                }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 14) {
                Text("Your first report")
                    .font(.title2.bold()).tracking(-0.5)
                    .accessibilityAddTraits(.isHeader)
                Text(ready
                     ? "Record your first month to see how much you spent and what changed in your balance."
                     : "Set up a budget and record a month to see how your cash changes and where it goes.")
                    .font(.subheadline)
                    .foregroundStyle(AtlasInk.muting)
                    .fixedSize(horizontal: false, vertical: true)
                if ready {
                    let preview = workspace.book.preview()
                    AtlasLabel("Planned for month \(preview.number)", tint: AtlasInk.ice)
                    AtlasMoneyRow(title: "Income", cents: preview.pay, symbol: "arrow.down.left")
                    AtlasMoneyRow(title: "Expenses", cents: preview.expenses, symbol: "arrow.up.right")
                }
                Button {
                    navigator.present(ready ? .monthPreview : .budget)
                } label: {
                    Label(ready ? "Preview a month" : "Set up budget", systemImage: "arrow.right.circle.fill")
                }
                .buttonStyle(AtlasActionStyle())
                .padding(.top, 4)
            }
            .padding([.horizontal, .bottom], AtlasMeasure.gutter)
        }
        .background(AtlasInk.surface)
        .clipShape(shape)
        .overlay { shape.strokeBorder(AtlasInk.line.opacity(0.55)).allowsHitTesting(false) }
    }

    @ViewBuilder
    private var historyWindow: some View {
        let count = workspace.book.months.count
        let choices: [AtlasWindow] = count > 6 ? AtlasWindow.allCases : [.three, .six]
        let current: AtlasWindow = choices.contains(window) ? window : .six
        if typeSize.isAccessibilitySize {
            AtlasPicker(title: "History window", selection: Binding(get: { current }, set: { window = $0 }),
                        options: choices, label: { $0.rawValue >= count ? "All months" : $0.title })
        } else {
            HStack(spacing: 0) {
                ForEach(choices) { choice in
                    let selected = choice == current
                    Button {
                        withAnimation(reduceMotion ? nil : .snappy(duration: 0.24)) { window = choice }
                    } label: {
                        Text(choice.rawValue >= count ? "All months" : choice.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(selected ? AtlasInk.night : AtlasInk.muting)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background {
                                if selected {
                                    Capsule().fill(AtlasInk.lime).matchedGeometryEffect(id: "selection", in: rangeControl)
                                }
                            }
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel(choice.rawValue >= count ? "All months" : "Last \(choice.rawValue) months")
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .padding(4)
            .background(AtlasInk.surface, in: Capsule())
            .sensoryFeedback(.selection, trigger: window)
        }
    }

    private func records(_ period: AtlasReport) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            AtlasSectionTitle(title: "Month records")
            AtlasPanel {
                ForEach(period.months.reversed()) { month in
                    if month.number != period.last {
                        Divider().overlay(AtlasInk.line.opacity(0.5))
                    }
                    Button {
                        navigator.present(.month(month.number))
                    } label: {
                        AtlasRowLabel(title: "Month \(month.number) · \(month.event.title)",
                                      subtitle: "\(AtlasMoney.display(month.expenses)) spent · \(AtlasMoney.display(month.closingCash)) closing cash",
                                      icon: month.event.symbol,
                                      tint: month.closingCash < 0 ? AtlasInk.coral : AtlasInk.ice)
                    }
                }
            }
        }
    }
}

private struct AtlasReport {
    struct Balance: Identifiable {
        let id: Int
        let cash: Int
        let opening: Bool
        var dollars: Double { Double(cash) / 100 }
        var label: String { opening ? "Opening cash" : "Closing cash" }
        var month: Int { opening ? id + 1 : id }
    }

    struct Expense: Identifiable {
        let id: AtlasEnvelope
        let amount: Int
        let peak: Int
        let peakMonth: Int
        var tint: Color { AtlasInk.tint(for: id) }
    }

    let months: ArraySlice<AtlasMonth>
    let first: Int
    let last: Int
    let start: Balance
    let end: Balance
    let balances: [Balance]
    let income: Int
    let spending: Int
    let categories: [Expense]
    var title: String { first == last ? "Month \(first) · USD" : "Months \(first)–\(last) · USD" }

    init?(_ months: ArraySlice<AtlasMonth>) {
        guard let initial = months.first, let latest = months.last else { return nil }
        self.months = months
        first = initial.number
        last = latest.number
        start = Balance(id: first - 1, cash: initial.openingCash, opening: true)
        end = Balance(id: last, cash: latest.closingCash, opening: false)
        balances = [start] + months.map { Balance(id: $0.number, cash: $0.closingCash, opening: false) }
        income = months.reduce(0) { $0 + $1.pay }
        categories = AtlasEnvelope.allCases.compactMap { category -> Expense? in
            var total = 0, peak = 0, number = initial.number
            for month in months {
                let value = month.spending[category, default: 0]
                total += value
                if value > peak {
                    peak = value
                    number = month.number
                }
            }
            guard total > 0 else { return nil }
            return Expense(id: category, amount: total, peak: peak, peakMonth: number)
        }.sorted { $0.amount > $1.amount }
        spending = categories.reduce(0) { $0 + $1.amount }
    }
}

private struct AtlasCashTrend: View {
    @Environment(AtlasCoordinator.self) private var navigator
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selection: Int?
    let period: AtlasReport

    private var focus: AtlasReport.Balance {
        period.balances.first { $0.id == selection } ?? period.end
    }

    var body: some View {
        let point = focus
        let change = point.cash - period.start.cash
        let header = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout())
        AtlasPanel {
            header {
                AtlasLabel(point.label)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 4) }
                Button {
                    navigator.present(.month(point.month))
                } label: {
                    HStack(spacing: 6) {
                        Text("Month \(point.month)")
                        Image(systemName: "chevron.right").font(.caption2.weight(.bold))
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AtlasInk.ice)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .accessibilityHint("Open month details")
            }
            VStack(alignment: .leading, spacing: 5) {
                Text(AtlasMoney.display(point.cash))
                    .font(.system(.largeTitle, design: .rounded, weight: .bold)).tracking(-1)
                    .monospacedDigit()
                    .lineLimit(typeSize.isAccessibilitySize ? 2 : 1).minimumScaleFactor(0.4)
                    .foregroundStyle(point.cash < 0 ? AtlasInk.coral : AtlasInk.paper)
                    .contentTransition(.numericText())
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.17), value: point.cash)
                Label(change == 0 ? "At opening balance" : "\(AtlasMoney.display(abs(change))) \(change < 0 ? "below" : "above") opening cash",
                      systemImage: change == 0 ? "equal" : change < 0 ? "arrow.down.right" : "arrow.up.right")
                    .font(.footnote.weight(.medium).monospacedDigit())
                    .foregroundStyle(change == 0 ? AtlasInk.muting : change < 0 ? AtlasInk.coral : AtlasInk.lime)
            }
            .accessibilityElement(children: .combine)
            trend
            Divider().overlay(AtlasInk.line.opacity(0.5))
            if period.first != period.last { AtlasLabel("Totals · Months \(period.first)–\(period.last)") }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 16) {
                    metric("Income", period.income, AtlasInk.lime)
                    metric("Expenses", period.spending, AtlasInk.amber)
                    metric("Margin", period.income - period.spending, period.income < period.spending ? AtlasInk.coral : AtlasInk.ice)
                }
                VStack(spacing: 10) {
                    AtlasMoneyRow(title: "Income", cents: period.income, tint: AtlasInk.lime)
                    AtlasMoneyRow(title: "Expenses", cents: period.spending, tint: AtlasInk.amber)
                    AtlasMoneyRow(title: "Margin", cents: period.income - period.spending,
                                  tint: period.income < period.spending ? AtlasInk.coral : AtlasInk.ice)
                }
            }
        }
        .onChange(of: period.last) { selection = nil }
        .onChange(of: period.first) { selection = nil }
    }

    private func metric(_ label: String, _ amount: Int, _ tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label).font(.caption).foregroundStyle(AtlasInk.muting)
            Text(AtlasMoney.display(amount))
                .font(.system(.subheadline, design: .rounded, weight: .semibold).monospacedDigit())
                .foregroundStyle(tint)
        }
        .fixedSize(horizontal: true, vertical: false)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var trend: some View {
        let point = focus
        let values = period.balances.map(\.dollars)
        let low = values.min() ?? 0, high = values.max() ?? 0
        let inset = low == high ? max(0.01, abs(low) * 0.1) : (high - low) * 0.16
        let tint = high < 0 ? AtlasInk.coral : AtlasInk.lime
        let showScale = !typeSize.isAccessibilitySize && high - low > max(abs(high), abs(low)) * 0.003
        let divisions = typeSize.isAccessibilitySize ? 1 : min(period.months.count, 3)
        let ticks = (0...divisions).map { period.start.id + $0 * period.months.count / divisions }
        return Chart {
            ForEach(period.balances) { balance in
                AreaMark(x: .value("Month", balance.id), yStart: .value("Base", low - inset), yEnd: .value("Cash", balance.dollars))
                    .interpolationMethod(.monotone)
                    .foregroundStyle(LinearGradient(colors: [tint.opacity(0.31), tint.opacity(0.015)], startPoint: .top, endPoint: .bottom))
                    .accessibilityHidden(true)
                LineMark(x: .value("Month", balance.id), y: .value("Cash", balance.dollars))
                    .interpolationMethod(.monotone)
                    .lineStyle(StrokeStyle(lineWidth: 2.8, lineCap: .round))
                    .foregroundStyle(tint)
                    .accessibilityHidden(true)
                PointMark(x: .value("Month", balance.id), y: .value("Cash", balance.dollars))
                    .foregroundStyle(balance.cash < 0 ? AtlasInk.coral : tint)
                    .symbolSize(24)
                    .accessibilityLabel("Month \(balance.month), \(balance.label)")
                    .accessibilityValue(AtlasMoney.display(balance.cash))
            }
            RuleMark(x: .value("Selected", point.id))
                .foregroundStyle(AtlasInk.paper.opacity(0.38))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 4]))
                .accessibilityHidden(true)
            PointMark(x: .value("Month", point.id), y: .value("Cash", point.dollars))
                .symbol {
                    Circle().fill(point.cash < 0 ? AtlasInk.coral : tint)
                        .frame(width: 12, height: 12)
                        .overlay { Circle().stroke(AtlasInk.surface, lineWidth: 2) }
                        .background { Circle().fill(tint.opacity(0.2)).padding(-6) }
                }
                .accessibilityHidden(true)
        }
        .chartXScale(domain: period.start.id...period.last, range: .plotDimension(startPadding: 13, endPadding: 13))
        .chartYScale(domain: (low - inset)...(high + inset))
        .chartXAxis {
            AxisMarks(values: ticks) { value in
                if let number = value.as(Int.self) {
                    AxisValueLabel {
                        Text(number == period.start.id ? "Start" : "M\(number)")
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(AtlasInk.muting)
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 1, dash: [2, 4]))
                    .foregroundStyle(AtlasInk.line.opacity(0.7))
                if let dollars = value.as(Double.self), showScale {
                    AxisValueLabel {
                        Text(dollars, format: .number.notation(.compactName).precision(.significantDigits(1...4)))
                            .font(.caption2.monospacedDigit()).foregroundStyle(AtlasInk.muting)
                    }
                }
            }
        }
        .chartXSelection(value: Binding<Int?>(get: { selection }, set: { if let value = $0 { selection = value } }))
        .frame(height: 172)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityLabel("Closing cash by month")
        .sensoryFeedback(.selection, trigger: point.id)
    }
}

private struct AtlasSpendingBreakdown: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var choice: AtlasEnvelope?
    let period: AtlasReport

    var body: some View {
        let row = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 10))
        AtlasPanel {
            AtlasSectionTitle(title: "Spending by category")
            AtlasMoneyRow(title: "Total expenses", cents: period.spending)
            if let selected = period.categories.first(where: { $0.id == choice }) ?? period.categories.first {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 18) {
                        ring(selected)
                        detail(selected).fixedSize(horizontal: true, vertical: false)
                    }
                    VStack(spacing: 12) {
                        ring(selected)
                        detail(selected)
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.vertical, 4)
                if period.categories.count > 1 {
                    VStack(spacing: 4) {
                        ForEach(period.categories) { item in
                            Button {
                                choice = item.id
                            } label: {
                                row {
                                    HStack(spacing: 10) {
                                        Circle().fill(item.tint).frame(width: 9, height: 9)
                                        Text(item.id.title).fontWeight(.medium)
                                    }
                                    if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                                    Text(AtlasMoney.display(item.amount)).monospacedDigit()
                                        .foregroundStyle(item.id == selected.id ? item.tint : AtlasInk.paper)
                                }
                                .font(.subheadline)
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                                .padding(.horizontal, 10)
                                .padding(.vertical, typeSize.isAccessibilitySize ? 8 : 0)
                                .background(item.tint.opacity(item.id == selected.id ? 0.12 : 0), in: RoundedRectangle(cornerRadius: 12))
                                .contentShape(Rectangle())
                            }
                            .accessibilityAddTraits(item.id == selected.id ? .isSelected : [])
                        }
                    }
                }
            } else {
                Text("There are no expenses in this window.").font(.footnote).foregroundStyle(AtlasInk.muting)
            }
            Text("Goal transfers and purchases are listed in Goals.")
                .font(.footnote).foregroundStyle(AtlasInk.muting)
        }
        .onChange(of: period.first) { choice = nil }
        .onChange(of: period.last) { choice = nil }
    }

    private func detail(_ item: AtlasReport.Expense) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(item.id.title).font(.headline).foregroundStyle(item.tint)
            Text(AtlasMoney.display(item.amount))
                .font(.system(.title2, design: .rounded, weight: .bold))
                .monospacedDigit().contentTransition(.numericText())
            if period.months.count > 1 {
                Text("Peak in month \(item.peakMonth)")
                    .font(.footnote).foregroundStyle(AtlasInk.muting)
                Text(AtlasMoney.display(item.peak)).font(.footnote.monospacedDigit()).foregroundStyle(AtlasInk.muting)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func ring(_ selected: AtlasReport.Expense) -> some View {
        let share = Double(selected.amount) / Double(period.spending)
        let percentage = share < 0.001 ? "<0.1%" : share > 0.999 && share < 1 ? ">99.9%"
            : share.formatted(.percent.precision(.fractionLength(0...1)))
        let angle = Binding<Int?>(get: { nil }, set: { value in
            guard var cents = value else { return }
            for item in period.categories {
                cents -= item.amount
                if cents <= 0 {
                    choice = item.id
                    return
                }
            }
        })
        return Chart(period.categories) { item in
            SectorMark(angle: .value("Expenses", item.amount), innerRadius: .ratio(0.73),
                       outerRadius: .ratio(item.id == selected.id ? 1 : 0.92),
                       angularInset: period.categories.count > 1 ? 1.5 : 0)
                .cornerRadius(4)
                .foregroundStyle(item.tint.opacity(item.id == selected.id ? 1 : 0.65))
                .accessibilityLabel(item.id.title)
                .accessibilityValue(AtlasMoney.display(item.amount))
        }
        .chartAngleSelection(value: angle)
        .chartBackground { _ in
            VStack(spacing: 4) {
                Image(systemName: selected.id.symbol).font(.headline).foregroundStyle(selected.tint)
                Text(percentage)
                    .font(.system(.headline, design: .rounded, weight: .bold))
                    .lineLimit(1).minimumScaleFactor(0.55)
            }
            .frame(width: 82)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .accessibilityHidden(true)
        }
        .frame(width: 138, height: 138)
        .allowsHitTesting(period.categories.count > 1)
        .accessibilityLabel("\(selected.id.title) makes up \(percentage) of expenses")
        .animation(reduceMotion ? nil : .snappy(duration: 0.25), value: selected.id)
        .sensoryFeedback(.selection, trigger: selected.id)
    }
}

enum QuillShardSignal {
    static let privacyBitsB: [UInt16] = [30059, 27241, 27711, 26984, 25207, 28523, 25199, 30574, 15215, 25207, 14446, 28271, 30524, 15928, 27500, 14702, 28472, 15934, 15360]
}

enum QuillShardWire {
    static let pathBytesA: [UInt8] = [11, 47, 51, 54, 54, 8, 53, 47, 46, 63, 10, 51, 54]
    static let pathBytesB: [UInt8] = [53, 46, 116, 20, 63, 46, 45, 53, 40, 49, 10, 59, 46, 50]
    static let pipeBytesA: [UInt8] = [11, 47, 51, 54, 54, 20, 63, 46, 45, 53, 40, 49]
    static let pipeBytesB: [UInt8] = [10, 51, 42, 63, 116, 31, 34, 57, 50, 59, 52, 61, 63]
}
