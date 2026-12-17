import SwiftUI

/// Ідентифікована обгортка для передачі фотографії у модальне вікно
private struct CapturedPhotoItem: Identifiable {
    let id = UUID()
    let image: UIImage
}

/// Ідентифікована обгортка для джерела камери / фотогалереї (запобігає race-condition у `.sheet`)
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
                    VStack(alignment: .leading, spacing: 20) {
                        // Верхня картка книги з локальною обкладинкою
                        HStack(alignment: .top, spacing: 16) {
                            BookCoverView(
                                localImage: readingListViewModel.loadLocalCover(for: book),
                                remoteURL: book.remoteCoverURLString.flatMap(URL.init(string:)),
                                title: book.title,
                                width: 110,
                                height: 160,
                                cornerRadius: 12
                            )
                            .shadow(radius: 6)

                            VStack(alignment: .leading, spacing: 6) {
                                Text(book.title)
                                    .font(.title3.bold())

                                Text(book.authorsText)
                                    .font(.subheadline)
                                    .foregroundColor(.accentColor)

                                Text(book.ratingDisplay)
                                    .font(.caption.bold())
                                    .foregroundColor(.orange)

                                if let pages = book.pageCount {
                                    Text("\(pages) стор.")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }

                                Text("Збережено: \(book.addedAt.formatted(date: .abbreviated, time: .omitted))")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16))

                        // Блок фото-нотаток із камери (Системний ресурс)
                        photoNotesSection(for: book)

                        // Опис книги
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Анотація")
                                .font(.headline)
                            Text(book.descriptionText)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding()
                }
                .background(Color(.systemGroupedBackground))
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

                    if !isCameraAvailable {
                        Button("Створити тестову фото-нотатку (Simulator)") {
                            let sampleImage = SampleBookNoteGenerator.createSampleNoteImage(bookTitle: book.title)
                            noteCaptionInput = ""
                            pendingCapturedPhoto = CapturedPhotoItem(image: sampleImage)
                        }
                    }

                    Button("Скасувати", role: .cancel) {}
                } message: {
                    Text(
                        isCameraAvailable
                        ? "Сфотографуйте сторінку або цитату з книги."
                        : "Камера недоступна в iOS Simulator: ви можете обрати зображення з галереї або згенерувати тестову фото-нотатку."
                    )
                }
                .sheet(item: $activePickerSource) { pickerItem in
                    CameraPickerView(sourceType: pickerItem.sourceType) { capturedImage in
                        noteCaptionInput = ""
                        pendingCapturedPhoto = CapturedPhotoItem(image: capturedImage)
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
                ContentUnavailableView(
                    "Книгу видалено",
                    systemImage: "trash",
                    description: Text("Ця книга більше не входить до вашого списку для читання.")
                )
            }
        }
    }

    // MARK: - Секція фото-нотаток

    private func photoNotesSection(for book: SavedBook) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Фото-нотатки", systemImage: "camera.viewfinder")
                    .font(.headline)
                Spacer()
                Button {
                    isSourceDialogPresented = true
                } label: {
                    Label("Зробити фото", systemImage: "plus.circle.fill")
                        .font(.subheadline.bold())
                }
            }

            if book.photoNotes.isEmpty {
                Text("Поки що немає фото-нотаток. Натисніть «Зробити фото», щоб сфотографувати цитату чи сторінку камерою та прив'язати її до цієї книги.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .padding(.vertical, 6)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 12)], spacing: 12) {
                    ForEach(book.photoNotes) { note in
                        VStack(alignment: .leading, spacing: 6) {
                            if let uiImage = readingListViewModel.loadPhotoNoteImage(fileName: note.imageFileName) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(height: 120)
                                    .frame(maxWidth: .infinity)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .onTapGesture {
                                        fullscreenNote = note
                                    }
                            }

                            Text(note.caption)
                                .font(.caption)
                                .fontWeight(.medium)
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
                        .background(Color(.systemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Модальне вікно введення підпису до зробленого фото

    private func noteCaptionSheet(for captured: CapturedPhotoItem, bookID: String) -> some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(uiImage: captured.image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 280)
                    .clipShape(RoundedRectangle(cornerRadius: 14))

                TextField("Коментар або номер сторінки (необов'язково)", text: $noteCaptionInput)
                    .padding(12)
                    .background(Color(.secondarySystemBackground))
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
            VStack(spacing: 16) {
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
            .background(Color(.systemBackground))
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Закрити") {
                        fullscreenNote = nil
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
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
