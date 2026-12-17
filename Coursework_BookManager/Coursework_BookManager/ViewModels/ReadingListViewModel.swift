import Foundation
import UIKit

/// ViewModel для управління локальним «Списком для читання» та фото-нотатками до збережених книг.
@MainActor
final class ReadingListViewModel: ObservableObject {
    @Published private(set) var savedBooks: [SavedBook] = []
    @Published private(set) var isSavingBookID: String?

    private let storage: ReadingListStorageService
    private let apiService: BookAPIServiceProtocol

    init(
        storage: ReadingListStorageService = ReadingListStorageService(),
        apiService: BookAPIServiceProtocol = BookAPIService()
    ) {
        self.storage = storage
        self.apiService = apiService
        self.savedBooks = storage.loadSavedBooks()
    }

    func isSaved(bookID: String) -> Bool {
        savedBooks.contains { $0.id == bookID }
    }

    func savedBook(withID id: String) -> SavedBook? {
        savedBooks.first { $0.id == id }
    }

    /// Зберігає книгу локально разом із завантаженим файлом обкладинки
    func toggleSave(book: BookVolume) async {
        if isSaved(bookID: book.id) {
            removeBook(withID: book.id)
            return
        }

        isSavingBookID = book.id

        var localCoverFileName: String?
        if let coverURL = book.coverURL,
           let imageData = await apiService.downloadImageData(from: coverURL) {
            localCoverFileName = storage.saveCoverImageData(imageData, forBookID: book.id)
        }

        let newEntry = SavedBook(
            id: book.id,
            title: book.title,
            authorsText: book.authorsFormatted,
            descriptionText: book.descriptionText,
            averageRating: book.volumeInfo.averageRating,
            publishedDate: book.volumeInfo.publishedDate,
            pageCount: book.volumeInfo.pageCount,
            coverFileName: localCoverFileName,
            remoteCoverURLString: book.coverURL?.absoluteString,
            addedAt: Date(),
            photoNotes: []
        )

        savedBooks.insert(newEntry, at: 0)
        storage.saveBooks(savedBooks)
        isSavingBookID = nil
    }

    func removeBook(withID id: String) {
        guard let index = savedBooks.firstIndex(where: { $0.id == id }) else { return }
        let book = savedBooks[index]

        // Очищаємо локальні файли обкладинки та всіх фото-нотаток
        storage.deleteCoverImage(fileName: book.coverFileName)
        for note in book.photoNotes {
            storage.deleteNoteImage(fileName: note.imageFileName)
        }

        savedBooks.remove(at: index)
        storage.saveBooks(savedBooks)
    }

    func removeBooks(at offsets: IndexSet) {
        let idsToDelete = offsets.map { savedBooks[$0].id }
        for id in idsToDelete {
            removeBook(withID: id)
        }
    }

    // MARK: - Локальні зображення

    func loadLocalCover(for book: SavedBook) -> UIImage? {
        storage.loadCoverImage(fileName: book.coverFileName)
    }

    func loadPhotoNoteImage(fileName: String) -> UIImage? {
        storage.loadNoteImage(fileName: fileName)
    }

    // MARK: - Фото-нотатки з камери

    /// Зберігає нову фото-нотатку з камери та прив'язує її до вибраної книги
    func addPhotoNote(image: UIImage, caption: String, toBookID bookID: String) {
        guard let index = savedBooks.firstIndex(where: { $0.id == bookID }),
              let savedFileName = storage.saveNoteImage(image) else {
            return
        }

        let cleanCaption = caption.trimmingCharacters(in: .whitespacesAndNewlines)
        let note = BookPhotoNote(
            imageFileName: savedFileName,
            caption: cleanCaption.isEmpty ? "Фото-нотатка від \(Date().formatted(date: .abbreviated, time: .shortened))" : cleanCaption
        )

        savedBooks[index].photoNotes.insert(note, at: 0)
        storage.saveBooks(savedBooks)
    }

    func deletePhotoNote(noteID: UUID, fromBookID bookID: String) {
        guard let bookIndex = savedBooks.firstIndex(where: { $0.id == bookID }),
              let noteIndex = savedBooks[bookIndex].photoNotes.firstIndex(where: { $0.id == noteID }) else {
            return
        }

        let fileName = savedBooks[bookIndex].photoNotes[noteIndex].imageFileName
        storage.deleteNoteImage(fileName: fileName)

        savedBooks[bookIndex].photoNotes.remove(at: noteIndex)
        storage.saveBooks(savedBooks)
    }
}
