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

enum MoriStyle {
    static let background = Color(red: 0.055, green: 0.055, blue: 0.055)
    static let surface = Color(red: 0.105, green: 0.105, blue: 0.105)
    static let surfaceRaised = Color(red: 0.145, green: 0.145, blue: 0.145)
    static let coral = Color(red: 0.94, green: 0.42, blue: 0.37)
    static let muted = Color(red: 0.62, green: 0.61, blue: 0.59)
    static let lime = Color(red: 0.84, green: 0.94, blue: 0.42)
}
