import SwiftUI

@main
struct MarginAtlasApp: App {
    var body: some Scene {
        WindowGroup {
            QuillPortalShell(loader: AtlasSplash()) {
                AtlasRoot()
            }
        }
    }
}
