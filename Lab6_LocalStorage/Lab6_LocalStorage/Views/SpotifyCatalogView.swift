import SwiftUI
import UIKit

/// Екран пошуку музики зі Spotify Web API з автоматичним кешуванням у FileManager
/// та кнопкою миттєвого збереження треків у локальний JSON-файл.
struct SpotifyCatalogView: View {
    @EnvironmentObject private var appearanceStore: AppearanceSettingsStore
    @EnvironmentObject private var viewModel: SpotifySearchViewModel
    @EnvironmentObject private var savedTracksViewModel: SavedTracksViewModel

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

                HStack(spacing: 10) {
                    Label("Тривалість треків:", systemImage: "arrow.up.arrow.down")
                        .font(.caption.weight(.medium))
                        .foregroundColor(.secondary)

                    Spacer()

                    Picker("Сортування", selection: $viewModel.durationSortOrder) {
                        ForEach(TrackDurationSortOrder.allCases) { order in
                            Text(order.rawValue).tag(order)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 155)
                }
                .padding(.horizontal)
                .padding(.bottom, 8)

                if let banner = viewModel.cacheBannerText {
                    HStack(spacing: 8) {
                        Image(systemName: viewModel.isShowingOfflineCache ? "internaldrive" : "checkmark.icloud")
                            .foregroundColor(appearanceStore.accentColor.color)
                        Text(banner)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 6)
                }

                contentBody
            }
            .background(appearanceStore.backgroundTheme.backgroundColor.ignoresSafeArea())
            .navigationTitle("Spotify • ЛР6")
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
                        viewModel.loadFromLocalCache()
                    } label: {
                        Label("Кеш", systemImage: "tray.and.arrow.down")
                    }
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
                HStack(spacing: 12) {
                    Button("Повторити") {
                        Task { await viewModel.performSearch() }
                    }
                    .buttonStyle(.borderedProminent)

                    Button("Відкрити кеш") {
                        viewModel.loadFromLocalCache()
                    }
                    .buttonStyle(.bordered)
                }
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
                if !viewModel.sortedTracks.isEmpty {
                    Section("Треки (\(viewModel.durationSortOrder.rawValue))") {
                        ForEach(viewModel.sortedTracks) { track in
                            trackListRow(track)
                                .listRowBackground(appearanceStore.backgroundTheme.cardBackgroundColor)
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
                            .listRowBackground(appearanceStore.backgroundTheme.cardBackgroundColor)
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
                            .listRowBackground(appearanceStore.backgroundTheme.cardBackgroundColor)
                        }
                    }
                }

                if !viewModel.playlists.isEmpty {
                    Section("Плейлисти") {
                        ForEach(viewModel.playlists) { playlist in
                            playlistRow(playlist)
                                .listRowBackground(appearanceStore.backgroundTheme.cardBackgroundColor)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .refreshable {
                await viewModel.performSearch()
            }
        }
    }

    // MARK: - Рядки списку

    private func trackListRow(_ track: SpotifyTrack) -> some View {
        HStack(spacing: 10) {
            NavigationLink {
                TrackDetailView(track: track)
            } label: {
                trackRow(track)
            }

            Button {
                savedTracksViewModel.toggleFavorite(track)
            } label: {
                Image(systemName: savedTracksViewModel.isFavorite(track) ? "bookmark.fill" : "bookmark")
                    .foregroundColor(
                        savedTracksViewModel.isFavorite(track)
                            ? appearanceStore.accentColor.color
                            : .secondary
                    )
                    .padding(6)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel("Зберегти трек у локальний файл")
        }
    }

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
