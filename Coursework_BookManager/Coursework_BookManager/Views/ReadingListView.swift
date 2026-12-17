import SwiftUI

/// Екран локально збереженого «Списку для читання».
/// Працює повністю офлайн: відображає локальні обкладинки, назви, авторів та кількість фото-нотаток.
struct ReadingListView: View {
    @EnvironmentObject private var readingListViewModel: ReadingListViewModel

    var body: some View {
        NavigationStack {
            Group {
                if readingListViewModel.savedBooks.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "books.vertical")
                            .font(.system(size: 42))
                            .foregroundColor(.secondary)

                        Text("Список для читання порожній")
                            .font(.headline)

                        Text("Збережіть книгу з вкладки «Пошук», щоб переглядати її офлайн та додавати фото-нотатки.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 28)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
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
                                        width: 54,
                                        height: 80,
                                        cornerRadius: 6
                                    )

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(savedBook.title)
                                            .font(.headline)
                                            .lineLimit(2)

                                        Text(savedBook.authorsText)
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                            .lineLimit(1)

                                        HStack(spacing: 12) {
                                            Text(savedBook.ratingDisplay)
                                                .font(.caption)
                                                .foregroundColor(.secondary)

                                            if !savedBook.photoNotes.isEmpty {
                                                Label("\(savedBook.photoNotes.count) фото", systemImage: "camera")
                                                    .font(.caption)
                                                    .foregroundColor(.accentColor)
                                            }
                                        }
                                    }
                                }
                                .padding(.vertical, 3)
                            }
                        }
                        .onDelete { offsets in
                            readingListViewModel.removeBooks(at: offsets)
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Для читання")
            .toolbar {
                if !readingListViewModel.savedBooks.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        EditButton()
                    }
                }
            }
        }
    }
}

struct ReadingListView_Previews: PreviewProvider {
    static var previews: some View {
        ReadingListView()
            .environmentObject(ReadingListViewModel())
    }
}
