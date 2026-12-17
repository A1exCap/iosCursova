import SwiftUI

/// Точка входу в додаток для Курсової роботи (Варіант 5 — «Менеджер книг (Літературний)»).
@main
struct Coursework_BookManagerApp: App {
    @StateObject private var readingListViewModel = ReadingListViewModel()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(readingListViewModel)
        }
    }
}
