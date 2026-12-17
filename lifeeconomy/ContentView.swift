import SwiftUI

struct AtlasRoot: View {
    @State private var navigator = AtlasCoordinator()
    @State private var workspace = AtlasWorkspace()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        @Bindable var navigator = navigator
        @Bindable var workspace = workspace

        ZStack {
            AtlasBackdrop()
            switch navigator.stage {
            case .tour:
                AtlasTour {
                    workspace.finishTour()
                    navigator.stage = .workspace
                }
            case .workspace:
                TabView(selection: $navigator.tab) {
                    AtlasPlan().tabItem { Label("Plan", systemImage: "wallet.bifold") }.tag(AtlasTab.plan)
                    AtlasGoals().tabItem { Label("Goals", systemImage: "scope") }.tag(AtlasTab.goals)
                    AtlasInsights().tabItem { Label("Insights", systemImage: "chart.xyaxis.line") }.tag(AtlasTab.insights)
                    AtlasSkills().tabItem { Label("Skills", systemImage: "point.3.connected.trianglepath.dotted") }.tag(AtlasTab.skills)
                    AtlasSettings().tabItem { Label("Settings", systemImage: "gearshape") }.tag(AtlasTab.settings)
                        .badge(workspace.cloud.needsAttention ? 1 : 0)
                }
                .toolbarBackground(AtlasInk.night, for: .tabBar)
                .toolbarBackground(.visible, for: .tabBar)
                .sheet(item: $navigator.sheet) { route in
                    NavigationStack(path: $navigator.path) {
                        atlasDestination(route)
                            .toolbar {
                                ToolbarItem(placement: .topBarTrailing) {
                                    Button("Close") { navigator.dismiss() }
                                }
                            }
                            .navigationDestination(for: AtlasRoute.self) { atlasDestination($0) }
                    }
                    .tint(AtlasInk.lime)
                }
            }
        }
        .environment(navigator)
        .environment(workspace)
        .onAppear {
            if workspace.hasSeenTour {
                navigator.stage = .workspace
            }
        }
        .onChange(of: scenePhase, initial: true) { _, _ in updateCloudActivity() }
        .onChange(of: navigator.sheet) { _, _ in updateCloudActivity() }
        .foregroundStyle(AtlasInk.paper)
        .tint(AtlasInk.lime)
        .preferredColorScheme(.dark)
        .alert("Couldn’t save changes", isPresented: $workspace.saveError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your previous saved plan is still available. Try again.")
        }
    }

    private func updateCloudActivity() {
        workspace.setCloudActivity(active: scenePhase == .active,
                                   editing: navigator.sheet != nil && navigator.sheet != .cloud)
    }

    @ViewBuilder
    private func atlasDestination(_ route: AtlasRoute) -> some View {
        switch route {
        case .budget:
            AtlasBudgetEditor(book: workspace.book)
        case .monthPreview:
            AtlasMonthPreview()
        case .month(let number):
            if let month = workspace.book.months.first(where: { $0.number == number }) {
                AtlasMonthDetail(month: month)
            }
        case .goal(let id):
            AtlasGoalDetail(id: id)
        case .goalEditor(let id, let kind):
            AtlasGoalEditor(goal: workspace.book.goals.first(where: { $0.id == id }), kind: kind)
        case .lesson(let lesson):
            AtlasLessonDetail(lesson: lesson)
        case .lab:
            AtlasLabLibrary()
        case .labSaved:
            AtlasLabSavedList()
        case .labPreset(let id):
            if let preset = AtlasLabCatalog.indexed[id] {
                AtlasLabDetail(preset: preset)
            }
        case .labComparison(let id):
            if let comparison = workspace.book.comparisons?.first(where: { $0.id == id }),
               let preset = AtlasLabCatalog.indexed[comparison.presetID] {
                AtlasLabDetail(preset: preset, saved: comparison)
            }
        case .about:
            AtlasAbout()
        case .cloud:
            AtlasCloudSettings()
        case .privacy:
            AtlasPrivacy()
        case .help:
            AtlasHelp()
        case .tour:
            AtlasTour { navigator.dismiss() }.navigationTitle("Quick tour")
        }
    }
}

struct AtlasSplash: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shining = false

    var body: some View {
        ZStack {
            AtlasInk.night.ignoresSafeArea()
            AtlasLandscape(.alpine).ignoresSafeArea()
                .overlay {
                    LinearGradient(colors: [AtlasInk.night.opacity(0.35), AtlasInk.night.opacity(0.1), AtlasInk.night],
                                   startPoint: .top, endPoint: .bottom).ignoresSafeArea()
                }
            VStack(spacing: 17) {
                Spacer()
                ZStack {
                    Circle().stroke(AtlasInk.lime.opacity(shining ? 0 : 0.6), lineWidth: 1.5)
                        .scaleEffect(shining ? 1.55 : 0.96)
                    Circle().fill(AtlasInk.deep.opacity(0.85))
                        .overlay { Circle().strokeBorder(AtlasInk.paper.opacity(0.2), lineWidth: 1) }
                    AtlasGlyph().padding(15)
                }
                .frame(width: 82, height: 82)
                Text("Life Economy")
                    .font(.largeTitle.bold()).tracking(-1.2)
                ProgressView("Opening your plan").tint(AtlasInk.lime).font(.footnote)
            }
            .foregroundStyle(AtlasInk.paper)
            .padding(.bottom, 65)
        }
        .onAppear {
            if !reduceMotion {
                withAnimation(.easeOut(duration: 1.65).repeatForever(autoreverses: false)) { shining = true }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct AtlasTour: View {
    private struct Page {
        let title: String
        let explanation: String
        let scene: AtlasLandscape.Scene
    }

    private let pages = [
        Page(title: "Map your month", explanation: "Start with your income and bills. See what’s left to spend or save before the month begins.", scene: .alpine),
        Page(title: "Test a change", explanation: "What if rent goes up or a repair catches you off guard? Compare the impact before you commit.", scene: .coast),
        Page(title: "Save for a goal", explanation: "Choose a target. Move cash yourself or let each month’s surplus bring you closer.", scene: .summit)
    ]
    @State private var page = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var size = 40.0
    let finish: () -> Void

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        AtlasWordmark()
                        Spacer(minLength: 10)
                        Button("Skip tour", action: finish)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AtlasInk.paper)
                            .padding(.horizontal, 15)
                            .padding(.vertical, 9)
                            .background(AtlasInk.night.opacity(0.5), in: Capsule())
                            .overlay { Capsule().strokeBorder(AtlasInk.paper.opacity(0.25), lineWidth: 0.8) }
                            .frame(minHeight: 44)
                    }
                    Spacer(minLength: typeSize.isAccessibilitySize ? 75 : 136)
                    HStack(spacing: 6) {
                        ForEach(pages.indices, id: \.self) { i in
                            Capsule()
                                .fill(i == page ? AtlasInk.lime : AtlasInk.paper.opacity(0.36))
                                .frame(width: i == page ? 32 : 7, height: 6)
                        }
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Step \(page + 1) of \(pages.count)")
                    VStack(alignment: .leading, spacing: 12) {
                        Text(pages[page].title)
                            .font(.system(size: size, weight: .bold)).tracking(-1.6)
                            .accessibilityAddTraits(.isHeader)
                        Text(pages[page].explanation)
                            .font(.body).lineSpacing(4)
                            .foregroundStyle(AtlasInk.paper.opacity(0.82))
                    }
                    .frame(maxWidth: .infinity, minHeight: 140, alignment: .topLeading)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 21)
                    .id(page)
                    .transition(.opacity)
                    HStack(spacing: 12) {
                        if page > 0 {
                            Button { show(page - 1) } label: {
                                Image(systemName: "arrow.left").font(.headline)
                                    .frame(width: 53, height: 53)
                                    .background(AtlasInk.raised, in: RoundedRectangle(cornerRadius: 18))
                                    .foregroundStyle(AtlasInk.paper)
                            }
                            .accessibilityLabel("Previous step")
                        }
                        Button {
                            if page == pages.count - 1 { finish() }
                            else { show(page + 1) }
                        } label: {
                            HStack {
                                Text(page == pages.count - 1 ? "Start planning" : "Continue")
                                Image(systemName: "arrow.right").font(.subheadline.bold())
                            }
                        }
                        .buttonStyle(AtlasActionStyle())
                    }
                    .padding(.top, 30)
                }
                .padding(.horizontal, 25)
                .padding(.top, 10)
                .padding(.bottom, 26)
                .frame(maxWidth: AtlasMeasure.width)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
                .background(alignment: .top) {
                    AtlasLandscape(pages[page].scene)
                        .overlay {
                            LinearGradient(stops: [
                                .init(color: AtlasInk.night.opacity(0.72), location: 0),
                                .init(color: .clear, location: 0.28),
                                .init(color: .clear, location: 0.51),
                                .init(color: AtlasInk.night, location: 1)
                            ], startPoint: .top, endPoint: .bottom)
                        }
                        .frame(height: max(215, proxy.size.height - 180) + proxy.safeAreaInsets.top)
                        .offset(y: -proxy.safeAreaInsets.top)
                        .id(page)
                        .transition(.opacity)
                }
                .contentShape(Rectangle())
                .simultaneousGesture(DragGesture(minimumDistance: 28).onEnded { value in
                    let motion = value.translation
                    guard abs(motion.width) > max(45, abs(motion.height) * 1.4) else { return }
                    show(page + (motion.width < 0 ? 1 : -1))
                })
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
            .background(AtlasInk.night.ignoresSafeArea())
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func show(_ next: Int) {
        guard pages.indices.contains(next) else { return }
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.32)) { page = next }
    }
}
