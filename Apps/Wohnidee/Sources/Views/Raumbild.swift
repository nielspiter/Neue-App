import SwiftUI
import UIKit
import PhotoCore

/// Gespeicherte Fotos klein laden und im Speicher behalten, damit Listen flüssig bleiben.
@MainActor
enum PhotoCache {
    private static let cache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 24
        return cache
    }()

    static func image(_ data: Data?, key: String, maxSide: CGFloat = 1200) -> UIImage? {
        guard let data else { return nil }
        // Die Größe der Daten gehört zum Schlüssel: Ein neues Foto ersetzt das alte Bild sofort.
        let name = "\(key)-\(data.count)-\(Int(maxSide))" as NSString
        if let cached = cache.object(forKey: name) { return cached }
        guard let image = ImagePrep.downsampled(data: data, maxSide: maxSide) else { return nil }
        cache.setObject(image, forKey: name)
        return image
    }
}

@MainActor
extension SavedRoom {
    var photoImage: UIImage? { PhotoCache.image(photo, key: "\(id)-photo") }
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

/// Bild eines Raums: Nachher-Foto, sonst eigenes Foto, sonst der gezeichnete Raum im Stil.
struct RoomThumb: View {
    let room: SavedRoom

    var body: some View {
        if let image = room.afterImage ?? room.photoImage {
            Image(uiImage: image).resizable().scaledToFill()
        } else {
            Image((room.style ?? .scandinavian).imageName).resizable().scaledToFill()
        }
    }
}

/// Der Vorhang (Markenzeichen der App): vorher und nachher liegen übereinander, eine weiße Linie mit Griff zieht das neue Bild auf.
struct Vorhang: View {
    let before: UIImage
    let after: UIImage
    var height: CGFloat = 360
    /// Anteil des neuen Bildes von links, 0 bis 1.
    @State private var share: CGFloat
    @State private var dragStart: CGFloat?
    var isInteractive = true

    init(before: UIImage, after: UIImage, height: CGFloat = 360, share: Double = 0.5, isInteractive: Bool = true) {
        self.before = before
        self.after = after
        self.height = height
        self.isInteractive = isInteractive
        _share = State(initialValue: CGFloat(min(max(share, 0.04), 0.96)))
    }

    var body: some View {
        GeometryReader { geo in
            let width = max(geo.size.width, 1)
            ZStack(alignment: .leading) {
                fill(before, width)
                fill(after, width)
                    .mask(alignment: .leading) { Rectangle().frame(width: width * share) }
                Rectangle()
                    .fill(Color.white)
                    .frame(width: 3)
                    .shadow(color: .black.opacity(0.3), radius: 3)
                    .offset(x: width * share - 1.5)
                if isInteractive { handle(width) }
            }
            .frame(width: width, height: height)
            .clipped()
            .overlay(alignment: .bottomLeading) { tag(T("room.after.label")).opacity(share > 0.25 ? 1 : 0) }
            .overlay(alignment: .bottomTrailing) { tag(T("room.before.label")).opacity(share < 0.75 ? 1 : 0) }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("vorhang.a11y"))
        .accessibilityValue("\(Int((share * 100).rounded())) %")
        .accessibilityAdjustableAction { direction in
            guard isInteractive else { return }
            switch direction {
            case .increment: share = min(share + 0.1, 0.96)
            case .decrement: share = max(share - 0.1, 0.04)
            @unknown default: break
            }
        }
    }

    private func fill(_ image: UIImage, _ width: CGFloat) -> some View {
        Image(uiImage: image).resizable().scaledToFill().frame(width: width, height: height).clipped()
    }

    private func handle(_ width: CGFloat) -> some View {
        Image(systemName: "arrow.left.and.right")
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(Color.black)
            .frame(width: 44, height: 44)
            .background(Circle().fill(Color.white))
            .shadow(color: .black.opacity(0.25), radius: 6, y: 2)
            .padding(10)
            .contentShape(Rectangle())
            .offset(x: width * share - 32)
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

    private func tag(_ text: String) -> some View {
        Text(text)
            .font(Grundriss.noteStrong)
            .foregroundStyle(Color.black)
            .lineLimit(1)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(Color.white.opacity(0.92)))
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .padding(10)
            .allowsHitTesting(false)
    }
}

/// Gezeichnetes Beispiel (Begrüßung, leere Startseite). Klar als Beispiel beschriftet.
struct DemoVorhang: View {
    var height: CGFloat = 300

    var body: some View {
        if let before = UIImage(named: "DemoBefore"), let after = UIImage(named: "DemoRoom") {
            Vorhang(before: before, after: after, height: height, share: 0.7)
                .overlay {
                    GeometryReader { geo in
                        price(150, at: CGPoint(x: 0.24, y: 0.86), in: geo.size)
                        price(60, at: CGPoint(x: 0.5, y: 0.1), in: geo.size)
                    }
                    .allowsHitTesting(false)
                }
                .overlay(alignment: .topLeading) {
                    Text(T("ideas.example.label"))
                        .font(Grundriss.noteStrong)
                        .foregroundStyle(Color.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(Color.black.opacity(0.62)))
                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                        .padding(10)
                }
                .clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
        }
    }
}

private extension DemoVorhang {
    func price(_ value: Int, at point: CGPoint, in size: CGSize) -> some View {
        Text(T("price.from", value.euro))
            .font(.custom(Grundriss.strongFont, fixedSize: 13))
            .foregroundStyle(Color.black)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Capsule().fill(Color.white))
            .shadow(color: .black.opacity(0.18), radius: 4, y: 1)
            .position(x: size.width * point.x, y: size.height * point.y)
    }
}

/// Zwei Fotos nebeneinander als ein Bild zum Teilen.
enum BeforeAfterImage {
    static func make(before: UIImage, after: UIImage, side: CGFloat = 1080) -> UIImage {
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
            }
        }
    }
}

/// Kamera für das Nachher-Foto: Das alte Foto liegt durchscheinend darüber, damit derselbe Blick entsteht.
struct GhostCameraScreen: View {
    let ghost: UIImage?
    let onPhoto: (UIImage) -> Void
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
    let onPhoto: (UIImage) -> Void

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
        private let onPhoto: (UIImage) -> Void
        init(onPhoto: @escaping (UIImage) -> Void) { self.onPhoto = onPhoto }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage { onPhoto(image) }
        }
    }
}
