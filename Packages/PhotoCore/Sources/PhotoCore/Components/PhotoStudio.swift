import CoreImage
import SwiftUI
import UIKit
import Vision

/// Fotostudio: stellt das Motiv frei und setzt es auf einen ruhigen, hellen Grund, wie ein Produktfoto.
/// Läuft vollständig auf dem iPhone (Vision), es wird nichts verschickt.
public enum PhotoStudio {
    public enum Backdrop: Sendable, Equatable {
        case white
        case lightGray
        case color(red: Double, green: Double, blue: Double)

        var uiColor: UIColor {
            switch self {
            case .white: return .white
            case .lightGray: return UIColor(white: 0.94, alpha: 1)
            case .color(let red, let green, let blue): return UIColor(red: red, green: green, blue: blue, alpha: 1)
            }
        }
    }

    /// Motiv freistellen und mittig auf ein quadratisches Bild mit hellem Grund setzen.
    /// - Parameters:
    ///   - margin: Rand um das Motiv, als Anteil der längeren Seite (0.08 = 8 %).
    ///   - shadow: Zarter Schatten unter dem Motiv, damit es nicht ausgeschnitten wirkt.
    /// - Returns: `nil`, wenn kein Motiv zu erkennen ist (oder im Simulator, der das nicht kann).
    public static func cutout(_ image: UIImage, backdrop: Backdrop = .white, margin: CGFloat = 0.08, shadow: Bool = true) async -> UIImage? {
        await Task.detached(priority: .userInitiated) { () -> UIImage? in
            guard let cut = PhotoStudio.subject(of: image) else { return nil }
            return PhotoStudio.compose(cut, backdrop: backdrop, margin: margin, shadow: shadow)
        }.value
    }

    /// Nur das Motiv mit durchsichtigem Hintergrund, eng beschnitten. Zum mehrfachen Zusammensetzen
    /// (z. B. Grund wechseln) einmal holen und mit `compose` weiterverwenden.
    public static func subject(of image: UIImage) -> CGImage? {
        guard let source = upright(image, maxSide: 2048).cgImage else { return nil }
        let request = VNGenerateForegroundInstanceMaskRequest()
        let handler = VNImageRequestHandler(cgImage: source, options: [:])
        do {
            try handler.perform([request])
            guard let observation = request.results?.first, !observation.allInstances.isEmpty else { return nil }
            let buffer = try observation.generateMaskedImage(
                ofInstances: observation.allInstances, from: handler, croppedToInstancesExtent: true
            )
            let masked = CIImage(cvPixelBuffer: buffer)
            return CIContext().createCGImage(masked, from: masked.extent)
        } catch {
            return nil
        }
    }

    /// Freigestelltes Motiv auf einen quadratischen Grund setzen.
    public static func compose(_ subject: CGImage, backdrop: Backdrop = .white, margin: CGFloat = 0.08, shadow: Bool = true) -> UIImage {
        let width = CGFloat(subject.width), height = CGFloat(subject.height)
        let side = (max(width, height) * (1 + 2 * max(0, min(margin, 0.4)))).rounded()
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { context in
            backdrop.uiColor.setFill()
            context.fill(CGRect(x: 0, y: 0, width: side, height: side))
            if shadow {
                context.cgContext.setShadow(
                    offset: CGSize(width: 0, height: side * 0.012), blur: side * 0.035,
                    color: UIColor.black.withAlphaComponent(0.16).cgColor
                )
            }
            UIImage(cgImage: subject).draw(in: CGRect(x: (side - width) / 2, y: (side - height) / 2, width: width, height: height))
        }
    }

    /// Bild aufrecht drehen und auf eine handliche Größe bringen.
    static func upright(_ image: UIImage, maxSide: CGFloat) -> UIImage {
        let longest = max(image.size.width, image.size.height)
        let factor = longest > maxSide ? maxSide / longest : 1
        let size = CGSize(width: (image.size.width * factor).rounded(), height: (image.size.height * factor).rounded())
        guard size.width > 0, size.height > 0 else { return image }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}

/// Fertiges Blatt für das Fotostudio: zeigt das freigestellte Foto, lässt den Grund wählen,
/// sichert in der Mediathek und gibt das fertige Bild an die App zurück.
public struct PhotoStudioView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    private let original: UIImage
    private let onUse: (UIImage) -> Void

    @State private var subject: CGImage?
    @State private var result: UIImage?
    @State private var backdrop: PhotoStudio.Backdrop = .white
    @State private var isWorking = true
    @State private var saved: Bool?

    /// - Parameter onUse: Bekommt das fertige Studiofoto, wenn der Nutzer „Übernehmen" tippt.
    public init(image: UIImage, onUse: @escaping (UIImage) -> Void) {
        self.original = image
        self.onUse = onUse
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                ZStack {
                    Image(uiImage: result ?? original)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(.primary.opacity(0.08), lineWidth: 1)
                        }
                        .opacity(isWorking ? 0.5 : 1)
                    if isWorking { ProgressView().controlSize(.large) }
                }
                .frame(maxHeight: .infinity)

                if !isWorking, subject == nil {
                    Text(L("studio.failed"))
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    HStack(spacing: 14) {
                        swatch(.white, label: L("studio.white"))
                        swatch(.lightGray, label: L("studio.gray"))
                    }
                    .disabled(isWorking)
                }

                VStack(spacing: 10) {
                    Button(L("studio.use")) {
                        if let result { onUse(result) }
                        dismiss()
                    }
                    .buttonStyle(.primary)
                    .disabled(result == nil)
                    if Handover.canSaveToPhotos {
                        Button {
                            guard let result else { return }
                            Task {
                                let ok = await Handover.saveToPhotos([result])
                                if ok { Haptics.success() } else { Haptics.warning() }
                                withAnimation { saved = ok }
                            }
                        } label: {
                            Label(saved == true ? L("handover.saved") : (saved == false ? L("handover.saveFailed") : L("studio.save")),
                                  systemImage: saved == true ? "checkmark" : "square.and.arrow.down")
                        }
                        .buttonStyle(.secondary)
                        .disabled(result == nil)
                    }
                    Label(L("studio.private"), systemImage: "lock.fill")
                        .font(theme.font(.caption))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(20)
            .screenBackground()
            .navigationTitle(L("studio.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("common.close")) { dismiss() }
                }
            }
        }
        .task {
            let image = original
            let cut = await Task.detached(priority: .userInitiated) { PhotoStudio.subject(of: image) }.value
            subject = cut
            if let cut { result = PhotoStudio.compose(cut, backdrop: backdrop) }
            isWorking = false
        }
    }

    private func swatch(_ value: PhotoStudio.Backdrop, label: String) -> some View {
        Button {
            Haptics.tick()
            backdrop = value
            saved = nil
            if let subject { result = PhotoStudio.compose(subject, backdrop: value) }
        } label: {
            HStack(spacing: 8) {
                Circle()
                    .fill(Color(uiColor: value.uiColor))
                    .frame(width: 22, height: 22)
                    .overlay { Circle().strokeBorder(.primary.opacity(0.15), lineWidth: 1) }
                Text(label).font(theme.font(.subheadline, weight: .medium))
            }
            .padding(.horizontal, 14)
            .frame(height: 40)
            .background(Capsule().strokeBorder(backdrop == value ? theme.accent : Color.primary.opacity(0.12), lineWidth: backdrop == value ? 2 : 1))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(backdrop == value ? .isSelected : [])
    }
}
