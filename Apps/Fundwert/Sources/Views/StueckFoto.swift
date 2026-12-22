import CoreImage
import SwiftUI
import UIKit
import Vision
import PhotoCore

/// Freigestelltes Stück und der Ausschnitt, den es im ursprünglichen Foto einnimmt (0 bis 1). Den Ausschnitt braucht die Schadstelle.
struct FreiesFoto: @unchecked Sendable {
    let image: UIImage
    let box: CGRect

    /// Ort im ursprünglichen Foto auf den Ausschnitt umrechnen; `nil`, wenn er außerhalb liegt.
    func place(_ spot: DamageSpot) -> CGPoint? { Freisteller.place(spot, in: box) }
}

/// Stellt das Stück auf dem iPhone frei (Vision, iOS 17). Es wird nichts verschickt.
enum Freisteller {
    static func place(_ spot: DamageSpot, in box: CGRect) -> CGPoint? {
        guard box.width > 0, box.height > 0 else { return nil }
        let point = CGPoint(x: (spot.x - box.minX) / box.width, y: (spot.y - box.minY) / box.height)
        return (-0.02...1.02).contains(point.x) && (-0.02...1.02).contains(point.y) ? point : nil
    }

    /// `nil`, wenn kein Motiv zu erkennen ist (oder im Simulator, der das nicht kann): Dann bleibt das ganze Foto stehen.
    @MainActor
    static func cut(_ image: UIImage) async -> FreiesFoto? {
        #if DEBUG
        // Nur Bildschirmfotos: Der Simulator kann nicht freistellen. Für die Beispielvase liegt das Ergebnis bei.
        if UserDefaults.standard.bool(forKey: "seedDemo"), image.size.width == image.size.height,
           let data = ScreenshotSupport.demoData("demo-scan-frei", "png"), let ready = UIImage(data: data)?.cgImage {
            return cropped(ready)
        }
        #endif
        return await Task.detached(priority: .userInitiated) { () -> FreiesFoto? in
            // Verkleinern dreht das Foto zugleich aufrecht.
            guard let source = ImagePrep.resized(image, maxSide: 1400).cgImage else { return nil }
            let request = VNGenerateForegroundInstanceMaskRequest()
            let handler = VNImageRequestHandler(cgImage: source, options: [:])
            do {
                try handler.perform([request])
                guard let found = request.results?.first, !found.allInstances.isEmpty else { return nil }
                let buffer = try found.generateMaskedImage(ofInstances: found.allInstances, from: handler, croppedToInstancesExtent: false)
                let masked = CIImage(cvPixelBuffer: buffer)
                guard let result = CIContext().createCGImage(masked, from: masked.extent) else { return nil }
                return cropped(result)
            } catch {
                return nil
            }
        }.value
    }

    /// Auf das sichtbare Motiv zuschneiden. Zu kleine oder bildfüllende Motive gelten als nicht erkannt.
    static func cropped(_ image: CGImage) -> FreiesFoto? {
        guard let box = visibleBox(image), box.width * box.height > 0.03, box.width * box.height < 0.99 else { return nil }
        let rect = CGRect(x: box.minX * CGFloat(image.width), y: box.minY * CGFloat(image.height),
                          width: box.width * CGFloat(image.width), height: box.height * CGFloat(image.height)).integral
        guard let cut = image.cropping(to: rect) else { return nil }
        return FreiesFoto(image: UIImage(cgImage: cut), box: box)
    }

    /// Rechteck der nicht durchsichtigen Punkte (0 bis 1, Ursprung oben links).
    static func visibleBox(_ image: CGImage) -> CGRect? {
        let side = 160
        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        let drawn = pixels.withUnsafeMutableBytes { raw -> Bool in
            guard let context = CGContext(data: raw.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                                          space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        guard drawn else { return nil }
        var minX = side, minY = side, maxX = -1, maxY = -1
        for y in 0..<side {
            for x in 0..<side where pixels[(y * side + x) * 4 + 3] > 24 {
                minX = min(minX, x); maxX = max(maxX, x)
                minY = min(minY, y); maxY = max(maxY, y)
            }
        }
        guard maxX >= minX, maxY >= minY else { return nil }
        let unit = 1 / CGFloat(side)
        return CGRect(x: CGFloat(minX) * unit, y: CGFloat(minY) * unit,
                      width: CGFloat(maxX - minX + 1) * unit, height: CGFloat(maxY - minY + 1) * unit)
    }
}

/// Foto eines Stücks, freigestellt auf dem Grund der Seite. Lässt es sich nicht freistellen, steht das ganze Foto da.
/// `spots` leuchten auf, solange `showsSpots` gilt (Regler „Zustand“ auf „beschädigt“).
struct StueckFoto: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let image: UIImage?
    var height: CGFloat = 340
    var spots: [DamageSpot] = []
    var showsSpots = false
    /// Kennung des Fotos: ändert sie sich, wird neu freigestellt.
    var key = "foto"

    @State private var free: FreiesFoto?
    @State private var doneKey = ""

    var body: some View {
        Group {
            if let free {
                Image(uiImage: free.image).resizable().scaledToFit()
                    .overlay { marks { free.place($0) } }
                    .frame(maxWidth: .infinity).frame(height: height)
            } else if let image {
                Color.clear
                    .overlay {
                        Image(uiImage: image).resizable().scaledToFill()
                            .overlay { marks { CGPoint(x: $0.x, y: $0.y) } }
                    }
                    .frame(maxWidth: .infinity).frame(height: height)
                    .clipShape(RoundedRectangle.invCard)
            } else {
                RoundedRectangle.invCard.fill(Inv.card)
                    .frame(maxWidth: .infinity).frame(height: height)
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: showsSpots)
        .task(id: key) {
            guard doneKey != key else { return }
            free = nil
            guard let image else { return }
            let result = await Freisteller.cut(image)
            guard !Task.isCancelled else { return }
            free = result
            doneKey = key
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(showsSpots && !spots.isEmpty ? T("vitrine.spot.a11y", spots.map(\.label).joined(separator: ", ")) : T("vitrine.photo.a11y"))
    }

    private func marks(_ place: @escaping (DamageSpot) -> CGPoint?) -> some View {
        GeometryReader { geo in
            if showsSpots {
                ForEach(spots, id: \.self) { spot in
                    if let point = place(spot) {
                        Leuchtpunkt().position(x: point.x * geo.size.width, y: point.y * geo.size.height)
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }
}

/// Ring mit Kern, der ruhig aufleuchtet. Bei „Bewegung reduzieren“ steht er still.
private struct Leuchtpunkt: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var grown = false

    var body: some View {
        ZStack {
            Circle().fill(Inv.warn.opacity(0.28)).frame(width: 44, height: 44)
                .scaleEffect(grown ? 1.25 : 0.9)
            Circle().stroke(.white, lineWidth: 3).frame(width: 24, height: 24)
            Circle().fill(Inv.warn).frame(width: 18, height: 18)
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { grown = true }
        }
    }
}
