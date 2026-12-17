import Foundation

/// Контракт Data Layer для взаємодії зі Spotify Web API.
/// Аналог репозиторію / API-клієнта (`ISpotifyApiService`) у C#.
protocol SpotifyAPIServiceProtocol {
    func search(query: String, filter: SpotifySearchFilter, limit: Int) async throws -> SpotifySearchResponse
    func fetchAlbumTracks(albumID: String) async throws -> [SpotifySimplifiedTrack]
    func fetchArtistAlbums(artistID: String) async throws -> [SpotifyAlbum]
}

/// Прошарок даних (Data Layer), що інкапсулює мережеві запити через `URLSession`,
/// авторизацію через Bearer-токен та декодування JSON у Swift-моделі.
final class SpotifyAPIService: SpotifyAPIServiceProtocol {
    private let session: URLSession
    private let authService: SpotifyAuthServiceProtocol

    init(
        session: URLSession = .shared,
        authService: SpotifyAuthServiceProtocol = SpotifyAuthService()
    ) {
        self.session = session
        self.authService = authService
    }

    /// Пошук треків, альбомів, виконавців та плейлистів через `GET /v1/search`
    func search(query: String, filter: SpotifySearchFilter, limit: Int = 10) async throws -> SpotifySearchResponse {
        if SpotifyConfig.isDemoModeEnabled {
            return try MockSpotifyData.search(query: query, filter: filter)
        }

        var components = URLComponents(string: "\(SpotifyConfig.baseAPIURL)/search")
        components?.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "type", value: filter.apiTypeParameter),
            URLQueryItem(name: "limit", value: String(min(max(limit, 1), 10))) // Обмеження до 10 для Dev Mode
        ]

        guard let url = components?.url else {
            throw SpotifyError.invalidURL
        }

        return try await performAuthorizedGET(url: url, responseType: SpotifySearchResponse.self)
    }

    /// Отримання списку треків альбому через `GET /v1/albums/{id}/tracks`
    func fetchAlbumTracks(albumID: String) async throws -> [SpotifySimplifiedTrack] {
        if SpotifyConfig.isDemoModeEnabled {
            return try MockSpotifyData.albumTracks(for: albumID)
        }

        var components = URLComponents(string: "\(SpotifyConfig.baseAPIURL)/albums/\(albumID)/tracks")
        components?.queryItems = [URLQueryItem(name: "limit", value: "30")]

        guard let url = components?.url else {
            throw SpotifyError.invalidURL
        }

        let paging = try await performAuthorizedGET(
            url: url,
            responseType: SpotifyPagingObject<SpotifySimplifiedTrack>.self
        )
        return paging.validItems
    }

    /// Отримання альбомів виконавця через `GET /v1/artists/{id}/albums`
    func fetchArtistAlbums(artistID: String) async throws -> [SpotifyAlbum] {
        if SpotifyConfig.isDemoModeEnabled {
            return try MockSpotifyData.artistAlbums(for: artistID)
        }

        var components = URLComponents(string: "\(SpotifyConfig.baseAPIURL)/artists/\(artistID)/albums")
        components?.queryItems = [
            URLQueryItem(name: "include_groups", value: "album,single"),
            URLQueryItem(name: "limit", value: "10")
        ]

        guard let url = components?.url else {
            throw SpotifyError.invalidURL
        }

        let paging = try await performAuthorizedGET(
            url: url,
            responseType: SpotifyPagingObject<SpotifyAlbum>.self
        )
        return paging.validItems
    }

    // MARK: - Приватний універсальний метод для HTTP GET запитів (аналог HttpClient.GetFromJsonAsync<T>)

    /// Виконує авторизований запит через `URLSession.shared.data(for:)` (сучасний async/await аналог `dataTask`),
    /// автоматично підставляє Bearer-токен та оновлює його при 401 Unauthorized.
    private func performAuthorizedGET<T: Decodable>(url: URL, responseType: T.Type, retryOnUnauthorized: Bool = true) async throws -> T {
        let token = try await authService.getValidAccessToken()

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw SpotifyError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw SpotifyError.networkError(URLError(.badServerResponse))
        }

        // Якщо токен протермінувався на стороні сервера (401), скидаємо кеш і повторюємо запит 1 раз
        if httpResponse.statusCode == 401, retryOnUnauthorized {
            authService.invalidateToken()
            return try await performAuthorizedGET(url: url, responseType: responseType, retryOnUnauthorized: false)
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            let message = String(data: data, encoding: .utf8) ?? "HTTP Error"
            throw SpotifyError.httpError(statusCode: httpResponse.statusCode, message: message)
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw SpotifyError.decodingError(error)
        }
    }
}
