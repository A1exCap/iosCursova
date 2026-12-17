import SwiftUI

/// Рядок книги в списку результатів пошуку
struct BookRowView: View {
    let book: BookVolume
    let isSaved: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            BookCoverView(
                localImage: nil,
                remoteURL: book.volumeInfo.imageLinks?.smallSecureURL ?? book.coverURL,
                title: book.title,
                width: 58,
                height: 86,
                cornerRadius: 6
            )

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .top) {
                    Text(book.title)
                        .font(.headline)
                        .lineLimit(2)

                    Spacer()

                    if isSaved {
                        Image(systemName: "bookmark.fill")
                            .foregroundColor(.accentColor)
                            .font(.caption)
                    }
                }

                Text(book.authorsFormatted)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)

                HStack(spacing: 8) {
                    Text(book.ratingText)
                        .font(.caption)
                        .foregroundColor(book.volumeInfo.averageRating != nil ? .primary : .secondary)

                    if let publishedDate = book.volumeInfo.publishedDate, !publishedDate.isEmpty {
                        Text("• \(publishedDate.prefix(4))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                if let snippet = book.volumeInfo.description, !snippet.isEmpty {
                    Text(book.descriptionText)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }
        }
        .padding(.vertical, 3)
    }
}
