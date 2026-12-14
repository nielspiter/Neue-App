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

        enum CodingKeys: String, CodingKey {
            case location, kind, severity, confidence, reason
            case sellerQuestion = "seller_question"
            case discountLow = "discount_low"
            case discountHigh = "discount_high"
        }

        init(location: String, kind: String, severity: String, confidence: String, reason: String,
             sellerQuestion: String, discountLow: Double, discountHigh: Double) {
            self.location = location
            self.kind = kind
            self.severity = severity
            self.confidence = confidence
            self.reason = reason
            self.sellerQuestion = sellerQuestion
            self.discountLow = discountLow
            self.discountHigh = discountHigh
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

    /// Befunde dieser Station für den Bericht.
    func findings(for station: StationID) -> [Finding] {
        findings.map { item in
            Finding(
                station: station,
                title: item.location.isEmpty ? station.title : item.location,
                kind: item.kind,
                severity: Severity(raw: item.severity),
                confidenceRaw: item.confidence,
                reason: item.reason,
                question: item.sellerQuestion,
                discountLow: max(0, min(item.discountLow, item.discountHigh)),
                discountHigh: max(0, max(item.discountLow, item.discountHigh))
            )
        }
    }

    /// Beispiel-Ergebnis, solange die Auswertung nicht eingerichtet ist (Demo-Modus, sichtbar als Beispiel markiert).
    static let demoJSON = Data("""
    {"is_vehicle": true,
     "summary": "Lack am Kotflügel wirkt im Gegenlicht etwas heller als die Tür.",
     "findings": [{"location": "Lack Kotflügel vorn rechts weicht ab", "kind": "paint", "severity": "major",
       "confidence": "medium", "reason": "Im Gegenlicht heller als die Tür, feinere Oberfläche – wahrscheinlich nachlackiert.",
       "seller_question": "Wurde der Kotflügel vorn rechts lackiert oder getauscht? Gibt es eine Rechnung?",
       "discount_low": 200, "discount_high": 300}],
     "tread_visible": false, "tread_front_mm": 0, "tread_rear_mm": 0,
     "odometer_visible": false, "odometer_km": 0, "warning_lights": [], "retake_tip": "", "answer": ""}
    """.utf8)
}
