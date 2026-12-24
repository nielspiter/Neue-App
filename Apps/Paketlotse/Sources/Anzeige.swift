import Foundation

// Was auf den Bildschirmen steht, ohne Ansicht berechnet und darum prüfbar. Jede Angabe stammt aus einem Datenfeld.

/// Wie es um einen Fristtag steht.
enum Frist: Equatable {
    /// Kein Tag eingetragen.
    case keine
    /// So viele Tage bleiben noch (mindestens einer).
    case laeuft(Int)
    case letzterTag
    case vorbei

    init(_ tag: Date?, now: Date = .now, calendar: Calendar = .current) {
        guard let tag else { self = .keine; return }
        let tage = Ledger.daysUntil(tag, from: now, calendar: calendar)
        self = tage < 0 ? .vorbei : tage == 0 ? .letzterTag : .laeuft(tage)
    }

    /// Null bis drei Tage oder schon vorbei: Der Fristtext wechselt die Farbe.
    var knapp: Bool {
        switch self {
        case .keine: return false
        case .laeuft(let tage): return tage <= 3
        case .letzterTag, .vorbei: return true
        }
    }
}

/// Klebeband der Abholfrist: ein Feld je Tag von heute bis zum letzten Abholtag.
struct FristBand: Equatable {
    /// Mehr Felder sind nicht mehr zu zählen, dann gibt es kein Band.
    static let meiste = 14
    let tage: [Date]
    /// Bis sieben Tage steht unter jedem Feld sein Tag, darüber nur unter dem ersten und dem letzten.
    var jederTagBeschriftet: Bool { tage.count <= 7 }

    /// Ein Tag ist immer gleich lang: ein Siebtel der Zeile, höchstens 52. Je weniger Tage bleiben, desto kürzer ist das Band.
    /// Erst mehr als sieben Tage teilen sich die ganze Zeile.
    static let feldHoechstens: CGFloat = 52
    var plaetze: Int { max(7, tage.count) }
    var breiteste: CGFloat { tage.count <= 7 ? 7 * Self.feldHoechstens : .infinity }

    /// So lang ist ein Tag in einer Zeile dieser Breite.
    func feldBreite(in breite: CGFloat) -> CGFloat { min(breite, breiteste) / CGFloat(plaetze) }

    /// „Mi“, „We“, „mer“: kurz genug für ein Feld auf dem schmalsten iPhone.
    static func tagName(_ tag: Date, locale: Locale) -> String {
        tag.formatted(.dateTime.weekday(.short).locale(locale)).replacingOccurrences(of: ".", with: "")
    }

    static func make(bis: Date?, now: Date = .now, calendar: Calendar = .current) -> FristBand? {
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
    static func istNeuerTag(_ id: UUID, now: Date = .now, defaults: UserDefaults = .standard, calendar: Calendar = .current) -> Bool {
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

/// Klebeband der Rücksendefrist: ein Siebtel je Tag, heute mitgezählt, ab sieben Tagen die volle Breite. Eigene Regel, anders als bei
/// Abholungen: Bei Retouren sind lange Fristen üblich, gezeigt wird nur, wann es knapp wird.
enum RetourenBand {
    static let felder = 7

    /// Belegte Felder. `nil`: kein Band, weil abgeschickt, abgelaufen oder ohne Frist.
    static func belegt(_ r: ReturnCase, now: Date = .now, calendar: Calendar = .current) -> Int? {
        guard r.phase == .toSend, let bis = r.returnBy else { return nil }
        let rest = Ledger.daysUntil(bis, from: now, calendar: calendar)
        return rest < 0 ? nil : min(felder, rest + 1)
    }

    /// Nur eine Retoure trägt das Band: die nächste, die noch rechtzeitig wegkann.
    static func traeger(_ alle: [ReturnCase], now: Date = .now) -> UUID? {
        RetourenKopf.reihenfolge(alle).first { belegt($0, now: now) != nil }?.uuid
    }

    /// Was das Band zeigt, zum Vorlesen: „Noch 7 Tage“.
    static func gesprochen(_ r: ReturnCase, now: Date = .now) -> String {
        switch Frist(r.returnBy, now: now) {
        case .laeuft(let tage): return tage == 1 ? T("slip.day") : T("slip.days", tage)
        case .letzterTag: return T("slip.today")
        case .keine, .vorbei: return ""
        }
    }
}

/// Zusatz hinter dem Dienst. Nur das Wort selbst bekommt eine Farbe, nie die ganze Zeile.
struct Zusatz: Equatable {
    enum Ton { case normal, warnt, knapp }
    let wort: String
    var rest = ""
    var ton = Ton.normal

    var ganz: String { rest.isEmpty ? wort : wort + ", " + rest }
}

extension String {
    /// Für die Mitte eines Satzes: „In Zustellung“ → „in Zustellung“.
    var kleinAmAnfang: String { self.prefix(1).lowercased() + self.dropFirst() }
}

extension Shipment {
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

    /// Für eine Zeile: Adresse bis zum ersten Komma, sonst die Art des Orts.
    var placeShort: String {
        let anfang = pickupAddress.split(separator: ",").first.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) } ?? ""
        return anfang.isEmpty ? T(pickupPlace.titleKey) : anfang
    }

    /// Frist für eine Zeile: „bis Di. 29. Dez.“, am letzten Tag und danach in Worten. `nil` = kein Tag eingetragen.
    func fristKurz(now: Date = .now) -> Zusatz? {
        guard let tag = pickupDeadline else { return nil }
        let frist = Frist(tag, now: now)
        let ton: Zusatz.Ton = frist.knapp ? .knapp : .normal
        switch frist {
        case .keine: return nil
        case .laeuft: return Zusatz(wort: T("ticket.until", tag.shortDay), ton: ton)
        case .letzterTag: return Zusatz(wort: T("slip.today"), ton: ton)
        case .vorbei: return Zusatz(wort: T("pickup.overdue", tag.shortDay), ton: ton)
        }
    }

    /// Fristsatz über dem Klebeband. `nil`, solange niemand einen Tag eingetragen hat.
    func fristSatz(kurz: Bool = false, now: Date = .now) -> String? {
        guard let tag = pickupDeadline else { return nil }
        switch Frist(tag, now: now) {
        case .keine: return nil
        case .laeuft: return T("pickup.by", kurz ? tag.shortDay : tag.longDay)
        case .letzterTag: return T("slip.today")
        case .vorbei: return T("pickup.overdue", tag.shortDay)
        }
    }

    /// Zusatz auf dem Start: Ausnahme, sonst morgen, sonst der Tag, sonst der Stand. Ohne Tag steht nie „kein Termin“ da.
    func zusatz(now: Date = .now) -> Zusatz {
        if status.isException { return Zusatz(wort: T(status.titleKey), ton: .warnt) }
        if Ledger.group(of: self, now: now) == .overdue { return Zusatz(wort: T("start.overdue"), rest: T("start.overdue.check"), ton: .warnt) }
        if let tag = expectedDate {
            let tage = Ledger.daysUntil(tag, from: now)
            if tage == 1 { return Zusatz(wort: T("day.tomorrow")) }
            if tage > 1 { return Zusatz(wort: tag.shortDay) }
        }
        return Zusatz(wort: T(status.titleKey).kleinAmAnfang)
    }

    /// Seite des Dienstes zu dieser Nummer. `nil` ohne Nummer: Dann gäbe es dort nichts zu sehen.
    var dienstSeite: URL? { number.isEmpty ? nil : carrier.trackingURL(for: number) }

    /// Der eine Knopf im Kopf des Starts: nur bei einem überfälligen Paket und wenn die Zustellung gescheitert ist. Verzögert heißt, es kommt noch.
    func problemSchritt(now: Date = .now) -> ProblemSchritt? {
        guard isOpen, status == .problem || status == .attempted || Ledger.group(of: self, now: now) == .overdue else { return nil }
        guard let seite = dienstSeite else { return ProblemSchritt(titel: T("start.openShipment"), seite: nil) }
        return ProblemSchritt(titel: T("detail.open", carrier.displayName), seite: seite)
    }

    /// Eine Zeile als ein Satz für VoiceOver: „Kinderbett, Hermes, Problem“.
    func vorlesen(now: Date = .now) -> String {
        if Ledger.group(of: self, now: now) == .pickup { return vorlesenAbholung(now: now) }
        let teile: [String] = [displayTitle, hasName ? carrier.displayName : "", zusatz(now: now).ganz]
        return teile.filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// „Winterjacke, Code 4 8 2 9 1 3, Packstation 127, Lindenstraße 4, Abholen bis Dienstag, 29. Dezember, Noch 6 Tage“.
    func vorlesenAbholung(now: Date = .now) -> String {
        ([displayTitle, codeGesprochen, placeLine] + fristGesprochen(now: now)).filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// Die Frist ausgeschrieben, dazu die Tage, die das Klebeband zeigt. Leer ohne eingetragenen Tag.
    func fristGesprochen(now: Date = .now) -> [String] {
        guard let tag = pickupDeadline else { return [] }
        switch Frist(tag, now: now) {
        case .keine: return []
        case .laeuft(let tage): return [T("pickup.by", tag.fullDay), tage == 1 ? T("slip.day") : T("slip.days", tage)]
        case .letzterTag: return [T("slip.today")]
        case .vorbei: return [T("pickup.overdue", tag.fullDay)]
        }
    }

    /// Stand in der Einzelansicht. Lässt er sich für heute erneut eintragen, steht dabei, seit wann er gilt: „In Zustellung seit gestern“.
    func standText(now: Date = .now) -> String {
        let name = T(status.titleKey)
        guard canRepeatDelivery(now: now), let seit = events.last(where: { $0.status == status })?.date else { return name }
        return T("detail.since", name, Ledger.daysUntil(seit, from: now) == -1 ? T("day.yesterday") : seit.shortDay)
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

/// Der eine Blickfang der Startseite. Er gehört genau einer Sache.
enum StartKopf: Equatable {
    case heute([Shipment])
    case abholen(Shipment)
    case ausnahme(Shipment)
    case offen(Int)
    case leer

    /// Mehrere Pakete heute als ein Satz: „Heute: 3 Pakete, Laufschuhe, Druckerpapier, Teekanne“.
    static func vorlesenHeute(_ liste: [Shipment]) -> String {
        ([T("start.today.many", liste.count)] + liste.map(\.displayTitle)).joined(separator: ", ")
    }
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

/// Kopf der Retouren: Geld, das noch kommt, sonst die Zahl der offenen.
struct RetourenKopf: Equatable {
    let titel: String
    var satz = ""
    var zusatz = ""

    static func make(_ alle: [ReturnCase]) -> RetourenKopf {
        let offen = alle.filter { $0.phase != .done }
        let geschickt = offen.filter { $0.phase == .waitingRefund }
        let summe = Ledger.refundPendingSum(alle)
        if summe > 0 {
            return RetourenKopf(titel: summe.money(), satz: T("returns.sum.pending"),
                                zusatz: geschickt.count == 1 ? T("returns.sum.for.one", geschickt[0].title) : T("returns.sum.for.many", geschickt.count))
        }
        if offen.isEmpty { return RetourenKopf(titel: T("returns.empty.title")) }
        return RetourenKopf(titel: offen.count == 1 ? T("returns.open.one") : T("returns.open.many", offen.count),
                            satz: geschickt.isEmpty ? T("returns.open.notSent") : geschickt.count == offen.count ? T("returns.next.waiting") : "")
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
    let text: String
    var stark = false
    var knapp = false

    init(_ r: ReturnCase, now: Date = .now) {
        switch Ledger.nextStep(r, now: now) {
        case .sendBy(let tag):
            text = T("returns.next.send", tag.shortDay)
            stark = true
            knapp = Frist(tag, now: now).knapp
        case .sendLate:
            text = T("returns.next.sendLate")
            stark = true
            knapp = true
        case .checkRefund(let tag): text = T("returns.next.refund", tag.shortDay)
        case .refundLate:
            text = T("returns.next.refundLate")
            stark = true
        case .setDeadline:
            text = T("returns.next.setDeadline")
            stark = true
        case .none:
            text = r.refundedAt.map { T("returns.done.on", $0.shortDay) } ?? T("returns.next.waiting")
        }
    }
}

extension ReturnCase {
    /// Leer, solange kein Betrag eingetragen ist: Dann steht auch keiner da.
    var amountText: String { amount > 0 ? amount.money(currency) : "" }

    func vorlesen(now: Date = .now) -> String {
        [title, shop, amountText, RetourenSchritt(self, now: now).text].filter { !$0.isEmpty }.joined(separator: ", ")
    }
}

/// Zugestelltes nach Monaten, das Neueste zuerst.
struct ArchivMonat: Equatable, Identifiable {
    let id: Date
    let sendungen: [Shipment]

    static func make(_ liste: [Shipment], calendar: Calendar = .current) -> [ArchivMonat] {
        func tag(_ s: Shipment) -> Date { s.zugestelltAm ?? s.events.last?.date ?? s.createdAt }
        let monate = Dictionary(grouping: liste) { calendar.dateInterval(of: .month, for: tag($0))?.start ?? tag($0) }
        return monate.map { ArchivMonat(id: $0.key, sendungen: $0.value.sorted { tag($0) > tag($1) }) }.sorted { $0.id > $1.id }
    }

    /// „Dezember“, in anderen Jahren „Dezember 2025“.
    func titel(now: Date = .now, calendar: Calendar = .current) -> String {
        let diesesJahr = calendar.isDate(id, equalTo: now, toGranularity: .year)
        let name = diesesJahr ? id.formatted(.dateTime.month(.wide).locale(AppLang.locale))
                              : id.formatted(.dateTime.month(.wide).year().locale(AppLang.locale))
        return name.prefix(1).uppercased() + name.dropFirst()
    }
}
