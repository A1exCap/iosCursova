import Foundation

/// Типізовані помилки мережевого шару додатку «Менеджер книг».
enum BookAPIError: LocalizedError {
    case emptyQuery
    case invalidURL
    case missingAPIKeyOrRateLimited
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
        case .missingAPIKeyOrRateLimited:
            return "Сервер Google Books повернув ліміт для анонімних запитів (HTTP 429). Вкажіть безкоштовний Google Books API Key у Налаштуваннях (іконка шестерні вгорі)."
        case .rateLimited:
            return "Перевищено ліміт запитів до Google Books API (HTTP 429). Зачекайте кілька секунд і спробуйте ще раз."
        case .httpError(let statusCode, let message):
            return "Помилка сервера Google Books (HTTP \(statusCode)): \(message)"
        case .decodingError(let error):
            return "Помилка обробки даних: \(error.localizedDescription)"
        case .networkError(let error):
            return "Помилка з'єднання з мережею: \(error.localizedDescription)"
        }
    }
}
