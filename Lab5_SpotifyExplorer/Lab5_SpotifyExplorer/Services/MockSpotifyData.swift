import Foundation

/// Локальний провайдер демонстраційних JSON-даних у точному форматі Spotify Web API.
/// Використовується автоматично, якщо не задані ключі Spotify Developer (`Client ID` / `Client Secret`),
/// щоб перевірити парсинг JSON (`Codable`) та роботу інтерфейсу без обов'язкової реєстрації преміум-акаунту Spotify.
enum MockSpotifyData {
    /// Імітує відповідь ендпоінта `/v1/search` із реальним декодуванням через `JSONDecoder`
    static func search(query: String, filter: SpotifySearchFilter) throws -> SpotifySearchResponse {
        let data = Data(sampleSearchJSON.utf8)
        let decoded = try JSONDecoder().decode(SpotifySearchResponse.self, from: data)

        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !trimmed.isEmpty, trimmed != "popular", trimmed != "hits", trimmed != "pop" else {
            return filterByType(decoded, filter: filter)
        }

        // Фільтруємо елементи за пошуковим запитом, щоб пошук у Demo-режимі працював реалістично
        let filteredTracks = decoded.tracks?.validItems.filter {
            $0.name.lowercased().contains(trimmed) ||
            $0.artistsDisplay.lowercased().contains(trimmed) ||
            ($0.album?.name.lowercased().contains(trimmed) ?? false)
        } ?? []

        let filteredAlbums = decoded.albums?.validItems.filter {
            $0.name.lowercased().contains(trimmed) ||
            $0.artistsDisplay.lowercased().contains(trimmed)
        } ?? []

        let filteredArtists = decoded.artists?.validItems.filter {
            $0.name.lowercased().contains(trimmed) ||
            $0.genresDisplay.lowercased().contains(trimmed)
        } ?? []

        let filteredPlaylists = decoded.playlists?.validItems.filter {
            $0.name.lowercased().contains(trimmed) ||
            ($0.description?.lowercased().contains(trimmed) ?? false)
        } ?? []

        let response = SpotifySearchResponse(
            tracks: SpotifyPagingObject(href: nil, items: filteredTracks.map { Optional($0) }, limit: 10, offset: 0, total: filteredTracks.count, next: nil),
            albums: SpotifyPagingObject(href: nil, items: filteredAlbums.map { Optional($0) }, limit: 10, offset: 0, total: filteredAlbums.count, next: nil),
            artists: SpotifyPagingObject(href: nil, items: filteredArtists.map { Optional($0) }, limit: 10, offset: 0, total: filteredArtists.count, next: nil),
            playlists: SpotifyPagingObject(href: nil, items: filteredPlaylists.map { Optional($0) }, limit: 10, offset: 0, total: filteredPlaylists.count, next: nil)
        )

        return filterByType(response, filter: filter)
    }

    private static func filterByType(_ response: SpotifySearchResponse, filter: SpotifySearchFilter) -> SpotifySearchResponse {
        switch filter {
        case .all:
            return response
        case .tracks:
            return SpotifySearchResponse(tracks: response.tracks, albums: nil, artists: nil, playlists: nil)
        case .albums:
            return SpotifySearchResponse(tracks: nil, albums: response.albums, artists: nil, playlists: nil)
        case .artists:
            return SpotifySearchResponse(tracks: nil, albums: nil, artists: response.artists, playlists: nil)
        case .playlists:
            return SpotifySearchResponse(tracks: nil, albums: nil, artists: nil, playlists: response.playlists)
        }
    }

    /// Імітує відповідь `/v1/albums/{id}/tracks`
    static func albumTracks(for albumID: String) throws -> [SpotifySimplifiedTrack] {
        let json: String
        switch albumID {
        case "album_ram":
            json = """
            {
              "items": [
                {"id": "t1", "name": "Give Life Back to Music", "track_number": 1, "duration_ms": 274000, "explicit": false, "artists": [{"id": "art_dp", "name": "Daft Punk"}]},
                {"id": "t2", "name": "Instant Crush", "track_number": 5, "duration_ms": 337000, "explicit": false, "artists": [{"id": "art_dp", "name": "Daft Punk"}]},
                {"id": "t3", "name": "Get Lucky", "track_number": 8, "duration_ms": 369000, "explicit": false, "artists": [{"id": "art_dp", "name": "Daft Punk"}]}
              ]
            }
            """
        case "album_oe":
            json = """
            {
              "items": [
                {"id": "t4", "name": "Обійми", "track_number": 1, "duration_ms": 225000, "explicit": false, "artists": [{"id": "art_oe", "name": "Океан Ельзи"}]},
                {"id": "t5", "name": "Стріляй", "track_number": 2, "duration_ms": 288000, "explicit": false, "artists": [{"id": "art_oe", "name": "Океан Ельзи"}]},
                {"id": "t6", "name": "На небі", "track_number": 3, "duration_ms": 221000, "explicit": false, "artists": [{"id": "art_oe", "name": "Океан Ельзи"}]}
              ]
            }
            """
        default:
            json = """
            {
              "items": [
                {"id": "t7", "name": "Blinding Lights", "track_number": 1, "duration_ms": 200040, "explicit": false, "artists": [{"id": "art_tw", "name": "The Weeknd"}]},
                {"id": "t8", "name": "Save Your Tears", "track_number": 2, "duration_ms": 215626, "explicit": true, "artists": [{"id": "art_tw", "name": "The Weeknd"}]},
                {"id": "t9", "name": "After Hours", "track_number": 3, "duration_ms": 361026, "explicit": false, "artists": [{"id": "art_tw", "name": "The Weeknd"}]}
              ]
            }
            """
        }
        let decoded = try JSONDecoder().decode(SpotifyPagingObject<SpotifySimplifiedTrack>.self, from: Data(json.utf8))
        return decoded.validItems
    }

    /// Імітує відповідь `/v1/artists/{id}/albums`
    static func artistAlbums(for artistID: String) throws -> [SpotifyAlbum] {
        let data = Data(sampleSearchJSON.utf8)
        let decoded = try JSONDecoder().decode(SpotifySearchResponse.self, from: data)
        let allAlbums = decoded.albums?.validItems ?? []
        let matched = allAlbums.filter { album in
            album.artists?.contains(where: { $0.id == artistID }) ?? false
        }
        return matched.isEmpty ? allAlbums : matched
    }

    // Сирий JSON у точному форматі Spotify Web API v1 Search Response
    private static let sampleSearchJSON = """
    {
      "tracks": {
        "limit": 10,
        "offset": 0,
        "total": 4,
        "items": [
          {
            "id": "track_1",
            "name": "Get Lucky",
            "duration_ms": 248413,
            "explicit": false,
            "popularity": 88,
            "track_number": 8,
            "external_urls": {"spotify": "https://open.spotify.com/track/69kOkLUCkxIZYexIgSG8rq"},
            "artists": [{"id": "art_dp", "name": "Daft Punk"}],
            "album": {"id": "album_ram", "name": "Random Access Memories", "album_type": "album", "release_date": "2013-05-17", "total_tracks": 13}
          },
          {
            "id": "track_2",
            "name": "Обійми",
            "duration_ms": 225000,
            "explicit": false,
            "popularity": 76,
            "track_number": 3,
            "external_urls": {"spotify": "https://open.spotify.com"},
            "artists": [{"id": "art_oe", "name": "Океан Ельзи"}],
            "album": {"id": "album_oe", "name": "Земля", "album_type": "album", "release_date": "2013-05-15", "total_tracks": 12}
          },
          {
            "id": "track_3",
            "name": "Blinding Lights",
            "duration_ms": 200040,
            "explicit": false,
            "popularity": 92,
            "track_number": 9,
            "external_urls": {"spotify": "https://open.spotify.com/track/0VjIjW4GlUZAMYd2vXMi3b"},
            "artists": [{"id": "art_tw", "name": "The Weeknd"}],
            "album": {"id": "album_ah", "name": "After Hours", "album_type": "album", "release_date": "2020-03-20", "total_tracks": 14}
          },
          {
            "id": "track_4",
            "name": "Believer",
            "duration_ms": 204346,
            "explicit": false,
            "popularity": 89,
            "track_number": 4,
            "external_urls": {"spotify": "https://open.spotify.com/track/0pqnGHJpmpxLKifKRmU6WP"},
            "artists": [{"id": "art_id", "name": "Imagine Dragons"}],
            "album": {"id": "album_ev", "name": "Evolve", "album_type": "album", "release_date": "2017-06-23", "total_tracks": 11}
          }
        ]
      },
      "albums": {
        "limit": 10,
        "offset": 0,
        "total": 4,
        "items": [
          {
            "id": "album_ram",
            "name": "Random Access Memories",
            "album_type": "album",
            "release_date": "2013-05-17",
            "total_tracks": 13,
            "artists": [{"id": "art_dp", "name": "Daft Punk"}],
            "external_urls": {"spotify": "https://open.spotify.com/album/4m2880jivSbbyEGAKfITCa"}
          },
          {
            "id": "album_oe",
            "name": "Земля",
            "album_type": "album",
            "release_date": "2013-05-15",
            "total_tracks": 12,
            "artists": [{"id": "art_oe", "name": "Океан Ельзи"}],
            "external_urls": {"spotify": "https://open.spotify.com"}
          },
          {
            "id": "album_ah",
            "name": "After Hours",
            "album_type": "album",
            "release_date": "2020-03-20",
            "total_tracks": 14,
            "artists": [{"id": "art_tw", "name": "The Weeknd"}],
            "external_urls": {"spotify": "https://open.spotify.com/album/4yP0hdKOZPNshxUOjY0cZj"}
          },
          {
            "id": "album_ev",
            "name": "Evolve",
            "album_type": "album",
            "release_date": "2017-06-23",
            "total_tracks": 11,
            "artists": [{"id": "art_id", "name": "Imagine Dragons"}],
            "external_urls": {"spotify": "https://open.spotify.com/album/33pt9HBdGlAbRGBHQgsZsU"}
          }
        ]
      },
      "artists": {
        "limit": 10,
        "offset": 0,
        "total": 4,
        "items": [
          {
            "id": "art_dp",
            "name": "Daft Punk",
            "genres": ["electro", "filter house", "french house"],
            "popularity": 85,
            "followers": {"total": 10200000},
            "external_urls": {"spotify": "https://open.spotify.com/artist/4tZwfgrHOc3mvqYlEYSvVi"}
          },
          {
            "id": "art_oe",
            "name": "Океан Ельзи",
            "genres": ["ukrainian rock", "pop rock"],
            "popularity": 69,
            "followers": {"total": 1450000},
            "external_urls": {"spotify": "https://open.spotify.com"}
          },
          {
            "id": "art_tw",
            "name": "The Weeknd",
            "genres": ["canadian contemporary r&b", "pop"],
            "popularity": 96,
            "followers": {"total": 92000000},
            "external_urls": {"spotify": "https://open.spotify.com/artist/1Xyo4u8uXC1ZmMpatF05PJ"}
          },
          {
            "id": "art_id",
            "name": "Imagine Dragons",
            "genres": ["modern rock", "pop rock"],
            "popularity": 89,
            "followers": {"total": 54000000},
            "external_urls": {"spotify": "https://open.spotify.com/artist/53XhwfbYqKCa1cC15pYq2q"}
          }
        ]
      },
      "playlists": {
        "limit": 10,
        "offset": 0,
        "total": 2,
        "items": [
          {
            "id": "pl_1",
            "name": "Coding Focus Beats",
            "description": "Електроніка та інструментальні треки для комфортного програмування.",
            "owner": {"display_name": "Spotify Editorial"},
            "tracks": {"total": 50},
            "external_urls": {"spotify": "https://open.spotify.com"}
          },
          {
            "id": "pl_2",
            "name": "Український рок: найкраще",
            "description": "Добірка культових треків українських гуртів.",
            "owner": {"display_name": "Music Curator"},
            "tracks": {"total": 35},
            "external_urls": {"spotify": "https://open.spotify.com"}
          }
        ]
      }
    }
    """
}
