import Foundation

/// ViewModel у патерні MVVM для управління пошуком та відображенням музичного контенту Spotify.
/// Протокол `ObservableObject` та `@Published` — аналог `INotifyPropertyChanged` у C# (WPF / MAUI).
/// Атрибут `@MainActor` гарантує, що всі оновлення UI-стану відбуваються в головному потоці.
@MainActor
final class SpotifySearchViewModel: ObservableObject {
    // Вхідні дані від користувача
    @Published var searchQuery: String = "Daft Punk"
    @Published var selectedFilter: SpotifySearchFilter = .all

    // Стан інтерфейсу та результати з API
    @Published private(set) var tracks: [SpotifyTrack] = []
    @Published private(set) var albums: [SpotifyAlbum] = []
    @Published private(set) var artists: [SpotifyArtist] = []
    @Published private(set) var playlists: [SpotifyPlaylist] = []

    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String?
    @Published var isDemoMode: Bool = SpotifyConfig.isDemoModeEnabled

    private let apiService: SpotifyAPIServiceProtocol
    private var hasPerformedInitialLoad = false

    init(apiService: SpotifyAPIServiceProtocol = SpotifyAPIService()) {
        self.apiService = apiService
    }

    var isResultsEmpty: Bool {
        tracks.isEmpty && albums.isEmpty && artists.isEmpty && playlists.isEmpty
    }

    func loadInitialIfNeeded() async {
        guard !hasPerformedInitialLoad else { return }
        hasPerformedInitialLoad = true
        await performSearch()
    }

    /// Виконує пошук через Data Layer і трансформує результати для View
    func performSearch() async {
        isDemoMode = SpotifyConfig.isDemoModeEnabled
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        let effectiveQuery = query.isEmpty ? "popular" : query

        isLoading = true
        errorMessage = nil

        do {
            let response = try await apiService.search(
                query: effectiveQuery,
                filter: selectedFilter,
                limit: 10
            )
            tracks = response.tracks?.validItems ?? []
            albums = response.albums?.validItems ?? []
            artists = response.artists?.validItems ?? []
            playlists = response.playlists?.validItems ?? []
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    /// Завантаження треків вибраного альбому для детального екрану
    func loadAlbumTracks(albumID: String) async -> [SpotifySimplifiedTrack] {
        do {
            return try await apiService.fetchAlbumTracks(albumID: albumID)
        } catch {
            errorMessage = error.localizedDescription
            return []
        }
    }

    /// Завантаження релізів вибраного виконавця для детального екрану
    func loadArtistAlbums(artistID: String) async -> [SpotifyAlbum] {
        do {
            return try await apiService.fetchArtistAlbums(artistID: artistID)
        } catch {
            errorMessage = error.localizedDescription
            return []
        }
    }

    func refreshModeAfterSettingsChange() async {
        isDemoMode = SpotifyConfig.isDemoModeEnabled
        await performSearch()
    }
}
