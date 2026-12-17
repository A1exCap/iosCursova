import SwiftUI

/// Перевикористовуваний компонент для асинхронного завантаження обкладинок Spotify.
/// Якщо URL відсутній (наприклад, у Demo-режимі) або зображення не завантажилось, показує стильну заглушку.
struct SpotifyArtworkView: View {
    let url: URL?
    let systemPlaceholder: String
    let size: CGFloat
    var cornerRadius: CGFloat = 10
    var accentColor: Color = .green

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
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }

    private func placeholderView(showSpinner: Bool) -> some View {
        ZStack {
            LinearGradient(
                colors: [accentColor.opacity(0.75), Color.black.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            if showSpinner {
                ProgressView()
                    .tint(.white)
            } else {
                Image(systemName: systemPlaceholder)
                    .font(.system(size: size * 0.38))
                    .foregroundColor(.white.opacity(0.9))
            }
        }
    }
}
