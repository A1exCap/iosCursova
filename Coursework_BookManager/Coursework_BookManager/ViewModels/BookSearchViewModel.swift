import Foundation

/// ViewModel для пошуку книг та пагінації результатів із Google Books API.
/// Назва та відповідальності відповідають вимогам індивідуального завдання №5.
final class BookSearchViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var searchScope: BookSearchScope = .all

    @Published private(set) var books: [BookVolume] = []
    @Published private(set) var totalItems: Int = 0
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var isLoadingMore: Bool = false
    @Published private(set) var hasMorePages: Bool = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var lastSubmittedQuery: String = ""
    @Published private(set) var recentSearches: [String] = []

    private let apiService: BookAPIServiceProtocol
    private let pageSize: Int = 15
    private var currentStartIndex: Int = 0
    private var activeFormattedQuery: String = ""
    private var activeSearchToken = UUID()
    private let recentSearchesKey = "book_manager_recent_searches"

    init(apiService: BookAPIServiceProtocol = BookAPIService()) {
        self.apiService = apiService
        self.recentSearches = UserDefaults.standard.stringArray(forKey: recentSearchesKey) ?? []
    }

    /// Синхронно переводить стан у завантаження перед переходом на екран результатів
    func prepareSearchState(customQuery: String? = nil) {
        if let customQuery {
            searchText = customQuery
        }
        let rawQuery = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !rawQuery.isEmpty else { return }
        lastSubmittedQuery = rawQuery
        books = []
        errorMessage = nil
        hasMorePages = false
        isLoading = true
    }

    /// Виконує новий пошук з першої сторінки (`startIndex = 0`)
    @MainActor
    func searchBooks(customQuery: String? = nil) async {
        let rawQuery = (customQuery ?? searchText).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !rawQuery.isEmpty else {
            errorMessage = BookAPIError.emptyQuery.localizedDescription
            isLoading = false
            return
        }

        if let customQuery {
            searchText = customQuery
        }

        let requestToken = UUID()
        activeSearchToken = requestToken

        lastSubmittedQuery = rawQuery
        activeFormattedQuery = searchScope.buildQuery(from: rawQuery)
        currentStartIndex = 0
        books = []
        hasMorePages = false
        errorMessage = nil
        isLoading = true

        saveRecentSearch(rawQuery)

        do {
            let response = try await apiService.searchBooks(
                query: activeFormattedQuery,
                startIndex: 0,
                maxResults: pageSize
            )
            guard activeSearchToken == requestToken else { return }

            let fetched = response.items ?? []
            books = fetched
            totalItems = response.totalItems ?? fetched.count
            currentStartIndex = fetched.count
            hasMorePages = fetched.count == pageSize && currentStartIndex < totalItems
        } catch {
            guard activeSearchToken == requestToken else { return }
            errorMessage = error.localizedDescription
        }

        if activeSearchToken == requestToken {
            isLoading = false
        }
    }

    /// Завантажує наступну сторінку результатів (пагінація через `startIndex`)
    @MainActor
    func loadNextPageIfNeeded(currentItem: BookVolume? = nil) async {
        if let currentItem {
            guard let index = books.firstIndex(where: { $0.id == currentItem.id }),
                  index >= books.count - 2 else {
                return
            }
        }

        guard !isLoading, !isLoadingMore, hasMorePages, !activeFormattedQuery.isEmpty else {
            return
        }

        let requestToken = activeSearchToken
        isLoadingMore = true
        errorMessage = nil

        do {
            let response = try await apiService.searchBooks(
                query: activeFormattedQuery,
                startIndex: currentStartIndex,
                maxResults: pageSize
            )
            guard activeSearchToken == requestToken else { return }

            let newItems = response.items ?? []
            let existingIDs = Set(books.map(\.id))
            let uniqueNewItems = newItems.filter { !existingIDs.contains($0.id) }
            books.append(contentsOf: uniqueNewItems)

            currentStartIndex += newItems.count
            if let serverTotal = response.totalItems {
                totalItems = serverTotal
            }
            hasMorePages = newItems.count == pageSize && currentStartIndex < totalItems
        } catch {
            guard activeSearchToken == requestToken else { return }
            errorMessage = error.localizedDescription
        }

        if activeSearchToken == requestToken {
            isLoadingMore = false
        }
    }

    private func saveRecentSearch(_ query: String) {
        var updated = recentSearches.filter { $0.caseInsensitiveCompare(query) != .orderedSame }
        updated.insert(query, at: 0)
        if updated.count > 6 {
            updated = Array(updated.prefix(6))
        }
        recentSearches = updated
        UserDefaults.standard.set(updated, forKey: recentSearchesKey)
    }

    func clearRecentSearches() {
        recentSearches = []
        UserDefaults.standard.removeObject(forKey: recentSearchesKey)
    }
}
