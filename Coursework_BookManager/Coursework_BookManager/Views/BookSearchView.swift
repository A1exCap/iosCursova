import SwiftUI

/// Екран пошуку книг за назвою або автором (Екран №1 за вимогами завдання).
/// Після введення запиту переходить на екран результатів `BookResultsView`.
struct BookSearchView: View {
    @StateObject private var viewModel = BookSearchViewModel()
    @State private var isShowingResults = false
    @State private var isShowingSettings = false

    private let suggestedTopics = [
        "Clean Code",
        "Swift Programming",
        "Stephen King",
        "Dune",
        "Harry Potter",
        "Кобзар"
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Основна картка пошукового запиту
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Знайдіть книгу в Google Books")
                            .font(.headline)

                        HStack(spacing: 10) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.secondary)

                            TextField("Назва книги або автор...", text: $viewModel.searchText)
                                .textInputAutocapitalization(.never)
                                .submitLabel(.search)
                                .onSubmit {
                                    triggerSearch(query: nil)
                                }

                            if !viewModel.searchText.isEmpty {
                                Button {
                                    viewModel.searchText = ""
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .padding(12)
                        .background(Color(.systemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                        // Вибір режиму фільтрації запиту (Усе / За назвою / За автором)
                        Picker("Область пошуку", selection: $viewModel.searchScope) {
                            ForEach(BookSearchScope.allCases) { scope in
                                Text(scope.rawValue).tag(scope)
                            }
                        }
                        .pickerStyle(.segmented)

                        Button {
                            triggerSearch(query: nil)
                        } label: {
                            HStack {
                                Image(systemName: "text.magnifyingglass")
                                Text("Знайти книги")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(Color.accentColor)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .disabled(viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .padding(16)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                    // Швидкі підказки для тестування пошуку в один дотик
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Популярні запити")
                            .font(.headline)

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 10)], spacing: 10) {
                            ForEach(suggestedTopics, id: \.self) { topic in
                                Button {
                                    triggerSearch(query: topic)
                                } label: {
                                    HStack {
                                        Image(systemName: "sparkles")
                                            .font(.caption)
                                        Text(topic)
                                            .font(.subheadline)
                                            .lineLimit(1)
                                        Spacer()
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 10)
                                    .background(Color(.secondarySystemGroupedBackground))
                                    .foregroundColor(.primary)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                }
                            }
                        }
                    }

                    // Історія останніх пошуків
                    if !viewModel.recentSearches.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Нещодавні пошуки")
                                    .font(.headline)
                                Spacer()
                                Button("Очистити") {
                                    viewModel.clearRecentSearches()
                                }
                                .font(.caption)
                            }

                            ForEach(viewModel.recentSearches, id: \.self) { historyQuery in
                                Button {
                                    triggerSearch(query: historyQuery)
                                } label: {
                                    HStack {
                                        Image(systemName: "clock.arrow.circlepath")
                                            .foregroundColor(.secondary)
                                        Text(historyQuery)
                                            .foregroundColor(.primary)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    .padding(12)
                                    .background(Color(.secondarySystemGroupedBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Менеджер книг")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $isShowingSettings) {
                SettingsSheetView()
            }
            .navigationDestination(isPresented: $isShowingResults) {
                BookResultsView(viewModel: viewModel)
            }
        }
    }

    private func triggerSearch(query: String?) {
        if let query {
            viewModel.searchText = query
        }
        guard !viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        viewModel.prepareSearchState(customQuery: query)
        isShowingResults = true
        Task {
            await viewModel.searchBooks(customQuery: query)
        }
    }
}

#Preview {
    BookSearchView()
        .environmentObject(ReadingListViewModel())
}
