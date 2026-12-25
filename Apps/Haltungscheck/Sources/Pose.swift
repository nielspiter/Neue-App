import UIKit
import Vision

/// Ein Gelenkpunkt im Foto, 0 bis 1, Ursprung oben links.
struct PosePoint: Codable, Equatable {
    var x: Double
    var y: Double
}

/// Gelenkpunkte einer Körperseite (die der Kamera zugewandte), auf dem iPhone erkannt.
struct BodyPose: Codable, Equatable {
    var head: PosePoint?
    var shoulder: PosePoint?
    var elbow: PosePoint?
    var wrist: PosePoint?
    var hip: PosePoint?
    var knee: PosePoint?
    var ankle: PosePoint?

    /// Linien des Skeletts zum Zeichnen.
    var bones: [(PosePoint, PosePoint)] {
        let pairs: [(PosePoint?, PosePoint?)] = [
            (head, shoulder), (shoulder, elbow), (elbow, wrist), (shoulder, hip), (hip, knee), (knee, ankle)
        ]
        return pairs.compactMap { pair in
            guard let a = pair.0, let b = pair.1 else { return nil }
            return (a, b)
        }
    }

    /// Wo die Beschriftung eines Winkels im Bild steht.
    func anchor(for joint: Joint) -> PosePoint? {
        switch joint {
        case .knee: return knee
        case .hip, .bodyLine: return hip
        case .elbow: return elbow
        case .shoulder, .trunkLean: return shoulder
        }
    }

    var jointCount: Int {
        [head, shoulder, elbow, wrist, hip, knee, ankle].compactMap { $0 }.count
    }
}

/// Reine Winkel-Rechnung (testbar ohne Foto).
enum AngleMath {
    /// Innerer Winkel bei `vertex` zwischen den Strecken zu `a` und `c`, in Grad (0 bis 180).
    /// `aspect` = Bildbreite / Bildhöhe, damit Punkte in einem nicht quadratischen Bild richtig verglichen werden.
    static func angle(at vertex: PosePoint, _ a: PosePoint, _ c: PosePoint, aspect: Double = 1) -> Double {
        let v1 = (x: (a.x - vertex.x) * aspect, y: a.y - vertex.y)
        let v2 = (x: (c.x - vertex.x) * aspect, y: c.y - vertex.y)
        let len1 = (v1.x * v1.x + v1.y * v1.y).squareRoot()
        let len2 = (v2.x * v2.x + v2.y * v2.y).squareRoot()
        guard len1 > 0, len2 > 0 else { return 0 }
        let cos = max(-1, min(1, (v1.x * v2.x + v1.y * v2.y) / (len1 * len2)))
        return acos(cos) * 180 / .pi
    }

    /// Neigung der Strecke Hüfte → Schulter gegenüber der Senkrechten, in Grad (0 = aufrecht).
    static func leanFromVertical(hip: PosePoint, shoulder: PosePoint, aspect: Double = 1) -> Double {
        let up = PosePoint(x: hip.x, y: hip.y - 1)
        return angle(at: hip, shoulder, up, aspect: aspect)
    }

    /// Alle Winkel, die sich aus den erkannten Punkten berechnen lassen.
    static func measure(_ pose: BodyPose, aspect: Double) -> [Joint: Double] {
        var result: [Joint: Double] = [:]
        if let hip = pose.hip, let knee = pose.knee, let ankle = pose.ankle {
            result[.knee] = angle(at: knee, hip, ankle, aspect: aspect)
        }
        if let shoulder = pose.shoulder, let hip = pose.hip, let knee = pose.knee {
            result[.hip] = angle(at: hip, shoulder, knee, aspect: aspect)
        }
        if let shoulder = pose.shoulder, let elbow = pose.elbow, let wrist = pose.wrist {
            result[.elbow] = angle(at: elbow, shoulder, wrist, aspect: aspect)
        }
        if let shoulder = pose.shoulder, let elbow = pose.elbow, let hip = pose.hip {
            result[.shoulder] = angle(at: shoulder, hip, elbow, aspect: aspect)
        }
        if let shoulder = pose.shoulder, let hip = pose.hip {
            result[.trunkLean] = leanFromVertical(hip: hip, shoulder: shoulder, aspect: aspect)
        }
        if let shoulder = pose.shoulder, let hip = pose.hip, let ankle = pose.ankle {
            result[.bodyLine] = angle(at: hip, shoulder, ankle, aspect: aspect)
        }
        return result
    }
}

/// Erkennt die Körperhaltung direkt auf dem iPhone (Apple Vision). Nichts davon verlässt das Gerät.
enum PoseDetector {
    struct Detection {
        let pose: BodyPose
        let aspect: Double
    }

    static func detect(_ image: UIImage) async -> Detection? {
        await Task.detached(priority: .userInitiated) { detectNow(image) }.value
    }

    private static func detectNow(_ image: UIImage) -> Detection? {
        let upright = uprightCopy(image, maxSide: 1280)
        guard let cgImage = upright.cgImage else { return nil }
        return detect(cgImage: cgImage)
    }

    /// Erkennung auf einem aufrechten Einzelbild (auch für Video-Standbilder). Läuft synchron, nicht im Hauptstrang aufrufen.
    static func detect(cgImage: CGImage) -> Detection? {
        guard cgImage.height > 0 else { return nil }
        let request = VNDetectHumanBodyPoseRequest()
        let handler = VNImageRequestHandler(cgImage: cgImage, orientation: .up)
        do {
            try handler.perform([request])
        } catch {
            return nil
        }
        guard let observation = request.results?.first,
              let points = try? observation.recognizedPoints(.all) else { return nil }

        func point(_ name: VNHumanBodyPoseObservation.JointName) -> (PosePoint, Float)? {
            guard let p = points[name], p.confidence > 0.25 else { return nil }
            return (PosePoint(x: Double(p.location.x), y: 1 - Double(p.location.y)), p.confidence)
        }

        let left: [VNHumanBodyPoseObservation.JointName] = [.leftShoulder, .leftElbow, .leftWrist, .leftHip, .leftKnee, .leftAnkle]
        let right: [VNHumanBodyPoseObservation.JointName] = [.rightShoulder, .rightElbow, .rightWrist, .rightHip, .rightKnee, .rightAnkle]
        let leftScore = left.compactMap { point($0)?.1 }.reduce(0, +)
        let rightScore = right.compactMap { point($0)?.1 }.reduce(0, +)
        let side = leftScore >= rightScore ? left : right

        let pose = BodyPose(
            head: point(.nose)?.0 ?? point(.neck)?.0,
            shoulder: point(side[0])?.0,
            elbow: point(side[1])?.0,
            wrist: point(side[2])?.0,
            hip: point(side[3])?.0,
            knee: point(side[4])?.0,
            ankle: point(side[5])?.0
        )
        guard pose.jointCount >= 4 else { return nil }
        return Detection(pose: pose, aspect: Double(cgImage.width) / Double(cgImage.height))
    }

    /// Kopie in aufrechter Ausrichtung (Kamerafotos sind oft gedreht gespeichert).
    private static func uprightCopy(_ image: UIImage, maxSide: CGFloat) -> UIImage {
        let longest = max(image.size.width, image.size.height)
        let scale = longest > maxSide ? maxSide / longest : 1
        let size = CGSize(width: (image.size.width * scale).rounded(), height: (image.size.height * scale).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}
