import SwiftUI

/// Головний екран із вкладками для каталогу Spotify, локально збережених треків та налаштувань вигляду.
struct MainTabView: View {
    @EnvironmentObject private var appearanceStore: AppearanceSettingsStore
    @EnvironmentObject private var savedTracksViewModel: SavedTracksViewModel

    var body: some View {
        TabView {
            SpotifyCatalogView()
                .tabItem {
                    Label("Каталог", systemImage: "music.note.house")
                }

            SavedTracksView()
                .tabItem {
                    Label("Обране", systemImage: "folder.fill")
                }
                .badge(savedTracksViewModel.favoriteTracks.count)

            SettingsView()
                .tabItem {
                    Label("Налаштування", systemImage: "gearshape.fill")
                }
        }
        .tint(appearanceStore.accentColor.color)
    }
}
