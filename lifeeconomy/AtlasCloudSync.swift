import Foundation

struct AtlasSyncLink: Codable {
    let server: String
    let account: String
    var revision: String?
    var updatedAt: Date?
    var pending = true

    mutating func record(_ version: AtlasRemoteVersion, pending: Bool) {
        revision = version.revision
        updatedAt = version.updatedAt
        self.pending = pending
    }
}

struct AtlasSyncConflict {
    let book: AtlasBook
    let version: AtlasRemoteVersion
}

struct AtlasSyncState {
    var link: AtlasSyncLink?
    var busy = false
    var error: String?
    var conflict: AtlasSyncConflict?
    var lastChecked: Date?

    var needsAttention: Bool { conflict != nil || (link != nil && error != nil) }

    var summary: String {
        if busy { return "Syncing…" }
        if conflict != nil { return "Choose which plan to keep" }
        guard let link else { return "Off · Stored on this iPhone" }
        if error != nil { return link.pending ? "Changes waiting to sync" : "Check your connection" }
        if link.pending { return "Changes waiting to sync" }
        if let lastChecked { return "Synced at \(lastChecked.formatted(date: .omitted, time: .shortened))" }
        return "Connected"
    }
}

extension AtlasWorkspace {
    func setCloudActivity(active: Bool, editing: Bool) {
        let returning = !syncActive && active
        syncActive = active
        editingPlan = editing
        if !active {
            syncTimer?.cancel()
            if cloud.link?.pending == true && cloud.conflict == nil && !cloud.busy {
                Task { await syncNow() }
            }
        } else if returning || (deferredRefresh && !editing) {
            scheduleSync(after: 0)
        }
    }

    func scheduleSync(after milliseconds: Int = 850) {
        guard syncActive, !cloud.busy, cloud.link != nil, cloud.conflict == nil else { return }
        syncTimer?.cancel()
        syncTimer = Task { [weak self] in
            do { try await Task.sleep(for: .milliseconds(milliseconds)) }
            catch { return }
            guard !Task.isCancelled, let self else { return }
            self.syncTimer = nil
            await self.syncNow()
        }
    }

    func connectCloud(server: String, restoring key: String? = nil) async {
        guard cloud.link == nil else { return }
        await runCloudOperation {
            let api = try AtlasCloudAPI(server: server, recoveryKey: key ?? AtlasCloudAPI.makeRecoveryKey())
            let original = localSnapshot
            try await api.checkHealth()
            var link = AtlasSyncLink(server: api.server, account: UUID().uuidString)
            var replacement: AtlasBook?
            if key != nil {
                guard let remote = try await api.fetch(ifUnchanged: nil) else { throw AtlasCloudError.invalidResponse }
                guard localSnapshot == original, !editingPlan else {
                    throw AtlasRestoreError.changed
                }
                replacement = try decodeRemote(remote)
                link.record(remote.version, pending: false)
            }
            let data = try replacement.map { try JSONEncoder().encode($0) } ?? localSnapshot
            try AtlasKeychain.save(api.recoveryKey, account: link.account)
            do {
                try cachePlan(data, link: link, applying: replacement)
            } catch {
                try? AtlasKeychain.remove(account: link.account)
                throw error
            }
            if link.pending { try await pushPlan(api, link: link) }
        }
    }

    func recoveryKey() throws -> String {
        guard let link = cloud.link else { throw AtlasCloudError.keychain }
        return try AtlasKeychain.read(account: link.account)
    }

    func syncNow() async {
        guard let link = cloud.link, cloud.conflict == nil else { return }
        if editingPlan && !link.pending {
            deferredRefresh = true
            return
        }
        deferredRefresh = false
        await runCloudOperation {
            let api = try AtlasCloudAPI(server: link.server, recoveryKey: recoveryKey())
            if link.pending {
                try await pushPlan(api, link: link)
            } else if let remote = try await api.fetch(ifUnchanged: link.revision) {
                guard !editingPlan else {
                    deferredRefresh = true
                    return
                }
                try receive(remote, link: link, protectLocalChanges: cloud.link?.pending == true)
            }
        }
    }

    func resolveCloudConflict(keepLocal: Bool) async {
        guard let conflict = cloud.conflict, var link = cloud.link else { return }
        await runCloudOperation {
            let api = try AtlasCloudAPI(server: link.server, recoveryKey: recoveryKey())
            if keepLocal {
                link.revision = conflict.version.revision
                try await pushPlan(api, link: link)
            } else {
                let original = localSnapshot
                if let newer = try await api.fetch(ifUnchanged: conflict.version.revision) {
                    try receive(newer, link: link, protectLocalChanges: true)
                    return
                }
                guard original == localSnapshot, !editingPlan else { throw AtlasRestoreError.changed }
                try acceptCloudBook(conflict.book, version: conflict.version, link: link)
            }
        }
    }

    func disconnectCloud(deleteRemote: Bool) async {
        guard let link = cloud.link else { return }
        await runCloudOperation(retrySync: false) {
            if deleteRemote {
                let api = try AtlasCloudAPI(server: link.server, recoveryKey: recoveryKey())
                guard let revision = link.revision else { throw AtlasCloudError.missing }
                do {
                    try await api.delete(baseRevision: revision)
                } catch AtlasCloudError.deleted {
                }
            }
            try AtlasKeychain.remove(account: link.account)
            try cachePlan(localSnapshot, link: nil)
            cloud = AtlasSyncState()
        }
    }

    private func pushPlan(_ api: AtlasCloudAPI, link: AtlasSyncLink) async throws {
        let snapshot = localSnapshot
        do {
            let version = try await api.upload(snapshot, baseRevision: link.revision)
            var updated = link
            updated.record(version, pending: localSnapshot != snapshot)
            try cachePlan(localSnapshot, link: updated)
            cloud.conflict = nil
        } catch AtlasCloudError.conflict {
            guard let remote = try await api.fetch(ifUnchanged: nil) else { throw AtlasCloudError.invalidResponse }
            try receive(remote, link: link, protectLocalChanges: true)
        }
    }

    private func decodeRemote(_ remote: AtlasRemotePlan) throws -> AtlasBook {
        guard var plan = try? JSONDecoder().decode(AtlasBook.self, from: remote.data) else {
            throw AtlasCloudError.unreadable
        }
        plan.migrateLegacyBudget()
        guard plan.isValidForSync else { throw AtlasCloudError.unreadable }
        return plan
    }

    private func receive(_ remote: AtlasRemotePlan, link: AtlasSyncLink, protectLocalChanges: Bool) throws {
        let plan = try decodeRemote(remote)
        if protectLocalChanges && plan != book {
            cloud.conflict = AtlasSyncConflict(book: plan, version: remote.version)
        } else {
            try acceptCloudBook(plan, version: remote.version, link: link)
        }
    }

    private func acceptCloudBook(_ plan: AtlasBook, version: AtlasRemoteVersion, link: AtlasSyncLink) throws {
        var updated = link
        updated.record(version, pending: false)
        try cachePlan(try JSONEncoder().encode(plan), link: updated, applying: plan)
        cloud.conflict = nil
    }

    private func runCloudOperation(retrySync: Bool = true, _ operation: () async throws -> Void) async {
        guard !cloud.busy else { return }
        syncTimer?.cancel()
        syncTimer = nil
        cloud.busy = true
        cloud.error = nil
        var retry = false
        do {
            try await operation()
            syncRetry = 0
            if cloud.link != nil && cloud.conflict == nil && !deferredRefresh { cloud.lastChecked = Date() }
        } catch {
            cloud.error = error.localizedDescription
            switch error {
            case is URLError, AtlasCloudError.unavailable, AtlasCloudError.rateLimited:
                retry = true
            default:
                break
            }
        }
        cloud.busy = false
        if retry && retrySync {
            syncRetry = min(syncRetry + 1, 6)
            scheduleSync(after: min(300_000, 5_000 << syncRetry))
        } else if cloud.error == nil {
            if cloud.link?.pending == true { scheduleSync() }
            else if !deferredRefresh { scheduleSync(after: 120_000) }
        }
    }
}

private enum AtlasRestoreError: LocalizedError {
    case changed
    var errorDescription: String? { "Your plan changed during the download. Review your edits and try again." }
}
