import Foundation

/// Типізовані помилки мережевого та локального шарів додатку «Менеджер книг».
enum BookAPIError: LocalizedError {
    case emptyQuery
    case invalidURL
    case rateLimited
    case httpError(statusCode: Int, message: String)
    case decodingError(Error)
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .emptyQuery:
            return "Введіть назву книги або ім'я автора для пошуку."
        case .invalidURL:
            return "Не вдалося сформувати коректну URL-адресу запиту."
        case .rateLimited:
            return "Перевищено ліміт запитів до Google Books API (HTTP 429). Спробуйте трохи пізніше, додайте API Key у Налаштуваннях або увімкніть Demo-дані."
        case .httpError(let statusCode, let message):
            return "Помилка сервера Google Books (HTTP \(statusCode)): \(message)"
        case .decodingError(let error):
            return "Помилка декодування JSON-відповіді: \(error.localizedDescription)"
        case .networkError(let error):
            return "Помилка мережі: \(error.localizedDescription)"
        }
    }
}
