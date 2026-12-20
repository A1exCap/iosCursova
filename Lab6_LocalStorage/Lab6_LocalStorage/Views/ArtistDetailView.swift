import SwiftUI

/// Детальний екран виконавця з підвантаженням релізів та темою з UserDefaults.
struct ArtistDetailView: View {
    let artist: SpotifyArtist
    @ObservedObject var viewModel: SpotifySearchViewModel
    @EnvironmentObject private var appearanceStore: AppearanceSettingsStore

    @State private var albums: [SpotifyAlbum] = []
    @State private var isLoadingAlbums = true

    var body: some View {
        List {
            Section {
                VStack(spacing: 12) {
                    SpotifyArtworkView(
                        url: artist.coverURL,
                        systemPlaceholder: "music.mic",
                        size: 150,
                        cornerRadius: 75
                    )
                    .shadow(color: .black.opacity(0.12), radius: 6, x: 0, y: 3)

                    Text(artist.name)
                        .font(.title2.bold())

                    Text(artist.genresDisplay)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)

                    HStack(spacing: 18) {
                        if let followers = artist.followers?.total {
                            Label("\(followers.formatted()) підписників", systemImage: "person.2")
                        }
                        if let popularity = artist.popularity {
                            Label("Рейтинг: \(popularity)/100", systemImage: "chart.bar")
                        }
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
            .listRowBackground(appearanceStore.backgroundTheme.cardBackgroundColor)

            Section("Альбоми та сингли") {
                if isLoadingAlbums {
                    HStack {
                        Spacer()
                        ProgressView("Завантаження дискографії...")
                        Spacer()
                    }
                    .listRowBackground(appearanceStore.backgroundTheme.cardBackgroundColor)
                } else if albums.isEmpty {
                    Text("Релізів не знайдено.")
                        .foregroundColor(.secondary)
                        .listRowBackground(appearanceStore.backgroundTheme.cardBackgroundColor)
                } else {
                    ForEach(albums) { album in
                        NavigationLink {
                            AlbumDetailView(album: album, viewModel: viewModel)
                        } label: {
                            HStack(spacing: 12) {
                                SpotifyArtworkView(
                                    url: album.coverURL,
                                    systemPlaceholder: "square.stack",
                                    size: 46
                                )
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(album.name)
                                        .font(.headline)
                                    Text(album.releaseDate ?? "Невідома дата")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .listRowBackground(appearanceStore.backgroundTheme.cardBackgroundColor)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(appearanceStore.backgroundTheme.backgroundColor.ignoresSafeArea())
        .navigationTitle("Виконавець")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            isLoadingAlbums = true
            albums = await viewModel.loadArtistAlbums(artistID: artist.id)
            isLoadingAlbums = false
        }
    }
}
