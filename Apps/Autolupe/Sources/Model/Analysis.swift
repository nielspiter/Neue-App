import Foundation

/// Antwort der Auswertung für eine Station (Rezept `proxy/src/recipes/autolupe.ts`).
/// Liest tolerant: Fehlt ein Feld, gilt ein vorsichtiger Standard (nie mehr behaupten, als belegt ist).
struct StationAnalysis: Decodable, Equatable, Sendable {
    struct Item: Decodable, Equatable, Sendable {
        var location: String
        var kind: String
        var severity: String
        var confidence: String
        var reason: String
        var sellerQuestion: String
        var discountLow: Double
        var discountHigh: Double
        /// Fundstelle: Foto-Nummer ab 1 (0 = keine Angabe), Lage 0…1 von links oben.
        var photo = 0
        var spotX = 0.0
        var spotY = 0.0
        /// Arbeit, die der Betrag bezahlt; leer, wenn die Antwort sie nicht nennt.
        var work = ""
        /// Bauteil und Seite am Auto; leer bei älteren Antworten.
        var part = ""
        var side = ""

        enum CodingKeys: String, CodingKey {
            case location, kind, severity, confidence, reason, photo, work, part, side
            case spotX = "spot_x"
            case spotY = "spot_y"
            case sellerQuestion = "seller_question"
            case discountLow = "discount_low"
            case discountHigh = "discount_high"
        }

        init(location: String, kind: String, severity: String, confidence: String, reason: String,
             sellerQuestion: String, discountLow: Double, discountHigh: Double, photo: Int = 0, spotX: Double = 0, spotY: Double = 0,
             work: String = "", part: String = "", side: String = "") {
            self.location = location
            self.kind = kind
            self.severity = severity
            self.confidence = confidence
            self.reason = reason
            self.sellerQuestion = sellerQuestion
            self.discountLow = discountLow
            self.discountHigh = discountHigh
            self.photo = photo
            self.spotX = spotX
            self.spotY = spotY
            self.work = work
            self.part = part
            self.side = side
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            location = (try? c.decode(String.self, forKey: .location)) ?? ""
            kind = (try? c.decode(String.self, forKey: .kind)) ?? "other"
            severity = (try? c.decode(String.self, forKey: .severity)) ?? "minor"
            confidence = (try? c.decode(String.self, forKey: .confidence)) ?? "low"
            reason = (try? c.decode(String.self, forKey: .reason)) ?? ""
            sellerQuestion = (try? c.decode(String.self, forKey: .sellerQuestion)) ?? ""
            discountLow = (try? c.decode(Double.self, forKey: .discountLow)) ?? 0
            discountHigh = (try? c.decode(Double.self, forKey: .discountHigh)) ?? 0
            photo = (try? c.decode(Int.self, forKey: .photo)) ?? 0
            spotX = (try? c.decode(Double.self, forKey: .spotX)) ?? 0
            spotY = (try? c.decode(Double.self, forKey: .spotY)) ?? 0
            work = (try? c.decode(String.self, forKey: .work)) ?? ""
            part = (try? c.decode(String.self, forKey: .part)) ?? ""
            side = (try? c.decode(String.self, forKey: .side)) ?? ""
        }
    }

    var isVehicle: Bool
    var summary: String
    var findings: [Item]
    var treadVisible: Bool
    var treadFrontMm: Double
    var treadRearMm: Double
    var odometerVisible: Bool
    var odometerKm: Double
    var warningLights: [String]
    /// Farbe je Leuchte in derselben Reihenfolge; leer bei älteren Fassungen der KI-Anweisung.
    var warningLightColors: [String]
    /// Kennung je Leuchte (`LampKind`), ebenso.
    var warningLightKinds: [String]
    var retakeTip: String
    var answer: String
    /// Lackfarbe („blue“, „unknown“ …).
    var paintColor: String

    enum CodingKeys: String, CodingKey {
        case isVehicle = "is_vehicle"
        case summary, findings
        case treadVisible = "tread_visible"
        case treadFrontMm = "tread_front_mm"
        case treadRearMm = "tread_rear_mm"
        case odometerVisible = "odometer_visible"
        case odometerKm = "odometer_km"
        case warningLights = "warning_lights"
        case warningLightColors = "warning_light_colors"
        case warningLightKinds = "warning_light_kinds"
        case retakeTip = "retake_tip"
        case answer
        case paintColor = "paint_color"
    }

    init(isVehicle: Bool = true, summary: String = "", findings: [Item] = [], treadVisible: Bool = false,
         treadFrontMm: Double = 0, treadRearMm: Double = 0, odometerVisible: Bool = false, odometerKm: Double = 0,
         warningLights: [String] = [], warningLightColors: [String] = [], warningLightKinds: [String] = [], retakeTip: String = "", answer: String = "",
         paintColor: String = "") {
        self.isVehicle = isVehicle
        self.summary = summary
        self.findings = findings
        self.treadVisible = treadVisible
        self.treadFrontMm = treadFrontMm
        self.treadRearMm = treadRearMm
        self.odometerVisible = odometerVisible
        self.odometerKm = odometerKm
        self.warningLights = warningLights
        self.warningLightColors = warningLightColors
        self.warningLightKinds = warningLightKinds
        self.retakeTip = retakeTip
        self.answer = answer
        self.paintColor = paintColor
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isVehicle = (try? c.decode(Bool.self, forKey: .isVehicle)) ?? true
        summary = (try? c.decode(String.self, forKey: .summary)) ?? ""
        findings = (try? c.decode([Item].self, forKey: .findings)) ?? []
        treadVisible = (try? c.decode(Bool.self, forKey: .treadVisible)) ?? false
        treadFrontMm = (try? c.decode(Double.self, forKey: .treadFrontMm)) ?? 0
        treadRearMm = (try? c.decode(Double.self, forKey: .treadRearMm)) ?? 0
        odometerVisible = (try? c.decode(Bool.self, forKey: .odometerVisible)) ?? false
        odometerKm = (try? c.decode(Double.self, forKey: .odometerKm)) ?? 0
        warningLights = (try? c.decode([String].self, forKey: .warningLights)) ?? []
        warningLightColors = (try? c.decode([String].self, forKey: .warningLightColors)) ?? []
        warningLightKinds = (try? c.decode([String].self, forKey: .warningLightKinds)) ?? []
        retakeTip = (try? c.decode(String.self, forKey: .retakeTip)) ?? ""
        answer = (try? c.decode(String.self, forKey: .answer)) ?? ""
        paintColor = (try? c.decode(String.self, forKey: .paintColor)) ?? ""
    }

    /// Erkannte Farben je Leuchte. Passt die Zahl nicht, gilt keine.
    var lightColors: [String: String] { signs.compactMapValues(\.color) }

    /// Kennungen je Leuchte (`LampKind`).
    var lightKinds: [String: String] { signs.compactMapValues { $0.kind?.rawValue } }

    /// Je Name eine Leuchte. Steht derselbe Name mehrmals da, gelten die ernsteste Farbe und die ernsteste Kennung.
    private var signs: [String: LampSign] {
        let colors = warningLightColors.count == warningLights.count ? warningLightColors : []
        let kinds = warningLightKinds.count == warningLights.count ? warningLightKinds : []
        var result: [String: LampSign] = [:]
        for name in Set(warningLights) {
            let places = warningLights.indices.filter { warningLights[$0] == name }
            func known(_ list: [String], _ isKnown: (String) -> Bool) -> [String?] {
                var seen: [String?] = []
                for place in places where !list.isEmpty {
                    let value = isKnown(list[place]) ? list[place] : nil
                    if !seen.contains(value) { seen.append(value) }
                }
                return seen.isEmpty ? [nil] : seen
            }
            let all = known(colors) { ["red", "yellow", "green", "white"].contains($0) }.flatMap { color in
                known(kinds) { LampKind(rawValue: $0) != nil }.map { LampSign(name: name, color: color, kind: $0.flatMap(LampKind.init(rawValue:))) }
            }
            // Bei gleicher Stufe lieber die, die kein bloßer Hinweis ist, dann Rot, dann Gelb.
            func rank(_ sign: LampSign) -> Int {
                sign.level.rawValue * 100 + (sign.note == nil ? 10 : 0) + (["red": 3, "yellow": 2, "green": 0][sign.color ?? ""] ?? 1)
            }
            result[name] = all.max { rank($0) < rank($1) }
        }
        return result
    }

    /// Profiltiefe nur, wenn sichtbar und plausibel (0–12 mm).
    var treadFront: Double? { treadVisible && (0.1...12).contains(treadFrontMm) ? treadFrontMm : nil }
    var treadRear: Double? { treadVisible && (0.1...12).contains(treadRearMm) ? treadRearMm : nil }
    /// Kilometerstand nur, wenn abgelesen und plausibel.
    var odometer: Double? { odometerVisible && (1...2_000_000).contains(odometerKm) ? odometerKm : nil }

    /// Die Fotos reichten nicht für eine Aussage (zu dunkel, unscharf, falsche Stelle): kein „ohne Fund“.
    var isInconclusive: Bool {
        isVehicle && !retakeTip.trimmed.isEmpty && findings.isEmpty && treadFront == nil && treadRear == nil && odometer == nil
            && warningLights.isEmpty
    }

    /// Funde dieser Station für den Bericht. `photoCount` = Zahl der ausgewerteten Fotos (für die Fundstelle).
    func findings(for station: StationID, photoCount: Int = 4) -> [Finding] {
        findings.map { item in
            let hasSpot = (1...4).contains(item.photo) && item.photo <= photoCount
                && (0...1).contains(item.spotX) && (0...1).contains(item.spotY)
            let isTire = station == .tires || item.kind == "tire"
            // Aus einem Foto lässt sich kein Millimeter messen: Nennt die Antwort doch einen, steht dort „bitte nachmessen“.
            let title = isTire && TreadWording.namesMillimetres(item.location) ? T("tread.title") : item.location
            return Finding(
                station: station,
                title: title.isEmpty ? station.title : title,
                kind: item.kind,
                severity: Severity(raw: item.severity),
                confidenceRaw: item.confidence,
                reason: isTire ? TreadWording.withoutMillimetres(item.reason, fallback: T("tread.measure")) : item.reason,
                question: isTire ? TreadWording.withoutMillimetres(item.sellerQuestion, fallback: "") : item.sellerQuestion,
                discountLow: max(0, min(item.discountLow, item.discountHigh)),
                discountHigh: max(0, max(item.discountLow, item.discountHigh)),
                photoIndex: hasSpot ? item.photo - 1 : nil,
                spotX: hasSpot ? item.spotX : nil,
                spotY: hasSpot ? item.spotY : nil,
                work: item.work.trimmed.isEmpty ? nil : item.work,
                part: CarPart(rawValue: item.part)?.rawValue,
                side: CarSide(rawValue: item.side)?.rawValue
            )
        }
    }

    /// Schaltet im Kern den Demo-Modus frei, solange die Auswertung nicht eingerichtet ist. Gezeigt wird `sample(for:)`.
    static let demoJSON = Data(#"{"is_vehicle": true, "findings": []}"#.utf8)

    /// Beispiel-Ergebnis je Station in der Sprache der App, passend zum Beispielfoto. Nur der Kotflügel vorn rechts hat
    /// Beispiel-Funde; alle anderen Stationen bleiben ohne Aussage.
    static func sample(for station: StationID) -> StationAnalysis {
        guard station == .fenderFR else { return StationAnalysis(summary: T("demo.none")) }
        return StationAnalysis(findings: [DemoData.Sample.golfCrack, .golfScuffs].map(\.item), paintColor: CarPaint.white.rawValue)
    }
}

/// Reifenprofil nur in Worten, nie als Zahl aus einem Foto.
enum TreadWording {
    private static let pattern = #"\d+(?:[.,]\d+)?\s*(?:mm\b|milli)"#

    static func namesMillimetres(_ text: String) -> Bool {
        text.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil
    }

    /// Lässt nur die Sätze stehen, die keinen Millimeter-Wert nennen.
    static func withoutMillimetres(_ text: String, fallback: String) -> String {
        guard namesMillimetres(text) else { return text }
        var sentences: [String] = []
        text.enumerateSubstrings(in: text.startIndex..., options: .bySentences) { sentence, _, _, _ in
            if let sentence, !namesMillimetres(sentence) { sentences.append(sentence.trimmed) }
        }
        return sentences.isEmpty ? fallback : sentences.joined(separator: " ")
    }
}
