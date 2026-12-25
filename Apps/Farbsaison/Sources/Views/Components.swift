import AVFoundation
import PhotosUI
import SwiftUI
import UIKit
import PhotoCore

/// Eine Farbe als Fläche mit Namen darunter; antippen zeigt sie bildschirmfüllend.
struct NamedSwatch: View {
    @AppStorage(FavoriteColors.key) private var favorites = ""
    let color: NamedColor
    var height: CGFloat = 88
    let onTap: () -> Void

    var body: some View {
        let isFavorite = FavoriteColors.contains(color, in: favorites)
        Button {
            Haptics.tick()
            onTap()
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                SwatchFace(color: color.hex, teeth: 13)
                    .frame(height: height)
                    .overlay(alignment: .topTrailing) {
                        if isFavorite {
                            Image(systemName: "heart.fill")
                                .font(.footnote)
                                .foregroundStyle(Ink.on(color.hex))
                                .padding(8)
                        }
                    }
                Text(color.name).quietText(14).lineLimit(2).minimumScaleFactor(0.8).multilineTextAlignment(.leading)
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement()
        .accessibilityLabel(isFavorite ? "\(color.name), \(T("favorite.on"))" : color.name)
        .accessibilityHint(T("swatch.hint"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(.default, onTap)
    }
}

/// Merkmal in einer Zeile: Name, Wert und ein Punkt auf einer feinen Linie zwischen zwei Polen.
struct TraitScale: View {
    let title: String
    let left: String
    let right: String
    let position: Double
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(title).bodyText(weight: .medium)
                Spacer()
                Text(value).bodyText()
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Ink.line).frame(height: 2)
                    Circle().fill(Ink.text).frame(width: 12, height: 12)
                        .offset(x: max(0, min(proxy.size.width - 12, proxy.size.width * position - 6)))
                }
                .frame(maxHeight: .infinity)
            }
            .frame(height: 12)
            HStack {
                Text(left)
                Spacer()
                Text(right)
            }
            .quietText(13)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title): \(value)")
    }
}

/// Überschrift mit Text darunter, ohne Kasten.
struct TextBlock: View {
    let title: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).bodyText(weight: .medium)
            Text(text).bodyText(Ink.quiet)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Licht-Check vor dem Selfie: vier kurze Punkte, ein Knopf.
struct LightCheckSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onStart: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text(T("light.title")).heroText(34).padding(.top, 48)
                Text(T("light.sub")).bodyText(Ink.quiet)
                ForEach(1...4, id: \.self) { index in
                    TextBlock(title: T("light.\(index)"), text: T("light.\(index).d"))
                }
                Text(T("privacy.selfie")).quietText(13)
            }
            .padding(.horizontal, Ink.margin)
            .padding(.bottom, 24)
        }
        .inkGround()
        .overlay(alignment: .topTrailing) { CloseButton { dismiss() }.padding(.top, 8) }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar { Button(T("light.start"), action: onStart).buttonStyle(InkButtonStyle()) }
        }
    }
}

/// Teilbild: derselbe Fächer, Name, Stand und die Farben zum Meiden auf Weiß.
struct ColorPassCard: View {
    let type: SeasonType
    /// Stand des Typs (bestätigt oder nicht), immer aus `ColorInsights.status`.
    let status: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ColorFan(colors: type.palette, opens: false)
                .frame(width: 344, height: 344 * FanGeometry.size.height / FanGeometry.size.width)
            Text(type.title)
                .font(Face.fixed(34, .semibold))
                .tracking(-0.5)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                .padding(.top, 20)
            Text(status).font(Face.fixed(13)).foregroundStyle(Color(hex: 0x5B6070)).padding(.top, 6)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6, alignment: .topLeading), count: 3), alignment: .leading, spacing: 6) {
                ForEach(type.palette) { color in
                    HStack(spacing: 6) {
                        SwatchFace(color: color.hex, teeth: 3, isWoven: false).frame(width: 12, height: 20)
                        Text(color.name).font(Face.fixed(11)).lineLimit(1).minimumScaleFactor(0.7)
                    }
                }
            }
            .padding(.top, 18)
            Text(T("pass.avoid")).font(Face.fixed(13, .medium)).padding(.top, 20)
            AvoidStrips(colors: type.avoid, height: 34).padding(.top, 8)
            Text("Farbsaison").font(Face.fixed(13, .semibold)).padding(.top, 22)
        }
        .foregroundStyle(Color(hex: 0x16161A))
        .padding(18)
        .frame(width: 380)
        .background(Color.white)
        .environment(\.colorScheme, .light)
        .environment(\.dynamicTypeSize, .large)
    }
}

/// Apples Teilen-Blatt. Meldet, ob wirklich geteilt oder gesichert wurde.
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    let onFinish: (Bool) -> Void

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        controller.completionWithItemsHandler = { _, completed, _, _ in onFinish(completed) }
        return controller
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

/// Was gerade geteilt wird.
struct SharePayload: Identifiable {
    let id = UUID()
    let items: [Any]
    /// Zwischendatei, die nach dem Teilen gelöscht wird.
    var file: URL? = nil

    func cleanUp() {
        if let file { try? FileManager.default.removeItem(at: file) }
    }
}

/// Foto holen: Mediathek oder Kamera, mit Hinweis, wenn die Kamera gesperrt ist oder das Bild nicht lädt.
/// Das Bild bleibt in der App.
private struct PhotoSource: ViewModifier {
    enum Problem: String, Identifiable {
        case denied = "camera.denied", failed = "photo.failed"
        var id: String { rawValue }
    }

    @Environment(\.openURL) private var openURL
    @Binding var picker: Bool
    @Binding var camera: Bool
    let front: Bool
    let onPhoto: (UIImage) -> Void
    @State private var item: PhotosPickerItem?
    @State private var showsCamera = false
    @State private var problem: Problem?

    func body(content: Content) -> some View {
        content
            .photosPicker(isPresented: $picker, selection: $item, matching: .images)
            .onChange(of: item) { _, new in
                guard let new else { return }
                Task { await load(new) }
            }
            .onChange(of: camera) { _, wants in
                guard wants else { return }
                camera = false
                Task {
                    if await LocalCamera.isAllowed() { showsCamera = true } else { problem = .denied }
                }
            }
            .fullScreenCover(isPresented: $showsCamera) {
                LocalCamera(front: front, onPhoto: onPhoto).ignoresSafeArea()
            }
            .alert(problem.map { T("\($0.rawValue).title") } ?? "",
                   isPresented: Binding(get: { problem != nil }, set: { if !$0 { problem = nil } }), presenting: problem) { value in
                if value == .denied {
                    Button(T("settings.open")) {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                }
                Button(T("common.close"), role: .cancel) {}
            } message: { value in
                Text(T("\(value.rawValue).text"))
            }
    }

    @MainActor
    private func load(_ new: PhotosPickerItem) async {
        defer { item = nil }
        if let data = try? await new.loadTransferable(type: Data.self), let image = ImagePrep.downsampled(data: data, maxSide: 1400) {
            onPhoto(image)
        } else {
            problem = .failed
        }
    }
}

extension View {
    func photoSource(picker: Binding<Bool>, camera: Binding<Bool>, front: Bool = false, onPhoto: @escaping (UIImage) -> Void) -> some View {
        modifier(PhotoSource(picker: picker, camera: camera, front: front, onPhoto: onPhoto))
    }
}

/// Einfaches Foto mit der Kamera von iOS. Das Bild bleibt in der App und wird nirgends hingeschickt.
struct LocalCamera: UIViewControllerRepresentable {
    @Environment(\.dismiss) private var dismiss
    var front = false
    let onPhoto: (UIImage) -> Void

    static var isAvailable: Bool { UIImagePickerController.isSourceTypeAvailable(.camera) }

    /// Fragt beim ersten Mal nach der Erlaubnis. `false`: Die Kamera ist für Farbsaison gesperrt.
    static func isAllowed() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: return true
        case .notDetermined: return await AVCaptureDevice.requestAccess(for: .video)
        default: return false
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        if Self.isAvailable {
            picker.sourceType = .camera
            picker.cameraDevice = front && UIImagePickerController.isCameraDeviceAvailable(.front) ? .front : .rear
        }
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        private let parent: LocalCamera
        init(_ parent: LocalCamera) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage { parent.onPhoto(image) }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { parent.dismiss() }
    }
}

/// Haar- und Augenfarbe berichtigen; danach wird dasselbe Foto mit den neuen Angaben noch einmal ausgewertet.
struct HintCorrectionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var hints = SelfHints(answers: OnboardingStore.load())
    let onReanalyse: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HintPickers(hints: $hints, onlyLooks: true)
                } footer: {
                    Text(T("correct.footer"))
                }
                Section {
                    Button(T("correct.save")) {
                        hints.store()
                        dismiss()
                        onReanalyse()
                    }
                    .font(Face.font(17, .semibold))
                }
            }
            .navigationTitle(T("correct.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
    }
}

/// Auswahlzeilen für die eigenen Angaben (Berichtigen und „Ich“).
struct HintPickers: View {
    @Binding var hints: SelfHints
    var onlyLooks = false

    var body: some View {
        Picker(T("hint.hair"), selection: $hints.hair) {
            Text(T("profile.unset")).tag(HairHint?.none)
            ForEach(HairHint.allCases) { Text($0.title).tag(HairHint?.some($0)) }
        }
        Picker(T("hint.dyed"), selection: $hints.dyed) {
            Text(T("profile.unset")).tag(DyedHint?.none)
            ForEach(DyedHint.allCases) { Text($0.title).tag(DyedHint?.some($0)) }
        }
        Picker(T("hint.eyes"), selection: $hints.eyes) {
            Text(T("profile.unset")).tag(EyeHint?.none)
            ForEach(EyeHint.allCases) { Text($0.title).tag(EyeHint?.some($0)) }
        }
        if !onlyLooks {
            Picker(T("hint.sun"), selection: $hints.sun) {
                Text(T("profile.unset")).tag(SunHint?.none)
                ForEach(SunHint.allCases) { Text($0.title).tag(SunHint?.some($0)) }
            }
            Picker(T("hint.veins"), selection: $hints.veins) {
                Text(T("profile.unset")).tag(VeinHint?.none)
                ForEach(VeinHint.allCases) { Text($0.title).tag(VeinHint?.some($0)) }
            }
        }
    }
}

extension SelfHints {
    /// Zu den Antworten des Fragebogens zurückschreiben (nur auf dem iPhone).
    func store() {
        var answers = OnboardingStore.load()
        apply(to: &answers)
        OnboardingStore.save(answers)
    }
}
