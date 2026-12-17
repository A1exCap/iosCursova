import Foundation

/// Типізовані помилки мережевого шару для роботи зі Spotify Web API.
/// Реалізує протокол `LocalizedError` для надання зрозумілого опису помилки користувачеві.
enum SpotifyError: LocalizedError {
    case invalidURL
    case missingCredentials
    case authenticationFailed(statusCode: Int, details: String)
    case httpError(statusCode: Int, message: String)
    case decodingError(Error)
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Некоректна URL-адреса запиту до Spotify API."
        case .missingCredentials:
            return "Не вказано Spotify Client ID або Client Secret. Відкрийте Налаштування або увімкніть Demo-режим."
        case .authenticationFailed(let statusCode, let details):
            return "Помилка OAuth 2.0 авторизації (HTTP \(statusCode)): \(details)"
        case .httpError(let statusCode, let message):
            return "Помилка сервера Spotify (HTTP \(statusCode)): \(message)"
        case .decodingError(let error):
            return "Не вдалося розпарсити JSON-відповідь: \(error.localizedDescription)"
        case .networkError(let error):
            return "Проблема з мережевим з'єднанням: \(error.localizedDescription)"
        }
    }
}
