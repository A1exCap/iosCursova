import SwiftUI

/// Коренева вкладкова навігація додатку «Менеджер книг»
struct MainTabView: View {
    @EnvironmentObject private var readingListViewModel: ReadingListViewModel

    var body: some View {
        TabView {
            BookSearchView()
                .tabItem {
                    Label("Пошук", systemImage: "magnifyingglass")
                }

            ReadingListView()
                .tabItem {
                    Label("Для читання", systemImage: "books.vertical.fill")
                }
                .badge(readingListViewModel.savedBooks.count)
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(ReadingListViewModel())
}
