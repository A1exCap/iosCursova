import SwiftUI
import UIKit

/// Детальний екран треку з кнопкою локального збереження у файл через FileManager.
struct TrackDetailView: View {
    let track: SpotifyTrack

    @EnvironmentObject private var appearanceStore: AppearanceSettingsStore
    @EnvironmentObject private var savedTracksViewModel: SavedTracksViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                SpotifyArtworkView(
                    url: track.coverURL,
                    systemPlaceholder: "music.note",
                    size: 200,
                    cornerRadius: 14
                )
                .shadow(color: .black.opacity(0.14), radius: 8, x: 0, y: 4)

                VStack(spacing: 6) {
                    Text(track.name)
                        .font(.title3.bold())
                        .multilineTextAlignment(.center)

                    Text(track.artistsDisplay)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                VStack(spacing: 12) {
                    infoRow(title: "Альбом", value: track.album?.name ?? "Невідомо")
                    infoRow(title: "Тривалість", value: track.formattedDuration)
                    if let releaseDate = track.album?.releaseDate {
                        infoRow(title: "Дата релізу", value: releaseDate)
                    }
                    if let popularity = track.popularity {
                        infoRow(title: "Популярність", value: "\(popularity) / 100")
                    }
                    infoRow(title: "Explicit (18+)", value: (track.explicit ?? false) ? "Так" : "Ні")
                }
                .padding(16)
                .background(appearanceStore.backgroundTheme.cardBackgroundColor)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Button {
                    savedTracksViewModel.toggleFavorite(track)
                } label: {
                    let saved = savedTracksViewModel.isFavorite(track)
                    Label(
                        saved ? "Видалити з обраного (FileManager)" : "Зберегти трек у файл (FileManager)",
                        systemImage: saved ? "bookmark.slash.fill" : "bookmark.fill"
                    )
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(appearanceStore.accentColor.color)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                if let url = track.externalUrls?.openURL {
                    Link(destination: url) {
                        Label("Відкрити у Spotify", systemImage: "arrow.up.right.square")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(appearanceStore.backgroundTheme.cardBackgroundColor)
                            .foregroundColor(appearanceStore.accentColor.color)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(appearanceStore.accentColor.color.opacity(0.4), lineWidth: 1)
                            )
                    }
                }
            }
            .padding()
        }
        .background(appearanceStore.backgroundTheme.backgroundColor.ignoresSafeArea())
        .navigationTitle("Про трек")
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
