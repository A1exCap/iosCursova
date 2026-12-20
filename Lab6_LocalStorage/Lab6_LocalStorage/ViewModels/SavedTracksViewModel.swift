import Foundation

/// ViewModel для управління збереженими треками у локальному JSON-файлі через FileManager.
@MainActor
final class SavedTracksViewModel: ObservableObject {
    @Published private(set) var favoriteTracks: [SpotifyTrack] = []
    @Published private(set) var storageDiagnostics: StorageDiagnostics
    @Published private(set) var lastStatusMessage: String?

    private let storageService: LocalMusicStorageProtocol

    init(storageService: LocalMusicStorageProtocol = LocalMusicStorageService()) {
        self.storageService = storageService
        self.storageDiagnostics = storageService.inspectStorage()
        loadSavedTracks()
    }

    func loadSavedTracks() {
        favoriteTracks = storageService.loadFavoriteTracks()
        refreshDiagnostics()
    }

    func isFavorite(_ track: SpotifyTrack) -> Bool {
        favoriteTracks.contains(where: { $0.id == track.id })
    }

    func toggleFavorite(_ track: SpotifyTrack) {
        if let existingIndex = favoriteTracks.firstIndex(where: { $0.id == track.id }) {
            favoriteTracks.remove(at: existingIndex)
            persistFavorites(status: "Трек «\(track.name)» видалено з файлу.")
        } else {
            favoriteTracks.insert(track, at: 0)
            persistFavorites(status: "Трек «\(track.name)» збережено у локальний файл.")
        }
    }

    func removeFavorites(at offsets: IndexSet) {
        favoriteTracks.remove(atOffsets: offsets)
        persistFavorites(status: "Локальний список оновлено.")
    }

    func clearAllFavorites() {
        do {
            try storageService.clearFavoriteTracks()
            favoriteTracks = []
            lastStatusMessage = "Файл favorite_tracks.json видалено через FileManager."
        } catch {
            lastStatusMessage = "Помилка очищення: \(error.localizedDescription)"
        }
        refreshDiagnostics()
    }

    func clearSearchCache() {
        do {
            try storageService.clearCachedSearch()
            lastStatusMessage = "Файл кешу пошуку search_cache.json видалено."
        } catch {
            lastStatusMessage = "Помилка очищення кешу: \(error.localizedDescription)"
        }
        refreshDiagnostics()
    }

    func refreshDiagnostics() {
        storageDiagnostics = storageService.inspectStorage()
    }

    private func persistFavorites(status: String) {
        do {
            try storageService.saveFavoriteTracks(favoriteTracks)
            lastStatusMessage = status
        } catch {
            lastStatusMessage = "Помилка збереження у файл: \(error.localizedDescription)"
        }
        refreshDiagnostics()
    }
}
