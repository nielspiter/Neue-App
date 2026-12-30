import SwiftUI
import SwiftData
import UIKit
import AVFoundation
import PhotoCore

/// Serienaufnahme: Die Kamera bleibt offen, jeder Auslöser legt einen Gegenstand im Raum an.
/// Keine KI, kein Pflichtfeld; Name, Wert und Beleg kommen später.
struct SeriesCaptureView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    let room: Room

    @State private var handle = CameraHandle()
    @State private var count = 0
    @State private var last: UIImage?
    @State private var flash = false
    @State private var saveFailed = false
    /// nil, bis iOS geantwortet hat.
    @State private var allowed: Bool?

    private var hasCamera: Bool { UIImagePickerController.isSourceTypeAvailable(.camera) }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if !hasCamera {
                notice(T("series.nocamera"))
            } else if allowed == false {
                // Kamera in den iPhone-Einstellungen gesperrt: sagen, warum, und den Weg dorthin zeigen.
                VStack(spacing: 20) {
                    notice(T("series.denied"))
                    Button(T("series.settings")) {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                    .font(.body.weight(.semibold)).foregroundStyle(.white).frame(minHeight: 44)
                }
            } else if allowed == true {
                CameraView(handle: handle) { save($0) }
                    .ignoresSafeArea()
            }
            if flash { Color.white.opacity(0.5).ignoresSafeArea().allowsHitTesting(false) }
            VStack {
                HStack {
                    Button(T("common.done")) { dismiss() }
                        .font(.body.weight(.semibold))
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    Spacer()
                    Text(T("series.count", count, room.name))
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .accessibilityAddTraits(.updatesFrequently)
                }
                .padding(.horizontal, 16)
                Spacer()
                if canShoot { Text(T("series.hint")).font(.subheadline).foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24).padding(.bottom, 8) }
                HStack {
                    Group {
                        if let last {
                            Image(uiImage: last).resizable().scaledToFill()
                        } else {
                            Color.white.opacity(0.15)
                        }
                    }
                    .frame(width: 52, height: 52)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .accessibilityHidden(true)
                    Spacer()
                    Button { handle.shoot() } label: {
                        Circle().fill(.white).frame(width: 70, height: 70)
                            .overlay(Circle().stroke(.white.opacity(0.6), lineWidth: 4).padding(-6))
                    }
                    .disabled(!canShoot)
                    .opacity(canShoot ? 1 : 0.35)
                    .accessibilityLabel(T("series.shoot"))
                    Spacer()
                    Color.clear.frame(width: 52, height: 52)
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 24)
            }
        }
        .statusBarHidden()
        .alert(T("series.unsaved"), isPresented: $saveFailed) { Button(T("common.ok"), role: .cancel) {} }
        .task {
            guard hasCamera else { return }
            allowed = await AVCaptureDevice.requestAccess(for: .video)
        }
        .onDisappear { if count > 0 { ChangeLog.note() } }
    }

    private var canShoot: Bool { hasCamera && allowed == true }

    private func notice(_ text: String) -> some View {
        Text(text).font(.body).foregroundStyle(.white).multilineTextAlignment(.center).padding(.horizontal, 32)
    }

    private func save(_ image: UIImage) {
        let item = Item(name: "", category: .other)
        item.photo = Photo.small(image, maxSide: 1_400)
        context.insert(item)
        item.room = room
        do {
            try context.save()
        } catch {
            // Sonst zählte die Kamera ein Foto mit, das es nach dem Schließen nicht gibt.
            context.rollback()
            Haptics.warning()
            saveFailed = true
            return
        }
        count += 1
        last = image
        Haptics.tick()
        flash = true
        withAnimation(.easeOut(duration: 0.25)) { flash = false }
    }
}

/// Verbindung zum Kamera-Fenster, damit der eigene Auslöser ein Foto auslösen kann.
final class CameraHandle {
    weak var picker: UIImagePickerController?
    func shoot() { picker?.takePicture() }
}

/// System-Kamera ohne eigene Bedienelemente; sie bleibt nach jedem Foto offen.
struct CameraView: UIViewControllerRepresentable {
    let handle: CameraHandle
    let onPhoto: (UIImage) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.cameraCaptureMode = .photo
        picker.showsCameraControls = false
        picker.delegate = context.coordinator
        handle.picker = picker
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onPhoto: onPhoto) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onPhoto: (UIImage) -> Void
        init(onPhoto: @escaping (UIImage) -> Void) { self.onPhoto = onPhoto }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage { onPhoto(image) }
        }
    }
}
