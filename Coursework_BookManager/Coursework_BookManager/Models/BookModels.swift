import Foundation

// MARK: - Параметри пошуку

/// Режим пошукового запиту для параметра `q=` у Google Books API `/volumes`
enum BookSearchScope: String, CaseIterable, Identifiable {
    case all = "Усе"
    case title = "За назвою"
    case author = "За автором"

    var id: String { rawValue }

    /// Формує префікс відповідно до документації Google Books (`intitle:`, `inauthor:`)
    func buildQuery(from rawText: String) -> String {
        let trimmed = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        switch self {
        case .all:
            return trimmed
        case .title:
            return "intitle:\(trimmed)"
        case .author:
            return "inauthor:\(trimmed)"
        }
    }
}

// MARK: - Моделі відповіді Google Books API (/books/v1/volumes)

/// Кореневий об'єкт відповіді Google Books API
struct GoogleBooksResponse: Codable {
    let kind: String?
    let totalItems: Int?
    let items: [BookVolume]?
}

/// Окремий запис книги (`items[]`)
struct BookVolume: Codable, Identifiable, Hashable {
    let id: String
    let selfLink: String?
    let volumeInfo: VolumeInfo

    init(id: String, selfLink: String? = nil, volumeInfo: VolumeInfo) {
        self.id = id
        self.selfLink = selfLink
        self.volumeInfo = volumeInfo
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = (try? container.decode(String.self, forKey: .id)) ?? UUID().uuidString
        self.selfLink = try? container.decodeIfPresent(String.self, forKey: .selfLink)
        self.volumeInfo = (try? container.decodeIfPresent(VolumeInfo.self, forKey: .volumeInfo)) ?? VolumeInfo(title: "Без назви")
    }

    var title: String {
        let trimmed = (volumeInfo.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Без назви" : trimmed
    }

    var authorsFormatted: String {
        guard let authors = volumeInfo.authors, !authors.isEmpty else {
            return "Автор невідомий"
        }
        return authors.joined(separator: ", ")
    }

    var descriptionText: String {
        let raw = volumeInfo.description ?? "Опис для цієї книги відсутній у базі Google Books."
        return raw
            .replacingOccurrences(of: "<br>", with: "\n")
            .replacingOccurrences(of: "<br/>", with: "\n")
            .replacingOccurrences(of: "<p>", with: "")
            .replacingOccurrences(of: "</p>", with: "\n")
            .replacingOccurrences(of: "<b>", with: "")
            .replacingOccurrences(of: "</b>", with: "")
            .replacingOccurrences(of: "<i>", with: "")
            .replacingOccurrences(of: "</i>", with: "")
    }

    var ratingText: String {
        guard let rating = volumeInfo.averageRating else {
            return "Без рейтингу"
        }
        if let count = volumeInfo.ratingsCount {
            return String(format: "%.1f ★ (%d)", rating, count)
        }
        return String(format: "%.1f ★", rating)
    }

    var coverURL: URL? {
        volumeInfo.imageLinks?.bestSecureURL
    }
}

/// Вкладений об'єкт метаданих книги (`volumeInfo`)
struct VolumeInfo: Codable, Hashable {
    let title: String?
    let subtitle: String?
    let authors: [String]?
    let publisher: String?
    let publishedDate: String?
    let description: String?
    let pageCount: Int?
    let categories: [String]?
    let averageRating: Double?
    let ratingsCount: Int?
    let imageLinks: ImageLinks?
    let language: String?
    let previewLink: String?

    init(
        title: String? = nil,
        subtitle: String? = nil,
        authors: [String]? = nil,
        publisher: String? = nil,
        publishedDate: String? = nil,
        description: String? = nil,
        pageCount: Int? = nil,
        categories: [String]? = nil,
        averageRating: Double? = nil,
        ratingsCount: Int? = nil,
        imageLinks: ImageLinks? = nil,
        language: String? = nil,
        previewLink: String? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.authors = authors
        self.publisher = publisher
        self.publishedDate = publishedDate
        self.description = description
        self.pageCount = pageCount
        self.categories = categories
        self.averageRating = averageRating
        self.ratingsCount = ratingsCount
        self.imageLinks = imageLinks
        self.language = language
        self.previewLink = previewLink
    }
}

/// Вкладений об'єкт посилань на обкладинку (`imageLinks`).
/// Google Books часто повертає `http://`, який iOS App Transport Security блокує,
/// тому посилання автоматично приводяться до `https://`.
struct ImageLinks: Codable, Hashable {
    let smallThumbnail: String?
    let thumbnail: String?
    let small: String?
    let medium: String?
    let large: String?
    let extraLarge: String?

    var bestSecureURL: URL? {
        let candidates = [large, medium, small, thumbnail, smallThumbnail]
        guard let rawURL = candidates.compactMap({ $0 }).first else {
            return nil
        }
        return Self.makeSecureURL(from: rawURL)
    }

    var smallSecureURL: URL? {
        let candidates = [thumbnail, smallThumbnail, small]
        guard let rawURL = candidates.compactMap({ $0 }).first else {
            return nil
        }
        return Self.makeSecureURL(from: rawURL)
    }

    private static func makeSecureURL(from raw: String) -> URL? {
        let https = raw
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "http://", with: "https://")
        if let direct = URL(string: https) {
            return direct
        }
        return https
            .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
            .flatMap(URL.init(string:))
    }
}
