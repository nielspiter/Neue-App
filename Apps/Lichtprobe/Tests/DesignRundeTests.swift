import XCTest
import CoreImage
import PhotosUI
import SwiftData
import SwiftUI
@testable import Lichtprobe

/// Design-Runde vom 28.12.2026 (E1 bis E6), offene Punkte der Nachprüfung (P1 bis P6) und die Gratis-Zahl im Profil.
final class DesignRundeTests: XCTestCase {
    private func daten(_ name: String = "markt", licht: Double = 0, kante: CGFloat = 1000) throws -> Data {
        try XCTUnwrap(Bildwerk.jpeg(Bildwerk.beispiel(name, licht: licht, kante: kante)))
    }

    @MainActor
    private func archiv() throws -> ModelContainer {
        let ort = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).store")
        return try ModelContainer(for: Abzug.self, configurations: ModelConfiguration(url: ort))
    }

    /// Lässt etwas so lange warten, bis der Test es freigibt.
    private final class Tor: @unchecked Sendable {
        private let strom: AsyncStream<Void>
        private let auf: AsyncStream<Void>.Continuation
        init() { (strom, auf) = AsyncStream<Void>.makeStream() }
        func oeffnen() { auf.finish() }
        func warten() async { for await _ in strom {} }
    }

    @MainActor
    private func warteBis(_ was: String, _ bedingung: () -> Bool) async {
        let ende = Date.now.addingTimeInterval(180)
        while !bedingung(), Date.now < ende { try? await Task.sleep(for: .milliseconds(20)) }
        XCTAssertTrue(bedingung(), was)
    }

    /// Mittlere Bildwerte Rot, Grün, Blau.
    private func mittel(_ bild: CIImage) -> [Double] {
        let r = Bildwerk.labor.raster(bild, kante: 64)
        return (0..<3).map { k in
            (0..<r.anzahl).reduce(0.0) { $0 + Double(r.werte[$1 * 3 + k]) } / Double(max(1, r.anzahl))
        }
    }

    private func mittel(_ daten: Data) throws -> [Double] { mittel(try XCTUnwrap(Bildwerk.bild(aus: daten))) }

    private func inAllenSprachen(_ pruefen: (String) -> Void) {
        let vorher = UserDefaults.standard.string(forKey: AppSprache.key)
        defer { UserDefaults.standard.set(vorher, forKey: AppSprache.key) }
        for sprache in AppSprache.supported {
            UserDefaults.standard.set(sprache, forKey: AppSprache.key)
            pruefen(sprache)
        }
    }

    private func hoehe(_ text: String, _ groesse: CGFloat, _ gewicht: UIFont.Weight, breite: CGFloat) -> CGFloat {
        let r = (text as NSString).boundingRect(with: CGSize(width: breite, height: 10_000), options: [.usesLineFragmentOrigin, .usesFontLeading],
                                                attributes: [.font: UIFont.systemFont(ofSize: groesse, weight: gewicht)], context: nil)
        return r.height.rounded(.up)
    }

    // MARK: P1 „Gesichert“ nur für die gesicherte Fassung

    /// Stufe 4 wird gesichert; währenddessen geht es zurück zum Befund. In Fotos und im Archiv landet Stufe 4, und der Vorschlag gilt nicht als gesichert.
    @MainActor
    func testZurueckWaehrendDesSicherns() async throws {
        let lager = try archiv(), context = lager.mainContext
        let foto = try daten(licht: -2), p = Pruefung(), stufe4 = Korrektur(belichtung: 3)
        await p.laden { foto }
        p.uebernehmen(stufe4)
        await p.richten()
        var kopie: Data?
        p.ablegen = { kopie = $0.daten; return .gesichert }
        let lauf = Task { @MainActor in await p.sichern(in: context) }
        await Task.yield()
        p.zumBefund()
        XCTAssertNotEqual(p.korrektur, stufe4)
        let ausgang = await lauf.value
        XCTAssertEqual(ausgang, .gesichert)
        XCTAssertFalse(p.gesichert, "der Vorschlag wurde nie gesichert")
        XCTAssertEqual(try context.fetch(FetchDescriptor<Abzug>()).map(\.korrektur), [stufe4])
        let original = try XCTUnwrap(Bildwerk.bild(aus: foto)), ist = try mittel(try XCTUnwrap(kopie))
        let soll = mittel(Bildwerk.labor.anwenden(stufe4, auf: original))
        for k in 0..<3 { XCTAssertEqual(ist[k], soll[k], accuracy: 0.03) }
    }

    @MainActor
    func testSichernOhneStoerungGiltAlsGesichert() async throws {
        let lager = try archiv()
        let foto = try daten(licht: -2), p = Pruefung()
        await p.laden { foto }
        p.uebernehmen(Korrektur(belichtung: 1))
        await p.richten()
        p.ablegen = { _ in .keinRecht }
        let ohneRecht = await p.sichern(in: lager.mainContext)
        XCTAssertEqual(ohneRecht, .keinRecht)
        XCTAssertFalse(p.gesichert)
        p.ablegen = { _ in .gesichert }
        _ = await p.sichern(in: lager.mainContext)
        XCTAssertTrue(p.gesichert)
        XCTAssertEqual(try lager.mainContext.fetchCount(FetchDescriptor<Abzug>()), 1)
    }

    /// Voller Speicher oder anderer Fehler: kein Haken, nichts im Archiv, ein zweiter Versuch geht.
    @MainActor
    func testFehlerBeimSichernZeigtKeinenHaken() async throws {
        let lager = try archiv()
        let foto = try daten(licht: -2), p = Pruefung()
        await p.laden { foto }
        p.uebernehmen(Korrektur(belichtung: 1))
        await p.richten()
        p.ablegen = { _ in .fehler }
        let ausgang = await p.sichern(in: lager.mainContext)
        XCTAssertEqual(ausgang, .fehler)
        XCTAssertFalse(p.gesichert)
        XCTAssertEqual(try lager.mainContext.fetchCount(FetchDescriptor<Abzug>()), 0)
        p.ablegen = { _ in .gesichert }
        _ = await p.sichern(in: lager.mainContext)
        XCTAssertTrue(p.gesichert)
    }

    /// Die Kopie ist in Fotos, das Archiv ließ sich nicht schreiben: Haken ja, aber die Seite sagt es. Später klappt es doch noch.
    @MainActor
    func testFehlenderArchivEintragWirdGemeldet() async throws {
        struct Voll: Error {}
        let lager = try archiv(), context = lager.mainContext
        let foto = try daten(licht: -2), p = Pruefung()
        await p.laden { foto }
        p.uebernehmen(Korrektur(belichtung: 1))
        await p.richten()
        p.ablegen = { _ in .gesichert }
        p.archivSchreiben = { _ in throw Voll() }
        let ausgang = await p.sichern(in: context)
        XCTAssertEqual(ausgang, .gesichert)
        XCTAssertTrue(p.gesichert)
        XCTAssertTrue(p.archivFehlt)
        XCTAssertNil(p.eintrag)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Abzug>()), 0)
        p.archivSchreiben = nil
        let neu = await p.archivEintrag()
        XCTAssertTrue(p.eintragen(neu, zeit: p.zeit, in: context))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Abzug>()), 1)
        _ = await p.sichern(in: context)
        XCTAssertFalse(p.archivFehlt)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Abzug>()), 1)
    }

    // MARK: P2 Hinweise auch nach einem Abbruch

    @MainActor
    func testAbbruchDerSerieNenntVerluste() async throws {
        let klein = Bildwerk.beispiel("markt", licht: 0, kante: 60), foto = try daten(kante: 300), serie = Serie(), tor = Tor()
        var geholt = 0
        serie.holen = { _ in
            geholt += 1
            if geholt == 1 { throw URLError(.notConnectedToInternet) }
            if geholt == 3 { await tor.warten() }
            return foto
        }
        let lauf = Task { @MainActor in await serie.verarbeiten((0..<4).map { PhotosPickerItem(itemIdentifier: "\($0)") }) }
        await warteBis("beim dritten Foto") { geholt == 3 }
        var live = SerienBild(item: nil, vorschau: klein, vorher: UIImage(), nachher: UIImage(), befunde: [], korrektur: Korrektur())
        live.verluste = [.live]
        serie.bilder.append(live)
        serie.abbrechen()
        tor.oeffnen()
        _ = await lauf.value
        let meldung = try XCTUnwrap(serie.meldung)
        XCTAssertTrue(meldung.hasPrefix(T("serie.abgebrochen", 2, 4)), meldung)
        XCTAssertTrue(meldung.contains(T("serie.live", 1)), meldung)
        XCTAssertTrue(meldung.contains(T("serie.nichtGeladen", 1)), meldung)
    }

    // MARK: P3 Archiv

    func testVonHandGedrehtHeisstImArchivNichtAllesGut() {
        XCTAssertEqual(BefundText.archivTitel([], korrektur: Korrektur(drehungGrad: 3)), T("jetzt.anders"))
        XCTAssertNotEqual(T("jetzt.anders"), T("satz.gut"))
        XCTAssertEqual(BefundText.archivTitel([], korrektur: Korrektur()), T("satz.gut"))
        XCTAssertEqual(BefundText.archivTitel([.horizont], korrektur: Korrektur(drehungGrad: 3)), T("befund.horizont"))
    }

    // MARK: P4 und E3 Regler

    /// Was bei den Streifen rechts liegt, liegt auch am Regler rechts.
    func testReglerLiegtSoHerumWieDieStreifen() {
        let faelle: [(BefundArt, Double)] = [(.dunkel, 1.5), (.dunkel, 0), (.hell, -2), (.zuBlau, 20), (.zuWarm, -20), (.gesichtImSchatten, 1), (.horizont, 0), (.zuBlau, 0), (.kontrast, 0), (.saettigung, 0)]
        for (art, v) in faelle {
            let mass = Korrektur.regler(art, vorschlag: v), werte = Korrektur.stufenWerte(art, vorschlag: v)
            let stellen = werte.map(mass.anteil)
            XCTAssertEqual(stellen, stellen.sorted(), "\(art) \(v)")
            XCTAssertGreaterThan(stellen[4], 0.5, "\(art) \(v)")
            for wert in werte { XCTAssertEqual(mass.wert(an: mass.anteil(wert)), wert, accuracy: 0.051, "\(art) \(v)") }
        }
    }

    func testReglerFuelltVomOriginalAus() {
        let mass = Korrektur.regler(.dunkel, vorschlag: 1.5)
        XCTAssertEqual(mass.null, 0.5, accuracy: 0.001)
        XCTAssertEqual(mass.wert(an: 0.5), 0, "die Mitte ist genau das Original")
        XCTAssertEqual(mass.fuellung(0), 0.5...0.5)
        XCTAssertEqual(mass.fuellung(-1).upperBound, 0.5, accuracy: 0.001, "dunkler füllt nach links")
        XCTAssertEqual(mass.fuellung(1).lowerBound, 0.5, accuracy: 0.001)
        XCTAssertEqual(mass.wert(an: mass.anteil(1.5)), 1.5)
        XCTAssertGreaterThan(mass.weiter(0, rechts: true), 0)
        let gegen = Korrektur.regler(.hell, vorschlag: -2)
        XCTAssertLessThan(gegen.weiter(0, rechts: true), 0, "rechts heißt hier dunkler, wie bei den Streifen")
    }

    /// Der Wert steht in Worten da, die Enden sagen, wohin es geht.
    func testReglerSagtRichtungInJederSprache() {
        inAllenSprachen { sprache in
            let paare = [("regler.dunkler", "regler.heller"), ("regler.kuehler", "regler.waermer"), ("regler.weniger", "regler.mehr")]
            for (a, b) in paare {
                XCTAssertNotEqual(T(a), a, sprache)
                XCTAssertNotEqual(T(a), T(b), sprache)
            }
            for key in ["streifen.alle", "streifen.behalten"] { XCTAssertNotEqual(T(key), key, sprache) }
            XCTAssertNotEqual(T("streifen.behalten"), T("streifen.uebernehmen"), sprache)
            XCTAssertEqual(BefundText.einstellung(-1, .dunkel), T("wert.stufe", "1") + " " + T("regler.dunkler"), sprache)
            XCTAssertEqual(BefundText.einstellung(1.3, .dunkel), T("wert.stufen", 1.3.oneDecimal) + " " + T("regler.heller"), sprache)
            XCTAssertEqual(BefundText.einstellung(12, .zuBlau), "12\u{00A0}% " + T("regler.waermer"), sprache)
            XCTAssertEqual(BefundText.einstellung(2.5, .horizont), T("wert.grad", 2.5.oneDecimal) + " " + T("streifen.links"), sprache)
            XCTAssertEqual(BefundText.einstellung(0, .horizont), T("streifen.original"), sprache)
            let enden = BefundText.enden(Korrektur.regler(.dunkel, vorschlag: 0), .dunkel)
            XCTAssertEqual([enden.links, enden.rechts], [T("regler.dunkler"), T("regler.heller")], sprache)
            let warm = BefundText.enden(Korrektur.regler(.zuWarm, vorschlag: -20), .zuWarm)
            XCTAssertEqual([warm.links, warm.rechts], [T("regler.waermer"), T("regler.kuehler")], sprache)
            let schatten = BefundText.enden(Korrektur.regler(.gesichtImSchatten, vorschlag: 1), .gesichtImSchatten)
            XCTAssertEqual(schatten.links, T("streifen.original"), sprache)
        }
    }

    // MARK: E2 Winkelskala

    func testWinkelSkalaHatNullInDerMitteUndLinksDrehtNachLinks() {
        let mass = Korrektur.regler(.horizont, vorschlag: 0)
        XCTAssertEqual(mass.bereich, -8...8)
        XCTAssertEqual(mass.null, 0.5, accuracy: 0.001)
        XCTAssertEqual(mass.wert(an: 0), 8)
        XCTAssertEqual(mass.wert(an: 1), -8)
        XCTAssertLessThan(mass.anteil(2.5), 0.5, "Plus dreht nach links")
        XCTAssertEqual(mass.wert(an: mass.anteil(0.2)), 0, "rastet beim Original ein")
        XCTAssertEqual(mass.wert(an: mass.anteil(0.4)), 0.4, accuracy: 0.001)
        // Mit Befund dieselbe Skala; große Winkel verlängern sie, statt abgeschnitten zu werden.
        XCTAssertEqual(Korrektur.regler(.horizont, vorschlag: -2.5).bereich, -8...8)
        XCTAssertEqual(Korrektur.regler(.horizont, vorschlag: -9).bereich, -20...20)
        XCTAssertEqual(Korrektur.regler(.horizont, vorschlag: -4.3).wert(an: Korrektur.regler(.horizont, vorschlag: -4.3).anteil(-4.3)), -4.3)
    }

    func testZeigerNimmtDieNaechsteFassung() {
        let werte = Korrektur.stufenWerte(.horizont, vorschlag: -2.5)
        XCTAssertEqual(ReglerMass.naechster(-2.4, werte), 2)
        XCTAssertEqual(ReglerMass.naechster(6, werte), 0)
        XCTAssertEqual(ReglerMass.naechster(-8, werte), 4)
    }

    /// Beim Drehen bleiben in keiner Ecke Löcher, und größer als nötig wird das Foto nicht.
    func testGedrehtesFotoFuelltSeinenRahmen() {
        for (w, h) in [(900, 1200), (1200, 900), (1000, 1000)] as [(CGFloat, CGFloat)] {
            XCTAssertEqual(FotoMass.drehFaktor(CGSize(width: w, height: h), grad: 0), 1)
            for grad in [-8.0, -2.5, 4, 20] {
                let s = FotoMass.drehFaktor(CGSize(width: w, height: h), grad: grad), a = CGFloat(grad * .pi / 180)
                var rand: CGFloat = 0
                for (x, y) in [(w / 2, h / 2), (w / 2, -h / 2)] {
                    let u = abs(x * cos(a) + y * sin(a)) / (w / 2 * s), v = abs(y * cos(a) - x * sin(a)) / (h / 2 * s)
                    rand = max(rand, u, v)
                }
                XCTAssertEqual(rand, 1, accuracy: 0.001, "\(w) × \(h), \(grad)")
            }
        }
    }

    /// Der Umschalter ragt auf dem kleinen iPhone nicht über das Foto.
    func testUmschalterUeberlapptDasFotoNicht() {
        let hoch = CGSize(width: 900, height: 1200)
        let klein = FotoMass.platz(hoch, breite: 375, ganz: 667, uhr: 20, art: .drehen, kopf: true)
        XCTAssertEqual(klein.oben, 76, "Umschalter endet bei 66")
        XCTAssertEqual(klein.flaeche.height, 264, accuracy: 0.5)
        XCTAssertEqual(FotoMass.platz(hoch, breite: 375, ganz: 667, uhr: 20, kopf: true).oben, 76, "auch bei den Streifen")
        XCTAssertTrue(FotoMass.platz(hoch, breite: 393, ganz: 852, uhr: 59, art: .drehen, kopf: true).randlos, "groß wie bisher")
    }

    // MARK: E1 Das Foto gibt nach, nie der Text

    func testStartsatzStehtGanzAufDemKleinenIPhone() {
        let foto = FotoMass.platz(CGSize(width: 3, height: 4), breite: 375, ganz: 667, uhr: 20, art: .start).unten
        XCTAssertTrue((330...360).contains(foto), "\(foto)")
        inAllenSprachen { sprache in
            let satz = hoehe(T("start.satz"), 28, .semibold, breite: 335)
            // Abstand 20 und 20, Fuß 8 + 54 + 44 + 8, Menüleiste 49.
            XCTAssertLessThanOrEqual(foto + 20 + satz + 20 + 114 + 49, 667, sprache)
        }
    }

    func testFrageStehtBeiGroessterSchriftGanzDa() {
        inAllenSprachen { sprache in
            for (art, seite) in [("horizont", FotoMass.Seitenart.gross), ("dunkel", .streifenGross), ("zuBlau", .streifenGross)] {
                for (w, h) in [(900, 1200), (1200, 900)] as [(CGFloat, CGFloat)] {
                    let foto = FotoMass.platz(CGSize(width: w, height: h), breite: 393, ganz: 852, uhr: 59, art: seite).unten
                    let frage = hoehe(T("frage.\(art)"), 44, .semibold, breite: 353)
                    // Namen der Streifen bis 50, Umschalter 10 + 88 (drei Punkte: 132), Fuß 8 + 70 + 8 + 34.
                    let darueber: CGFloat = art == "horizont" ? 18 + 98 + 8 : 50 + 98 + 16
                    XCTAssertLessThanOrEqual(foto + darueber + frage, 852 - 120, "\(sprache) \(art)")
                }
            }
        }
    }

    // MARK: E4 Prüfen und Sichern am eigenen Foto

    /// Abbrechen, während das Foto schon dasteht und gemessen wird: nichts gezählt, kein Befund.
    @MainActor
    func testAbbruchWaehrendDesMessens() async throws {
        let foto = try daten(kante: 1400), p = Pruefung()
        let laden = Task { @MainActor in await p.laden { foto } }
        while p.inArbeit == nil, !p.hatFoto { await Task.yield() }
        XCTAssertNotNil(p.inArbeit, "das eigene Foto ist beim Messen zu sehen")
        p.abbrechen()
        XCTAssertFalse(p.arbeitet)
        XCTAssertNil(p.inArbeit)
        let gezaehlt = await laden.value
        XCTAssertFalse(gezaehlt)
        XCTAssertFalse(p.hatFoto)
        XCTAssertTrue(p.befunde.isEmpty)
        XCTAssertFalse(p.ladefehler)
    }

    func testRasterDerSerie() {
        XCTAssertEqual([1, 5, 12, 17, 50].map(SerienFelder.spalten), [2, 3, 4, 5, 5])
        XCTAssertEqual((0..<4).map { SerienFelder.stand($0, fortschritt: 2) }, [.fertig, .dran, .wartet, .wartet])
    }

    /// Wartende Fotos stehen schon als kleines Bild im Raster, geprüfte mit ihrem Ergebnis; beim Sichern stehen die Fotos, die gesichert werden.
    @MainActor
    func testRasterZeigtDieGewaehltenFotos() async throws {
        let foto = try daten(kante: 300), serie = Serie(), tor = Tor(), klein = UIImage()
        var geholt = 0
        serie.holen = { _ in
            geholt += 1
            if geholt == 2 { await tor.warten() }
            return foto
        }
        serie.vorab = { _ in klein }
        let lauf = Task { @MainActor in await serie.verarbeiten((0..<4).map { PhotosPickerItem(itemIdentifier: "\($0)") }) }
        await warteBis("wartende Fotos da") { geholt == 2 && !serie.felder.contains { $0 == nil } }
        XCTAssertEqual(serie.felder.count, 4)
        XCTAssertFalse(serie.felder[0] === klein, "schon geprüft")
        XCTAssertTrue(serie.felder[3] === klein)
        tor.oeffnen()
        _ = await lauf.value
        XCTAssertFalse(serie.felder[3] === klein, "das Ergebnis ersetzt das kleine Bild")
        serie.bilder = Array(serie.bilder.prefix(2))
        for i in serie.bilder.indices { serie.bilder[i].korrektur = Korrektur(belichtung: 1) }
        serie.ablegen = { _ in .gesichert }
        await serie.sichern()
        XCTAssertEqual(serie.felder.count, 2)
    }

    // MARK: E5 Uhr auf hellem Foto

    /// Weiß vor dem Verlauf hat selbst auf reinem Weiß 4,5 : 1, so weit die Uhr reicht; ohne Verlauf nur, wo das Foto dunkel genug ist.
    func testUhrIstAufJedemFotoLesbar() {
        func kontrast(_ grau: Double) -> Double {
            1.05 / (Double(Raster.linear(Float(grau))) + 0.05)
        }
        for uhr in [20, 59] as [CGFloat] {
            for y in stride(from: CGFloat(0), through: uhr, by: 1) {
                XCTAssertGreaterThanOrEqual(kontrast(1 - UhrVerlauf.deckkraft(y, uhr: uhr)), 4.5, "\(y)")
            }
            XCTAssertEqual(UhrVerlauf.deckkraft(uhr + UhrVerlauf.auslauf, uhr: uhr), 0, accuracy: 0.001, "keine Kante")
        }
        XCTAssertGreaterThanOrEqual(kontrast(Double(FotoMass.obenMittelAb)), 4.5)
    }

    // MARK: E6 Bezahlseite und Archiv

    /// Kleines iPhone: Foto, Titel, Text, drei Preise, Knopf und Abo-Hinweis stehen zusammen auf einer Seite.
    @MainActor
    func testDreiPreiseOhneRollen() {
        let foto = VollSeite.fotoHoehe(ganz: 667, breite: 375)
        inAllenSprachen { sprache in
            let text = hoehe(T("voll.text"), 17, .regular, breite: 335)
            let tarife = Tarif.beispiele(AppRecipe.config.subscriptions)
            XCTAssertEqual(tarife.count, 3)
            let klein = tarife.map { hoehe($0.kleingedrucktes(), 13, .regular, breite: 335) }.max() ?? 0
            let oben: CGFloat = foto + 12 + 34 + 6 + text + 12 + 3 * 58 + 2
            let fuss: CGFloat = 8 + 54 + 10 + klein + 44
            XCTAssertLessThanOrEqual(oben + fuss, 667, sprache)
        }
        XCTAssertEqual(VollSeite.fotoHoehe(ganz: 852, breite: 393), 294.75, accuracy: 0.01, "groß wie bisher")
    }

    func testQuerformatStehtImArchivZweimalGanzDa() {
        let quer = CGSize(width: 1200, height: 900)
        XCTAssertTrue(FotoMass.passtZweimal(quer, breite: 393, ganz: 852))
        XCTAssertFalse(FotoMass.passtZweimal(quer, breite: 375, ganz: 667), "dort bleibt der Griff")
        XCTAssertFalse(FotoMass.passtZweimal(CGSize(width: 900, height: 1200), breite: 393, ganz: 852))
        let p = FotoMass.platz(quer, breite: 393, ganz: 852, uhr: 59, art: .stapel)
        XCTAssertTrue(p.randlos)
        XCTAssertEqual(p.flaeche.height, 2 * 393 * 0.75 + 2, accuracy: 0.01, "beide Fotos unbeschnitten")
    }

    func testArchivZeileNenntMassUndZeit() {
        let tag = Date.now, zeile = BefundText.archivZeile(Korrektur(drehungGrad: 4.3), tag)
        XCTAssertTrue(zeile.hasPrefix(T("wert.grad", 4.3.oneDecimal)), zeile)
        XCTAssertTrue(zeile.hasSuffix(tag.local(date: .long, time: .shortened)), zeile)
        XCTAssertFalse(zeile.contains("\n"))
        XCTAssertEqual(BefundText.archivZeile(nil, tag), tag.local(date: .long, time: .shortened))
    }

    // MARK: Gratis-Zahl

    /// Zählt eine Seite ein Foto, erfahren es alle anderen (das Profil zeigte sonst den Stand von vorher), auch am Montag.
    @MainActor
    func testGratisZahlWirdBeobachtet() throws {
        let name = "test.\(UUID().uuidString)", d = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { d.removePersistentDomain(forName: name) }
        let stand = GratisStand(WochenKontingent(defaults: d))
        final class Merker: @unchecked Sendable { var zahl = 0 }
        let gemeldet = Merker()
        func beobachte() -> Int { withObservationTracking { stand.uebrig } onChange: { gemeldet.zahl += 1 } }
        XCTAssertEqual(beobachte(), 5)
        stand.zaehle()
        XCTAssertEqual(gemeldet.zahl, 1, "die offene Seite zeichnet sich neu")
        XCTAssertEqual(beobachte(), 4)
        stand.auffrischen()
        XCTAssertEqual(gemeldet.zahl, 2)
        XCTAssertEqual(stand.rest(Date.now.addingTimeInterval(8 * 86_400)), 5, "neue Woche")
        // Auch wenn jemand anderes die Einstellungen ändert, wird nie ein gemerkter Wert gezeigt.
        WochenKontingent(defaults: d).zaehle()
        XCTAssertEqual(stand.uebrig, 3)
    }

    // MARK: P5 Weitermachen nach dem Ende der App

    @MainActor
    func testOffenesFotoUeberstehtDasEndeDerApp() async throws {
        let ablage = Ablage(ordner: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true))
        let foto = try daten(licht: -2), p = Pruefung(), k = Korrektur(drehungGrad: 2, belichtung: 1.5)
        await p.laden(istLive: true) { foto }
        p.uebernehmen(k)
        await p.richten()
        p.merken(in: ablage)

        let danach = Pruefung(), abgelegt = try XCTUnwrap(ablage.nehmen())
        await danach.weitermachen(abgelegt.daten, abgelegt.stand)
        XCTAssertEqual(danach.quelle, foto)
        XCTAssertEqual(danach.korrektur, k)
        XCTAssertNotNil(danach.gerichtet)
        XCTAssertTrue(danach.verluste.contains(.live))
        XCTAssertFalse(danach.gesichert)
        XCTAssertNil(ablage.nehmen(), "danach liegt nichts mehr herum")

        // Gesichert oder nur das Beispiel: Es gibt nichts zu verlieren.
        p.merken(in: ablage)
        p.gesichert = true
        p.merken(in: ablage)
        XCTAssertNil(ablage.nehmen())
        await danach.beispielLaden()
        danach.merken(in: ablage)
        XCTAssertNil(ablage.nehmen())
    }

    // MARK: P6 „Farbe mitrichten“ und sofort sichern

    @MainActor
    func testSichernWartetAufDieFarbe() async throws {
        let foto = try daten(kante: 300), serie = Serie()
        let klein = Bildwerk.beispiel("markt", licht: 0, kante: 60)
        let befunde = [Befund(art: .dunkel, wert: 1), Befund(art: .zuBlau, wert: 30)]
        serie.bilder = [SerienBild(item: PhotosPickerItem(itemIdentifier: "a"), vorschau: klein, vorher: UIImage(), nachher: UIImage(),
                                   befunde: befunde, korrektur: Korrektur(belichtung: 1))]
        serie.holen = { _ in foto }
        var kopie: Data?
        serie.ablegen = { kopie = $0.daten; return .gesichert }
        serie.mitFarbe = true
        let farbe = Task { @MainActor in await serie.farbeUmstellen() }
        let sichern = Task { @MainActor in await serie.sichern() }
        await farbe.value
        await sichern.value
        let soll = Korrektur(belichtung: 1, waerme: 30)
        XCTAssertEqual(serie.bilder.map(\.korrektur), [soll])
        XCTAssertFalse(serie.rechnetUm)
        let ist = try mittel(try XCTUnwrap(kopie)), original = try XCTUnwrap(Bildwerk.bild(aus: foto))
        let warm = mittel(Bildwerk.labor.anwenden(soll, auf: original)), ohne = mittel(Bildwerk.labor.anwenden(Korrektur(belichtung: 1), auf: original))
        XCTAssertGreaterThan(warm[0] - warm[2], ohne[0] - ohne[2] + 0.03)
        XCTAssertEqual(ist[0] - ist[2], warm[0] - warm[2], accuracy: 0.02, "gesichert ist, was zu sehen war")
    }

    /// Hin und gleich wieder zurück geschaltet: Es gilt der letzte Stand.
    @MainActor
    func testFarbeHinUndZurueck() async {
        let serie = Serie(), klein = Bildwerk.beispiel("markt", licht: 0, kante: 60)
        serie.bilder = [SerienBild(item: nil, vorschau: klein, vorher: UIImage(), nachher: UIImage(),
                                   befunde: [Befund(art: .zuBlau, wert: 20)], korrektur: Korrektur())]
        serie.mitFarbe = true
        let hin = Task { @MainActor in await serie.farbeUmstellen() }
        await Task.yield()
        serie.mitFarbe = false
        await serie.farbeUmstellen()
        await hin.value
        XCTAssertEqual(serie.bilder.map(\.korrektur), [Korrektur()])
    }
}
