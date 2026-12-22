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

        enum CodingKeys: String, CodingKey {
            case location, kind, severity, confidence, reason, photo
            case spotX = "spot_x"
            case spotY = "spot_y"
            case sellerQuestion = "seller_question"
            case discountLow = "discount_low"
            case discountHigh = "discount_high"
        }

        init(location: String, kind: String, severity: String, confidence: String, reason: String,
             sellerQuestion: String, discountLow: Double, discountHigh: Double, photo: Int = 0, spotX: Double = 0, spotY: Double = 0) {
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
    var retakeTip: String
    var answer: String

    enum CodingKeys: String, CodingKey {
        case isVehicle = "is_vehicle"
        case summary, findings
        case treadVisible = "tread_visible"
        case treadFrontMm = "tread_front_mm"
        case treadRearMm = "tread_rear_mm"
        case odometerVisible = "odometer_visible"
        case odometerKm = "odometer_km"
        case warningLights = "warning_lights"
        case retakeTip = "retake_tip"
        case answer
    }

    init(isVehicle: Bool = true, summary: String = "", findings: [Item] = [], treadVisible: Bool = false,
         treadFrontMm: Double = 0, treadRearMm: Double = 0, odometerVisible: Bool = false, odometerKm: Double = 0,
         warningLights: [String] = [], retakeTip: String = "", answer: String = "") {
        self.isVehicle = isVehicle
        self.summary = summary
        self.findings = findings
        self.treadVisible = treadVisible
        self.treadFrontMm = treadFrontMm
        self.treadRearMm = treadRearMm
        self.odometerVisible = odometerVisible
        self.odometerKm = odometerKm
        self.warningLights = warningLights
        self.retakeTip = retakeTip
        self.answer = answer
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
        retakeTip = (try? c.decode(String.self, forKey: .retakeTip)) ?? ""
        answer = (try? c.decode(String.self, forKey: .answer)) ?? ""
    }

    /// Profiltiefe nur, wenn sichtbar und plausibel (0–12 mm).
    var treadFront: Double? { treadVisible && (0.1...12).contains(treadFrontMm) ? treadFrontMm : nil }
    var treadRear: Double? { treadVisible && (0.1...12).contains(treadRearMm) ? treadRearMm : nil }
    /// Kilometerstand nur, wenn abgelesen und plausibel.
    var odometer: Double? { odometerVisible && (1...2_000_000).contains(odometerKm) ? odometerKm : nil }

    /// Die Fotos reichten nicht für eine Aussage (zu dunkel, unscharf, falsche Stelle): kein „ohne Befund“.
    var isInconclusive: Bool {
        isVehicle && !retakeTip.trimmed.isEmpty && findings.isEmpty && treadFront == nil && treadRear == nil && odometer == nil
            && warningLights.isEmpty
    }

    /// Befunde dieser Station für den Bericht. `photoCount` = Zahl der ausgewerteten Fotos (für die Fundstelle).
    func findings(for station: StationID, photoCount: Int = 4) -> [Finding] {
        findings.map { item in
            let hasSpot = (1...4).contains(item.photo) && item.photo <= photoCount
                && (0...1).contains(item.spotX) && (0...1).contains(item.spotY)
            return Finding(
                station: station,
                title: item.location.isEmpty ? station.title : item.location,
                kind: item.kind,
                severity: Severity(raw: item.severity),
                confidenceRaw: item.confidence,
                reason: item.reason,
                question: item.sellerQuestion,
                discountLow: max(0, min(item.discountLow, item.discountHigh)),
                discountHigh: max(0, max(item.discountLow, item.discountHigh)),
                photoIndex: hasSpot ? item.photo - 1 : nil,
                spotX: hasSpot ? item.spotX : nil,
                spotY: hasSpot ? item.spotY : nil
            )
        }
    }

    /// Schaltet im Kern den Demo-Modus frei, solange die Auswertung nicht eingerichtet ist. Gezeigt wird `sample(for:)`.
    static let demoJSON = Data(#"{"is_vehicle": true, "findings": []}"#.utf8)

    /// Beispiel-Ergebnis je Station in der Sprache der App, passend zum Beispielfoto. Nur der Kotflügel vorn rechts hat
    /// Beispiel-Befunde; alle anderen Stationen bleiben ohne Aussage.
    static func sample(for station: StationID) -> StationAnalysis {
        guard station == .fenderFR else { return StationAnalysis(summary: T("demo.none")) }
        func item(_ n: Int, _ kind: String, _ severity: String, _ confidence: String, _ low: Double, _ high: Double,
                  _ x: Double, _ y: Double) -> Item {
            Item(location: T("demo.\(n).t"), kind: kind, severity: severity, confidence: confidence, reason: T("demo.\(n).r"),
                 sellerQuestion: T("demo.\(n).q"), discountLow: low, discountHigh: high, photo: 1, spotX: x, spotY: y)
        }
        return StationAnalysis(findings: [
            item(6, "dent", "major", "high", 200, 400, SampleSpot.dent.x, SampleSpot.dent.y),
            item(10, "scratch", "minor", "high", 50, 150, SampleSpot.scratch.x, SampleSpot.scratch.y),
            item(1, "paint", "minor", "low", 0, 300, SampleSpot.paint.x, SampleSpot.paint.y),
        ])
    }

    /// Lage der Stellen auf dem Beispielfoto `demo-scan.jpg` (0…1).
    enum SampleSpot {
        static let dent = CGPoint(x: 0.662, y: 0.33)
        static let scratch = CGPoint(x: 0.241, y: 0.476)
        static let paint = CGPoint(x: 0.812, y: 0.422)
    }
}
