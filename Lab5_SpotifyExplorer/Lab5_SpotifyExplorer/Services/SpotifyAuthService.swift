import Foundation

/// Контракт сервісу авторизації (аналог інтерфейсу `ISpotifyAuthService` у C#)
protocol SpotifyAuthServiceProtocol {
    func getValidAccessToken() async throws -> String
    func invalidateToken()
}

/// Сервіс авторизації Spotify Web API через OAuth 2.0 Client Credentials Flow.
/// Отримує Bearer-токен через POST-запит на `https://accounts.spotify.com/api/token`
/// та кешує його до моменту закінчення терміну дії (`expires_in`).
final class SpotifyAuthService: SpotifyAuthServiceProtocol {
    private let session: URLSession
    private var cachedToken: String?
    private var tokenExpirationDate: Date?

    init(session: URLSession = .shared) {
        self.session = session
    }

    func invalidateToken() {
        cachedToken = nil
        tokenExpirationDate = nil
    }

    func getValidAccessToken() async throws -> String {
        // Якщо є валідний кешований токен із запасом у 60 секунд — повертаємо його повторно
        if let token = cachedToken,
           let expiration = tokenExpirationDate,
           Date().addingTimeInterval(60) < expiration {
            return token
        }

        let clientID = SpotifyConfig.clientID
        let clientSecret = SpotifyConfig.clientSecret
        guard !clientID.isEmpty, !clientSecret.isEmpty else {
            throw SpotifyError.missingCredentials
        }

        guard let url = URL(string: SpotifyConfig.tokenEndpoint) else {
            throw SpotifyError.invalidURL
        }

        // Формуємо заголовок Basic Auth: Base64("clientID:clientSecret")
        let credentialsString = "\(clientID):\(clientSecret)"
        guard let credentialsData = credentialsString.data(using: .utf8) else {
            throw SpotifyError.missingCredentials
        }
        let base64Credentials = credentialsData.base64EncodedString()

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Basic \(base64Credentials)", forHTTPHeaderField: "Authorization")
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = "grant_type=client_credentials".data(using: .utf8)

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

        guard (200...299).contains(httpResponse.statusCode) else {
            let bodyText = String(data: data, encoding: .utf8) ?? "Невідома помилка"
            throw SpotifyError.authenticationFailed(statusCode: httpResponse.statusCode, details: bodyText)
        }

        do {
            let tokenResponse = try JSONDecoder().decode(SpotifyTokenResponse.self, from: data)
            self.cachedToken = tokenResponse.accessToken
            self.tokenExpirationDate = Date().addingTimeInterval(TimeInterval(tokenResponse.expiresIn))
            return tokenResponse.accessToken
        } catch {
            throw SpotifyError.decodingError(error)
        }
    }
}
