import SwiftUI
import UniformTypeIdentifiers

struct AtlasCloudSettings: View {
    private enum Confirmation: String, Identifiable {
        case restore = "Replace this iPhone’s plan?"
        case useLocal = "Replace the cloud plan?"
        case useCloud = "Replace local changes?"
        case disconnect = "Disconnect this iPhone?"
        case delete = "Delete the cloud plan?"
        var id: String { rawValue }

        var message: String {
            switch self {
            case .restore: "After verifying the recovery key, Life Economy will replace this iPhone’s budget, goals, history, skills and comparisons with the cloud plan."
            case .useLocal: "The plan on this iPhone will replace the other device’s version in the cloud. This can’t be undone."
            case .useCloud: "The cloud version will replace this iPhone’s plan, including changes you haven’t synced. This can’t be undone."
            case .disconnect: "This iPhone keeps its local plan and forgets the key. Save your recovery key and server address first. Any pending edits will stay on this device."
            case .delete: "All devices will lose access to the cloud copy. The plan on this iPhone will stay here and syncing will stop. This can’t be undone."
            }
        }

        var button: String {
            switch self {
            case .restore: "Restore plan"
            case .useLocal: "Keep iPhone plan"
            case .useCloud: "Use cloud plan"
            case .disconnect: "Disconnect"
            case .delete: "Delete cloud plan"
            }
        }
    }

    @Environment(AtlasWorkspace.self) private var workspace
    @Environment(\.scenePhase) private var scenePhase
    @State private var server = AtlasCloudAPI.defaultServer
    @State private var restoring = false
    @State private var key = ""
    @State private var revealed: String?
    @State private var copied = false
    @State private var confirmation: Confirmation?

    private var state: AtlasSyncState { workspace.cloud }

    var body: some View {
        AtlasStack {
            if let link = state.link {
                connection(link)
                if let conflict = state.conflict { chooseVersion(conflict) }
                recovery
                manage(link)
            } else {
                setup
            }
        }
        .navigationTitle("Cloud sync")
        .navigationBarTitleDisplayMode(.inline)
        .disabled(state.busy)
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { hideKey() }
        }
        .task(id: revealed) {
            guard revealed != nil else { return }
            do { try await Task.sleep(for: .seconds(60)) }
            catch { return }
            hideKey()
        }
        .onChange(of: state.link?.account) { _, _ in
            key = ""
            hideKey()
            restoring = false
        }
        .alert(item: $confirmation) { action in
            Alert(title: Text(action.rawValue), message: Text(action.message),
                  primaryButton: .destructive(Text(action.button)) { perform(action) },
                  secondaryButton: .cancel())
        }
    }

    @ViewBuilder private var setup: some View {
        AtlasPanel {
            HStack(spacing: 12) {
                AtlasBadge(symbol: "lock.icloud", tint: AtlasInk.lime, side: 42)
                AtlasSectionTitle(title: "One plan across devices")
            }
            note("Sync your budget, goals, history, comparisons and skills with a server you trust. Your iPhone encrypts the plan before uploading it. You can keep working offline.")
            Picker("Connection", selection: $restoring) {
                Text("New cloud plan").tag(false)
                Text("Restore").tag(true)
            }
            .pickerStyle(.segmented)
            AtlasField(title: "Server address", hint: "HTTPS address", text: $server, keyboard: .URL)
                .textInputAutocapitalization(.never).autocorrectionDisabled()
            if restoring {
                SecureField("Recovery key", text: $key)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding(12)
                    .background(AtlasInk.night, in: RoundedRectangle(cornerRadius: 10))
                    .accessibilityLabel("Recovery key")
                note("Use the original server address and 43-character key. Restoring replaces this iPhone’s plan.")
            } else {
                note("Use the address shown on your Life Economy server. Creating a cloud plan uploads a copy of your current plan and enables automatic sync.")
            }
            feedback
            Button(restoring ? "Restore from cloud" : "Create cloud plan") {
                if restoring {
                    confirmation = .restore
                } else {
                    Task { await workspace.connectCloud(server: server) }
                }
            }
            .buttonStyle(AtlasActionStyle())
            .disabled(server.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || (restoring && key.isEmpty))
        }
        AtlasPanel {
            AtlasSectionTitle(title: "Your recovery key")
            note("Save your key in a password manager after connecting. You’ll need it and the same server address on another iPhone. Anyone with both can read, change or delete your cloud plan.")
        }
    }

    private func connection(_ link: AtlasSyncLink) -> some View {
        AtlasPanel {
            HStack(spacing: 12) {
                AtlasBadge(symbol: "icloud", tint: AtlasInk.ice)
                Text(state.summary).font(.headline)
            }
            Text(link.server).font(.subheadline.monospaced()).textSelection(.enabled).foregroundStyle(AtlasInk.ice)
            if let date = link.updatedAt {
                note("Last cloud save · \(date.formatted(date: .abbreviated, time: .standard))")
            }
            feedback
            if state.conflict == nil {
                Button("Sync now") { Task { await workspace.syncNow() } }
                    .buttonStyle(AtlasActionStyle())
            }
        }
    }

    @ViewBuilder private var feedback: some View {
        if state.busy {
            ProgressView("Contacting server…").font(.footnote).tint(AtlasInk.lime)
        } else if let error = state.error {
            Text(error).font(.subheadline).foregroundStyle(AtlasInk.coral)
        }
    }

    private func chooseVersion(_ conflict: AtlasSyncConflict) -> some View {
        AtlasPanel {
            AtlasSectionTitle(title: "Both plans changed")
            note("Sync is paused. Choose one entire plan to keep on both devices.")
            summary("This iPhone", book: workspace.book)
            summary("Cloud · \(conflict.version.updatedAt.formatted(date: .abbreviated, time: .shortened))", book: conflict.book)
            Button("Keep iPhone plan") { confirmation = .useLocal }.buttonStyle(AtlasActionStyle(tone: .secondary))
            Button("Use cloud plan") { confirmation = .useCloud }.buttonStyle(AtlasActionStyle(tone: .secondary))
        }
    }

    private func summary(_ name: String, book: AtlasBook) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            AtlasLabel(name, tint: AtlasInk.lilac)
            if book.hasBudget {
                note("\(AtlasMoney.display(book.scenario.monthlyPay)) income · \(AtlasMoney.display(book.scenario.spending.values.reduce(0, +))) bills")
            } else {
                note("No budget set")
            }
            Text("\(AtlasMoney.display(book.cash)) cash · \(book.months.count) months · \(book.goals.count) goals")
                .font(.subheadline)
            note("\(book.comparisons?.count ?? 0) comparisons · \(book.practiced.count) skills")
        }
    }

    private var recovery: some View {
        AtlasPanel {
            AtlasSectionTitle(title: "Recovery key")
            note("Save this key privately along with your server address. The server can’t recover it for you.")
            if let revealed {
                Text(verbatim: revealed).font(.body.monospaced()).privacySensitive()
                    .fixedSize(horizontal: false, vertical: true)
                Button(copied ? "Copied for 60 seconds" : "Copy recovery key") {
                    UIPasteboard.general.setItems([[UTType.utf8PlainText.identifier: revealed]],
                        options: [.localOnly: true, .expirationDate: Date().addingTimeInterval(60)])
                    copied = true
                }
                .buttonStyle(AtlasActionStyle(tone: .secondary))
                Button("Hide key") { hideKey() }.padding(.vertical, 8)
            } else {
                Button("Show recovery key") {
                    do { revealed = try workspace.recoveryKey() }
                    catch { workspace.cloud.error = error.localizedDescription }
                }
                .buttonStyle(AtlasActionStyle(tone: .secondary))
            }
        }
    }

    private func manage(_ link: AtlasSyncLink) -> some View {
        AtlasPanel {
            AtlasSectionTitle(title: "Manage connection")
            note("Disconnecting keeps both copies. Deleting the cloud plan leaves the copy on this iPhone.")
            Button("Disconnect this iPhone") { confirmation = .disconnect }
                .buttonStyle(AtlasActionStyle(tone: .secondary))
            if link.revision != nil && state.conflict == nil {
                Button("Delete cloud plan") { confirmation = .delete }
                    .buttonStyle(AtlasActionStyle(tone: .destructive))
            }
        }
    }

    private func note(_ text: String) -> some View {
        Text(text).font(.subheadline).foregroundStyle(AtlasInk.muting)
    }

    private func hideKey() {
        revealed = nil
        copied = false
    }

    private func perform(_ action: Confirmation) {
        Task {
            switch action {
            case .restore: await workspace.connectCloud(server: server, restoring: key)
            case .useLocal, .useCloud: await workspace.resolveCloudConflict(keepLocal: action == .useLocal)
            case .disconnect, .delete: await workspace.disconnectCloud(deleteRemote: action == .delete)
            }
        }
    }
}
