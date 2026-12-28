import SwiftUI
import AVFoundation
import UniformTypeIdentifiers

/// Knopf, der fragt, woher das Bild kommt: Kamera, Mediathek oder (bei Belegen) eine PDF-Datei.
struct PhotoSourceMenu: View {
    let title: String
    var onFile: (() -> Void)?
    let onCamera: () -> Void
    let onLibrary: () -> Void

    var body: some View {
        Menu {
            Button(T("source.camera"), systemImage: "camera", action: onCamera)
            Button(T("source.library"), systemImage: "photo", action: onLibrary)
            if let onFile { Button(T("source.file"), systemImage: "doc", action: onFile) }
        } label: {
            Text(title).foregroundStyle(Tone.line).frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
        }
    }
}

/// Ein einzelnes Foto mit der Kamera des Systems. Gesperrt oder nicht vorhanden: Das steht dann da, statt schwarz zu bleiben.
struct OnePhotoCamera: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    let onPhoto: (UIImage) -> Void
    /// nil, bis iOS geantwortet hat.
    @State private var allowed: Bool?

    private var hasCamera: Bool { UIImagePickerController.isSourceTypeAvailable(.camera) }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if hasCamera, allowed == true {
                SystemCamera { image in
                    if let image { onPhoto(image) }
                    dismiss()
                }
                .ignoresSafeArea()
            } else if !hasCamera || allowed == false {
                VStack(spacing: 20) {
                    Text(hasCamera ? T("series.denied") : T("series.nocamera")).multilineTextAlignment(.center).padding(.horizontal, 32)
                    if hasCamera {
                        Button(T("series.settings")) {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        }
                        .fontWeight(.semibold).frame(minHeight: 44)
                    }
                    Button(T("common.close")) { dismiss() }.frame(minHeight: 44)
                }
                .font(.body).foregroundStyle(.white)
            }
        }
        .task {
            guard hasCamera else { return }
            allowed = await AVCaptureDevice.requestAccess(for: .video)
        }
    }
}

private struct SystemCamera: UIViewControllerRepresentable {
    let onDone: (UIImage?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.cameraCaptureMode = .photo
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onDone: onDone) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onDone: (UIImage?) -> Void
        init(onDone: @escaping (UIImage?) -> Void) { self.onDone = onDone }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            onDone(info[.originalImage] as? UIImage)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { onDone(nil) }
    }
}
