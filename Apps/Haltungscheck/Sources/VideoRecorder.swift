import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// Video direkt in der App aufnehmen (höchstens 20 Sekunden). Das Video bleibt auf dem iPhone.
struct VideoRecorder: UIViewControllerRepresentable {
    let onFinish: (PickedMovie?) -> Void

    static var isAvailable: Bool { UIImagePickerController.isSourceTypeAvailable(.camera) }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.mediaTypes = [UTType.movie.identifier]
        picker.cameraCaptureMode = .video
        picker.videoMaximumDuration = 20
        picker.videoQuality = .typeMedium
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onFinish: onFinish) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onFinish: (PickedMovie?) -> Void
        init(onFinish: @escaping (PickedMovie?) -> Void) { self.onFinish = onFinish }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            guard let url = info[.mediaURL] as? URL else { return onFinish(nil) }
            // In einen eigenen Ordner kopieren, iOS räumt die Aufnahme sonst weg.
            let copy = FileManager.default.temporaryDirectory.appendingPathComponent("haltungscheck-\(UUID().uuidString).mov")
            do {
                try FileManager.default.copyItem(at: url, to: copy)
                onFinish(PickedMovie(url: copy))
            } catch {
                onFinish(nil)
            }
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { onFinish(nil) }
    }
}
