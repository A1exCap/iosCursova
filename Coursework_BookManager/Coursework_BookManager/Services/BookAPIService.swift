import Foundation

/// Конфігурація налаштувань Google Books API
enum BookAPIConfig {
    static let baseURL = "https://www.googleapis.com/books/v1/volumes"
    static let defaultAPIKey = "AIzaSyAzGWmB7GSWU-WabZ3VmPHVKXhq_OksngM"
    private static let apiKeyStorageKey = "google_books_api_key"

    /// Ключ Google Books API (використовує збережений у налаштуваннях або `defaultAPIKey`)
    static var apiKey: String {
        get {
            let saved = UserDefaults.standard.string(forKey: apiKeyStorageKey)?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return saved.isEmpty ? defaultAPIKey : saved
        }
        set {
            UserDefaults.standard.set(
                newValue.trimmingCharacters(in: .whitespacesAndNewlines),
                forKey: apiKeyStorageKey
            )
        }
    }
}

/// Допоміжна модель для читання тексту помилки з JSON-відповіді Google API
private struct GoogleErrorEnvelope: Decodable {
    struct ErrorDetail: Decodable {
        let code: Int?
        let message: String?
    }
    let error: ErrorDetail?
}

/// Контракт мережевого шару для пошуку книг та завантаження обкладинок
protocol BookAPIServiceProtocol {
    func searchBooks(query: String, startIndex: Int, maxResults: Int) async throws -> GoogleBooksResponse
    func downloadImageData(from url: URL) async -> Data?
}

/// Сервіс взаємодії з Google Books REST API (`https://www.googleapis.com/books/v1/volumes`)
final class BookAPIService: BookAPIServiceProtocol {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    /// Виконує пошуковий запит із підтримкою пагінації (`startIndex`, `maxResults`)
    func searchBooks(query: String, startIndex: Int = 0, maxResults: Int = 15) async throws -> GoogleBooksResponse {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw BookAPIError.emptyQuery
        }

        var components = URLComponents(string: BookAPIConfig.baseURL)
        var queryItems = [
            URLQueryItem(name: "q", value: trimmed),
            URLQueryItem(name: "startIndex", value: String(max(0, startIndex))),
            URLQueryItem(name: "maxResults", value: String(min(max(maxResults, 1), 40)))
        ]

        let apiKey = BookAPIConfig.apiKey
        if !apiKey.isEmpty {
            queryItems.append(URLQueryItem(name: "key", value: apiKey))
        }
        components?.queryItems = queryItems

        guard let url = components?.url else {
            throw BookAPIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 20

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw BookAPIError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw BookAPIError.networkError(URLError(.badServerResponse))
        }

        if httpResponse.statusCode == 429 {
            if apiKey.isEmpty {
                throw BookAPIError.missingAPIKeyOrRateLimited
            }
            throw BookAPIError.rateLimited
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            let parsedMessage = (try? JSONDecoder().decode(GoogleErrorEnvelope.self, from: data))?.error?.message
            let fallbackMessage = parsedMessage ?? "Код відповіді \(httpResponse.statusCode)"
            throw BookAPIError.httpError(statusCode: httpResponse.statusCode, message: fallbackMessage)
        }

        do {
            return try JSONDecoder().decode(GoogleBooksResponse.self, from: data)
        } catch {
            throw BookAPIError.decodingError(error)
        }
    }

    /// Асинхронне завантаження байтів зображення обкладинки для локального кешування
    func downloadImageData(from url: URL) async -> Data? {
        do {
            let (data, response) = try await session.data(from: url)
            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode),
                  !data.isEmpty else {
                return nil
            }
            return data
        } catch {
            return nil
        }
    }
}
