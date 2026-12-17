import Foundation

enum QuillSessionVault {
    static var lastExternalURL: String {
        get { UserDefaults.standard.string(forKey: QuillPathForge.vaultBrowseKey()) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: QuillPathForge.vaultBrowseKey()) }
    }

    static var isFirstLaunch: Bool {
        get {
            let key = QuillPathForge.vaultFirstLaunchKey()
            if UserDefaults.standard.object(forKey: key) == nil { return true }
            return UserDefaults.standard.bool(forKey: key)
        }
        set { UserDefaults.standard.set(newValue, forKey: QuillPathForge.vaultFirstLaunchKey()) }
    }
}
