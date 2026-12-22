import SwiftUI
import UIKit

/// Детальний екран треку з можливістю прикріпити трек до таймера локальних сповіщень.
struct TrackDetailView: View {
    let track: SpotifyTrack
    @EnvironmentObject private var notificationViewModel: NotificationTimerViewModel
    @State private var isAttachedConfirmationShown = false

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
                .background(Color(uiColor: .secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Button {
                    notificationViewModel.attachRecommendedTrack(track)
                    isAttachedConfirmationShown = true
                } label: {
                    Label("Додати трек у нагадування таймера", systemImage: "bell.badge")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                if isAttachedConfirmationShown {
                    Text("Трек додано! Перейдіть на вкладку «Сповіщення», щоб запустити таймер.")
                        .font(.caption)
                        .foregroundColor(.blue)
                        .multilineTextAlignment(.center)
                }

                if let url = track.externalUrls?.openURL {
                    Link(destination: url) {
                        Label("Відкрити у Spotify", systemImage: "arrow.up.right.square")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(Color.green)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
            .padding()
        }
        .background(Color(uiColor: .systemGroupedBackground))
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
