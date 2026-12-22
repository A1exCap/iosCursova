import SwiftUI
import UIKit

/// Перевикористовуваний компонент для асинхронного завантаження обкладинок Spotify.
struct SpotifyArtworkView: View {
    let url: URL?
    let systemPlaceholder: String
    let size: CGFloat
    var cornerRadius: CGFloat = 8

    var body: some View {
        Group {
            if let url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .empty:
                        placeholderView(showSpinner: true)
                    case .failure:
                        placeholderView(showSpinner: false)
                    @unknown default:
                        placeholderView(showSpinner: false)
                    }
                }
            } else {
                placeholderView(showSpinner: false)
            }
        }
        .frame(width: size, height: size)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(Color(uiColor: .separator).opacity(0.35), lineWidth: 0.5)
        )
    }

    private func placeholderView(showSpinner: Bool) -> some View {
        ZStack {
            Color(uiColor: .tertiarySystemFill)

            if showSpinner {
                ProgressView()
            } else {
                Image(systemName: systemPlaceholder)
                    .font(.system(size: size * 0.35))
                    .foregroundColor(.secondary)
            }
        }
    }
}
