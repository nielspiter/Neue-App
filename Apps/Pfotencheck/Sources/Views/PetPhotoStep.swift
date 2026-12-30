import PhotosUI
import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Leerer Kreis, wo später das Tier zu sehen ist.
struct PhotoCircle: View {
    let symbol: String
    var diameter: CGFloat = 220

    var body: some View {
        Circle().fill(Palette.page)
            .frame(width: diameter, height: diameter)
            .overlay { Image(systemName: symbol).font(.system(size: diameter * 0.2)).foregroundStyle(Palette.action) }
            .accessibilityHidden(true)
    }
}

/// Foto des Tiers aufnehmen oder auswählen, kurz ansehen, übernehmen. Alles auf dem iPhone; dieses Bild wird nie verschickt.
struct PetPhotoStep: View {
    let name: String
    let species: Species
    /// Beschriftung des Knopfs ohne Foto; `nil` = keiner (die Seite hat schon ein Schließen).
    var skipTitle: String?
    let onDone: (Portrait?) -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var picked: PhotosPickerItem?
    @State private var showCamera = false
    @State private var isWorking = false
    @State private var failed = false
    @State private var result: Portrait?

    private var hasCamera: Bool { UIImagePickerController.isSourceTypeAvailable(.camera) }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    picture(CGSize(width: geo.size.width, height: min(441, geo.size.height * 0.62)))
                        .background(StageBackdrop())
                        .clipped()
                    VStack(alignment: .leading, spacing: 8) {
                        Text(title).font(AppFont.title).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                        Text(message).font(AppFont.body).foregroundStyle(Palette.muted)
                        if result == nil { Text(T("pet.photo.local")).font(AppFont.small).foregroundStyle(Palette.muted) }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 24)
                    if typeSize.isAccessibilitySize { others.padding(.horizontal, 24) }
                }
                .padding(.bottom, 20)
            }
        }
        .paper(top: Palette.stage)
        .bottomAction {
            if let result {
                Button(T("pet.photo.good")) { onDone(result) }.buttonStyle(.primary)
            } else if hasCamera {
                Button { showCamera = true } label: { Label(T("pet.photo.camera"), systemImage: "camera") }
                    .buttonStyle(.primary).disabled(isWorking)
            } else {
                library.buttonStyle(.primary).disabled(isWorking)
            }
            if !typeSize.isAccessibilitySize { others }
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraPicker { image in
                showCamera = false
                if let image { Task { await work(on: image) } }
            }
            .ignoresSafeArea()
        }
        .onChange(of: picked) { _, item in
            guard let item else { return }
            picked = nil
            Task {
                isWorking = true
                let data = try? await item.loadTransferable(type: Data.self)
                await work(on: data.flatMap { ImagePrep.downsampled(data: $0, maxSide: 1600) })
            }
        }
    }

    private var title: String {
        if isWorking { return T("pet.photo.working") }
        return result == nil ? T("pet.photo.title", name) : T("pet.photo.check")
    }

    private var message: String {
        if failed { return T("pet.photo.failed") }
        guard let result else { return T("pet.photo.body") + " " + T("pet.photo.tip") + "." }
        return result.anchors.points.isEmpty ? T("pet.photo.plain") : T("pet.photo.found")
    }

    @ViewBuilder
    private func picture(_ size: CGSize) -> some View {
        if let result, let look = PetLook(result) {
            let box = CGRect(x: 40, y: 24, width: size.width - 80, height: size.height - 40)
            let stage = PhotoStage.whole(look.anchors, isCutout: look.isCutout, in: box, alignment: .center)
            ZStack(alignment: .topLeading) {
                PetPhoto(look: look, stage: stage)
                ForEach(Self.shown, id: \.self) { key in
                    if let point = look.anchors.points[key] {
                        SpotDot().position(stage.place(point))
                    }
                }
            }
            .frame(width: size.width, height: size.height)
        } else {
            ZStack {
                PhotoCircle(symbol: "camera", diameter: min(220, size.height * 0.6))
                if isWorking { ProgressView().controlSize(.large).padding(24).background(Palette.page, in: Circle()) }
            }
            .frame(width: size.width, height: size.height)
        }
    }

    /// Punkte, die später zum Zeigen dienen.
    private static let shown = ["eye.left", "eye.right", "ear.left", "ear.right", "mouth", "paw.left", "paw.right"]

    private var library: some View {
        PhotosPicker(selection: $picked, matching: .images) { Text(T("pet.photo.library")) }
    }

    @ViewBuilder
    private var others: some View {
        if let current = result {
            if current.cutout != nil {
                Button(T("pet.photo.whole")) { result?.cutout = nil }.buttonStyle(QuietButtonStyle())
            }
            Button(T("pet.photo.again")) { result = nil }.buttonStyle(QuietButtonStyle())
        } else {
            if hasCamera { library.buttonStyle(QuietButtonStyle()).disabled(isWorking) }
            if let skipTitle { Button(skipTitle) { onDone(nil) }.buttonStyle(QuietButtonStyle()) }
        }
    }

    @MainActor
    private func work(on image: UIImage?) async {
        isWorking = true
        failed = false
        let made: Portrait?
        if let image { made = await PortraitMaker.make(from: image, species: species) } else { made = nil }
        isWorking = false
        failed = made == nil
        result = made
        if made != nil { Haptics.success() }
    }
}

/// Dasselbe als Blatt für ein Tier, das es schon gibt.
struct PetPhotoSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let pet: Pet
    @State private var notSaved = false

    var body: some View {
        PetPhotoStep(name: pet.displayName, species: pet.species) { made in
            if let made {
                pet.apply(made)
                guard context.keep(tells: false) else {
                    notSaved = true
                    return
                }
            }
            dismiss()
        }
        .saveAlert($notSaved)
        .overlay(alignment: .topLeading) {
            CloseButton { dismiss() }.padding(.leading, 24).padding(.top, 12)
        }
    }
}

/// Runder Schließen-Knopf, auch über einem Foto gut zu sehen.
struct CloseButton: View {
    let action: () -> Void

    var body: some View {
        RoundButton(symbol: "xmark", label: T("common.close"), action: action)
            .background(Palette.page, in: Circle().inset(by: -2))
    }
}

/// Kamera von iOS: Für das Bild des Tiers braucht es keine Hilfen und keine Prüfung.
private struct CameraPicker: UIViewControllerRepresentable {
    let onPick: (UIImage?) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ picker: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onPick: (UIImage?) -> Void
        init(onPick: @escaping (UIImage?) -> Void) { self.onPick = onPick }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            onPick(info[.originalImage] as? UIImage)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { onPick(nil) }
    }
}
