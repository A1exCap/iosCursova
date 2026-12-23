import Foundation

/// Порядок сортування треків за тривалістю (ASC / DESC).
enum TrackDurationSortOrder: String, CaseIterable, Identifiable {
    case asc = "ASC ↑"
    case desc = "DESC ↓"

    var id: String { rawValue }
}

/// ViewModel каталогу Spotify для Лабораторної роботи №6.
/// Автоматично зберігає останні результати пошуку в локальний JSON-файл через FileManager
/// та підтримує завантаження даних із кешу при відсутності інтернету.
final class SpotifySearchViewModel: ObservableObject {
    @Published var searchQuery: String = "Daft Punk"
    @Published var selectedFilter: SpotifySearchFilter = .all
    @Published var durationSortOrder: TrackDurationSortOrder = .asc

    @Published private(set) var tracks: [SpotifyTrack] = []
    @Published private(set) var albums: [SpotifyAlbum] = []
    @Published private(set) var artists: [SpotifyArtist] = []
    @Published private(set) var playlists: [SpotifyPlaylist] = []

    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var isShowingOfflineCache: Bool = false
    @Published private(set) var cacheBannerText: String?

    private let apiService: SpotifyAPIServiceProtocol
    private let storageService: LocalMusicStorageProtocol
    private var hasPerformedInitialLoad = false
    private var activeSearchToken = UUID()

    init(
        apiService: SpotifyAPIServiceProtocol = SpotifyAPIService(),
        storageService: LocalMusicStorageProtocol = LocalMusicStorageService()
    ) {
        self.apiService = apiService
        self.storageService = storageService

        // Якщо раніше результати вже кешувалися на диску — можемо показати їх миттєво
        if let cached = storageService.loadCachedSearch() {
            applySnapshot(cached, offlineBanner: "Кеш FileManager (\(cached.formattedSavedAt)): «\(cached.query)»")
        }
    }

    var isResultsEmpty: Bool {
        tracks.isEmpty && albums.isEmpty && artists.isEmpty && playlists.isEmpty
    }

    var sortedTracks: [SpotifyTrack] {
        tracks.sorted { lhs, rhs in
            let leftDuration = lhs.durationMs ?? 0
            let rightDuration = rhs.durationMs ?? 0
            switch durationSortOrder {
            case .asc:
                return leftDuration < rightDuration
            case .desc:
                return leftDuration > rightDuration
            }
        }
    }

    @MainActor
    func loadInitialIfNeeded() async {
        guard !hasPerformedInitialLoad else { return }
        hasPerformedInitialLoad = true
        await performSearch()
    }

    /// Виконує пошук через Spotify API і зберігає успішну відповідь у локальний файл.
    @MainActor
    func performSearch() async {
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        let effectiveQuery = query.isEmpty ? "Daft Punk" : query

        let requestToken = UUID()
        activeSearchToken = requestToken

        isLoading = true
        errorMessage = nil

        do {
            let response = try await apiService.search(
                query: effectiveQuery,
                filter: selectedFilter,
                limit: 10
            )
            guard activeSearchToken == requestToken else { return }

            tracks = response.tracks?.validItems ?? []
            albums = response.albums?.validItems ?? []
            artists = response.artists?.validItems ?? []
            playlists = response.playlists?.validItems ?? []
            isShowingOfflineCache = false

            if selectedFilter == .all || !isResultsEmpty {
                let snapshot = CachedSearchSnapshot(
                    query: effectiveQuery,
                    savedAt: Date(),
                    tracks: tracks,
                    albums: albums,
                    artists: artists,
                    playlists: playlists
                )
                try? storageService.saveCachedSearch(snapshot)
                cacheBannerText = "Синхронізовано та збережено в кеш (FileManager)"
            }
        } catch {
            guard activeSearchToken == requestToken else { return }

            if let cached = storageService.loadCachedSearch(), cached.totalItemsCount > 0 {
                applySnapshot(
                    cached,
                    offlineBanner: "Немає мережі — завантажено локальний кеш (\(cached.formattedSavedAt))"
                )
                errorMessage = nil
            } else {
                errorMessage = error.localizedDescription
            }
        }

        if activeSearchToken == requestToken {
            isLoading = false
        }
    }

    /// Примусово завантажує останній збережений пошук із файлу `search_cache.json`.
    func loadFromLocalCache() {
        if let cached = storageService.loadCachedSearch() {
            searchQuery = cached.query
            errorMessage = nil
            applySnapshot(
                cached,
                offlineBanner: "Відновлено з локального файлу (\(cached.formattedSavedAt))"
            )
        } else {
            cacheBannerText = "Локальний кеш пошуку поки що порожній."
        }
    }

    @MainActor
    func loadAlbumTracks(albumID: String) async -> [SpotifySimplifiedTrack] {
        do {
            return try await apiService.fetchAlbumTracks(albumID: albumID)
        } catch {
            return []
        }
    }

    @MainActor
    func loadArtistAlbums(artistID: String) async -> [SpotifyAlbum] {
        do {
            return try await apiService.fetchArtistAlbums(artistID: artistID)
        } catch {
            return []
        }
    }

    @MainActor
    func refreshAfterCredentialsChange() async {
        apiService.resetAuthToken()
        await performSearch()
    }

    private func applySnapshot(_ snapshot: CachedSearchSnapshot, offlineBanner: String) {
        tracks = snapshot.tracks
        albums = snapshot.albums
        artists = snapshot.artists
        playlists = snapshot.playlists
        isShowingOfflineCache = true
        cacheBannerText = offlineBanner
    }
}
