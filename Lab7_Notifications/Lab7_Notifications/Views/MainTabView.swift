import SwiftUI

/// Головне вкладкове меню додатку: каталог Spotify (база ЛР5) та таймер локальних нотифікацій.
struct MainTabView: View {
    @EnvironmentObject private var notificationViewModel: NotificationTimerViewModel

    var body: some View {
        TabView {
            ContentView()
                .tabItem {
                    Label("Каталог", systemImage: "music.note.list")
                }

            NotificationsTimerView()
                .tabItem {
                    Label(
                        "Сповіщення",
                        systemImage: notificationViewModel.isTimerActive ? "bell.badge.fill" : "bell"
                    )
                }
        }
    }
}
