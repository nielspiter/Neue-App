import Foundation
import Observation
import SwiftData
import UIKit

/// Nur für automatische Bildschirmfotos im Testbau (`-shotStage`): fester Tag, damit alle Bilder dieselben Zahlen und Daten zeigen.
enum Foto {
    static var an: Bool {
        #if DEBUG
        return UserDefaults.standard.object(forKey: "shotStage") != nil
        #else
        return false
        #endif
    }

    static var heute: Date? {
        guard an else { return nil }
        return Calendar.app.date(from: DateComponents(year: 2026, month: 12, day: 23, hour: 12))
    }

    /// Weitere Schalter der Bildschirmfotos (`-shotOhnePlus YES`, `-shotOhneRest YES`, `-shotAnkunft YES`, `-shotUnten YES`, `-shotMonat YES`).
    static func schalter(_ name: String) -> Bool { an && UserDefaults.standard.bool(forKey: name) }

    static var ziel: String? { an ? UserDefaults.standard.string(forKey: "shotOpen") : nil }

    /// `-shotBreite 320`: zeichnet die App so schmal wie das kleinste iPhone, das es als Simulator nicht mehr gibt.
    static var breite: CGFloat? {
        let b = UserDefaults.standard.double(forKey: "shotBreite")
        return an && b > 0 ? CGFloat(b) : nil
    }
}

/// Nur für Bildschirmfotos: Die App bleibt leer, bis der gewünschte Bildschirm offen ist. So wird nie versehentlich das Depot fotografiert.
@MainActor
@Observable
final class FotoZiel {
    static let shared = FotoZiel()

    /// Ziele, die im Erfassen liegen.
    nonisolated static let erfassen = ["erfassen", "erfassen-liest", "erfassen-unlesbar", "pruefen", "pruefen-zwei-gebuehren", "pruefen-steuer", "pruefen-gebuehr-fehlt", "pruefen-unsicher", "pruefen-summe", "pruefen-nachfrage", "pruefen-ganz", "pruefen-keine", "auszug",
                                               "pruefen-zwei-summen", "pruefen-vor-steuern", "pruefen-dollar", "pruefen-dollar-offen", "pruefen-dollar-warnung", "gutschrift",
                                               "hand", "hand-voll", "hand-frage"]

    var wartet = Foto.an && (["auswertung", "kosten", "position", "positionswert", "angaben", "verkaufte", "weitere", "steuer", "belege", "belegzeile", "summe"] + FotoZiel.erfassen)
        .contains(UserDefaults.standard.string(forKey: "shotOpen") ?? "")
    var begonnen = false
    var erreicht = false
    var blattOffen = false

    /// Ziele, bei denen auf der Unterseite noch ein Blatt aufgeht.
    nonisolated static let mitBlatt = ["kosten", "positionswert"]

    /// Öffnet das Blatt zu `ziel` und gibt das Bild erst frei, wenn es wirklich da ist. Schiebt sich die Unterseite noch herein, geht der erste
    /// Versuch verloren: dann noch einmal. Gelingt es nicht, bleibt das Bild leer, und der Lauf meldet es.
    func oeffneBlatt(_ ziel: String, _ setze: (Bool) -> Void) async {
        guard Foto.ziel == ziel, !blattOffen else { return }
        for _ in 0..<8 {
            try? await Task.sleep(nanoseconds: 700_000_000)
            guard !Task.isCancelled else { return }
            setze(true)
            for _ in 0..<20 where !blattOffen { try? await Task.sleep(nanoseconds: 100_000_000) }
            if blattOffen { break }
            guard !Task.isCancelled else { return }
            setze(false)
        }
        if blattOffen { wartet = false }
    }
}

/// Der eine Beispielbeleg der App: Begrüßung, „Was passiert“, Erfassen und Bezahlseite zeigen ihn, im Beispieldepot ist er der neueste Kauf.
enum Beispielbeleg {
    static let isin = "IE00BK5BQT80"
    static let name = "Vanguard FTSE All-World UCITS ETF (Dist)"
    static let stueck = 5.0, kurs = 126.10, kurswert = 630.50, gebuehr = 1.50
    static var datum: Date { Calendar.app.date(from: DateComponents(year: 2026, month: 11, day: 18, hour: 12)) ?? .now }
    static var tag: String { datum.local(date: .numeric, time: .omitted) }

    static var daten: BuchungsDaten {
        BuchungsDaten(datum: datum, art: .kauf, isin: isin, stueck: stueck, kurs: kurs, betrag: kurswert, gebuehren: gebuehr)
    }

    /// Text der Abrechnung, wie ihn die Texterkennung liefert.
    static var text: String { "Wertpapierabrechnung Kauf\nWertpapier " + name + "\n" + DemoDaten.zeilen(daten) }

    /// Nur für Bildschirmfotos und Tests: derselbe Beleg als gezeichnete Seite. `verwischt`: Beschriftungen, deren Wert auf dem Papier
    /// verwischt und darum wirklich nicht zu lesen ist.
    @MainActor
    static func seite(verwischt: [String] = [], ersetze: [String: String] = [:]) -> DokumentLeser.GelesenesDokument {
        let zeilen = ersetze.reduce(DemoDaten.zeilen(daten)) { $0.replacingOccurrences(of: $1.key, with: $1.value) }
        return zeichne("Wertpapierabrechnung Kauf\n" + name + "\n" + zeilen, verwischt: verwischt)
    }

    /// Nur für Bildschirmfotos und Tests: derselbe Beleg als hochkant und schief aufgenommenes Foto, daneben der Tisch. `rahmen` nennt je
    /// Zeile, wo ihre Ecken auf dem Foto liegen, so wie die Texterkennung es tut.
    @MainActor
    static func schiefesFoto(grad: CGFloat = 7) -> (bild: UIImage, zeilen: [Leseblick.Zeile]) {
        let seite = zeichne("Wertpapierabrechnung Kauf\n" + DemoDaten.zeilen(daten))
        guard let papier = seite.seiten.first else { return (UIImage(), []) }
        let groesse = CGSize(width: 1200, height: 1600), winkel = grad * .pi / 180
        let lage = CGAffineTransform(translationX: groesse.width / 2, y: groesse.height / 2).rotated(by: winkel).scaledBy(x: 1.3, y: 1.3)
            .translatedBy(x: -papier.size.width / 2, y: -papier.size.height / 2)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let bild = UIGraphicsImageRenderer(size: groesse, format: format).image { kontext in
            UIColor(red: 0.47, green: 0.38, blue: 0.3, alpha: 1).setFill()
            kontext.fill(CGRect(origin: .zero, size: groesse))
            kontext.cgContext.concatenate(lage)
            papier.draw(at: .zero)
        }
        let zeilen = seite.zeilen.map { zeile -> Leseblick.Zeile in
            let r = DokumentLeser.pixelRahmen(zeile.rahmen, bildgroesse: papier.size)
            return Leseblick.Zeile(text: zeile.text, links: CGPoint(x: r.minX, y: r.minY).applying(lage), rechts: CGPoint(x: r.maxX, y: r.minY).applying(lage),
                                   unten: CGPoint(x: r.minX, y: r.maxY).applying(lage))
        }
        return (bild, zeilen)
    }

    /// Zeichnet einen Belegtext als schmale Seite und gibt dazu, was die Texterkennung liefert: jede Zeile mit ihrer Lage.
    @MainActor
    static func zeichne(_ text: String, verwischt: [String] = []) -> DokumentLeser.GelesenesDokument {
        let groesse = CGSize(width: 660, height: 1100), links: CGFloat = 60, spalte: CGFloat = 540
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        var zeilen: [DokumentLeser.GeleseneZeile] = []
        let bild = UIGraphicsImageRenderer(size: groesse, format: format).image { kontext in
            UIColor.white.setFill()
            kontext.fill(CGRect(origin: .zero, size: groesse))
            func art(_ schrift: UIFont, _ deckung: CGFloat = 1) -> [NSAttributedString.Key: Any] {
                [.font: schrift, .foregroundColor: UIColor(white: 0.12, alpha: deckung)]
            }
            func schreibe(_ a: String, _ b: String, y: CGFloat, fett: Bool, wunsch: CGFloat) {
                func schrift(_ g: CGFloat) -> UIFont { fett ? .boldSystemFont(ofSize: g) : .systemFont(ofSize: g) }
                func breite(_ t: String, _ g: CGFloat) -> CGFloat { (t as NSString).size(withAttributes: art(schrift(g))).width }
                // Lange Zeilen etwas kleiner, damit links und rechts nichts zusammenstößt.
                var g = wunsch
                while g > 14, breite(a, g) + (b.isEmpty ? 0 : breite(b, g) + 24) > spalte { g -= 1 }
                let hoehe = ("Ag" as NSString).size(withAttributes: art(schrift(g))).height
                (a as NSString).draw(at: CGPoint(x: links, y: y), withAttributes: art(schrift(g)))
                let x = links + spalte - breite(b, g), unlesbar = verwischt.contains(a)
                if unlesbar {
                    // Mit dem Finger über die Tinte: viele blasse Abzüge übereinander, keine Ziffer bleibt erkennbar.
                    for i in 0..<26 { (b as NSString).draw(at: CGPoint(x: x + CGFloat(i * 3 - 60), y: y + CGFloat(i % 5) - 2), withAttributes: art(schrift(g), 0.05)) }
                } else {
                    (b as NSString).draw(at: CGPoint(x: x, y: y), withAttributes: art(schrift(g)))
                }
                let weite: CGFloat = b.isEmpty ? breite(a, g) : spalte
                // Wie Vision: normiert, Ursprung unten links.
                let rahmen = CGRect(x: links / groesse.width, y: (groesse.height - y - hoehe) / groesse.height,
                                    width: weite / groesse.width, height: hoehe / groesse.height)
                zeilen.append(DokumentLeser.GeleseneZeile(text: b.isEmpty || unlesbar ? a : a + "   " + b, rahmen: rahmen, seite: 0))
            }
            schreibe("Musterbank AG", "", y: 90, fett: true, wunsch: 36)
            for (i, zeile) in text.components(separatedBy: "\n").enumerated() {
                let teile = Herkunft.teile(zeile)
                schreibe(teile.links, teile.rechts, y: 190 + CGFloat(i) * 48, fett: i == 0, wunsch: i == 0 ? 30 : 28)
            }
        }
        return DokumentLeser.GelesenesDokument(text: zeilen.map(\.text).joined(separator: "\n"), zeilen: zeilen, seiten: [bild])
    }
}

/// Beispiel-Depot mit echten Wertpapieren für die leere Ansicht, Vorschauen und Bildschirmfotos (`-seedDemo YES`).
/// Kurse sind Beispielwerte, Stand ist immer sichtbar.
enum DemoDaten {
    struct Eintrag {
        var isin: String
        var name: String
        var art: PapierArt
        var stueck: Double
        var einstand: Double
        var kurs: Double
        var ter: Double?
        var land: String
        var branche: Branche
        var anbieter: String
    }

    static let positionen: [Eintrag] = [
        Eintrag(isin: "IE00BK5BQT80", name: "Vanguard FTSE All-World UCITS ETF (Dist)", art: .etf, stueck: 85, einstand: 9180,
                kurs: 128.40, ter: 0.22, land: LandName.welt, branche: .breit, anbieter: "Vanguard"),
        Eintrag(isin: "IE00B4L5Y983", name: "iShares Core MSCI World UCITS ETF (Acc)", art: .etf, stueck: 60, einstand: 5640,
                kurs: 108.90, ter: 0.20, land: LandName.welt, branche: .breit, anbieter: "iShares"),
        Eintrag(isin: "DE0008404005", name: "Allianz SE", art: .aktie, stueck: 15, einstand: 3735,
                kurs: 368.50, ter: nil, land: "DE", branche: .versicherung, anbieter: "Allianz"),
        Eintrag(isin: "DE0007236101", name: "Siemens AG", art: .aktie, stueck: 10, einstand: 1720,
                kurs: 221.30, ter: nil, land: "DE", branche: .industrie, anbieter: "Siemens"),
        Eintrag(isin: "DE0008430026", name: "Münchener Rück AG", art: .aktie, stueck: 4, einstand: 1880,
                kurs: 548.00, ter: nil, land: "DE", branche: .versicherung, anbieter: "Munich Re")
    ]

    /// Buchungen: (Tage zurück, Art, ISIN, Stück, Kurs, Betrag, Gebühren, Steuern)
    /// Die ersten Käufe liegen über ein Jahr zurück; zusammen ergeben alle Buchungen genau den Bestand oben.
    static let buchungen: [(Int, BuchungsArt, String, Double, Double, Double, Double, Double)] = [
        (520, .kauf, "IE00BK5BQT80", 60, 102.83, 6169.80, 4.90, 0),
        (510, .kauf, "IE00B4L5Y983", 50, 92.344, 4617.20, 4.90, 0),
        (500, .kauf, "DE0008404005", 15, 248.6733, 3730.10, 4.90, 0),
        (490, .kauf, "DE0007236101", 10, 171.51, 1715.10, 4.90, 0),
        (480, .kauf, "DE0008430026", 3, 466.7333, 1400.20, 4.90, 0),
        (300, .kauf, "IE00BK5BQT80", 20, 118.42, 2368.40, 4.90, 0),
        (240, .ausschuettung, "IE00BK5BQT80", 80, 0.21, 16.80, 0, 0),
        (215, .ausschuettung, "DE0007236101", 10, 5.20, 52.00, 0, 0),
        (190, .kauf, "DE0008430026", 1, 470.00, 470.00, 4.90, 0),
        (160, .ausschuettung, "DE0008404005", 15, 15.40, 231.00, 0, 0),
        (150, .ausschuettung, "IE00BK5BQT80", 80, 0.68, 54.40, 0, 0),
        (148, .ausschuettung, "DE0008430026", 4, 20.00, 80.00, 0, 0),
        (120, .kauf, "IE00B4L5Y983", 10, 101.30, 1013.00, 4.90, 0),
        (60, .ausschuettung, "IE00BK5BQT80", 80, 0.37, 29.60, 0, 0),
        (35, .kauf, "IE00BK5BQT80", 5, 126.10, 630.50, 1.50, 0),
        (8, .ausschuettung, "IE00BK5BQT80", 85, 0.19, 16.15, 0, 0)
    ]

    /// Stand der Beispielkurse: drei Tage vor heute, an einem Handelstag.
    static func stand(_ heute: Date = .now) -> Date { handelstag(vor: 3, heute) }

    /// Am Wochenende gibt es keine Abrechnung: dann der Freitag davor.
    static func handelstag(vor tage: Int, _ heute: Date) -> Date {
        var tag = Calendar.app.date(byAdding: .day, value: -tage, to: heute) ?? heute
        while Calendar.app.isDateInWeekend(tag) { tag = Calendar.app.date(byAdding: .day, value: -1, to: tag) ?? tag }
        return tag
    }

    /// Einbehaltene Steuer der Beispiel-Ausschüttungen: Deutschland mit Freistellungsauftrag keine, Österreich KESt. Die Schweizer
    /// Verrechnungssteuer fällt nur auf Schweizer Erträge an, und im Beispiel ist kein Schweizer Papier.
    static func steuersatz(_ land: Steuerland) -> Double {
        switch land {
        case .de: return 0
        case .at: return Rechner.kestAT
        case .ch: return 0
        }
    }

    /// Die Zeilen, die auf einer solchen Abrechnung stünden (nur Beispieldepot; dort steht „Beispiel“ darunter).
    static func zeilen(_ b: BuchungsDaten, waehrung: String = Steuerland.aktuell.waehrung) -> String {
        func zahl(_ wert: Double, _ stellen: ClosedRange<Int> = 2...2) -> String {
            wert.formatted(.number.precision(.fractionLength(stellen)).locale(Locale(identifier: "de_DE")))
        }
        let tag = b.datum.formatted(Date.FormatStyle(date: .numeric, time: .omitted, locale: Locale(identifier: "de_DE"), calendar: .app))
        var liste = ["ISIN " + b.isin]
        if b.art == .ausschuettung {
            liste += ["Zahltag " + tag, "Stück " + zahl(b.stueck, 0...4), "Bruttobetrag \(waehrung) " + zahl(b.betrag)]
            if b.steuern > 0 { liste.append("Kapitalertragsteuer \(waehrung) " + zahl(b.steuern)) }
        } else {
            liste += ["Schlusstag " + tag, "Stück " + zahl(b.stueck, 0...4), "Kurs \(waehrung) " + zahl(b.kurs, 2...4),
                      "Kurswert \(waehrung) " + zahl(b.betrag), "Ordergebühr \(waehrung) " + zahl(b.gebuehren)]
        }
        let ende = b.art == .ausschuettung ? Rechner.netto(b) : b.art == .verkauf ? b.betrag - b.gebuehren - b.steuern : b.betrag + b.gebuehren
        liste.append("Ausmachender Betrag \(waehrung) " + zahl(ende))
        return liste.joined(separator: "\n")
    }

    static var positionsDaten: [PositionsDaten] {
        positionen.map {
            PositionsDaten(isin: $0.isin, name: $0.name, art: $0.art, stueck: $0.stueck, einstand: $0.einstand, kurs: $0.kurs,
                           kursStand: stand(), ter: $0.ter, land: $0.land, branche: $0.branche.rawValue, anbieter: $0.anbieter)
        }
    }

    /// Beispieldepot entfernen (Knopf oder erster eigener Beleg).
    @MainActor
    static func entferne(aus context: ModelContext) {
        nimmWeg(aus: context)
        context.sichere()
    }

    /// Ohne zu sichern: Das Beispiel geht zusammen mit dem ersten eigenen Beleg oder gar nicht.
    static func nimmWeg(aus context: ModelContext) {
        ((try? context.fetch(FetchDescriptor<Position>())) ?? []).filter(\.beispiel).forEach { context.delete($0) }
        ((try? context.fetch(FetchDescriptor<Buchung>())) ?? []).filter(\.beispiel).forEach { context.delete($0) }
    }

    /// Nur für Bildschirmfotos (`-seedOne YES`): der erste eigene Beleg, auf dem Weg des Erfassens gespeichert.
    @MainActor
    static func ersterBeleg(in context: ModelContext) {
        Verbuchung.speichere(Beispielbeleg.daten, name: Beispielbeleg.name, papierArt: .etf, quelle: .dokument,
                             belegZeilen: zeilen(Beispielbeleg.daten), darfNeuePosition: true, in: context)
    }

    /// Nur für Bildschirmfotos und Tests: Depotauszug mit fünf Papieren, der keinen Kaufpreis nennt.
    static let auszugText = """
    Depotauszug per 30.11.2026
    Stück Bezeichnung ISIN Kurs Kurswert
    85 Stk. Vanguard FTSE All-World UCITS ETF
    IE00BK5BQT80 110,20 EUR 9.367,00 EUR
    60 Stk. iShares Core MSCI World UCITS ETF
    IE00B4L5Y983 98,50 EUR 5.910,00 EUR
    15 Stk. Allianz SE
    DE0008404005 268,40 EUR 4.026,00 EUR
    10 Stk. Siemens AG
    DE0007236101 184,60 EUR 1.846,00 EUR
    4 Stk. Münchener Rück AG
    DE0008430026 492,00 EUR 1.968,00 EUR
    Depotwert gesamt 23.117,00 EUR
    """

    /// Nur für Bildschirmfotos und Tests: österreichischer Verkauf mit Verlust, die Bank schreibt KESt gut.
    static let gutschriftText = """
    Wertpapier-Abrechnung Verkauf
    Wertpapier: OMV AG Aktien o.N.
    ISIN AT0000743059
    Handelstag 04.11.2026
    Stück 50
    Kurs 30,00 EUR
    Kurswert EUR 1.500,00
    Eigene Spesen EUR 10,00
    KESt-Gutschrift aus Verlustausgleich EUR 41,25
    Zu Ihren Gunsten EUR 1.531,25
    """

    /// Nur für Bildschirmfotos und Tests: Briefdatum über dem Schlusstag und zwei Gebühren, die zusammen das eine Feld ergeben.
    static let zweiGebuehrenText = """
    Wertpapierabrechnung Kauf
    Datum 19.11.2026
    Siemens AG
    ISIN DE0007236101
    Schlusstag 18.11.2026
    Stück 5
    Kurs EUR 220,00
    Kurswert EUR 1.100,00
    Provision EUR 4,90
    Börsengebühr EUR 1,50
    Valuta 20.11.2026
    Ausmachender Betrag EUR 1.106,40
    """

    /// Nur für Bildschirmfotos und Tests: Abrechnung eines Neobrokers. „GESAMT“ steht zweimal da, vor und nach der Gebühr.
    static let zweiSummenText = """
    WERTPAPIERABRECHNUNG
    Datum 19.11.2026
    Market-Order Kauf am 18.11.2026, um 17:39 Uhr
    Siemens AG 4 Stk. 121,20 EUR 484,80 EUR
    Namens-Aktien o.N.
    ISIN DE0007236101
    GESAMT 484,80 EUR
    ABRECHNUNG
    Fremdkostenzuschlag -1,00 EUR
    GESAMT -485,80 EUR
    """

    /// Nur für Bildschirmfotos und Tests: Die Gebühr ist nicht zu lesen, und kein ausmachender Betrag hilft weiter.
    static let ohneSummeText = """
    Wertpapierabrechnung Kauf
    Siemens AG
    ISIN DE0007236101
    Schlusstag 18.11.2026
    Stück 5
    Kurs EUR 220,00
    Kurswert EUR 1.100,00
    Provision
    """

    /// Nur für Bildschirmfotos und Tests: Verkauf mit einer Summe vor Steuern; die Steuer steht auf einer eigenen Mitteilung.
    static let vorSteuernText = """
    Wertpapierverkauf
    Siemens AG
    ISIN DE0007236101
    Geschäftstag 18.11.2026
    St. 20 EUR 221,30
    Kurswert EUR 4.426,00
    Provision EUR 9,90-
    Zu Ihren Gunsten vor Steuern
    20.11.2026 EUR 4.416,10
    Den Endbetrag nennt Ihre Steuermitteilung.
    """

    /// Nur für Bildschirmfotos und Tests: Ausschüttung in Dollar mit Punkt statt Komma und verkehrt beschriftetem Kurs.
    static let dollarText = """
    DIVIDENDE
    Dividende mit Ex-Datum 17.11.2026.
    POSITION ANZAHL ERTRAG BETRAG
    Apple Inc.
    US0378331005 12.000000 Stücke 2.1 USD
    25.20 USD
    GESAMT 25.20 USD
    Quellensteuer für US-Emittenten -3.78 USD
    Zwischensumme 21.42 USD
    Zwischensumme 1.073 USD/EUR 19.97 EUR
    GESAMT 19.97 EUR
    VERRECHNUNGSKONTO DATUM DER ZAHLUNG BETRAG
    XX 25.11.2026 19.97 EUR
    """

    /// Nur für Bildschirmfotos und Tests: Ausschüttung, die auch die Summe nur in Dollar nennt.
    static let dollarOffenText = """
    Dividendengutschrift
    Wertpapier Apple Inc.
    ISIN US0378331005
    Stück 12
    Dividende pro Stück 2,50 USD
    Bruttobetrag 30,00 USD
    Quellensteuer 4,50 USD
    Devisenkurs EUR/USD 1,1348
    Valuta 25.11.2026
    Endbetrag 25,50 USD
    """

    /// Nur für Bildschirmfotos und Tests: Ausschüttung, deren Steuer nicht zu lesen ist.
    static let steuerOffenText = """
    Ausschüttung Investmentfonds
    Vanguard FTSE All-World UCITS ETF (Dist)
    ISIN IE00BK5BQT80
    Zahltag 15.12.2026
    Stück 85
    Ausschüttung pro Stück EUR 0,19
    Bruttobetrag EUR 16,15
    Kapitalertragsteuer
    """

    /// Nur für Bildschirmfotos (`-seedSale YES`): zehn Stück der größten Position verkauft.
    @MainActor
    static func teilverkauf(in context: ModelContext, heute: Date) {
        let e = positionen[0]
        let verkauf = BuchungsDaten(datum: handelstag(vor: 20, heute), art: .verkauf, isin: e.isin, stueck: 10, kurs: 127.20, betrag: 1272, gebuehren: 4.90)
        Verbuchung.speichere(verkauf, name: e.name, papierArt: e.art, quelle: .dokument, belegZeilen: zeilen(verkauf), darfNeuePosition: true, in: context)
    }

    /// Nur für Bildschirmfotos (`-seedFee YES`): eine Gebühr, die zu keinem Wertpapier gehört.
    @MainActor
    static func gebuehrOhneBestand(in context: ModelContext, heute: Date) {
        let b = BuchungsDaten(datum: handelstag(vor: 12, heute), art: .gebuehr, isin: "", betrag: 9.90)
        Verbuchung.speichere(b, name: "Musterbank AG", papierArt: .aktie, quelle: .hand, darfNeuePosition: true, in: context)
    }

    /// Nur für Bildschirmfotos (`-seedZustand alt|viele|ohnepreis|eine`): besondere Zustände des Depots, nach `insert` oder `ersterBeleg`.
    @MainActor
    static func zustand(_ name: String, in context: ModelContext, heute: Date) {
        let alle = (try? context.fetch(FetchDescriptor<Position>())) ?? []
        func position(_ isin: String) -> Position? { alle.first { $0.isin == isin } }
        switch name {
        case "alt":
            // Stand vor 84 Tagen, mit den Kursen von damals.
            let stand = Calendar.app.date(from: DateComponents(year: 2026, month: 9, day: 30, hour: 12)) ?? heute
            let kurse = ["IE00BK5BQT80": 92.10, "IE00B4L5Y983": 78.40, "DE0008404005": 262.00, "DE0007236101": 141.50, "DE0008430026": 398.00]
            for p in alle {
                p.letzterKurs = kurse[p.isin] ?? p.letzterKurs
                p.kursStand = stand
            }
        case "viele":
            let weitere: [(String, String, Double, Double, Double)] = [
                ("DE0007164600", "SAP SE", 9, 1530, 212.40), ("DE000BASF111", "BASF SE", 30, 1410, 43.20), ("DE0005557508", "Deutsche Telekom AG", 40, 880, 29.60),
                ("US0378331005", "Apple Inc.", 5, 790, 201.10), ("DE0005552004", "DHL Group", 20, 760, 39.90), ("DE000A1EWWW0", "adidas AG", 3, 590, 182.50),
                ("DE0008232125", "Deutsche Lufthansa AG", 60, 450, 7.10)
            ]
            for w in weitere {
                context.insert(Position(isin: w.0, name: w.1, art: .aktie, stueck: w.2, einstand: w.3, letzterKurs: w.4, kursStand: stand(heute)))
            }
        case "ohnepreis":
            for p in [position("IE00B4L5Y983"), position("DE0007236101")].compactMap({ $0 }) {
                p.einstandUnbekannt = true
                p.einstand = 0
            }
        case "eine":
            alle.first?.letzterKurs = 134.20
            alle.first?.kursStand = stand(heute)
        default: break
        }
        context.sichere()
    }

    /// `alsBeispiel: false` nur für automatische Bildschirmfotos.
    @MainActor
    static func insert(into context: ModelContext, heute: Date = .now, alsBeispiel: Bool = true) {
        let standDatum = stand(heute)
        for e in positionen {
            let position = Position(isin: e.isin, name: e.name, art: e.art, stueck: e.stueck, einstand: e.einstand, letzterKurs: e.kurs,
                                    kursStand: standDatum, laufendeKostenProzent: e.ter, land: e.land, branche: e.branche.rawValue,
                                    anbieter: e.anbieter)
            position.kursVonHand = true
            position.beispiel = alsBeispiel
            context.insert(position)
        }
        let namen = Dictionary(uniqueKeysWithValues: positionen.map { ($0.isin, $0.name) })
        for b in buchungen {
            let datum = handelstag(vor: b.0, heute)
            let steuer = b.1 == .ausschuettung ? Rechner.runde(b.5 * steuersatz(.aktuell)) : b.7
            let buchung = Buchung(datum: datum, art: b.1, isin: b.2, name: namen[b.2] ?? "", stueck: b.3, kurs: b.4, betrag: b.5,
                                  gebuehren: b.6, steuern: steuer, quelle: .dokument)
            buchung.belegZeilen = zeilen(buchung.daten)
            buchung.beispiel = alsBeispiel
            context.insert(buchung)
        }
        context.sichere()
    }
}
