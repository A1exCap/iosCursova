import SwiftUI

/// Точка входу в додаток для Лабораторної роботи №7 (Локальні нотифікації на базі Spotify Explorer).
@main
struct Lab7_NotificationsApp: App {
    @StateObject private var notificationViewModel = NotificationTimerViewModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(notificationViewModel)
                .task {
                    await notificationViewModel.refreshNotificationState()
                }
                .onChange(of: scenePhase) { newPhase in
                    if newPhase == .active {
                        Task {
                            await notificationViewModel.refreshNotificationState()
                        }
                    }
                }
        }
    }
}
