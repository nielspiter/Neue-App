import SwiftUI
import UIKit
import PhotoCore

/// Kamera des iPhones mit nur einem Auslöser: Ein Tipp macht das Foto, ohne Seite zum Bestätigen.
struct CameraPicker: View {
    /// `nil` = abgebrochen.
    let onImage: (UIImage?) -> Void

    @State private var shutter = CameraShutter()

    var body: some View {
        ZStack(alignment: .bottom) {
            SystemCamera(shutter: shutter, onImage: onImage)
                .ignoresSafeArea()
            controls
        }
        .background(Color.black.ignoresSafeArea())
    }

    @MainActor private var controls: some View {
        ZStack {
            Button { shutter.take() } label: {
                Circle()
                    .fill(Color.white)
                    .frame(width: 68, height: 68)
                    .padding(6)
                    .overlay { Circle().strokeBorder(Color.white, lineWidth: 3) }
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("intro.camera"))
            HStack {
                Button { onImage(nil) } label: {
                    Text(T("common.cancel"))
                        .font(.fox(.headline, .bold))
                        .foregroundStyle(Color.white)
                        .padding(.horizontal, 14)
                        .frame(minWidth: 44, minHeight: 44)
                        .background(Color.black.opacity(0.5), in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                Spacer()
            }
            .padding(.horizontal, 20)
        }
        .padding(.bottom, 16)
    }
}

/// Verbindet den Auslöser der App mit der Kamera darunter.
final class CameraShutter {
    weak var picker: UIImagePickerController?
    @MainActor func take() { picker?.takePicture() }
}

/// Systemkamera ohne eigene Bedienung und ohne Bearbeiten.
private struct SystemCamera: UIViewControllerRepresentable {
    let shutter: CameraShutter
    let onImage: (UIImage?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.cameraCaptureMode = .photo
        picker.showsCameraControls = false
        picker.delegate = context.coordinator
        shutter.picker = picker
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onImage: onImage) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onImage: (UIImage?) -> Void
        init(onImage: @escaping (UIImage?) -> Void) { self.onImage = onImage }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            let image = (info[.originalImage] as? UIImage).map { ImagePrep.resized($0, maxSide: 2048) }
            onImage(image)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            onImage(nil)
        }
    }
}
