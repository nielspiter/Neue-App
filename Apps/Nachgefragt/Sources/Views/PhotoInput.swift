import SwiftUI
import PhotosUI
import UIKit
import PhotoCore

/// Fotos zu einer Frage: Kamera oder eigene Bilder, höchstens vier. Die Fotos bleiben nur im Speicher,
/// bis die Frage geschickt ist; gespeichert wird keines.
struct PhotoInput: View {
    @Binding var images: [UIImage]
    let cameraTitle: String
    let libraryTitle: String
    /// `true`: zwei große Knöpfe untereinander, eigene Bilder zuerst und blau (Betrugs-Check: „Bildschirmfoto zeigen“).
    let stacked: Bool

    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var showsCamera = false
    @State private var cameraMissing = false

    static let maxPhotos = 4

    init(images: Binding<[UIImage]>, cameraTitle: String, libraryTitle: String, stacked: Bool = false) {
        _images = images
        self.cameraTitle = cameraTitle
        self.libraryTitle = libraryTitle
        self.stacked = stacked
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Look.tight) {
            if stacked {
                VStack(spacing: Look.tight) {
                    libraryButton.buttonStyle(.word)
                    cameraButton
                }
            } else {
                ButtonPair {
                    cameraButton
                } second: {
                    libraryButton.buttonStyle(.wordOutlined)
                }
            }
            if cameraMissing {
                NoticeLine(text: T("photo.noCamera"), color: Look.mute)
            }
            if !images.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Look.tight) {
                        ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                            VStack(spacing: 4) {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 96, height: 96)
                                    .clipped()
                                    .overlay(Rectangle().stroke(Look.rule, lineWidth: Look.border))
                                    .accessibilityLabel(T("photo.number", index + 1))
                                Button(T("photo.remove")) {
                                    images.remove(at: index)
                                }
                                .font(Look.small)
                                .foregroundStyle(Look.caution)
                                .frame(minHeight: 44)
                            }
                        }
                    }
                }
                Text(T("photo.privacy"))
                    .font(Look.small)
                    .foregroundStyle(Look.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .fullScreenCover(isPresented: $showsCamera) {
            CameraPicker { image in
                showsCamera = false
                if let image, images.count < Self.maxPhotos { images.append(image) }
            }
            .ignoresSafeArea()
        }
        .onChange(of: pickerItems) { _, items in
            guard !items.isEmpty else { return }
            Task {
                for item in items {
                    guard images.count < Self.maxPhotos else { break }
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let image = ImagePrep.downsampled(data: data) {
                        images.append(image)
                    }
                }
                pickerItems = []
            }
        }
    }

    private var cameraButton: some View {
        Button {
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                showsCamera = true
            } else {
                cameraMissing = true
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "camera")
                    .accessibilityHidden(true)
                Text(cameraTitle)
            }
        }
        .buttonStyle(.wordOutlined)
        .disabled(images.count >= Self.maxPhotos)
    }

    private var libraryButton: some View {
        PhotosPicker(
            selection: $pickerItems,
            maxSelectionCount: max(1, Self.maxPhotos - images.count),
            matching: .images
        ) {
            Text(libraryTitle)
        }
        .disabled(images.count >= Self.maxPhotos)
    }

    /// Fotos zum Senden vorbereiten (verkleinert, ohne Standort- und Kameradaten).
    static func jpegs(_ images: [UIImage]) -> [Data] {
        images.prefix(maxPhotos).compactMap { ImagePrep.uploadJPEG($0) }
    }
}

/// Kamera des Systems für ein einzelnes Foto.
struct CameraPicker: UIViewControllerRepresentable {
    let onDone: (UIImage?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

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
