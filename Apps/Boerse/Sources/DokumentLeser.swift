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
    /// Heimatwährung je Einheit der fremden Währung, in der Richtung, in der gerechnet wurde; `nil` = kein Umrechnungskurs gefunden.
    var umrechnung: Double?
    /// Der Kurs, wie er gedruckt ist, und welche Richtung er hat. Nur wenn Beträge des Belegs sie beweisen.
    var gedruckterKurs: Devisenkurs?
    /// Auf dem Beleg steht ein Umrechnungskurs, auch wenn seine Richtung nicht bewiesen ist.
    var nenntKurs = false
    /// Der ausmachende Betrag ist die Summe zweier Gutschriften des Belegs und steht so nirgends.
    var ausZweiGutschriften = false
    /// Felder, deren Wert umgerechnet ist, statt so dazustehen.
    var umgerechnet: Set<PruefFeld> = []
    /// Die Beträge der Felder, die ganz oder teils in fremder Währung dastehen, wie gedruckt; Gutschriften unter null. Auch ohne Umrechnungskurs.
    var originale: [PruefFeld: [DokumentLeser.Betrag]] = [:]
    /// Was der Beleg in fremder Währung als Betrag oder Summe nennt und nicht auch in Heimatwährung: Steht so eine Zahl im Betragsfeld, ist sie falsch.
    var fremdeBetraege: Set<Double> = []
    /// Was der Beleg als Betrag oder Summe in Heimatwährung nennt: Das einzutragen ist richtig.
    var eigeneBetraege: Set<Double> = []
    /// Der gedruckte Kurs in der Richtung, in der gerechnet wurde. Ob sie bewiesen ist, sagt `gedruckterKurs`.
    var gerechneterKurs: Devisenkurs?
    /// Stück, Kurs und Betrag widersprechen der Umrechnung nicht. Das heißt nicht, dass sie die Richtung beweisen.
    var umrechnungStimmig = false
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
    /// Betrag, Gebühren und Steuern ergeben auf den Cent die Summe des Belegs. Sonst wird nach den Abzügen immer gefragt.
    var summeBelegt = false
    /// Stück × Kurs ergibt den Betrag. Sonst wird nach Stück und Kurs gefragt.
    var kursBelegt = false
    /// Der Beleg nennt mehrere Stückzahlen (Teilausführungen), und Stück × Kurs beweist keine davon.
    var stueckUnsicher = false
    /// Die gelesene Stückzahl ist wohl keine: Dieselbe Zahl steht als Kurswert oder Summe da.
    var stueckFragwuerdig = false
    /// Stück × Kurs liegt weit neben jedem Betrag, der in derselben Währung dasteht, oder die „Stückzahl“ ist ein Nennwert in Geld.
    var stueckWiderlegt = false
    /// Der Beleg nennt die Summe nur in fremder Währung: Dann gibt es keine Gegenprobe für den umgerechneten Betrag.
    var summeInFremder = false
    /// Die Stückzahl steht zweimal da, oder Stück × Betrag je Stück passt nur im Rahmen der gedruckten Rundung: Dann ist nur sie fraglich.
    var nurStueckFraglich = false
    /// Hinter der Summe steht noch eine Steuer, die in ihr nicht steckt.
    var steuerDanach = false
    /// Die Summe des Belegs ist „vor Steuern“, und keine Steuerseite im selben Dokument sagt, was abging.
    var vorSteuern = false
    /// Der Beleg verweist auf eine Steuermitteilung.
    var nenntSteuermitteilung = false
    /// Die Steuerseite des Dokuments geht auf den Cent auf und gehört zu dieser Summe.
    var steuerseiteBelegt = false
    /// Ein Nachlass oder eine Bonifikation ändert den Kurswert.
    var nachlass = false
    /// Es geht nur in der anderen Richtung auf (Kauf statt Verkauf), oder „zu Ihren Gunsten“ steht auf einem Kauf.
    var artZweifel = false
    /// Der Beleg hebt eine frühere Abrechnung auf.
    var storno = false
    /// Gelesen ist ein Tag, der noch nicht war.
    var tagInZukunft = false
    /// Um so viel darf die Rechnung neben der Summe liegen: auf den Cent, nach einer Umrechnung etwas mehr.
    var spielraum = 0.0051
    /// Stückzinsen einer Anleihe liest die App nicht: Der Rest zum ausmachenden Betrag ist dann keine Gebühr.
    var stueckzinsen = false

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
        if Vorschlag.istFonds(isin: isin ?? "", name: klein) { return .etf }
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

    /// Ergebnis des Lesens: Text für den Parser, derselbe Text je Seite, Zeilen mit Rahmen und verkleinerte Seitenbilder für den Originalausschnitt.
    /// Datenschutz: Seitenbilder und Zeilen bleiben nur im Speicher, solange geprüft wird. Sie werden nie gespeichert
    /// und nie übertragen.
    struct GelesenesDokument {
        var text: String
        var seitentexte: [String] = []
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
        return GelesenesDokument(text: texte.joined(separator: "\n"), seitentexte: texte, zeilen: zeilen, seiten: seiten)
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
            gelesen.seitentexte = (0..<dokument.pageCount).map { dokument.page(at: $0)?.string ?? "" }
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
    /// damit nie ein Dollar-Betrag als Euro erscheint. `art`: vom Nutzer gewählt, wenn der Beleg sie nicht nennt.
    static func parse(text: String, heim: String = Steuerland.aktuell.waehrung, art: BuchungsArt? = nil, heute: Date = Date()) -> ErkannteAbrechnung {
        var gelesen = parse(text: text, heim: heim, kurs: nil, gewaehlt: art, heute: heute)
        guard let kurs = gelesen.umrechnung, !gelesen.summeBelegt, !gelesen.umrechnungStimmig else { return gelesen }
        // Manche Banken drucken „USD/EUR 1,0850“ und meinen Dollar je Euro. Geht es nur mit dem Kehrwert auf, gilt er. Wurde damit gerechnet,
        // wird trotzdem gefragt; stehen alle Beträge auch in Heimatwährung da, ist er nicht nötig.
        var andersherum = parse(text: text, heim: heim, kurs: 1 / kurs, gewaehlt: art, heute: heute)
        if andersherum.summeBelegt {
            andersherum.umrechnungUnsicher = andersherum.spielraum > 0.0052
            return andersherum
        }
        gelesen.umrechnungUnsicher = gelesen.ausmachendInHeim
        return gelesen
    }

    /// Betrag, Gebühren und Steuern gegen den ausmachenden Betrag des Belegs.
    struct Abgleich: Equatable {
        var gerechnet: Double
        var beleg: Double
        var passt: Bool
    }

    /// `nil`, wenn der Beleg keinen ausmachenden Betrag in Heimatwährung nennt.
    static func abgleich(_ e: ErkannteAbrechnung, betrag: Double?, gebuehren: Double, steuern: Double, quellensteuer: Double) -> Abgleich? {
        guard e.ausmachendInHeim || e.fremdwaehrung == nil, let ende = e.ausmachenderBetrag, ende > 0, let betrag, betrag > 0 else { return nil }
        let gerechnet: Double
        switch e.art ?? .kauf {
        case .kauf: gerechnet = betrag + gebuehren
        // Kostet ein kleiner Verkauf mehr, als er bringt, nennt der Beleg die Belastung („-0,66“); gelesen wird sie ohne Vorzeichen.
        case .verkauf, .ausschuettung: gerechnet = abs(betrag - gebuehren - steuern - quellensteuer)
        case .gebuehr, .steuer, .kapitalmassnahme, .bestand: return nil
        }
        return Abgleich(gerechnet: Rechner.runde(gerechnet), beleg: ende, passt: abs(gerechnet - ende) <= e.spielraum)
    }

    /// Dasselbe mit den gelesenen Werten.
    static func abgleich(_ e: ErkannteAbrechnung) -> Abgleich? {
        var gerechnet: Double?
        if let st = e.stueck, let k = e.kurs { gerechnet = Rechner.runde(st * k) }
        return abgleich(e, betrag: e.gelesenerBetrag ?? gerechnet, gebuehren: e.gebuehren ?? 0, steuern: e.steuern, quellensteuer: e.quellensteuer ?? 0)
    }

    /// Umgerechnete Beträge treffen den abgebuchten oft um Cents nicht. Es gilt, was laut Beleg vom Konto abging oder ankam.
    private static func angeglichen(_ e: ErkannteAbrechnung) -> ErkannteAbrechnung {
        guard e.spielraum > 0.0052, let a = abgleich(e), a.passt else { return e }
        let rest = Rechner.runde(a.beleg - a.gerechnet)
        guard abs(rest) >= 0.005 else { return e }
        var neu = e
        if e.art == .ausschuettung { neu.bruttobetrag = e.bruttobetrag.map { Rechner.runde($0 + rest) } }
        else { neu.kurswert = e.kurswert.map { Rechner.runde($0 + rest) } }
        return neu
    }

    /// Stück und Kurs des Belegs mit ihren Zeilen; `kurs` in der Währung, in der er dasteht.
    private struct Handel {
        var stueck: Double?
        var stueckZeile: Int?
        var kurs: Betrag?
    }

    private static func parse(text: String, heim: String, kurs vorgabe: Double?, gewaehlt: BuchungsArt?, heute: Date) -> ErkannteAbrechnung {
        // „99,19 EURDE000ETFL482“: Zwei Spalten ohne Lücke.
        let text = ersetze("(?<=\\d )(EUR|USD|CHF)(?=[A-Z]{2}[A-Z0-9]{9}[0-9]\\b)", in: text, mit: "$1 ")
        let original = rohZeilen(text)
        // Nummern der nicht leeren Zeilen: So führt jede Fundstelle zurück zur Zeile im Text.
        let nummern = original.indices.filter { !original[$0].isEmpty }
        // Ab hier steht jede Zahl in deutscher Schreibweise da, auch auf Schweizer Belegen, und „2026-01-21“ als 21.01.2026.
        let einheitliche = einheitlich(zeilen: original).map(mitDeutschemTag)
        let alleZeilen = nummern.map { einheitliche[$0] }, seite = steuerseite(alleZeilen)
        // Die Steuerseite hat eigene Summen und Steuern: Sie wird für sich gelesen und erst am Ende zugeordnet.
        let zeilen = seite.map { s in alleZeilen.enumerated().map { s.bereich.contains($0.offset) ? "" : $0.element } } ?? alleZeilen
        let klein = original.map(mitDeutschemTag).joined(separator: "\n").lowercased()
        var ergebnis = ErkannteAbrechnung()

        /// Trägt die Zeilen eines Werts ein, aber nur, wenn jede bekannt ist.
        func merke(_ feld: PruefFeld, _ liste: [Int?]) {
            let bekannt = liste.compactMap { $0 }
            guard !bekannt.isEmpty, bekannt.count == liste.count else { return }
            ergebnis.fundstellen[feld] = Set(bekannt).sorted().map { nummern[$0] }
        }

        let art = gewaehlt ?? Self.art(klein)
        ergebnis.art = art
        if art != nil, gewaehlt == nil {
            let nennt = zeilen.indices.filter { Self.art(zeilen[$0].lowercased()) == art }
            if nennt.count == 1 { merke(.art, [nennt[0]]) }
        }
        ergebnis.isin = isin(in: text)
        if let kennung = ergebnis.isin { merke(.isin, [alleZeilen.firstIndex { $0.contains(kennung) }]) }
        if let papier = name(zeilen: nummern.map { original[$0] }, isin: ergebnis.isin) {
            ergebnis.name = papier.text
            merke(.name, [papier.zeile])
        }

        // Betrag, Stück und Kurs, wie sie dastehen.
        let ausschuettung = art == .ausschuettung, wertMuster = ausschuettung ? bruttoMuster : art == .verkauf ? ["kurswert", "rückzahlungsbetrag"] : ["kurswert"]
        let genannt = alleBetraege(nach: wertMuster, in: zeilen, letzte: true)
        var werte = bevorzugt(genannt.filter { $0.wert > 0 }, heim)
        // Ohne Art, wie bei den gespeicherten Zeilen einer Buchung, bleibt offen, welcher Betrag zählt: Beide werden genannt.
        let auchBrutto = art == nil ? bevorzugt(alleBetraege(nach: bruttoMuster, in: zeilen, letzte: true), heim).first : nil
        // „Ihr Bestand beträgt insgesamt 120 Stück“ zählt alles im Depot, nicht das, was gekauft oder verkauft wurde.
        let ohneBestand = art == .kauf || art == .verkauf ? ohneBestandszeilen(zeilen) : zeilen
        let tabellen = stueckZeilen(ohneBestand).filter { $0.stueck > 0 }, tabelle = tabellen.first
        var kurs = kursbetrag(zeilen, ausschuettung: ausschuettung)
        if let tabelle, tabelle.danach.count >= 2 {
            // Neobroker-Tabellen: „0,5873 Stk. 102,16 EUR 60,00 EUR“ (Zahl vor „Stk.“, danach Kurs und Betrag).
            if kurs == nil { kurs = Betrag(wert: tabelle.danach[0], waehrung: tabelle.waehrungen.first, zeile: tabelle.zeile) }
            if werte.isEmpty { werte = [Betrag(wert: tabelle.danach[tabelle.danach.count - 1], waehrung: tabelle.waehrungen.last, zeile: tabelle.zeile)] }
        } else if ausschuettung, let tabelle, tabelle.danach.count == 1, let satz = tabelle.danach.first, satz > 0 {
            // „12,000000 Stücke 2,1 USD“, darunter „GESAMT 25,20 USD“: Das ist der Bruttobetrag, wenn Stück × Betrag je Stück ihn ergibt.
            let neu = Betrag(wert: satz, waehrung: tabelle.waehrungen.first, zeile: tabelle.zeile)
            if kurs == nil { kurs = neu }
            if werte.isEmpty, let gesamt = alleBetraege(nach: ["^gesamt\\b"], in: zeilen, letzte: true, hoechstens: 1).first,
               (gesamt.waehrung ?? heim) == (neu.waehrung ?? heim), vertraegt(stueck: tabelle.stueck, satz: satz, betrag: gesamt.wert) { werte = [gesamt] }
        }
        let inJederWaehrung = werte + genannt + genannt.flatMap { b in b.zeile.map { paare(zeilen[$0], $0) } ?? [] }
        /// Ergibt Stück × Kurs einen Betrag des Belegs, beide in derselben Währung?
        func belegt(_ stueck: Double?, _ kurs: Betrag?, genau: Bool = false) -> Bool {
            guard let kurs else { return false }
            return inJederWaehrung.contains { ($0.waehrung ?? heim) == (kurs.waehrung ?? heim) && ergibt(stueck: stueck, kurs: kurs.wert, betrag: $0.wert, genau: genau) }
        }
        let stueckListe = stueckangaben(ohneBestand)
        var handel = Handel(stueck: tabelle?.stueck ?? stueckListe.first?.wert, stueckZeile: tabelle?.zeile ?? stueckListe.first?.zeile, kurs: kurs)
        if !belegt(handel.stueck, handel.kurs),
           let anderer = andererHandel(zeilen, stueckListe, handel.kurs, isin: ergebnis.isin, ausschuettung: ausschuettung, ohneBetrag: werte.isEmpty, belegt: { belegt($0, $1) }) {
            handel = anderer
        }

        // Umrechnung und Abzüge.
        var gedruckt: Devisenkurs?
        for code in (werte + [handel.kurs, auchBrutto].compactMap { $0 }).compactMap(\.waehrung) where code != heim && gedruckt == nil {
            gedruckt = devisenkurs(zeilen, von: code, nach: heim)
        }
        var posten = Posten(art: art)
        posten.werte = werte
        posten.kursBelegt = belegt(handel.stueck, handel.kurs)
        let gebuehren = gebuehrenzeilen(zeilen)
        posten.gebuehren = gebuehren.gefunden
        posten.gebuehrOhneZahl = gebuehren.ohneZahl
        // Beim Verkauf kann die Bank Steuer aus dem Verlustausgleich gutschreiben: Das ist keine einbehaltene Steuer.
        posten.gutschriften = posten.mitSteuer ? steuergutschriften(zeilen) : []
        // Geleert statt entfernt, damit die Nummern der Zeilen stimmen.
        let steuerZeilen = posten.mitSteuer ? ohneAufgehobene(zeilen.map { istSteuergutschrift($0) ? "" : $0 }) : zeilen
        posten.steuern = steuerMuster.map { alleBetraege(nach: $0, in: steuerZeilen, letzte: true, ausser: keineSteuer) }
        let quelleNicht = ["multipliziert", "bemessung", "grundlage", "topf", "verrechn", "pro stück", "rückforderbar"]
        posten.quellensteuer = bevorzugt(alleBetraege(nach: ["quellensteuer", "\\bqust\\b"], in: zeilen, letzte: true,
                                                      ausser: quelleNicht + ["anrechenbar", "anrechn", "angerechn", "anr."]), heim)
        posten.anrechenbar = alleBetraege(nach: ["quellensteuer"], in: zeilen, letzte: true, ausser: quelleNicht)
        if posten.mitSteuer {
            posten.steuerOhneZahl = steuernOhneZahl(steuerZeilen)
            posten.sammelsteuer = alleBetraege(nach: ["^steuern\\b"], in: zeilen, letzte: true).map { b in
                (b, b.zeile.map { !treffer("\\+\\s*(?:EUR|CHF)?\\s*\\d", in: zeilen[$0]).isEmpty } ?? false)
            }
        }
        // Stehen Summen in Heimatwährung da, zählen nur sie.
        let alleSummen = summenBetraege(zeilen)
        posten.summen = alleSummen.contains { $0.waehrung == heim } ? alleSummen.filter { $0.waehrung == nil || $0.waehrung == heim } : alleSummen
        // Die Währung der ersten fremden Zahl; ohne eine beim Betrag zählt die eines Abzugs.
        let abzugswaehrung = (posten.gebuehren + posten.steuern.flatMap { $0 } + posten.quellensteuer).compactMap(\.waehrung).first { $0 != heim }
        if gedruckt == nil, let code = abzugswaehrung { gedruckt = devisenkurs(zeilen, von: code, nach: heim) }
        if let g = gedruckt, !g.belegt, let satz = handel.kurs, (satz.waehrung ?? heim) != heim, let st = handel.stueck,
           let b = werte.first(where: { ($0.waehrung ?? heim) == heim })?.wert {
            // „0,57 USD 1,907523 0,91 EUR“, darunter „USD / EUR 1,1818“: Stück × Betrag je Stück zeigt, in welche Richtung der Kurs gilt.
            let so = vertraegt(stueck: st, satz: satz.wert, betrag: b, kurs: g.wert), umgekehrt = vertraegt(stueck: st, satz: satz.wert, betrag: b, kurs: 1 / g.wert)
            if so != umgekehrt {
                gedruckt = so ? g : g.andersherum
                gedruckt?.belegt = true
            }
        }
        if vorgabe != nil { gedruckt = gedruckt?.andersherum }
        let kursDevise = gedruckt?.wert
        // Der Kurs gilt nur für die Währung, zu der er gedruckt ist: Dollar werden nie mit einem Frankenkurs gerechnet.
        let kursFremd = gedruckt?.fremd
        let umrechnen = Umrechnung(heim: heim, kurs: { $0 == kursFremd ? kursDevise : nil }, ungenau: ungenau(kursDevise, in: zeilen), ohneZeichen: fremdeOhneZeichen(zeilen, heim: heim))
        if werte.isEmpty, let stueck = handel.stueck, let kurs = handel.kurs.flatMap(umrechnen.wert) { posten.errechnet = Rechner.runde(stueck * kurs) }

        // Der Beweis.
        let beweis = beweise(posten, umrechnen), lesart = beweis?.lesart ?? ersteLesart(posten, heim)
        let steuer = art == .kauf && beweis != nil ? [[], [], []] : lesart.steuern
        var ohneKurs: Set<PruefFeld> = []
        func merkeOriginal(_ liste: [Betrag], _ feld: PruefFeld, gutschrift: Bool = false) {
            let gedruckte = liste.filter { $0.wert != 0 }
            guard gedruckte.contains(where: umrechnen.istFremd) || ergebnis.originale[feld] != nil else { return }
            ergebnis.originale[feld, default: []] += gedruckte.map { Betrag(wert: gutschrift ? -$0.wert : $0.wert, waehrung: umrechnen.waehrung($0)) }
        }
        func summe(_ liste: [Betrag], _ feld: PruefFeld, gutschrift: Bool = false) -> Double? {
            guard !liste.isEmpty else { return nil }
            let wert = umrechnen.summe(liste)
            merkeOriginal(liste, feld, gutschrift: gutschrift)
            if wert == nil { ohneKurs.insert(feld) } else if liste.contains(where: umrechnen.istFremd) { ergebnis.umgerechnet.insert(feld) }
            return wert
        }
        let betrag = lesart.wert.flatMap { umrechnen.summe([$0]) }
        if betrag != nil, let wert = lesart.wert, umrechnen.istFremd(wert) { ergebnis.umgerechnet.insert(.betrag) }
        if let wert = lesart.wert { merkeOriginal([wert], .betrag) }
        if let satz = handel.kurs { merkeOriginal([satz], .kurs) }
        let genannte = genannt + alleSummen + (lesart.wert.map { [$0] } ?? [])
        ergebnis.eigeneBetraege = Set(genannte.filter { $0.waehrung == heim }.map(\.wert))
        ergebnis.fremdeBetraege = Set((genannte + alleBetraege(nach: ["^\\s*summe\\s+st\\."], in: zeilen, letzte: true)).filter(umrechnen.istFremd).map(\.wert)).subtracting(ergebnis.eigeneBetraege)
        if ausschuettung { ergebnis.bruttobetrag = betrag } else { ergebnis.kurswert = betrag }
        let betragZeile = betrag == nil ? nil : lesart.wert?.zeile.map { nummern[$0] }
        if ausschuettung { ergebnis.zeileBrutto = betragZeile } else { ergebnis.zeileKurswert = betragZeile }
        if let auchBrutto {
            ergebnis.bruttobetrag = umrechnen.summe([auchBrutto])
            ergebnis.zeileBrutto = ergebnis.bruttobetrag == nil ? nil : auchBrutto.zeile.map { nummern[$0] }
        }
        ergebnis.gebuehren = summe(lesart.gebuehren, .gebuehren)
        ergebnis.steuergutschrift = summe(lesart.gutschriften, .steuern, gutschrift: true)
        ergebnis.kapitalertragsteuer = summe(steuer[0], .steuern)
        ergebnis.solidaritaetszuschlag = summe(steuer[1], .steuern)
        ergebnis.kirchensteuer = summe(steuer[2], .steuern)
        ergebnis.quellensteuer = art == .kauf && beweis != nil ? nil : summe(lesart.quellensteuer, .quellensteuer)
        ergebnis.ohneKurs = ohneKurs
        if ergebnis.gebuehren != nil { merke(.gebuehren, lesart.gebuehren.map(\.zeile)) }
        if ergebnis.quellensteuer != nil { merke(.quellensteuer, lesart.quellensteuer.map(\.zeile)) }

        let ende = beweis?.summe ?? wahrscheinlicheSumme(posten, lesart, umrechnen)
        ergebnis.ausmachenderBetrag = ende.flatMap { umrechnen.summe([$0]) }
        ergebnis.zeileAusmachend = ergebnis.ausmachenderBetrag == nil ? nil : ende?.zeile.map { nummern[$0] }
        ergebnis.ausmachendInHeim = ende?.waehrung == heim
        if let ende { ergebnis.spielraum = spielraum(lesart, ende, umrechnen) }
        ergebnis.summeBelegt = beweis != nil
        ergebnis.summeInFremder = beweis.map { umrechnen.istFremd($0.summe) } ?? false
        // Alle Zeilen, aus denen die Steuersumme entsteht; eine Null zählt nicht mit.
        var steuerquellen = (steuer.flatMap { $0 } + lesart.gutschriften).filter { $0.wert > 0 }
        if let beweis {
            switch ausgleich(beweis.lesart, beweis.summe, posten) {
            case .keiner: break
            case .unklar: ergebnis.steuerDanach = true
            case let .erstattet(zeilen, gesamt):
                // Der Steuerausgleich eines Verlusts kommt mit eigener Gutschrift: Beides zusammen kam auf dem Konto an.
                ergebnis.steuergutschrift = gesamt
                ergebnis.ausZweiGutschriften = true
                ergebnis.ausmachenderBetrag = ergebnis.ausmachenderBetrag.map { Rechner.runde($0 + gesamt) }
                steuerquellen = zeilen
            }
        }
        if posten.mitSteuer {
            let ohneSteuer = steuer.flatMap { $0 }.allSatisfy { $0.wert == 0 } && lesart.gutschriften.isEmpty
            let vorSteuern = ohneSteuer && istVorSteuern(ende, zeilen, klein)
            if let r = seite?.rechnung, seite?.isin == nil || seite?.isin == ergebnis.isin, ohneSteuer, ende?.waehrung == nil || ende?.waehrung == heim,
               ende.map({ abs($0.wert - r.vor) < 0.0051 }) == true {
                // Dieselbe Kennung und derselbe Betrag vor Steuern: Die Seite gehört zu dieser Abrechnung.
                if r.erstattet { ergebnis.steuergutschrift = r.summe } else {
                    ergebnis.kapitalertragsteuer = r.steuern[0].first?.wert
                    ergebnis.solidaritaetszuschlag = r.steuern[1].first?.wert
                    ergebnis.kirchensteuer = r.steuern[2].first?.wert
                }
                steuerquellen = r.steuern.flatMap { $0 }
                ergebnis.ausmachenderBetrag = r.nach
                ergebnis.zeileAusmachend = nummern[r.zeileNach]
                ergebnis.steuerseiteBelegt = true
                ergebnis.steuerDanach = false
            } else if vorSteuern || (seite?.nachDerSumme == true && ohneSteuer) {
                // Auch eine Steuerseite, die nicht passt oder nicht aufgeht, sagt: Hier war etwas zu versteuern.
                ergebnis.vorSteuern = vorSteuern
                ergebnis.nenntSteuermitteilung = vorSteuern && klein.contains("steuermitteilung")
                ergebnis.steuerDanach = true
            }
        }
        merke(.steuern, steuerquellen.map(\.zeile))

        // Stück × Kurs. Ohne bewiesene Summe gilt es nur auf den Cent.
        ergebnis.stueck = handel.stueck
        merke(.stueck, [handel.stueckZeile])
        ergebnis.kurs = handel.kurs.flatMap(umrechnen.wert)
        if ergebnis.kurs != nil { merke(.kurs, [handel.kurs?.zeile]) }
        ergebnis.kursBelegt = belegt(handel.stueck, handel.kurs, genau: beweis == nil)
        if beweis != nil, lesart.wert == nil, let errechnet = posten.errechnet {
            // Stück × Kurs und die Abzüge ergeben die Summe: Damit ist auch der Betrag bewiesen, der nirgends einzeln steht.
            ergebnis.kursBelegt = true
            if ausschuettung { ergebnis.bruttobetrag = errechnet } else { ergebnis.kurswert = errechnet }
        }
        if ausschuettung, beweis != nil, !ergebnis.kursBelegt, let st = handel.stueck, let satz = handel.kurs, let b = ergebnis.bruttobetrag,
           let u = umrechnen.wert(satz).map({ $0 / satz.wert }), vertraegt(stueck: st, satz: satz.wert, betrag: b, kurs: u) {
            // Der Betrag je Stück ist gerundet gedruckt („0,57 USD“) und beweist die Stückzahl nur ungefähr: Sie gilt, wenn sie zweimal dasteht.
            let genannt = Set(zeilen.indices.filter { i in zahlen(in: zeilen[i]).contains(st) }).count
            ergebnis.kursBelegt = genannt > 1
            ergebnis.nurStueckFraglich = genannt < 2
            ergebnis.kurs = b / st
        }
        // Bei Kursen von wenigen Cent deckt die Rundung auch eine falsche Stückzahl („3.040 × 0,001 €“ und 3,00 €): Dann muss es genau aufgehen.
        if ergebnis.kursBelegt, let k = handel.kurs?.wert, k < 0.05, !belegt(handel.stueck, handel.kurs, genau: true), !(ausschuettung && ergebnis.fremdwaehrung != nil) {
            ergebnis.nurStueckFraglich = true
        }
        let stueckzahlen = tabelle == nil ? stueckListe.map(\.wert) : tabellen.map(\.stueck)
        ergebnis.stueckUnsicher = Set(stueckzahlen).count > 1 && !ergebnis.kursBelegt
        ergebnis.stueckFragwuerdig = !ergebnis.kursBelegt
            && (genannt + alleSummen).contains { b in ergebnis.stueck.map { abs($0 - b.wert) < 0.000_01 } ?? false }
        // Ein Kurs ohne Währung kann in jeder stehen, und eine Vorabpauschale ist kein Handel: Beides widerlegt nichts.
        if !ergebnis.kursBelegt, let st = handel.stueck, let satz = handel.kurs, satz.waehrung != nil,
           !zeilen.contains(where: { $0.lowercased().contains("vorabpauschale") }) {
            let vergleichbar = (inJederWaehrung + alleSummen).filter { $0.wert > 0 && umrechnen.waehrung($0) == umrechnen.waehrung(satz) }
            // Gebühren in der Endsumme und gerundete Centkurse machen einige Prozent aus. „47.665“ kann auf Schweizer Belegen 47,665 heißen.
            let nahe = vergleichbar.contains { b in [st * satz.wert, st * satz.wert / 1000].contains { abs($0 - b.wert) <= 0.1 * b.wert } }
            // „5,00 STK 139,454 USD 697,27 USD“: Die Zeile der Stückzahl geht schon in sich auf.
            let inZeile = handel.stueckZeile.map { zahlen(in: zeilen[$0]) } ?? []
            let gehtAuf = inZeile.contains { a in a > 1 && inZeile.contains { b in ergibt(stueck: st, kurs: a, betrag: b) } }
            ergebnis.stueckWiderlegt = !vergleichbar.isEmpty && !nahe && !gehtAuf
        }
        // „Nominale USD 1.000,00“, Kurs in Prozent: Das ist ein Nennwert in Geld, keine Zahl von Stücken.
        if !ergebnis.kursBelegt, let st = handel.stueck, let nummer = handel.stueckZeile, istNennwert(st, zeilen[nummer...].prefix(2)) {
            ergebnis.stueckWiderlegt = true
        }
        // Mehrere Buchungen auf einem Blatt: Welche Stückzahl gemeint ist, sagt es nicht.
        if !ergebnis.kursBelegt, istAuszug(text) {
            ergebnis.stueck = nil
            ergebnis.fundstellen[.stueck] = nil
            ergebnis.stueckWiderlegt = false
            ergebnis.stueckFragwuerdig = false
        }
        ergebnis.fremdwaehrung = (lesart.alle + [handel.kurs, ende].compactMap { $0 }).first(where: umrechnen.istFremd).map(umrechnen.waehrung)
        ergebnis.umrechnung = ergebnis.fremdwaehrung == nil ? nil : kursDevise
        ergebnis.nenntKurs = gedruckt != nil || (ergebnis.fremdwaehrung.map { nenntKursOhnePaar(zeilen, von: $0, nach: heim) } ?? false)
        ergebnis.gerechneterKurs = gedruckt
        var kursrichtung = ergebnis.fremdwaehrung == nil ? nil : gedruckt
        // Kurs in fremder Währung, Betrag aber in Heimatwährung: Kurs je Stück aus dem Betrag, auch wenn der Umrechnungskurs verkehrt herum dasteht.
        if ergebnis.fremdwaehrung != nil, ergebnis.kursBelegt, let st = ergebnis.stueck, st > 0, let b = ergebnis.gelesenerBetrag {
            if let k = ergebnis.kurs { if abs(k * st - b) > 0.02 + 0.005 * b { ergebnis.kurs = b / st } } else { ergebnis.kurs = b / st }
        }
        // Angezeigt wird der Umrechnungskurs in der Richtung, in der er zum Betrag passt.
        if let kurs = handel.kurs, umrechnen.istFremd(kurs), ergebnis.kursBelegt, let st = handel.stueck, let b = ergebnis.gelesenerBetrag, let u = kursDevise {
            func passt(_ u: Double) -> Bool { abs(st * kurs.wert * u - b) <= 0.02 + 0.005 * b }
            if !passt(u) {
                ergebnis.umrechnung = passt(1 / u) ? 1 / u : nil
                kursrichtung = passt(1 / u) ? gedruckt?.andersherum : nil
            }
            ergebnis.umrechnungStimmig = ergebnis.umrechnung != nil && kursrichtung != nil
            // Ein Betrag, der selbst mit diesem Kurs umgerechnet ist, beweist die Richtung nicht.
            if ergebnis.umrechnung != nil, let wert = lesart.wert, !umrechnen.istFremd(wert) { kursrichtung?.belegt = true }
        }
        // Ist die Summe umgerechnet und geht auf, stimmt auch die Richtung.
        let errechnet = lesart.wert == nil && handel.kurs.map(umrechnen.istFremd) == true
        if let beweis, !umrechnen.istFremd(beweis.summe), !ergebnis.umgerechnet.isEmpty || errechnet { kursrichtung?.belegt = true }
        ergebnis.gedruckterKurs = kursrichtung?.belegt == true ? kursrichtung : nil
        if kursrichtung?.belegt == true { ergebnis.umrechnungStimmig = true }
        if beweis != nil { ergebnis = angeglichen(ergebnis) }

        // Zweifel, die keine Rechnung ausräumt.
        ergebnis.stueckzinsen = klein.contains("stückzinsen") || klein.contains("stueckzinsen")
        ergebnis.nachlass = !treffer("bonifikat|rabatt|nachlass|discount", in: klein).isEmpty
        ergebnis.storno = !treffer("(?:^|\\n)[^\\n]{0,40}\\bstorno(?:\\b|abrechnung|rechnung|buchung)(?!-? ?(?:und|oder|geb))", in: klein).isEmpty
        ergebnis.artZweifel = gewaehlt == nil && richtungZweifelhaft(ergebnis, beweis?.summe, posten, umrechnen, zeilen)
        if let tag = datum(klein, art: art) {
            ergebnis.datum = tag.datum
            ergebnis.datumUnsicher = !tag.eindeutig
            ergebnis.datumNebentag = tag.nebentag
            // Eine Gutschrift nennt den Zahltag oft einige Tage vorher, ein Handelstag kann nicht in der Zukunft liegen.
            ergebnis.tagInZukunft = tag.datum.timeIntervalSince(heute) > (ausschuettung ? 14 : 1) * 86_400
            // Diese Nummer zählt schon im ganzen Text.
            ergebnis.fundstellen[.datum] = [tag.zeile]
        }
        return ergebnis
    }

    /// Kurs je Stück, bei Ausschüttungen der Betrag je Stück.
    private static func kursbetrag(_ zeilen: [String], ausschuettung: Bool) -> Betrag? {
        let kurs = betrag(nach: ["kurs\\b", "abrech\\.-preis"], in: zeilen, letzte: false,
                          ausser: ["devisen", "dev.", "umrechnung", "wechselkurs", "limitkurs", "limit-kurs", "stopkurs", "stoppkurs"])
        if let kurs, kurs.wert > 0 { return kurs }
        let jeStueck = ["(?:pro|je|per) (?:stück|stueck|anteil|st\\.)", "dividendensatz", "ausschüttungssatz"] + (ausschuettung ? ["^(?:dividende|ertrag)\\s*:?(?=\\s+\\d)", gutschriftzeile] : [])
        // „Akkumulierter Ertrag pro Anteil 0,0000“ ist kein Kurs.
        return betrag(nach: jeStueck, in: zeilen, letzte: false, ausser: ["gewinn", "ausgabe"]).flatMap { $0.wert > 0 ? $0 : nil }
    }

    /// Stück und Kurs aus einer Zeile („STK 16,000 EUR 120,4000“, „123,000000 A0J206 DE000A0J2060“). Sie gelten nur, wenn sie den Betrag ergeben, oder
    /// wenn der Beleg keinen nennt: Dann entscheidet die Summe.
    private static func andererHandel(_ zeilen: [String], _ stueckListe: [Betrag], _ kurs: Betrag?, isin: String?, ausschuettung: Bool, ohneBetrag: Bool,
                                      belegt: (Double?, Betrag?) -> Bool) -> Handel? {
        func inZeile(_ eintrag: Betrag) -> Betrag? {
            guard let nummer = eintrag.zeile else { return nil }
            let alle = zahlen(in: zeilen[nummer])
            return alle.count < 2 ? nil : Betrag(wert: alle[alle.count - 1], waehrung: waehrungen(in: zeilen[nummer]).last, zeile: nummer)
        }
        for eintrag in stueckListe {
            if let neu = inZeile(eintrag), belegt(eintrag.wert, neu) { return Handel(stueck: eintrag.wert, stueckZeile: eintrag.zeile, kurs: neu) }
        }
        if let isin {
            for (nummer, zeile) in zeilen.enumerated() where zeile.contains(isin) && zeile.first?.isNumber == true {
                if let stueck = zahlen(in: zeile).first, belegt(stueck, kurs) { return Handel(stueck: stueck, stueckZeile: nummer, kurs: kurs) }
            }
        }
        guard ausschuettung else { return nil }
        // „STK 8 Muster ETF USD 0,493 p.STK“
        for (nummer, zeile) in zeilen.enumerated() {
            let klein = zeile.lowercased()
            guard let t = treffer("^stk\\s+([\\d.,]+)\\s.*\\b([a-z]{3})\\s+([\\d.,]+)\\s+p\\.\\s?stk", in: klein).first else { continue }
            guard let stueck = gruppe(t, 1, in: klein).flatMap(zahl), let satz = gruppe(t, 3, in: klein).flatMap(zahl), let code = gruppe(t, 2, in: klein) else { continue }
            let neu = Betrag(wert: satz, waehrung: code.uppercased(), zeile: nummer)
            if belegt(stueck, neu) { return Handel(stueck: stueck, stueckZeile: nummer, kurs: neu) }
            break
        }
        guard ohneBetrag else { return nil }
        for eintrag in stueckListe {
            guard let neu = inZeile(eintrag), neu.waehrung != nil, let nummer = eintrag.zeile, !treffer("\\d,\\d{4,}\\s*$", in: zeilen[nummer]).isEmpty else { continue }
            return Handel(stueck: eintrag.wert, stueckZeile: nummer, kurs: neu)
        }
        return nil
    }

    /// Jede Zahl einer Zeile mit ihrer Währung: „12,12 USD 10,17+ EUR“.
    private static func paare(_ zeile: String, _ nummer: Int) -> [Betrag] {
        let alle = zahlen(in: zeile), codes = waehrungen(in: zeile)
        let anzahl = min(alle.count, codes.count)
        return zip(alle.suffix(anzahl), codes.suffix(anzahl)).map { Betrag(wert: $0, waehrung: $1, zeile: nummer) }
    }

    /// Ohne Beweis die Summe, die am ehesten gemeint ist; sie dient nur als Vorschlag und Warnung. Steht sie vor einem Abzug und wiederholt nur den
    /// Betrag, sagt sie nichts. Auf einer zweiten Seite steht manchmal noch eine kleine Steuererstattung mit eigener Summe.
    private static func wahrscheinlicheSumme(_ p: Posten, _ l: Lesart, _ u: Umrechnung) -> Betrag? {
        let wert = l.wert.flatMap { u.summe([$0]) } ?? p.errechnet ?? 0
        let abzuege = l.gebuehren + l.gutschriften + (p.mitSteuer ? l.steuern.flatMap { $0 }.filter { $0.wert > 0 } : [])
        let letzter = (abzuege.compactMap(\.zeile) + p.gebuehrOhneZahl + p.steuerOhneZahl).max() ?? -1
        let uebrig = p.summen.filter { summe in !(abs((u.summe([summe]) ?? 0) - wert) < 0.015 && letzter > (summe.zeile ?? 0)) }
        return uebrig.last { (u.summe([$0]) ?? 0) >= wert * 0.4 } ?? uebrig.last
    }

    /// Kauf oder Verkauf? Zweifelhaft, wenn es nur in der anderen Richtung aufgeht oder ein Kauf „zu Ihren Gunsten“ endet.
    private static func richtungZweifelhaft(_ e: ErkannteAbrechnung, _ summe: Betrag?, _ p: Posten, _ u: Umrechnung, _ zeilen: [String]) -> Bool {
        if let zeile = summe?.zeile {
            let text = (zeilen[max(0, zeile - 1)] + " " + zeilen[zeile]).lowercased()
            return e.art == .kauf && text.contains("gunsten") && !text.contains("lasten")
        }
        guard e.art == .kauf || e.art == .verkauf, let betrag = e.gelesenerBetrag, let gebuehren = e.gebuehren, gebuehren > 0 else { return false }
        let andersherum = e.art == .verkauf ? betrag + gebuehren : betrag - gebuehren
        return p.summen.contains { u.summe([$0]).map { abs($0 - andersherum) < 0.0051 } ?? false }
    }

    private static func mitDeutschemTag(_ zeile: String) -> String {
        ersetze("(?<!\\d)(20\\d\\d)-(\\d\\d)-(\\d\\d)(?!\\d)", in: zeile, mit: "$3.$2.$1")
    }

    private static let steuerMuster = [["kapitalertrags?steuer", "kapest", "\\bkest\\b", "verrechnungssteuer", "\\bkapst\\b"],
                                       ["solidarit", "\\bsoli\\b", "\\bsolz\\b"], ["kirchensteuer", "\\bkist\\b"]]

    /// Zeilen eines Textes, ohne Rand; leere bleiben, damit die Nummern stimmen.
    static func rohZeilen(_ text: String) -> [String] {
        text.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespaces) }
    }

    /// Zeile, die eine Steuer nennt und sagt, dass sie gutgeschrieben wird. „Gutschrift nach Steuern“ gehört nicht dazu.
    private static func istSteuergutschrift(_ zeile: String) -> Bool {
        let steuer = "(?:kest|kapest|kapst|kapitalertrags?steuer|solidarit\\S*|soli|solz|kirchensteuer|kist)"
        // „Kapitalertragssteuer Optimierung 20,50 EUR“ ist zurückgegebene Steuer, mit Minus davor einbehaltene. „STEUERERSTATTUNG=N“ ist ein
        // unsichtbares Feld mancher PDFs.
        let muster = steuer + ".{0,30}(?:gutschrift|gutgeschrieben|erstatt|vergütung|optimierung(?!\\s*(?:eur)?\\s*[-−–]))"
            + "|steuer-?(?:gutschrift|erstattung|rück)(?!\\w*\\s*=)"
            + "|(?:gutschrift|gutgeschriebene|erstattung|erstattete|vergütung)\\s+(?:der |von |aus )?" + steuer
        return !treffer(muster, in: zeile.lowercased()).isEmpty
    }

    /// „Kapitalertragssteuer -13,33 EUR“ und darunter „Kapitalertragssteuer 13,33 EUR“: abgezogen und sofort zurückgegeben. Beide zählen nicht.
    private static func ohneAufgehobene(_ zeilen: [String]) -> [String] {
        let steuer = "^(?:kapitalertrags?steuer|solidarit\\S*|kirchensteuer)\\s+[-−–]\\s?(?=\\d)"
        var neu = zeilen
        for i in zeilen.indices {
            let klein = zeilen[i].lowercased()
            guard !treffer(steuer, in: klein).isEmpty else { continue }
            let ohneMinus = ersetze("\\s+[-−–]\\s?(?=\\d)", in: klein, mit: " ")
            guard let j = neu.indices.first(where: { neu[$0].lowercased() == ohneMinus }) else { continue }
            neu[i] = ""
            neu[j] = ""
        }
        return neu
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

    private static let proStueck = ["pro stück", "je stück", "pro stueck", "je stueck", "per stück", "per stueck", "pro st.", "je st."]
    private static let stueckMuster = ["(?:^|\\s)(?:stück|stueck|stk\\.?)(?=\\s|:|$)",
                                       // „St. Leonhardstrasse 25“ und „ST. A DIST“ nennen keine Stückzahl: Die Zahl muss gleich dahinter stehen.
                                       "(?:^|\\s)st\\.(?=\\s*:?\\s*(?:\\d|$))", "^nominale", "^(?:berechtigte ?)?anzahl\\b", "(?:^|\\bnominal )st(?=\\s+\\d)"]
    private static let summenMuster = ["ausmachender betrag", "endbetrag", "gutschriftsbetrag", "zu ihren lasten", "zu ihren gunsten", "^gesamt\\b",
                                       "gesamtbetrag", "^total\\b", "^gutschrift\\b", "^belastung\\b", "^wert\\s+(?=\\d{1,2}\\.\\d{1,2}\\.\\d{4})",
                                       "^(?:netto )?zu ?(?:lasten|gunsten) (?:von )?(?:konto|iban)", "^buchung auf konto",
                                       "^verrechnungskonto (?:valuta|wertstellung|datum der zahlung) betrag$"]
    static let bruttoMuster = ["bruttobetrag", "bruttoausschüttung\\s*:(?=\\s*\\d)", "\\bbrutto\\b", "bruttoertrag", "ausschüttungsbetrag", "dividendenbetrag", "^ertrag für",
                               "^(?:dividendengutschrift|ausschüttung)(?: nach § ?\\d+ kstg)?(?=\\s+[\\d.]+,\\d{2}[+ ]*[a-z]{3}\\b)",
                               gutschriftzeile, "^betrag (?=[a-z]{3}\\s+[\\d.]+[.,]\\d{2}(?!\\d))"]
    /// „16.09.2025 17.09.2025 Gutschrift 0,57 USD 1,907523 0,91 EUR“: Betrag je Stück, Stück, Betrag.
    private static let gutschriftzeile = "^\\d{1,2}\\.\\d{1,2}\\.\\d{4}\\s+\\d{1,2}\\.\\d{1,2}\\.\\d{4}\\s+gutschrift\\b"
    /// Zeilen mit diesen Wörtern nennen eine Steuer, aber nicht die einbehaltene dieses Belegs.
    private static let keineSteuer = ["bemessung", "grundlage", "pfl", "laufenden jahr", "steuersatz", "anrechenbar"] + jeAnteil
    private static let jeAnteil = ["fondsanteil", "pro stück", "pro anteil", "je anteil"]

    /// Eine Zeile „4 Stk. 121,20 EUR 484,80 EUR“: Stückzahl und die Beträge dahinter.
    struct Stueckzeile {
        var stueck: Double
        var danach: [Double]
        var waehrungen: [String]
        var zeile: Int
    }

    /// Dieselben Zeilen, leer an jeder Stelle, die den Bestand im Depot nennt; auch, wenn die Zahl erst unter dem Wort steht.
    private static func ohneBestandszeilen(_ zeilen: [String]) -> [String] {
        let nennt = zeilen.map { !treffer("\\b(?:gesamt|depot)?bestand\\b|\\bbisher", in: $0.lowercased()).isEmpty }
        return zeilen.indices.map { i in
            nennt[i] || (i > 0 && nennt[i - 1] && zahlen(in: zeilen[i - 1]).isEmpty && zeilen[i].first?.isNumber == true) ? "" : zeilen[i]
        }
    }

    /// Stückzahlen des Belegs, die verlässlichste zuerst: „Ausgeführt : 29 St.  Kurswert : 751,68 EUR“ nennt sie vor dem Wort, die Zahl dahinter
    /// ist Geld. „Summe St. 720“ zählt vor den einzelnen Teilausführungen. Ziffern aus Kennungen sind nie eine Stückzahl.
    private static func stueckangaben(_ zeilen: [String]) -> [Betrag] {
        let ohneKennung = zeilen.map { ersetze("\\bWKN:?\\s*[A-Z0-9]{6}\\b", in: ersetze(isinMuster, in: $0, mit: " "), mit: " ") }
        // „3. November 2026“, „3 Nov. 2026“ und „03.11.2026 Zürich“ sind ein Tag.
        let tag = "\\d{1,2}\\.?\\s*(?:\\d{1,2}\\.|j[aä]n|feb|mär|mar|apr|mai|jun|jul|aug|sep|okt|nov|dez)"
        let menge = "(\\d[\\d.]*(?:,\\d+)?)"
        let ausgefuehrt = "ausgeführt\\s*:?\\s*" + menge + "\\s*st\\.(?=\\s|$)"
        var davor: [Betrag] = [], uebrig = ohneKennung, teile: [Betrag] = []
        for (nummer, zeile) in ohneKennung.enumerated() {
            let klein = zeile.lowercased()
            // „1 STK = NOM 100,000“ sagt, wofür ein Stück steht, nicht, wie viele es sind.
            if istUmrechnungJeStueck(klein) {
                uebrig[nummer] = ""
                continue
            }
            // „Mischkurs von 19,35 EUR für insgesamt 1.560 Stück“ und darüber „Wir haben für Sie … gekauft“, darunter „500 N-Akt Muster AG“.
            let insgesamt = "insgesamt\\s+" + menge + "\\s+(?:stücke?|stk|st)\\b", titel = "^(?!" + tag + ")" + menge + "(?<!\\.)\\s+[a-zäöü]"
            let gehandelt = nummer > 0 && !treffer("wir haben für sie\\b.*(?:ge|ver)kauft", in: ohneKennung[nummer - 1].lowercased()).isEmpty
            if let t = treffer(insgesamt, in: klein).first ?? (gehandelt ? treffer(titel, in: klein).first : nil),
               let wert = gruppe(t, 1, in: klein).flatMap(zahl) {
                davor.append(Betrag(wert: wert, waehrung: nil, zeile: nummer))
                uebrig[nummer] = ""
                continue
            }
            // „Stück ausgeführt 600“ je Teilausführung: Zusammen sind es die gehandelten Stücke, die Order darüber war vielleicht größer.
            if let t = treffer("^stück ausgeführt\\s*:?\\s*" + menge + "$", in: klein).first, let wert = gruppe(t, 1, in: klein).flatMap(zahl) {
                teile.append(Betrag(wert: wert, waehrung: nil, zeile: nummer))
                uebrig[nummer] = ""
                continue
            }
            guard let t = treffer(ausgefuehrt, in: klein).first, let wert = gruppe(t, 1, in: klein).flatMap(zahl) else { continue }
            davor.append(Betrag(wert: wert, waehrung: nil, zeile: nummer))
            uebrig[nummer] = ""
        }
        if davor.isEmpty, let erste = teile.first { davor = [Betrag(wert: teile.reduce(0) { $0 + $1.wert }, waehrung: nil, zeile: erste.zeile)] }
        let summe = alleBetraege(nach: ["^\\s*summe\\s+st\\."], in: uebrig, letzte: false)
        return (davor + summe + alleBetraege(nach: stueckMuster, in: uebrig, letzte: false, ausser: proStueck)).filter { $0.wert > 0 }
    }

    private static func istUmrechnungJeStueck(_ klein: String) -> Bool { !treffer("\\bstk\\.?\\s*=\\s*nom", in: klein).isEmpty }

    private static func istNennwert(_ stueck: Double, _ zeilen: ArraySlice<String>) -> Bool {
        zeilen.contains { zeile in
            let gross = zeile.uppercased()
            return treffer("(?<![A-Z])[A-Z]{3}\\s+(\\d[\\d.,']*)(?!\\d)", in: gross).contains { t in
                !alleWaehrungen(in: Range(t.range, in: gross).map { String(gross[$0]) } ?? "").isEmpty
                    && (gruppe(t, 1, in: gross).flatMap(zahl).map { abs($0 - stueck) < 0.000_01 } ?? false)
            }
        }
    }

    /// Alle Zeilen mit einer Zahl direkt vor „Stk.“/„Stück“ (Tabellen der Neobroker). „09.02.2016 Stück 200“ gehört nicht dazu.
    static func stueckZeilen(_ zeilen: [String]) -> [Stueckzeile] {
        let muster = "(?<![\\d.,])(\\d{1,3}(?:\\.\\d{3})+(?:,\\d+)?|\\d+(?:[.,]\\d+)?)\\s*(?:stk\\.?|stücke?|stuecke?)(?=\\s|$)"
        var liste: [Stueckzeile] = []
        for (nummer, zeile) in zeilen.enumerated() {
            // Kleingeschrieben wäre eine Kennung hinter dem Betrag nicht mehr als solche zu erkennen.
            let klein = ersetze(isinMuster, in: zeile, mit: " ").lowercased()
            if proStueck.contains(where: { klein.contains($0) }) || istUmrechnungJeStueck(klein) { continue }
            guard let t = treffer(muster, in: klein).first, let anzahl = gruppe(t, 1, in: klein).flatMap(zahl),
                  let ende = Range(t.range, in: klein)?.upperBound else { continue }
            let rest = String(klein[ende...])
            liste.append(Stueckzeile(stueck: anzahl, danach: zahlen(in: rest), waehrungen: waehrungen(in: rest), zeile: nummer))
        }
        return liste
    }

    /// Kauf, Verkauf oder Ausschüttung nach Schlüsselwörtern.
    static func art(_ text: String) -> BuchungsArt? {
        // „Ausschüttungsgleiche Erträge“ und „Ausschüttungen“ stehen auch in der Steuerrechnung eines Kaufs oder Verkaufs.
        let klein = text.replacingOccurrences(of: "ausschüttungsgleich", with: " ")
        let gelesen = artNachWort(klein)
        guard gelesen == .ausschuettung, !treffer("(?:^|\\n)kurswert|preis pro anteil", in: klein).isEmpty else { return gelesen }
        return treffer("veräußerungs(?:gewinn|verlust)", in: klein).isEmpty ? nil : .verkauf
    }

    private static func artNachWort(_ klein: String) -> BuchungsArt? {
        // Zurückgezahlte Anleihen und zurückgegebene Fonds sind verkauft.
        if !treffer("rückzahlungs?(?:kurs|betrag)|(?:abrechnung:?|(?:^|\\n))[ \\t]*rücknahme\\b", in: klein).isEmpty { return .verkauf }
        if klein.contains("ertragszahlung") || klein.contains("erträgnisgutschrift") { return .ausschuettung }
        let ausschuettung = ["dividendengutschrift", "ausschüttung", "ertragsgutschrift", "dividende", "ertragsausschüttung"]
            .contains { klein.contains($0) }
        let abrechnung = !treffer("(?:wertpapier|order|effekten)[ -]?abrechnung(?!en)", in: klein).isEmpty
        if ausschuettung && !abrechnung { return .ausschuettung }
        let massnahme = ["kapitalmaßnahme", "kapitalmassnahme", "aktiensplit", "split", "zusammenlegung", "einbuchung", "ausbuchung",
                         "umtausch", "spin-off", "abspaltung"]
        if massnahme.contains(where: { klein.contains($0) }) && !abrechnung { return .kapitalmassnahme }
        if let t = treffer("für sie (ge|ver)kauft", in: klein).first { return gruppe(t, 1, in: klein) == "ver" ? .verkauf : .kauf }
        // Im Kleingedruckten eines Kaufs steht oft „Verkaufsprospekt“, auf Seite 2 eines Verkaufs „Kauf vom …“: Es gilt das erste der beiden Wörter.
        let ohneProspekt = ersetze("kauf(?:mann?|land|hof|haus)|verkaufsprospekt|verkaufsunterlagen|kauf\\s*/\\s*verkauf|an-?\\s*und verkauf", in: klein, mit: " ")
        if let t = treffer("(ver)?kauf(?=$|[^a-zäöüß]|s?abrechnung|s?auftrag|s?order)", in: ohneProspekt).first {
            return gruppe(t, 1, in: ohneProspekt) == nil ? .kauf : .verkauf
        }
        if ausschuettung { return .ausschuettung }
        if ohneProspekt.contains("verkauf") { return .verkauf }
        return ohneProspekt.contains("kauf") || ohneProspekt.contains("sparplan") ? .kauf : nil
    }

    /// Depotauszug statt Abrechnung: mehrere Wertpapiere auf einem Blatt. Daraus darf nie ein einzelner „Kauf“ werden.
    static func istAuszug(_ text: String) -> Bool {
        let kennungen = Set(treffer(isinMuster, in: text).compactMap { gruppe($0, 0, in: text) }.filter(istGueltigeISIN))
        let klein = text.lowercased()
        let titel = ["depotauszug", "depotübersicht", "depotaufstellung", "bestandsübersicht", "vermögensübersicht", "vermögensaufstellung"]
        return kennungen.count >= 3 || (kennungen.count >= 2 && titel.contains { klein.contains($0) })
    }

    /// Erste ISIN mit gültiger Prüfziffer, sonst die erste, die wenigstens so aussieht.
    static func isin(in text: String) -> String? {
        let gefunden = treffer(isinMuster, in: text).compactMap { gruppe($0, 0, in: text) }
        return gefunden.first(where: istGueltigeISIN) ?? gefunden.first(where: hatZiffern)
    }

    /// „ADRESSZEILE4“ hat zwölf Zeichen und zufällig eine passende Prüfziffer, ist aber keine Kennung: Eine ISIN hat mehrere Ziffern.
    private static func hatZiffern(_ isin: String) -> Bool { isin.filter { $0.isASCII && $0.isNumber }.count >= 3 }

    /// Prüfziffer einer ISIN (Buchstaben A=10 … Z=35, dann Luhn-Verfahren).
    static func istGueltigeISIN(_ isin: String) -> Bool {
        let zeichen = Array(isin.uppercased())
        guard zeichen.count == 12, hatZiffern(isin), let pruef = zeichen.last?.wholeNumberValue else { return false }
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

    /// Name des Wertpapiers: vor der Stückzahl einer Tabelle, hinter „Wertpapier“/„Wertpapierbezeichnung“, sonst neben, über oder unter der ISIN.
    static func name(zeilen: [String], isin: String?) -> (text: String, zeile: Int)? {
        // „12.000000 Stücke 2.1 USD“ neben oder über der Kennung: Der Name steht darüber, hinter ihm manchmal der Betrag.
        if let menge = zeilen.firstIndex(where: { !treffer("(?i)^(?:" + isinMuster + "\\s+)?\\d[\\d.,]*\\s+(?:stücke?|unit\\.)\\s+-?\\d[\\d.,]*\\s+[a-z]{3}\\b", in: $0).isEmpty }), menge > 0, let isin,
           zeilen[menge...min(menge + 1, zeilen.count - 1)].contains(where: { $0.contains(isin) }) {
            let darueber = ersetze("\\s+-?\\d[\\d.,]*\\s+[A-Z]{3}\\s*$", in: ohneKennungen(zeilen[menge - 1]), mit: "")
            if istName(darueber) { return (darueber, menge - 1) }
        }
        if let tabelle = stueckZeilen(zeilen).first(where: { $0.danach.count >= 2 }) {
            let davor = ersetze("(?i)^(?:ver)?kauf\\s+", in: ohneKennungen(zeilen[tabelle.zeile]), mit: "")
            if istName(davor) { return (davor, tabelle.zeile) }
        }
        for (index, zeile) in zeilen.enumerated() {
            if let t = treffer("^wertpapier(?:bezeichnung|name)?\\s*:?\\s+(.+)$", in: zeile, optionen: [.caseInsensitive]).first,
               let rest = gruppe(t, 1, in: zeile), !rest.lowercased().hasPrefix("abrechnung") {
                let sauber = ohneKennungen(rest)
                if sauber.count >= 3 { return (sauber, index) }
                if index + 1 < zeilen.count { return (ohneKennungen(zeilen[index + 1]), index + 1) }
            }
        }
        guard let isin, let index = zeilen.firstIndex(where: { $0.contains(isin) }) else { return nil }
        let nebenan = ohneKennungen(zeilen[index])
        let oben = index > 0 ? zeilen[index - 1] : "", unten = index + 1 < zeilen.count ? zeilen[index + 1] : ""
        let ueberschrift = ["abrechnung", "gutschrift", "dividende", "ausschüttung", "wertpapier", "depot", "datum", "valuta", "schlusstag", "handelstag", "zahltag"]
        let darueber = ueberschrift.contains { oben.lowercased().hasPrefix($0) } ? "" : ohneKennungen(oben)
        // Neben der ISIN steht oft nur die Gattung („Inhaber-Anteile“), der Name darüber.
        let gattung = !treffer("^(?:inhaber-|namens-|registered |reg\\. shares|actions |vink)", in: nebenan.lowercased()).isEmpty
        if istName(nebenan), !(gattung && istName(darueber)) { return (nebenan, index) }
        // „STK 2 Muster ETF EUR 104,37“ unter der Zeile mit der ISIN.
        if !treffer("^(?:stk\\.?|st\\.?|stück)\\s+\\d", in: unten.lowercased()).isEmpty, istName(ohneKennungen(unten)) { return (ohneKennungen(unten), index + 1) }
        if istName(darueber) { return (darueber, index - 1) }
        // Schweizer Belege: Name unter der Zeile mit Valor/ISIN (Zeile ohne Ziffern); ebenso unter einer Tabellenzeile mit Spaltenköpfen.
        let anderes = ["verwahr", "börse", "handels", "kurs", "depot", "datum"].contains { unten.lowercased().hasPrefix($0) }
        if !anderes, unten.filter(\.isLetter).count >= 3, !unten.contains(where: \.isNumber) || oben.lowercased().contains("isin") {
            return (ohneKennungen(unten), index + 1)
        }
        return nil
    }

    /// Bleibt ohne Spaltenköpfe und Währungen noch ein Wort übrig?
    private static func istName(_ text: String) -> Bool {
        let koepfe = "(?i)\\b(?:nominale?|kurs|stück|stueck|stk|einheit|umsatz|wkn|isin|anzahl|betrag|eur|usd|chf|gattungsbezeichnung|wertpapierbezeichnung|bezeichnung|wpknr)\\b"
        return ersetze(koepfe, in: text, mit: " ").filter(\.isLetter).count >= 3
    }

    /// Entfernt ISIN, WKN und Beschriftungen aus einem Namen.
    private static func ohneKennungen(_ text: String) -> String {
        var t = ersetze(isinMuster, in: text, mit: " ")
        t = ersetze("(?i)\\b(isin|wkn)\\b\\s*:?\\s*([A-Z0-9]{6}\\b)?", in: t, mit: " ")
        t = ersetze("(?i)\\bvalor(?:en)?(?:-?nr\\.?)?\\s*:?\\s*\\d{5,9}\\b", in: t, mit: " ")
        t = ersetze("\\([A-Z0-9]{6}\\)|\\(\\s*\\)", in: t, mit: " ")
        // „Stück 10 Name …“, „EUR 2.000,00 8,75 % Name …“ und „… EUR 104,37“ am Ende: Stückzahl und Kurs gehören nicht zum Namen.
        t = ersetze("(?i)^\\s*(?:stück|stueck|stk\\.?|st\\.?|nominale|eur)\\s+\\d[\\d.,]*\\s+(?=\\S)", in: t, mit: "")
        t = ersetze("\\s+(?:EUR|USD|CHF)\\s+\\d[\\d.,]*\\s*$", in: t, mit: "")
        t = ersetze("\\s+\\d{6}\\s*$", in: t, mit: "")
        // Tabellenzeile „Name 0,5873 Stk. 102,16 EUR …“: nur der Name.
        t = ersetze("(?i)\\s+\\d[\\d.,]*\\s*(?:stk\\.?|stücke?|unit\\.)(?:\\s.*)?$", in: t, mit: "")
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

    static let tagMuster = "(\\d{1,2})\\.(\\d{1,2})\\.(\\d{4})"

    /// Bei Kauf und Verkauf zuerst der Handelstag, bei Ausschüttungen der Zahltag; sonst ein anderer Tag, der dann als Nebentag gilt.
    /// Steht der Tag erst am Anfang der nächsten Zeile, gilt das. „Datum“ kann auch das Briefdatum sein: Nennt der Beleg mehrere Tage oder
    /// einen Handelstag, der nicht zu lesen ist, wird gefragt.
    static func datum(_ klein: String, art: BuchungsArt?) -> Tagesfund? {
        let luecke = "[^0-9\\n]{0,30}(?:\\n\\s*)?"
        var handel = ["schlusstag", "schlußtag", "handelstag", "handelsdatum", "geschäftstag", "ausführungstag", "ausführungsdatum"].map { $0 + luecke }
        // „Ausführung Ihres Auftrags vom …“ nennt den Tag des Auftrags, darum hier nur direkt dahinter.
        handel.append("ausführung[ \\t:/-]*(?:zeit|datum|am|vom)?[ \\t:]*(?:\\n\\s*)?")
        // „Market-Order Kauf am 15.02.2022, um 17:39 Uhr“. Auf einem Verkauf wäre „Kauf am“ der Tag der Anschaffung.
        if art != .ausschuettung { handel.append("(?<![a-zäöüß])" + (art == .verkauf ? "verkauf" : "kauf") + "[ \\t]+am[ \\t]+") }
        let zahlung = ["zahltag", "zahlungstag", "datum der zahlung", "zahlbar", "valuta", "wertstellung"].map { $0 + luecke } + ["(?<![a-zäöüß-])wert[ \\t:]+"]
        let ex = ["ex-tag" + luecke]
        let folge: [Tagesgruppe]
        if art == .ausschuettung {
            folge = [Tagesgruppe(muster: zahlung, nebentag: true, sicher: true), Tagesgruppe(muster: handel, nebentag: true, sicher: false, handel: true),
                     Tagesgruppe(muster: ex, nebentag: true, sicher: false)]
        } else {
            folge = [Tagesgruppe(muster: handel, nebentag: false, sicher: true, handel: true), Tagesgruppe(muster: zahlung + ex, nebentag: true, sicher: true)]
        }
        if art == .ausschuettung || art == nil, let fund = tagUnterValuta(klein) { return fund }
        for gruppe in folge {
            if let fund = tagesfund(gruppe, klein) { return fund }
        }
        let tage = Set(treffer("(?<!\\d)" + tagMuster, in: klein).compactMap { datum($0, klein) })
        let genannt = "(?:schlu(?:ss|ß)tag|handelstag|handelsdatum|geschäftstag|ausführungs(?:tag|datum|zeit))(?![a-zäöüß])|(?:^|\\n)ausführung(?![a-zäöüß-])"
        let handelstagFehlt = art != .ausschuettung && !treffer(genannt, in: klein).isEmpty
        // „Buchungsdatum“ oder „Druckdatum“ ist nicht der Handelstag, ein einzelnes „Datum“ schon, außer der Beleg nennt daneben einen
        // Handelstag, der nicht zu lesen ist („Schlusstag 3O.12.2026“).
        let rest: [(String, Bool)] = [("(?<![a-zäöüß])datum" + luecke, false), ("datum" + luecke, true), ("(?<!\\d)", true)]
        for (muster, nebentag) in rest {
            guard let t = treffer(muster + tagMuster, in: klein).first, let f = fund(t, klein) else { continue }
            return Tagesfund(datum: f.datum, zeile: f.zeile, eindeutig: tage.count == 1, nebentag: nebentag || handelstagFehlt)
        }
        return nil
    }

    /// „Verrechnungskonto Valuta Betrag“ als Spaltenkopf, darunter eine Zeile mit genau einem Tag. Nennt der Beleg an anderer Stelle eine andere
    /// Valuta, entscheidet das nichts.
    private static func tagUnterValuta(_ klein: String) -> Tagesfund? {
        let zeilen = klein.components(separatedBy: "\n"), wort = "valuta|wertstellung|datum der zahlung|zahltag|zahlungstag|zahlbar"
        for i in zeilen.indices.dropLast() where !zeilen[i].contains(where: \.isNumber) {
            if let fund = tagInSpalte(zeilen, i) { return fund }
            guard !treffer("\\b(?:valuta|wertstellung|datum der zahlung)\\b", in: zeilen[i]).isEmpty,
                  treffer("datum der zahlung|valuta|wertstellung|zahltag|zahlungstag|ex-tag|(?<![a-zäöüß])datum|schlu(?:ss|ß)tag|handelstag", in: zeilen[i]).count == 1 else { continue }
            let tage = treffer("(?<!\\d)" + tagMuster + "(?!\\d)", in: zeilen[i + 1])
            guard tage.count == 1, let tag = datum(tage[0], zeilen[i + 1]) else { continue }
            let genannt = treffer("(?:" + wort + ")[^0-9\\n]{0,30}(?:\\n\\s*)?" + tagMuster, in: klein).compactMap { datum($0, klein) }
            if genannt.allSatisfy({ $0 == tag }) { return Tagesfund(datum: tag, zeile: i + 1, eindeutig: true, nebentag: true) }
        }
        return nil
    }

    /// „Buchung Wertstellung Typ …“ oder „Nominal Ex-Tag Zahltag …“ als Spaltenköpfe, darunter eine Zeile mit ebenso vielen Tagen: Es gilt der
    /// an der Stelle des Zahltags.
    private static func tagInSpalte(_ zeilen: [String], _ i: Int) -> Tagesfund? {
        let worte = treffer("\\b(buchung(?:stag)?|ex-tag|wertstellung|valuta|zahltag)\\b", in: zeilen[i]).compactMap { gruppe($0, 1, in: zeilen[i]) }
        let zahltage = worte.indices.filter { !worte[$0].hasPrefix("buchung") && worte[$0] != "ex-tag" }
        guard worte.count > 1, zahltage.count == 1, let stelle = zahltage.first else { return nil }
        for j in (i + 1)..<min(zeilen.count, i + 4) where zeilen[j].contains(where: \.isNumber) {
            let tage = treffer("(?<!\\d)" + tagMuster + "(?!\\d)", in: zeilen[j]).compactMap { datum($0, zeilen[j]) }
            guard tage.count == worte.count, zip(worte, tage).allSatisfy({ $0 != "ex-tag" || $1 <= tage[stelle] }) else { return nil }
            return Tagesfund(datum: tage[stelle], zeile: j, eindeutig: true, nebentag: true)
        }
        return nil
    }

    /// Bezeichnungen, die gleich viel gelten.
    private struct Tagesgruppe {
        var muster: [String]
        var nebentag: Bool
        var sicher: Bool
        /// Handelstage: Zwischen Wort und Tag darf kein anderes Tageswort stehen, und alle genannten müssen derselbe Tag sein.
        var handel = false
    }

    private static func tagesfund(_ gruppe: Tagesgruppe, _ klein: String) -> Tagesfund? {
        var erster: (datum: Date, zeile: Int, allein: Bool)?
        var tage: Set<Date> = []
        for muster in gruppe.muster {
            let alle = treffer(muster + tagMuster, in: klein).filter { !gruppe.handel || !nenntAnderenTag($0, klein) }
            if erster == nil || gruppe.handel { tage.formUnion(alle.compactMap { datum($0, klein) }) }
            if erster == nil, let t = alle.first { erster = fund(t, klein) }
            if erster != nil, !gruppe.handel { break }
        }
        guard let erster else { return nil }
        return Tagesfund(datum: erster.datum, zeile: erster.zeile, eindeutig: gruppe.sicher && erster.allein && tage.count == 1, nebentag: gruppe.nebentag)
    }

    /// „Schlusstag   Valuta 04.01.2027“: Der Tag gehört zur Valuta.
    private static func nenntAnderenTag(_ t: NSTextCheckingResult, _ klein: String) -> Bool {
        guard let ganz = Range(t.range, in: klein), let tag = Range(t.range(at: 1), in: klein) else { return false }
        let davor = String(klein[ganz.lowerBound..<tag.lowerBound].dropFirst(8))
        return !treffer("valuta|wertstellung|zahltag|zahlungstag|ex-tag|(?<![a-zäöüß])datum", in: davor).isEmpty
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
              // „1025“ statt 2025: Vor 1990 gab es diese Belege nicht, da ist eine Ziffer verlesen.
              (1...31).contains(tag), (1...12).contains(monat), jahr >= 1990,
              let datum = kalender.date(from: DateComponents(year: jahr, month: monat, day: tag, hour: 12)) else { return nil }
        // Aus dem 31.02. würde sonst still der 3. März.
        return kalender.component(.day, from: datum) == tag ? datum : nil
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
        guard punktIstKomma(text) else {
            // Hinter „1.0759“ und „23.908066“ stehen mehr als drei Stellen: Das kann keine Tausendertrennung sein.
            return ersetze("(?<![\\d.,])(?!(?:0\\d|1[0-2])\\.20\\d\\d(?!\\d))(\\d{1,4})\\.(\\d{4,10})(?!\\d|[.,]\\d)", in: text, mit: "$1,$2")
        }
        let ohneStrich = ersetze("(?<=\\d)['’,](?=\\d{3})", in: text, mit: "")
        return ersetze("(?<![\\d.,])(\\d+)\\.(\\d{1,8})(?!\\d|\\.\\d)", in: ohneStrich, mit: "$1,$2")
    }

    static func einheitlich(zeilen: [String]) -> [String] {
        einheitlich(zeilen.joined(separator: "\n")).components(separatedBy: "\n")
    }

    /// Der Beleg nennt Franken, trennt Tausender mit Strich oder schreibt Beträge wie „25.20 USD“, und nirgends steht ein Komma vor
    /// Nachkommastellen.
    static func punktIstKomma(_ text: String) -> Bool {
        !treffer("\\bCHF\\b|\\d['’]\\d{3}|(?<![\\d.])\\d+\\.\\d{2} ?(?:EUR|USD|GBP|€|\\$)|(?:\\b(?:EUR|USD|GBP)|€|\\$) ?\\d+\\.\\d{2}(?![\\d.])", in: text).isEmpty && treffer("\\d,\\d{1,8}(?![\\d.])", in: text).isEmpty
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
        // „JPY 55 384,00“: Leerzeichen zwischen den Tausendern, aber nur direkt hinter der Währung, sonst sind es zwei Zahlen.
        t = ersetze("(?i)\\b(EUR|USD|CHF|GBP|JPY|DKK|SEK|NOK) (\\d{1,3}) (\\d{3}) (\\d{3},\\d{2})(?!\\d)", in: t, mit: "$1 $2$3$4")
        t = ersetze("(?i)\\b(EUR|USD|CHF|GBP|JPY|DKK|SEK|NOK) (\\d{1,3}) (\\d{3},\\d{2})(?!\\d)", in: t, mit: "$1 $2$3")
        t = ersetze(isinMuster, in: t, mit: " ")
        t = ersetze("(?i)\\bwkn\\b\\s*:?\\s*[A-Z0-9]{6}\\b", in: t, mit: " ")
        t = ersetze("\\d{1,2}\\.\\d{1,2}\\.\\d{2,4}", in: t, mit: " ")
        t = ersetze("(?i)\\d{1,2}\\.\\s*(?:januar|februar|märz|maerz|april|mai|juni|juli|august|september|oktober|november|dezember)\\s+\\d{4}", in: t, mit: " ")
        t = ersetze("\\d{1,2}:\\d{2}(?::\\d{2})?", in: t, mit: " ")
        t = ersetze("\\d+(?:[.,]\\d+)?\\s*%", in: t, mit: " ")
        // Lange Kontonummern, aber nicht die Nachkommastellen von „1,1339000000“.
        t = ersetze("(?<![\\d.,])\\d{7,}", in: t, mit: " ")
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

    /// Zahl hinter einer Beschriftung: in derselben Zeile, sonst in der nächsten Zeile, wenn diese nur einen Betrag enthält.
    private static func betrag(nach muster: [String], in zeilen: [String], letzte: Bool, ausser: [String] = []) -> Betrag? {
        alleBetraege(nach: muster, in: zeilen, letzte: letzte, ausser: ausser, hoechstens: 1).first
    }

    /// Dasselbe für jede Zeile mit einer der Beschriftungen, von oben nach unten.
    static func alleBetraege(nach muster: [String], in zeilen: [String], letzte: Bool, ausser: [String] = [], hoechstens: Int = .max,
                                     darunter: (String) -> Bool = DokumentLeser.istBetragszeile) -> [Betrag] {
        func waehle(aus text: String, _ nummer: Int) -> Betrag? {
            let gefunden = zahlen(in: text), codes = waehrungen(in: text)
            guard let wert = letzte ? gefunden.last : gefunden.first else { return nil }
            return Betrag(wert: wert, waehrung: letzte ? codes.last : codes.first, zeile: nummer)
        }
        var liste: [Betrag] = []
        for (index, zeile) in zeilen.enumerated() {
            let klein = zeile.lowercased()
            if ausser.contains(where: { klein.contains($0) }) { continue }
            for m in muster {
                guard let t = treffer(m, in: klein).first, let bereich = Range(t.range, in: klein) else { continue }
                var neu = waehle(aus: String(klein[bereich.upperBound...]), index)
                if neu == nil, index + 1 < zeilen.count, darunter(zeilen[index + 1]) { neu = waehle(aus: zeilen[index + 1], index + 1) }
                if let neu {
                    liste.append(neu)
                    break
                }
            }
            if liste.count >= hoechstens { break }
        }
        return liste
    }

    /// Alle Zeilen, die eine Summe nennen, mit Nachkommastellen: Eine Kontonummer dahinter ist keine.
    static func summenBetraege(_ zeilen: [String]) -> [Betrag] {
        alleBetraege(nach: summenMuster, in: zeilen, letzte: true, darunter: istSummenzeile)
            .filter { b in b.zeile.map { !treffer("(?:[.,]\\d{2}|,\\d{3})(?!\\d)", in: zeilen[$0]).isEmpty } ?? false }
    }

    /// Unter „Betrag zu Ihren Lasten“ steht der Betrag oft in einer Zeile mit Kontonummer, Tag und zwei Währungen.
    private static func istSummenzeile(_ zeile: String) -> Bool {
        guard !zahlen(in: zeile).isEmpty else { return false }
        if zeile.lowercased().hasPrefix("konto") { return true }
        return ersetze("(?i)\\b(?:EUR|USD|CHF|GBP|DKK|SEK|NOK|JPY|CAD|AUD|HKD|SGD|PLN|CZK|HUF|ZAR)\\b", in: zeile, mit: " ").filter(\.isLetter).count <= 4
    }

    private static let gebuehrWoerter = [
        "provision", "ordergebühr", "orderentgelt", "transaktionsentgelt", "fremde spesen", "fremdspesen", "börsengebühr", "börsenentgelt",
        "börsenplatzentgelt", "börsenplatzgebühr", "handelsplatzgebühr", "handelsplatzentgelt", "maklercourtage", "xetra-entgelt",
        "abwicklungsentgelt", "fremdkostenzuschlag", "fremdkosten", "spesen", "courtage", "umsatzabgabe", "handelsentgelt", "transaktionsgebühr",
        "grundgebühr", "liefergebühr", "abwicklungsgebühr", "xetra-kosten", "finanztransaktionssteuer", "finanztransaktionsteuer", "börsenplatzabhäng",
        "handelsplatzkosten", "transaktionsservice", "gebühren extern", "inkassogebühr", "auslagen", "ausgabegebühr", "abwickl.entgelt",
        "abwicklungspauschale", "abwicklungskosten"
    ]

    /// Gebühren je Zeile, jede mit ihrer Währung. Steht die Zahl erst in der nächsten Zeile, gilt sie, wenn sie dort allein steht. `ohneZahl`:
    /// kurze Zeilen, die eine Gebühr nennen, aber keine lesbare Zahl. „Provisionsfrei“ und „berücksichtigte Ordergebühren“ (aus der
    /// Steuerrechnung) sind keine Gebühren dieses Belegs, und eine Summe unter den einzelnen Gebühren zählt nicht noch einmal.
    private static func gebuehrenzeilen(_ zeilen: [String]) -> (gefunden: [Betrag], ohneZahl: [Int]) {
        let frei = "[a-zäöüß-]*(?:provisions|gebühren|spesen|courtage)[ -]?frei[a-zäöüß]*"
            + "|(?:keine?|kein cent|ohne) [a-zäöüß]*(?:provision|gebühr|spesen|courtage|entgelt)[a-zäöüß]*"
        let steuerteil = zeilen.firstIndex { $0.lowercased().contains("ermittlung steuerrelevant") } ?? zeilen.count
        var alle: [(nummer: Int, betrag: Betrag)] = [], ohneZahl: [Int] = []
        for (nummer, zeile) in zeilen.enumerated() {
            let klein = ersetze(frei, in: zeile.lowercased(), mit: " ")
            // „Umsatzsteuer: -0,19 EUR“ auf die Provision (Österreich).
            if !treffer("^umsatzsteuer\\s*:?\\s*-\\s?\\d", in: klein).isEmpty, let z = zahlen(in: klein).last {
                alle.append((nummer, Betrag(wert: z, waehrung: waehrungen(in: klein).last, zeile: nummer, beschriftung: beschriftung(klein))))
                continue
            }
            // „Fremde Spesen enthalten 19 % MwSt 0,01 EUR“ erklärt nur, was schon dasteht.
            if klein.contains("enthalten"), klein.contains("mwst") { continue }
            guard let wort = gebuehrWoerter.first(where: { klein.contains($0) }), let bereich = klein.range(of: wort),
                  treffer("ber(?:ü|ue|u)cksichtigt", in: klein).isEmpty else { continue }
            let rest = String(klein[bereich.upperBound...]), vorn = beschriftung(klein)
            // Ein Rabatt mindert die Gebühr darüber.
            let vorzeichen: Double = treffer("rabatt|discount|nachlass|ermäßigung", in: klein).isEmpty ? 1 : -1
            if let z = zahlen(in: rest).last {
                alle.append((nummer, Betrag(wert: vorzeichen * z, waehrung: waehrungen(in: rest).last, zeile: nummer, beschriftung: vorn)))
            } else if nummer + 1 < zeilen.count, istBetragszeile(zeilen[nummer + 1]), zahlen(in: zeilen[nummer + 1]).count == 1 {
                let naechste = zeilen[nummer + 1]
                alle.append((nummer, Betrag(wert: vorzeichen * zahlen(in: naechste)[0], waehrung: waehrungen(in: naechste).last, zeile: nummer + 1, beschriftung: vorn)))
            } else if klein.count <= 40, nummer < steuerteil, treffer("\\binkl|mwst|keine", in: klein).isEmpty {
                ohneZahl.append(nummer)
            }
        }
        if alle.contains(where: { $0.nummer < steuerteil }) { alle.removeAll { $0.nummer >= steuerteil } }
        var gefunden: [Betrag] = []
        for (_, b) in alle {
            let istSumme = b.beschriftung?.hasPrefix("summe") == true || b.beschriftung?.hasPrefix("gesamt") == true
            let bisher = gefunden.reduce(0) { $0 + $1.wert }
            if istSumme, !gefunden.isEmpty, abs(bisher - b.wert) < 0.005 { continue }
            gefunden.append(b)
        }
        return (gefunden, ohneZahl)
    }

    /// Kurze Zeilen, die mit einer Steuer beginnen, aber keine lesbare Zahl nennen.
    private static func steuernOhneZahl(_ zeilen: [String]) -> [Int] {
        let muster = "^(?:kest|kapest|kapst|kapitalertrags?steuer|solidarit\\S*|soli|solz|kirchensteuer|kist)(?![a-zäöüß])"
        return zeilen.indices.filter { i in
            let klein = zeilen[i].lowercased()
            guard klein.count <= 40, !treffer(muster, in: klein).isEmpty, !keineSteuer.contains(where: { klein.contains($0) }) else { return false }
            guard zahlen(in: klein).isEmpty else { return false }
            return !(i + 1 < zeilen.count && istBetragszeile(zeilen[i + 1]))
        }
    }

    /// Die Buchstaben vor der ersten Ziffer, ohne Währungskürzel.
    private static func beschriftung(_ klein: String) -> String {
        let vorn = String(klein.prefix { !$0.isNumber })
        return ersetze("\\b(?:eur|usd|chf|gbp)\\b", in: vorn, mit: "").filter(\.isLetter)
    }

    static func istBetragszeile(_ zeile: String) -> Bool {
        zeile.filter(\.isLetter).count <= 4 && !zahlen(in: zeile).isEmpty
    }

    // MARK: Regex-Helfer

    /// Fertig übersetzte Muster: Dieselben laufen über jede Zeile.
    private static let regeln = NSCache<NSString, NSRegularExpression>()

    private static func regel(_ muster: String, _ optionen: NSRegularExpression.Options = []) -> NSRegularExpression? {
        let schluessel = "\(optionen.rawValue)|\(muster)" as NSString
        if let fertig = regeln.object(forKey: schluessel) { return fertig }
        guard let neu = try? NSRegularExpression(pattern: muster, options: optionen) else { return nil }
        regeln.setObject(neu, forKey: schluessel)
        return neu
    }

    static func treffer(_ muster: String, in text: String, optionen: NSRegularExpression.Options = []) -> [NSTextCheckingResult] {
        guard let regex = regel(muster, optionen) else { return [] }
        return regex.matches(in: text, range: NSRange(text.startIndex..., in: text))
    }

    static func gruppe(_ t: NSTextCheckingResult, _ index: Int, in text: String) -> String? {
        guard index < t.numberOfRanges, let bereich = Range(t.range(at: index), in: text) else { return nil }
        return String(text[bereich])
    }

    static func ersetze(_ muster: String, in text: String, mit ersatz: String) -> String {
        guard let regex = regel(muster) else { return text }
        return regex.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text), withTemplate: ersatz)
    }
}
