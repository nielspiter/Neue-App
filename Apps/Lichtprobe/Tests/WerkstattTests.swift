import XCTest
import CoreImage
import SwiftUI
import SwiftData
@testable import Lichtprobe

final class WerkstattTests: XCTestCase {
    private func frischeDefaults() -> UserDefaults {
        let name = "lichtprobe.test.\(UUID().uuidString)"
        return UserDefaults(suiteName: name)!
    }

    private func datum(_ tag: Int) -> Date {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return c.date(from: DateComponents(year: 2026, month: 12, day: tag, hour: 12))!
    }

    func testFuenfGratisProWoche() {
        let k = WochenKontingent(defaults: frischeDefaults())
        let montag = datum(14)
        XCTAssertEqual(k.uebrig(montag), 5)
        for _ in 0..<5 { k.zaehle(montag) }
        XCTAssertEqual(k.uebrig(montag), 0)
        XCTAssertEqual(k.uebrig(datum(18)), 0, "gleiche Woche")
    }

    func testNeueWocheBeginntBeiNull() {
        let k = WochenKontingent(defaults: frischeDefaults())
        for _ in 0..<5 { k.zaehle(datum(14)) }
        XCTAssertEqual(k.uebrig(datum(21)), 5)
        k.zaehle(datum(21))
        XCTAssertEqual(k.uebrig(datum(21)), 4)
    }

    /// Wer einen Eintrag noch zeigt, während das Archiv geleert wird, muss ihn als gelöscht erkennen.
    @MainActor
    func testArchivLeerenLaesstKeinenEintragZurueck() throws {
        let ort = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).store")
        let lager = try ModelContainer(for: Abzug.self, configurations: ModelConfiguration(url: ort))
        let context = lager.mainContext
        let foto = Data(repeating: 7, count: 400_000) // groß genug, dass es ausgelagert wird
        for _ in 0..<2 { context.insert(Abzug(vorher: foto, nachher: foto, punkte: ["dunkel"])) }
        try context.save()
        let gehalten = try XCTUnwrap(context.fetch(FetchDescriptor<Abzug>()).first)
        Abzug.alleLoeschen(in: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Abzug>()), 0)
        XCTAssertTrue(gehalten.isDeleted || gehalten.modelContext == nil)
    }

    /// Zweimal „Löschen“ auf denselben Eintrag: Das zweite Mal liest ihn nicht mehr.
    @MainActor
    func testZweitesLoeschenLiestDenGeloeschtenEintragNicht() throws {
        let lager = try ModelContainer(for: Abzug.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = lager.mainContext
        let abzug = Abzug(vorher: Data([1]), nachher: Data([2]), punkte: ["dunkel"])
        context.insert(abzug)
        XCTAssertTrue(context.sichern())
        XCTAssertEqual(AbzugKopie.vorDemLoeschen(abzug)?.nachher, Data([2]))
        context.delete(abzug)
        XCTAssertTrue(context.sichern())
        XCTAssertNil(AbzugKopie.vorDemLoeschen(abzug))
    }

    @MainActor
    func testGescheitertesLoeschenLaesstDasArchivStehen() throws {
        struct Voll: Error {}
        let lager = try ModelContainer(for: Abzug.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = lager.mainContext
        context.insert(Abzug(vorher: Data([1]), nachher: Data([2]), punkte: ["dunkel"]))
        XCTAssertTrue(context.sichern())
        XCTAssertFalse(Abzug.alleLoeschen(in: context, durch: { _ in throw Voll() }))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Abzug>()), 1)
        XCTAssertTrue(Abzug.alleLoeschen(in: context))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Abzug>()), 0)
    }

    func testStufenText() {
        XCTAssertEqual(0.5.stufe, "½")
        XCTAssertEqual(1.0.stufe, "1")
        XCTAssertEqual(1.5.stufe, "1½")
        XCTAssertEqual(2.0.stufe, "2")
        XCTAssertEqual(0.75.stufe, "¾")
        XCTAssertEqual(2.25.stufe, "2¼")
        XCTAssertEqual(0.0.stufe, "0")
    }

    func testProbestreifenHatFuenfStufenBisZumDoppelten() {
        let befunde = [Befund(art: .dunkel, wert: 1.5)]
        let k = Korrektur.vorschlag(fuer: befunde)
        let stufen = Korrektur.probestreifen(.dunkel, vorschlag: k.belichtung)
        XCTAssertEqual(stufen.map(\.belichtung), [0, 0.75, 1.5, 2.25, 3])
    }

    /// Die Beispielfotos zeigen wirklich, wofür sie auf den Bildschirmfotos stehen: gemessen, nicht vorgegeben.
    func testBeispielfotosHabenIhrenBefund() {
        func arten(_ name: String) -> [BefundArt] { BefundRegeln.befunde(aus: Bildwerk.labor.messen(Bildwerk.beispiel(name))).map(\.art) }
        XCTAssertEqual(Set(arten(AppRecipe.beispielFoto)), [.horizont, .dunkel], "Start und „Mit Beispielfoto ausprobieren“")
        XCTAssertEqual(arten("regenbogen").filter { !$0.istFarbe }, [.hell])
        XCTAssertEqual(arten("brandung"), [.horizont])
        XCTAssertEqual(arten("strand"), [.horizont])
        XCTAssertEqual(arten("hell"), [.hell])
        XCTAssertEqual(arten("kuehl"), [.zuBlau])
        for name in ["see", "schildkroete", "blueten"] { XCTAssertEqual(arten(name), [], "\(name): nichts zu richten") }
        for name in ["katze-verwackelt", "fruehstueck-verwackelt"] { XCTAssertEqual(arten(name), [.unscharf], name) }
    }

    func testErgebnisZeileSagtNurWasPassiertIst() {
        let dunkel = Befund(art: .dunkel, wert: 1), schief = Befund(art: .horizont, wert: 2.4)
        XCTAssertTrue(BefundText.gerichtet(dunkel, Korrektur(belichtung: 1)))
        XCTAssertFalse(BefundText.gerichtet(dunkel, Korrektur(belichtung: 0)))
        XCTAssertEqual(BefundText.ergebnisSatz([dunkel], korrektur: Korrektur()), T("jetzt.original"))
        XCTAssertEqual(BefundText.ergebnisSatz([schief, dunkel], korrektur: Korrektur(drehungGrad: -2.4, belichtung: 1)), T("jetzt.dunkel.horizont"))
        XCTAssertEqual(BefundText.ergebnisSatz([schief, dunkel], korrektur: Korrektur(belichtung: 1)), T("jetzt.dunkel"), "nichts über den Horizont behaupten")
        XCTAssertEqual(BefundText.ergebnisSatz([], korrektur: Korrektur(belichtung: 1)), T("jetzt.anders"))
        XCTAssertTrue(BefundText.gerichtet(schief, Korrektur(drehungGrad: -2.4)))
        XCTAssertFalse(BefundText.gerichtet(schief, Korrektur(drehungGrad: 1)), "noch schiefer gedreht ist nicht „gerade gerichtet“")
    }

    // MARK: Sprache und Bezahlseite

    /// Nach einem Sprachwechsel kommen auch die Texte des Kerns (Bezahlseite) in der neuen Sprache.
    func testKernTexteFolgenDerGewaehltenSprache() {
        let vorher = UserDefaults.standard.string(forKey: AppSprache.key)
        defer { UserDefaults.standard.set(vorher, forKey: AppSprache.key) }
        var gesehen = Set<String>()
        for sprache in AppSprache.supported {
            UserDefaults.standard.set(sprache, forKey: AppSprache.key)
            let texte = AppRecipe.config.texts
            XCTAssertGreaterThan(texte.count, 100, "\(sprache): Übersetzung des Kerns gefunden")
            for key in ["paywall.cta.start", "paywall.fine.plain", "plan.yearly", "plan.lifetime", "paywall.unavailable"] {
                XCTAssertFalse((texte[key] ?? "").isEmpty, "\(sprache) \(key)")
            }
            gesehen.insert(texte["paywall.fine.plain"] ?? "")
            XCTAssertEqual(AppRecipe.paywall.headline, T("paywall.headline"))
        }
        XCTAssertEqual(gesehen.count, AppSprache.supported.count, "jede Sprache hat ihren eigenen Text")
    }

    /// Der Kern sagte „Auswertungen gehören zu Premium“. Hier sind fünf je Woche gratis.
    func testPreisHinweisNenntGratisBefunde() {
        XCTAssertEqual(AppRecipe.config.texts["onboarding.price.nofree"], T("kern.preis"))
        XCTAssertTrue(T("kern.preis").contains("5"))
    }

    func testBeispielpreiseSindStimmig() {
        let abo = AppRecipe.config.subscriptions
        XCTAssertLessThan(abo.sampleYearlyPrice, AppRecipe.beispielFuerImmer, "ein Jahr kostet weniger als für immer")
        XCTAssertLessThan(abo.sampleMonthlyPrice, abo.sampleYearlyPrice)
        XCTAssertLessThan(abo.sampleYearlyPrice / 12, abo.sampleMonthlyPrice)
    }

    /// Drei gleiche Zeilen, der Knopf nennt die Wahl.
    func testDreiTarifeUndIhrKnopf() {
        let tarife = Tarif.beispiele(AppRecipe.config.subscriptions)
        XCTAssertEqual(tarife.map(\.art), [.monat, .jahr, .immer])
        XCTAssertEqual(tarife.map(\.knopf), [T("voll.knopf.monat"), T("voll.knopf.jahr"), T("voll.knopf.immer")])
        XCTAssertEqual(Set(tarife.map(\.zusatz)).count, 3)
        XCTAssertEqual(Tarif(art: .jahr, preis: "1 €", testTage: 7).knopf, TZahl("voll.knopf.test", 7))
    }

    func testKleingedrucktesNenntBetragUndTag() {
        let jahr = Tarif(art: .jahr, preis: "24,99 €"), immer = Tarif(art: .immer, preis: "49,99 €")
        XCTAssertEqual(jahr.kleingedrucktes(), T("voll.fein.abo", jahr.zeile))
        XCTAssertTrue(immer.kleingedrucktes().contains("49,99 €"))
        let mitTest = Tarif(art: .jahr, preis: "24,99 €", testTage: 7).kleingedrucktes(heute: datum(1))
        XCTAssertTrue(mitTest.contains(datum(8).local(date: .long, time: .omitted)), mitTest)
    }

    func testWiederherstellenOhneVerbindungBehauptetNichts() {
        XCTAssertEqual(AppRecipe.wiederhergestellt(.unreachable), T("profil.offline"))
        XCTAssertEqual(AppRecipe.wiederhergestellt(.notFound), T("profil.nichtsGefunden"))
        XCTAssertNil(AppRecipe.wiederhergestellt(.cancelled))
    }

    // MARK: Serie

    /// Jedes Foto, das einen Blick braucht, nennt seinen Grund.
    func testSerieNenntDenGrund() {
        func grund(_ b: [Befund]) -> SerienBild.Grund? {
            SerienBild(item: nil, vorschau: CIImage(color: .gray), vorher: UIImage(), nachher: UIImage(), befunde: b, korrektur: Korrektur()).grund
        }
        XCTAssertEqual(grund([Befund(art: .unscharf, wert: 2)]), .unscharf)
        XCTAssertEqual(grund([Befund(art: .horizont, wert: -4.3)]), .schief)
        XCTAssertEqual(grund([Befund(art: .hell, wert: 2, ausgebrannt: true)]), .ausgebrannt)
        XCTAssertNil(grund([Befund(art: .hell, wert: 2)]))
        for g in ["unscharf", "schief", "ausgebrannt"] {
            XCTAssertNotEqual(T("serie.kurz.\(g)"), "serie.kurz.\(g)")
            XCTAssertNotEqual(T("serie.grund.\(g)"), "serie.grund.\(g)")
        }
    }

    @MainActor
    func testSerienZahlenErgebenAlleFotos() {
        let bild = Bildwerk.verkleinert(Bildwerk.beispiel(), kante: 40), ui = UIImage()
        func foto(_ befunde: [Befund], _ k: Korrektur = Korrektur(), _ e: SerienBild.Entscheidung = .offen, gesichert: Bool = false) -> SerienBild {
            SerienBild(item: nil, vorschau: bild, vorher: ui, nachher: ui, befunde: befunde, korrektur: k, entscheidung: e, gesichert: gesichert)
        }
        let unscharf = [Befund(art: .unscharf, wert: 2)], dunkel = [Befund(art: .dunkel, wert: 1)]
        let serie = Serie()
        serie.bilder = [foto([]), foto([]), foto(unscharf), foto(dunkel, Korrektur(belichtung: 1)), foto(unscharf, Korrektur(), .weglassen),
                        foto(dunkel, Korrektur(belichtung: 1), .offen, gesichert: true)]
        let gruppen = Serie.gruppen(serie.bilder)
        XCTAssertEqual(gruppen.map(\.zahl).reduce(0, +), serie.bilder.count)
        XCTAssertEqual(gruppen.first { $0.lage == .gut }?.zahl, 2)
        XCTAssertTrue(serie.kopfZeile.contains(TZahl("serie.fotos", 6)), serie.kopfZeile)
        XCTAssertTrue(serie.kopfZeile.hasPrefix(T("tag.heute")), serie.kopfZeile)
    }

    /// Die Serie auf den Bildschirmfotos ist gemessen: 3 brauchen einen Blick, 5 sind gerichtet, 4 waren schon gut.
    @MainActor
    func testBeispielSerieGehtAuf() async {
        let serie = Serie()
        await serie.beispiele()
        let zahlen = Dictionary(uniqueKeysWithValues: Serie.gruppen(serie.bilder).map { ($0.lage, $0.zahl) })
        XCTAssertEqual(zahlen, [.ansehen: 3, .gerichtet: 5, .gut: 4], "\(serie.bilder.map(\.arten))")
    }

    // MARK: Archiv, Tage, Mehrzahl, Maße

    func testArchivMerktDieKorrektur() {
        let k = Korrektur(drehungGrad: -2.4, belichtung: 2)
        let eintrag = Abzug(vorher: Data(), nachher: Data(), punkte: ["horizont", "dunkel"], korrektur: k)
        XCTAssertEqual(eintrag.korrektur, k)
        XCTAssertEqual(eintrag.arten, [.horizont, .dunkel])
        XCTAssertNil(Abzug(vorher: Data(), nachher: Data(), punkte: []).korrektur, "alte Einträge haben keine")
    }

    func testTage() {
        func tag(_ n: Int) -> String { BefundText.tag(datum(n), heute: datum(24)) }
        XCTAssertEqual(tag(24), T("tag.heute"))
        XCTAssertEqual(tag(23), T("tag.gestern"))
        XCTAssertEqual(tag(21).lowercased(), datum(21).local(.dateTime.weekday(.wide)).lowercased())
        XCTAssertTrue(tag(2).contains("2"), tag(2))
    }

    func testMehrzahl() {
        XCTAssertEqual([0, 1, 2, 5].map { Mehrzahl.form($0, "de") }, ["viele", "eins", "viele", "viele"])
        XCTAssertEqual([0, 1, 2].map { Mehrzahl.form($0, "fr") }, ["eins", "eins", "viele"])
        XCTAssertEqual([1, 2, 4, 5, 12, 22, 25].map { Mehrzahl.form($0, "pl") }, ["eins", "wenige", "wenige", "viele", "viele", "wenige", "viele"])
        for form in ["eins", "wenige", "viele"] { XCTAssertNotEqual(T("start.rest.\(form)"), "start.rest.\(form)") }
    }

    /// Fünf Felder, eines je Fassung; das Gesicht steht im Feld, und das Foto füllt es ganz.
    func testStufenUnterDemBefund() {
        XCTAssertEqual([0, 69, 71, 200, 352, 400].map { StufenReihe.feld($0, 353) }, [0, 0, 1, 2, 4, 4])
        let feld = CGSize(width: 70, height: 84), gesicht = CGRect(x: 0.2, y: 0.5, width: 0.4, height: 0.3)
        for g in [nil, gesicht, CGRect(x: 0.9, y: 0.9, width: 0.1, height: 0.1)] {
            let r = StufenReihe.ausschnitt(CGSize(width: 900, height: 1200), gesicht: g, feld: feld)
            XCTAssertLessThanOrEqual(r.minX, 0.01)
            XCTAssertLessThanOrEqual(r.minY, 0.01)
            XCTAssertGreaterThanOrEqual(r.maxX, feld.width - 0.01)
            XCTAssertGreaterThanOrEqual(r.maxY, feld.height - 0.01)
            XCTAssertEqual(r.width / r.height, 0.75, accuracy: 0.001)
        }
    }

    /// „Alles gut“ steht nie über einem Punkt, der offen blieb.
    func testTitelOhneBefund() {
        var m = Messung(licht: .ausgewogen, farbe: .neutral, horizont: Horizont(grad: 0, lage: 0.4, abschnitte: Array(repeating: true, count: 16)), kantenbreite: 0.2)
        XCTAssertEqual(BefundText.satzOhneBefund(m), T("satz.gut"))
        m.horizont = nil
        XCTAssertEqual(BefundText.satzOhneBefund(m), T("satz.gut.offen"))
        XCTAssertNotEqual(T("satz.gut.offen"), "satz.gut.offen")
        XCTAssertNotEqual(T("satz.gut.offen"), T("satz.gut"))
    }

    /// Kleine Paare im Archiv behalten die Form ihres Fotos.
    func testKleinesPaarBehaeltSeineForm() {
        for (w, h) in [(900, 1200), (1200, 900), (1200, 800), (900, 1600)] as [(CGFloat, CGFloat)] {
            let g = ArchivZeile.klein(CGSize(width: w, height: h))
            XCTAssertEqual(g.width / g.height, w / h, accuracy: 0.001)
            XCTAssertLessThanOrEqual(g.width, ArchivZeile.feld.width + 0.01)
            XCTAssertLessThanOrEqual(g.height, ArchivZeile.feld.height + 0.01)
        }
    }

    /// Der gefundene Horizont liegt nie hinter dem Zurück-Knopf.
    func testZurueckKnopfVerdecktDenHorizontNicht() {
        func p(_ lage: Double) -> FotoPlatz {
            FotoMass.platz(CGSize(width: 1200, height: 900), breite: 393, ganz: 852, uhr: 59,
                           horizont: Horizont(grad: 4.3, lage: lage, abschnitte: Array(repeating: true, count: 16)))
        }
        XCTAssertEqual(p(0.28).oben, 119, "beginnt unter dem Knopf")
        XCTAssertEqual(p(0.28).flaeche.width, 393, accuracy: 0.01)
        XCTAssertTrue(p(0.6).randlos)
    }

    private func platz(_ w: CGFloat, _ h: CGFloat, _ art: FotoMass.Seitenart = .normal) -> FotoPlatz {
        FotoMass.platz(CGSize(width: w, height: h), breite: 393, ganz: 852, uhr: 59, art: art)
    }

    /// Das geprüfte Foto steht immer ganz da, nie beschnitten und ohne Füllung daneben: Die Fläche hat genau seine Form.
    func testFotoStehtGanzAufDerSeite() {
        let formen: [(CGFloat, CGFloat)] = [(900, 1200), (1200, 900), (1200, 800), (1920, 1080), (576, 576), (499, 600), (600, 900), (600, 1300), (3000, 1000)]
        for (w, h) in formen {
            for art in [FotoMass.Seitenart.normal, .serie, .gross] {
                let p = platz(w, h, art)
                XCTAssertEqual(p.flaeche.width / p.flaeche.height, w / h, accuracy: 0.001, "\(w) × \(h)")
                XCTAssertLessThanOrEqual(p.flaeche.width, 393.01)
                XCTAssertLessThanOrEqual(p.unten, 852 * 0.665, "darunter bleibt Platz für Satz und Knopf")
            }
        }
    }

    /// Feste Bühne: Hochformat, Quadrat und Querformat beginnen alle oben am Rand. Nur sehr hohe Fotos stehen neben dem Knopf, sehr flache darunter.
    func testFotoBeginntObenAmRand() {
        XCTAssertEqual(platz(900, 1200), FotoPlatz(flaeche: CGSize(width: 393, height: 524), oben: 0))
        for (w, h) in [(1200, 900), (1200, 800), (1920, 1080), (576, 576), (499, 600)] as [(CGFloat, CGFloat)] {
            XCTAssertTrue(platz(w, h).randlos, "\(w) × \(h)")
            XCTAssertEqual(platz(w, h).flaeche.width, 393, accuracy: 0.01)
        }
        XCTAssertTrue(platz(1200, 900, .gross).randlos)
        XCTAssertEqual(platz(3000, 1000).oben, 119, "Panorama: Uhr und Knopf würden es sonst verdecken")
        XCTAssertFalse(platz(900, 1200, .serie).randlos)
        for p in [platz(600, 900), platz(600, 1300), platz(900, 1200, .gross)] {
            XCTAssertEqual(p.oben, 61)
            XCTAssertGreaterThanOrEqual((393 - p.flaeche.width) / 2, 60, "neben dem Knopf (16 bis 60)")
        }
    }

    /// Bei der größten Schrift rückt das Foto zusammen, damit alle Zeilen auf die erste Seite passen.
    func testGrosseSchriftMachtDasFotoKleiner() {
        XCTAssertLessThan(platz(900, 1200, .gross).unten, 345)
        XCTAssertGreaterThan(platz(900, 1200, .gross).flaeche.width, 190)
    }

    /// Das Archiv nennt das echte Maß jeder Änderung, nicht nur, dass etwas geändert wurde.
    func testMassImArchiv() {
        let beides = Korrektur.vorschlag(fuer: [Befund(art: .horizont, wert: 2.5), Befund(art: .dunkel, wert: 2)])
        let grad = T("wert.grad", 2.5.oneDecimal), stufen = T("wert.stufen", "+2")
        XCTAssertEqual(BefundText.mass(beides), stufen + "\u{00A0}· " + grad)
        XCTAssertEqual(BefundText.mass(Korrektur(drehungGrad: -2.5)), grad, "nur schief: keine Helligkeit behaupten")
        XCTAssertEqual(BefundText.mass(Korrektur(belichtung: -0.5)), T("wert.stufe", "−½"))
        XCTAssertEqual(BefundText.mass(Korrektur(schatten: 1.5)), T("wert.stufen", "+1½"))
        XCTAssertEqual(BefundText.mass(Korrektur(belichtung: 0.1)), T("wert.stufe", "+" + 0.1.oneDecimal), "nie „+0“")
        XCTAssertNil(BefundText.mass(Korrektur()))
    }

    /// Der Hauptknopf nennt die Wirkung, Farbe zählt nie mit.
    func testHauptknopfNenntDieWirkung() {
        let schief = Befund(art: .horizont, wert: 4), person = Befund(art: .gesichtImSchatten, wert: 1), farbe = Befund(art: .zuBlau, wert: 12)
        XCTAssertEqual(BefundText.knopf([schief]), T("befund.knopf.horizont"))
        XCTAssertEqual(BefundText.knopf([person, farbe]), T("befund.knopf.gesichtImSchatten"))
        XCTAssertEqual(BefundText.knopf([schief, person, farbe]), T("befund.beides"))
        for art in ["horizont", "dunkel", "hell", "gesichtImSchatten"] { XCTAssertNotEqual(T("befund.knopf.\(art)"), "befund.knopf.\(art)") }
        for form in ["eins", "wenige", "viele"] { XCTAssertNotEqual(T("serie.sichern.\(form)"), "serie.sichern.\(form)") }
    }

    /// Dunkles Foto: helle Uhr. Helles Foto: dunkle Uhr ohne Schatten. Nur wenn beides vorkommt, liegt ein leichter Schatten dahinter.
    func testUhrRichtetSichNachDemFoto() {
        func bild(_ links: UIColor, _ rechts: UIColor) -> UIImage {
            let form = UIGraphicsImageRendererFormat()
            form.scale = 1
            return UIGraphicsImageRenderer(size: CGSize(width: 90, height: 100), format: form).image { c in
                links.setFill()
                c.fill(CGRect(x: 0, y: 0, width: 90, height: 100))
                rechts.setFill()
                c.fill(CGRect(x: 60, y: 0, width: 30, height: 100))
            }
        }
        let tuerkis = UIColor(red: 0.45, green: 0.8, blue: 0.85, alpha: 1)
        XCTAssertEqual(FotoMass.oberRand([bild(.black, tuerkis)]), .gemischt)
        XCTAssertEqual(FotoMass.oberRand([bild(.black, .darkGray), bild(tuerkis, tuerkis)]), .gemischt, "vorher dunkel, nachher hell")
        XCTAssertEqual(FotoMass.oberRand([bild(tuerkis, .white)]), .hell)
        XCTAssertEqual(FotoMass.oberRand([bild(.black, .darkGray), nil]), .dunkel)
        XCTAssertEqual(FotoMass.oberRand([nil]), .dunkel)
    }

    /// Das mitgelieferte Porträt hat oben ein helles Fenster: Die Uhr muss dunkel werden.
    func testUhrWirdAufHellemFensterDunkel() throws {
        let bild = Bildwerk.verkleinert(Bildwerk.beispiel("portraet"), kante: 1400)
        XCTAssertEqual(FotoMass.oberRand([try XCTUnwrap(Bildwerk.ui(bild))]), .hell)
    }

    /// Bei einer Person teilt die Linie das Gesicht, nicht Hand gegen Gesicht.
    func testLinieStehtImGesicht() {
        // Auch ganz am Rand bleibt auf dem Gerät Platz für beide Marken („Original“, „Vorschlag“).
        XCTAssertGreaterThan(393 * (1 - FotoMass.startKante(gesicht: CGRect(x: 0.9, y: 0.4, width: 0.1, height: 0.1))), VergleichFoto.markenBreite(T("streifen.mitte")) + 18)
        XCTAssertEqual(FotoMass.startKante(gesicht: nil), 0.5)
        XCTAssertEqual(FotoMass.startKante(gesicht: CGRect(x: 0.5, y: 0.4, width: 0.3, height: 0.4)), 0.65, accuracy: 0.001)
        XCTAssertEqual(FotoMass.startKante(gesicht: CGRect(x: 0.9, y: 0.4, width: 0.1, height: 0.1)), 0.66, accuracy: 0.001)
    }

    /// Die Horizontlinie lässt Lücken, wo der Horizont verdeckt ist, und endet an der Trennlinie.
    func testHorizontLinie() {
        var sichtbar = Array(repeating: true, count: 10)
        sichtbar[4] = false
        let h = Horizont(grad: 2.4, lage: 0.6, abschnitte: sichtbar), rahmen = CGRect(x: 0, y: 0, width: 400, height: 500)
        XCTAssertEqual(HorizontLinie.stuecke(h, rahmen: rahmen, von: 0, bis: 400), [0...160, 200...400])
        XCTAssertEqual(HorizontLinie.stuecke(h, rahmen: rahmen, von: 0, bis: 100), [0...100])
        XCTAssertEqual(HorizontLinie.geradeLage(Horizont(grad: 0, lage: 0.6, abschnitte: sichtbar), seiten: rahmen.size), 0.6, accuracy: 0.001)
        XCTAssertGreaterThan(HorizontLinie.geradeLage(h, seiten: rahmen.size), 0.6, "rückt beim Drehen etwas von der Mitte weg")
    }

    func testDeutlichSchiefesFotoWirdNichtUngesehenGedreht() {
        func braucht(_ grad: Double) -> Bool {
            SerienBild(item: nil, vorschau: CIImage(color: .gray), vorher: UIImage(), nachher: UIImage(),
                       befunde: [Befund(art: .horizont, wert: grad)], korrektur: Korrektur(drehungGrad: -grad)).brauchtBlick
        }
        XCTAssertTrue(braucht(3))
        XCTAssertTrue(braucht(-4.4))
        XCTAssertFalse(braucht(1.5))
    }
}
