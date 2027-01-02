import Foundation
import PhotoCore

// Was auf den Bildschirmen steht, ohne Ansicht berechnet und darum prüfbar. Jede Angabe stammt aus einem Datenfeld.

/// Wie es um einen Fristtag steht.
enum Frist: Equatable {
    /// Kein Tag eingetragen.
    case keine
    /// So viele Tage bleiben noch (mindestens einer).
    case laeuft(Int)
    case letzterTag
    case vorbei

    init(_ tag: Date?, now: Date = .now, calendar: Calendar = TextLanguage.calendar) {
        guard let tag else { self = .keine; return }
        let tage = Ledger.daysUntil(tag, from: now, calendar: calendar)
        self = tage < 0 ? .vorbei : tage == 0 ? .letzterTag : .laeuft(tage)
    }

    /// Null bis zwei Tage oder schon vorbei: Der Fristtext wechselt die Farbe.
    var knapp: Bool {
        switch self {
        case .keine: return false
        case .laeuft(let tage): return tage <= 2
        case .letzterTag, .vorbei: return true
        }
    }
}

/// Klebeband der Abholfrist: ein Feld je Tag von heute bis zum letzten Abholtag.
struct FristBand: Equatable {
    /// Mehr Felder sind nicht mehr zu zählen, dann gibt es kein Band.
    static let meiste = 14
    let tage: [Date]
    /// Bis acht Tage steht unter jedem Feld sein Tag, darüber nur unter dem ersten und dem letzten.
    var jederTagBeschriftet: Bool { tage.count <= 8 }

    /// Ein Tag ist immer gleich lang: ein Siebtel der Zeile, höchstens 52. Je weniger Tage bleiben, desto kürzer ist das Band.
    /// Erst mehr als sieben Tage teilen sich die ganze Zeile.
    static let feldHoechstens: CGFloat = 52
    var plaetze: Int { max(7, tage.count) }
    var breiteste: CGFloat { tage.count <= 7 ? 7 * Self.feldHoechstens : .infinity }

    /// Neue Gestaltung: nur die Tage, die nach heute noch bleiben, also so viele Felder, wie „noch 6 Tage“ sagt. Am letzten Tag steht er allein.
    var verbleibend: FristBand { tage.count > 1 ? FristBand(tage: Array(tage.dropFirst())) : self }

    /// So lang ist ein Tag in einer Zeile dieser Breite.
    func feldBreite(in breite: CGFloat) -> CGFloat { min(breite, breiteste) / CGFloat(plaetze) }

    /// „Mi“, „We“, „mer“: kurz genug für ein Feld auf dem schmalsten iPhone.
    static func tagName(_ tag: Date, locale: Locale) -> String {
        tag.formatted(.appDatum.weekday(.short).locale(locale)).replacingOccurrences(of: ".", with: "")
    }

    static func make(bis: Date?, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> FristBand? {
        guard let bis else { return nil }
        let rest = Ledger.daysUntil(bis, from: now, calendar: calendar)
        guard rest >= 0, rest < meiste else { return nil }
        // Mittags gerechnet: So ist es auch an Tagen der Zeitumstellung jeder Tag genau einmal.
        let heute = Ledger.noon(now, calendar: calendar)
        return FristBand(tage: (0...rest).compactMap { calendar.date(byAdding: .day, value: $0, to: heute) })
    }
}

/// Merkt sich je Abholung, wann ihr Klebeband zuletzt zu sehen war: Beim ersten Mal an einem neuen Tag reißt das Feld von gestern ab.
enum BandMerker {
    static func istNeuerTag(_ id: UUID, now: Date = .now, defaults: UserDefaults = .standard, calendar: Calendar = TextLanguage.calendar) -> Bool {
        guard let zuletzt = defaults.dictionary(forKey: Prefs.bandGesehenKey)?[id.uuidString] as? Double else { return false }
        return Ledger.daysUntil(Date(timeIntervalSinceReferenceDate: zuletzt), from: now, calendar: calendar) < 0
    }

    /// Nur für Abholungen, die es noch gibt; alles andere wird dabei vergessen.
    static func merke(_ id: UUID, offen: [UUID], now: Date = .now, defaults: UserDefaults = .standard) {
        let gueltig = Set(offen.map(\.uuidString))
        var alle = (defaults.dictionary(forKey: Prefs.bandGesehenKey) ?? [:]).filter { gueltig.contains($0.key) }
        alle[id.uuidString] = now.timeIntervalSinceReferenceDate
        defaults.set(alle, forKey: Prefs.bandGesehenKey)
    }
}

/// Was bei einem Problem als Nächstes zu tun ist: beim Dienst nachsehen, ohne dessen Seite die Sendung öffnen.
struct ProblemSchritt: Equatable {
    let titel: String
    let seite: URL?
}

/// Eine Angabe zur Lage: „Abholen bis Mi. 30. Dez.“, „Überfällig seit Di. 22. Dez.“. Nur sie trägt eine Farbe.
struct Lage: Equatable {
    enum Ton { case normal, knapp, warnt }

    let text: String
    /// Der Tag darin, so wie er im Text steht. Leer, wenn keiner genannt ist.
    var datum = ""
    var ton = Ton.normal
    /// Haken dahinter: nur bei wirklich Erledigtem.
    var haken = false
    /// Pfeil dahinter: Tippen trägt den Tag ein oder ändert ihn.
    var pfeil = false

    /// Zwei Zeilen, wenn eine nicht reicht: Das Datum bleibt mit seinem „bis“, „seit“ oder „am“ zusammen. Im Französischen ist das
    /// Wort davor schon lang („jusqu’au“), dort beginnt die zweite Zeile mit dem Datum.
    func mitUmbruch(_ sprache: String = AppLang.current) -> String {
        guard !datum.isEmpty, let stelle = text.range(of: datum) else { return text }
        let davor = text[..<stelle.lowerBound].trimmingCharacters(in: .whitespaces), rest = String(text[stelle.lowerBound...])
        guard !davor.isEmpty else { return text }
        let woerter = davor.components(separatedBy: " ")
        // „hasta el“ und „desde el“ gehören zusammen.
        let mit = woerter.last == "el" ? 2 : 1
        guard sprache != "fr", woerter.count > mit else { return davor + "\n" + rest }
        return woerter.dropLast(mit).joined(separator: " ") + "\n" + (woerter.suffix(mit) + [rest]).joined(separator: " ")
    }
}

/// Frist in einer Listenzeile: „noch 6 Tage, bis Do. 31. Dez.“. Vorn halbfett, was zählt, dahinter der Tag.
struct FristZeile: Equatable {
    let stark: String
    var rest = ""
    var ton = Lage.Ton.normal

    var text: String { stark + rest }

    /// Bricht nur nach dem Komma um: Zahl und Wort bleiben zusammen, „bis“ bleibt beim Datum.
    var gebunden: FristZeile {
        guard rest.hasPrefix(", ") else { return self }
        func fest(_ t: String) -> String { t.replacingOccurrences(of: " ", with: "\u{00A0}") }
        return FristZeile(stark: fest(stark), rest: ", " + fest(String(rest.dropFirst(2))), ton: ton)
    }

    /// Bei sehr großer Schrift: der Tag in einer eigenen Zeile. Weiter darf jede Lücke umbrechen, sonst passt „jusqu’au jeu. 31 déc.“ nicht.
    var untereinander: FristZeile {
        rest.hasPrefix(", ") ? FristZeile(stark: stark, rest: ",\n" + rest.dropFirst(2), ton: ton) : self
    }

    /// `nil` ohne Tag und nach Ablauf: Dann sagt jede Seite selbst, was gilt.
    static func make(_ tag: Date?, now: Date = .now) -> FristZeile? {
        guard let tag else { return nil }
        let frist = Frist(tag, now: now), ton: Lage.Ton = frist.knapp ? .knapp : .normal
        switch frist {
        case .keine, .vorbei: return nil
        case .letzterTag: return FristZeile(stark: T("slip.today").kleinAmAnfang, ton: ton)
        case .laeuft(1): return FristZeile(stark: T("row.tomorrow"), rest: ", " + tag.shortDay, ton: ton)
        case .laeuft(let tage): return FristZeile(stark: T("row.days", tage), rest: ", " + T("ticket.until", tag.shortDay), ton: ton)
        }
    }
}

/// Wie weit das Klebeband schon abgerissen (`riss`) und der Karton aufgeklappt ist (`auf`), beides von null bis eins.
struct Abriss: Equatable {
    var riss: CGFloat = 0
    var auf: Double = 0
}

/// Linkes Wort einer Zeile auf dem Start: wann etwas kommt oder was damit ist.
enum Wann: Hashable {
    case heute, abholen, klaeren, morgen, tag(Date), unterwegs, neu

    var text: String {
        switch self {
        case .heute: return T("day.today").grossAmAnfang
        case .abholen: return T("tab.pickup")
        case .klaeren: return T("start.when.check")
        case .morgen: return T("day.tomorrow").grossAmAnfang
        case .tag(let tag): return tag.shortDay
        case .unterwegs: return T("status.inTransit")
        case .neu: return T("start.when.new")
        }
    }

    /// Kürzer, wenn die Spalte nicht reicht: „29. Dez.“.
    var kurz: String? {
        if case .tag(let tag) = self { return tag.dayMonth }
        return nil
    }
}

extension String {
    /// Für den Anfang einer Zeile: „heute“ → „Heute“.
    var grossAmAnfang: String { self.prefix(1).uppercased() + self.dropFirst() }

    /// Titel in zwei Zeilen: Umbruch nach dem ersten Doppelpunkt („Heute:“), sonst nach dem ersten Wort.
    var zweizeilig: String {
        if let stelle = range(of: ": ") { return replacingCharacters(in: stelle, with: ":\n") }
        guard let stelle = firstIndex(of: " ") else { return self }
        return String(self[..<stelle]) + "\n" + String(self[index(after: stelle)...])
    }

    /// Umbruch nur nach einem Doppelpunkt, sonst wie es passt.
    var nachDoppelpunkt: String { range(of: ": ").map { replacingCharacters(in: $0, with: ":\n") } ?? self }

    /// Eine Zahl am Anfang einer Zeile bleibt bei ihrem Wort: „3 Pakete“ steht nie als „3“ allein.
    var zahlMitWort: String { replacingOccurrences(of: "(^|\\n|: )([0-9]+) ", with: "$1$2\u{00A0}", options: .regularExpression) }

    /// Eine Zahl bleibt beim Wort davor: „Größe 38“, „Lindenstraße 4“.
    var zahlBleibt: String { replacingOccurrences(of: "(?<=[^\\s:]) (?=[0-9]{1,3}(?![0-9]))", with: "\u{00A0}", options: .regularExpression) }

    /// Für die Mitte eines Satzes: „In Zustellung“ → „in Zustellung“.
    var kleinAmAnfang: String { self.prefix(1).lowercased() + self.dropFirst() }
}

extension Shipment {
    /// Sechs reine Ziffern, ohne ein anderes Zeichen: Nur dann stehen auf „Abholen“ zwei Zeilen zu je drei, sonst sähe es aus wie zwei Nummern.
    var codeInZweiZeilen: Bool {
        let zeichen = pickupCode.filter { !$0.isWhitespace }
        return zeichen.count == 6 && zeichen.allSatisfy { "0123456789".contains($0) }
    }

    /// Abholcode zum Vorzeigen: sechs Ziffern als 3 + 3, sonst wie eingegeben. Leer = nichts eingetragen.
    var codeText: String {
        let code = pickupCode.trimmingCharacters(in: .whitespacesAndNewlines)
        let ziffern = code.filter { !$0.isWhitespace }
        guard ziffern.count == 6, ziffern.allSatisfy(\.isNumber) else { return code }
        return "\(ziffern.prefix(3)) \(ziffern.suffix(3))"
    }

    /// Code Ziffer für Ziffer zum Vorlesen, ohne Code „Code fehlt“; leer, wenn es keinen braucht (Nachbar).
    var codeGesprochen: String {
        let zeichen = codeText.filter { !$0.isWhitespace }.map { String($0) }.joined(separator: " ")
        if zeichen.isEmpty { return codeNoetig ? T("ticket.noCode") : "" }
        return T("pickup.code.spoken", zeichen)
    }

    /// Was kopiert wird: die Zeichen ohne Lücke und ohne Umbruch, gleich wie der Code gerade dasteht.
    var codeZumKopieren: String { pickupCode.filter { !$0.isWhitespace } }

    /// Ohne Code gibt keine Packstation und keine Filiale das Paket heraus; beim Nachbarn braucht es keinen.
    var codeNoetig: Bool { codeText.isEmpty && pickupPlace != .neighbour }

    /// Ort einmal genannt: „Packstation 127, Lindenstraße 4“ statt „Packstation · Packstation 127 …“.
    var placeLine: String {
        let place = T(pickupPlace.titleKey), address = pickupAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        if address.isEmpty { return place }
        // „Packstation 127“ nennt den Ort schon, auch wenn die App ihn anders übersetzt („Packstation (paczkomat)“).
        let named = address.localizedCaseInsensitiveContains(place)
            || (pickupPlace == .packstation && address.localizedCaseInsensitiveContains("Packstation"))
        return named ? address : place + " · " + address
    }

    /// Zum Anzeigen: Die Hausnummer bleibt bei der Straße („Lindenstraße 4“ bricht nie vor der 4).
    var placeText: String { placeLine.replacingOccurrences(of: " (?=[0-9])", with: "\u{00A0}", options: .regularExpression) }

    /// Kurzer Ort wie in einer Zeile, mit derselben Regel für Nummern.
    var placeShortText: String { placeShort.replacingOccurrences(of: " (?=[0-9])", with: "\u{00A0}", options: .regularExpression) }

    /// Für eine Zeile: Adresse bis zum ersten Komma, sonst die Art des Orts.
    var placeShort: String {
        let anfang = pickupAddress.split(separator: ",").first.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) } ?? ""
        return anfang.isEmpty ? T(pickupPlace.titleKey) : anfang
    }

    /// Frist für eine Zeile: „bis Di. 29. Dez.“, am letzten Tag und danach in Worten. `nil` = kein Tag eingetragen.
    func fristKurz(now: Date = .now) -> Lage? { frist("ticket.until", now: now) }

    /// Frist in einer Listenzeile, nach Ablauf mit dem verpassten Tag.
    func fristZeile(now: Date = .now) -> FristZeile? {
        if let tag = pickupDeadline, Frist(tag, now: now) == .vorbei { return FristZeile(stark: T("pickup.overdue", tag.shortDay), ton: .warnt) }
        return FristZeile.make(pickupDeadline, now: now)
    }

    /// Frist im Kopf: „Abholen bis Di. 29. Dez.“. `nil`, solange niemand einen Tag eingetragen hat.
    func fristSatz(now: Date = .now) -> Lage? { frist("pickup.by", now: now) }

    private func frist(_ schluessel: String, now: Date) -> Lage? {
        guard let tag = pickupDeadline else { return nil }
        let frist = Frist(tag, now: now)
        switch frist {
        case .keine: return nil
        case .laeuft: return Lage(text: T(schluessel, tag.shortDay), datum: tag.shortDay, ton: frist.knapp ? .knapp : .normal)
        case .letzterTag: return Lage(text: T("slip.today"), ton: .knapp)
        case .vorbei: return Lage(text: T("pickup.overdue", tag.shortDay), ton: .warnt)
        }
    }

    /// Lagezeile einer Abholung. Fehlt der Code, ist das die Lage; `kurz` = auf dem Start, dort sagt schon der Titel „abholen“.
    func abholLage(kurz: Bool = false, now: Date = .now) -> Lage {
        if codeNoetig { return Lage(text: T("ticket.noCode")) }
        guard let frist = kurz ? fristKurz(now: now) : fristSatz(now: now) else { return Lage(text: T("status.pickupReady")) }
        return Lage(text: frist.text.grossAmAnfang, datum: frist.datum, ton: frist.ton)
    }

    /// Unterzeile einer Abholung: der Ort, davor die Frist, wenn die Lagezeile schon „Code fehlt“ sagt.
    func abholUnterzeile(kurz: Bool = false, now: Date = .now) -> String {
        let ort = kurz ? placeShortText : placeText
        guard codeNoetig, let frist = fristSatz(now: now) else { return ort }
        return frist.text + "\n" + ort
    }

    /// Links in der Liste des Starts.
    func wann(now: Date = .now) -> Wann {
        switch Ledger.group(of: self, now: now) {
        case .today: return .heute
        case .pickup: return .abholen
        case .problem, .overdue: return .klaeren
        case .onTheWay:
            if let tag = expectedDate { return Ledger.daysUntil(tag, from: now) == 1 ? .morgen : .tag(tag) }
            return status == .added ? .neu : .unterwegs
        }
    }

    /// „Problem“, „Verzögert“, „Zustellversuch“ oder „Überfällig“; leer, wenn nichts zu klären ist.
    func ausnahmeWort(now: Date = .now) -> String {
        if status.isException { return T(status.titleKey) }
        return isOpen && Ledger.group(of: self, now: now) == .overdue ? T("start.overdue") : ""
    }

    /// Was in der Liste unter „Klären“ steht, nur was bekannt ist: der gespeicherte Grund, der überschrittene Tag oder das Wort des Stands.
    /// Ein „Problem“ ohne beides sagt nichts; dann steht da, wo nachzusehen ist.
    func ausnahmeGrund(now: Date = .now) -> String {
        let wort = ausnahmeWort(now: now)
        guard !wort.isEmpty else { return "" }
        if status.isException, let letzter = events.last, letzter.status == status {
            let grund = letzter.note.trimmingCharacters(in: .whitespacesAndNewlines)
            if !grund.isEmpty { return grund }
        }
        if !status.isException || status == .problem, let tag = ueberschritten(now: now) { return T("detail.since", T("start.overdue"), tag.shortDay) }
        return status == .problem ? nachsehen : wort
    }

    /// Der erwartete Tag ist vorbei; ohne ihn der Tag, an dem es zuletzt im Wagen war. Nach dem Wort „Überfällig“ steht in der Einzelansicht derselbe.
    private func ueberschritten(now: Date) -> Date? {
        if let tag = expectedDate { return Ledger.daysUntil(tag, from: now) < 0 ? tag : nil }
        return status.isException ? nil : ausnahmeSeit
    }

    /// „Bei Hermes nachsehen“. Ohne Nummer gibt es dort nichts zu sehen, dann „Sendung ansehen“. Getippt wird die Zeile, sie öffnet die Sendung.
    var nachsehen: String { dienstSeite == nil ? T("start.openShipment") : T("row.look", carrier.displayName) }

    /// Lagezeile der Einzelansicht und des Starts bei einem Problem. Rot nennt nur die Tatsache mit ihrem Tag, nie einen Rat.
    func lage(now: Date = .now) -> Lage {
        if !isOpen {
            guard let tag = zugestelltAm else { return Lage(text: T("status.delivered")) }
            return Lage(text: T("detail.delivered.on", tag.shortDay), datum: tag.shortDay)
        }
        let ausnahme = ausnahmeWort(now: now)
        if !ausnahme.isEmpty {
            let seit = ausnahmeSeit.shortDay
            return Lage(text: T("detail.since", ausnahme, seit), datum: seit, ton: .warnt)
        }
        if needsPickup { return abholLage(now: now) }
        // Nur im Wagen heißt es „kommt“. Ein eingetragener Tag ist eine Erwartung und heißt auch so; der Pfeil zeigt, dass er sich ändern lässt.
        switch wann(now: now) {
        // War es nur gestern oder früher im Wagen, ist heute bloß der erwartete Tag.
        case .heute where status == .outForDelivery && !canRepeatDelivery(now: now): return Lage(text: T("detail.comes", T("day.today")))
        case .heute: return Lage(text: T("detail.expects", T("day.today")), pfeil: true)
        case .morgen: return Lage(text: T("detail.expects", T("day.tomorrow")), pfeil: true)
        case .tag(let tag): return Lage(text: T("detail.expects.on", tag.shortDay), datum: tag.shortDay, pfeil: true)
        default: return Lage(text: T(status.titleKey), pfeil: true)
        }
    }

    /// Heute erwartet und nichts zu klären: „Ist angekommen“ ist der nächste Schritt.
    func kommtHeute(now: Date = .now) -> Bool { isOpen && Ledger.group(of: self, now: now) == .today }

    /// Kopf der Einzelansicht für VoiceOver. Eine Abholung nennt Code, Ort und Frist mit, auch wenn die Lagezeile gerade ein Problem nennt.
    func vorlesenEinzeln(unter: String = "", now: Date = .now) -> String {
        let lage = self.lage(now: now)
        guard needsPickup else { return KopfWorte.satz(titel: displayTitle, lage: lage, unter: unter) }
        let dienst = dienstSeite == nil && hasName ? carrier.displayName : ""
        return ([displayTitle, status.isException ? lage.text : "", dienst, codeGesprochen, placeLine] + fristGesprochen(now: now))
            .filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// Meldet die Lagezeile ein Problem, fehlt dort die Frist. Zeigt sie auch kein Band, steht sie als Satz darunter.
    func fristNebenProblem(now: Date = .now) -> Lage? {
        guard needsPickup, !codeNoetig, status.isException, FristBand.make(bis: pickupDeadline, now: now) == nil else { return nil }
        return fristSatz(now: now)
    }

    /// Seite des Dienstes zu dieser Nummer. `nil` ohne Nummer: Dann gäbe es dort nichts zu sehen.
    var dienstSeite: URL? { number.isEmpty ? nil : carrier.trackingURL(for: number) }

    /// Der eine Knopf im Kopf des Starts: nur bei einem überfälligen Paket und wenn die Zustellung gescheitert ist. Verzögert heißt, es kommt noch.
    func problemSchritt(now: Date = .now) -> ProblemSchritt? {
        guard isOpen, status == .problem || status == .attempted || Ledger.group(of: self, now: now) == .overdue else { return nil }
        guard let seite = dienstSeite else { return ProblemSchritt(titel: T("start.openShipment"), seite: nil) }
        return ProblemSchritt(titel: T("detail.open", carrier.displayName), seite: seite)
    }

    /// Eine Zeile als ein Satz für VoiceOver, das Wort links gehört dazu: „Klären, Kinderbett, Hermes, Problem“.
    func vorlesen(now: Date = .now) -> String {
        let wann = self.wann(now: now)
        if wann == .abholen { return wann.text + ", " + vorlesenAbholung(now: now) }
        let wort = ausnahmeWort(now: now), grund = ausnahmeGrund(now: now)
        return [wann.text, displayTitle, hasName ? carrier.displayName : "", status.isException ? wort : "", grund == wort && status.isException ? "" : grund]
            .filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// „Winterjacke, Code 4 8 2 9 1 3, Packstation 127, Lindenstraße 4, Abholen bis Dienstag, 29. Dezember, Noch 6 Tage“.
    func vorlesenAbholung(now: Date = .now) -> String {
        ([displayTitle, codeGesprochen, placeLine] + fristGesprochen(now: now)).filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// Die Frist ausgeschrieben, dazu die Tage, die noch bleiben. Leer ohne eingetragenen Tag.
    func fristGesprochen(now: Date = .now) -> [String] {
        guard let tag = pickupDeadline else { return [] }
        switch Frist(tag, now: now) {
        case .keine: return []
        case .laeuft(let tage): return [T("pickup.by", tag.fullDay), tage == 1 ? T("slip.day") : T("slip.days", tage)]
        case .letzterTag: return [T("slip.today")]
        case .vorbei: return [T("pickup.overdue", tag.fullDay)]
        }
    }

    /// Seit wann eine Ausnahme besteht: der letzte Eintrag, bei verstrichenem Termin der Termin.
    var ausnahmeSeit: Date {
        if !status.isException, let tag = expectedDate { return tag }
        return events.last?.date ?? createdAt
    }

    /// Verlauf ohne den aktuellen Stand, neueste zuerst.
    var frueher: [TrackEvent] {
        let alle = events
        return Array((alle.last?.status == status ? Array(alle.dropLast()) : alle).reversed())
    }

    /// Tag der Zustellung: der letzte Eintrag „Zugestellt“. `nil`, wenn es keinen gibt.
    var zugestelltAm: Date? { events.last { $0.status == .delivered }?.date }
}

extension Ledger {
    /// Abholungen in der Reihenfolge ihrer Frist: laufende zuerst, dann ohne Tag, dann schon abgelaufene.
    static func abholfolge(_ liste: [Shipment], now: Date = .now) -> [Shipment] {
        func rang(_ s: Shipment) -> Int {
            switch Frist(s.pickupDeadline, now: now) {
            case .laeuft, .letzterTag: return 0
            case .keine: return 1
            case .vorbei: return 2
            }
        }
        return liste.sorted { a, b in
            if rang(a) != rang(b) { return rang(a) < rang(b) }
            if let x = a.pickupDeadline, let y = b.pickupDeadline, daysUntil(x, from: y) != 0 { return x < y }
            return a.createdAt < b.createdAt
        }
    }

    /// Problem, Verzögert, Zustellversuch, Überfällig; innerhalb davon das Älteste zuerst.
    static func ausnahmefolge(_ liste: [Shipment]) -> [Shipment] {
        func rang(_ s: Shipment) -> Int {
            switch s.status {
            case .problem: return 0
            case .delayed: return 1
            case .attempted: return 2
            default: return 3
            }
        }
        return liste.sorted { rang($0) != rang($1) ? rang($0) < rang($1) : $0.ausnahmeSeit < $1.ausnahmeSeit }
    }
}

/// Verlauf in der Sprache des Starts: links der Tag, rechts was war.
struct VerlaufTag {
    let tag: Date

    /// „Heute“, „Gestern“, „Di. 22. Dez.“.
    func text(now: Date = .now) -> String {
        switch Ledger.daysUntil(tag, from: now) {
        case 0: return T("day.today").grossAmAnfang
        case -1: return T("day.yesterday").grossAmAnfang
        default: return tag.shortDay
        }
    }

    /// Nur für den jetzigen Stand und nur, wenn er von heute ist. An älteren Einträgen zählt der Tag.
    func uhrzeit(now: Date = .now) -> String { Ledger.daysUntil(tag, from: now) == 0 ? tag.uhrzeit : "" }

    func kurz(now: Date = .now) -> String? { (-1...0).contains(Ledger.daysUntil(tag, from: now)) ? nil : tag.dayMonth }
}

/// Der eine Blickfang der Startseite. Er gehört genau einer Sache.
enum StartKopf: Equatable {
    case heute([Shipment])
    case abholen(Shipment)
    case ausnahme(Shipment)
    case offen(Int)
    case leer
}

extension Ledger {
    /// „Paket auswählen“ auf der leeren Abholseite: alles, was noch unterwegs ist, in der Reihenfolge des Starts.
    static func zurAuswahl(_ alle: [Shipment], now: Date = .now) -> [Shipment] {
        let inhalt = StartInhalt.make(open: alle.filter { $0.isOpen && !$0.needsPickup }, now: now)
        var heute: [Shipment] = []
        if case .heute(let liste) = inhalt.kopf { heute = liste }
        if case .ausnahme(let s) = inhalt.kopf { heute = [s] }
        return heute + inhalt.ausnahmen + inhalt.unterwegs
    }
}

/// Startseite: Kopf und Liste. Was im Kopf steht, steht nicht noch einmal in der Liste.
struct StartInhalt: Equatable {
    let kopf: StartKopf
    /// Die nächste Abholung mit ihrem Code, wenn sie nicht schon im Kopf steht.
    let abholung: Shipment?
    /// So viele Abholungen stehen nur unter „Abholen“.
    let weitereAbholungen: Int
    let ausnahmen: [Shipment]
    /// Mit Tag aufsteigend, danach ohne Tag, neueste zuerst.
    let unterwegs: [Shipment]

    static func make(open: [Shipment], now: Date = .now) -> StartInhalt {
        let gruppen = Dictionary(grouping: open) { Ledger.group(of: $0, now: now) }
        let heute = (gruppen[.today] ?? []).sorted { $0.createdAt < $1.createdAt }
        var abholen = Ledger.abholfolge(gruppen[.pickup] ?? [], now: now)
        var ausnahmen = Ledger.ausnahmefolge((gruppen[.problem] ?? []) + (gruppen[.overdue] ?? []))
        let rest = gruppen[.onTheWay] ?? []
        let mitTag = rest.filter { $0.expectedDate != nil }
            .sorted { ($0.expectedDate ?? .distantFuture, $0.createdAt) < ($1.expectedDate ?? .distantFuture, $1.createdAt) }
        let ohneTag = rest.filter { $0.expectedDate == nil }.sorted { $0.createdAt > $1.createdAt }

        let kopf: StartKopf
        if !heute.isEmpty {
            kopf = .heute(heute)
        } else if !abholen.isEmpty {
            kopf = .abholen(abholen.removeFirst())
        } else if let aelteste = ausnahmen.min(by: { $0.ausnahmeSeit < $1.ausnahmeSeit }) {
            ausnahmen.removeAll { $0.uuid == aelteste.uuid }
            kopf = .ausnahme(aelteste)
        } else {
            kopf = open.isEmpty ? .leer : .offen(open.count)
        }
        // Höchstens ein Code auf dem Start: Steht er schon im Kopf, sind alle übrigen „weitere“.
        var naechste: Shipment?
        if case .heute = kopf, !abholen.isEmpty { naechste = abholen.removeFirst() }
        return StartInhalt(kopf: kopf, abholung: naechste, weitereAbholungen: abholen.count, ausnahmen: ausnahmen, unterwegs: mitTag + ohneTag)
    }
}

/// Eine Gruppe der Startliste. `weitere`: So viele Abholungen stehen nur unter „Abholen“.
struct StartGruppe: Equatable, Identifiable {
    let wann: Wann
    let sendungen: [Shipment]
    var weitere = 0
    var id: Wann { wann }
}

extension StartInhalt {
    /// Feste Folge: Heute (nur bei mehreren) · Abholen · Klären · Morgen · je Tag · Unterwegs · Neu.
    func gruppen(now: Date = .now) -> [StartGruppe] {
        var alle: [StartGruppe] = []
        if case .heute(let liste) = kopf, liste.count > 1 { alle.append(StartGruppe(wann: .heute, sendungen: liste)) }
        if abholung != nil || weitereAbholungen > 0 {
            alle.append(StartGruppe(wann: .abholen, sendungen: abholung.map { [$0] } ?? [], weitere: weitereAbholungen))
        }
        if !ausnahmen.isEmpty { alle.append(StartGruppe(wann: .klaeren, sendungen: ausnahmen)) }
        // Schon nach Tag geordnet: Gleiche Tage stehen hintereinander.
        var offen = unterwegs
        while let erste = offen.first {
            let wann = erste.wann(now: now)
            func gleich(_ s: Shipment) -> Bool {
                if case .tag(let a) = wann, case .tag(let b) = s.wann(now: now) { return Ledger.daysUntil(a, from: b) == 0 }
                return s.wann(now: now) == wann
            }
            let gruppe = offen.filter(gleich)
            offen.removeAll { s in gruppe.contains { $0.uuid == s.uuid } }
            alle.append(StartGruppe(wann: wann, sendungen: gruppe))
        }
        // „Neu“ ist nur eingetragen und steht darum ganz unten, auch wenn es jünger ist.
        return alle.filter { $0.wann != .neu } + alle.filter { $0.wann == .neu }
    }
}

/// Was auf „Retouren“ oben steht.
enum RetourenKopf: Equatable {
    /// Noch bei dir, die Frist läuft.
    case schicken(ReturnCase)
    /// Noch bei dir, die Frist ist vorbei.
    case verpasst(ReturnCase)
    /// Abgeschickt, das Geld hätte schon da sein sollen.
    case geldFehlt(ReturnCase)
    /// Noch bei dir, ohne eingetragene Frist.
    case ohneFrist(ReturnCase)
    /// Alles ist unterwegs zurück.
    case summe(betrag: Double, anzahl: Int)
    case leer

    /// Die nächste mit laufender Frist, sonst eine verpasste, sonst überfälliges Geld, sonst eine ohne Frist, sonst die Summe.
    static func make(_ alle: [ReturnCase], now: Date = .now) -> RetourenKopf {
        let offen = reihenfolge(alle)
        func erste(_ passt: (Ledger.NextStep) -> Bool) -> ReturnCase? { offen.first { passt(Ledger.nextStep($0, now: now)) } }
        if let r = erste({ if case .sendBy = $0 { return true } else { return false } }) { return .schicken(r) }
        if let r = erste({ if case .sendLate = $0 { return true } else { return false } }) { return .verpasst(r) }
        if let r = erste({ $0 == .refundLate }) { return .geldFehlt(r) }
        if let r = erste({ $0 == .setDeadline }) { return .ohneFrist(r) }
        return offen.isEmpty ? .leer : .summe(betrag: Ledger.refundPendingSum(alle), anzahl: offen.count)
    }

    /// Die Retoure im Kopf. Sie steht nicht noch einmal in der Liste.
    var retoure: ReturnCase? {
        switch self {
        case .schicken(let r), .verpasst(let r), .geldFehlt(let r), .ohneFrist(let r): return r
        case .summe, .leer: return nil
        }
    }

    /// Unter den Zeilen: was insgesamt noch zurückkommt, ab zwei abgeschickten. `nil`, wenn es schon oben steht.
    static func summenZeile(_ alle: [ReturnCase], now: Date = .now) -> String? {
        if case .summe = make(alle, now: now) { return nil }
        let summe = Ledger.refundPendingSum(alle)
        return alle.filter { $0.phase == .waitingRefund }.count > 1 && summe > 0 ? summe.money() : nil
    }

    /// Noch bei dir zuerst, nach Frist; dann abgeschickt, nach erwartetem Geldtag. Ohne Tag am Ende.
    static func reihenfolge(_ alle: [ReturnCase]) -> [ReturnCase] {
        func nach(_ tag: @escaping (ReturnCase) -> Date?) -> (ReturnCase, ReturnCase) -> Bool {
            { (tag($0) ?? .distantFuture, $0.createdAt) < (tag($1) ?? .distantFuture, $1.createdAt) }
        }
        return alle.filter { $0.phase == .toSend }.sorted(by: nach { $0.returnBy })
            + alle.filter { $0.phase == .waitingRefund }.sorted(by: nach { $0.refundBy })
    }
}

/// Nächster Schritt einer Retoure mit höchstens einem Datum; ohne bekanntes Datum steht keines da.
struct RetourenSchritt: Equatable {
    /// Im Kopf: „Zurückschicken bis Sa. 26. Dez.“.
    let lage: Lage
    /// In einer Zeile kürzer: „Zurück bis Di. 5. Jan.“.
    let zeile: Lage
    /// Steht nur im Kopf, nie in Rot: „Frag beim Laden nach.“.
    var rat = ""
    /// „Schätzung: 14 Tage“, wenn den Geldtag die App gerechnet hat. Steht in der Einzelansicht; VoiceOver hört es auch in der Liste.
    var schaetzung = ""
    /// Laden und Betrag im Kopf. Nennt die Lagezeile den Betrag schon, nur der Laden.
    let angaben: [String]
    /// Eigene Zeile darunter: „geschätzt nach 14 Tagen“, „überfällig seit Di. 22. Dez.“.
    var zusatz = ""

    /// Unterzeile im Kopf.
    var unter: String { [angaben.joined(separator: " · "), zusatz].filter { !$0.isEmpty }.joined(separator: "\n") }

    init(_ r: ReturnCase, now: Date = .now) {
        let schritt = Ledger.nextStep(r, now: now)
        // Überfälliges Geld führt mit seinem Betrag.
        let betrag = schritt == .refundLate ? r.amountText : ""
        angaben = [r.shop, betrag.isEmpty ? r.amountText : ""].filter { !$0.isEmpty }
        switch schritt {
        case .sendBy(let tag):
            let ton: Lage.Ton = Frist(tag, now: now).knapp ? .knapp : .normal
            lage = Lage(text: T("returns.next.send", tag.shortDay), datum: tag.shortDay, ton: ton)
            zeile = Lage(text: T("returns.step.by") + " " + tag.shortDay, datum: tag.shortDay)
        case .sendLate(let tag):
            lage = Lage(text: T("returns.lage.missed", tag.shortDay), datum: tag.shortDay, ton: .warnt)
            zeile = lage
            rat = T("returns.advice")
        case .checkRefund(let tag) where r.geldtagGeschaetzt:
            lage = Lage(text: T("returns.refund.about", tag.dayMonth), datum: tag.dayMonth)
            zeile = lage
            schaetzung = T("returns.estimate")
        case .checkRefund(let tag):
            lage = Lage(text: T("returns.refund.by", tag.shortDay), datum: tag.shortDay)
            zeile = lage
        case .refundLate where r.geldtagGeschaetzt:
            // Eine Schätzung ist kein Versäumnis des Ladens: kein Rot, und das Wort „geschätzt“ steht dabei.
            lage = Lage(text: betrag.isEmpty ? T("returns.refund.due") : T("returns.refund.amount", betrag))
            zeile = Lage(text: T("returns.refund.due.row"))
            schaetzung = T("returns.estimate")
            zusatz = T("returns.estimated")
        case .refundLate:
            let tag = r.refundBy?.shortDay ?? ""
            zeile = Lage(text: T("returns.lage.moneyLate", tag), datum: tag, ton: .warnt)
            if betrag.isEmpty {
                lage = zeile
            } else {
                lage = Lage(text: T("returns.refund.amount", betrag), ton: .warnt)
                zusatz = T("detail.since", T("start.overdue"), tag).kleinAmAnfang
            }
            rat = T("returns.advice")
        case .setDeadline:
            lage = Lage(text: T("returns.next.setDeadline"))
            zeile = lage
        case .none:
            lage = Lage(text: r.refundedAt.map { T("returns.done.on", $0.shortDay) } ?? T("returns.next.waiting"))
            zeile = lage
        }
    }
}

extension ReturnCase {
    /// Leer, solange kein Betrag eingetragen ist: Dann steht auch keiner da.
    var amountText: String { amount > 0 ? amount.money(currency) : "" }

    func vorlesen(now: Date = .now) -> String {
        let schritt = RetourenSchritt(self, now: now)
        return ([title, shop, amountText, schritt.zeile.text, schritt.schaetzung] + tageGesprochen(now: now)).filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// Wie viele Tage zum Zurückschicken bleiben, für VoiceOver. Leer, sobald es weg oder die Frist vorbei ist.
    func tageGesprochen(now: Date = .now) -> [String] {
        guard phase == .toSend else { return [] }
        switch Frist(returnBy, now: now) {
        case .laeuft(let tage): return [tage == 1 ? T("slip.day") : T("slip.days", tage)]
        case .letzterTag: return [T("slip.today")]
        case .keine, .vorbei: return []
        }
    }

    /// Der Geldtag stammt von der App (14 Tage nach dem Abschicken), nicht vom Nutzer.
    var geldtagGeschaetzt: Bool {
        guard let sentAt, let refundBy else { return false }
        return Ledger.geschaetzt(refundBy, sentAt: sentAt)
    }

    /// „Modehaus Lindner · 49,95 €“. Was fehlt, steht nicht da.
    var ladenUndBetrag: String { [shop, amountText].filter { !$0.isEmpty }.joined(separator: " · ") }

    /// Alles, was die Knöpfe „Ich hab’s abgeschickt“ und „Geld ist da“ ändern, damit „Rückgängig“ genau den Stand von vorher herstellt.
    struct Snapshot {
        let sentAt: Date?
        let refundBy: Date?
        let refundedAt: Date?
    }

    var snapshot: Snapshot { Snapshot(sentAt: sentAt, refundBy: refundBy, refundedAt: refundedAt) }

    func restore(_ s: Snapshot) {
        sentAt = s.sentAt
        refundBy = s.refundBy
        refundedAt = s.refundedAt
    }
}

/// Zugestelltes nach Monaten, das Neueste zuerst.
struct ArchivMonat: Equatable, Identifiable {
    let id: Date
    let sendungen: [Shipment]

    static func make(_ liste: [Shipment], calendar: Calendar = TextLanguage.calendar) -> [ArchivMonat] {
        func tag(_ s: Shipment) -> Date { s.zugestelltAm ?? s.events.last?.date ?? s.createdAt }
        let monate = Dictionary(grouping: liste) { calendar.dateInterval(of: .month, for: tag($0))?.start ?? tag($0) }
        return monate.map { ArchivMonat(id: $0.key, sendungen: $0.value.sorted { tag($0) > tag($1) }) }.sorted { $0.id > $1.id }
    }

    /// „Dezember“, in anderen Jahren „Dezember 2025“.
    func titel(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> String {
        let diesesJahr = calendar.isDate(id, equalTo: now, toGranularity: .year)
        let name = diesesJahr ? id.formatted(.appDatum.month(.wide).locale(AppLang.locale))
                              : id.formatted(.appDatum.month(.wide).year().locale(AppLang.locale))
        return name.prefix(1).uppercased() + name.dropFirst()
    }
}
