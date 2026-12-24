import Foundation
import UIKit
import Vision
import PDFKit

/// Was aus einer Wertpapier-Abrechnung oder Gutschrift herausgelesen wurde. Jeder Wert kann fehlen;
/// der Nutzer prüft und korrigiert alles vor dem Speichern.
struct ErkannteAbrechnung: Equatable {
    var art: BuchungsArt?
    var isin: String?
    var name: String?
    var stueck: Double?
    /// Kurs je Stück; bei Ausschüttungen der Betrag je Stück.
    var kurs: Double?
    var kurswert: Double?
    /// Summe aller Gebühren (Provision, Ordergebühr, fremde Spesen, Börsengebühr ...).
    var gebuehren: Double?
    var kapitalertragsteuer: Double?
    var solidaritaetszuschlag: Double?
    var kirchensteuer: Double?
    /// Beim Verkauf gutgeschriebene Steuer (Verlustausgleich), als positiver Betrag.
    var steuergutschrift: Double?
    var bruttobetrag: Double?
    var ausmachenderBetrag: Double?
    var datum: Date?
    /// Im Ausland einbehaltene Quellensteuer, in Heimatwährung.
    var quellensteuer: Double?
    /// Fremde Währung, in der Beträge auf dem Beleg stehen (z. B. „USD“); `nil` = alles in Heimatwährung.
    var fremdwaehrung: String?
    /// Heimatwährung je Einheit der fremden Währung laut Beleg; `nil` = kein Umrechnungskurs gefunden.
    var umrechnung: Double?
    /// Der Kurs passt nicht zum ausmachenden Betrag in Heimatwährung (oder erst umgekehrt gelesen): alle umgerechneten Felder prüfen.
    var umrechnungUnsicher = false
    /// Felder, die in fremder Währung dastehen, aber ohne Umrechnungskurs leer bleiben mussten.
    var ohneKurs: Set<PruefFeld> = []
    /// Der ausmachende Betrag steht ohne Umrechnung in Heimatwährung da.
    var ausmachendInHeim = false
    /// Woher jeder Wert stammt: Nummern der Zeilen im gelesenen Text (bei Summen mehrere). Nur der Leser trägt sie ein; ein errechneter
    /// Wert hat keine. Kurswert und Bruttobetrag stehen getrennt, weil erst die Art entscheidet, welcher der Betrag der Buchung ist.
    var fundstellen: [PruefFeld: [Int]] = [:]
    var zeileKurswert: Int?
    var zeileBrutto: Int?
    var zeileAusmachend: Int?
    /// Das Datum stand ohne eindeutige Beschriftung da, und der Beleg nennt mehrere: nachfragen.
    var datumUnsicher = false
    /// Gelesen wurde nicht der Handelstag, sondern Valuta, Zahltag, Ex-Tag oder ein Tag mit unbekannter Bezeichnung. Bei Kauf und Verkauf
    /// zählt der Handelstag (auch für das Steuerjahr): Dann wird immer gefragt.
    var datumNebentag = false
    /// Betrag, Gebühren und Steuern ergeben nicht den ausmachenden Betrag des Belegs.
    var abgleichOffen = false
    /// Eine Gebühr hat keine lesbare Zahl oder steht zweimal gleich da, und kein ausmachender Betrag entscheidet, was gilt.
    var gebuehrenUnsicher = false

    /// Zeilen, aus denen der Wert dieses Felds gelesen wurde. Leer, wenn er errechnet ist oder fehlt.
    func fundstelle(_ feld: PruefFeld) -> [Int] {
        guard feld == .betrag else { return fundstellen[feld] ?? [] }
        if art == .ausschuettung { return bruttobetrag == nil ? [] : zeileBrutto.map { [$0] } ?? [] }
        return kurswert == nil ? [] : zeileKurswert.map { [$0] } ?? []
    }

    /// Einbehaltene minus gutgeschriebene Steuer; unter null, wenn die Bank mehr gutschreibt, als sie einbehält.
    var steuern: Double {
        (kapitalertragsteuer ?? 0) + (solidaritaetszuschlag ?? 0) + (kirchensteuer ?? 0) - (steuergutschrift ?? 0)
    }

    /// Brauchbar ist eine Lesung erst mit Art und Stück oder Betrag. Nur dann zählt sie als eine der Gratis-Auslesungen.
    var brauchbar: Bool { art != nil && (stueck != nil || betrag != nil) }

    /// Betrag für die Buchung: Kurswert bei Kauf/Verkauf, Bruttobetrag bei Ausschüttungen.
    var betrag: Double? {
        if art == .ausschuettung {
            if let bruttobetrag { return bruttobetrag }
            if let ausmachenderBetrag { return Rechner.runde(ausmachenderBetrag + steuern + (quellensteuer ?? 0)) }
            if let stueck, let kurs { return Rechner.runde(stueck * kurs) }
            return nil
        }
        if let kurswert { return kurswert }
        if let stueck, let kurs { return Rechner.runde(stueck * kurs) }
        if let ausmachenderBetrag { return Rechner.runde(ausmachenderBetrag - (gebuehren ?? 0)) }
        return nil
    }

    /// Vermutete Art des Wertpapiers nach dem Namen.
    var papierArt: PapierArt {
        let klein = (name ?? "").lowercased()
        if klein.contains("etf") || klein.contains("ucits") || klein.contains("index fund") { return .etf }
        if klein.contains("anleihe") || klein.contains("bond") || klein.contains("schuldv") { return .anleihe }
        if klein.contains("fonds") || klein.contains("fund") { return .fonds }
        return .aktie
    }

    /// Wie viele Felder gefunden wurden (0 = nichts erkannt).
    var anzahlFelder: Int {
        let werte: [Any?] = [art, isin, name, stueck, kurs, kurswert, gebuehren, kapitalertragsteuer, solidaritaetszuschlag,
                             kirchensteuer, bruttobetrag, ausmachenderBetrag, datum, quellensteuer]
        return werte.filter { $0 != nil }.count
    }
}

/// Liest Abrechnungen auf dem Gerät: Texterkennung mit Apple Vision, dann ein einfacher Parser für typische deutsche
/// Wertpapier-Abrechnungen. Es wird nichts übertragen.
enum DokumentLeser {
    // MARK: Texterkennung (Apple Vision, auf dem Gerät)

    struct TextStueck: @unchecked Sendable {
        var rahmen: CGRect
        var text: String
    }

    /// Eine erkannte Zeile mit ihrem Rahmen auf der Seite (Vision: normiert 0…1, Ursprung unten links).
    struct GeleseneZeile {
        var text: String
        var rahmen: CGRect
        /// Index in `GelesenesDokument.seiten`.
        var seite: Int
    }

    /// Ergebnis des Lesens: Text für den Parser, Zeilen mit Rahmen und verkleinerte Seitenbilder für den Originalausschnitt.
    /// Datenschutz: Seitenbilder und Zeilen bleiben nur im Speicher, solange geprüft wird. Sie werden nie gespeichert
    /// und nie übertragen.
    struct GelesenesDokument {
        var text: String
        var zeilen: [GeleseneZeile] = []
        var seiten: [UIImage] = []

        static var leer: GelesenesDokument { GelesenesDokument(text: "") }
    }

    /// Längste Seite der Seitenbilder für den Ausschnitt (spart Speicher).
    static let maxSeitenPixel: CGFloat = 1500

    /// Text aus mehreren Fotos (Seiten) einer Abrechnung.
    static func text(aus bilder: [UIImage]) async -> String {
        await lies(aus: bilder).text
    }

    /// Text aus einem PDF: zuerst der eingebettete Text, sonst Texterkennung auf den ersten Seiten.
    static func text(ausPDF url: URL) async -> String {
        await lies(ausPDF: url).text
    }

    /// Liest mehrere Fotos (Seiten): Text, Zeilen mit Rahmen und aufrecht neu gezeichnete, verkleinerte Seitenbilder.
    static func lies(aus bilder: [UIImage]) async -> GelesenesDokument {
        var texte: [String] = []
        var zeilen: [GeleseneZeile] = []
        var seiten: [UIImage] = []
        for bild in bilder {
            guard let cg = bild.cgImage else { continue }
            let ausrichtung = orientierung(bild.imageOrientation)
            let gruppen = await Task.detached(priority: .userInitiated) {
                DokumentLeser.zeilenGruppen(DokumentLeser.erkenneStuecke(cg, ausrichtung: ausrichtung))
            }.value
            texte.append(gruppenText(gruppen))
            // Vision liefert die Rahmen im aufrechten Bild (Ausrichtung wurde übergeben); die neu gezeichnete Seite ist aufrecht (.up).
            let index = seiten.count
            seiten.append(aufrecht(bild, maxPixel: maxSeitenPixel))
            zeilen += gruppen.map { GeleseneZeile(text: zeileText($0), rahmen: zeilenRahmen($0), seite: index) }
        }
        return GelesenesDokument(text: texte.joined(separator: "\n"), zeilen: zeilen, seiten: seiten)
    }

    /// Liest ein PDF. Der Text kommt wie bisher zuerst aus dem eingebetteten Text; Zeilen-Rahmen und Seitenbilder
    /// kommen immer aus den gerenderten ersten Seiten (Texterkennung auf dem Gerät).
    static func lies(ausPDF url: URL) async -> GelesenesDokument {
        guard let daten = try? Data(contentsOf: url) else { return .leer }
        return await lies(ausPDFDaten: daten)
    }

    static func lies(ausPDFDaten daten: Data) async -> GelesenesDokument {
        guard let dokument = PDFDocument(data: daten) else { return .leer }
        var bilder: [UIImage] = []
        for index in 0..<min(dokument.pageCount, 4) {
            guard let seite = dokument.page(at: index) else { continue }
            let rahmen = seite.bounds(for: .mediaBox)
            let faktor = 2000 / max(rahmen.width, 1)
            bilder.append(seite.thumbnail(of: CGSize(width: rahmen.width * faktor, height: rahmen.height * faktor), for: .mediaBox))
        }
        var gelesen = await lies(aus: bilder)
        if let eingebettet = dokument.string, eingebettet.range(of: isinMuster, options: .regularExpression) != nil {
            gelesen.text = eingebettet
        }
        return gelesen
    }

    /// Zeichnet ein Bild aufrecht (.up) und höchstens `maxPixel` an der längsten Seite neu (Maßstab 1, also Punkte = Pixel).
    static func aufrecht(_ bild: UIImage, maxPixel: CGFloat) -> UIImage {
        let groesse = CGSize(width: bild.size.width * bild.scale, height: bild.size.height * bild.scale)
        let faktor = min(1, maxPixel / max(groesse.width, groesse.height, 1))
        let ziel = CGSize(width: max(1, (groesse.width * faktor).rounded()), height: max(1, (groesse.height * faktor).rounded()))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: ziel, format: format).image { kontext in
            UIColor.white.setFill()
            kontext.fill(CGRect(origin: .zero, size: ziel))
            bild.draw(in: CGRect(origin: .zero, size: ziel))
        }
    }

    /// Vision-Rahmen (normiert, Ursprung unten links) in Pixel eines aufrechten Bildes (Ursprung oben links).
    static func pixelRahmen(_ normiert: CGRect, bildgroesse: CGSize) -> CGRect {
        CGRect(x: normiert.minX * bildgroesse.width,
               y: (1 - normiert.maxY) * bildgroesse.height,
               width: normiert.width * bildgroesse.width,
               height: normiert.height * bildgroesse.height)
    }

    /// Ausschnitt um eine Zeile: oben/unten 40 % der Zeilenhöhe Rand, links/rechts 2 % der Bildbreite, auf das Bild begrenzt.
    static func ausschnittRahmen(_ normiert: CGRect, bildgroesse: CGSize) -> CGRect? {
        let pixel = pixelRahmen(normiert, bildgroesse: bildgroesse)
        let mitRand = pixel.insetBy(dx: -bildgroesse.width * 0.02, dy: -pixel.height * 0.4)
        let begrenzt = mitRand.intersection(CGRect(origin: .zero, size: bildgroesse)).integral
        guard !begrenzt.isNull, begrenzt.width >= 2, begrenzt.height >= 2 else { return nil }
        return begrenzt
    }

    /// Schneidet den Bereich einer Zeile aus einer aufrechten Seite (nur im Speicher).
    static func ausschnitt(_ zeile: GeleseneZeile, seiten: [UIImage]) -> UIImage? {
        guard seiten.indices.contains(zeile.seite), let cg = seiten[zeile.seite].cgImage,
              let rahmen = ausschnittRahmen(zeile.rahmen, bildgroesse: CGSize(width: cg.width, height: cg.height)),
              let teil = cg.cropping(to: rahmen) else { return nil }
        return UIImage(cgImage: teil)
    }

    static func erkenneText(_ bild: CGImage, ausrichtung: CGImagePropertyOrientation) -> String {
        zeilenText(erkenneStuecke(bild, ausrichtung: ausrichtung))
    }

    /// Erkannte Textstücke mit Rahmen (Vision, auf dem Gerät).
    static func erkenneStuecke(_ bild: CGImage, ausrichtung: CGImagePropertyOrientation) -> [TextStueck] {
        let anfrage = VNRecognizeTextRequest()
        anfrage.recognitionLevel = .accurate
        anfrage.recognitionLanguages = ["de-DE", "en-US"]
        anfrage.usesLanguageCorrection = false
        let handler = VNImageRequestHandler(cgImage: bild, orientation: ausrichtung, options: [:])
        do {
            try handler.perform([anfrage])
        } catch {
            return []
        }
        var stuecke: [TextStueck] = []
        for beobachtung in anfrage.results ?? [] {
            if let kandidat = beobachtung.topCandidates(1).first {
                stuecke.append(TextStueck(rahmen: beobachtung.boundingBox, text: kandidat.string))
            }
        }
        return stuecke
    }

    /// Setzt erkannte Textstücke zu Zeilen zusammen: Stücke auf gleicher Höhe bilden eine Zeile (links nach rechts).
    /// Vision liefert Rahmen mit Ursprung unten links (0…1).
    static func zeilenText(_ stuecke: [TextStueck]) -> String {
        gruppenText(zeilenGruppen(stuecke))
    }

    private static func gruppenText(_ gruppen: [[TextStueck]]) -> String {
        gruppen.map { zeileText($0) }.joined(separator: "\n")
    }

    /// Stücke je Zeile, von oben nach unten; innerhalb der Zeile von links nach rechts.
    static func zeilenGruppen(_ stuecke: [TextStueck]) -> [[TextStueck]] {
        let sortiert = stuecke.sorted { $0.rahmen.midY > $1.rahmen.midY }
        var zeilen: [[TextStueck]] = []
        for stueck in sortiert {
            if let erstes = zeilen.last?.first,
               abs(erstes.rahmen.midY - stueck.rahmen.midY) < max(erstes.rahmen.height, stueck.rahmen.height) * 0.5 {
                zeilen[zeilen.count - 1].append(stueck)
            } else {
                zeilen.append([stueck])
            }
        }
        return zeilen.map { zeile in zeile.sorted { $0.rahmen.minX < $1.rahmen.minX } }
    }

    private static func zeileText(_ zeile: [TextStueck]) -> String {
        zeile.map { $0.text }.joined(separator: "   ")
    }

    /// Vereinigung der Rahmen aller Stücke einer Zeile.
    private static func zeilenRahmen(_ zeile: [TextStueck]) -> CGRect {
        zeile.dropFirst().reduce(zeile.first?.rahmen ?? .zero) { $0.union($1.rahmen) }
    }

    static func orientierung(_ ausrichtung: UIImage.Orientation) -> CGImagePropertyOrientation {
        switch ausrichtung {
        case .up: return .up
        case .down: return .down
        case .left: return .left
        case .right: return .right
        case .upMirrored: return .upMirrored
        case .downMirrored: return .downMirrored
        case .leftMirrored: return .leftMirrored
        case .rightMirrored: return .rightMirrored
        @unknown default: return .up
        }
    }

    // MARK: Parser

    static let isinMuster = "\\b[A-Z]{2}[A-Z0-9]{9}[0-9]\\b"

    /// Liest eine typische deutsche Wertpapier-Abrechnung oder Ausschüttungs-Gutschrift.
    /// Beträge in fremder Währung werden mit dem Umrechnungskurs des Belegs umgerechnet; ohne Kurs bleiben sie leer,
    /// damit nie ein Dollar-Betrag als Euro erscheint.
    static func parse(text: String, heim: String = Steuerland.aktuell.waehrung) -> ErkannteAbrechnung {
        let gelesen = parse(text: text, heim: heim, kurs: nil)
        guard let kurs = gelesen.umrechnung, probe(gelesen) == false else { return angeglichen(gelesen) }
        // Manche Banken drucken „USD/EUR 1,0850“ und meinen Dollar je Euro. Passt nur der Kehrwert, gilt er, aber mit Rückfrage.
        var andersherum = parse(text: text, heim: heim, kurs: 1 / kurs)
        if probe(andersherum) == true {
            andersherum.umrechnungUnsicher = true
            return angeglichen(andersherum)
        }
        var unklar = gelesen
        unklar.umrechnungUnsicher = true
        return unklar
    }

    /// Passt der umgerechnete Betrag zum ausmachenden Betrag, der in Heimatwährung auf dem Beleg steht? `nil` = nicht prüfbar.
    static func probe(_ e: ErkannteAbrechnung) -> Bool? {
        guard e.ausmachendInHeim, let ende = e.ausmachenderBetrag, ende > 0 else { return nil }
        let abzug = e.steuern + (e.quellensteuer ?? 0), gebuehr = e.gebuehren ?? 0
        let erwartet: Double
        switch e.art ?? .kauf {
        case .ausschuettung:
            guard let brutto = e.bruttobetrag else { return nil }
            erwartet = brutto - abzug - gebuehr
        case .verkauf:
            guard let wert = e.kurswert else { return nil }
            erwartet = wert - abzug - gebuehr
        default:
            guard let wert = e.kurswert else { return nil }
            erwartet = wert + gebuehr
        }
        return abs(erwartet - ende) <= max(0.05, ende * 0.01)
    }

    /// Betrag, Gebühren und Steuern gegen den ausmachenden Betrag des Belegs.
    struct Abgleich: Equatable {
        var gerechnet: Double
        var beleg: Double
        var passt: Bool
    }

    /// `nil`, wenn der Beleg keinen ausmachenden Betrag in Heimatwährung nennt. In Heimatwährung muss es auf den Cent aufgehen, nach einer
    /// Umrechnung bleibt so viel Spielraum, wie ein auf vier Stellen gedruckter Kurs verursacht.
    static func abgleich(_ e: ErkannteAbrechnung, betrag: Double?, gebuehren: Double, steuern: Double, quellensteuer: Double) -> Abgleich? {
        guard e.ausmachendInHeim || e.fremdwaehrung == nil, let ende = e.ausmachenderBetrag, ende > 0, let betrag, betrag > 0 else { return nil }
        let gerechnet: Double
        switch e.art ?? .kauf {
        case .kauf: gerechnet = betrag + gebuehren
        case .verkauf, .ausschuettung: gerechnet = betrag - gebuehren - steuern - quellensteuer
        case .gebuehr, .steuer, .kapitalmassnahme: return nil
        }
        let spielraum = e.fremdwaehrung == nil ? 0.015 : max(0.05, ende * 0.0002)
        return Abgleich(gerechnet: Rechner.runde(gerechnet), beleg: ende, passt: abs(gerechnet - ende) <= spielraum)
    }

    /// Dasselbe mit den gelesenen Werten.
    static func abgleich(_ e: ErkannteAbrechnung) -> Abgleich? {
        let gelesen = e.art == .ausschuettung ? e.bruttobetrag : e.kurswert
        var gerechnet: Double?
        if let st = e.stueck, let k = e.kurs { gerechnet = Rechner.runde(st * k) }
        return abgleich(e, betrag: gelesen ?? gerechnet, gebuehren: e.gebuehren ?? 0, steuern: e.steuern, quellensteuer: e.quellensteuer ?? 0)
    }

    /// Umgerechnete Beträge treffen den abgebuchten oft um Cents nicht. Es gilt, was laut Beleg vom Konto abging oder ankam.
    private static func angeglichen(_ e: ErkannteAbrechnung) -> ErkannteAbrechnung {
        guard e.fremdwaehrung != nil, let a = abgleich(e), a.passt else { return e }
        let rest = Rechner.runde(a.beleg - a.gerechnet)
        guard abs(rest) >= 0.005 else { return e }
        var neu = e
        if e.art == .ausschuettung { neu.bruttobetrag = e.bruttobetrag.map { Rechner.runde($0 + rest) } }
        else { neu.kurswert = e.kurswert.map { Rechner.runde($0 + rest) } }
        if abs(rest) > 0.04, let st = e.stueck, st > 0, let b = e.art == .ausschuettung ? neu.bruttobetrag : neu.kurswert { neu.kurs = b / st }
        return neu
    }

    private static func parse(text: String, heim: String, kurs vorgabe: Double?) -> ErkannteAbrechnung {
        let original = rohZeilen(text)
        // Nummern der nicht leeren Zeilen: So führt jede Fundstelle zurück zur Zeile im Text.
        let nummern = original.indices.filter { !original[$0].isEmpty }
        // Ab hier steht jede Zahl in deutscher Schreibweise da, auch auf Schweizer Belegen.
        let einheitliche = einheitlich(zeilen: original)
        let zeilen = nummern.map { einheitliche[$0] }
        let klein = original.joined(separator: "\n").lowercased()
        var ergebnis = ErkannteAbrechnung()

        /// Trägt die Zeilen eines Werts ein, aber nur, wenn jede bekannt ist.
        func merke(_ feld: PruefFeld, _ liste: [Int?]) {
            let bekannt = liste.compactMap { $0 }
            guard !bekannt.isEmpty, bekannt.count == liste.count else { return }
            ergebnis.fundstellen[feld] = Set(bekannt).sorted().map { nummern[$0] }
        }

        ergebnis.art = art(klein)
        if ergebnis.art != nil {
            let nennt = zeilen.indices.filter { art(zeilen[$0].lowercased()) == ergebnis.art }
            if nennt.count == 1 { merke(.art, [nennt[0]]) }
        }
        ergebnis.isin = isin(in: text)
        if let kennung = ergebnis.isin { merke(.isin, [zeilen.firstIndex { $0.contains(kennung) }]) }
        if let papier = name(zeilen: nummern.map { original[$0] }, isin: ergebnis.isin) {
            ergebnis.name = papier.text
            merke(.name, [papier.zeile])
        }
        // Neobroker-Tabellen: „0,5873 Stk. 102,16 EUR 60,00 EUR“ (Zahl vor „Stk.“, danach Kurs und Betrag).
        var fremd: String?
        var kursDevise: Double?
        var ohneKurs: Set<PruefFeld> = []
        func inHeim(_ b: Betrag?, _ feld: PruefFeld? = nil) -> Double? {
            guard let b else { return nil }
            guard let code = b.waehrung, code != heim else { return b.wert }
            fremd = code
            kursDevise = kursDevise ?? vorgabe ?? umrechnung(zeilen, von: code, nach: heim)
            if kursDevise == nil, let feld { ohneKurs.insert(feld) }
            return kursDevise.map { b.wert * $0 }
        }
        func inHeimGerundet(_ b: Betrag?, _ feld: PruefFeld? = nil) -> Double? { inHeim(b, feld).map(Rechner.runde) }
        /// Summe mehrerer Zeilen: Fehlt für eine der Kurs, bleibt das ganze Feld leer statt zu klein.
        func summeInHeim(_ betraege: [Betrag], _ feld: PruefFeld) -> Double? {
            guard !betraege.isEmpty else { return nil }
            let teile = betraege.map { inHeim($0, feld) }
            return teile.contains(nil) ? nil : Rechner.runde(teile.compactMap { $0 }.reduce(0, +))
        }
        let tabelle = stueckVorZahl(zeilen)
        if let tabelle {
            ergebnis.stueck = tabelle.stueck
            merke(.stueck, [tabelle.zeile])
        } else if let stueck = betrag(nach: ["(?:^|\\s)(?:stück|stueck|stk\\.?|st\\.)(?=\\s|:|$)", "^nominale", "^anzahl\\b"], in: zeilen, letzte: false,
                                      ausser: proStueck) {
            ergebnis.stueck = stueck.wert
            merke(.stueck, [stueck.zeile])
        }
        let kursZeile = betrag(nach: ["kurs\\b"], in: zeilen, letzte: false, ausser: ["devisen", "umrechnung", "wechselkurs"])
            ?? betrag(nach: ["(?:pro|je) (?:stück|stueck|anteil)"], in: zeilen, letzte: false)
        ergebnis.kurs = inHeim(kursZeile)
        if ergebnis.kurs != nil { merke(.kurs, [kursZeile?.zeile]) }
        let kurswertZeile = betrag(nach: ["kurswert"], in: zeilen, letzte: true)
        ergebnis.kurswert = inHeimGerundet(kurswertZeile)
        ergebnis.zeileKurswert = ergebnis.kurswert == nil ? nil : kurswertZeile?.zeile.map { nummern[$0] }
        let quelle = betrag(nach: ["quellensteuer"], in: zeilen, letzte: true, ausser: ["bemessung", "grundlage", "anrechenbar"])
        ergebnis.quellensteuer = inHeimGerundet(quelle, .quellensteuer)
        if ergebnis.quellensteuer != nil { merke(.quellensteuer, [quelle?.zeile]) }
        let gebuehren = betraege(nach: ["provision", "ordergebühr", "orderentgelt", "transaktionsentgelt", "fremde spesen",
                                          "fremdspesen", "börsengebühr", "börsenentgelt", "börsenplatzentgelt", "börsenplatzgebühr",
                                          "handelsplatzgebühr", "handelsplatzentgelt", "maklercourtage", "xetra-entgelt",
                                          "abwicklungsentgelt", "fremdkostenzuschlag", "fremdkosten", "spesen", "courtage",
                                          "umsatzabgabe", "handelsentgelt", "transaktionsgebühr"], in: zeilen)
        // Beim Verkauf kann die Bank Steuer aus dem Verlustausgleich gutschreiben: Das ist keine einbehaltene Steuer.
        let gutschriften = ergebnis.art == .verkauf ? steuergutschriften(zeilen) : []
        let ohneBemessung = ["bemessung", "grundlage"]
        // Geleert statt entfernt, damit die Nummern der Zeilen stimmen.
        let steuerZeilen = ergebnis.art == .verkauf ? zeilen.map { istSteuergutschrift($0) ? "" : $0 } : zeilen
        let kapital = betrag(nach: ["kapitalertrags?steuer", "kapest", "\\bkest\\b", "verrechnungssteuer"], in: steuerZeilen, letzte: true, ausser: ohneBemessung)
        let soli = betrag(nach: ["solidarit", "\\bsoli\\b"], in: steuerZeilen, letzte: true, ausser: ohneBemessung)
        let kirche = betrag(nach: ["kirchensteuer"], in: steuerZeilen, letzte: true, ausser: ohneBemessung)
        ergebnis.kapitalertragsteuer = inHeimGerundet(kapital, .steuern)
        ergebnis.solidaritaetszuschlag = inHeimGerundet(soli, .steuern)
        ergebnis.kirchensteuer = inHeimGerundet(kirche, .steuern)
        let brutto = betrag(nach: ["bruttobetrag", "\\bbrutto\\b", "ausschüttungsbetrag", "dividendenbetrag"], in: zeilen, letzte: true)
        ergebnis.bruttobetrag = inHeimGerundet(brutto)
        ergebnis.zeileBrutto = ergebnis.bruttobetrag == nil ? nil : brutto?.zeile.map { nummern[$0] }
        let ausmachend = betrag(nach: ["ausmachender betrag", "endbetrag", "gutschriftsbetrag", "zu ihren lasten",
                                                      "zu ihren gunsten", "^gesamt\\b", "gesamtbetrag", "^total\\b", "^gutschrift\\b"],
                                                in: zeilen, letzte: true)
        ergebnis.ausmachenderBetrag = inHeimGerundet(ausmachend)
        ergebnis.zeileAusmachend = ergebnis.ausmachenderBetrag == nil ? nil : ausmachend?.zeile.map { nummern[$0] }
        ergebnis.ausmachendInHeim = ausmachend.map { $0.waehrung == heim } ?? false
        if let tabelle, tabelle.danach.count >= 2 {
            if ergebnis.kurs == nil {
                ergebnis.kurs = inHeim(tabelle.danach.first.map { Betrag(wert: $0, waehrung: tabelle.waehrungen.first) })
                if ergebnis.kurs != nil { merke(.kurs, [tabelle.zeile]) }
            }
            let summe = inHeimGerundet(tabelle.danach.last.map { Betrag(wert: $0, waehrung: tabelle.waehrungen.last) })
            if ergebnis.art == .ausschuettung {
                if ergebnis.bruttobetrag == nil {
                    ergebnis.bruttobetrag = summe
                    ergebnis.zeileBrutto = summe == nil ? nil : nummern[tabelle.zeile]
                }
            } else if ergebnis.kurswert == nil {
                ergebnis.kurswert = summe
                ergebnis.zeileKurswert = summe == nil ? nil : nummern[tabelle.zeile]
            }
        }
        // Steht dieselbe Gebühr auf zwei Seiten, zählt sie einmal, außer der ausmachende Betrag enthält sie wirklich zweimal. Zwei verschieden
        // benannte Gebühren mit gleichem Betrag bleiben immer zwei.
        let gebuehrEinmal = einmalig(gebuehren.gefunden), gutschriftEinmal = einmalig(gutschriften)
        var wahl = (gebuehren: gebuehrEinmal, gutschriften: gutschriftEinmal)
        func rechneMit(_ w: (gebuehren: [Betrag], gutschriften: [Betrag])) {
            ergebnis.gebuehren = summeInHeim(w.gebuehren, .gebuehren)
            ergebnis.steuergutschrift = summeInHeim(w.gutschriften, .steuern)
            ergebnis.fremdwaehrung = fremd
        }
        for versuch in [(gebuehren.gefunden, gutschriften), (gebuehrEinmal, gutschriften), (gebuehren.gefunden, gutschriftEinmal)] {
            rechneMit((gebuehren: versuch.0, gutschriften: versuch.1))
            if abgleich(ergebnis)?.passt == true {
                wahl = (gebuehren: versuch.0, gutschriften: versuch.1)
                break
            }
        }
        rechneMit(wahl)
        if ergebnis.gebuehren != nil { merke(.gebuehren, wahl.gebuehren.map(\.zeile)) }
        // Alle Zeilen, aus denen die Steuersumme entsteht; eine Null zählt nicht mit.
        merke(.steuern, ([kapital, soli, kirche].compactMap { $0 } + wahl.gutschriften).filter { $0.wert > 0 }.map(\.zeile))
        let probe = abgleich(ergebnis)
        ergebnis.abgleichOffen = probe?.passt == false
        ergebnis.gebuehrenUnsicher = probe == nil && (gebuehren.ohneZahl || gebuehrEinmal.count < gebuehren.gefunden.count)
        ergebnis.umrechnung = kursDevise
        ergebnis.ohneKurs = ohneKurs
        // Kurs in fremder Währung, Betrag aber in Heimatwährung: Kurs je Stück aus dem Betrag.
        if fremd != nil, ergebnis.kurs == nil, let st = ergebnis.stueck, st > 0,
           let b = ergebnis.art == .ausschuettung ? ergebnis.bruttobetrag : ergebnis.kurswert {
            ergebnis.kurs = b / st
        }
        if let tag = datum(klein, art: ergebnis.art) {
            ergebnis.datum = tag.datum
            ergebnis.datumUnsicher = !tag.eindeutig
            ergebnis.datumNebentag = tag.nebentag
            // Diese Nummer zählt schon im ganzen Text.
            ergebnis.fundstellen[.datum] = [tag.zeile]
        }
        return ergebnis
    }

    /// Zeilen eines Textes, ohne Rand; leere bleiben, damit die Nummern stimmen.
    static func rohZeilen(_ text: String) -> [String] {
        text.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespaces) }
    }

    /// Zeile, die eine Steuer nennt und sagt, dass sie gutgeschrieben wird. „Gutschrift nach Steuern“ gehört nicht dazu.
    private static func istSteuergutschrift(_ zeile: String) -> Bool {
        let steuer = "(?:kest|kapest|kapitalertrags?steuer|solidarit\\S*|soli|kirchensteuer)"
        let muster = steuer + ".{0,30}(?:gutschrift|gutgeschrieben|erstatt|vergütung)|steuer-?(?:gutschrift|erstattung|rück)"
            + "|(?:gutschrift|gutgeschriebene|erstattung|erstattete|vergütung)\\s+(?:der |von |aus )?" + steuer
        return !treffer(muster, in: zeile.lowercased()).isEmpty
    }

    /// Beträge dieser Zeilen; steht die Zahl erst in der nächsten Zeile, gilt die.
    private static func steuergutschriften(_ zeilen: [String]) -> [Betrag] {
        zeilen.indices.compactMap { i in
            guard istSteuergutschrift(zeilen[i]) else { return nil }
            let hier = !zahlen(in: zeilen[i]).isEmpty
            guard hier || (i + 1 < zeilen.count && istBetragszeile(zeilen[i + 1])) else { return nil }
            let nummer = hier ? i : i + 1
            let quelle = zeilen[nummer]
            return zahlen(in: quelle).last.map {
                Betrag(wert: $0, waehrung: waehrungen(in: quelle).last, zeile: nummer, beschriftung: beschriftung(zeilen[i].lowercased()))
            }
        }
    }

    private static let proStueck = ["pro stück", "je stück", "pro stueck", "je stueck"]

    /// Erste Zeile mit einer Zahl direkt vor „Stk.“/„Stück“ (Tabellen der Neobroker): Stückzahl und die Beträge dahinter.
    static func stueckVorZahl(_ zeilen: [String]) -> (stueck: Double, danach: [Double], waehrungen: [String], zeile: Int)? {
        for (nummer, zeile) in zeilen.enumerated() {
            let klein = zeile.lowercased()
            if proStueck.contains(where: { klein.contains($0) }) { continue }
            guard let t = treffer("(\\d{1,3}(?:\\.\\d{3})+(?:,\\d+)?|\\d+(?:[.,]\\d+)?)\\s*(?:stk\\.?|stück|stueck)(?=\\s|$)", in: klein).first,
                  let anzahl = gruppe(t, 1, in: klein).flatMap(zahl),
                  let ende = Range(t.range, in: klein)?.upperBound else { continue }
            let rest = String(klein[ende...])
            return (anzahl, zahlen(in: rest), waehrungen(in: rest), nummer)
        }
        return nil
    }

    /// Kauf, Verkauf oder Ausschüttung nach Schlüsselwörtern.
    static func art(_ klein: String) -> BuchungsArt? {
        let ausschuettung = ["dividendengutschrift", "ausschüttung", "ertragsgutschrift", "dividende", "ertragsausschüttung"]
            .contains { klein.contains($0) }
        if ausschuettung && !klein.contains("wertpapierabrechnung") { return .ausschuettung }
        let massnahme = ["kapitalmaßnahme", "kapitalmassnahme", "aktiensplit", "split", "zusammenlegung", "einbuchung", "ausbuchung",
                         "umtausch", "spin-off", "abspaltung"]
        if massnahme.contains(where: { klein.contains($0) }) && !klein.contains("wertpapierabrechnung") { return .kapitalmassnahme }
        if klein.contains("verkauf") { return .verkauf }
        if klein.contains("kauf") || klein.contains("sparplan") { return .kauf }
        return ausschuettung ? .ausschuettung : nil
    }

    /// Depotauszug statt Abrechnung: mehrere Wertpapiere auf einem Blatt. Daraus darf nie ein einzelner „Kauf“ werden.
    static func istAuszug(_ text: String) -> Bool {
        let kennungen = Set(treffer(isinMuster, in: text).compactMap { gruppe($0, 0, in: text) }.filter(istGueltigeISIN))
        let klein = text.lowercased()
        let titel = ["depotauszug", "depotübersicht", "depotaufstellung", "bestandsübersicht", "vermögensübersicht", "vermögensaufstellung"]
        return kennungen.count >= 3 || (kennungen.count >= 2 && titel.contains { klein.contains($0) })
    }

    /// Erste ISIN mit gültiger Prüfziffer, sonst die erste gefundene.
    static func isin(in text: String) -> String? {
        let gefunden = treffer(isinMuster, in: text).compactMap { gruppe($0, 0, in: text) }
        return gefunden.first(where: istGueltigeISIN) ?? gefunden.first
    }

    /// Prüfziffer einer ISIN (Buchstaben A=10 … Z=35, dann Luhn-Verfahren).
    static func istGueltigeISIN(_ isin: String) -> Bool {
        let zeichen = Array(isin.uppercased())
        guard zeichen.count == 12, let pruef = zeichen.last?.wholeNumberValue else { return false }
        var ziffern = ""
        for z in zeichen.dropLast() {
            if let d = z.wholeNumberValue {
                ziffern += String(d)
            } else if let ascii = z.asciiValue, z.isLetter, z.isASCII {
                ziffern += String(Int(ascii) - 55)
            } else {
                return false
            }
        }
        var summe = 0
        for (index, z) in ziffern.reversed().enumerated() {
            var n = z.wholeNumberValue ?? 0
            if index % 2 == 0 {
                n *= 2
                if n > 9 { n -= 9 }
            }
            summe += n
        }
        return (10 - summe % 10) % 10 == pruef
    }

    /// Name des Wertpapiers: hinter „Wertpapier“/„Wertpapierbezeichnung“, sonst neben oder über der ISIN.
    static func name(zeilen: [String], isin: String?) -> (text: String, zeile: Int)? {
        for (index, zeile) in zeilen.enumerated() {
            if let t = treffer("^wertpapier(?:bezeichnung|name)?\\s*:?\\s+(.+)$", in: zeile, optionen: [.caseInsensitive]).first,
               let rest = gruppe(t, 1, in: zeile) {
                let sauber = ohneKennungen(rest)
                if sauber.count >= 3 { return (sauber, index) }
                if index + 1 < zeilen.count { return (ohneKennungen(zeilen[index + 1]), index + 1) }
            }
        }
        guard let isin, let index = zeilen.firstIndex(where: { $0.contains(isin) }) else { return nil }
        let nebenan = ohneKennungen(zeilen[index])
        if nebenan.filter(\.isLetter).count >= 3 { return (nebenan, index) }
        if index > 0 {
            let darueber = zeilen[index - 1]
            let ueberschrift = ["abrechnung", "gutschrift", "dividende", "ausschüttung", "wertpapier", "depot", "datum", "valuta", "schlusstag", "handelstag", "zahltag"]
            if darueber.filter(\.isLetter).count >= 3, !ueberschrift.contains(where: { darueber.lowercased().hasPrefix($0) }) {
                return (ohneKennungen(darueber), index - 1)
            }
        }
        // Schweizer Belege: Name unter der Zeile mit Valor/ISIN (Zeile ohne Ziffern).
        if index + 1 < zeilen.count {
            let darunter = zeilen[index + 1]
            if darunter.filter(\.isLetter).count >= 3, !darunter.contains(where: \.isNumber) { return (ohneKennungen(darunter), index + 1) }
        }
        return nil
    }

    /// Entfernt ISIN, WKN und Beschriftungen aus einem Namen.
    private static func ohneKennungen(_ text: String) -> String {
        var t = ersetze(isinMuster, in: text, mit: " ")
        t = ersetze("(?i)\\b(isin|wkn)\\b\\s*:?\\s*([A-Z0-9]{6}\\b)?", in: t, mit: " ")
        t = ersetze("(?i)\\bvalor(?:en)?(?:-?nr\\.?)?\\s*:?\\s*\\d{5,9}\\b", in: t, mit: " ")
        // Tabellenzeile „Name 0,5873 Stk. 102,16 EUR …“: nur der Name.
        t = ersetze("(?i)\\s+\\d[\\d.,]*\\s*(?:stk\\.?|stück)(?:\\s.*)?$", in: t, mit: "")
        t = ersetze("\\s{2,}", in: t, mit: " ")
        return t.trimmingCharacters(in: CharacterSet.whitespaces.union(CharacterSet(charactersIn: "/:-")))
    }

    /// Ein gelesener Tag und wie sicher er ist.
    struct Tagesfund {
        var datum: Date
        var zeile: Int
        /// Es gibt genau eine Lesart: Kein zweiter Tag kommt ebenso in Frage.
        var eindeutig: Bool
        /// Nicht der Handelstag, sondern Valuta, Zahltag, Ex-Tag oder ein Tag mit unbekannter Bezeichnung.
        var nebentag: Bool
    }

    private static let tagMuster = "(\\d{1,2})\\.(\\d{1,2})\\.(\\d{4})"

    /// Bei Kauf und Verkauf zuerst der Handelstag, bei Ausschüttungen der Zahltag; sonst ein anderer Tag, der dann als Nebentag gilt.
    /// Steht der Tag erst am Anfang der nächsten Zeile, gilt das. „Datum“ kann auch das Briefdatum sein: Nennt der Beleg mehrere Tage,
    /// ist die Lesung nicht eindeutig.
    static func datum(_ klein: String, art: BuchungsArt?) -> Tagesfund? {
        let luecke = "[^0-9\\n]{0,30}(?:\\n\\s*)?"
        let handel = ["schlusstag", "schlußtag", "handelstag", "handelsdatum", "ausführungstag", "ausführungsdatum"].map { $0 + luecke }
            // „Ausführung Ihres Auftrags vom …“ nennt den Tag des Auftrags, darum hier nur direkt dahinter.
            + ["ausführung[ \\t:/-]*(?:zeit|datum|am|vom)?[ \\t:]*(?:\\n\\s*)?"]
        let zahlung = ["zahltag", "zahlungstag", "valuta", "wertstellung"].map { $0 + luecke }, ex = ["ex-tag" + luecke]
        let folge: [(muster: [String], nebentag: Bool, sicher: Bool)] = art == .ausschuettung
            ? [(zahlung, true, true), (handel, false, true), (ex, true, false)]
            : [(handel, false, true), (zahlung + ex, true, true)]
        for gruppe in folge {
            for muster in gruppe.muster {
                let alle = treffer(muster + tagMuster, in: klein)
                guard let t = alle.first, let f = fund(t, klein) else { continue }
                let verschiedene = Set(alle.compactMap { datum($0, klein) }).count
                return Tagesfund(datum: f.datum, zeile: f.zeile, eindeutig: gruppe.sicher && f.allein && verschiedene == 1, nebentag: gruppe.nebentag)
            }
        }
        let tage = Set(treffer("(?<!\\d)" + tagMuster, in: klein).compactMap { datum($0, klein) })
        // „Buchungsdatum“ oder „Druckdatum“ ist nicht der Handelstag, ein einzelnes „Datum“ schon.
        let rest: [(String, Bool)] = [("(?<![a-zäöüß])datum" + luecke, false), ("datum" + luecke, true), ("(?<!\\d)", true)]
        for (muster, nebentag) in rest {
            guard let t = treffer(muster + tagMuster, in: klein).first, let f = fund(t, klein) else { continue }
            return Tagesfund(datum: f.datum, zeile: f.zeile, eindeutig: tage.count == 1, nebentag: nebentag)
        }
        return nil
    }

    /// Tag und Zeile eines Treffers. `allein`: In dieser Zeile steht kein zweiter Tag, der ebenso gemeint sein kann. Das ist so bei
    /// Spaltenköpfen („Valuta   Schlusstag“, darunter zwei Tage) und wenn zwei Tage ohne Wort dazwischen nebeneinanderstehen.
    private static func fund(_ t: NSTextCheckingResult, _ klein: String) -> (datum: Date, zeile: Int, allein: Bool)? {
        guard let d = datum(t, klein), let beginn = Range(t.range, in: klein)?.lowerBound,
              let tagBeginn = Range(t.range(at: 1), in: klein)?.lowerBound else { return nil }
        func nummer(_ stelle: String.Index) -> Int { klein[..<stelle].filter { $0 == "\n" }.count }
        let zeile = nummer(tagBeginn), zeilen = klein.components(separatedBy: "\n")
        guard zeilen.indices.contains(zeile) else { return nil }
        let text = zeilen[zeile], tage = treffer(tagMuster, in: text)
        guard Set(tage.compactMap { datum($0, text) }).count > 1 else { return (d, zeile, true) }
        guard nummer(beginn) == zeile, let erster = Range(tage[0].range, in: text), let zweiter = Range(tage[1].range, in: text) else { return (d, zeile, false) }
        return (d, zeile, text[erster.upperBound..<zweiter.lowerBound].contains(where: \.isLetter))
    }

    private static func datum(_ t: NSTextCheckingResult, _ text: String) -> Date? {
        guard let tag = gruppe(t, 1, in: text).flatMap({ Int($0) }),
              let monat = gruppe(t, 2, in: text).flatMap({ Int($0) }),
              let jahr = gruppe(t, 3, in: text).flatMap({ Int($0) }),
              (1...31).contains(tag), (1...12).contains(monat) else { return nil }
        return kalender.date(from: DateComponents(year: jahr, month: monat, day: tag, hour: 12))
    }

    /// Kalender für Abrechnungsdaten (deutsche Zeitzone, Mittag, damit das Datum in jeder Zeitzone stimmt).
    static var kalender: Calendar {
        var k = Calendar(identifier: .gregorian)
        k.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        return k
    }

    // MARK: Zahlen

    /// Manche Belege schreiben den Punkt als Komma („CHF 102.345“, „1'023.45“): Ist das so, bekommt der ganze Text die deutsche
    /// Schreibweise. Datumsangaben bleiben, die Zahl der Zeilen auch.
    static func einheitlich(_ text: String) -> String {
        guard punktIstKomma(text) else { return text }
        let ohneStrich = ersetze("(?<=\\d)['’](?=\\d{3})", in: text, mit: "")
        return ersetze("(?<![\\d.,])(\\d+)\\.(\\d{1,8})(?!\\d|\\.\\d)", in: ohneStrich, mit: "$1,$2")
    }

    static func einheitlich(zeilen: [String]) -> [String] {
        einheitlich(zeilen.joined(separator: "\n")).components(separatedBy: "\n")
    }

    /// Schweizer Schreibweise: Der Beleg nennt Franken oder trennt Tausender mit Strich, und nirgends steht ein Komma vor Nachkommastellen.
    static func punktIstKomma(_ text: String) -> Bool {
        !treffer("\\bCHF\\b|\\d['’]\\d{3}", in: text).isEmpty && treffer("\\d,\\d{1,8}(?![\\d.])", in: text).isEmpty
    }

    /// Zahl aus Belegtext in deutscher Schreibweise: "1.234,56" → 1234.56, "0,22" → 0.22, "2.960" → 2960, "118.42" → 118.42,
    /// "0.587" → 0.587. Getipptes liest `Eingabe.zahl`.
    static func zahl(_ text: String) -> Double? {
        // Auch schmale und geschützte Leerzeichen (französische Tausender-Trennung „1 000“).
        var t = text.filter { !$0.isWhitespace }
        t = t.replacingOccurrences(of: "€", with: "").replacingOccurrences(of: "EUR", with: "")
        guard !t.isEmpty else { return nil }
        if t.contains(",") {
            t = t.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: ".")
        } else if let punkt = t.lastIndex(of: ".") {
            let nachkomma = t.distance(from: t.index(after: punkt), to: t.endIndex)
            if nachkomma == 3, !t.hasPrefix("0") { t = t.replacingOccurrences(of: ".", with: "") }
        }
        return Double(t)
    }

    /// Alle Beträge einer Zeile, ohne Datum, Uhrzeit, Prozentsätze, ISIN, WKN und lange Kontonummern.
    static func zahlen(in zeile: String) -> [Double] {
        // Schweizer Tausender-Trennung 1'234.50 → 1234.50
        var t = ersetze("(?<=\\d)['’](?=\\d{3})", in: zeile, mit: "")
        t = ersetze(isinMuster, in: t, mit: " ")
        t = ersetze("(?i)\\bwkn\\b\\s*:?\\s*[A-Z0-9]{6}\\b", in: t, mit: " ")
        t = ersetze("\\d{1,2}\\.\\d{1,2}\\.\\d{2,4}", in: t, mit: " ")
        t = ersetze("\\d{1,2}:\\d{2}(?::\\d{2})?", in: t, mit: " ")
        t = ersetze("\\d+(?:[.,]\\d+)?\\s*%", in: t, mit: " ")
        t = ersetze("\\d{7,}", in: t, mit: " ")
        let muster = "\\d{1,3}(?:\\.\\d{3})+(?:,\\d+)?|\\d+(?:[.,]\\d+)?"
        return treffer(muster, in: t).compactMap { gruppe($0, 0, in: t) }.compactMap(zahl)
    }

    /// Betrag mit der Währung, die in seiner Zeile steht (`nil` = keine genannt, also Heimatwährung).
    struct Betrag: Equatable {
        var wert: Double
        var waehrung: String?
        /// Zeile, in der die Zahl steht.
        var zeile: Int?
        /// Buchstaben der Beschriftung davor, ohne Währung: „provision“.
        var beschriftung: String?
    }

    /// Währungskürzel und -zeichen einer Zeile, von links nach rechts.
    static func waehrungen(in zeile: String) -> [String] {
        let zeichen = ["$": "USD", "€": "EUR", "£": "GBP"]
        return treffer("(?i)\\b(?:EUR|USD|CHF|GBP|DKK|SEK|NOK|JPY|CAD|AUD|HKD|SGD|PLN|CZK|HUF|ZAR)\\b|[$€£]", in: zeile)
            .compactMap { gruppe($0, 0, in: zeile) }.map { zeichen[$0] ?? $0.uppercased() }
    }

    /// Umrechnungskurs des Belegs: Heimatwährung je Einheit `von`. Üblich ist „Devisenkurs EUR/USD 1,0850“ (Fremdwährung je Euro);
    /// steht das Paar umgekehrt da („USD/EUR 0,9217“), gilt die Zahl direkt.
    static func umrechnung(_ zeilen: [String], von: String, nach heim: String) -> Double? {
        for (index, zeile) in zeilen.enumerated() {
            let gross = zeile.uppercased()
            guard ["DEVISEN", "UMRECHNUNGSKURS", "WECHSELKURS", "UMRECHNUNG"].contains(where: { gross.contains($0) }) else { continue }
            var werte = zahlen(in: zeile)
            if werte.isEmpty, index + 1 < zeilen.count { werte = zahlen(in: zeilen[index + 1]) }
            // Vier und mehr Stellen vor dem Komma gibt es bei diesen Paaren nicht: dann lieber nachfragen.
            guard let kurs = werte.last(where: { $0 > 0 && $0 < 1000 }) else { continue }
            let knapp = gross.replacingOccurrences(of: " ", with: "")
            return knapp.contains(von + "/" + heim) ? kurs : 1 / kurs
        }
        return nil
    }

    /// Zahl hinter einer Beschriftung: in derselben Zeile, sonst in der nächsten Zeile, wenn diese nur einen Betrag enthält.
    private static func betrag(nach muster: [String], in zeilen: [String], letzte: Bool, ausser: [String] = []) -> Betrag? {
        for (index, zeile) in zeilen.enumerated() {
            let klein = zeile.lowercased()
            if ausser.contains(where: { klein.contains($0) }) { continue }
            for m in muster {
                guard let t = treffer(m, in: klein).first, let bereich = Range(t.range, in: klein) else { continue }
                let rest = String(klein[bereich.upperBound...])
                let gefunden = zahlen(in: rest)
                if let z = letzte ? gefunden.last : gefunden.first {
                    let codes = waehrungen(in: rest)
                    return Betrag(wert: z, waehrung: letzte ? codes.last : codes.first, zeile: index)
                }
                if index + 1 < zeilen.count, istBetragszeile(zeilen[index + 1]) {
                    let naechste = zahlen(in: zeilen[index + 1])
                    if let z = letzte ? naechste.last : naechste.first {
                        let codes = waehrungen(in: zeilen[index + 1])
                        return Betrag(wert: z, waehrung: letzte ? codes.last : codes.first, zeile: index + 1)
                    }
                }
            }
        }
        return nil
    }

    /// Beträge aller Zeilen mit einer der Beschriftungen (je Zeile einmal), jeder mit seiner Währung. Steht die Zahl erst in der nächsten
    /// Zeile, gilt sie, wenn sie dort allein steht. `ohneZahl`: Eine kurze Zeile nennt eine Gebühr, aber es war keine Zahl zu finden.
    private static func betraege(nach muster: [String], in zeilen: [String]) -> (gefunden: [Betrag], ohneZahl: Bool) {
        var gefunden: [Betrag] = [], ohneZahl = false
        for (nummer, zeile) in zeilen.enumerated() {
            let klein = zeile.lowercased()
            guard let m = muster.first(where: { klein.contains($0) }), let bereich = klein.range(of: m) else { continue }
            let rest = String(klein[bereich.upperBound...]), wort = beschriftung(klein)
            if let z = zahlen(in: rest).last {
                gefunden.append(Betrag(wert: z, waehrung: waehrungen(in: rest).last, zeile: nummer, beschriftung: wort))
            } else if nummer + 1 < zeilen.count, istBetragszeile(zeilen[nummer + 1]), zahlen(in: zeilen[nummer + 1]).count == 1 {
                let naechste = zeilen[nummer + 1]
                gefunden.append(Betrag(wert: zahlen(in: naechste)[0], waehrung: waehrungen(in: naechste).last, zeile: nummer + 1, beschriftung: wort))
            } else if klein.count <= 40 {
                ohneZahl = true
            }
        }
        return (gefunden, ohneZahl)
    }

    /// Die Buchstaben vor der ersten Ziffer, ohne Währungskürzel.
    private static func beschriftung(_ klein: String) -> String {
        let vorn = String(klein.prefix { !$0.isNumber })
        return ersetze("\\b(?:eur|usd|chf|gbp)\\b", in: vorn, mit: "").filter(\.isLetter)
    }

    /// Dieselbe Beschriftung mit demselben Betrag nur einmal (Belege über zwei Seiten wiederholen sie).
    private static func einmalig(_ liste: [Betrag]) -> [Betrag] {
        var ergebnis: [Betrag] = []
        for b in liste where !ergebnis.contains(where: { $0.beschriftung == b.beschriftung && $0.wert == b.wert && $0.waehrung == b.waehrung }) { ergebnis.append(b) }
        return ergebnis
    }

    // MARK: Belegzeilen

    /// Nur die Zeilen, aus denen die Zahlen stammen. Name, Adresse, Konto und IBAN kommen nie mit: erlaubt ist, was mit einer
    /// bekannten Beschriftung beginnt oder die ISIN trägt, und nichts, was nach Konto oder Person aussieht.
    static func belegZeilen(_ text: String, isin: String) -> [String] {
        let erlaubt = "^(?:stück|stueck|stk|nominale|anzahl|kurs|kurswert|ausführungskurs|provision|ordergebühr|orderentgelt|transaktionsentgelt|"
            + "eigene spesen|fremde spesen|fremdspesen|fremdkosten|börsengebühr|börsenentgelt|börsenplatz|handelsplatzgebühr|handelsplatzentgelt|"
            + "maklercourtage|xetra-entgelt|abwicklungsentgelt|spesen|courtage|umsatzabgabe|transaktionsgebühr|steuergutschrift|steuererstattung|"
            + "handelsentgelt|kapitalertrag|kapest|kest|solidarit|kirchensteuer|quellensteuer|verrechnungssteuer|brutto|dividende|ausschüttung|"
            + "ausmachender|endbetrag|devisenkurs|umrechnungskurs|schlusstag|schlußtag|handelstag|handelsdatum|ausführung|zahltag|"
            + "zahlungstag|valuta|wertstellung|gesamt|total\\b|gutschriftsbetrag|gutschrift\\b|zu ihren (?:lasten|gunsten))"
        let verboten = "iban|bic|konto|depotinhaber|depot-?nr|depotnummer|kunde|inhaber|herrn|frau|strasse|straße|anschrift"
        var liste: [String] = []
        let alle = rohZeilen(text)
        for (nummer, roh) in alle.enumerated() {
            var zeile = ersetze("\\s{2,}", in: roh, mit: " ")
            // „… EUR 2.966,90 zu Lasten Konto 123“: Der Betrag bleibt, die Kontonummer nicht.
            zeile = ersetze("(?i)\\s+(?:zu\\s+(?:ihren\\s+)?(?:lasten|gunsten)|auf)\\s+(?:ihr(?:em|es)?\\s+|des\\s+)?konto.*$", in: zeile, mit: "")
            // Steht die Zahl erst darunter, gehört sie mit in die Zeile.
            if !zeile.contains(where: \.isNumber), nummer + 1 < alle.count, !treffer(erlaubt, in: zeile.lowercased()).isEmpty,
               istBetragszeile(alle[nummer + 1]) || !treffer("^" + tagMuster, in: alle[nummer + 1]).isEmpty { zeile += " " + alle[nummer + 1] }
            let klein = zeile.lowercased()
            guard !zeile.isEmpty, zeile.count <= 90, treffer(verboten, in: klein).isEmpty else { continue }
            let kennung = !isin.isEmpty && zeile.contains(isin)
            guard kennung || !treffer(erlaubt, in: klein).isEmpty, zeile.contains(where: \.isNumber), !liste.contains(zeile) else { continue }
            liste.append(zeile)
        }
        return Array(liste.prefix(14))
    }

    private static func istBetragszeile(_ zeile: String) -> Bool {
        zeile.filter(\.isLetter).count <= 4 && !zahlen(in: zeile).isEmpty
    }

    // MARK: Regex-Helfer

    private static func treffer(_ muster: String, in text: String, optionen: NSRegularExpression.Options = []) -> [NSTextCheckingResult] {
        guard let regex = try? NSRegularExpression(pattern: muster, options: optionen) else { return [] }
        return regex.matches(in: text, range: NSRange(text.startIndex..., in: text))
    }

    private static func gruppe(_ t: NSTextCheckingResult, _ index: Int, in text: String) -> String? {
        guard index < t.numberOfRanges, let bereich = Range(t.range(at: index), in: text) else { return nil }
        return String(text[bereich])
    }

    private static func ersetze(_ muster: String, in text: String, mit ersatz: String) -> String {
        guard let regex = try? NSRegularExpression(pattern: muster) else { return text }
        return regex.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text), withTemplate: ersatz)
    }
}
