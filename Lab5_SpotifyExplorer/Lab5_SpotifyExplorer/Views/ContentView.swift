import SwiftUI

/// Головний екран каталогу музики Spotify (Лабораторна робота №5).
/// Реалізує View-шар у патерні MVVM: підписується на `SpotifySearchViewModel` через `@StateObject`.
struct ContentView: View {
    @StateObject private var viewModel = SpotifySearchViewModel()
    @State private var isSettingsPresented = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Банер поточного режиму (Live Spotify API або Demo JSON)
                modeBanner

                // Перемикач категорій (Усі / Треки / Альбоми / Виконавці / Плейлисти)
                Picker("Категорія", selection: $viewModel.selectedFilter) {
                    ForEach(SpotifySearchFilter.allCases) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 8)
                .onChange(of: viewModel.selectedFilter) { _, _ in
                    Task { await viewModel.performSearch() }
                }

                // Основний контент
                contentBody
            }
            .navigationTitle("Spotify Explorer")
            .searchable(
                text: $viewModel.searchQuery,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Пошук треків, альбомів, артистів..."
            )
            .onSubmit(of: .search) {
                Task { await viewModel.performSearch() }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isSettingsPresented = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $isSettingsPresented) {
                SettingsView {
                    Task { await viewModel.refreshModeAfterSettingsChange() }
                }
            }
            .task {
                await viewModel.loadInitialIfNeeded()
            }
        }
    }

    // MARK: - Допоміжні View-блоки

    private var modeBanner: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(viewModel.isDemoMode ? Color.orange : Color.green)
                .frame(width: 8, height: 8)

            Text(
                viewModel.isDemoMode
                ? "Demo-режим (тестові Spotify JSON дані)"
                : "Підключено до Live Spotify Web API"
            )
            .font(.caption)
            .foregroundColor(.secondary)

            Spacer()

            Button("Ключі API") {
                isSettingsPresented = true
            }
            .font(.caption.bold())
        }
        .padding(.horizontal)
        .padding(.vertical, 6)
        .background(Color(.secondarySystemBackground))
    }

    @ViewBuilder
    private var contentBody: some View {
        if viewModel.isLoading {
            Spacer()
            ProgressView("Завантаження даних зі Spotify...")
                .padding()
            Spacer()
        } else if let errorMessage = viewModel.errorMessage {
            Spacer()
            VStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.largeTitle)
                    .foregroundColor(.orange)
                Text("Не вдалося виконати запит")
                    .font(.headline)
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                Button("Повторити") {
                    Task { await viewModel.performSearch() }
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
            }
            Spacer()
        } else if viewModel.isResultsEmpty {
            Spacer()
            ContentUnavailableView(
                "Нічого не знайдено",
                systemImage: "music.note.list",
                description: Text("Спробуйте інший запит, наприклад: Daft Punk, Weeknd або Океан Ельзи.")
            )
            Spacer()
        } else {
            List {
                if !viewModel.tracks.isEmpty {
                    Section("Треки") {
                        ForEach(viewModel.tracks) { track in
                            NavigationLink {
                                TrackDetailView(track: track)
                            } label: {
                                trackRow(track)
                            }
                        }
                    }
                }

                if !viewModel.albums.isEmpty {
                    Section("Альбоми") {
                        ForEach(viewModel.albums) { album in
                            NavigationLink {
                                AlbumDetailView(album: album, viewModel: viewModel)
                            } label: {
                                albumRow(album)
                            }
                        }
                    }
                }

                if !viewModel.artists.isEmpty {
                    Section("Виконавці") {
                        ForEach(viewModel.artists) { artist in
                            NavigationLink {
                                ArtistDetailView(artist: artist, viewModel: viewModel)
                            } label: {
                                artistRow(artist)
                            }
                        }
                    }
                }

                if !viewModel.playlists.isEmpty {
                    Section("Плейлисти") {
                        ForEach(viewModel.playlists) { playlist in
                            playlistRow(playlist)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .refreshable {
                await viewModel.performSearch()
            }
        }
    }

    // MARK: - Рядки списку

    private func trackRow(_ track: SpotifyTrack) -> some View {
        HStack(spacing: 12) {
            SpotifyArtworkView(
                url: track.coverURL,
                systemPlaceholder: "music.note",
                size: 52,
                accentColor: .green
            )

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(track.name)
                        .font(.headline)
                        .lineLimit(1)
                    if track.explicit == true {
                        Text("E")
                            .font(.caption2.bold())
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .background(Color(.systemGray4))
                            .clipShape(RoundedRectangle(cornerRadius: 3))
                    }
                }
                Text(track.artistsDisplay)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Text(track.formattedDuration)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 2)
    }

    private func albumRow(_ album: SpotifyAlbum) -> some View {
        HStack(spacing: 12) {
            SpotifyArtworkView(
                url: album.coverURL,
                systemPlaceholder: "square.stack.fill",
                size: 52,
                accentColor: .indigo
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(album.name)
                    .font(.headline)
                    .lineLimit(1)
                Text(album.artistsDisplay)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                if let releaseDate = album.releaseDate {
                    Text("Реліз: \(releaseDate)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }

    private func artistRow(_ artist: SpotifyArtist) -> some View {
        HStack(spacing: 12) {
            SpotifyArtworkView(
                url: artist.coverURL,
                systemPlaceholder: "music.mic",
                size: 52,
                cornerRadius: 26,
                accentColor: .purple
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(artist.name)
                    .font(.headline)
                Text(artist.genresDisplay)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            if let popularity = artist.popularity {
                Text("\(popularity)%")
                    .font(.caption.bold())
                    .foregroundColor(.green)
            }
        }
        .padding(.vertical, 2)
    }

    private func playlistRow(_ playlist: SpotifyPlaylist) -> some View {
        HStack(spacing: 12) {
            SpotifyArtworkView(
                url: playlist.coverURL,
                systemPlaceholder: "music.note.list",
                size: 52,
                accentColor: .teal
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(playlist.name)
                    .font(.headline)
                    .lineLimit(1)
                Text("Автор: \(playlist.ownerDisplay)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                if let total = playlist.tracks?.total {
                    Text("\(total) треків")
                        .font(.caption2)
                        .foregroundColor(.teal)
                }
            }
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    ContentView()
}
