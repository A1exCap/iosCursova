import SwiftUI
import UIKit

/// Головний екран каталогу музики Spotify (Лабораторна робота №5).
/// Реалізує View-шар у патерні MVVM: підписується на `SpotifySearchViewModel` через `@StateObject`.
struct ContentView: View {
    @StateObject private var viewModel = SpotifySearchViewModel()
    @State private var isSettingsPresented = false

    private var filterBinding: Binding<SpotifySearchFilter> {
        Binding(
            get: { viewModel.selectedFilter },
            set: { newValue in
                viewModel.selectedFilter = newValue
                Task { await viewModel.performSearch() }
            }
        )
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Категорія", selection: filterBinding) {
                    ForEach(SpotifySearchFilter.allCases) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 8)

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
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isSettingsPresented = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $isSettingsPresented) {
                SettingsView {
                    Task { await viewModel.refreshAfterSettingsChange() }
                }
            }
            .task {
                await viewModel.loadInitialIfNeeded()
            }
        }
    }

    // MARK: - Основний контент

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
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 38))
                    .foregroundColor(.secondary)
                Text("Не вдалося виконати запит")
                    .font(.headline)
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                Button("Повторити") {
                    Task { await viewModel.performSearch() }
                }
                .buttonStyle(.borderedProminent)
            }
            Spacer()
        } else if viewModel.isResultsEmpty {
            Spacer()
            VStack(spacing: 10) {
                Image(systemName: "music.note.list")
                    .font(.system(size: 38))
                    .foregroundColor(.secondary)
                Text("Нічого не знайдено")
                    .font(.headline)
                Text("Спробуйте інший запит, наприклад: Daft Punk, Weeknd або Океан Ельзи.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
            }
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
                size: 50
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
                            .background(Color(uiColor: .systemGray4))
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
                systemPlaceholder: "square.stack",
                size: 50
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
                    Text(releaseDate)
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
                size: 50,
                cornerRadius: 25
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
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 2)
    }

    private func playlistRow(_ playlist: SpotifyPlaylist) -> some View {
        HStack(spacing: 12) {
            SpotifyArtworkView(
                url: playlist.coverURL,
                systemPlaceholder: "music.note.list",
                size: 50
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
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
