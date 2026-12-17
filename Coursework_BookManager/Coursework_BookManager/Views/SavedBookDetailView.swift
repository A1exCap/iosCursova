import SwiftUI
import UIKit

/// Ідентифікована обгортка для передачі фотографії у модальне вікно
private struct CapturedPhotoItem: Identifiable {
    let id = UUID()
    let image: UIImage
}

/// Ідентифікована обгортка для джерела камери / фотогалереї
private struct PickerSourceItem: Identifiable {
    let sourceType: UIImagePickerController.SourceType
    var id: Int { sourceType.rawValue }
}

/// Детальний екран збереженої книги з функцією камери для створення та перегляду фото-нотаток.
struct SavedBookDetailView: View {
    let bookID: String
    @EnvironmentObject private var readingListViewModel: ReadingListViewModel

    @State private var isSourceDialogPresented = false
    @State private var activePickerSource: PickerSourceItem?
    @State private var capturedBufferImage: UIImage?
    @State private var pendingCapturedPhoto: CapturedPhotoItem?
    @State private var noteCaptionInput: String = ""
    @State private var fullscreenNote: BookPhotoNote?

    private var book: SavedBook? {
        readingListViewModel.savedBook(withID: bookID)
    }

    private var isCameraAvailable: Bool {
        UIImagePickerController.isSourceTypeAvailable(.camera)
    }

    var body: some View {
        Group {
            if let book {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        // Картка книги з локальною обкладинкою
                        HStack(alignment: .top, spacing: 14) {
                            BookCoverView(
                                localImage: readingListViewModel.loadLocalCover(for: book),
                                remoteURL: book.remoteCoverURLString.flatMap(URL.init(string:)),
                                title: book.title,
                                width: 96,
                                height: 142,
                                cornerRadius: 8
                            )

                            VStack(alignment: .leading, spacing: 5) {
                                Text(book.title)
                                    .font(.headline)

                                Text(book.authorsText)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)

                                Text(book.ratingDisplay)
                                    .font(.caption)
                                    .foregroundColor(.secondary)

                                if let pages = book.pageCount {
                                    Text("\(pages) стор.")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }

                                Text("Додано: \(book.addedAt.formatted(date: .abbreviated, time: .omitted))")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(Color(uiColor: .secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                        // Блок фото-нотаток із камери (Системний ресурс)
                        photoNotesSection(for: book)

                        // Опис книги
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Опис")
                                .font(.headline)
                            Text(book.descriptionText)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .lineSpacing(3)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(Color(uiColor: .secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding()
                }
                .background(Color(uiColor: .systemGroupedBackground))
                .navigationTitle("Збережена книга")
                .navigationBarTitleDisplayMode(.inline)
                .confirmationDialog(
                    "Додати фото-нотатку",
                    isPresented: $isSourceDialogPresented,
                    titleVisibility: .visible
                ) {
                    if isCameraAvailable {
                        Button("Зробити фото камерою") {
                            activePickerSource = PickerSourceItem(sourceType: .camera)
                        }
                    }

                    if UIImagePickerController.isSourceTypeAvailable(.photoLibrary) {
                        Button("Обрати з фотогалереї") {
                            activePickerSource = PickerSourceItem(sourceType: .photoLibrary)
                        }
                    }

                    Button("Скасувати", role: .cancel) {}
                } message: {
                    Text(
                        isCameraAvailable
                        ? "Сфотографуйте сторінку або цитату з книги."
                        : "Камера недоступна в симуляторі — оберіть зображення з фотогалереї."
                    )
                }
                .sheet(
                    item: $activePickerSource,
                    onDismiss: {
                        if let buffered = capturedBufferImage {
                            capturedBufferImage = nil
                            noteCaptionInput = ""
                            pendingCapturedPhoto = CapturedPhotoItem(image: buffered)
                        }
                    }
                ) { pickerItem in
                    CameraPickerView(sourceType: pickerItem.sourceType) { capturedImage in
                        capturedBufferImage = capturedImage
                    }
                    .ignoresSafeArea()
                }
                .sheet(item: $pendingCapturedPhoto) { captured in
                    noteCaptionSheet(for: captured, bookID: book.id)
                }
                .fullScreenCover(item: $fullscreenNote) { note in
                    fullscreenNoteViewer(note: note, bookID: book.id)
                }
            } else {
                VStack(spacing: 10) {
                    Image(systemName: "book.closed")
                        .font(.system(size: 38))
                        .foregroundColor(.secondary)
                    Text("Книгу видалено зі списку")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    // MARK: - Секція фото-нотаток

    private func photoNotesSection(for book: SavedBook) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Фото-нотатки")
                    .font(.headline)
                Spacer()
                Button {
                    isSourceDialogPresented = true
                } label: {
                    Label("Додати фото", systemImage: "camera")
                        .font(.subheadline.weight(.medium))
                }
            }

            if book.photoNotes.isEmpty {
                Text("Немає фото-нотаток. Натисніть «Додати фото», щоб сфотографувати сторінку чи цитату та прив'язати її до цієї книги.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .padding(.vertical, 4)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 12)], spacing: 12) {
                    ForEach(book.photoNotes) { note in
                        VStack(alignment: .leading, spacing: 6) {
                            if let uiImage = readingListViewModel.loadPhotoNoteImage(fileName: note.imageFileName) {
                                Color.clear
                                    .frame(height: 120)
                                    .overlay(
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                    )
                                    .clipped()
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        fullscreenNote = note
                                    }
                            }

                            Text(note.caption)
                                .font(.caption)
                                .lineLimit(2)

                            HStack {
                                Text(note.createdAt.formatted(date: .numeric, time: .omitted))
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Button(role: .destructive) {
                                    readingListViewModel.deletePhotoNote(noteID: note.id, fromBookID: book.id)
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.caption)
                                }
                            }
                        }
                        .padding(8)
                        .background(Color(uiColor: .systemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
        .padding(14)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Модальне вікно введення підпису до зробленого фото

    private func noteCaptionSheet(for captured: CapturedPhotoItem, bookID: String) -> some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(uiImage: captured.image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 260)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                TextField("Коментар або сторінка (необов'язково)", text: $noteCaptionInput)
                    .padding(12)
                    .background(Color(uiColor: .secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                Spacer()
            }
            .padding()
            .navigationTitle("Нова фото-нотатка")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Скасувати") {
                        pendingCapturedPhoto = nil
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти") {
                        readingListViewModel.addPhotoNote(
                            image: captured.image,
                            caption: noteCaptionInput,
                            toBookID: bookID
                        )
                        pendingCapturedPhoto = nil
                    }
                }
            }
        }
    }

    // MARK: - Повноекранний перегляд фото-нотатки

    private func fullscreenNoteViewer(note: BookPhotoNote, bookID: String) -> some View {
        NavigationStack {
            VStack(spacing: 14) {
                if let uiImage = readingListViewModel.loadPhotoNoteImage(fileName: note.imageFileName) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }

                Text(note.caption)
                    .font(.headline)
                    .padding(.horizontal)

                Text(note.createdAt.formatted(date: .long, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.bottom)
            }
            .background(Color(uiColor: .systemBackground))
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Закрити") {
                        fullscreenNote = nil
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(role: .destructive) {
                        readingListViewModel.deletePhotoNote(noteID: note.id, fromBookID: bookID)
                        fullscreenNote = nil
                    } label: {
                        Image(systemName: "trash")
                    }
                }
            }
        }
    }
}
