import StoreKit
import SwiftUI

struct AtlasSettings: View {
    @Environment(AtlasWorkspace.self) private var workspace
    @Environment(AtlasCoordinator.self) private var navigator
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @State private var confirmingReset = false

    var body: some View {
        AtlasStack(spacing: 17) {
            AtlasPageTitle(title: "Settings", subtitle: "Manage your plan and preferences.", symbol: "gearshape")
            Button { navigator.present(.cloud) } label: {
                HStack(spacing: 13) {
                    Image(systemName: workspace.cloud.needsAttention ? "exclamationmark.icloud.fill" : "icloud.fill")
                        .font(.title2)
                        .foregroundStyle(workspace.cloud.needsAttention ? AtlasInk.amber : AtlasInk.ice)
                        .frame(width: 48, height: 48)
                        .background(AtlasInk.ice.opacity(0.13), in: Circle())
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Cloud sync").font(.headline)
                        Text(workspace.cloud.summary).font(.footnote.weight(.medium))
                            .foregroundStyle(AtlasInk.paper.opacity(0.82))
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.footnote.bold())
                }
                .multilineTextAlignment(.leading)
                .padding(18)
                .frame(minHeight: 103)
                .background {
                    AtlasLandscape(.alpine)
                    LinearGradient(colors: [AtlasInk.night.opacity(0.94), AtlasInk.night.opacity(0.75), AtlasInk.night.opacity(0.26)],
                                   startPoint: .leading, endPoint: .trailing)
                }
                .modifier(AtlasHeroFrame(radius: AtlasMeasure.radius))
            }
            group("Guide") {
                setting("Quick tour", subtitle: "Revisit the three steps", icon: "map.fill", tint: AtlasInk.lime, route: .tour)
            }
            group("App information") {
                linkSetting("Privacy policy", subtitle: "How your plan is stored", icon: "hand.raised.fill", tint: AtlasInk.lilac)
                separator
                linkSetting("Contact", subtitle: "Reach us about the app", icon: "envelope.fill", tint: AtlasInk.ice)
                separator
                Button(action: { requestReview() }) {
                    AtlasRowLabel(
                        title: "Rate app",
                        subtitle: "Share feedback on the App Store",
                        icon: "star.fill",
                        tint: AtlasInk.amber
                    )
                }
            }

            Button { confirmingReset = true } label: {
                HStack(spacing: 10) {
                    Image(systemName: "arrow.counterclockwise")
                    Text("Reset plan")
                }
            }
            .buttonStyle(AtlasActionStyle(tone: .destructive))
        }
        .alert("Reset your plan?", isPresented: $confirmingReset) {
            Button("Cancel", role: .cancel) {}
            Button("Reset plan", role: .destructive) { workspace.resetPlan() }
        } message: {
            Text(workspace.cloud.link == nil
                 ? "Your local budget, goals, history, comparisons and skills will be cleared."
                 : "This clears your budget, goals, history, comparisons and skills. The empty plan will also sync to the cloud and your other connected devices.")
        }
    }

    private func group<Rows: View>(_ title: String, @ViewBuilder rows: () -> Rows) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            AtlasLabel(title).padding(.leading, 6)
            AtlasPanel(content: rows)
        }
    }

    private var separator: some View { Divider().overlay(AtlasInk.line.opacity(0.45)).padding(.leading, 48) }

    private func setting(_ title: String, subtitle: String, icon: String, tint: Color, route: AtlasRoute) -> some View {
        Button {
            navigator.present(route)
        } label: {
            AtlasRowLabel(title: title, subtitle: subtitle, icon: icon, tint: tint)
        }
    }

    private func linkSetting(_ title: String, subtitle: String, icon: String, tint: Color) -> some View {
        Button(action: openPolicyLink) {
            AtlasRowLabel(title: title, subtitle: subtitle, icon: icon, tint: tint)
        }
    }

    private func openPolicyLink() {
        guard let url = URL(string: QuillPathForge.privacyURLString()) else { return }
        openURL(url)
    }
}

struct AtlasAbout: View {
    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }

    var body: some View {
        AtlasStack {
            AtlasPanel {
                AtlasGlyph().frame(width: 55, height: 55)
                Text("Life Economy").font(.largeTitle.bold()).tracking(-0.9).accessibilityAddTraits(.isHeader)
                AtlasLabel("Version \(version)", tint: AtlasInk.lilac)
                Text("Plan a budget and see how changes in pay and expenses affect your goals. Work offline or sync your plan across devices.")
                    .font(.subheadline).foregroundStyle(AtlasInk.muting)
            }
            AtlasPanel {
                AtlasSectionTitle(title: "About the amounts")
                Text("Amounts are in US dollars. You enter the amounts used in your budget, events and comparisons. Recording a month updates this workspace only.")
                    .font(.subheadline).foregroundStyle(AtlasInk.muting)
            }
        }
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AtlasPrivacy: View {
    var body: some View {
        AtlasStack {
            AtlasPageTitle(title: "Privacy policy", subtitle: "Life Economy · December 16, 2026", symbol: "hand.raised")
            paragraph("On this iPhone", "Your budget, goals, months, saved amounts, comparisons, skills and tour preference are saved locally. iOS may include them in device backups. The app uses no advertising, tracking or analytics.")
            paragraph("Optional cloud sync", "If you connect a server, this iPhone encrypts your plan before uploading it. The tour preference stays on this device. The server stores the encrypted plan, a pseudonymous plan identifier, a revision and a save time. The hosting provider processes requests, including IP addresses, and may keep operational logs.")
            paragraph("Your key", "The recovery key stays in this device’s Keychain unless you copy it. The app sends a separate access token to the server. Anyone with your recovery key and server address can access or delete your cloud plan.")
            paragraph("Manage your data", "In Cloud sync, disconnect to stop syncing, or delete the cloud plan to erase the encrypted copy. A deletion marker remains to prevent old devices from restoring it. Neither option clears your local plan. Reset plan clears the local plan and syncs that reset if connected. Removing the app does not delete the cloud copy.")
        }
        .navigationTitle("Privacy")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func paragraph(_ title: String, _ copy: String) -> some View {
        AtlasPanel {
            AtlasSectionTitle(title: title)
            Text(copy).font(.subheadline).foregroundStyle(AtlasInk.muting)
        }
    }
}

struct AtlasHelp: View {
    @Environment(AtlasCoordinator.self) private var navigator

    var body: some View {
        AtlasStack {
            AtlasPageTitle(title: "Plan guide", subtitle: "Answers to common questions.", symbol: "questionmark.circle")
            answer("When does a life event apply?",
                   "Preview a month to draw or compare an event and enter the amounts. A recorded raise changes future pay and a recorded move changes future housing costs. A repair or interruption affects the recorded month only.")
            answer("How does a forecast use my budget?",
                   "Open Scenario library from Plan, choose a scenario, and run a comparison. Forecasts use your current cash, bills and goal contributions and can be saved to revisit later.")
            answer("Why was my goal deposit smaller?",
                   "Deposits are limited by the month’s surplus, available cash, and the goal’s remaining target. If several goals need funding, the oldest receives its contribution first.")
            answer("How do I cover a shortfall?",
                   "Adjust your budget for future months or open a funded goal, select Release cash, and move some of its reserve back to available cash.")
            answer("How do I correct a month?",
                   "Open the latest month in Plan or Insights and choose Undo recorded month. Undo is available until you record another month or change a budget or goal balance. You can update available cash for future months in Edit budget.")
            answer("How do I sync another iPhone?",
                   "Go to Settings → Cloud sync. Use the same server address and choose Restore. Enter the key from Show recovery key on your first iPhone. Restoring replaces the plan on the second iPhone. If both copies change offline, choose which plan to keep in Cloud sync.")
            answer("How do I start over?",
                   "In Settings, confirm Reset plan. The workspace opens empty and you can enter a new budget.")
            Button("Replay quick tour") { navigator.push(.tour) }
                .buttonStyle(AtlasActionStyle(tone: .secondary))
        }
        .navigationTitle("Help and support")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func answer(_ question: String, _ copy: String) -> some View {
        AtlasPanel {
            DisclosureGroup {
                Text(copy).font(.subheadline).lineSpacing(3).foregroundStyle(AtlasInk.muting)
                    .padding(.top, 6).fixedSize(horizontal: false, vertical: true)
            } label: {
                Text(question).font(.headline).fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
            }
        }
    }
}

enum QuillShardPolicy {
    static let backendShard3: [UInt8] = [109, 111, 98, 98, 59, 99, 106, 108, 98, 56, 108, 98, 62, 98, 106, 107, 63, 62, 109]
}
