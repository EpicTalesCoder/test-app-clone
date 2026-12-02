// Evidence: @main SwiftUI entry point replacing AppDelegate/SceneDelegate across HSK, JLPT, TOEIC, and TOPIK
// Port of Migii HSK / Migii JLPT / Migii TOEIC / Migii TOPIK root application

import SwiftUI

@main
struct MigiiAllInOneApp: App {
    @StateObject private var store = MigiiStore()
    @StateObject private var audioService = AudioPlayerService()

    private var preferredScheme: ColorScheme? {
        switch store.state.preferences.themeMode {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
                .environmentObject(audioService)
                .preferredColorScheme(preferredScheme)
        }
    }
}
