import Foundation
import UIKit

/// Сервіс локального збереження даних у файлову систему пристрою (`Documents`).
/// Зберігає JSON-список книг (`reading_list.json`), локальні файли обкладинок та фото-нотатки з камери.
final class ReadingListStorageService {
    private let fileManager = FileManager.default
    private let jsonFileName = "reading_list.json"
    private let coversFolderName = "BookCovers"
    private let notesFolderName = "BookNotes"

    private var documentsDirectory: URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private var readingListFileURL: URL {
        documentsDirectory.appendingPathComponent(jsonFileName)
    }

    private var coversDirectoryURL: URL {
        documentsDirectory.appendingPathComponent(coversFolderName, isDirectory: true)
    }

    private var notesDirectoryURL: URL {
        documentsDirectory.appendingPathComponent(notesFolderName, isDirectory: true)
    }

    init() {
        createDirectoriesIfNeeded()
    }

    private func createDirectoriesIfNeeded() {
        try? fileManager.createDirectory(at: coversDirectoryURL, withIntermediateDirectories: true)
        try? fileManager.createDirectory(at: notesDirectoryURL, withIntermediateDirectories: true)
    }

    // MARK: - Завантаження та збереження списку книг

    func loadSavedBooks() -> [SavedBook] {
        guard fileManager.fileExists(atPath: readingListFileURL.path),
              let data = try? Data(contentsOf: readingListFileURL) else {
            return []
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode([SavedBook].self, from: data)) ?? []
    }

    func saveBooks(_ books: [SavedBook]) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        guard let data = try? encoder.encode(books) else { return }
        try? data.write(to: readingListFileURL, options: [.atomic])
    }

    // MARK: - Робота з локальними файлами обкладинок

    /// Зберігає байти обкладинки на диск і повертає ім'я файлу
    func saveCoverImageData(_ data: Data, forBookID bookID: String) -> String? {
        createDirectoriesIfNeeded()
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_"))
        let safeBookID = String(bookID.unicodeScalars.map { allowed.contains($0) ? Character($0) : "_" })
        let fileName = "cover_\(safeBookID).jpg"
        let targetURL = coversDirectoryURL.appendingPathComponent(fileName)

        do {
            try data.write(to: targetURL, options: [.atomic])
            return fileName
        } catch {
            return nil
        }
    }

    func loadCoverImage(fileName: String?) -> UIImage? {
        guard let fileName else { return nil }
        let fileURL = coversDirectoryURL.appendingPathComponent(fileName)
        return UIImage(contentsOfFile: fileURL.path)
    }

    func deleteCoverImage(fileName: String?) {
        guard let fileName else { return }
        let fileURL = coversDirectoryURL.appendingPathComponent(fileName)
        try? fileManager.removeItem(at: fileURL)
    }

    // MARK: - Робота з локальними файлами фото-нотаток (Камера)

    /// Стискає `UIImage` у JPEG та зберігає в `Documents/BookNotes`
    func saveNoteImage(_ image: UIImage) -> String? {
        createDirectoriesIfNeeded()
        let fileName = "note_\(UUID().uuidString).jpg"
        let targetURL = notesDirectoryURL.appendingPathComponent(fileName)

        guard let jpegData = image.jpegData(compressionQuality: 0.82) else {
            return nil
        }

        do {
            try jpegData.write(to: targetURL, options: [.atomic])
            return fileName
        } catch {
            return nil
        }
    }

    func loadNoteImage(fileName: String) -> UIImage? {
        let fileURL = notesDirectoryURL.appendingPathComponent(fileName)
        return UIImage(contentsOfFile: fileURL.path)
    }

    func deleteNoteImage(fileName: String) {
        let fileURL = notesDirectoryURL.appendingPathComponent(fileName)
        try? fileManager.removeItem(at: fileURL)
    }
}
