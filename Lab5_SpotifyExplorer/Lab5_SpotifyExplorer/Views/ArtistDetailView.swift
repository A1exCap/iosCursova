import SwiftUI

/// Детальний екран виконавця з підвантаженням його релізів через `/v1/artists/{id}/albums`
struct ArtistDetailView: View {
    let artist: SpotifyArtist
    @ObservedObject var viewModel: SpotifySearchViewModel

    @State private var albums: [SpotifyAlbum] = []
    @State private var isLoadingAlbums = true

    var body: some View {
        List {
            Section {
                VStack(spacing: 12) {
                    SpotifyArtworkView(
                        url: artist.coverURL,
                        systemPlaceholder: "music.mic",
                        size: 160,
                        cornerRadius: 80,
                        accentColor: .purple
                    )
                    .shadow(radius: 8)

                    Text(artist.name)
                        .font(.title2.bold())

                    Text(artist.genresDisplay)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)

                    HStack(spacing: 20) {
                        if let followers = artist.followers?.total {
                            Label("\(followers.formatted()) підписників", systemImage: "person.2.fill")
                        }
                        if let popularity = artist.popularity {
                            Label("Рейтинг: \(popularity)/100", systemImage: "chart.bar.fill")
                        }
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }

            Section("Альбоми та сингли") {
                if isLoadingAlbums {
                    HStack {
                        Spacer()
                        ProgressView("Завантаження дискографії...")
                        Spacer()
                    }
                } else if albums.isEmpty {
                    Text("Релізів не знайдено.")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(albums) { album in
                        NavigationLink {
                            AlbumDetailView(album: album, viewModel: viewModel)
                        } label: {
                            HStack(spacing: 12) {
                                SpotifyArtworkView(
                                    url: album.coverURL,
                                    systemPlaceholder: "square.stack.fill",
                                    size: 46,
                                    accentColor: .indigo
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
                    }
                }
            }
        }
        .navigationTitle("Виконавець")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            isLoadingAlbums = true
            albums = await viewModel.loadArtistAlbums(artistID: artist.id)
            isLoadingAlbums = false
        }
    }
}
