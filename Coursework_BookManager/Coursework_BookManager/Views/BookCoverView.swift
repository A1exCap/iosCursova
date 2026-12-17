import SwiftUI

/// Компонент відображення обкладинки книги: підтримує як локальний `UIImage` (для офлайн-доступу),
/// так і асинхронне завантаження за URL (`AsyncImage`), а також стильну заглушку за замовчуванням.
struct BookCoverView: View {
    let localImage: UIImage?
    let remoteURL: URL?
    let title: String
    let width: CGFloat
    let height: CGFloat
    var cornerRadius: CGFloat = 10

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
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(Color(.systemGray4), lineWidth: 0.5)
        )
    }

    private func placeholderView(isLoading: Bool) -> some View {
        ZStack {
            LinearGradient(
                colors: [Color.indigo.opacity(0.85), Color.blue.opacity(0.7)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: 6) {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: "book.closed.fill")
                        .font(.system(size: max(18, width * 0.28)))
                        .foregroundColor(.white.opacity(0.9))

                    if width >= 100 {
                        Text(title)
                            .font(.caption2.bold())
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .lineLimit(3)
                            .padding(.horizontal, 8)
                    }
                }
            }
        }
    }
}
