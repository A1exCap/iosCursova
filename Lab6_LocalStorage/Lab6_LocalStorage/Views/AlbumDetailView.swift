import SwiftUI

/// Детальний екран альбому з динамічним підвантаженням трекліста та темою з UserDefaults.
struct AlbumDetailView: View {
    let album: SpotifyAlbum
    @ObservedObject var viewModel: SpotifySearchViewModel
    @EnvironmentObject private var appearanceStore: AppearanceSettingsStore

    @State private var tracks: [SpotifySimplifiedTrack] = []
    @State private var isLoadingTracks = true

    var body: some View {
        List {
            Section {
                VStack(spacing: 12) {
                    SpotifyArtworkView(
                        url: album.coverURL,
                        systemPlaceholder: "square.stack",
                        size: 180,
                        cornerRadius: 12
                    )
                    .shadow(color: .black.opacity(0.12), radius: 6, x: 0, y: 3)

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
            .listRowBackground(appearanceStore.backgroundTheme.cardBackgroundColor)

            Section("Список треків") {
                if isLoadingTracks {
                    HStack {
                        Spacer()
                        ProgressView("Завантаження треків...")
                        Spacer()
                    }
                    .listRowBackground(appearanceStore.backgroundTheme.cardBackgroundColor)
                } else if tracks.isEmpty {
                    Text("Список треків недоступний.")
                        .foregroundColor(.secondary)
                        .listRowBackground(appearanceStore.backgroundTheme.cardBackgroundColor)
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
                        .listRowBackground(appearanceStore.backgroundTheme.cardBackgroundColor)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(appearanceStore.backgroundTheme.backgroundColor.ignoresSafeArea())
        .navigationTitle("Альбом")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            isLoadingTracks = true
            tracks = await viewModel.loadAlbumTracks(albumID: album.id)
            isLoadingTracks = false
        }
    }
}
