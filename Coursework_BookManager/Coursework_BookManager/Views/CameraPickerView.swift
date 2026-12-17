import SwiftUI
import UIKit

/// SwiftUI-обгортка над UIKit-контролером `UIImagePickerController` (патерн `UIViewControllerRepresentable`).
/// Дозволяє відкривати системну камеру (`.camera`) або фотогалерею (`.photoLibrary`) та повертати зроблений знімок у SwiftUI.
struct CameraPickerView: UIViewControllerRepresentable {
    let sourceType: UIImagePickerController.SourceType
    let onImageCaptured: (UIImage) -> Void

    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        picker.allowsEditing = false
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        private let parent: CameraPickerView

        init(parent: CameraPickerView) {
            self.parent = parent
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let image = info[.originalImage] as? UIImage {
                parent.onImageCaptured(image)
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

/// Допоміжний генератор тестового зображення-нотатки (корисно на iOS Simulator, де немає апаратної камери).
enum SampleBookNoteGenerator {
    static func createSampleNoteImage(bookTitle: String) -> UIImage {
        let size = CGSize(width: 800, height: 600)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            UIColor.systemGroupedBackground.setFill()
            context.fill(CGRect(origin: .zero, size: size))

            let cardRect = CGRect(x: 40, y: 40, width: 720, height: 520)
            UIColor.white.setFill()
            UIBezierPath(roundedRect: cardRect, cornerRadius: 24).fill()

            let titleAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 32),
                .foregroundColor: UIColor.systemIndigo
            ]
            let bodyAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 22),
                .foregroundColor: UIColor.darkGray
            ]

            NSString(string: "Фото-нотатка сторінки").draw(at: CGPoint(x: 80, y: 90), withAttributes: titleAttrs)
            NSString(string: "Книга: \(bookTitle)\nДата: \(Date().formatted(date: .abbreviated, time: .shortened))\n\nСтворено для демонстрації прикріплення\nзображень-нотаток (iOS Simulator).")
                .draw(in: CGRect(x: 80, y: 160, width: 640, height: 320), withAttributes: bodyAttrs)
        }
    }
}
