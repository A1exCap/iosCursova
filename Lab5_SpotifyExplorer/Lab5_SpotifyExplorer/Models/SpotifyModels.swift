import Foundation

// MARK: - Категорії пошуку Spotify API

/// Типи сутностей, які підтримує ендпоінт `/v1/search` Spotify Web API
enum SpotifySearchFilter: String, CaseIterable, Identifiable {
    case all = "Усі"
    case tracks = "Треки"
    case albums = "Альбоми"
    case artists = "Виконавці"
    case playlists = "Плейлисти"

    var id: String { rawValue }

    /// Параметр `type` для GET-запиту до Spotify API
    var apiTypeParameter: String {
        switch self {
        case .all:
            return "track,album,artist,playlist"
        case .tracks:
            return "track"
        case .albums:
            return "album"
        case .artists:
            return "artist"
        case .playlists:
            return "playlist"
        }
    }
}

// MARK: - Відповідь авторизації OAuth 2.0

/// Відповідь від `POST https://accounts.spotify.com/api/token` (Client Credentials Flow)
struct SpotifyTokenResponse: Codable {
    let accessToken: String
    let tokenType: String
    let expiresIn: Int

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType = "token_type"
        case expiresIn = "expires_in"
    }
}

// MARK: - Коренева відповідь пошуку (/v1/search)

struct SpotifySearchResponse: Codable {
    let tracks: SpotifyPagingObject<SpotifyTrack>?
    let albums: SpotifyPagingObject<SpotifyAlbum>?
    let artists: SpotifyPagingObject<SpotifyArtist>?
    let playlists: SpotifyPagingObject<SpotifyPlaylist>?
}

/// Універсальний контейнер пагінації Spotify (`Generic`, аналог `PagedResult<T>` у C#).
/// Використовуємо `[T?]`, оскільки Spotify API може повертати `null` елементи всередині масиву `playlists.items`.
struct SpotifyPagingObject<T: Codable>: Codable {
    let href: String?
    let items: [T?]
    let limit: Int?
    let offset: Int?
    let total: Int?
    let next: String?

    /// Повертає безпечний масив без `nil` значень
    var validItems: [T] {
        items.compactMap { $0 }
    }
}

// MARK: - Спільні вкладені об'єкти

struct SpotifyImage: Codable, Hashable {
    let url: String
    let height: Int?
    let width: Int?

    var secureURL: URL? {
        URL(string: url.replacingOccurrences(of: "http://", with: "https://"))
    }
}

struct SpotifyExternalURLs: Codable, Hashable {
    let spotify: String?

    var openURL: URL? {
        guard let spotify else { return nil }
        return URL(string: spotify)
    }
}

struct SpotifyFollowers: Codable, Hashable {
    let total: Int?
}

struct SpotifySimplifiedArtist: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let externalUrls: SpotifyExternalURLs?

    enum CodingKeys: String, CodingKey {
        case id, name
        case externalUrls = "external_urls"
    }
}

struct SpotifySimplifiedAlbum: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let albumType: String?
    let releaseDate: String?
    let totalTracks: Int?
    let images: [SpotifyImage]?
    let externalUrls: SpotifyExternalURLs?

    enum CodingKeys: String, CodingKey {
        case id, name, images
        case albumType = "album_type"
        case releaseDate = "release_date"
        case totalTracks = "total_tracks"
        case externalUrls = "external_urls"
    }

    var coverURL: URL? {
        images?.first?.secureURL
    }
}

// MARK: - Основні моделі сутностей (Track, Album, Artist, Playlist)

struct SpotifyTrack: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let artists: [SpotifySimplifiedArtist]
    let album: SpotifySimplifiedAlbum?
    let durationMs: Int?
    let explicit: Bool?
    let popularity: Int?
    let trackNumber: Int?
    let externalUrls: SpotifyExternalURLs?

    enum CodingKeys: String, CodingKey {
        case id, name, artists, album, explicit, popularity
        case durationMs = "duration_ms"
        case trackNumber = "track_number"
        case externalUrls = "external_urls"
    }

    var artistsDisplay: String {
        let names = artists.map(\.name)
        return names.isEmpty ? "Невідомий виконавець" : names.joined(separator: ", ")
    }

    var coverURL: URL? {
        album?.coverURL
    }

    /// Форматує тривалість із мілісекунд у вигляд `mm:ss`
    var formattedDuration: String {
        guard let durationMs else { return "--:--" }
        let totalSeconds = durationMs / 1000
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

struct SpotifySimplifiedTrack: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let trackNumber: Int?
    let durationMs: Int?
    let explicit: Bool?
    let artists: [SpotifySimplifiedArtist]?
    let externalUrls: SpotifyExternalURLs?

    enum CodingKeys: String, CodingKey {
        case id, name, explicit, artists
        case trackNumber = "track_number"
        case durationMs = "duration_ms"
        case externalUrls = "external_urls"
    }

    var formattedDuration: String {
        guard let durationMs else { return "--:--" }
        let totalSeconds = durationMs / 1000
        return String(format: "%d:%02d", totalSeconds / 60, totalSeconds % 60)
    }
}

struct SpotifyAlbum: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let albumType: String?
    let artists: [SpotifySimplifiedArtist]?
    let images: [SpotifyImage]?
    let releaseDate: String?
    let totalTracks: Int?
    let externalUrls: SpotifyExternalURLs?

    enum CodingKeys: String, CodingKey {
        case id, name, artists, images
        case albumType = "album_type"
        case releaseDate = "release_date"
        case totalTracks = "total_tracks"
        case externalUrls = "external_urls"
    }

    var artistsDisplay: String {
        let names = artists?.map(\.name) ?? []
        return names.isEmpty ? "Різні виконавці" : names.joined(separator: ", ")
    }

    var coverURL: URL? {
        images?.first?.secureURL
    }
}

struct SpotifyArtist: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let genres: [String]?
    let images: [SpotifyImage]?
    let popularity: Int?
    let followers: SpotifyFollowers?
    let externalUrls: SpotifyExternalURLs?

    enum CodingKeys: String, CodingKey {
        case id, name, genres, images, popularity, followers
        case externalUrls = "external_urls"
    }

    var coverURL: URL? {
        images?.first?.secureURL
    }

    var genresDisplay: String {
        guard let genres, !genres.isEmpty else { return "Жанри не вказано" }
        return genres.prefix(3).joined(separator: " • ")
    }
}

struct SpotifyPlaylistOwner: Codable, Hashable {
    let displayName: String?

    enum CodingKeys: String, CodingKey {
        case displayName = "display_name"
    }
}

struct SpotifyPlaylistTracksSummary: Codable, Hashable {
    let total: Int?
}

struct SpotifyPlaylist: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let description: String?
    let images: [SpotifyImage]?
    let owner: SpotifyPlaylistOwner?
    let tracks: SpotifyPlaylistTracksSummary?
    let externalUrls: SpotifyExternalURLs?

    enum CodingKeys: String, CodingKey {
        case id, name, description, images, owner, tracks
        case externalUrls = "external_urls"
    }

    var coverURL: URL? {
        images?.first?.secureURL
    }

    var ownerDisplay: String {
        owner?.displayName ?? "Spotify"
    }
}
