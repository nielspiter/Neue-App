import SwiftUI
import PhotosUI
import UIKit
import AVFoundation
import PhotoCore

/// Woher das nächste Foto kommt.
enum PhotoSource { case camera, library }

/// Was beim Zeigen von Fotos gerade los ist.
struct PhotoPicking {
    enum Problem { case noCamera, cameraDenied, loadFailed }
    var source: PhotoSource? = nil
    var problem: Problem? = nil
    var isLoading = false

    static let maxPhotos = 4

    /// Kamera öffnen, wenn es eine gibt und sie erlaubt ist (sonst zeigt iOS nur ein schwarzes Bild).
    mutating func openCamera() {
        problem = nil
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            problem = .noCamera
            return
        }
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .denied, .restricted: problem = .cameraDenied
        default: source = .camera
        }
    }

    mutating func openLibrary() {
        problem = nil
        source = .library
    }

    /// Fotos zum Senden vorbereiten (verkleinert, ohne Standort- und Kameradaten). `fine`, damit kleine Schrift und Links lesbar bleiben.
    static func jpegs(_ images: [UIImage]) -> [Data] {
        images.prefix(maxPhotos).compactMap { ImagePrep.uploadJPEG($0, fine: true) }
    }
}

extension View {
    /// Kamera und Fotoauswahl für diese Seite. Die Fotos bleiben nur im Speicher, bis die Frage geschickt ist; gespeichert wird keines.
    func photoSources(_ picking: Binding<PhotoPicking>, images: Binding<[UIImage]>) -> some View {
        modifier(PhotoSourcesModifier(picking: picking, images: images))
    }
}

private struct PhotoSourcesModifier: ViewModifier {
    @Binding var picking: PhotoPicking
    @Binding var images: [UIImage]
    @State private var items: [PhotosPickerItem] = []

    func body(content: Content) -> some View {
        content
            .photosPicker(
                isPresented: isOpen(.library), selection: $items,
                maxSelectionCount: max(1, PhotoPicking.maxPhotos - images.count), matching: .images
            )
            .fullScreenCover(isPresented: isOpen(.camera)) {
                CameraPicker { image in
                    picking.source = nil
                    guard let image, images.count < PhotoPicking.maxPhotos else { return }
                    images.append(ImagePrep.resized(image, maxSide: 2048))
                }
                .ignoresSafeArea()
            }
            .onChange(of: items) { _, chosen in
                guard !chosen.isEmpty else { return }
                items = []
                Task { await load(chosen) }
            }
    }

    private func isOpen(_ source: PhotoSource) -> Binding<Bool> {
        Binding(
            get: { picking.source == source },
            set: { open in if !open, picking.source == source { picking.source = nil } }
        )
    }

    private func load(_ chosen: [PhotosPickerItem]) async {
        picking.isLoading = true
        for item in chosen where images.count < PhotoPicking.maxPhotos {
            let data = try? await item.loadTransferable(type: Data.self)
            if let data, let image = ImagePrep.downsampled(data: data) {
                images.append(image)
            } else {
                picking.problem = .loadFailed
            }
        }
        picking.isLoading = false
    }
}

/// Gewählte Fotos mit „Entfernen“, Ladeanzeige und verständlichen Hinweisen.
struct PhotoStrip: View {
    @Binding var images: [UIImage]
    let picking: PhotoPicking

    var body: some View {
        VStack(alignment: .leading, spacing: Look.tight) {
            problem
            if picking.isLoading {
                HStack(spacing: 10) {
                    ProgressView()
                    Text(T("photo.loading")).font(Look.body).foregroundStyle(Look.ink)
                }
                .accessibilityElement(children: .combine)
            }
            if !images.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                            thumbnail(image, index: index)
                        }
                    }
                }
                Text(T("photo.privacy"))
                    .font(Look.small)
                    .foregroundStyle(Look.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func thumbnail(_ image: UIImage, index: Int) -> some View {
        VStack(spacing: 4) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 104, height: 104)
                .clipped()
                .cardFrame(radius: Look.smallRadius)
                .accessibilityLabel(T("photo.number", index + 1))
            Button(T("photo.remove")) {
                if images.indices.contains(index) { images.remove(at: index) }
            }
            .font(Look.small)
            .foregroundStyle(Look.caution)
            .frame(minHeight: 44)
        }
    }

    @ViewBuilder
    private var problem: some View {
        switch picking.problem {
        case .noCamera: NoticeLine(text: T("photo.noCamera"), color: Look.ink)
        case .loadFailed: NoticeLine(text: T("photo.loadFailed"), color: Look.ink)
        case .cameraDenied:
            NoticeLine(text: T("photo.cameraDenied"), color: Look.ink)
            SettingsButton()
        case nil: EmptyView()
        }
    }
}

/// Öffnet die Einstellungen dieser App im iPhone.
struct SettingsButton: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        Button(T("common.openSettings")) {
            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
        }
        .buttonStyle(.wordOutlined)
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
