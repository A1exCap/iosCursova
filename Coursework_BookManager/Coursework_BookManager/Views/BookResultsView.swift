import SwiftUI

/// Екран результатів пошуку книг із пагінацією (`startIndex` + `maxResults`) (Екран №2).
struct BookResultsView: View {
    @ObservedObject var viewModel: BookSearchViewModel
    @EnvironmentObject private var readingListViewModel: ReadingListViewModel
    @State private var isShowingSettings = false

    var body: some View {
        Group {
            if viewModel.isLoading {
                VStack(spacing: 12) {
                    ProgressView()
                    Text("Пошук книг...")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let errorMessage = viewModel.errorMessage, viewModel.books.isEmpty {
                errorStateView(message: errorMessage)
            } else if viewModel.books.isEmpty {
                emptyResultsView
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
                        Text("Знайдено результатів: \(viewModel.totalItems)")
                    }

                    if viewModel.hasMorePages || viewModel.isLoadingMore {
                        Section {
                            VStack(spacing: 8) {
                                if let paginationError = viewModel.errorMessage {
                                    Text(paginationError)
                                        .font(.caption)
                                        .foregroundColor(.red)
                                        .multilineTextAlignment(.center)
                                }

                                HStack {
                                    Spacer()
                                    if viewModel.isLoadingMore {
                                        ProgressView("Завантаження...")
                                    } else {
                                        Button("Завантажити ще") {
                                            Task { await viewModel.loadNextPageIfNeeded() }
                                        }
                                    }
                                    Spacer()
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle(viewModel.lastSubmittedQuery)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isShowingSettings) {
            SettingsSheetView()
        }
    }

    private var emptyResultsView: some View {
        VStack(spacing: 12) {
            Image(systemName: "book.closed")
                .font(.system(size: 40))
                .foregroundColor(.secondary)

            Text("Нічого не знайдено")
                .font(.headline)

            Text("За запитом «\(viewModel.lastSubmittedQuery)» книг не знайдено. Спробуйте іншу назву або автора.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorStateView(message: String) -> some View {
        VStack(spacing: 14) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 40))
                .foregroundColor(.secondary)

            Text("Не вдалося завантажити книги")
                .font(.headline)

            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            HStack(spacing: 12) {
                Button("Повторити") {
                    Task { await viewModel.searchBooks() }
                }
                .buttonStyle(.borderedProminent)

                Button("API Key") {
                    isShowingSettings = true
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
