import ImageIO
import UIKit
import Vision

/// Sucht auf dem iPhone (ohne Internet) nach Gesichtern und Menschen.
enum PersonCheck {
    enum Verdict: Equatable {
        /// Kein Mensch gefunden: darf gesendet werden.
        case clear
        /// Mensch, Gesicht, Körper oder Hand als Hauptmotiv gefunden.
        case person
        /// Prüfung nicht möglich (Bild unlesbar, Vision-Fehler): im Zweifel nicht senden.
        case unknown
    }

    /// Was Vision gefunden hat, als einfache Zahlen. Getrennt von Vision, damit die Regeln testbar sind.
    struct Findings {
        var faceConfidences: [Float] = []
        /// Sicherheit und Bildanteil (0...1) je gefundenem Menschen.
        var humans: [(confidence: Float, area: CGFloat)] = []
        var bodyConfidences: [Float] = []
        /// Bildanteil (0...1), den jede gefundene Hand überspannt.
        var handAreas: [CGFloat] = []
    }

    /// Bewusst vorsichtig: lieber ein Foto zu viel ablehnen (auch Puppen, Plakate, Spiegelbilder).
    /// Eine Hand, die etwas hält, ist erlaubt; eine Hand als Hauptmotiv (über ein Viertel des Bildes) nicht.
    static func decide(_ f: Findings) -> Verdict {
        let found = f.faceConfidences.contains { $0 > 0.4 }
            || f.humans.contains { $0.confidence > 0.4 && $0.area > 0.02 }
            || f.bodyConfidences.contains { $0 > 0.4 }
            || f.handAreas.contains { $0 > 0.25 }
        return found ? .person : .clear
    }

    static func containsPerson(_ image: UIImage) async -> Bool {
        await verdict(for: image) != .clear
    }

    static func verdict(for image: UIImage) async -> Verdict {
        // Bilder ohne CGImage (z. B. aus CIImage) erst zeichnen; geht das nicht, wird nicht gesendet.
        let drawn: CGImage? = image.cgImage ?? (image.size.width > 0 && image.size.height > 0
            ? UIGraphicsImageRenderer(size: image.size).image { _ in image.draw(at: .zero) }.cgImage : nil)
        guard let cg = drawn, cg.width > 0, cg.height > 0 else { return .unknown }
        let orientation = image.cgImage == nil ? CGImagePropertyOrientation.up : CGImagePropertyOrientation(image.imageOrientation)
        return await Task.detached(priority: .userInitiated) { PersonCheck.verdict(for: cg, orientation: orientation) }.value
    }

    static func verdict(for cg: CGImage, orientation: CGImagePropertyOrientation = .up) -> Verdict {
        let faces = VNDetectFaceRectanglesRequest()
        let humans = VNDetectHumanRectanglesRequest()
        humans.upperBodyOnly = false
        let bodies = VNDetectHumanBodyPoseRequest()
        let hands = VNDetectHumanHandPoseRequest()
        hands.maximumHandCount = 2
        #if targetEnvironment(simulator)
        // Der Simulator hat keine Neural Engine: Dort rechnet Vision auf dem Prozessor. Auf dem iPhone bleibt alles, wie es ist.
        for request in [faces, humans, bodies, hands] as [VNRequest] { useProcessor(request) }
        #endif
        let handler = VNImageRequestHandler(cgImage: cg, orientation: orientation)
        // Gesichter und Menschen-Umrisse sind Pflicht: geht das nicht, wird nicht gesendet.
        do {
            try handler.perform([faces, humans])
        } catch {
            return .unknown
        }
        // Körperhaltung und Hände sind Zusatz: Manche Geräte (und der Simulator) haben diese Modelle nicht.
        // Fehlen sie, entscheiden Gesicht und Umriss allein, statt jedes Foto abzulehnen.
        try? handler.perform([bodies])
        try? handler.perform([hands])
        var f = Findings()
        f.faceConfidences = (faces.results ?? []).map(\.confidence)
        f.humans = (humans.results ?? []).map { (confidence: $0.confidence, area: $0.boundingBox.width * $0.boundingBox.height) }
        f.bodyConfidences = (bodies.results ?? []).map(\.confidence)
        f.handAreas = (hands.results ?? []).map { obs in
            guard let points = try? obs.recognizedPoints(.all).values.filter({ $0.confidence > 0.3 }), points.count > 5 else { return 0 }
            let xs = points.map(\.location.x), ys = points.map(\.location.y)
            return ((xs.max() ?? 0) - (xs.min() ?? 0)) * ((ys.max() ?? 0) - (ys.min() ?? 0))
        }
        return decide(f)
    }

    #if targetEnvironment(simulator)
    private static func useProcessor(_ request: VNRequest) {
        let devices = (try? request.supportedComputeStageDevices[.main]) ?? []
        for device in devices {
            if case .cpu = device { request.setComputeDevice(device, for: .main); return }
        }
    }
    #endif
}

extension CGImagePropertyOrientation {
    init(_ o: UIImage.Orientation) {
        switch o {
        case .up: self = .up
        case .down: self = .down
        case .left: self = .left
        case .right: self = .right
        case .upMirrored: self = .upMirrored
        case .downMirrored: self = .downMirrored
        case .leftMirrored: self = .leftMirrored
        case .rightMirrored: self = .rightMirrored
        @unknown default: self = .up
        }
    }
}
