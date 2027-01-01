import SwiftUI
import UIKit
import PhotoCore

/// Gespeicherte Fotos klein laden und im Speicher behalten, damit Listen flüssig bleiben.
@MainActor
enum PhotoCache {
    private static let cache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        // Große Bilder brauchen je rund 12 MB; ältere fallen heraus.
        cache.countLimit = 24
        cache.totalCostLimit = 160_000_000
        return cache
    }()

    static func image(_ data: Data?, key: String, maxSide: CGFloat = 2048) -> UIImage? {
        guard let data else { return nil }
        // Die Größe der Daten gehört zum Schlüssel: Ein neues Foto ersetzt das alte Bild sofort.
        let name = "\(key)-\(data.count)-\(Int(maxSide))" as NSString
        if let cached = cache.object(forKey: name) { return cached }
        guard let image = ImagePrep.downsampled(data: data, maxSide: maxSide) else { return nil }
        let pixels = image.size.width * image.scale * image.size.height * image.scale
        cache.setObject(image, forKey: name, cost: Int(pixels) * 4)
        return image
    }

    /// Nach „Alle Daten löschen“ soll auch hier kein Foto mehr liegen.
    static func clear() { cache.removeAllObjects() }
}

@MainActor
extension SavedRoom {
    var photoImage: UIImage? { PhotoCache.image(photo, key: "\(id)-photo") }
    var currentImage: UIImage? { PhotoCache.image(currentPhoto, key: "\(id)-current") }
    /// Foto, auf dem gearbeitet wird: der neueste Stand, sonst das erste.
    var workImage: UIImage? { currentImage ?? photoImage }
    /// Was in der App als Bild des Raums steht: Farbprobe, neuester Stand, sonst das erste Foto.
    var stageImage: UIImage? { previewImage ?? workImage }
    var previewImage: UIImage? { PhotoCache.image(previewPhoto, key: "\(id)-preview") }
    var afterImage: UIImage? { PhotoCache.image(afterPhoto, key: "\(id)-after") }
}

/// Fotos vor dem Speichern verkleinern: groß genug für jedes iPhone, klein genug für viele Räume.
enum PhotoData {
    static func jpeg(_ image: UIImage) -> Data? {
        ImagePrep.resized(image, maxSide: 2048).jpegData(compressionQuality: 0.85)
    }
    static func jpeg(_ data: Data) -> Data? {
        ImagePrep.downsampled(data: data, maxSide: 2048)?.jpegData(compressionQuality: 0.85)
    }
}

/// Der Vorhang: links das echte Vorher, rechts das echte Nachher oder die Farbprobe, dazwischen eine weiße Linie mit Griff.
struct Vorhang<Marks: View>: View {
    let before: UIImage
    let after: UIImage
    var height: CGFloat
    /// Was rechts zu sehen ist: das echte Nachher oder eine berechnete Farbprobe.
    var afterLabel: String
    var showsBeforeLabel: Bool
    var isUnderClock: Bool
    /// Höhe des Griffs, 0 oben bis 1 unten.
    var handleAt: CGFloat
    /// Schritte an ihrer Stelle im Foto.
    let marks: (CGSize) -> Marks
    /// Anteil des alten Bildes von links, 0 bis 1.
    @State private var share: CGFloat
    @State private var dragStart: CGFloat?

    init(before: UIImage, after: UIImage, height: CGFloat, share: Double, isUnderClock: Bool = false, handleAt: CGFloat = 0.61,
         afterLabel: String = T("room.after.label"), showsBeforeLabel: Bool = true, @ViewBuilder marks: @escaping (CGSize) -> Marks) {
        self.before = before
        self.after = after
        self.height = height
        self.isUnderClock = isUnderClock
        self.handleAt = handleAt
        self.afterLabel = afterLabel
        self.showsBeforeLabel = showsBeforeLabel
        self.marks = marks
        _share = State(initialValue: CGFloat(min(max(share, 0.04), 0.96)))
    }

    var body: some View {
        GeometryReader { geo in
            let width = max(geo.size.width, 1)
            ZStack(alignment: .leading) {
                fill(after, width)
                fill(before, width)
                    .mask(alignment: .leading) { Rectangle().frame(width: width * share) }
                if isUnderClock { UhrSchleier().frame(width: width, height: height, alignment: .top) }
                Rectangle()
                    .fill(Color.white)
                    .frame(width: 2)
                    .offset(x: width * share - 1)
                    .allowsHitTesting(false)
                marks(CGSize(width: width, height: height))
                handle(width)
            }
            .frame(width: width, height: height)
            .clipped()
            .overlay(alignment: .bottom) {
                HStack(spacing: 12) {
                    if showsBeforeLabel { FotoSchild(text: T("room.before.label")).opacity(share > 0.22 ? 1 : 0) }
                    Spacer(minLength: 0)
                    FotoSchild(text: afterLabel).opacity(share < 0.75 ? 1 : 0)
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.bottom, 14)
            }
        }
        .frame(height: height)
    }

    private func fill(_ image: UIImage, _ width: CGFloat) -> some View {
        Image(uiImage: image).resizable().scaledToFill().frame(width: width, height: height).clipped()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func handle(_ width: CGFloat) -> some View {
        HStack(spacing: 4) {
            Image(systemName: "chevron.left")
            Image(systemName: "chevron.right")
        }
        .font(.system(size: 12, weight: .bold))
        .foregroundStyle(Color(hex: Grundriss.inkHex))
        .frame(width: 44, height: 44)
        .background(Circle().fill(Color.white).shadow(color: .black.opacity(0.16), radius: 6, y: 1))
        .padding(10)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("vorhang.a11y"))
        .accessibilityValue("\(Int((share * 100).rounded())) %")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: share = min(share + 0.1, 0.96)
            case .decrement: share = max(share - 0.1, 0.04)
            @unknown default: break
            }
        }
        .offset(x: width * share - 32, y: height * (handleAt - 0.5))
        // Nur der Griff fängt das Ziehen, damit die Seite sonst normal rollt.
        .highPriorityGesture(
            DragGesture(minimumDistance: 1, coordinateSpace: .global)
                .onChanged { value in
                    let start = dragStart ?? share
                    dragStart = start
                    share = min(max(start + value.translation.width / width, 0.04), 0.96)
                }
                .onEnded { _ in dragStart = nil }
        )
    }
}

extension Vorhang where Marks == EmptyView {
    init(before: UIImage, after: UIImage, height: CGFloat, share: Double, isUnderClock: Bool = false) {
        self.init(before: before, after: after, height: height, share: share, isUnderClock: isUnderClock) { _ in EmptyView() }
    }
}

/// Zwei Fotos nebeneinander als ein Bild zum Teilen. Beide sind im Bild beschriftet: Eine berechnete Farbprobe heißt nie „Nachher“.
enum BeforeAfterImage {
    static func make(before: UIImage, after: UIImage, afterLabel: String = T("room.after.label"), side: CGFloat = 1080) -> UIImage {
        let half = CGSize(width: side / 2, height: side)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(x: 0, y: 0, width: side, height: side))
            for (index, image) in [before, after].enumerated() {
                let area = CGRect(x: CGFloat(index) * half.width, y: 0, width: half.width, height: half.height)
                context.cgContext.saveGState()
                context.cgContext.clip(to: area.insetBy(dx: index == 0 ? 0 : 3, dy: 0))
                let scale = max(area.width / max(image.size.width, 1), area.height / max(image.size.height, 1))
                let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
                image.draw(in: CGRect(x: area.midX - size.width / 2, y: area.midY - size.height / 2, width: size.width, height: size.height))
                context.cgContext.restoreGState()
                label(index == 0 ? T("room.before.label") : afterLabel, left: area.minX + side * 0.02, bottom: area.maxY - side * 0.02, side: side)
            }
        }
    }

    /// Dunkle Schrift auf weißer Pille, unten links in jeder Bildhälfte.
    private static func label(_ text: String, left: CGFloat, bottom: CGFloat, side: CGFloat) {
        let size = side * 0.032
        let font = UIFont(name: Grundriss.strongFont, size: size) ?? .systemFont(ofSize: size, weight: .semibold)
        let words = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: UIColor.black])
        let area = words.size()
        let box = CGRect(x: left, y: bottom - area.height - size, width: area.width + size * 1.6, height: area.height + size)
        UIColor.white.setFill()
        UIBezierPath(roundedRect: box, cornerRadius: box.height / 2).fill()
        words.draw(at: CGPoint(x: box.minX + size * 0.8, y: box.minY + size / 2))
    }
}

/// Kamera für das Nachher-Foto: Das alte Foto liegt durchscheinend darüber, damit derselbe Blick entsteht.
struct GhostCameraScreen: View {
    let ghost: UIImage?
    /// `nil` = die Kamera hat kein Bild geliefert.
    let onPhoto: (UIImage?) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var showsGhost = true
    @State private var shutter = CameraShutter()

    static var isAvailable: Bool { UIImagePickerController.isSourceTypeAvailable(.camera) }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 16) {
                HStack {
                    Button(T("common.cancel")) { dismiss() }
                        .frame(minHeight: 44)
                    Spacer()
                    if ghost != nil {
                        Button { showsGhost.toggle() } label: {
                            Image(systemName: showsGhost ? "square.2.layers.3d.fill" : "square.2.layers.3d")
                                .frame(width: 44, height: 44)
                        }
                        .accessibilityLabel(T("camera.ghost"))
                        .accessibilityAddTraits(showsGhost ? .isSelected : [])
                    }
                }
                .padding(.horizontal, 16)
                CameraFeed(shutter: shutter) { image in
                    onPhoto(image)
                    dismiss()
                }
                .aspectRatio(3 / 4, contentMode: .fit)
                .overlay {
                    if showsGhost, let ghost {
                        GeometryReader { geo in
                            Image(uiImage: ghost).resizable().scaledToFill()
                                .frame(width: geo.size.width, height: geo.size.height)
                                .clipped()
                                .opacity(0.3)
                        }
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                    }
                }
                .clipped()
                if ghost != nil {
                    Text(T("camera.ghost.hint"))
                        .font(Grundriss.note)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                }
                Button { shutter.fire() } label: {
                    Circle().fill(Color.white).frame(width: 68, height: 68)
                        .padding(5)
                        .overlay(Circle().strokeBorder(Color.white, lineWidth: 3))
                }
                .accessibilityLabel(T("camera.take"))
                Spacer(minLength: 0)
            }
        }
        .foregroundStyle(Color.white)
        .font(Grundriss.strong)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .environment(\.colorScheme, .dark)
    }
}

/// Verbindet den eigenen Auslöser mit der Kamera.
@MainActor
final class CameraShutter {
    fileprivate weak var picker: UIImagePickerController?
    private var isBusy = false

    func fire() {
        guard !isBusy, let picker else { return }
        isBusy = true
        picker.takePicture()
    }
}

private struct CameraFeed: UIViewControllerRepresentable {
    let shutter: CameraShutter
    let onPhoto: (UIImage?) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onPhoto: onPhoto) }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.showsCameraControls = false
        picker.delegate = context.coordinator
        shutter.picker = picker
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        private let onPhoto: (UIImage?) -> Void
        init(onPhoto: @escaping (UIImage?) -> Void) { self.onPhoto = onPhoto }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            // Auch ohne Bild melden: Sonst bliebe die Kamera offen und der Auslöser tot.
            onPhoto(info[.originalImage] as? UIImage)
        }
    }
}
