import SwiftUI

/// Екран результатів пошуку книг із пагінацією (`startIndex` + `maxResults`) (Екран №2).
struct BookResultsView: View {
    @ObservedObject var viewModel: BookSearchViewModel
    @EnvironmentObject private var readingListViewModel: ReadingListViewModel

    var body: some View {
        Group {
            if viewModel.isLoading {
                VStack(spacing: 14) {
                    ProgressView()
                        .scaleEffect(1.2)
                    Text("Шукаємо книги за запитом «\(viewModel.lastSubmittedQuery)»...")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let errorMessage = viewModel.errorMessage, viewModel.books.isEmpty {
                errorStateView(message: errorMessage)
            } else if viewModel.books.isEmpty {
                ContentUnavailableView(
                    "Книг не знайдено",
                    systemImage: "book.closed",
                    description: Text("За запитом «\(viewModel.lastSubmittedQuery)» немає збігів. Спробуйте змінити ключові слова.")
                )
            } else {
                List {
                    Section {
                        ForEach(viewModel.books) { book in
                            NavigationLink {
                                BookDetailView(book: book)
                            } label: {
                                BookRowView(
                                    book: book,
                                    isSaved: readingListViewModel.isSaved(bookID: book.id)
                                )
                            }
                            .onAppear {
                                Task {
                                    await viewModel.loadNextPageIfNeeded(currentItem: book)
                                }
                            }
                        }
                    } header: {
                        Text("Знайдено приблизно \(viewModel.totalItems) результатів")
                    }

                    // Нижня секція пагінації
                    if viewModel.hasMorePages || viewModel.isLoadingMore {
                        Section {
                            HStack {
                                Spacer()
                                if viewModel.isLoadingMore {
                                    ProgressView("Завантаження наступної сторінки...")
                                } else {
                                    Button("Завантажити ще") {
                                        Task { await viewModel.loadNextPageIfNeeded() }
                                    }
                                    .font(.subheadline.bold())
                                }
                                Spacer()
                            }
                            .padding(.vertical, 6)
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("Результати: \(viewModel.lastSubmittedQuery)")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func errorStateView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 46))
                .foregroundColor(.orange)

            Text("Помилка отримання даних")
                .font(.title3.bold())

            Text(message)
                .font(.footnote)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            HStack(spacing: 12) {
                Button("Повторити") {
                    Task { await viewModel.searchBooks() }
                }
                .buttonStyle(.borderedProminent)

                if viewModel.isRateLimitedError || !viewModel.isDemoMode {
                    Button("Demo-дані") {
                        Task { await viewModel.switchToDemoModeAndRetry() }
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
