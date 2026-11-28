import SwiftUI
import AVFoundation
import CoreTransferable
import UniformTypeIdentifiers

/// Ein aus der Mediathek gewähltes Video, als Kopie im temporären Ordner der App.
struct PickedMovie: Transferable, Identifiable {
    let url: URL
    var id: URL { url }

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { movie in
            SentTransferredFile(movie.url)
        } importing: { received in
            let ext = received.file.pathExtension.isEmpty ? "mov" : received.file.pathExtension
            let copy = FileManager.default.temporaryDirectory.appendingPathComponent("haltungscheck-\(UUID().uuidString).\(ext)")
            try FileManager.default.copyItem(at: received.file, to: copy)
            return PickedMovie(url: copy)
        }
    }
}

/// Ein ausgewertetes Standbild aus dem Video.
struct FrameSample: Equatable {
    let time: Double
    let pose: BodyPose
    let angles: [Joint: Double]
}

/// Was die Video-Auswertung findet (alles auf dem iPhone gemessen).
struct MotionFinding: Identifiable, Equatable {
    var id: String { code }
    let code: String
    let joint: Joint
    let degrees: Double
    let check: AngleCheck?
    let status: AngleStatus
    /// `true` = Winkel liegt über dem Zielbereich.
    let above: Bool
}

/// Regeln für die Video-Auswertung (rein rechnerisch, testbar ohne Video).
enum MotionRules {
    /// Die Schlüssel-Position je Übung: welcher Winkel, und ob sein kleinster (sonst größter) Wert gesucht wird.
    static func key(for exercise: Exercise) -> (joint: Joint, smallest: Bool) {
        switch exercise {
        case .squat, .lunge: return (.knee, true)
        case .deadlift: return (.hip, true)
        case .pushup: return (.elbow, true)
        case .plank: return (.bodyLine, true)
        case .overheadPress: return (.elbow, false)
        }
    }

    /// Index des Standbilds in der Schlüssel-Position (z. B. tiefster Punkt der Kniebeuge).
    static func keyIndex(_ samples: [FrameSample], exercise: Exercise) -> Int? {
        let key = key(for: exercise)
        let candidates = samples.enumerated().compactMap { index, sample in sample.angles[key.joint].map { (index, $0) } }
        let best = key.smallest ? candidates.min { $0.1 < $1.1 } : candidates.max { $0.1 < $1.1 }
        return best?.0
    }

    /// Kleinster und größter Wert eines Winkels über das ganze Video.
    static func range(_ samples: [FrameSample], joint: Joint) -> ClosedRange<Double>? {
        let values = samples.compactMap { $0.angles[joint] }
        guard let low = values.min(), let high = values.max() else { return nil }
        return low...high
    }

    /// Zählt Wiederholungen am Schlüssel-Winkel: ein Wechsel von "oben" nach "unten" und zurück.
    /// Gezählt wird nur, wenn sich der Winkel um mindestens 25 Grad bewegt.
    static func reps(_ values: [Double], smallest: Bool) -> Int {
        guard let low = values.min(), let high = values.max(), high - low >= 25 else { return 0 }
        let span = high - low
        let lowZone = low + span * 0.3
        let highZone = high - span * 0.3
        var count = 0
        var inKeyZone = false
        for value in values {
            let atKey = smallest ? value <= lowZone : value >= highZone
            let atRest = smallest ? value >= highZone : value <= lowZone
            if atKey, !inKeyZone {
                inKeyZone = true
            } else if atRest, inKeyZone {
                inKeyZone = false
                count += 1
            }
        }
        // Eine letzte Wiederholung, die im Video unten endet, zählt mit.
        return inKeyZone ? count + 1 : count
    }

    /// Winkel der Schlüssel-Position außerhalb des Zielbereichs, dazu bei Liegestütz und Unterarmstütz
    /// eine durchhängende Körperlinie irgendwo im Video.
    static func findings(exercise: Exercise, key: FrameSample, samples: [FrameSample]) -> [MotionFinding] {
        var result: [MotionFinding] = []
        for check in exercise.checks {
            guard let value = key.angles[check.joint] else { continue }
            let status = check.status(for: value)
            guard status != .ok else { continue }
            let above = value > check.target.upperBound
            result.append(MotionFinding(code: "angle_\(check.joint.rawValue)_\(above ? "high" : "low")", joint: check.joint,
                                        degrees: value.rounded(), check: check, status: status, above: above))
        }
        if [.pushup, .plank].contains(exercise), let check = exercise.check(for: .bodyLine),
           let lowest = range(samples, joint: .bodyLine)?.lowerBound,
           check.status(for: lowest) == .fix, !result.contains(where: { $0.joint == .bodyLine }) {
            result.append(MotionFinding(code: "angle_body_line_low", joint: .bodyLine, degrees: lowest.rounded(), check: check,
                                        status: .fix, above: false))
        }
        return result.sorted { $0.status > $1.status }
    }

    /// Startposition vor dem entscheidenden Moment: das Standbild davor, das am weitesten davon entfernt ist
    /// (z. B. oben stehend vor dem tiefsten Punkt). Bei Haltungen wie dem Unterarmstütz gibt es keine.
    static func startIndex(_ samples: [FrameSample], exercise: Exercise, keyIndex: Int) -> Int? {
        guard exercise != .plank, keyIndex > 0 else { return nil }
        let key = key(for: exercise)
        guard let keyValue = samples[keyIndex].angles[key.joint] else { return nil }
        let best = samples[..<keyIndex].enumerated()
            .compactMap { index, sample in sample.angles[key.joint].map { (index, abs($0 - keyValue)) } }
            .max { $0.1 < $1.1 }
        guard let best, best.1 >= 25 else { return nil }
        return best.0
    }

    /// Genug erkannt? Mindestens fünf Standbilder mit dem Schlüssel-Winkel.
    static func isUsable(_ samples: [FrameSample], exercise: Exercise) -> Bool {
        samples.filter { $0.angles[key(for: exercise).joint] != nil }.count >= 5
    }
}

/// Wertet ein Video auf dem iPhone aus: Standbilder alle paar Zehntelsekunden, Gelenkpunkte je Bild.
/// Das Video verlässt das Gerät nicht.
enum VideoAnalyzer {
    struct Output {
        let samples: [FrameSample]
        let keySample: FrameSample
        let keyImage: UIImage
        let aspect: Double
        var startSample: FrameSample?
        var startImage: UIImage?
    }

    enum Failure: Error {
        case unreadable
        case tooFewFrames
    }

    /// Höchstens die ersten 20 Sekunden, etwa 80 Standbilder.
    static func analyze(url: URL, exercise: Exercise) async throws -> Output {
        try await Task.detached(priority: .userInitiated) {
            try await run(url: url, exercise: exercise)
        }.value
    }

    private static func run(url: URL, exercise: Exercise) async throws -> Output {
        let asset = AVURLAsset(url: url)
        guard let duration = try? await asset.load(.duration).seconds, duration.isFinite, duration > 0 else {
            throw Failure.unreadable
        }
        let length = min(duration, 20)
        let step = max(length / 80, 0.08)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 720, height: 720)
        let tolerance = CMTime(value: 1, timescale: 30)
        generator.requestedTimeToleranceBefore = tolerance
        generator.requestedTimeToleranceAfter = tolerance

        var samples: [FrameSample] = []
        var aspect = 0.75
        var time = 0.0
        while time < length {
            try Task.checkCancellation()
            if let frame = try? await generator.image(at: CMTime(seconds: time, preferredTimescale: 600)),
               let detection = PoseDetector.detect(cgImage: frame.image) {
                aspect = detection.aspect
                samples.append(FrameSample(time: time, pose: detection.pose,
                                           angles: AngleMath.measure(detection.pose, aspect: detection.aspect)))
            }
            time += step
        }
        guard MotionRules.isUsable(samples, exercise: exercise),
              let index = MotionRules.keyIndex(samples, exercise: exercise) else {
            throw Failure.tooFewFrames
        }
        let key = samples[index]
        let keyFrame = try await generator.image(at: CMTime(seconds: key.time, preferredTimescale: 600))
        var output = Output(samples: samples, keySample: key, keyImage: UIImage(cgImage: keyFrame.image), aspect: aspect)
        if let start = MotionRules.startIndex(samples, exercise: exercise, keyIndex: index),
           let frame = try? await generator.image(at: CMTime(seconds: samples[start].time, preferredTimescale: 600)) {
            output.startSample = samples[start]
            output.startImage = UIImage(cgImage: frame.image)
        }
        return output
    }
}
