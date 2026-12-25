import SwiftUI
import SwiftData
import PhotosUI
import AVFoundation
import UIKit
import PhotoCore

/// Viele Teile hintereinander: Die Kamera bleibt offen, ein Teil nach dem anderen. Freistellen und Farbe laufen im
/// Hintergrund auf dem iPhone, es wird nichts übertragen und kein Check verbraucht. Jedes Teil landet mit
/// „bitte ansehen“ im Schrank (Messlatte Nr. 37).
struct SeriesCaptureView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @State private var category: GarmentCategory = .top
    @State private var added = 0
    @State private var working = 0
    @State private var picks: [PhotosPickerItem] = []
    @State private var shutter = 0
    /// Die letzten Aufnahmen als kleine Vorschau (freigestellt, sobald fertig).
    @State private var recent: [Shot] = []

    private struct Shot: Identifiable { let id = UUID(); let image: UIImage }

    private var hasCamera: Bool { UIImagePickerController.isSourceTypeAvailable(.camera) }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if hasCamera {
                CameraGate(closes: false) {
                    LiveCamera(shutter: shutter) { image in handle(image) }.ignoresSafeArea()
                }
            } else {
                Text(T("series.nocamera")).font(Face.body).foregroundStyle(.white)
                    .multilineTextAlignment(.center).padding(.horizontal, 40)
            }
            VStack(spacing: 0) {
                topBar
                Spacer(minLength: 0)
                controls
            }
        }
        .environment(\.colorScheme, .dark)
        .onChange(of: picks) { _, items in
            guard !items.isEmpty else { return }
            Task { @MainActor in
                for item in items {
                    if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) { handle(image) }
                }
                picks = []
            }
        }
        .onAppear(perform: fillForShot)
        .onDisappear {
            if added > 0 { Wardrobe.evaluate(context: context, badges: badges) }
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Text(working > 0 ? T("series.working", working) : T("series.count", added)).font(Face.strong).foregroundStyle(.white)
                .padding(.horizontal, 14).frame(minHeight: 44).background(.black.opacity(0.55), in: Capsule())
                .accessibilityAddTraits(.updatesFrequently)
            Spacer(minLength: 0)
            Button(T("common.done")) { dismiss() }
                .buttonStyle(PillButtonStyle(fill: .white, ink: .black))
        }
        .padding(.horizontal, 16).padding(.top, 8)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var controls: some View {
        VStack(spacing: 16) {
            if !recent.isEmpty {
                HStack(spacing: 8) {
                    ForEach(recent) { shot in
                        Image(uiImage: shot.image).resizable().scaledToFit().padding(5)
                            .frame(width: 60, height: 74)
                            .background(.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }
                .transition(.opacity)
                .accessibilityHidden(true)
            }
            Text(T("series.hint")).font(Face.small).foregroundStyle(.white)
                .multilineTextAlignment(.center).padding(.horizontal, 24)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(GarmentCategory.allCases) { item in
                        let on = item == category
                        Button {
                            Haptics.tick()
                            category = item
                        } label: {
                            Text(item.title).font(Face.strong).foregroundStyle(on ? Color.black : Color.white)
                                .padding(.horizontal, 16).frame(minHeight: 44)
                                .background(on ? Color.white : Color.white.opacity(0.18), in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
                .padding(.horizontal, 16)
            }
            HStack {
                PhotosPicker(selection: $picks, maxSelectionCount: 20, matching: .images) {
                    Image(systemName: "photo.on.rectangle").font(.title2).foregroundStyle(.white)
                        .frame(width: 56, height: 56).background(.white.opacity(0.18), in: Circle())
                }
                .accessibilityLabel(T("series.library"))
                Spacer()
                Button { shutter += 1 } label: {
                    Circle().fill(.white).frame(width: 72, height: 72)
                        .overlay { Circle().stroke(.white.opacity(0.5), lineWidth: 4).padding(-7) }
                }
                .buttonStyle(.plain)
                .disabled(!hasCamera)
                .opacity(hasCamera ? 1 : 0.35)
                .accessibilityLabel(T("series.shutter", category.title))
                Spacer()
                Color.clear.frame(width: 56, height: 56)
            }
            .padding(.horizontal, 30)
        }
        .padding(.top, 20).padding(.bottom, 24)
        .background(Color.black.opacity(0.55).ignoresSafeArea())
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Foto übernehmen: im Hintergrund freistellen und Farbe schätzen, dann als offenes Teil in den Schrank.
    private func handle(_ image: UIImage) {
        let chosen = category
        Haptics.success()
        working += 1
        Task { @MainActor in
            let ready = await Cutout.prepare(image)
            let place = SeriesColor.nearest(hex: ready.hex ?? "#8E8E93", in: ManualGarmentView.palette.map(\.hex))
            let shade = ManualGarmentView.palette[place ?? 2]
            let taken = ((try? context.fetch(FetchDescriptor<Garment>())) ?? []).map(\.name)
            let name = Wardrobe.freeName(SeriesColor.name(category: chosen.title, color: T(shade.key)), taken: taken)
            let garment = Garment(name: name, category: chosen, colorName: T(shade.key), colorHex: shade.hex, photo: ready.photo)
            garment.needsCheck = true
            context.insert(garment)
            try? context.save()
            if let data = ready.photo, let thumb = UIImage(data: data) {
                withAnimation(.snappy) { recent = Array(([Shot(image: thumb)] + recent).prefix(4)) }
            }
            working -= 1
            added += 1
        }
    }

    /// Nur für automatische Bildschirmfotos (`-shotOpen series`): zwei Beispielfotos wie aufgenommen.
    private func fillForShot() {
        guard UserDefaults.standard.string(forKey: "shotOpen") == "series", added == 0, working == 0 else { return }
        for name in ["demo-shirt-streifen", "demo-sneaker-weiss"] {
            if let url = Bundle.main.url(forResource: name, withExtension: "png"),
               let data = try? Data(contentsOf: url), let image = UIImage(data: data) { handle(image) }
        }
    }
}

/// Zeigt die Kamera erst, wenn sie erlaubt ist. Sonst eine klare Erklärung statt eines schwarzen Bilds.
struct CameraGate<Content: View>: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var phase
    /// Eigene Schließen-Taste; aus, wenn die Seite schon eine hat.
    var closes = true
    @ViewBuilder var content: () -> Content
    @State private var status = AVCaptureDevice.authorizationStatus(for: .video)

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            switch status {
            case .authorized: content()
            case .notDetermined: ProgressView().tint(.white)
            default: denied
            }
        }
        .task(id: phase) {
            status = AVCaptureDevice.authorizationStatus(for: .video)
            guard status == .notDetermined else { return }
            _ = await AVCaptureDevice.requestAccess(for: .video)
            status = AVCaptureDevice.authorizationStatus(for: .video)
        }
    }

    private var denied: some View {
        VStack(spacing: 14) {
            Text(T("camera.denied.title")).font(Face.section)
            Text(T("camera.denied.body")).font(Face.body)
            Button(T("me.openSettings")) {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            .buttonStyle(PillButtonStyle(fill: .white, ink: .black))
            if closes { Button(T("common.close")) { dismiss() }.buttonStyle(TextButtonStyle(ink: .white)) }
        }
        .foregroundStyle(.white)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 32)
    }
}

/// Farbe eines Fotos grob schätzen (Durchschnitt ohne den hellen Freistell-Grund) und dem nächsten Farbton zuordnen.
enum SeriesColor {
    static func name(category: String, color: String) -> String { "\(category) \(color)" }

    /// Index des nächstgelegenen Farbtons (einfacher Abstand im RGB-Raum), nil bei ungültigen Angaben.
    static func nearest(hex: String, in palette: [String]) -> Int? {
        guard let target = rgb(hex) else { return nil }
        var best: (Int, Double)?
        for (index, candidate) in palette.enumerated() {
            guard let c = rgb(candidate) else { continue }
            let d = pow(c.0 - target.0, 2) + pow(c.1 - target.1, 2) + pow(c.2 - target.2, 2)
            if best == nil || d < best!.1 { best = (index, d) }
        }
        return best?.0
    }

    static func rgb(_ hex: String) -> (Double, Double, Double)? {
        var text = hex.trimmingCharacters(in: .whitespaces)
        if text.hasPrefix("#") { text.removeFirst() }
        guard text.count == 6, let value = UInt32(text, radix: 16) else { return nil }
        return (Double((value >> 16) & 0xFF) / 255, Double((value >> 8) & 0xFF) / 255, Double(value & 0xFF) / 255)
    }

    static func hex(_ r: Double, _ g: Double, _ b: Double) -> String {
        String(format: "#%02X%02X%02X", Int((r * 255).rounded()), Int((g * 255).rounded()), Int((b * 255).rounded()))
    }

    /// Durchschnittsfarbe des Teils: ohne durchsichtigen Grund (freigestellt) und ohne fast weiße Punkte.
    static func averageHex(of image: UIImage) -> String? {
        guard let cg = image.cgImage else { return nil }
        let size = 24
        var pixels = [UInt8](repeating: 0, count: size * size * 4)
        guard let ctx = CGContext(data: &pixels, width: size, height: size, bitsPerComponent: 8, bytesPerRow: size * 4,
                                  space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: size, height: size))
        var sum = (0.0, 0.0, 0.0)
        var count = 0.0
        for y in 4..<(size - 4) {
            for x in 4..<(size - 4) {
                let i = (y * size + x) * 4
                let alpha = Double(pixels[i + 3]) / 255
                if alpha < 0.5 { continue }
                // Die Werte sind mit der Deckkraft malgenommen: zurückrechnen, sonst wird der Rand zu dunkel.
                let r = min(Double(pixels[i]) / 255 / alpha, 1)
                let g = min(Double(pixels[i + 1]) / 255 / alpha, 1)
                let b = min(Double(pixels[i + 2]) / 255 / alpha, 1)
                if r > 0.92 && g > 0.92 && b > 0.92 { continue }
                sum.0 += r; sum.1 += g; sum.2 += b; count += 1
            }
        }
        guard count > 0 else { return "#F4F2EE" }
        return hex(sum.0 / count, sum.1 / count, sum.2 / count)
    }
}

/// Kamera, die nach dem Auslösen offen bleibt (eigener Auslöser, keine Vorschau „Foto verwenden“).
struct LiveCamera: UIViewControllerRepresentable {
    let shutter: Int
    let onPhoto: (UIImage) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.cameraCaptureMode = .photo
        picker.showsCameraControls = false
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ picker: UIImagePickerController, context: Context) {
        if shutter != context.coordinator.lastShutter {
            context.coordinator.lastShutter = shutter
            picker.takePicture()
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(onPhoto: onPhoto, shutter: shutter) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onPhoto: (UIImage) -> Void
        var lastShutter: Int

        init(onPhoto: @escaping (UIImage) -> Void, shutter: Int) {
            self.onPhoto = onPhoto
            self.lastShutter = shutter
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage { onPhoto(image) }
        }
    }
}

/// Ein einzelnes Foto mit der Kamera (für „Foto hinzufügen“ an einem Teil).
struct SingleCamera: UIViewControllerRepresentable {
    let onPhoto: (UIImage?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ picker: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onPhoto: onPhoto) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onPhoto: (UIImage?) -> Void
        init(onPhoto: @escaping (UIImage?) -> Void) { self.onPhoto = onPhoto }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            onPhoto(info[.originalImage] as? UIImage)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { onPhoto(nil) }
    }
}
