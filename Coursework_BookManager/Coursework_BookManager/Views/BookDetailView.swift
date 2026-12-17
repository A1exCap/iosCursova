import SwiftUI

/// Детальний екран книги (Екран №3 за вимогами завдання):
/// містить велику обкладинку, повний опис, рейтинг, метадані та кнопку додавання в «Список для читання».
struct BookDetailView: View {
    let book: BookVolume
    @EnvironmentObject private var readingListViewModel: ReadingListViewModel

    private var isSaved: Bool {
        readingListViewModel.isSaved(bookID: book.id)
    }

    private var isSaving: Bool {
        readingListViewModel.isSavingBookID == book.id
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Велика обкладинка книги
                BookCoverView(
                    localImage: nil,
                    remoteURL: book.coverURL,
                    title: book.title,
                    width: 190,
                    height: 275,
                    cornerRadius: 14
                )
                .shadow(color: Color.black.opacity(0.22), radius: 14, x: 0, y: 8)
                .padding(.top, 8)

                // Назва та автори
                VStack(spacing: 6) {
                    Text(book.title)
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)

                    if let subtitle = book.volumeInfo.subtitle {
                        Text(subtitle)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    Text(book.authorsFormatted)
                        .font(.headline)
                        .foregroundColor(.accentColor)
                        .multilineTextAlignment(.center)
                }

                // Кнопка збереження у локальний «Список для читання»
                Button {
                    Task {
                        await readingListViewModel.toggleSave(book: book)
                    }
                } label: {
                    HStack {
                        if isSaving {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                        }
                        Text(isSaved ? "У списку для читання (Натисніть, щоб прибрати)" : "Додати до списку для читання")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(isSaved ? Color.green : Color.accentColor)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .disabled(isSaving)

                if isSaved {
                    NavigationLink {
                        SavedBookDetailView(bookID: book.id)
                    } label: {
                        Label("Відкрити в «Списку для читання» (Фото-нотатки)", systemImage: "camera.fill")
                            .font(.subheadline.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.orange.opacity(0.14))
                            .foregroundColor(.orange)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }

                // Ключові характеристики (рейтинг, рік, сторінки, видавець)
                HStack(spacing: 12) {
                    metricBox(title: "Рейтинг", value: book.ratingText, icon: "star.fill", color: .orange)
                    metricBox(
                        title: "Сторінки",
                        value: book.volumeInfo.pageCount.map { "\($0)" } ?? "—",
                        icon: "book.pages",
                        color: .blue
                    )
                    metricBox(
                        title: "Рік",
                        value: book.volumeInfo.publishedDate?.prefix(4).description ?? "—",
                        icon: "calendar",
                        color: .purple
                    )
                }

                // Повний опис (анотація)
                VStack(alignment: .leading, spacing: 10) {
                    Text("Анотація")
                        .font(.headline)

                    Text(book.descriptionText)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .lineSpacing(4)

                    if let publisher = book.volumeInfo.publisher {
                        Divider()
                        HStack {
                            Text("Видавництво")
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(publisher)
                                .fontWeight(.medium)
                        }
                        .font(.subheadline)
                    }

                    if let categories = book.volumeInfo.categories, !categories.isEmpty {
                        HStack(alignment: .top) {
                            Text("Категорії")
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(categories.joined(separator: ", "))
                                .fontWeight(.medium)
                                .multilineTextAlignment(.trailing)
                        }
                        .font(.subheadline)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Деталі книги")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func metricBox(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundColor(color)
            Text(value)
                .font(.caption.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
