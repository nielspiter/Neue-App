import XCTest
import CoreImage
import PhotosUI
import SwiftData
import SwiftUI
@testable import Lichtprobe

/// Mängel aus der Funktionsprüfung vom 27.12.2026 (N1 bis N3, K1 bis K9) und zwei Funktionen, die beim Umbau verloren gingen.
final class NachUmbauTests: XCTestCase {
    /// Ein Foto als Daten, wie es aus der Fotoauswahl kommt.
    private func daten(_ name: String = "markt", licht: Double = 0, kante: CGFloat = 1000) throws -> Data {
        try XCTUnwrap(Bildwerk.jpeg(Bildwerk.beispiel(name, licht: licht, kante: kante)))
    }

    @MainActor
    private func archiv() throws -> ModelContainer {
        let ort = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).store")
        return try ModelContainer(for: Abzug.self, configurations: ModelConfiguration(url: ort))
    }

    /// Lässt Laden so lange warten, bis der Test es freigibt (wie ein Foto, das noch in iCloud liegt).
    private final class Tor: @unchecked Sendable {
        private let strom: AsyncStream<Void>
        private let auf: AsyncStream<Void>.Continuation
        init() { (strom, auf) = AsyncStream<Void>.makeStream() }
        func oeffnen() { auf.finish() }
        func warten() async { for await _ in strom {} }
    }

    @MainActor
    private func warteBis(_ was: String, _ bedingung: () -> Bool) async {
        // Ein Foto zu messen dauert auf einem langsamen Prüfrechner mehrere Sekunden.
        let ende = Date.now.addingTimeInterval(180)
        while !bedingung(), Date.now < ende { try? await Task.sleep(for: .milliseconds(20)) }
        XCTAssertTrue(bedingung(), was)
    }

    // MARK: N1 Laden abbrechen

    @MainActor
    func testLadenAusICloudLaesstSichAbbrechen() async throws {
        let foto = try daten(), p = Pruefung(), tor = Tor()
        let laden = Task { @MainActor in await p.laden { await tor.warten(); return foto } }
        await warteBis("lädt") { p.arbeitet }
        p.abbrechen()
        XCTAssertFalse(p.arbeitet, "die Seite ist sofort wieder frei")
        tor.oeffnen()
        let gezaehlt = await laden.value
        XCTAssertFalse(gezaehlt, "kein Gratis-Foto verbraucht")
        XCTAssertFalse(p.hatFoto, "spät Eintreffendes wird verworfen")
        XCTAssertFalse(p.arbeitet)
        XCTAssertFalse(p.ladefehler, "abgebrochen ist kein Fehler")
    }

    /// Wer beim nächsten Foto abbricht, steht wieder vor dem vorigen.
    @MainActor
    func testAbbrechenBehaeltDasVorigeFoto() async throws {
        let foto = try daten(), p = Pruefung(), tor = Tor()
        await p.laden { foto }
        let zeit = try XCTUnwrap(p.zeit)
        let laden = Task { @MainActor in await p.laden { await tor.warten(); return foto } }
        await warteBis("lädt") { p.arbeitet }
        p.abbrechen()
        tor.oeffnen()
        _ = await laden.value
        XCTAssertTrue(p.hatFoto)
        XCTAssertEqual(p.zeit, zeit)
    }

    // MARK: N2 Horizont von Hand

    func testHorizontIstImmerEinstellbar() {
        let unscharf = Befund(art: .unscharf, wert: 2), kuehl = Befund(art: .zuBlau, wert: 20), schief = Befund(art: .horizont, wert: 3)
        let person = Befund(art: .gesichtImSchatten, wert: 1)
        XCTAssertEqual(BefundRegeln.einstellbar([]), [.dunkel, .horizont, .kontrast, .saettigung, .zuBlau], "ohne Befund fünf Punkte")
        XCTAssertEqual(BefundRegeln.einstellbar([unscharf]), [.dunkel, .horizont, .kontrast, .saettigung, .zuBlau])
        XCTAssertEqual(BefundRegeln.einstellbar([kuehl]), [.dunkel, .horizont, .kontrast, .saettigung, .zuBlau])
        XCTAssertEqual(BefundRegeln.einstellbar([Befund(art: .hell, wert: 1)]), [.hell, .horizont, .kontrast, .saettigung, .zuBlau])
        XCTAssertEqual(BefundRegeln.einstellbar([schief, person]), [.gesichtImSchatten, .horizont, .kontrast, .saettigung, .zuBlau], "nichts doppelt")
        XCTAssertEqual(BefundRegeln.einstellbar([Befund(art: .zuWarm, wert: 20)]).last, .zuWarm, "Wärme steht nur einmal da")
        XCTAssertEqual(BefundRegeln.zuerst([]), .dunkel)
        XCTAssertEqual(BefundRegeln.zuerst([kuehl]), .zuBlau, "beginnt mit dem, was gefunden wurde")
        XCTAssertEqual(BefundRegeln.zuerst([schief, unscharf]), .horizont)
    }

    /// Ohne Befund: Original in der Mitte, links dreht nach links, rechts nach rechts, und die Richtung steht dabei.
    func testDrehenOhneBefundGehtInBeideRichtungen() {
        let grad = Korrektur.stufenWerte(.horizont, vorschlag: 0)
        XCTAssertEqual(grad, [4, 2, 0, -2, -4])
        let worte = (0..<5).map { BefundText.streifen($0, art: .horizont, vorschlag: 0) }
        XCTAssertEqual(worte[2], T("streifen.original"))
        XCTAssertTrue(worte[1].hasSuffix(T("streifen.links")), worte[1])
        XCTAssertTrue(worte[3].hasSuffix(T("streifen.rechts")), worte[3])
        XCTAssertNotEqual(T("streifen.links"), T("streifen.rechts"))
        XCTAssertEqual(Set(worte).count, 5)
        XCTAssertEqual(BefundText.streifen(2, art: .horizont, vorschlag: -3), T("wert.grad", 3.0.oneDecimal), "mit Befund wie bisher")
    }

    /// Der von Hand gewählte Winkel kommt in der gesicherten Datei an, in beide Richtungen; das Original bleibt Byte für Byte gleich.
    @MainActor
    func testVonHandGedrehtKommtInDerDateiAn() async throws {
        let foto = try daten("meer", kante: 1200), p = Pruefung()
        await p.laden { foto }
        let vorher = try XCTUnwrap(Bildwerk.labor.messen(try XCTUnwrap(p.original)).horizont).grad
        for grad in [-3.0, 3.0] {
            p.uebernehmen(Korrektur().mit(.horizont, grad))
            await p.richten()
            let ergebnis = await p.datei()
            let datei = try XCTUnwrap(ergebnis)
            let nachher = try XCTUnwrap(Bildwerk.labor.messen(try XCTUnwrap(Bildwerk.bild(aus: datei.daten))).horizont, "\(grad)")
            XCTAssertEqual(nachher.grad, vorher + grad, accuracy: 0.4)
            XCTAssertNotEqual(datei.daten, foto)
        }
        XCTAssertEqual(p.quelle, foto)
    }

    // MARK: N3 Datenschutz-Datei

    func testDatenschutzDateiNenntDateiZeiten() throws {
        let ort = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let liste = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: ort), format: nil) as? [String: Any])
        let zugriffe = try XCTUnwrap(liste["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        func gruende(_ art: String) -> [String]? {
            zugriffe.first { $0["NSPrivacyAccessedAPIType"] as? String == art }?["NSPrivacyAccessedAPITypeReasons"] as? [String]
        }
        XCTAssertEqual(gruende("NSPrivacyAccessedAPICategoryFileTimestamp"), ["C617.1"])
        XCTAssertEqual(gruende("NSPrivacyAccessedAPICategoryUserDefaults"), ["CA92.1", "1C8F.1"])
    }

    // MARK: Feiner einstellen in die Gegenrichtung

    /// Auch ein falscher Vorschlag lässt sich umkehren, und jeder Streifen liegt auf dem Weg des Schiebers.
    func testSchieberGehtAuchGegenDenVorschlag() {
        let faelle: [(BefundArt, Double)] = [(.dunkel, 1.5), (.hell, -2), (.horizont, -2.5), (.horizont, 0), (.zuBlau, 20), (.zuWarm, -20), (.dunkel, 0)]
        for (art, v) in faelle {
            let weg = Korrektur.reichweite(art, vorschlag: v)
            XCTAssertLessThan(weg.lowerBound, 0, "\(art) \(v)")
            XCTAssertGreaterThan(weg.upperBound, 0, "\(art) \(v)")
            for wert in Korrektur.stufenWerte(art, vorschlag: v) {
                XCTAssertTrue(weg.contains(wert), "\(art) \(v): \(wert)")
            }
        }
        XCTAssertEqual(Korrektur.reichweite(.gesichtImSchatten, vorschlag: 1), 0...2, "Schatten lassen sich nur aufhellen")
        XCTAssertTrue(Korrektur.reichweite(.horizont, vorschlag: 9).contains(18), "auch das Doppelte eines großen Winkels")
    }

    // MARK: Serie (K1 bis K5)

    private func serienBild(_ befunde: [Befund], _ k: Korrektur = Korrektur(), nr: String? = nil) -> SerienBild {
        let klein = Bildwerk.beispiel("markt", licht: 0, kante: 60), leer = UIImage()
        return SerienBild(item: nr.map { PhotosPickerItem(itemIdentifier: $0) }, vorschau: klein, vorher: leer, nachher: leer, befunde: befunde, korrektur: k)
    }

    @MainActor
    func testOhneAenderungEntstehtKeineZweiteKopie() {
        var unscharf = serienBild([Befund(art: .unscharf, wert: 2)]), original = serienBild([Befund(art: .dunkel, wert: 1)], Korrektur(belichtung: 1))
        var gut = serienBild([])
        unscharf.entscheidung = .sichern
        original.neueKorrektur(Korrektur()) // im Streifen „Original“ übernommen
        original.selbstGewaehlt = true
        original.entscheidung = .sichern
        gut.entscheidung = .sichern
        let serie = Serie()
        serie.bilder = [unscharf, original, gut]
        XCTAssertEqual(serie.bilder.map(\.lage), [.belassen, .belassen, .gut])
        XCTAssertTrue(serie.zuSichern.isEmpty)
        XCTAssertEqual(Serie.gruppen(serie.bilder).map(\.zahl).reduce(0, +), 3, "kein Foto fällt aus der Übersicht")
        for form in ["eins", "wenige", "viele"] { XCTAssertNotEqual(T("serie.g.belassen.\(form)"), "serie.g.belassen.\(form)") }
        XCTAssertNotEqual(T("serie.lage.belassen"), "serie.lage.belassen")
    }

    @MainActor
    func testFarbeMitrichtenLaesstGesichertesInRuhe() async {
        let befunde = [Befund(art: .dunkel, wert: 1), Befund(art: .zuBlau, wert: 20)]
        var fertig = serienBild(befunde, Korrektur(belichtung: 1))
        fertig.gesichert = true
        let serie = Serie()
        serie.bilder = [fertig, serienBild(befunde, Korrektur(belichtung: 1))]
        serie.mitFarbe = true
        await serie.farbeUmstellen()
        XCTAssertEqual(serie.bilder.map(\.lage), [.gesichert, .gerichtet], "sonst läge das erste Foto bald doppelt in Fotos")
        XCTAssertEqual(serie.bilder.map(\.korrektur.waerme), [0, 20])
    }

    @MainActor
    func testKopfzeileSagtSichernOderPruefen() async throws {
        let foto = try daten(kante: 300), serie = Serie()
        var zeilen: [String] = []
        serie.holen = { [unowned serie] _ in zeilen.append(serie.arbeitsZeile); return foto }
        serie.ablegen = { [unowned serie] _ in zeilen.append(serie.arbeitsZeile); return .gesichert }
        await serie.verarbeiten([PhotosPickerItem(itemIdentifier: "a")])
        serie.bilder = [serienBild([], Korrektur(belichtung: 1), nr: "a")]
        await serie.sichern()
        XCTAssertEqual(zeilen, [T("serie.arbeitet", 1, 1), T("serie.sichert", 1, 1), T("serie.sichert", 1, 1)])
        XCTAssertNotEqual(T("serie.arbeitet", 1, 1), T("serie.sichert", 1, 1))
        XCTAssertFalse(serie.sichert)
        XCTAssertFalse(serie.arbeitet)
    }

    @MainActor
    func testPruefenEinerSerieLaesstSichAbbrechen() async throws {
        let foto = try daten(kante: 300), serie = Serie(), tor = Tor()
        var geholt = 0
        serie.holen = { _ in
            geholt += 1
            if geholt == 3 { await tor.warten() }
            return foto
        }
        let lauf = Task { @MainActor in await serie.verarbeiten((0..<5).map { PhotosPickerItem(itemIdentifier: "\($0)") }) }
        await warteBis("beim dritten Foto") { geholt == 3 }
        serie.abbrechen()
        XCTAssertFalse(serie.arbeitet)
        XCTAssertEqual(serie.bilder.count, 2, "Geprüftes bleibt")
        XCTAssertEqual(serie.meldung, T("serie.abgebrochen", 2, 5))
        tor.oeffnen()
        let ganz = await lauf.value
        XCTAssertFalse(ganz)
        XCTAssertEqual(serie.bilder.count, 2)
        XCTAssertEqual(geholt, 3, "danach wird nichts mehr geladen")
    }

    /// Abbruch, während die zweite Kopie geschrieben wird: Sie zählt noch, der Rest bleibt offen, und nichts wird doppelt gesichert.
    @MainActor
    func testSichernEinerSerieLaesstSichAbbrechen() async throws {
        let foto = try daten(kante: 300), serie = Serie()
        var kopien = 0
        serie.holen = { _ in foto }
        serie.ablegen = { [unowned serie] _ in
            kopien += 1
            if kopien == 2 { serie.abbrechen() }
            return .gesichert
        }
        serie.bilder = (0..<4).map { serienBild([], Korrektur(belichtung: 1), nr: "\($0)") }
        await serie.sichern()
        XCTAssertEqual(kopien, 2)
        XCTAssertFalse(serie.arbeitet)
        XCTAssertEqual(serie.bilder.map(\.gesichert), [true, true, false, false])
        XCTAssertEqual(serie.meldung, T("serie.sichern.abgebrochen", 2))
        await serie.sichern()
        XCTAssertEqual(kopien, 4, "nur die zwei offenen")
        XCTAssertTrue(serie.zuSichern.isEmpty)
    }

    @MainActor
    func testNeueSerieFragtNurBeiUngesichertem() {
        let serie = Serie()
        XCTAssertFalse(serie.neueSerieFragt)
        serie.bilder = [serienBild([]), serienBild([], Korrektur(belichtung: 1))]
        XCTAssertTrue(serie.neueSerieFragt)
        serie.bilder[1].gesichert = true
        XCTAssertFalse(serie.neueSerieFragt)
    }

    /// Das leere Archiv verspricht nicht mehr „jedes Foto“: Serien kommen nicht hinein, und das steht in jeder Sprache da.
    func testLeeresArchivNenntDieAusnahme() {
        let vorher = UserDefaults.standard.string(forKey: AppSprache.key)
        defer { UserDefaults.standard.set(vorher, forKey: AppSprache.key) }
        for sprache in AppSprache.supported {
            UserDefaults.standard.set(sprache, forKey: AppSprache.key)
            let text = T("archiv.leer.text").folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
            XCTAssertTrue(text.contains("seri") || text.contains("reeks"), "\(sprache): \(text)")
        }
    }

    // MARK: Befund und Archiv (K6 bis K9)

    /// Stufe 4 angetippt, dann die Farbzeile geöffnet: Die Helligkeit bleibt bei Stufe 4.
    func testAngetippteStufeBleibtBeimOeffnenDerFarbe() {
        let befunde = [Befund(art: .dunkel, wert: 2), Befund(art: .zuBlau, wert: 20)]
        XCTAssertEqual(Korrektur.gewaehlt(befunde, stufe: 2), Korrektur(belichtung: 2), "Vorschlag, Farbe nie ungefragt")
        let k = Korrektur.gewaehlt(befunde, stufe: 3)
        XCTAssertEqual(k, Korrektur(belichtung: 3))
        XCTAssertEqual(k.mit(.zuBlau, 20), Korrektur(belichtung: 3, waerme: 20))
        let zwei = [Befund(art: .dunkel, wert: 2), Befund(art: .horizont, wert: 3)]
        XCTAssertEqual(Korrektur.gewaehlt(zwei, stufe: 4), Korrektur(drehungGrad: -3, belichtung: 2), "bei zwei Sachen gibt es keine Stufen")
    }

    @MainActor
    func testArchivErstNachDemSichernOderTeilen() async throws {
        let lager = try archiv(), context = lager.mainContext
        func zahl() throws -> Int { try context.fetchCount(FetchDescriptor<Abzug>()) }
        let foto = try daten(licht: -2), p = Pruefung()
        await p.laden { foto }
        await p.richten()
        p.zumBefund()
        XCTAssertNil(p.eintrag, "nur gerichtet: nichts im Archiv")
        XCTAssertEqual(try zahl(), 0)

        let erster = await p.archivEintrag()
        p.eintragen(erster, zeit: p.zeit, in: context)
        XCTAssertEqual(try zahl(), 1)
        // Nachgestellt und wieder gesichert: ersetzt, nicht verdoppelt.
        p.uebernehmen(Korrektur(belichtung: 1))
        let zweiter = await p.archivEintrag()
        p.eintragen(zweiter, zeit: p.zeit, in: context)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Abzug>()).map(\.korrektur), [Korrektur(belichtung: 1)])
        // Kommt der Eintrag erst an, wenn schon ein anderes Foto offen ist, bleibt der andere stehen.
        let alt = p.zeit, spaet = await p.archivEintrag()
        await p.laden { foto }
        p.eintragen(spaet, zeit: alt, in: context)
        XCTAssertEqual(try zahl(), 2)
        XCTAssertNil(p.eintrag)
    }

    @MainActor
    func testUnveraendertesUndBeispielKommenNichtInsArchiv() async throws {
        let foto = try daten(licht: -2), p = Pruefung()
        await p.laden { foto }
        p.uebernehmen(Korrektur())
        let unveraendert = await p.archivEintrag()
        XCTAssertNil(unveraendert)
        await p.beispielLaden()
        let beispiel = await p.archivEintrag()
        XCTAssertNil(beispiel)
    }

    /// Dieselbe Einstellung noch einmal übernommen: Das Foto bleibt „gesichert“, sonst entstünde eine gleiche zweite Kopie.
    @MainActor
    func testGleicheEinstellungBleibtGesichert() {
        let p = Pruefung()
        p.korrektur = Korrektur(belichtung: 1)
        p.gesichert = true
        p.uebernehmen(Korrektur(belichtung: 1))
        XCTAssertTrue(p.gesichert)
        p.uebernehmen(Korrektur(belichtung: 2))
        XCTAssertFalse(p.gesichert)
    }

    func testTeilenHatEineEigeneFehlermeldung() {
        XCTAssertNotEqual(T("teilen.fehler"), "teilen.fehler")
        XCTAssertNotEqual(T("teilen.fehler"), T("ergebnis.fehler"))
    }

    func testAboVerwaltenNurWennEsEinAboGibt() {
        XCTAssertFalse(AppRecipe.zeigtAboVerwalten(einmalkauf: true, aboLaeuft: false), "führt sonst ins Leere")
        XCTAssertTrue(AppRecipe.zeigtAboVerwalten(einmalkauf: true, aboLaeuft: true), "gekauft, aber das Abo läuft noch und kostet")
        XCTAssertTrue(AppRecipe.zeigtAboVerwalten(einmalkauf: false, aboLaeuft: false))
    }

    // MARK: Uhrzeit im Archiv

    func testArchivZeigtTagUndUhrzeit() {
        let morgens = Calendar.current.date(bySettingHour: 8, minute: 5, second: 0, of: .now)!
        let abends = Calendar.current.date(bySettingHour: 20, minute: 45, second: 0, of: .now)!
        let zeile = BefundText.tagUndUhrzeit(morgens)
        XCTAssertTrue(zeile.hasPrefix(T("tag.heute")), zeile)
        XCTAssertTrue(zeile.contains("05"), zeile)
        XCTAssertNotEqual(zeile, BefundText.tagUndUhrzeit(abends), "zwei Fotos vom selben Tag sind zu unterscheiden")
    }
}
