import SwiftUI

@main
struct YummyAnimeApp: App {
    @StateObject private var library = LibraryStore()

    var body: some Scene {
        WindowGroup {
            YummyAnimeRootView()
                .environmentObject(library)
                .preferredColorScheme(.dark)
                .tint(YummyAnimeStyle.brandRed)
        }
    }
}
