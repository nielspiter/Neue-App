import AVFoundation
import PhotosUI
import SwiftUI
import UIKit
import PhotoCore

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

/// Merkt sich, ob der Licht-Check schon zu sehen war: Er kommt vor dem ersten Selfie und wieder nach einem abgelehnten Foto.
/// Dazwischen geht es direkt in die Kamera, dort stehen die Kurzhinweise.
enum LightHint {
    static let key = "farbsaison.lightSeen"

    static func isDue(_ defaults: UserDefaults = .standard) -> Bool { !defaults.bool(forKey: key) }
    static func markSeen(_ defaults: UserDefaults = .standard) { defaults.set(true, forKey: key) }
    static func showAgain(_ defaults: UserDefaults = .standard) { defaults.removeObject(forKey: key) }

    /// Nach einer Auswertung: War das Selfie unbrauchbar, kommt der Licht-Check vor dem nächsten wieder. Gibt zurück, ob es zählt.
    static func counts(_ analysis: ColorAnalysis, _ defaults: UserDefaults = .standard) -> Bool {
        if !analysis.isUsable { showAgain(defaults) }
        return analysis.isUsable
    }
}

/// Licht-Check vor dem Selfie: vier kurze Punkte, ein Knopf.
struct LightCheckSheet: View {
    @Environment(\.dismiss) private var dismiss
    /// `true`: Das Selfie zeigt jemand anderen und wird nur angesehen.
    let onStart: (Bool) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text(T("light.title")).heroText(34).padding(.top, 48)
                Text(T("light.sub")).bodyText(Ink.quiet)
                ForEach(1...4, id: \.self) { index in
                    TextBlock(title: T("light.\(index)"), text: T("light.\(index).d"))
                }
                VStack(alignment: .leading, spacing: 4) {
                    TextBlock(title: T("other.title"), text: T("other.sub"))
                    Button(T("other.start")) { onStart(true) }.linkText()
                }
                Text(T("privacy.selfie")).quietText(13)
            }
            .padding(.horizontal, Ink.margin)
            .padding(.bottom, 24)
        }
        .inkGround()
        .overlay(alignment: .topTrailing) { CloseButton(disc: Ink.second) { dismiss() }.padding(.top, 12).padding(.trailing, Ink.margin) }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar { Button(T("light.start")) { onStart(false) }.buttonStyle(InkButtonStyle()) }
        }
    }
}

/// Teilbild: dieselbe Leiste mit Namen, Farbtyp, Stand und die Farben zum Meiden auf Weiß.
struct ColorPassCard: View {
    let type: SeasonType
    /// Stand des Typs (bestätigt oder nicht), immer aus `ColorInsights.shortStatus`.
    let status: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            StripRail(colors: type.railOrder, height: 300)
            VStack(alignment: .leading, spacing: 0) {
                Text(type.title)
                    .font(Face.fixed(38, .semibold))
                    .tracking(-0.8)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Text(status).font(Face.fixed(15)).foregroundStyle(Color(hex: 0x5B6070)).padding(.top, 4)
                Text(T("pass.avoid")).font(Face.fixed(15, .medium)).padding(.top, 22)
                AvoidStrips(colors: type.avoid).padding(.top, 8)
                Text("Farbsaison").font(Face.fixed(13, .semibold)).padding(.top, 22)
            }
            .padding(18)
        }
        .foregroundStyle(Color(hex: 0x16161A))
        .frame(width: 393)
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
    /// Eine Änderung ließ sich nicht sichern, meist weil der Speicher voll ist. `retry` nur, wo sonst etwas verloren wäre.
    func saveFailedAlert(_ isPresented: Binding<Bool>, retry: (() -> Void)? = nil, onClose: @escaping () -> Void = {}) -> some View {
        // Eigene Ansicht dahinter: Mehrere Hinweise an derselben Ansicht könnten sich verdecken.
        background {
            Color.clear.alert(T("save.failed.title"), isPresented: isPresented) {
                if let retry { Button(coreText("common.retry"), action: retry) }
                Button(T("common.close"), role: .cancel, action: onClose)
            } message: {
                Text(T("save.failed.change"))
            }
        }
    }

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
    /// Je Angabe eine Zeile („Naturhaarfarbe: Dunkelbraun“), für das Ergebnis. Was offen blieb, fehlt.
    var listed: [String] {
        let pairs: [(String, String?)] = [
            ("hint.hair", hair?.title), ("hint.dyed", dyed?.title), ("hint.eyes", eyes?.title),
            ("hint.sun", sun?.title), ("hint.veins", veins?.title)
        ]
        return pairs.compactMap { key, value in value.map { T(key) + ": " + $0 } }
    }

    /// Zu den Antworten des Fragebogens zurückschreiben (nur auf dem iPhone).
    func store() {
        var answers = OnboardingStore.load()
        apply(to: &answers)
        OnboardingStore.save(answers)
    }
}
