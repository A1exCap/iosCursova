import SwiftUI

/// Детальний екран треку
struct TrackDetailView: View {
    let track: SpotifyTrack

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                SpotifyArtworkView(
                    url: track.coverURL,
                    systemPlaceholder: "music.note",
                    size: 220,
                    cornerRadius: 18,
                    accentColor: .green
                )
                .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 6)

                VStack(spacing: 6) {
                    Text(track.name)
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)

                    Text(track.artistsDisplay)
                        .font(.headline)
                        .foregroundColor(.secondary)
                }

                VStack(spacing: 12) {
                    infoRow(title: "Альбом", value: track.album?.name ?? "Невідомо")
                    infoRow(title: "Тривалість", value: track.formattedDuration)
                    if let releaseDate = track.album?.releaseDate {
                        infoRow(title: "Дата релізу", value: releaseDate)
                    }
                    if let popularity = track.popularity {
                        infoRow(title: "Популярність у Spotify", value: "\(popularity) / 100")
                    }
                    infoRow(title: "Explicit (18+)", value: (track.explicit ?? false) ? "Так" : "Ні")
                }
                .padding()
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))

                if let url = track.externalUrls?.openURL {
                    Link(destination: url) {
                        Label("Відкрити у Spotify", systemImage: "arrow.up.right.square.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Деталі треку")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
    }
}
