import SwiftUI
import UIKit

/// Компонент відображення обкладинки книги: підтримує як локальний `UIImage` (для офлайн-доступу),
/// так і асинхронне завантаження за URL (`AsyncImage`), а також просту стандартну заглушку.
struct BookCoverView: View {
    let localImage: UIImage?
    let remoteURL: URL?
    let title: String
    let width: CGFloat
    let height: CGFloat
    var cornerRadius: CGFloat = 8

    var body: some View {
        Group {
            if let localImage {
                Image(uiImage: localImage)
                    .resizable()
                    .scaledToFill()
            } else if let remoteURL {
                AsyncImage(url: remoteURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .empty:
                        placeholderView(isLoading: true)
                    case .failure:
                        placeholderView(isLoading: false)
                    @unknown default:
                        placeholderView(isLoading: false)
                    }
                }
            } else {
                placeholderView(isLoading: false)
            }
        }
        .frame(width: width, height: height)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(Color(uiColor: .separator).opacity(0.4), lineWidth: 0.5)
        )
    }

    private func placeholderView(isLoading: Bool) -> some View {
        ZStack {
            Color(uiColor: .tertiarySystemFill)

            VStack(spacing: 6) {
                if isLoading {
                    ProgressView()
                } else {
                    Image(systemName: "book.closed")
                        .font(.system(size: max(18, width * 0.25)))
                        .foregroundColor(.secondary)

                    if width >= 100 {
                        Text(title)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .lineLimit(3)
                            .padding(.horizontal, 8)
                    }
                }
            }
        }
    }
}
