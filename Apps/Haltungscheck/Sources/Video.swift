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
        // Beim Halten zählt erst, was mehrere Bilder hintereinander gilt; ein einzelnes schiefes Bild ist ein Messfehler.
        if exercise == .plank { return lasting(samples, joint: key.joint)?.index }
        let candidates = samples.enumerated().compactMap { index, sample in sample.angles[key.joint].map { (index, $0) } }
        let best = key.smallest ? candidates.min { $0.1 < $1.1 } : candidates.max { $0.1 < $1.1 }
        return best?.0
    }

    /// Kleinster und größter Wert eines Winkels über die ausgewerteten Bilder.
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
    /// eine durchhängende Körperlinie irgendwo im ausgewerteten Teil, wenn sie mehrere Bilder hintereinander anhält.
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
           let lowest = lasting(samples, joint: .bodyLine)?.degrees,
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

    // MARK: Nur die Übung selbst (28.12.2026)

    /// So viele Bilder hintereinander muss ein Wert gelten, bevor er zählt.
    static let lastingFrames = 3
    /// So viele klare Wiederholungen braucht ein Urteil.
    static let neededReps = 2
    /// So lange muss eine Haltung mindestens ruhig zu sehen sein (Sekunden).
    static let neededHold = 2.0
    /// Kleinere Bewegungen sind Wackeln, keine Wiederholung.
    private static let smallestSwing = 25.0
    /// Wiederholungen, deren tiefste Punkte weiter auseinanderliegen, gehören nicht zusammen (z. B. Hocke beim Weg zum iPhone).
    private static let alikeWithin = 25.0

    /// Kleinster Winkel, der mehrere Bilder hintereinander nicht überschritten wurde, und das Bild, in dem er steht.
    static func lasting(_ samples: [FrameSample], joint: Joint) -> (index: Int, degrees: Double)? {
        let values = samples.enumerated().compactMap { index, sample in sample.angles[joint].map { (index: index, degrees: $0) } }
        guard values.count >= lastingFrames else { return nil }
        let windows = (0...(values.count - lastingFrames)).compactMap { start in
            values[start..<(start + lastingFrames)].max { $0.degrees < $1.degrees }
        }
        return windows.min { $0.degrees < $1.degrees }
    }

    /// Zahl für den Bericht. Beim Kreuzheben keine: Ob das erste Bücken nur der Griff zur Stange war oder schon eine
    /// Wiederholung von oben, ist an den Winkeln nicht zu erkennen, und eine zu viel wäre falsch.
    static func shownReps(_ part: Part, exercise: Exercise) -> Int? {
        exercise == .deadlift || part.reps == 0 ? nil : part.reps
    }

    /// Eine Wiederholung: Beginn, entscheidender Moment und Ende als Stellen in den Bildern.
    struct Rep: Equatable {
        let start: Int
        let key: Int
        let end: Int
        let degrees: Double
    }

    /// Der Teil des Videos, der zur Übung gehört, und das Bild, an dem sie beurteilt wird.
    struct Part {
        /// Nur die Bilder der Übung; Aufstellen, Aufstehen und der Weg zum iPhone fehlen.
        let samples: [FrameSample]
        /// Das gezeigte Bild.
        let shown: FrameSample
        /// Die beurteilten Winkel. Sie stammen aus dem entscheidenden Moment; hängt die Körperlinie in einem anderen Bild durch,
        /// steht deren Wert hier.
        let angles: [Joint: Double]
        /// Klare Wiederholungen; beim Halten 0.
        let reps: Int
        let start: FrameSample?
        let findings: [MotionFinding]
    }

    /// Schneidet die Übung aus dem Video heraus und beurteilt nur sie. `nil`, wenn zu wenig klar zu sehen ist.
    static func part(_ samples: [FrameSample], exercise: Exercise) -> Part? {
        let clean = withoutGlitches(samples)
        if exercise == .plank {
            guard let hold = longestLying(clean, trims: true), let first = hold.first, let last = hold.last,
                  last.time - first.time >= neededHold, let key = keyIndex(hold, exercise: exercise) else { return nil }
            return judged(hold, exercise: exercise, key: hold[key], reps: 0, start: nil)
        }
        // Liegestütz: erst die Bilder im Liegen, dann darin die Wiederholungen.
        guard let room = exercise == .pushup ? longestLying(clean, trims: false) : clean else { return nil }
        let reps = clearReps(room, exercise: exercise)
        guard reps.count >= neededReps, let first = reps.first, let last = reps.last else { return nil }
        let piece = Array(room[first.start...last.end])
        // Die mittlere Wiederholung, nicht die beste: Eine einzelne tiefere sagt nichts über die anderen. Bei gerader Zahl die flachere.
        let smallest = key(for: exercise).smallest
        let sorted = reps.sorted { $0.degrees == $1.degrees ? $0.key < $1.key : $0.degrees < $1.degrees }
        let middle = smallest ? sorted[sorted.count / 2].degrees : sorted[(sorted.count - 1) / 2].degrees
        guard let typical = sorted.first(where: { $0.degrees == middle }) else { return nil }
        return judged(piece, exercise: exercise, key: room[typical.key], reps: reps.count, start: room[typical.start])
    }

    private static func judged(_ piece: [FrameSample], exercise: Exercise, key: FrameSample, reps: Int, start: FrameSample?) -> Part {
        var key = key
        // Eine schiefe Linie nur in diesem einen Bild zählt nicht.
        if let lowest = lasting(piece, joint: .bodyLine), let here = key.angles[.bodyLine], here < lowest.degrees {
            var angles = key.angles
            angles[.bodyLine] = lowest.degrees
            key = FrameSample(time: key.time, pose: key.pose, angles: angles)
        }
        let findings = findings(exercise: exercise, key: key, samples: piece)
        var angles = key.angles
        var shown = key
        if let line = findings.first(where: { $0.joint == .bodyLine }), let lowest = lasting(piece, joint: .bodyLine),
           (key.angles[.bodyLine] ?? 180).rounded() != line.degrees {
            angles[.bodyLine] = lowest.degrees
            // Das Bild gehört zu dem Winkel, der als wichtigster benannt wird.
            let elbow = findings.first { $0.status == .fix && $0.joint != .bodyLine }
            if elbow == nil { shown = piece[lowest.index] }
        }
        return Part(samples: piece, shown: shown, angles: angles, reps: reps, start: start, findings: findings)
    }

    /// Nimmt Werte heraus, die nur in einem einzigen Bild weit neben beiden Nachbarn liegen. Verglichen wird mit den nächsten Bildern, in
    /// denen das Gelenk erkannt ist. Ein echter Umkehrpunkt bleibt: Dort bewegt sich der Winkel davor hin und danach wieder weg.
    static func withoutGlitches(_ samples: [FrameSample]) -> [FrameSample] {
        var wrong: [Int: Set<Joint>] = [:]
        for joint in Joint.allCases {
            let values = samples.enumerated().compactMap { index, sample in sample.angles[joint].map { (index: index, degrees: $0) } }
            guard values.count >= 3 else { continue }
            for place in 1..<(values.count - 1) {
                let value = values[place].degrees
                let before = values[place - 1].degrees - value, after = values[place + 1].degrees - value
                let distance = min(abs(before), abs(after))
                guard before * after > 0, distance > 15 else { continue }
                // Entfernt sich der Winkel auf beiden Seiten weiter, ist es eine schnelle Wiederholung.
                let earlier = place >= 2 ? values[place - 2].degrees - value : before * 2
                let later = place + 2 < values.count ? values[place + 2].degrees - value : after * 2
                let sign: Double = before > 0 ? 1 : -1
                let isTurn = (earlier - before) * sign > 5 && (later - after) * sign > 5
                if !isTurn || (distance > 40 && abs(before - after) < 20) { wrong[values[place].index, default: []].insert(joint) }
            }
        }
        return samples.enumerated().map { index, sample in
            guard let joints = wrong[index] else { return sample }
            return FrameSample(time: sample.time, pose: sample.pose, angles: sample.angles.filter { !joints.contains($0.key) })
        }
    }

    /// Liegt der Körper gestreckt und waagrecht? Im Vierfüßlerstand und beim Aufstehen sind die Knie gebeugt oder der Rumpf aufrecht.
    static func isLying(_ sample: FrameSample) -> Bool {
        (sample.angles[.trunkLean] ?? 90) >= 50 && (sample.angles[.knee] ?? 180) >= 140
    }

    /// Längster Abschnitt im Liegen; ein bis zwei schlecht erkannte Bilder dazwischen trennen ihn nicht.
    /// `trims`: an beiden Enden zwei Bilder weglassen, weil dort das Hinlegen und Aufstehen beginnt.
    private static func longestLying(_ samples: [FrameSample], trims: Bool) -> [FrameSample]? {
        var runs: [[Int]] = []
        for index in samples.indices where isLying(samples[index]) {
            if let last = runs.last?.last, index - last <= 3 { runs[runs.count - 1].append(index) } else { runs.append([index]) }
        }
        guard var best = runs.max(by: { $0.count < $1.count }), best.count >= 5 else { return nil }
        if trims, best.count >= 9 { best = Array(best.dropFirst(2).dropLast(2)) }
        return best.map { samples[$0] }
    }

    /// Alle klaren Wiederholungen: aus der Ausgangsstellung hinein und wieder ganz zurück, in der passenden Haltung.
    /// Am Anfang und Ende fällt weg, was deutlich anders ist als die übrigen.
    static func clearReps(_ samples: [FrameSample], exercise: Exercise) -> [Rep] {
        let all = swings(samples, exercise: exercise)
        // Größte Gruppe mit ähnlichem Endpunkt; gibt es zwei gleich große, ist nicht klar, welche die Übung ist.
        let groups: [[Rep]] = all.map { low in
            all.filter { rep in
                guard rep.degrees >= low.degrees, rep.degrees <= low.degrees + alikeWithin else { return false }
                return exercise != .deadlift || hasAlikeKnees(low, rep, in: samples)
            }
        }
        let most = groups.map(\.count).max() ?? 0
        guard most >= neededReps else { return [] }
        let largest = groups.filter { $0.count == most }
        guard let group = largest.first,
              largest.allSatisfy({ other in other.contains { group.contains($0) } }) else { return [] }
        guard let first = all.firstIndex(where: { group.contains($0) }), let last = all.lastIndex(where: { group.contains($0) }) else { return [] }
        return Array(all[first...last])
    }

    private static func swings(_ samples: [FrameSample], exercise: Exercise) -> [Rep] {
        let key = key(for: exercise)
        // Vorzeichen so, dass der entscheidende Moment immer der kleinste Wert ist.
        let sign: Double = key.smallest ? 1 : -1
        let values = samples.enumerated().compactMap { index, sample in sample.angles[key.joint].map { (index: index, value: $0 * sign) } }
        guard var high = values.first else { return [] }
        var low = high
        var turns: [(index: Int, value: Double, isLow: Bool)] = []
        var direction = 0
        for item in values {
            if direction != -1, item.value > high.value { high = item }
            if direction != 1, item.value < low.value { low = item }
            if direction != -1, high.value - item.value >= smallestSwing {
                turns.append((high.index, high.value, false))
                direction = -1
                low = item
            } else if direction != 1, item.value - low.value >= smallestSwing {
                turns.append((low.index, low.value, true))
                direction = 1
                high = item
            }
        }
        if direction == 1 { turns.append((high.index, high.value, false)) }

        return turns.indices.compactMap { place -> Rep? in
            guard turns[place].isLow, place > 0, place + 1 < turns.count else { return nil }
            let bottom = turns[place]
            let before = turns[place - 1], after = turns[place + 1]
            // Beide Enden müssen zurück in die Ausgangsstellung reichen.
            guard isRest(before.value * sign, exercise), isRest(after.value * sign, exercise) else { return nil }
            let fall = before.value - bottom.value, rise = after.value - bottom.value
            guard min(fall, rise) >= 0.6 * max(fall, rise),
                  isInPose(steady(samples, at: bottom.index), exercise, sinks: sinks(samples, from: before.index, to: bottom.index)) else { return nil }
            let inside = values.filter { $0.index >= before.index && $0.index <= after.index }
            guard exercise != .deadlift || bends(samples, from: before.index, to: bottom.index) else { return nil }
            // Ein einziges Bild unten ist noch keine klare Wiederholung.
            guard inside.filter({ $0.value <= bottom.value + 0.5 * min(fall, rise) }).count >= 2 else { return nil }
            let start = inside.last { $0.index < bottom.index && $0.value >= bottom.value + 0.9 * fall }?.index ?? before.index
            let end = inside.first { $0.index > bottom.index && $0.value >= bottom.value + 0.9 * rise }?.index ?? after.index
            return Rep(start: start, key: bottom.index, end: end, degrees: bottom.value * sign)
        }
    }

    /// Ausgangsstellung: stehend, gestreckte Arme oder beim Drücken die Stange an den Schultern. Mit Absicht großzügig.
    private static func isRest(_ degrees: Double, _ exercise: Exercise) -> Bool {
        switch exercise {
        case .squat, .lunge, .deadlift: return degrees >= 140
        case .pushup: return degrees >= 120
        case .overheadPress: return degrees <= 120
        case .plank: return false
        }
    }

    /// Das Bild mit Winkeln, die über die Nachbarbilder geglättet sind (mittlerer Wert), damit ein ungenauer Punkt nichts entscheidet.
    private static func steady(_ samples: [FrameSample], at index: Int) -> FrameSample {
        let near = samples[max(index - 1, 0)...min(index + 1, samples.count - 1)]
        let angles = Joint.allCases.reduce(into: [Joint: Double]()) { result, joint in
            let sorted = near.compactMap { $0.angles[joint] }.sorted()
            if !sorted.isEmpty { result[joint] = sorted[sorted.count / 2] }
        }
        return FrameSample(time: samples[index].time, pose: samples[index].pose, angles: angles)
    }

    /// Beugt sich der Rumpf beim Kreuzheben erst in dieser Bewegung nach vorn? Wer vorgebeugt geht, ist es vorher schon (K19).
    /// Fehlt ein Winkel, entscheidet nur die Haltung.
    private static func bends(_ samples: [FrameSample], from start: Int, to bottom: Int) -> Bool {
        guard let before = steady(samples, at: start).angles[.trunkLean],
              let lean = steady(samples, at: bottom).angles[.trunkLean] else { return true }
        return lean - before >= 12
    }

    /// Hocke oder Hebung (K18)? Beim Kreuzheben kann beides gleich viel Hüfte zeigen, die Knie sind aber verschieden tief gebeugt.
    private static func hasAlikeKnees(_ one: Rep, _ other: Rep, in samples: [FrameSample]) -> Bool {
        guard let first = steady(samples, at: one.key).angles[.knee], let second = steady(samples, at: other.key).angles[.knee] else { return true }
        return abs(first - second) <= alikeWithin
    }

    /// Sinkt das Becken seit Beginn der Wiederholung um mindestens 8 % der Beinhöhe (Hüfte bis Knöchel im Bild)? Beim Gehen wippt es nur
    /// um wenige Zentimeter. Fehlen die Punkte, ist es nicht belegt.
    private static func sinks(_ samples: [FrameSample], from start: Int, to bottom: Int) -> Bool {
        /// Höhe im Bild (nach unten größer), über die Nachbarbilder geglättet.
        func height(_ point: (BodyPose) -> PosePoint?, at index: Int) -> Double? {
            let near = samples[max(index - 1, 0)...min(index + 1, samples.count - 1)].compactMap { point($0.pose)?.y }.sorted()
            return near.isEmpty ? nil : near[near.count / 2]
        }
        guard let high = height({ $0.hip }, at: start), let low = height({ $0.hip }, at: bottom),
              let floor = height({ $0.ankle }, at: start), floor > high else { return false }
        return low - high >= 0.08 * (floor - high)
    }

    /// Passt die Haltung im entscheidenden Moment zur Übung? Gehen beugt die Knie und die Hüfte nur wenig; beim Bücken nach dem
    /// iPhone sind beim Kreuzheben die Knie viel zu tief; hängende Arme sind kein Drücken.
    /// Ausfallschritt: Ist das hintere Bein näher an der Kamera, bleibt seine Hüfte fast gestreckt, dafür ist das Knie tief gebeugt.
    /// Eine zu flache oder halbe Wiederholung muss durchkommen, sonst erfährt niemand davon; die Grenzen trennen nur von anderen Bewegungen.
    private static func isInPose(_ sample: FrameSample, _ exercise: Exercise, sinks: Bool) -> Bool {
        switch exercise {
        case .squat, .lunge:
            let hip = sample.angles[.hip] ?? 180, knee = sample.angles[.knee] ?? 180
            // Beugt sich das Knie wenig, muss sich die Hüfte etwa gleich weit mitbeugen; im Schritt bleibt sie deutlich gestreckter.
            // Bei aufrechtem Rumpf bleibt sie das auch in einer flachen Kniebeuge; dann zählt, dass das Becken sinkt.
            let isBent = exercise == .lunge && knee <= 110 || hip <= (knee <= 110 ? 145 : min(145, knee + 15))
            return (isBent || sinks) && (sample.angles[.trunkLean] ?? 0) <= 75
        case .deadlift:
            let hip = sample.angles[.hip] ?? 180, lean = sample.angles[.trunkLean] ?? 0
            // Halbe Hebung: Die Hüfte bleibt weit offen, aber der Rumpf ist vorgeneigt, anders als beim Gehen.
            return (sample.angles[.knee] ?? 180) >= 65 && (hip <= 130 || hip <= 150 && lean >= 18)
        case .overheadPress: return (sample.angles[.shoulder] ?? 180) >= 75
        case .pushup, .plank: return isLying(sample)
        }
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
        /// Nur der Teil mit der Übung (`MotionRules.part`).
        let part: MotionRules.Part
        /// Bild zu `part.shown`.
        let keyImage: UIImage
        let aspect: Double
        /// Bild zu `part.start`.
        var startImage: UIImage?
    }

    enum Failure: Error {
        case unreadable
        case tooFewFrames
        /// Person erkannt, aber zu wenige klare Wiederholungen für ein Urteil.
        case unclear
    }

    /// Nur so viele Sekunden vom Anfang werden ausgewertet; der Bericht sagt das dazu.
    static let longest = 20.0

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
        let length = min(duration, longest)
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
        guard MotionRules.isUsable(samples, exercise: exercise) else { throw Failure.tooFewFrames }
        guard let part = MotionRules.part(samples, exercise: exercise) else { throw Failure.unclear }
        let keyFrame = try await generator.image(at: CMTime(seconds: part.shown.time, preferredTimescale: 600))
        var output = Output(part: part, keyImage: UIImage(cgImage: keyFrame.image), aspect: aspect)
        if let start = part.start,
           let frame = try? await generator.image(at: CMTime(seconds: start.time, preferredTimescale: 600)) {
            output.startImage = UIImage(cgImage: frame.image)
        }
        return output
    }
}
