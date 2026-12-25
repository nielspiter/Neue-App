import SwiftUI
import SwiftData
import PhotosUI
import UIKit
import PhotoCore

/// Schrank schnell füllen (Vorbild: schnelles Erfassen bei Alta und Indyx, aber ohne Postfach und ohne Server):
/// Die Kamera bleibt offen, ein Teil nach dem anderen. Freistellen und Farbe laufen im Hintergrund auf dem iPhone,
/// es wird nichts übertragen und keine Auswertung verbraucht. Jedes Teil landet mit „Prüfen“ im Schrank (Nr. 37).
struct SeriesCaptureView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @State private var category: GarmentCategory = .top
    @State private var added = 0
    @State private var working = 0
    @State private var picks: [PhotosPickerItem] = []
    @State private var shutter = 0
    /// Die letzten Aufnahmen als kleine Vorschau (freigestellt, sobald fertig).
    @State private var recent: [UIImage] = []

    private var hasCamera: Bool { UIImagePickerController.isSourceTypeAvailable(.camera) }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if hasCamera {
                LiveCamera(shutter: shutter) { image in handle(image) }
                    .ignoresSafeArea()
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "camera.fill").font(.system(size: 40)).foregroundStyle(.white.opacity(0.7))
                    Text(T("series.nocamera")).font(theme.font(.subheadline)).foregroundStyle(.white.opacity(0.8))
                        .multilineTextAlignment(.center).padding(.horizontal, 30)
                }
            }
            VStack {
                topBar
                Spacer()
                controls
            }
        }
        .onChange(of: picks) { _, items in
            guard !items.isEmpty else { return }
            Task {
                for item in items {
                    if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) { handle(image) }
                }
                picks = []
            }
        }
        .onAppear {
            // Nur für automatische Bildschirmfotos (`-shotSeries YES`): zwei freie Beispielfotos wie aufgenommen.
            guard UserDefaults.standard.bool(forKey: "shotSeries"), added == 0, working == 0 else { return }
            for name in ["demo-shirt-streifen", "demo-sneaker-weiss"] {
                if let url = Bundle.main.url(forResource: name, withExtension: "jpg"),
                   let data = try? Data(contentsOf: url), let image = UIImage(data: data) { handle(image) }
            }
        }
        .onDisappear {
            if added > 0 { Wardrobe.evaluate(context: context, badges: badges) }
        }
    }

    private var topBar: some View {
        HStack {
            Button(T("series.done")) { dismiss() }
                .font(theme.font(.body, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 14).padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(T("series.count", added)).font(theme.font(.headline, weight: .semibold))
                if working > 0 { Text(T("series.working", working)).font(theme.font(.caption)) }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var controls: some View {
        VStack(spacing: 14) {
            if !recent.isEmpty {
                HStack(spacing: 8) {
                    ForEach(Array(recent.enumerated()), id: \.offset) { _, image in
                        Image(uiImage: image).resizable().scaledToFill()
                            .frame(width: 58, height: 72)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(alignment: .bottomTrailing) {
                                Image(systemName: "checkmark.circle.fill").font(.caption).foregroundStyle(theme.accent)
                                    .background(Circle().fill(.white)).padding(3)
                            }
                    }
                }
                .transition(.opacity)
            }
            Text(T("series.hint")).font(theme.font(.footnote)).foregroundStyle(.white.opacity(0.85))
                .multilineTextAlignment(.center).padding(.horizontal, 24)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(GarmentCategory.allCases) { item in
                        Button {
                            Haptics.tick()
                            category = item
                        } label: {
                            Label(item.title, systemImage: item.symbol)
                                .font(theme.font(.footnote, weight: .semibold))
                                .padding(.horizontal, 12).padding(.vertical, 8)
                                .foregroundStyle(item == category ? theme.onAccent : .white)
                                .background(item == category ? AnyShapeStyle(theme.accent) : AnyShapeStyle(.ultraThinMaterial), in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(item == category ? .isSelected : [])
                    }
                }
                .padding(.horizontal, 16)
            }
            HStack {
                PhotosPicker(selection: $picks, maxSelectionCount: 20, matching: .images) {
                    Image(systemName: "photo.on.rectangle").font(.title2).foregroundStyle(.white)
                        .frame(width: 56, height: 56).background(.ultraThinMaterial, in: Circle())
                }
                .accessibilityLabel(T("series.library"))
                Spacer()
                Button {
                    shutter += 1
                } label: {
                    Circle().fill(.white).frame(width: 74, height: 74)
                        .overlay(Circle().strokeBorder(.white.opacity(0.5), lineWidth: 4).padding(-7))
                }
                .disabled(!hasCamera)
                .opacity(hasCamera ? 1 : 0.35)
                .accessibilityLabel(T("series.shutter", category.title))
                Spacer()
                Color.clear.frame(width: 56, height: 56)
            }
            .padding(.horizontal, 30)
        }
        .padding(.bottom, 24)
        .background(LinearGradient(colors: [.clear, .black.opacity(0.55)], startPoint: .top, endPoint: .bottom).ignoresSafeArea())
    }

    /// Foto übernehmen: im Hintergrund freistellen und Farbe schätzen, dann als „Prüfen“-Teil in den Schrank.
    private func handle(_ image: UIImage) {
        let chosen = category
        Haptics.success()
        working += 1
        Task {
            let result = await Task.detached(priority: .userInitiated) { () -> (Data?, String) in
                let small = image.preparingThumbnail(of: CGSize(width: 1200, height: 1600)) ?? image
                let cut = Cutout.make(from: small)
                let photo = (cut ?? small).preparingThumbnail(of: CGSize(width: 480, height: 640))?.jpegData(compressionQuality: 0.8)
                let hex = SeriesColor.averageHex(of: cut ?? small) ?? "#8E8E93"
                return (photo, hex)
            }.value
            let shade = SeriesColor.nearest(hex: result.1, in: ManualGarmentView.palette.map(\.hex))
            let colorKey = shade.map { ManualGarmentView.palette[$0].key } ?? "shade.grey"
            let hex = shade.map { ManualGarmentView.palette[$0].hex } ?? "#8E8E93"
            let garment = Garment(name: SeriesColor.name(category: chosen.title, color: T(colorKey)), category: chosen,
                                  colorName: T(colorKey), colorHex: hex, formality: 3, warmth: .medium, occasions: [],
                                  photo: result.0)
            garment.needsCheck = true
            context.insert(garment)
            try? context.save()
            if let data = result.0, let thumb = UIImage(data: data) {
                withAnimation(.snappy) { recent = Array(([thumb] + recent).prefix(4)) }
            }
            working -= 1
            added += 1
        }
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

    /// Durchschnittsfarbe der mittleren Bildfläche, ohne fast weiße Grund-Pixel.
    static func averageHex(of image: UIImage) -> String? {
        guard let cg = image.cgImage else { return nil }
        let size = 24
        var pixels = [UInt8](repeating: 0, count: size * size * 4)
        guard let ctx = CGContext(data: &pixels, width: size, height: size, bitsPerComponent: 8, bytesPerRow: size * 4,
                                  space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: size, height: size))
        var sum = (0.0, 0.0, 0.0), count = 0.0
        for y in 4..<(size - 4) {
            for x in 4..<(size - 4) {
                let i = (y * size + x) * 4
                let r = Double(pixels[i]) / 255, g = Double(pixels[i + 1]) / 255, b = Double(pixels[i + 2]) / 255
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
