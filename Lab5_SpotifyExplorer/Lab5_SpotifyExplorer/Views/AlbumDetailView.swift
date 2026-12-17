import SwiftUI

/// Детальний екран альбому з динамічним підвантаженням трекліста з `/v1/albums/{id}/tracks`
struct AlbumDetailView: View {
    let album: SpotifyAlbum
    @ObservedObject var viewModel: SpotifySearchViewModel

    @State private var tracks: [SpotifySimplifiedTrack] = []
    @State private var isLoadingTracks = true

    var body: some View {
        List {
            Section {
                VStack(spacing: 12) {
                    SpotifyArtworkView(
                        url: album.coverURL,
                        systemPlaceholder: "square.stack.fill",
                        size: 190,
                        cornerRadius: 16,
                        accentColor: .indigo
                    )
                    .shadow(radius: 10)

                    Text(album.name)
                        .font(.title3.bold())
                        .multilineTextAlignment(.center)

                    Text(album.artistsDisplay)
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    HStack(spacing: 16) {
                        if let releaseDate = album.releaseDate {
                            Label(releaseDate, systemImage: "calendar")
                        }
                        if let total = album.totalTracks {
                            Label("\(total) треків", systemImage: "music.note")
                        }
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }

            Section("Список треків") {
                if isLoadingTracks {
                    HStack {
                        Spacer()
                        ProgressView("Завантаження треків...")
                        Spacer()
                    }
                } else if tracks.isEmpty {
                    Text("Список треків недоступний.")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(tracks) { track in
                        HStack {
                            Text("\(track.trackNumber ?? 0).")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .frame(width: 24, alignment: .leading)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(track.name)
                                    .font(.body)
                                if let artists = track.artists, !artists.isEmpty {
                                    Text(artists.map(\.name).joined(separator: ", "))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }

                            Spacer()

                            Text(track.formattedDuration)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("Альбом")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            isLoadingTracks = true
            tracks = await viewModel.loadAlbumTracks(albumID: album.id)
            isLoadingTracks = false
        }
    }
}
