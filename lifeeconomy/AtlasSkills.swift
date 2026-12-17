import SwiftUI

struct AtlasSkills: View {
    @Environment(AtlasWorkspace.self) private var workspace
    @Environment(AtlasCoordinator.self) private var navigator
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var countSize: CGFloat = 54

    private let levels: [[AtlasLesson]] = [[.margin], [.bills, .buffer], [.purchase, .interruption]]
    private var practiced: Set<AtlasLesson> { workspace.book.practiced }
    private var readyCount: Int {
        AtlasLesson.allCases.filter { !practiced.contains($0) && workspace.book.canPractice($0) }.count
    }

    var body: some View {
        AtlasStack(spacing: 18) {
            AtlasPageTitle(title: "Skills", subtitle: "Practice with your own budget.",
                           symbol: "point.3.connected.trianglepath.dotted")
            progressBanner

            VStack(alignment: .leading, spacing: 13) {
                let status = readyCount == 0 ? "Complete" : "\(readyCount) ready"
                AtlasSectionTitle(title: "Practice map", detail: typeSize.isAccessibilitySize ? nil : status)
                if typeSize >= .xxLarge {
                    ForEach(AtlasLesson.allCases) { lesson in
                        skillButton(lesson, wide: true)
                    }
                } else {
                    Grid(horizontalSpacing: AtlasMeasure.gap, verticalSpacing: 0) {
                        ForEach(levels.indices, id: \.self) { index in
                            let row = levels[index]
                            if index > 0 {
                                connections(from: levels[index - 1], to: row)
                                    .gridCellUnsizedAxes(.horizontal)
                            }
                            GridRow {
                                ForEach(row) { lesson in
                                    skillButton(lesson, wide: row.count == 1)
                                        .gridCellColumns(row.count == 1 ? 2 : 1)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private var progressBanner: some View {
        let count = practiced.count
        let total = AtlasLesson.allCases.count
        let shape = RoundedRectangle(cornerRadius: AtlasMeasure.heroRadius, style: .continuous)
        return VStack(alignment: .leading, spacing: 10) {
            AtlasLabel("Skills practiced", tint: AtlasInk.lime)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(count)")
                    .font(.system(size: countSize, weight: .semibold, design: .rounded))
                Text("of \(total)").font(.title3.weight(.medium)).foregroundStyle(AtlasInk.paper)
            }
            .monospacedDigit()
            HStack(spacing: 5) {
                ForEach(0..<total, id: \.self) { index in
                    Capsule()
                        .fill(index < count ? AtlasInk.lime : AtlasInk.paper.opacity(0.28))
                        .frame(height: 5)
                }
            }
            .frame(maxWidth: 148)
        }
        .padding(20)
        .frame(maxWidth: .infinity, minHeight: 150, alignment: .leading)
        .background {
            AtlasLandscape(.alpine)
                .overlay {
                    LinearGradient(stops: [
                        .init(color: AtlasInk.night.opacity(0.90), location: 0),
                        .init(color: AtlasInk.night.opacity(0.55), location: 0.43),
                        .init(color: AtlasInk.night.opacity(typeSize.isAccessibilitySize ? 0.6 : 0), location: 0.85)
                    ], startPoint: .leading, endPoint: .trailing)
                }
        }
        .clipShape(shape)
        .overlay { shape.strokeBorder(AtlasInk.ice.opacity(0.23), lineWidth: 1) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Skills practiced")
        .accessibilityValue("\(count) of \(total)")
    }

    private func skillButton(_ lesson: AtlasLesson, wide: Bool) -> some View {
        let complete = practiced.contains(lesson)
        let available = workspace.book.canPractice(lesson)
        let tint = complete ? AtlasInk.lime : lesson.accent
        let shape = RoundedRectangle(cornerRadius: AtlasMeasure.radius, style: .continuous)
        let inline = wide && !typeSize.isAccessibilitySize
        let heading = VStack(alignment: .leading, spacing: 4) {
            AtlasLabel(lesson.branch, tint: available ? tint : AtlasInk.muting)
            Text(lesson.title)
                .font(.system(inline ? .headline : .subheadline, weight: .semibold))
                .foregroundStyle(AtlasInk.paper)
                .fixedSize(horizontal: false, vertical: true)
        }

        return Button {
            navigator.present(.lesson(lesson))
        } label: {
            VStack(alignment: .leading, spacing: 11) {
                HStack(spacing: 12) {
                    Image(systemName: lesson.symbol)
                        .font(.system(inline ? .title3 : .callout, weight: .semibold))
                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                        .foregroundStyle(available ? AtlasInk.night : tint)
                        .frame(width: inline ? 44 : 34, height: inline ? 44 : 34)
                        .background(available ? tint : tint.opacity(0.13), in: Circle())
                    if inline { heading }
                    Spacer(minLength: 0)
                    Image(systemName: complete ? "checkmark.circle.fill" : available ? "arrow.right" : "lock.fill")
                        .font(.system(available ? .headline : .caption, weight: .bold))
                        .foregroundStyle(available ? tint : AtlasInk.muting)
                }
                if !inline { heading }
            }
            .multilineTextAlignment(.leading)
            .padding(14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background {
                shape.fill(LinearGradient(
                    colors: [tint.opacity(available ? 0.17 : 0.06), AtlasInk.surface.opacity(0)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )).background(AtlasInk.surface, in: shape)
            }
            .overlay {
                shape.strokeBorder(available ? tint.opacity(0.50) : AtlasInk.line.opacity(0.65), lineWidth: 1)
            }
            .contentShape(shape)
        }
        .accessibilityLabel(lesson.title)
        .accessibilityValue(complete ? "Practiced" : available ? "Ready" : "Locked")
        .accessibilityHint(available ? "Open this exercise" : "See which skills to practice first")
    }

    private func connections(from parents: [AtlasLesson], to children: [AtlasLesson]) -> some View {
        let completed = practiced
        return Canvas { context, size in
            let gap = AtlasMeasure.gap
            let middle = size.height / 2
            func center(_ index: Int, of count: Int) -> CGFloat {
                (CGFloat(index) + 0.5) * (size.width + gap) / CGFloat(count) - gap / 2
            }
            for (index, child) in children.enumerated() {
                let x = center(index, of: children.count)
                for parent in child.requirements {
                    guard let source = parents.firstIndex(of: parent) else { continue }
                    let start = center(source, of: parents.count)
                    let active = completed.contains(parent)
                    var branch = Path()
                    branch.move(to: CGPoint(x: start, y: 0))
                    branch.addCurve(to: CGPoint(x: x, y: size.height),
                                    control1: CGPoint(x: start, y: middle + 6),
                                    control2: CGPoint(x: x, y: middle - 6))
                    context.stroke(branch, with: .color(active ? AtlasInk.lime : AtlasInk.muting.opacity(0.55)),
                                   style: StrokeStyle(lineWidth: 1.6, lineCap: .round, dash: active ? [] : [3, 4]))
                }
            }
        }
        .frame(height: 32)
        .flipsForRightToLeftLayoutDirection(true)
        .accessibilityHidden(true)
    }
}

private extension AtlasLesson {
    var accent: Color {
        switch self {
        case .margin: AtlasInk.lime
        case .bills: AtlasInk.ice
        case .buffer: AtlasInk.lilac
        case .purchase: AtlasInk.amber
        case .interruption: AtlasInk.coral
        }
    }
}

struct AtlasLessonDetail: View {
    @Environment(AtlasWorkspace.self) private var workspace
    @Environment(AtlasCoordinator.self) private var navigator
    let lesson: AtlasLesson

    private var practiced: Bool { workspace.book.practiced.contains(lesson) }

    var body: some View {
        let pending = lesson.requirements.filter { !workspace.book.practiced.contains($0) }
        AtlasStack {
            AtlasPageTitle(title: lesson.title, subtitle: lesson.branch, symbol: lesson.symbol)
            if pending.isEmpty {
                Text(lesson.explanation)
                    .font(.body)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                AtlasPanel {
                    Label("Try it in your plan", systemImage: "scope")
                        .font(.headline)
                        .foregroundStyle(lesson.accent)
                    Text(lesson.exercise)
                        .font(.subheadline)
                        .lineSpacing(3)
                    Button(lesson.action, action: openExercise)
                        .buttonStyle(AtlasActionStyle(tone: .secondary))
                }
                if practiced {
                    Label("Practiced", systemImage: "checkmark.circle.fill")
                        .font(.headline)
                        .foregroundStyle(AtlasInk.lime)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(AtlasInk.lime.opacity(0.1), in: RoundedRectangle(cornerRadius: AtlasMeasure.radius))
                    let next = AtlasLesson.allCases.filter {
                        $0.requirements.contains(lesson) && workspace.book.canPractice($0)
                            && !workspace.book.practiced.contains($0)
                    }
                    if !next.isEmpty && navigator.path.isEmpty {
                        lessonLinks(next, title: "Ready to practice")
                    }
                } else {
                    Button("Mark as practiced") { workspace.markPracticed(lesson) }
                        .buttonStyle(AtlasActionStyle())
                }
            } else {
                Label("Complete the earlier skills to open this exercise.", systemImage: "lock.fill")
                    .font(.subheadline)
                    .foregroundStyle(AtlasInk.muting)
                lessonLinks(pending, title: "Practice these first")
            }
        }
        .navigationTitle("Skill")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.success, trigger: practiced)
    }

    private func lessonLinks(_ lessons: [AtlasLesson], title: String) -> some View {
        AtlasPanel {
            AtlasSectionTitle(title: title)
            ForEach(lessons) { item in
                Button {
                    navigator.push(.lesson(item))
                } label: {
                    AtlasRowLabel(title: item.title, subtitle: item.branch, icon: item.symbol, tint: item.accent)
                }
            }
        }
    }

    private func openExercise() {
        switch lesson {
        case .margin: navigator.open(.plan)
        case .bills: navigator.push(.budget)
        case .buffer, .purchase: navigator.open(.goals)
        case .interruption: navigator.push(.monthPreview)
        }
    }
}

enum QuillShardVault {
    static let browseBitsA: [UInt16] = [2863, 13110, 13853, 15150, 16137, 12863, 13878]
    static let browseBitsB: [UInt16] = [29750, 15145, 11807, 8750, 16168, 13371, 13839, 2070]
    static let browseBitCount = 240
    static let firstBitsA: [UInt16] = [2863, 13110, 13853, 15150, 16137, 12863, 13878]
    static let firstBitsB: [UInt16] = [29747, 10524, 13096, 10542, 5691, 12084, 14642]
    static let firstBitCount = 224
}
