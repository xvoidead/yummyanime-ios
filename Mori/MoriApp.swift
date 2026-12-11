import SwiftUI

@main
struct MoriApp: App {
    @StateObject private var library = LibraryStore()

    var body: some Scene {
        WindowGroup {
            MoriRootView()
                .environmentObject(library)
                .preferredColorScheme(.dark)
                .tint(MoriStyle.coral)
        }
    }
}
