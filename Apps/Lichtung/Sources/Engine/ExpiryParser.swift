import Foundation

/// Art eines Screenshots, die ein Ablaufdatum haben kann.
enum ScreenshotKind: String, Codable, CaseIterable, Sendable {
    case boardingPass, ticket, parcelCode, oneTimeCode, voucher, reservation, other
}

/// Ergebnis der Ablauf-Prüfung eines Screenshots (alles auf dem Gerät, aus erkanntem Text).
struct ExpiryFinding: Equatable, Sendable {
    let kind: ScreenshotKind
    /// Der Tag, ab dem der Screenshot als erledigt gilt.
    let expiresOn: Date
    /// true, wenn ein Datum im Bild gelesen wurde; false = Faustregel aus Art + Aufnahmedatum.
    let dateFromText: Bool
    /// 0…1, wird als Sicherheitsstufe angezeigt.
    let confidence: Double

    func isExpired(now: Date, calendar: Calendar = .current) -> Bool {
        calendar.startOfDay(for: now) > calendar.startOfDay(for: expiresOn)
    }
}

/// Liest aus dem Text eines Screenshots Art und Datum und entscheidet, ob er abgelaufen ist.
/// Reine Logik ohne Vision, damit sie getestet werden kann. Sprachen: DE, EN, FR, ES, IT, PT, NL, PL.
enum ExpiryParser {

    // MARK: Art erkennen

    private static let keywords: [(ScreenshotKind, [String])] = [
        (.oneTimeCode, ["bestätigungscode", "verification code", "einmalcode", "sicherheitscode", "code de vérification",
                        "código de verificación", "codice di verifica", "código de verificação", "verificatiecode",
                        "kod weryfikacyjny", "one-time", "otp", "tan:"]),
        (.boardingPass, ["boarding", "bordkarte", "carte d'embarquement", "tarjeta de embarque", "carta d'imbarco",
                         "cartão de embarque", "instapkaart", "karta pokładowa", "gate", "flug ", "flight", "vol ", "vuelo", "volo "]),
        (.parcelCode, ["abholcode", "abholung", "paketshop", "packstation", "sendungsnummer", "pickup code", "tracking",
                       "point relais", "code de retrait", "código de recogida", "codice di ritiro", "afhaalcode", "kod odbioru", "paczkomat"]),
        (.voucher, ["gutschein", "coupon", "voucher", "rabatt", "bon de réduction", "cupón", "buono", "cupão", "kortingscode", "kupon"]),
        (.reservation, ["reservierung", "reservation", "réservation", "reserva", "prenotazione", "reservering", "rezerwacja",
                        "check-in", "buchungsnummer", "booking"]),
        (.ticket, ["ticket", "eintrittskarte", "einlass", "konzert", "admission", "billet", "entrada", "biglietto", "bilhete",
                   "toegangsbewijs", "bilet", "fahrkarte", "zugbindung", "sitzplatz", "seat"]),
    ]

    static func classify(_ text: String) -> ScreenshotKind {
        let t = " " + text.lowercased() + " "
        var best: (ScreenshotKind, Int) = (.other, 0)
        for (kind, words) in keywords {
            let hits = words.reduce(0) { $0 + (t.contains($1) ? 1 : 0) }
            if hits > best.1 { best = (kind, hits) }
        }
        return best.0
    }

    // MARK: Daten lesen

    private static let months: [String: Int] = {
        let lists: [[String]] = [
            ["jan", "feb", "mär|mar|maa|mrt", "apr|avr|abr", "mai|may|mag|mei|maj", "jun|giu|cze", "jul|juil|lug|lip",
             "aug|aoû|ago|sie", "sep|set|wrz", "okt|oct|ott|out|paź|paz", "nov|lis", "dez|dec|déc|dic|gru"],
        ]
        var m: [String: Int] = [:]
        for (i, alts) in lists[0].enumerated() { for a in alts.split(separator: "|") { m[String(a)] = i + 1 } }
        // häufige polnische/portugiesische/spanische Monatsanfänge
        for (k, v) in ["sty": 1, "lut": 2, "ene": 1, "fev": 2, "fév": 2, "gen": 1, "kwi": 4, "maio": 5, "mar": 3, "lis": 11, "juin": 6, "juil": 7] { m[k] = v }
        return m
    }()

    /// Alle Daten im Text. Jahr fehlt → Jahr der Aufnahme (liegt das Datum dann > 60 Tage davor, das Folgejahr).
    static func dates(in text: String, captured: Date, calendar: Calendar) -> [Date] {
        var result: [Date] = []
        let ns = text as NSString
        let capYear = calendar.component(.year, from: captured)

        func add(_ d: Int, _ mo: Int, _ y: Int?) {
            guard (1...31).contains(d), (1...12).contains(mo) else { return }
            var year = y ?? capYear
            if year < 100 { year += 2000 }
            guard (2000...2100).contains(year),
                  var date = calendar.date(from: DateComponents(year: year, month: mo, day: d)) else { return }
            if y == nil, date < calendar.date(byAdding: .day, value: -60, to: captured)! {
                date = calendar.date(byAdding: .year, value: 1, to: date)!
            }
            result.append(date)
        }

        // 2026-11-03
        for m in matches(#"\b(20\d{2})-(\d{1,2})-(\d{1,2})\b"#, ns) {
            add(int(ns, m, 3), int(ns, m, 2), int(ns, m, 1))
        }
        // 03.11.2026 · 3.11.26 · 3.11. · 03/11/2026 · 3-11-2026
        for m in matches(#"(?<![\d.:/-])(\d{1,2})([./-])(\d{1,2})(?:\2(\d{2,4}))?(?![\d:])"#, ns) {
            let a = int(ns, m, 1), b = int(ns, m, 3)
            let sep = ns.substring(with: m.range(at: 2))
            let y: Int? = m.range(at: 4).location == NSNotFound ? nil : int(ns, m, 4)
            if y == nil && sep != "." { continue } // „3/11“ ohne Jahr ist zu unsicher (Bruch, Uhrzeit)
            if sep == "/" && a <= 12 && b > 12 { add(b, a, y) } else { add(a, b, y) }
        }
        // 3. November 2026 · 12 May 2025 · 12 mai · May 12, 2025
        let low = text.lowercased() as NSString
        for m in matches(#"\b(\d{1,2})\.?\s+(?:de\s+)?([a-zäöüéèûçóńźś]{3,})\.?(?:\s+(?:de\s+)?(\d{4}))?"#, low) {
            if let mo = month(low.substring(with: m.range(at: 2))) {
                add(int(low, m, 1), mo, m.range(at: 3).location == NSNotFound ? nil : int(low, m, 3))
            }
        }
        for m in matches(#"\b([a-z]{3,})\.?\s+(\d{1,2}),?\s+(\d{4})\b"#, low) {
            if let mo = month(low.substring(with: m.range(at: 1))) { add(int(low, m, 2), mo, int(low, m, 3)) }
        }
        return result
    }

    private static func month(_ word: String) -> Int? {
        for len in stride(from: min(4, word.count), through: 3, by: -1) {
            if let v = months[String(word.prefix(len))] { return v }
        }
        return nil
    }

    private static let validUntil = ["gültig bis", "valid until", "expires", "ablauf", "valable jusqu", "válido hasta",
                                     "valido fino", "válido até", "geldig tot", "ważny do", "einlösbar bis"]

    // MARK: Entscheidung

    /// nil = kein Vorschlag (kein bekannter Typ und kein „gültig bis“).
    static func evaluate(text: String, captured: Date, calendar: Calendar = .current) -> ExpiryFinding? {
        let kind = classify(text)
        let found = dates(in: text, captured: captured, calendar: calendar)
        let hasValidUntil = validUntil.contains { text.lowercased().contains($0) }

        if kind == .other {
            guard hasValidUntil, let last = found.max() else { return nil }
            return ExpiryFinding(kind: .other, expiresOn: last, dateFromText: true, confidence: 0.6)
        }
        if kind == .oneTimeCode {
            return ExpiryFinding(kind: kind, expiresOn: calendar.date(byAdding: .day, value: 1, to: captured)!,
                                 dateFromText: false, confidence: 0.9)
        }
        if let last = found.max() {
            // Abholcodes: ein paar Tage Puffer nach dem genannten Datum
            let buffer = kind == .parcelCode ? 7 : 0
            return ExpiryFinding(kind: kind, expiresOn: calendar.date(byAdding: .day, value: buffer, to: last)!,
                                 dateFromText: true, confidence: 0.9)
        }
        // Faustregel ohne Datum: so lange gilt so etwas meist
        let days: [ScreenshotKind: Int] = [.boardingPass: 3, .parcelCode: 14, .ticket: 120, .voucher: 365, .reservation: 60]
        return ExpiryFinding(kind: kind, expiresOn: calendar.date(byAdding: .day, value: days[kind] ?? 90, to: captured)!,
                             dateFromText: false, confidence: 0.55)
    }

    // MARK: Hilfen

    private static func matches(_ pattern: String, _ s: NSString) -> [NSTextCheckingResult] {
        guard let re = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return [] }
        return re.matches(in: s as String, range: NSRange(location: 0, length: s.length))
    }

    private static func int(_ s: NSString, _ m: NSTextCheckingResult, _ i: Int) -> Int {
        Int(s.substring(with: m.range(at: i))) ?? 0
    }
}
