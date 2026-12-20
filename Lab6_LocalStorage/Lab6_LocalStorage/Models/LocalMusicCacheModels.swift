import Foundation

/// Локально збережений знімок останнього пошукового запиту (для JSON-кешу через FileManager).
struct CachedSearchSnapshot: Codable {
    let query: String
    let savedAt: Date
    let tracks: [SpotifyTrack]
    let albums: [SpotifyAlbum]
    let artists: [SpotifyArtist]
    let playlists: [SpotifyPlaylist]

    var formattedSavedAt: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy HH:mm"
        return formatter.string(from: savedAt)
    }

    var totalItemsCount: Int {
        tracks.count + albums.count + artists.count + playlists.count
    }
}

/// Діагностична інформація про локальне файлове сховище FileManager.
struct StorageDiagnostics {
    let directoryPath: String
    let favoritesFileSize: Int64
    let cacheFileSize: Int64

    var formattedTotalSize: String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: favoritesFileSize + cacheFileSize)
    }
}
