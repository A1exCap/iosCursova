import Foundation

/// Фото-нотатка, створена через камеру (або обрана з галереї) та прив'язана до збереженої книги.
struct BookPhotoNote: Codable, Identifiable, Hashable {
    let id: UUID
    let imageFileName: String
    let caption: String
    let createdAt: Date

    init(id: UUID = UUID(), imageFileName: String, caption: String, createdAt: Date = Date()) {
        self.id = id
        self.imageFileName = imageFileName
        self.caption = caption
        self.createdAt = createdAt
    }
}

/// Модель книги у локальному «Списку для читання».
/// Зберігає основну інформацію про книгу, ім'я локального файлу обкладинки та масив фото-нотаток.
struct SavedBook: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let authorsText: String
    let descriptionText: String
    let averageRating: Double?
    let publishedDate: String?
    let pageCount: Int?
    let coverFileName: String?
    let remoteCoverURLString: String?
    let addedAt: Date
    var photoNotes: [BookPhotoNote]

    var ratingDisplay: String {
        guard let averageRating else { return "Без рейтингу" }
        return String(format: "%.1f ★", averageRating)
    }
}
