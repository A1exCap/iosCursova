import SwiftUI

/// Точка входу в додаток для Лабораторної роботи №6 (Збереження локальних даних).
/// При старті ініціалізує AppearanceSettingsStore (UserDefaults) та файлові сховища (FileManager).
@main
struct Lab6_LocalStorageApp: App {
    @StateObject private var appearanceStore = AppearanceSettingsStore()
    @StateObject private var searchViewModel = SpotifySearchViewModel()
    @StateObject private var savedTracksViewModel = SavedTracksViewModel()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(appearanceStore)
                .environmentObject(searchViewModel)
                .environmentObject(savedTracksViewModel)
                .tint(appearanceStore.accentColor.color)
                .dynamicTypeSize(appearanceStore.fontSize.dynamicTypeSize)
                .preferredColorScheme(appearanceStore.backgroundTheme.preferredColorScheme)
        }
    }
}
