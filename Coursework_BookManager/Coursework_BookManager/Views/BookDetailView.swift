import SwiftUI
import UIKit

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
            VStack(spacing: 18) {
                // Велика обкладинка книги
                BookCoverView(
                    localImage: nil,
                    remoteURL: book.coverURL,
                    title: book.title,
                    width: 175,
                    height: 255,
                    cornerRadius: 10
                )
                .shadow(color: Color.black.opacity(0.14), radius: 8, x: 0, y: 4)
                .padding(.top, 8)

                // Назва та автори
                VStack(spacing: 6) {
                    Text(book.title)
                        .font(.title3.bold())
                        .multilineTextAlignment(.center)

                    if let subtitle = book.volumeInfo.subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    Text(book.authorsFormatted)
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }

                // Короткі характеристики в одну лінію
                HStack(spacing: 0) {
                    infoColumn(title: "Рейтинг", value: book.ratingText)
                    Divider().frame(height: 32)
                    infoColumn(
                        title: "Сторінки",
                        value: book.volumeInfo.pageCount.map { "\($0)" } ?? "—"
                    )
                    Divider().frame(height: 32)
                    infoColumn(
                        title: "Рік",
                        value: book.volumeInfo.publishedDate.map { String($0.prefix(4)) } ?? "—"
                    )
                }
                .padding(.vertical, 10)
                .background(Color(uiColor: .secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                // Кнопки збереження та переходу до фото-нотаток
                VStack(spacing: 10) {
                    Button {
                        Task {
                            await readingListViewModel.toggleSave(book: book)
                        }
                    } label: {
                        HStack(spacing: 8) {
                            if isSaving {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                            }
                            Text(isSaved ? "Прибрати зі списку для читання" : "Додати до списку для читання")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(isSaved ? Color(uiColor: .systemGray) : Color.accentColor)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .disabled(isSaving)

                    if isSaved {
                        NavigationLink {
                            SavedBookDetailView(bookID: book.id)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "camera")
                                Text("Фото-нотатки до книги")
                                    .fontWeight(.medium)
                            }
                            .font(.subheadline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .background(Color(uiColor: .secondarySystemGroupedBackground))
                            .foregroundColor(.accentColor)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }

                // Повний опис (анотація)
                VStack(alignment: .leading, spacing: 10) {
                    Text("Опис")
                        .font(.headline)

                    Text(book.descriptionText)
                        .font(.body)
                        .foregroundColor(.primary)
                        .lineSpacing(3)

                    if let publisher = book.volumeInfo.publisher, !publisher.isEmpty {
                        Divider()
                        HStack {
                            Text("Видавництво")
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(publisher)
                        }
                        .font(.subheadline)
                    }

                    if let categories = book.volumeInfo.categories, !categories.isEmpty {
                        HStack(alignment: .top) {
                            Text("Категорії")
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(categories.joined(separator: ", "))
                                .multilineTextAlignment(.trailing)
                        }
                        .font(.subheadline)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color(uiColor: .secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding()
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("Про книгу")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func infoColumn(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
