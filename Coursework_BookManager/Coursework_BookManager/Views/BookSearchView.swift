import SwiftUI
import UIKit

/// Екран пошуку книг за назвою або автором (Екран №1 за вимогами завдання).
/// Після введення запиту переходить на екран результатів `BookResultsView`.
struct BookSearchView: View {
    @StateObject private var viewModel = BookSearchViewModel()
    @State private var isShowingResults = false
    @State private var isShowingSettings = false

    private let exampleQueries = [
        "Кобзар",
        "Clean Code",
        "Harry Potter",
        "Stephen King",
        "Swift Programming"
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Блок пошуку
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.secondary)

                            TextField("Назва книги або автор...", text: $viewModel.searchText)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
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
                        .padding(11)
                        .background(Color(uiColor: .systemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                        Picker("Область пошуку", selection: $viewModel.searchScope) {
                            ForEach(BookSearchScope.allCases) { scope in
                                Text(scope.rawValue).tag(scope)
                            }
                        }
                        .pickerStyle(.segmented)

                        Button {
                            triggerSearch(query: nil)
                        } label: {
                            Text("Знайти")
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    isQueryEmpty
                                    ? Color.accentColor.opacity(0.45)
                                    : Color.accentColor
                                )
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .disabled(isQueryEmpty)
                    }
                    .padding(14)
                    .background(Color(uiColor: .secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    // Історія останніх пошуків
                    if !viewModel.recentSearches.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Нещодавні пошуки")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(.secondary)
                                Spacer()
                                Button("Очистити") {
                                    viewModel.clearRecentSearches()
                                }
                                .font(.caption)
                            }
                            .padding(.horizontal, 4)

                            VStack(spacing: 0) {
                                ForEach(Array(viewModel.recentSearches.enumerated()), id: \.element) { index, historyQuery in
                                    Button {
                                        triggerSearch(query: historyQuery)
                                    } label: {
                                        HStack {
                                            Image(systemName: "clock")
                                                .foregroundColor(.secondary)
                                            Text(historyQuery)
                                                .foregroundColor(.primary)
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 12)
                                    }

                                    if index < viewModel.recentSearches.count - 1 {
                                        Divider()
                                            .padding(.leading, 42)
                                    }
                                }
                            }
                            .background(Color(uiColor: .secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }

                    // Приклади запитів для швидкого пошуку
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Приклади запитів")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 4)

                        VStack(spacing: 0) {
                            ForEach(Array(exampleQueries.enumerated()), id: \.element) { index, topic in
                                Button {
                                    triggerSearch(query: topic)
                                } label: {
                                    HStack {
                                        Image(systemName: "book")
                                            .foregroundColor(.secondary)
                                        Text(topic)
                                            .foregroundColor(.primary)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 12)
                                }

                                if index < exampleQueries.count - 1 {
                                    Divider()
                                        .padding(.leading, 42)
                                }
                            }
                        }
                        .background(Color(uiColor: .secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding()
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Пошук книг")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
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

    private var isQueryEmpty: Bool {
        viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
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

struct BookSearchView_Previews: PreviewProvider {
    static var previews: some View {
        BookSearchView()
            .environmentObject(ReadingListViewModel())
    }
}
