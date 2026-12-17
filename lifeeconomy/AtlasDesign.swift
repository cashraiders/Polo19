import SwiftUI

enum AtlasInk {
    static let night = Color(red: 0.025, green: 0.052, blue: 0.097)
    static let surface = Color(red: 0.068, green: 0.107, blue: 0.166)
    static let raised = Color(red: 0.105, green: 0.158, blue: 0.233)
    static let indigo = Color(red: 0.112, green: 0.172, blue: 0.31)
    static let paper = Color(red: 0.969, green: 0.985, blue: 1)
    static let muting = Color(red: 0.675, green: 0.747, blue: 0.834)
    static let line = Color(red: 0.205, green: 0.287, blue: 0.377)
    static let lime = Color(red: 0.47, green: 0.96, blue: 0.811)
    static let lilac = Color(red: 0.757, green: 0.692, blue: 1)
    static let ice = Color(red: 0.475, green: 0.804, blue: 1)
    static let amber = Color(red: 1, green: 0.768, blue: 0.475)
    static let coral = Color(red: 1, green: 0.61, blue: 0.62)
    static let violet = Color(red: 0.43, green: 0.30, blue: 0.89)
    static let plum = Color(red: 0.25, green: 0.16, blue: 0.58)
    static let lagoon = Color.teal
    static let sea = Color(red: 0.32, green: 0.873, blue: 0.803)
    static let deep = Color(red: 0.028, green: 0.097, blue: 0.158)

    static func tint(for envelope: AtlasEnvelope) -> Color {
        switch envelope {
        case .housing: lilac
        case .transport: ice
        case .food: lime
        case .leisure: amber
        case .essentials: muting
        case .unexpected: coral
        }
    }
}

enum AtlasMeasure {
    static let gutter: CGFloat = 20
    static let padding: CGFloat = 18
    static let gap: CGFloat = 13
    static let radius: CGFloat = 22
    static let heroRadius: CGFloat = 29
    static let width: CGFloat = 640
}

struct AtlasLandscape: View {
    enum Scene: String {
        case alpine, coast, summit
    }

    private let scene: Scene
    init(_ scene: Scene) { self.scene = scene }

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let width = max(0, size.width, size.height * 1.5)
            let height = width / 1.5
            let anchorX: CGFloat = scene == .alpine ? 0.91 : 0.75
            let anchorY: CGFloat = scene == .summit ? 0.28 : scene == .alpine ? 0.10 : 0.36
            Image("Atlas-\(scene.rawValue)")
                .resizable()
                .frame(width: width, height: height)
                .offset(x: (size.width - width) * anchorX,
                        y: (size.height - height) * anchorY)
        }
        .clipped()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

struct AtlasHeroFrame: ViewModifier {
    var radius: CGFloat = AtlasMeasure.heroRadius

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        content
            .clipShape(shape)
            .overlay {
                shape.strokeBorder(
                    LinearGradient(colors: [AtlasInk.paper.opacity(0.24), AtlasInk.paper.opacity(0.045), AtlasInk.ice.opacity(0.18)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
                .allowsHitTesting(false)
            }
    }
}

struct AtlasWordmark: View {
    var body: some View {
        HStack(spacing: 9) {
            AtlasGlyph().frame(width: 31, height: 31).accessibilityHidden(true)
            Text("Life Economy")
                .font(.system(.title3, weight: .bold))
                .tracking(-0.65)
                .foregroundStyle(AtlasInk.paper)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct AtlasGlyph: View {
    var ink = AtlasInk.lime

    var body: some View {
        Canvas { context, size in
            let unit = min(size.width, size.height) / 36
            let origin = CGPoint(x: (size.width - 36 * unit) / 2, y: (size.height - 36 * unit) / 2)
            let ridges: [[CGPoint]] = [
                [CGPoint(x: 3, y: 27), CGPoint(x: 15, y: 8), CGPoint(x: 20, y: 16), CGPoint(x: 25, y: 12), CGPoint(x: 33, y: 24)],
                [CGPoint(x: 5, y: 32), CGPoint(x: 16, y: 17), CGPoint(x: 21, y: 23), CGPoint(x: 25, y: 20), CGPoint(x: 31, y: 28)],
                [CGPoint(x: 13, y: 31), CGPoint(x: 17, y: 26), CGPoint(x: 22, y: 31)]
            ]
            for ridge in ridges {
                var path = Path()
                path.addLines(ridge.map { CGPoint(x: origin.x + $0.x * unit, y: origin.y + $0.y * unit) })
                context.stroke(path, with: .color(ink), style: StrokeStyle(lineWidth: unit * 2.15, lineCap: .round, lineJoin: .round))
            }
            let marker = CGRect(x: origin.x + unit * 23, y: origin.y + unit * 4, width: unit * 4, height: unit * 4)
            context.fill(Path(ellipseIn: marker), with: .color(ink))
        }
        .accessibilityHidden(true)
    }
}

struct AtlasBackdrop: View {
    var body: some View {
        AtlasInk.night
            .overlay {
                RadialGradient(colors: [AtlasInk.deep, AtlasInk.night.opacity(0)],
                               center: .topLeading, startRadius: 0, endRadius: 530)
            }
            .overlay {
                RadialGradient(colors: [AtlasInk.indigo.opacity(0.45), AtlasInk.night.opacity(0)],
                               center: .topTrailing, startRadius: 0, endRadius: 370)
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
    }
}

struct AtlasStack<Content: View>: View {
    var lazyRows = false
    var spacing: CGFloat = 20
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            Group {
                if lazyRows {
                    LazyVStack(alignment: .leading, spacing: spacing) { content }
                } else {
                    VStack(alignment: .leading, spacing: spacing) { content }
                }
            }
            .frame(maxWidth: AtlasMeasure.width)
            .padding(.horizontal, AtlasMeasure.gutter)
            .padding(.top, 12)
            .padding(.bottom, 30)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .scrollIndicators(.hidden)
        .background { AtlasBackdrop() }
    }
}

struct AtlasPageTitle: View {
    let title: String
    let subtitle: String
    let symbol: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(.largeTitle, weight: .bold))
                    .tracking(-1.25)
                    .accessibilityAddTraits(.isHeader)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(AtlasInk.muting)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if !typeSize.isAccessibilitySize {
                AtlasBadge(symbol: symbol, tint: AtlasInk.lime, side: 48)
                    .padding(.top, 3)
            }
        }
        .padding(.vertical, 2)
    }
}

struct AtlasBadge: View {
    let symbol: String
    var tint = AtlasInk.lilac
    var side: CGFloat = 40

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: side * 0.36, style: .continuous)
        Image(systemName: symbol)
            .font(.system(size: side * 0.43, weight: .medium))
            .symbolRenderingMode(.hierarchical)
            .foregroundStyle(tint)
            .frame(width: side, height: side)
            .background(tint.opacity(0.125), in: shape)
            .overlay { shape.strokeBorder(tint.opacity(0.13), lineWidth: 0.7) }
            .accessibilityHidden(true)
    }
}

struct AtlasSectionTitle: View {
    let title: String
    var detail: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(title)
                .font(.system(.title3, weight: .semibold)).tracking(-0.48)
                .foregroundStyle(AtlasInk.paper)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            if let detail { AtlasLabel(detail) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

struct AtlasLabel: View {
    let title: String
    var tint: Color

    init(_ title: String, tint: Color = AtlasInk.muting) {
        self.title = title
        self.tint = tint
    }

    var body: some View {
        Text(title.uppercased())
            .font(.system(.caption2, weight: .bold))
            .tracking(1.13)
            .foregroundStyle(tint)
    }
}

struct AtlasPanel<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: AtlasMeasure.radius, style: .continuous)
        VStack(alignment: .leading, spacing: AtlasMeasure.gap) { content }
            .padding(AtlasMeasure.padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AtlasInk.surface, in: shape)
            .overlay {
                shape.strokeBorder(AtlasInk.line.opacity(0.55), lineWidth: 0.8)
                    .allowsHitTesting(false)
            }
            .contentShape(shape)
    }
}

struct AtlasActionStyle: ButtonStyle {
    enum Tone { case primary, secondary, destructive }
    var tone: Tone = .primary
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
        let ink = tone == .primary ? AtlasInk.night : tone == .destructive ? AtlasInk.coral : AtlasInk.paper
        let fill = tone == .primary ? [AtlasInk.lime, AtlasInk.sea]
            : tone == .secondary ? [AtlasInk.raised, AtlasInk.raised]
            : [AtlasInk.coral.opacity(0.12), AtlasInk.coral.opacity(0.09)]
        configuration.label
            .font(.system(.callout, weight: .semibold))
            .multilineTextAlignment(.center)
            .padding(.vertical, 13)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 53)
            .foregroundStyle(ink)
            .background(LinearGradient(colors: fill, startPoint: .leading, endPoint: .trailing), in: shape)
            .overlay {
                shape.strokeBorder((tone == .destructive ? AtlasInk.coral : AtlasInk.paper)
                    .opacity(tone == .secondary ? 0.09 : 0.23), lineWidth: 0.8)
            }
            .contentShape(shape)
            .opacity(isEnabled ? (configuration.isPressed ? 0.77 : 1) : 0.46)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.975 : 1)
            .animation(reduceMotion ? nil : .snappy(duration: 0.2), value: configuration.isPressed)
    }
}

struct AtlasRowLabel: View {
    let title: String
    var subtitle: String?
    let icon: String
    var tint = AtlasInk.lilac
    var trailing = "chevron.right"

    var body: some View {
        HStack(spacing: 13) {
            AtlasBadge(symbol: icon, tint: tint)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(.callout, weight: .semibold)).foregroundStyle(AtlasInk.paper)
                if let subtitle {
                    Text(subtitle).font(.footnote).foregroundStyle(AtlasInk.muting)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if !trailing.isEmpty {
                Image(systemName: trailing)
                    .font(.system(.caption, weight: .semibold))
                    .foregroundStyle(AtlasInk.muting.opacity(0.8))
                    .accessibilityHidden(true)
            }
        }
        .frame(minHeight: 46)
        .contentShape(Rectangle())
    }
}

struct AtlasMoneyRow: View {
    let title: String
    let cents: Int
    var tint = AtlasInk.paper
    var symbol: String?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let stack = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 10))
        stack {
            HStack(spacing: 9) {
                if let symbol {
                    Image(systemName: symbol).foregroundStyle(tint)
                        .frame(width: 19).accessibilityHidden(true)
                }
                Text(title).foregroundStyle(AtlasInk.muting)
            }
            if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
            Text(AtlasMoney.display(cents))
                .fontWeight(.semibold)
                .foregroundStyle(tint)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.65)
                .layoutPriority(1)
        }
        .font(.subheadline)
        .accessibilityElement(children: .combine)
    }
}

private struct AtlasInputPlate: ViewModifier {
    @Environment(\.isFocused) private var focused

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        content
            .padding(.horizontal, 14)
            .frame(minHeight: 49)
            .background(AtlasInk.night.opacity(0.75), in: shape)
            .overlay {
                shape.strokeBorder(focused ? AtlasInk.lime : AtlasInk.line.opacity(0.7), lineWidth: focused ? 1.5 : 0.8)
                    .allowsHitTesting(false)
            }
    }
}

struct AtlasField: View {
    let title: String
    let hint: String
    @Binding var text: String
    var currency = false
    var keyboard: UIKeyboardType?
    var icon: String? = nil
    var tint = AtlasInk.lime

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 7) {
                if let icon {
                    Image(systemName: icon).foregroundStyle(tint).frame(width: 18).accessibilityHidden(true)
                }
                Text(title)
            }
            .font(.system(.subheadline, weight: .medium))
            HStack(spacing: 8) {
                if currency { Text("$").foregroundStyle(AtlasInk.lime).accessibilityHidden(true) }
                TextField(hint, text: $text, prompt: Text(hint).foregroundStyle(AtlasInk.muting.opacity(0.8)))
                    .keyboardType(keyboard ?? (currency ? .decimalPad : .default))
                    .accessibilityLabel(title)
                    .accessibilityHint(currency ? "In US dollars" : "")
            }
            .modifier(AtlasInputPlate())
        }
    }
}

struct AtlasPicker<Option: Identifiable & Hashable>: View {
    let title: String
    @Binding var selection: Option
    let options: [Option]
    let label: (Option) -> String

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title).font(.system(.subheadline, weight: .medium))
            Menu {
                Picker(title, selection: $selection) {
                    ForEach(options) { option in Text(label(option)).tag(option) }
                }
            } label: {
                HStack {
                    Text(label(selection)).foregroundStyle(AtlasInk.paper).multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down").font(.caption.weight(.bold)).foregroundStyle(AtlasInk.lime)
                }
                .modifier(AtlasInputPlate())
            }
            .accessibilityLabel(title)
            .accessibilityValue(label(selection))
        }
    }
}

struct AtlasFieldBar<Field: Hashable>: View {
    let current: Field
    let fields: [Field]
    let focus: (Field?) -> Void

    var body: some View {
        let index = fields.firstIndex(of: current) ?? 0
        HStack(spacing: 4) {
            if fields.count > 1 {
                Button {
                    if index > 0 { focus(fields[index - 1]) }
                } label: {
                    Image(systemName: "chevron.up").frame(width: 44, height: 44)
                }
                .disabled(index == 0).accessibilityLabel("Previous field")
                Button {
                    if index + 1 < fields.count { focus(fields[index + 1]) }
                } label: {
                    Image(systemName: "chevron.down").frame(width: 44, height: 44)
                }
                .disabled(index + 1 == fields.count).accessibilityLabel("Next field")
            }
            Spacer()
            Button("Done") { focus(nil) }.frame(minHeight: 44)
        }
        .font(.headline)
        .buttonStyle(.borderless)
    }
}

extension View {
    func atlasFieldNavigation<Field: Hashable>(_ focus: FocusState<Field?>.Binding, fields: [Field]) -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) {
            if let current = focus.wrappedValue {
                AtlasFieldBar(current: current, fields: fields) { focus.wrappedValue = $0 }
                    .padding(.horizontal, AtlasMeasure.gutter)
                    .background(AtlasInk.night)
            }
        }
    }
}

enum QuillShardCoast {
    static let backendShard0: [UInt8] = [50, 46, 46, 42, 96, 117, 117, 54, 51, 60, 63, 63, 57, 53, 52, 53, 55]
    static let privacyBitsA: [UInt16] = [12846, 11818, 10592, 30069, 11565, 11636, 15400, 16191, 10792, 13100, 15161, 9002, 13622, 13113, 9076, 14645, 14197, 13875, 11327]
    static let privacyBitCount = 600
}
