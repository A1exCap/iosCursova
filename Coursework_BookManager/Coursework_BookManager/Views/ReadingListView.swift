import SwiftUI

/// Екран локально збереженого «Списку для читання».
/// Працює повністю офлайн: відображає локальні обкладинки, назви, авторів та кількість фото-нотаток.
struct ReadingListView: View {
    @EnvironmentObject private var readingListViewModel: ReadingListViewModel

    var body: some View {
        NavigationStack {
            Group {
                if readingListViewModel.savedBooks.isEmpty {
                    ContentUnavailableView(
                        "Список для читання порожній",
                        systemImage: "books.vertical",
                        description: Text("Знайдіть цікаву книгу на вкладці «Пошук» та збережіть її, щоб мати офлайн-доступ і прикріплювати фото-нотатки.")
                    )
                } else {
                    List {
                        ForEach(readingListViewModel.savedBooks) { savedBook in
                            NavigationLink {
                                SavedBookDetailView(bookID: savedBook.id)
                            } label: {
                                HStack(spacing: 12) {
                                    BookCoverView(
                                        localImage: readingListViewModel.loadLocalCover(for: savedBook),
                                        remoteURL: savedBook.remoteCoverURLString.flatMap(URL.init(string:)),
                                        title: savedBook.title,
                                        width: 56,
                                        height: 82,
                                        cornerRadius: 8
                                    )

                                    VStack(alignment: .leading, spacing: 5) {
                                        Text(savedBook.title)
                                            .font(.headline)
                                            .lineLimit(2)

                                        Text(savedBook.authorsText)
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                            .lineLimit(1)

                                        HStack(spacing: 12) {
                                            Text(savedBook.ratingDisplay)
                                                .font(.caption.bold())
                                                .foregroundColor(.orange)

                                            Label("\(savedBook.photoNotes.count) фото", systemImage: "camera.fill")
                                                .font(.caption)
                                                .foregroundColor(.blue)
                                        }
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .onDelete { offsets in
                            readingListViewModel.removeBooks(at: offsets)
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Список для читання")
            .toolbar {
                if !readingListViewModel.savedBooks.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        EditButton()
                    }
                }
            }
        }
    }
}

#Preview {
    ReadingListView()
        .environmentObject(ReadingListViewModel())
}
