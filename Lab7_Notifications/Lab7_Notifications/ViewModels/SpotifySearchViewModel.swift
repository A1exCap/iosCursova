import Foundation

/// ViewModel у патерні MVVM для управління пошуком та відображенням музичного контенту Spotify.
final class SpotifySearchViewModel: ObservableObject {
    @Published var searchQuery: String = "Daft Punk"
    @Published var selectedFilter: SpotifySearchFilter = .all

    @Published private(set) var tracks: [SpotifyTrack] = []
    @Published private(set) var albums: [SpotifyAlbum] = []
    @Published private(set) var artists: [SpotifyArtist] = []
    @Published private(set) var playlists: [SpotifyPlaylist] = []

    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String?

    private let apiService: SpotifyAPIServiceProtocol
    private var hasPerformedInitialLoad = false
    private var activeSearchToken = UUID()

    init(apiService: SpotifyAPIServiceProtocol = SpotifyAPIService()) {
        self.apiService = apiService
    }

    var isResultsEmpty: Bool {
        tracks.isEmpty && albums.isEmpty && artists.isEmpty && playlists.isEmpty
    }

    @MainActor
    func loadInitialIfNeeded() async {
        guard !hasPerformedInitialLoad else { return }
        hasPerformedInitialLoad = true
        await performSearch()
    }

    /// Виконує пошук через Data Layer і трансформує результати для View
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
        } catch {
            guard activeSearchToken == requestToken else { return }
            errorMessage = error.localizedDescription
        }

        if activeSearchToken == requestToken {
            isLoading = false
        }
    }

    /// Завантаження треків вибраного альбому для детального екрану
    @MainActor
    func loadAlbumTracks(albumID: String) async -> [SpotifySimplifiedTrack] {
        do {
            return try await apiService.fetchAlbumTracks(albumID: albumID)
        } catch {
            errorMessage = error.localizedDescription
            return []
        }
    }

    /// Завантаження релізів вибраного виконавця для детального екрану
    @MainActor
    func loadArtistAlbums(artistID: String) async -> [SpotifyAlbum] {
        do {
            return try await apiService.fetchArtistAlbums(artistID: artistID)
        } catch {
            errorMessage = error.localizedDescription
            return []
        }
    }

    @MainActor
    func refreshAfterSettingsChange() async {
        apiService.resetAuthToken()
        await performSearch()
    }
}
