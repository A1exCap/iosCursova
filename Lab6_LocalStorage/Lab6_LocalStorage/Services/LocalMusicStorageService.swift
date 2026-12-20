import Foundation

/// Контракт локального файлового сховища на базі FileManager.
protocol LocalMusicStorageProtocol {
    func loadFavoriteTracks() -> [SpotifyTrack]
    func saveFavoriteTracks(_ tracks: [SpotifyTrack]) throws
    func loadCachedSearch() -> CachedSearchSnapshot?
    func saveCachedSearch(_ snapshot: CachedSearchSnapshot) throws
    func clearCachedSearch() throws
    func clearFavoriteTracks() throws
    func inspectStorage() -> StorageDiagnostics
}

/// Сервіс локального збереження предметних даних Spotify у JSON-файли через `FileManager`.
/// Файли зберігаються в каталозі `Documents/Lab6SpotifyStorage`.
final class LocalMusicStorageService: LocalMusicStorageProtocol {
    private let fileManager: FileManager
    private let storageDirectoryURL: URL
    private let favoritesFileURL: URL
    private let searchCacheFileURL: URL

    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    init(fileManager: FileManager = .default) {
        self.fileManager = fileManager

        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        let directoryURL = documentsURL.appendingPathComponent("Lab6SpotifyStorage", isDirectory: true)

        self.storageDirectoryURL = directoryURL
        self.favoritesFileURL = directoryURL.appendingPathComponent("favorite_tracks.json")
        self.searchCacheFileURL = directoryURL.appendingPathComponent("search_cache.json")

        ensureStorageDirectoryExists()
    }

    // MARK: - Улюблені треки

    func loadFavoriteTracks() -> [SpotifyTrack] {
        guard fileManager.fileExists(atPath: favoritesFileURL.path),
              let data = try? Data(contentsOf: favoritesFileURL),
              let tracks = try? decoder.decode([SpotifyTrack].self, from: data) else {
            return []
        }
        return tracks
    }

    func saveFavoriteTracks(_ tracks: [SpotifyTrack]) throws {
        ensureStorageDirectoryExists()
        let data = try encoder.encode(tracks)
        try data.write(to: favoritesFileURL, options: [.atomic])
    }

    func clearFavoriteTracks() throws {
        if fileManager.fileExists(atPath: favoritesFileURL.path) {
            try fileManager.removeItem(at: favoritesFileURL)
        }
    }

    // MARK: - Локальний кеш пошуку

    func loadCachedSearch() -> CachedSearchSnapshot? {
        guard fileManager.fileExists(atPath: searchCacheFileURL.path),
              let data = try? Data(contentsOf: searchCacheFileURL),
              let snapshot = try? decoder.decode(CachedSearchSnapshot.self, from: data) else {
            return nil
        }
        return snapshot
    }

    func saveCachedSearch(_ snapshot: CachedSearchSnapshot) throws {
        ensureStorageDirectoryExists()
        let data = try encoder.encode(snapshot)
        try data.write(to: searchCacheFileURL, options: [.atomic])
    }

    func clearCachedSearch() throws {
        if fileManager.fileExists(atPath: searchCacheFileURL.path) {
            try fileManager.removeItem(at: searchCacheFileURL)
        }
    }

    // MARK: - Допоміжні методи FileManager

    func inspectStorage() -> StorageDiagnostics {
        StorageDiagnostics(
            directoryPath: storageDirectoryURL.path,
            favoritesFileSize: fileSize(at: favoritesFileURL),
            cacheFileSize: fileSize(at: searchCacheFileURL)
        )
    }

    private func ensureStorageDirectoryExists() {
        guard !fileManager.fileExists(atPath: storageDirectoryURL.path) else { return }
        try? fileManager.createDirectory(at: storageDirectoryURL, withIntermediateDirectories: true)
    }

    private func fileSize(at url: URL) -> Int64 {
        guard let attributes = try? fileManager.attributesOfItem(atPath: url.path),
              let size = attributes[.size] as? NSNumber else {
            return 0
        }
        return size.int64Value
    }
}
