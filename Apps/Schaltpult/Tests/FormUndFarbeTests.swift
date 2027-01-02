import SwiftUI
import XCTest
@testable import Schaltpult

/// Fernseher zum Mitschreiben: nimmt alles an oder wirft den vorgegebenen Fehler.
private final class Mitschrift: TVClient, @unchecked Sendable {
    let device: TVDevice
    var fehler: TVError?
    var keys: [TVKey] = []
    var stand: TVVolume? = TVVolume(level: 18, max: 100)
    /// Was er auf die Frage „bist du an?“ sagt.
    var an: Bool?
    /// So lange braucht jede Taste.
    var bremse: Double = 0
    /// Statt einer festen Zeit: Die Taste hängt, bis der Test das Tor öffnet.
    var tor: Schalter?
    /// So viele Tasten sind bei ihm unterwegs oder angekommen.
    var begonnen = 0
    init(_ device: TVDevice) { self.device = device }
    func connect(anew: Bool) async throws { if let fehler { throw fehler } }
    func send(_ key: TVKey) async throws {
        begonnen += 1
        while let tor, !tor.an { try await Task.sleep(nanoseconds: 10_000_000) }
        if bremse > 0 { try await Task.sleep(nanoseconds: UInt64(bremse * 1_000_000_000)) }
        if let fehler { throw fehler }
        keys.append(key)
    }
    func type(_ text: String) async throws {}
    func launch(_ id: String) async throws { if let fehler { throw fehler } }
    func volume() async throws -> TVVolume? { stand }
    /// So oft wurde er gefragt, ob er an ist.
    var gefragt = 0
    func isOn() async throws -> Bool? { gefragt += 1; return an }
    func disconnect() {}
}

/// So viele Anfragen mit diesem Text hat er bekommen.
private func zahl(_ tv: FakeTV, _ text: String) -> Int { tv.received.filter { $0.contains(text) }.count }

private func eigene() -> UserDefaults { UserDefaults(suiteName: "test-\(UUID().uuidString)")! }

private func warte(_ s: Double = 8, _ bedingung: @escaping () async -> Bool, file: StaticString = #filePath, line: UInt = #line) async throws {
    for _ in 0..<Int(s * 20) {
        if await bedingung() { return }
        try await Task.sleep(nanoseconds: 50_000_000)
    }
    XCTFail("Bedingung nicht erfüllt", file: file, line: line)
}

/// Wie `warte`, aber ohne diesen Schritt ist der Rest des Tests sinnlos: Der Fehler beendet ihn.
private struct Hängt: Error, CustomStringConvertible { let description: String }

private func brauche(_ was: String, lage: () async -> String = { "" }, _ bedingung: @escaping () async -> Bool) async throws {
    for _ in 0..<160 {
        if await bedingung() { return }
        try await Task.sleep(nanoseconds: 50_000_000)
    }
    let stand = await lage()
    throw Hängt(description: "Nach 8 s nicht eingetreten: \(was). \(stand)")
}

/// Alle Geräte und Schriftstufen: nichts überlappt, alles liegt auf dem Schirm, jede Tippfläche hat mindestens 44 pt.
final class MasseTests: XCTestCase {
    private let schirme: [(CGFloat, CGFloat, CGFloat)] = [
        // 320: iPhone SE und mini mit „Anzeigezoom: Größerer Text“.
        (320, 568, 20), (320, 693, 44), (320, 693, 24), (375, 667, 20), (375, 700, 24), (375, 812, 50), (390, 844, 47), (393, 852, 59), (402, 874, 62), (420, 912, 68), (430, 932, 59), (440, 956, 62), (820, 1180, 24)
    ]

    private func pruefe(_ felder: [(String, CGRect)], breite: CGFloat, hoehe: CGFloat, oben: CGFloat, _ was: String) {
        for (i, a) in felder.enumerated() {
            XCTAssertGreaterThanOrEqual(min(a.1.width, a.1.height), 44, "\(was) \(a.0)")
            XCTAssertTrue(a.1.minX >= 0 && a.1.maxX <= breite && a.1.minY >= oben && a.1.maxY <= hoehe, "\(was) \(a.0) liegt außerhalb: \(a.1)")
            for b in felder.dropFirst(i + 1) {
                XCTAssertFalse(a.1.insetBy(dx: 0.5, dy: 0.5).intersects(b.1.insetBy(dx: 0.5, dy: 0.5)), "\(was): \(a.0) \(a.1) liegt auf \(b.0) \(b.1)")
            }
        }
    }

    func testPult() {
        for (w, h, top) in schirme { for large in [false, true] {
            let l = PultLayout(size: CGSize(width: w, height: h), safeTop: top, large: large), was = "\(w)x\(h) \(large ? "groß" : "")"
            let ecke = { (p: CGPoint) in CGRect(x: p.x - l.cornerSize.width / 2, y: p.y - l.cornerSize.height / 2, width: l.cornerSize.width, height: l.cornerSize.height) }
            let kopf = CGRect(x: 16, y: l.headY - 22, width: l.width - 32, height: 44)
            let reihe = CGRect(x: 16, y: l.rowY - l.rowHeight / 2, width: l.width - 32, height: l.rowHeight)
            let ring = CGRect(x: l.ringMid.x - l.ring, y: l.ringMid.y - l.ring, width: 2 * l.ring, height: 2 * l.ring)
            let tv = CGRect(x: l.tv.minX, y: l.tv.minY, width: l.tv.width, height: l.tv.height * 1.1)
            let fest = [("Kopf", kopf), ("Sender", l.channel), ("Ton", l.volume), ("Fernseher", tv), ("Stumm", l.mute), ("Reihe", reihe)]
            pruefe(fest + [("Ring", ring)], breite: l.width, hoehe: h, oben: top, was)
            pruefe(fest + zip(["Quelle", "Ziffern", "Zurück", "Start"], l.corners.map(ecke)), breite: l.width, hoehe: h, oben: top, was)
            let farben = CGRect(x: 16, y: l.colorsY, width: l.width - 32, height: PultLayout.colorHeight)
            pruefe(fest + [("Zahlen", l.digits), ("Farben", farben)], breite: l.width, hoehe: h, oben: top, was)
            // E5: Zwischen zwei Tasten liegen überall mindestens 8 pt; die Farbtasten sind dafür nur so hoch, wie man sie sieht.
            let gelb = l.colorsY + (PultLayout.colorHeight - l.colorFace) / 2
            for (name, luft) in [("Kopf und Säulen", l.pillarTop - kopf.maxY), ("Säulen und Ziffern", l.digits.minY - l.channel.maxY), ("Ziffern und Farben", gelb - l.digits.maxY),
                                 ("Sender und Stumm", l.mute.minX - l.channel.maxX), ("Stumm und Ton", l.volume.minX - l.mute.maxX)] as [(String, CGFloat)] {
                XCTAssertGreaterThanOrEqual(luft, 7.99, "\(was) \(name)")
            }
            XCTAssertGreaterThanOrEqual(l.colorFace, 36, was)
            // Vier Reihen, dazwischen drei Linien zu 2 pt.
            XCTAssertGreaterThanOrEqual((l.digits.height - 6) / 4, 44, was)
            // Die Ecktasten liegen neben dem runden Ring, nicht auf ihm.
            for e in l.corners.map(ecke) {
                let nah = CGPoint(x: min(max(l.ringMid.x, e.minX), e.maxX), y: min(max(l.ringMid.y, e.minY), e.maxY))
                XCTAssertGreaterThan(hypot(nah.x - l.ringMid.x, nah.y - l.ringMid.y), l.ring, was)
                // Mit ihrer runden Ecke (18 pt) bleiben mindestens 6 pt bis zum Ring, 8 bis zu Säulen und unterer Reihe.
                let dx: CGFloat = abs(e.midX - l.ringMid.x) - e.width / 2 + 18, dy: CGFloat = abs(e.midY - l.ringMid.y) - e.height / 2 + 18
                XCTAssertGreaterThanOrEqual(hypot(dx, dy) - 18 - l.ring, 6, was)
                XCTAssertGreaterThanOrEqual(e.minY - l.channel.maxY, 7.99, was)
                XCTAssertGreaterThanOrEqual(reihe.minY - e.maxY, 7.99, was)
            }
            // Der Fernseher ist kleiner als „Stumm“, und seine Zeile liegt frei zwischen beiden.
            XCTAssertLessThan(l.tv.width * l.tv.height, l.mute.width * l.mute.height, was)
            XCTAssertGreaterThanOrEqual(l.tv.minY, l.pillarTop, was)
            XCTAssertGreaterThanOrEqual(l.state.minY, tv.maxY, was)
            XCTAssertLessThanOrEqual(l.state.maxY, l.mute.minY, was)
            XCTAssertTrue(PillarMetrics.holdsNumberAndWord(l.pillarHeight), "\(was): „Ton“ steht immer unter der Zahl")
            // Die Leiste beginnt zwischen den Ecktasten und der unteren Reihe und verdeckt keine Farbtaste.
            XCTAssertGreaterThanOrEqual(l.barTop - l.corners[2].y - l.cornerSize.height / 2, 3.9, was)
            XCTAssertGreaterThanOrEqual(l.barTop, gelb + l.colorFace, was)
            XCTAssertLessThanOrEqual(l.barTop, reihe.minY, was)
            // Große iPhones: kein leerer Streifen unter dem Namen.
            if h >= 750 && w < 500 { XCTAssertLessThanOrEqual(l.pillarTop - kopf.maxY, 18, was) }
            // Ein Pfeil hat zwischen OK und Rand mindestens 44 pt.
            XCTAssertGreaterThanOrEqual(l.ring - l.ok, 44, was)
        } }
    }

    /// Nichts rollt: Auf jedem iPhone und in jeder Schrift liegt alles auf dem Schirm, auch „Aus“ und der Weg zurück.
    @MainActor
    func testTafel() {
        for (w, h, top) in schirme { for large in [false, true] { for favourites in [true, false] {
            let l = TafelLayout(size: CGSize(width: w, height: h), safeTop: top, large: large, favourites: favourites)
            let zurueck = CGRect(x: l.width / 2 - 110, y: l.backY - l.backHeight / 2, width: 220, height: l.backHeight)
            let schloss = CGRect(x: l.width - 24 - 44, y: l.headY - 22, width: 44, height: 44)
            let tv = CGRect(x: l.tv.minX, y: l.tv.minY, width: l.tv.width, height: l.tv.height * 1.1)
            var felder = [("Schloss", schloss), ("Fernseher", tv), ("Ton", l.volume), ("Sender", l.channel), ("Aus", l.power), ("Zurück", zurueck)]
            // E2: „Stumm“ hat immer seinen Platz, für „Ton einschalten“ denselben.
            felder.append(("Stumm", l.mute))
            XCTAssertEqual(l.mute.height, l.small ? 44 : 56)
            XCTAssertEqual(l.caption == nil, l.small)
            if let name = l.caption { XCTAssertTrue(name.maxY <= l.mute.minY && name.minX >= l.tv.maxX + 8, "Tafel \(w)x\(h)") }
            // E1: Das Schloss mit seiner gefüllten Fläche (10 pt breiter) berührt weder den Fernseher noch den Rand.
            XCTAssertLessThanOrEqual(TafelEdit.room(l) + 10, l.width - 24 - (l.small ? l.tv.maxX : 0), "Tafel \(w)x\(h)")
            // E5: von oben nach unten mindestens 8 pt zwischen zwei Tasten.
            var folge: [CGRect] = [l.mute, l.volume, l.channel]
            if let kreis = l.circles.first { folge.append(kreis) }
            folge.append(l.power)
            for (a, b) in zip(folge, folge.dropFirst()) {
                XCTAssertGreaterThanOrEqual(b.minY - a.maxY, 7.99, "Tafel \(w)x\(h) \(large)")
            }
            XCTAssertGreaterThanOrEqual(l.circles.count > 1 ? l.circles[1].minX - l.circles[0].maxX : 8, 7.99)
            XCTAssertEqual(l.circles.count, favourites ? 3 : 0)
            pruefe(felder + l.circles.enumerated().map { ("Kreis \($0)", $1) }, breite: l.width, hoehe: h, oben: top, "Tafel \(w)x\(h) \(large)")
            // „Aus“ klebt nicht unter den Sendern.
            if let kreis = l.circles.first { XCTAssertGreaterThanOrEqual(l.power.minY - kreis.maxY, l.small ? 12 : 28) }
        } } }
    }

    /// Kopf des Pults: Neben der Ein/Aus-Kapsel bleibt immer Platz für den Gerätenamen.
    @MainActor
    func testKapselUndName() {
        for (w, _, _) in schirme where w < 500 { for large in [false, true] {
            // „Ein / Aus“ steht immer da, auch neben einem langen Namen.
            for kurz in ["Ein / Aus", "On / Off", "Aan / Uit", "Wł. / Wył.", "Encender"] {
                XCTAssertTrue(PowerKey.keepsWord(kurz, large: large, room: 0), "\(kurz) \(large)")
                let breite = PowerKey(large: large).width(kurz)
                XCTAssertGreaterThanOrEqual(breite, 80)
                XCTAssertGreaterThanOrEqual(w - 2 * (w < 360 ? 16 : 24) - breite - 8, 110, "\(w) \(large) \(kurz)")
            }
            // Lange Wörter nur, wo der Name daneben ganz zu lesen ist; sonst das Zeichen in 44 pt.
            let platz: CGFloat = w - 2 * (w < 360 ? 16 : 24) - 8, name: CGFloat = Fit.width("Wohnzimmer", large ? 28 : 20) + 24
            for lang in ["Encender / Apagar", "Marche / Arrêt"] {
                let ganz = PowerKey.keepsWord(lang, large: large, room: platz - name), breite = PowerKey(large: large, hasWord: ganz).width(lang)
                XCTAssertGreaterThanOrEqual(breite, 44)
                XCTAssertGreaterThanOrEqual(platz - breite, name, "\(w) \(large) \(lang)")
                XCTAssertFalse(PowerKey.keepsWord(lang, large: large, room: 100))
            }
        } }
    }

    /// Runde 9, D3: Unterwegs sind alle drei Formen schon außerhalb des Fernsehers, und am Ende liegen sie genau auf ihren Tasten.
    func testZeichenWirdZumPult() {
        for (w, h, top) in schirme { for large in [false, true] {
            let l = PultLayout(size: CGSize(width: w, height: h), safeTop: top, large: large), was = "\(w)x\(h) \(large)"
            let start = ArrivalFrames(0, layout: l)
            for form in [start.channel, start.volume] { XCTAssertTrue(start.tv.contains(form), was) }
            XCTAssertTrue(start.tv.contains(start.mid), was)
            XCTAssertEqual(start.tv.midX, l.width / 2, accuracy: 0.5, was)
            for weg in [0.3, 0.7] {
                let f = ArrivalFrames(weg, layout: l), innen = f.tv.insetBy(dx: 8, dy: 8)
                XCTAssertFalse(f.channel.intersects(innen), "\(was) Sender bei \(weg)")
                XCTAssertFalse(f.volume.intersects(innen), "\(was) Ton bei \(weg)")
                XCTAssertGreaterThan(f.mid.y - f.disc, f.tv.maxY, "\(was) Steuern bei \(weg)")
                XCTAssertGreaterThan(l.channel.height, f.channel.height, was)
            }
            let ziel = ArrivalFrames(1, layout: l)
            XCTAssertTrue(l.tv.insetBy(dx: -0.01, dy: -0.01).contains(ziel.tv), was)
            XCTAssertEqual(ziel.tv.width, l.tv.width, accuracy: 0.01, was)
            XCTAssertEqual(ziel.channel.minX, l.channel.minX, accuracy: 0.01, was)
            XCTAssertEqual(ziel.channel.height, l.channel.height, accuracy: 0.01, was)
            XCTAssertEqual(ziel.volume.maxX, l.volume.maxX, accuracy: 0.01, was)
            XCTAssertEqual(ziel.mid.y, l.ringMid.y, accuracy: 0.01, was)
            XCTAssertEqual(ziel.ring, l.ring, accuracy: 0.01, was)
            XCTAssertEqual(ziel.disc, l.ok, accuracy: 0.01, was)
        } }
    }

    /// Runde 10, 1: Im Fernseher der Kamera steht nie ein Wort und liegt nie eine Taste, auf keinem iPhone und in keiner Schrift.
    func testKameraRahmen() {
        for (w, h, top) in schirme where w < 500 { for satz in [CGFloat(26), 40, 70] {
            let l = CameraLayout(size: CGSize(width: w, height: h), safeTop: top, safeBottom: h > 700 || (w == 320 && h > 600) ? 34 : 0, sentence: satz), was = "\(w)x\(h) \(satz)"
            XCTAssertEqual(l.frame.width / l.frame.height, 1.6, accuracy: 0.001, was)
            XCTAssertEqual(l.frame.midX, w / 2, accuracy: 0.01, was)
            let tv = CGRect(x: l.frame.minX, y: l.frame.minY, width: l.frame.width, height: l.frame.height * 1.1)
            let rest = [("Kopf", l.top), ("Knopf darunter", l.hint), ("Auslöser", l.shutter), ("Datenhinweis", l.data)]
            pruefe([("Rahmen", tv)] + rest, breite: w, hoehe: h, oben: top, was)
            XCTAssertLessThan(l.sentence.maxY, l.frame.minY, was)
            XCTAssertGreaterThan(l.sentence.minY, l.top.maxY, was)
        } }
    }

    /// Runde 10, 3: Große Tasten: über und unter dem Fernseher gleich viel Luft.
    func testTafelFernseherSitztMittig() {
        for (w, h, top) in schirme where h >= 750 { for large in [false, true] {
            let l = TafelLayout(size: CGSize(width: w, height: h), safeTop: top, large: large), was = "\(w)x\(h) \(large)"
            let oben = l.tv.minY - (l.headY + (large ? 20 : 18)), unten = l.volume.minY - l.tv.maxY - 0.1 * l.tv.height
            XCTAssertEqual(oben, unten, accuracy: 0.5, was)
            XCTAssertGreaterThanOrEqual(oben, 11, was)
        } }
    }

    /// Runde 10, 6: Der Pegel füllt sich genau bis zur gemeldeten Lautstärke; stumm, aus oder nichts gemeldet: leer.
    func testTonSaeuleIstDerPegel() {
        XCTAssertEqual(VolumePillar.level(TVVolume(level: 18, max: 100), lit: true), 0.18, accuracy: 0.0001)
        XCTAssertEqual(VolumePillar.level(TVVolume(level: 7, max: 50), lit: true), 0.14, accuracy: 0.0001)
        XCTAssertEqual(VolumePillar.level(TVVolume(level: 100, max: 100), lit: true), 1)
        XCTAssertEqual(VolumePillar.level(TVVolume(level: 0, max: 100), lit: true), 0)
        XCTAssertEqual(VolumePillar.level(TVVolume(level: 18, max: 100, muted: true), lit: true), 0)
        XCTAssertEqual(VolumePillar.level(TVVolume(level: 18, max: 100), lit: false), 0)
        XCTAssertEqual(VolumePillar.level(nil, lit: true), 0, "nie erfunden")
        // Die Zeichen bleiben in der Säule und lassen der Zahl in der Mitte Platz.
        for (w, h, top) in schirme { for large in [false, true] {
            let hoch = PultLayout(size: CGSize(width: w, height: h), safeTop: top, large: large).pillarHeight
            let rand = hoch / 4 - PillarMetrics.shift(hoch)
            XCTAssertGreaterThanOrEqual(rand, 34, "\(hoch)")
            XCTAssertGreaterThanOrEqual(hoch / 2 - rand - PillarMetrics.symbol(large) / 2, large && hoch >= 250 ? 40 : 36, "\(hoch)")
        } }
    }

    /// Der Pegel liegt unter der Zahl. Zusammen mit ihr und dem Wort hält er Abstand zu Plus, Minus und Rand, in jeder Größe und Schrift.
    @MainActor
    func testPegelBeruehrtKeinZeichen() throws {
        var saeulen: [(CGSize, CGFloat, Bool)] = []
        for (w, h, top) in schirme { for large in [false, true] {
            let l = PultLayout(size: CGSize(width: w, height: h), safeTop: top, large: large)
            saeulen.append((l.pillarSize, l.pillarHeight / 4 - PillarMetrics.shift(l.pillarHeight), large))
        } }
        // Auf „Tippen und Wischen“, auch mit offener iPhone-Tastatur.
        for w in [CGFloat(86), 108] { for h in stride(from: CGFloat(160), through: 640, by: 20) { for large in [false, true] {
            saeulen.append((CGSize(width: w, height: h), KeyboardView.arrowEdge(h), large))
        } } }
        // Kleinstes iPhone, Tastatur offen.
        for h in [CGFloat(145), 150, 157] { for large in [false, true] { saeulen.append((CGSize(width: 86, height: h), KeyboardView.arrowEdge(h), large)) } }
        let worte = try AppLang.codes.map { code in
            try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:))).localizedString(forKey: "pult.volume.short", value: nil, table: nil)
        }
        for (s, rand, large) in saeulen {
            let was = "\(s) \(large)", bahn = PillarMetrics.gauge(s), platz = s.width - PillarMetrics.air
            XCTAssertGreaterThan(bahn.width, 40, was)
            XCTAssertLessThanOrEqual(bahn.width, platz, was)
            let zeichen = PillarMetrics.symbol(large)
            XCTAssertGreaterThanOrEqual(rand, s.height < 160 ? 24 : 30, was)
            for zahl in [0, 18, 50, 100] {
                let punkte = PillarMetrics.number(zahl, s, large: large), breit = Fit.width("\(zahl)", punkte)
                XCTAssertGreaterThanOrEqual(punkte, 24, "\(was) \(zahl)")
                XCTAssertLessThanOrEqual(breit, platz + 0.5, "\(was) \(zahl)")
            }
            // Zahl und Wort zusammen lassen über und unter sich Luft bis zu den Zeichen.
            if PillarMetrics.holdsNumberAndWord(s.height) {
                let block = 1.2 * (PillarMetrics.number(18, s, large: large) + PillarMetrics.word(s.height, large: large)) + PillarMetrics.gaugeRoom
                XCTAssertGreaterThanOrEqual(s.height / 2 - block / 2 - rand - zeichen * 0.35, 8, was)
            }
            for wort in worte {
                let punkte = Fit.size([wort], in: platz, PillarMetrics.word(s.height, large: large), least: 0.5)
                XCTAssertGreaterThanOrEqual(punkte, 12, "\(was) „\(wort)“")
                XCTAssertLessThanOrEqual(Fit.width(wort, punkte), platz + 0.5, "\(was) „\(wort)“")
            }
            XCTAssertEqual(PillarMetrics.filled(0, of: bahn), 0)
            XCTAssertEqual(PillarMetrics.filled(1, of: bahn), bahn.width, accuracy: 0.01)
            XCTAssertEqual(PillarMetrics.filled(0.5, of: bahn), (bahn.height + bahn.width) / 2, accuracy: 0.01)
        }
    }

    /// Runde 11: Suche: Titel, Balken, „Abbrechen“ und die drei Wege sind auf jedem iPhone ohne Schieben zu sehen.
    func testSuchePasstAufDenSchirm() {
        for (w, h, top, unten) in [(320, 568, 20, 0), (320, 693, 44, 34), (375, 667, 20, 0), (375, 812, 50, 34), (393, 852, 59, 34), (402, 874, 62, 34), (440, 956, 62, 34)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
            let m = SearchMetrics(height: h, large: false), was = "\(w)x\(h)", frei = h - top - unten - 48
            // Titel, Satz (320 pt: zwei Zeilen), Balken und Knopf; Zeilen zu 56 pt, auf 320 pt zwei davon zweizeilig.
            let kopf = m.above + m.tv.height + m.below + (m.tight ? 32 : 39) + 8 + (w < 360 ? 48 : 24) + 18 + 5 + 4 + 48
            let wege: CGFloat = 12 + (w < 360 ? 170 : 168) + 32
            XCTAssertLessThanOrEqual(kopf + wege, frei, was)
            XCTAssertGreaterThan(m.below, 0.1 * m.tv.height + 12, was)
            if h > 800 { XCTAssertLessThanOrEqual(frei - kopf - wege, 200, "\(was): kein großes Loch") }
        }
    }

    func testVorgabeBei393() {
        let l = PultLayout(size: CGSize(width: 393, height: 852), safeTop: 59, large: false)
        XCTAssertEqual(l.channel, CGRect(x: 16, y: 112, width: 108, height: 300))
        XCTAssertEqual(l.volume.minX, 269)
        XCTAssertEqual(l.mute, CGRect(x: 142.5, y: 284, width: 108, height: 128))
        XCTAssertEqual(l.tv.width, 120)
        XCTAssertEqual(l.tv.minY, 133, accuracy: 1)
        XCTAssertEqual(l.ringMid, CGPoint(x: 196.5, y: 589))
    }
}

/// Passen die Wörter aller acht Sprachen auf ihre Tasten?
@MainActor
final class WortTests: XCTestCase {
    private func texte(_ sprache: String) throws -> Bundle {
        try XCTUnwrap(Bundle.main.path(forResource: sprache, ofType: "lproj").flatMap(Bundle.init(path:)), sprache)
    }

    func testTastenwoerterPassen() throws {
        for code in AppLang.codes {
            let b = try texte(code)
            let t = { (k: String) in b.localizedString(forKey: k, value: "FEHLT", table: nil) }
            func passt(_ keys: [String], _ breite: CGFloat, _ groesse: CGFloat, _ gewicht: UIFont.Weight, _ least: CGFloat = 0.8) {
                let worte = keys.map(t), s = Fit.size(worte, in: breite, groesse, least: least, weight: gewicht)
                for w in worte {
                    XCTAssertNotEqual(w, "FEHLT", "\(code) \(keys)")
                    XCTAssertLessThanOrEqual(Fit.width(w, s, gewicht), breite + 0.5, "\(code) „\(w)“ in \(breite)")
                }
            }
            let ecken = ["key.source", "pult.digits", "key.back", "key.home"]
            // „Pause“ und „Play“ liegen an der Stelle von „Ziffern“, bei Roku „Info“: alle gleich groß, mit 4 pt Luft je Seite.
            for (w, h, top) in Self.schirme { for large in [false, true] {
                let l = PultLayout(size: CGSize(width: w, height: h), safeTop: top, large: large), was = "\(code) \(w)x\(h) \(large)"
                let worte = (ecken + ["key.info", "key.pause", "key.play.short"]).map(t), punkte = SteerPad.wordSize(worte, l)
                XCTAssertGreaterThanOrEqual(punkte, large ? 14.5 : 12.5, was)
                for wort in worte { XCTAssertLessThanOrEqual(Fit.width(wort, punkte, large ? .semibold : .medium), l.cornerSize.width - 7.5, "\(was) „\(wort)“") }
                // „Verbunden“ unter dem Fernseher: eine Zeile neben dem Punkt.
                let da = PultMiddle.connected(t("a11y.connected")), gross = PultMiddle.stateSize(da, l)
                XCTAssertGreaterThanOrEqual(gross, 13, "\(was) „\(da)“")
                XCTAssertLessThanOrEqual(Fit.width(da, gross, .medium), l.state.width - 13.5, "\(was) „\(da)“")
            } }
            // Säulen: je Seite 10 pt frei.
            let saeule = 108 - PillarMetrics.air
            for k in ["pult.channel", "pult.volume.short"] { passt([k], saeule, 17, .semibold, 0.85); passt([k], saeule, 26, .semibold, 0.5) }
            passt(["key.mute"], 108 - MuteKey.air, 17, .semibold, 0.7); passt(["key.mute"], 108 - MuteKey.air, 21, .semibold, 0.7)
            // „Ton einschalten“ und „Ton ein / aus“: zwei Zeilen in der Kapsel, nie drei, nie abgeschnitten.
            for k in ["key.unmute", "key.sound"] {
                let zeilen = EchoText(t(k), size: 15).lines
                XCTAssertEqual(zeilen.count, 2, "\(code) \(zeilen)")
                for (breite, groesse) in [(108, 15), (108, 19), (99, 15), (99, 19)] as [(CGFloat, CGFloat)] {
                    let s = Fit.size(zeilen, in: breite - MuteKey.air, groesse, least: 0.6)
                    XCTAssertGreaterThanOrEqual(s, 12, code)
                    for w in zeilen { XCTAssertLessThanOrEqual(Fit.width(w, s), breite - MuteKey.air + 0.5, "\(code) „\(w)“") }
                }
                // Mit dem Zeichen darüber: ganz in der Taste, und nirgends kleiner als vorher.
                for (w, h, top) in Self.schirme { for large in [false, true] {
                    let feld = PultLayout(size: CGSize(width: w, height: h), safeTop: top, large: large).mute, was = "\(code) \(w)x\(h) \(large)"
                    let punkte = MuteKey.unmuteSize(zeilen, feld.size, large: large)
                    XCTAssertGreaterThanOrEqual(punkte, Fit.size(zeilen, in: feld.width - MuteKey.air, 15, least: 0.6), was)
                    for zeile in zeilen { XCTAssertLessThanOrEqual(Fit.width(zeile, punkte), feld.width - MuteKey.unmuteAir + 0.5, was) }
                    let zeichen: CGFloat = feld.height < 90 ? 26 : (feld.height < 100 ? 35 : 43)
                    XCTAssertLessThanOrEqual(zeichen + 2.4 * punkte, feld.height - 4, was)
                } }
            }
            // Farbtasten: Wort unter dem Punkt, mit Luft an beiden Seiten.
            for w in [CGFloat(361), 343, 288] { passt(["key.red", "key.green", "key.yellow", "key.blue"], ColorKeys.room(w), 19, .semibold, 0.55) }
            // Kopf: Das Wort eines Umschalters nennt immer beide Richtungen, in der eigenen Sprache.
            XCTAssertTrue(t("tafel.power").contains("/"), code)
            if code != "en" { for k in ["tafel.power", "key.sound"] { XCTAssertFalse(t(k).lowercased().contains("off"), "\(code) „\(t(k))“") } }
            // Die Suche bei größter Schrift: Kein Wort ist breiter als seine Zeile neben Zeichen und Pfeil.
            for wort in t("devices.manual").split(separator: " ").map(String.init) + t("devices.label").split(separator: " ").map(String.init) {
                XCTAssertLessThanOrEqual(Fit.width(wort, 17 * 2.2, .medium), 393 - 48 - 26 - 28 - 14, "\(code) „\(wort)“")
            }
            passt(["pult.pair"], 82, 17, .semibold, 0.6); passt(["check.open"], 82, 17, .semibold, 0.6)
            for k in ["key.power", "key.powerOn"] { XCTAssertLessThanOrEqual(Fit.width(t(k), 19), 100, "\(code) „\(t(k))“") }
            // 320 pt breit, normale und größte Schrift.
            for k in ["pult.channel", "pult.volume.short"] { passt([k], 86 - PillarMetrics.air, 26, .semibold, 0.5) }
            passt(["key.mute"], 99 - MuteKey.air, 17, .semibold, 0.7); passt(["key.mute"], 99 - MuteKey.air, 21, .semibold, 0.7)
            for k in ["pult.pair", "check.open"] { passt([k], 74, 17, .semibold, 0.5); passt([k], 74, 24, .semibold, 0.5) }
            for (scheibe, groesse) in [(CGFloat(60), CGFloat(34)), (108, 24)] { passt(["key.ok"], scheibe - 14, groesse, .semibold, 0.5) }
            // Titel der Tafel: auf kleinen iPhones zweizeilig neben dem Fernseher, sonst eine Zeile.
            let titel = t("tafel.title").split(separator: " ").map(String.init)
            XCTAssertLessThanOrEqual(titel.count, 2, code)
            for w in titel { XCTAssertLessThanOrEqual(Fit.width(w, Fit.size(titel, in: 84, 24, least: 0.5)), 84.5, "\(code) „\(w)“") }
            passt(["tafel.title"], 187, 36, .semibold, 0.5)
        }
    }

    /// „Verbunden“ steht nur da, wenn ein echter Fernseher geantwortet hat und an ist.
    func testVerbundenNurWennErAntwortet() {
        XCTAssertTrue(PultMiddle.saysConnected(.lg, reachable: true, lit: true, waiting: false))
        for antwort in [nil, false] as [Bool?] { XCTAssertFalse(PultMiddle.saysConnected(.lg, reachable: antwort, lit: true, waiting: false)) }
        XCTAssertFalse(PultMiddle.saysConnected(.lg, reachable: true, lit: false, waiting: false))
        XCTAssertFalse(PultMiddle.saysConnected(.lg, reachable: true, lit: true, waiting: true))
        XCTAssertFalse(PultMiddle.saysConnected(.demo, reachable: true, lit: true, waiting: false), "hinter dem Beispiel steht keiner")
        XCTAssertFalse(PultMiddle.saysConnected(nil, reachable: true, lit: true, waiting: false))
    }

    /// Kurze Fehler stehen zwischen Fernseher und Stumm-Taste: höchstens zwei Zeilen, auf jedem iPhone mindestens 12 pt.
    func testKurzeFehlerPassenInZweiZeilen() throws {
        let fehler: [TVError] = [.unsupportedKey, .denied, .timeout, .protocolError("x")]
        for code in AppLang.codes {
            let b = try texte(code)
            for e in fehler {
                XCTAssertFalse(e.isLong)
                let s = b.localizedString(forKey: e.messageKey, value: "FEHLT", table: nil)
                XCTAssertNotEqual(s, "FEHLT", code)
                for (w, h, top) in Self.schirme { for large in [false, true] {
                    let l = PultLayout(size: CGSize(width: w, height: h), safeTop: top, large: large), punkte = PultMiddle.faultSize(s, l), was = "\(code) \(w) \(large) „\(s)“"
                    XCTAssertGreaterThanOrEqual(punkte, 12, was)
                    let font = UIFont.systemFont(ofSize: punkte, weight: .medium)
                    let hoch: CGFloat = (s as NSString).boundingRect(with: CGSize(width: l.state.width, height: 500), options: [.usesLineFragmentOrigin], attributes: [.font: font], context: nil).height
                    XCTAssertLessThanOrEqual(hoch, min(l.state.height, 2 * font.lineHeight) + 1, was)
                } }
            }
        }
        for e in [TVError.noField, .unsupportedModel, .powerOff] { XCTAssertTrue(e.isLong) }
    }

    func testAlleSaetzeSindDa() {
        let fehler: [TVError] = [.noTV, .notReachable, .denied, .needsPairing, .unsupportedKey, .unsupportedModel, .noField, .powerOff, .timeout, .protocolError("")]
        let keys = fehler.map(\.messageKey) + AppNav.shortcuts(for: .lg).map(\.titleKey) + TVBrand.allCases.flatMap(Guide.steps)
            + ["check.wifi.off", "check.wifi.other", "check.reach.fail", "check.allow.fail", "check.allow.try", "check.try", "check.unsure", "key.sound", "check.allow.pending", "check.speed.slow",
               "a11y.ok", "a11y.warn", "a11y.fail", "a11y.pending", "ds.device.3", "me.free", "ds.device.4", "ds.device.5", "q.brand.google", "conf.high", "conf.mid", "conf.low"]
        for k in keys { XCTAssertNotEqual(T(k), k) }
    }

    /// Wir speichern das Foto nicht, der KI-Dienst kann es kurz vorhalten: In jeder Sprache sagen alle Stellen beides.
    func testDatenschutzWidersprichtSichNicht() throws {
        for code in AppLang.codes {
            let b = try texte(code)
            let t = { (k: String) in b.localizedString(forKey: k, value: "FEHLT", table: nil) }
            // Der Satzteil nach dem letzten Strichpunkt nennt den Dienst, der davor uns.
            let kern = try XCTUnwrap(t("label.privacy").components(separatedBy: ". ").last, code)
            XCTAssertTrue(kern.contains(";") || kern.contains(" ;"), code)
            XCTAssertTrue(t("ds.sent.1").hasSuffix(kern), "\(code) „Was Zapuno speichert“")
            let kamera = b.localizedString(forKey: "NSCameraUsageDescription", value: "FEHLT", table: "InfoPlist")
            XCTAssertTrue(kamera.hasSuffix(kern), "\(code) Kamera-Abfrage")
        }
    }

    /// Q1: Mit dem Foto gehen Sprache, Land und eine Kennung hinaus. Zustimmung, Kamera und „Was Zapuno speichert“ nennen alles
    /// und behaupten nie, es sei „nur“ das Foto.
    func testVorDemFotoStehtAllesWasGesendetWird() throws {
        let nur = ["de": "nur", "en": "only", "fr": "seul", "es": "solo", "it": "solo", "pt": "só", "nl": "alleen", "pl": "tylko"]
        let teile = ["de": ["Foto", "Sprache", "Land", "Kennung"], "en": ["photo", "language", "country", "random ID"], "fr": ["photo", "langue", "pays", "identifiant"],
                     "es": ["foto", "idioma", "país", "identificador"], "it": ["foto", "lingua", "Paese", "codice casuale"], "pt": ["foto", "idioma", "país", "identificador"],
                     "nl": ["foto", "taal", "land", "willekeurige code"], "pl": ["zdjęcie", "język", "kraj", "identyfikator"]]
        for code in AppLang.codes {
            let b = try texte(code)
            let t = { (k: String) in b.localizedString(forKey: k, value: "FEHLT", table: nil) }
            for k in ["ai.1", "label.privacy"] {
                let worte = t(k).lowercased().split { !$0.isLetter }.map(String.init), verboten = try XCTUnwrap(nur[code])
                // „seul“ auch als „seule“, „seulement“, „solo“ auch als „sola“, „solamente“.
                XCTAssertFalse(worte.contains { $0.hasPrefix(verboten) && $0.count <= verboten.count + 5 }, "\(code) \(k): „\(t(k))“")
                XCTAssertFalse(worte.contains { ["uniquement", "apenas", "somente", "solamente", "soltanto", "enkel", "wyłącznie"].contains($0) }, "\(code) \(k)")
            }
            let kamera = b.localizedString(forKey: "NSCameraUsageDescription", value: "FEHLT", table: "InfoPlist")
            for satz in [t("ai.1"), t("label.privacy"), t("ds.sent.1")] { for teil in try XCTUnwrap(teile[code]) { XCTAssertTrue(satz.contains(teil), "\(code) „\(teil)“ fehlt: \(satz)") } }
            // Das Foto selbst steht dort am Satzanfang, je Sprache groß oder klein.
            for teil in try XCTUnwrap(teile[code]).dropFirst() { XCTAssertTrue(kamera.contains(teil), "\(code) „\(teil)“ fehlt: \(kamera)") }
        }
        XCTAssertEqual(AppRecipe.labelScan.capturePrivacyLine, T("label.privacy"))
    }

    /// Runde 10, 5: Ausgeschaltet gehört der Platz von „Stumm“ dem Satz. Er passt in jeder Sprache und auf jedem iPhone ganz zwischen
    /// Füßchen und Unterkante der Säulen, höchstens dreizeilig, ohne ein Wort zu trennen. E5: Auf 320 pt und bei größter Schrift
    /// ein kürzerer Satz in höchstens zwei Zeilen.
    func testEinschaltSatzPasst() throws {
        for code in AppLang.codes {
            let b = try texte(code)
            for (w, h, top) in Self.schirme { for large in [false, true] {
                let l = PultLayout(size: CGSize(width: w, height: h), safeTop: top, large: large), was = "\(code) \(w)x\(h) \(large)"
                let eng = large || w < 360, zeilen: CGFloat = eng ? 2 : 3
                XCTAssertEqual(PultMiddle.isTight(l), eng, was)
                let s = b.localizedString(forKey: eng ? "tv.turnOn.short" : "tv.turnOn", value: "FEHLT", table: nil)
                XCTAssertNotEqual(s, "FEHLT", code)
                let punkte = PultMiddle.turnOnSize(s, l), font = UIFont.systemFont(ofSize: punkte, weight: .semibold)
                XCTAssertGreaterThanOrEqual(punkte, 13, was)
                XCTAssertGreaterThanOrEqual(l.say.minY, l.tv.maxY + 0.1 * l.tv.height + 12, was)
                XCTAssertEqual(l.say.maxY, l.volume.maxY, accuracy: 0.01, was)
                XCTAssertTrue(l.say.minX > l.channel.maxX && l.say.maxX < l.volume.minX, was)
                let box = CGSize(width: l.say.width - 4, height: 500)
                let hoch = (s as NSString).boundingRect(with: box, options: [.usesLineFragmentOrigin], attributes: [.font: font], context: nil).height
                XCTAssertLessThanOrEqual(hoch, min(l.say.height, zeilen * font.lineHeight) + 1, was)
                for wort in s.split(separator: " ").map(String.init) { XCTAssertLessThanOrEqual(Fit.width(wort, punkte), l.say.width - 3.5, "\(was) „\(wort)“") }
            } }
        }
    }

    private static let schirme: [(CGFloat, CGFloat, CGFloat)] = [(320, 568, 20), (320, 693, 44), (375, 667, 20), (375, 812, 50), (393, 852, 59), (402, 874, 62), (440, 956, 62)]

    /// Runde 10, 1: Über dem Rahmen steht ein kurzer Satz, darunter und unten je eine Zeile, die ganz zu lesen ist.
    func testKameraSaetzePassen() throws {
        for code in AppLang.codes {
            let b = try texte(code)
            let t = { (k: String) in b.localizedString(forKey: k, value: "FEHLT", table: nil) }
            let gesendet = String(format: t("cam.sent"), "Anthropic")
            for (w, h, top) in Self.schirme { for large in [false, true] {
                let was = "\(code) \(w)x\(h) \(large)", satz = LabelCameraView.sentence(t("label.title"), in: w - 48, large: large)
                XCTAssertLessThanOrEqual(satz.lines.count, 2, was)
                XCTAssertGreaterThanOrEqual(satz.size, large ? 22 : 17, was)
                // Beim Laden steht dort dieser Satz, in einer Zeile, höchstens auf 70 % verkleinert.
                XCTAssertNotEqual(t("cam.loading"), "FEHLT", code)
                XCTAssertLessThanOrEqual(Fit.width(t("cam.loading"), satz.size * 0.7), w - 48, was)
                for z in satz.lines { XCTAssertLessThanOrEqual(Fit.width(z, satz.size), w - 48, "\(was) „\(z)“") }
                let l = CameraLayout(size: CGSize(width: w, height: h), safeTop: top, safeBottom: h > 700 ? 34 : 0, sentence: satz.height)
                XCTAssertGreaterThanOrEqual(l.frame.width, 0.8 * w, "\(was): groß genug, um das Schild zu treffen")
                XCTAssertLessThanOrEqual(Fit.width(t("cam.far"), (large ? 21 : 16) * 0.7), l.hint.width - 8, was)
                XCTAssertLessThanOrEqual(Fit.width(gesendet, (large ? 20 : 15) * 0.7, .medium), l.data.width - 8, was)
            } }
        }
    }

    /// Runde 10, 1: Der Datenhinweis ist kurz zu sehen und mit einem Tipp im vollen Wortlaut da, der Tipp zur alten Fernbedienung ebenso.
    func testKameraBlaetterSagenAlles() {
        XCTAssertEqual(LabelCameraView.text(.data), T("label.privacy"))
        XCTAssertTrue(LabelCameraView.text(.far).contains(T("label.tip")))
        XCTAssertTrue(LabelCameraView.text(.far).contains(T("cam.tilt")))
        XCTAssertTrue(T("cam.sent", "OpenAI").contains("OpenAI"))
        XCTAssertFalse(AppRecipe.labelScan.checksPhotoQuality, "prüft die App selbst, sonst öffnete der Kern seine Kamera")
    }

    /// Runde 10, 4: Titel und Vorgabetext sind in jeder Sprache ganz zu lesen, auch in 320 pt und bei größter Schrift.
    func testTippenUndWischenPasst() throws {
        for code in AppLang.codes {
            let b = try texte(code)
            let t = { (k: String) in b.localizedString(forKey: k, value: "FEHLT", table: nil) }
            for w in [CGFloat(320), 375, 393, 440] {
                XCTAssertLessThanOrEqual(Fit.width(t("key.keyboard"), 23), w - 90, "\(code) \(w)")
                // Auf 320 pt wächst der Titel nur bis 28.
                XCTAssertLessThanOrEqual(Fit.width(t("key.keyboard"), w < 360 ? 28 : 44), w - 90, "\(code) \(w)")
                XCTAssertGreaterThanOrEqual(PageHead.single(t("key.keyboard"), 44, screen: w), w < 360 ? 28 : 44, "\(code) \(w): eine Zeile in voller Größe")
                for large in [false, true] {
                    let look = KeyboardView.placeholder(t("kb.placeholder"), screen: w, large: large), was = "\(code) \(w) \(large) \(look)"
                    let platz = w - 48 - 72 - 36 - 26 - 8, font = UIFont.systemFont(ofSize: look.size, weight: .medium)
                    XCTAssertGreaterThanOrEqual(look.size, 15, was)
                    XCTAssertLessThanOrEqual(look.size, 28, was)
                    let hoch = (t("kb.placeholder") as NSString).boundingRect(with: CGSize(width: platz, height: 500), options: [.usesLineFragmentOrigin], attributes: [.font: font], context: nil).height
                    XCTAssertLessThanOrEqual(hoch, CGFloat(look.lines) * font.lineHeight + 1, was)
                }
            }
        }
        // Plus und Minus lassen der Zahl Platz; am Pegel vorbei: `testPegelBeruehrtKeinZeichen`.
        for hoch in stride(from: CGFloat(235), through: 640, by: 5) {
            let rand = KeyboardView.arrowEdge(hoch)
            XCTAssertGreaterThanOrEqual(hoch / 2 - rand - 16, 36, "\(hoch)")
        }
    }

    /// E5: Der Preis steht auf der Begrüßung ganz da, in jeder Sprache höchstens vier Zeilen hoch, auch auf 320 pt in größter Schrift, und nennt
    /// nur, was der App Store meldet.
    func testPreisStehtGanzAufDerBegruessung() throws {
        XCTAssertEqual(WelcomePrice.text(once: "19,99 €", year: "4,99 €"), T("q.price", "19,99 €", "4,99 €"))
        for (einmal, jahr) in [(nil, nil), ("19,99 €", nil), (nil, "4,99 €")] as [(String?, String?)] { XCTAssertEqual(WelcomePrice.text(once: einmal, year: jahr), T("q.price.open")) }
        XCTAssertEqual(WelcomePrice.points(14), 14)
        XCTAssertEqual(WelcomePrice.points(30.8), 20)
        for code in AppLang.codes {
            let b = try texte(code)
            let satz = String(format: b.localizedString(forKey: "q.price", value: "FEHLT", table: nil), "19,99 €", "4,99 €")
            for s in [satz, b.localizedString(forKey: "q.price.open", value: "FEHLT", table: nil)] { for (punkte, zeilen) in [(CGFloat(14), 3), (20, 4)] {
                XCTAssertFalse(s.contains("FEHLT"), code)
                let font = UIFont.systemFont(ofSize: punkte)
                let hoch = (s as NSString).boundingRect(with: CGSize(width: 272, height: 500), options: [.usesLineFragmentOrigin], attributes: [.font: font], context: nil).height
                XCTAssertLessThanOrEqual(hoch, CGFloat(zeilen) * font.lineHeight + 1, "\(code) \(punkte)")
            } }
        }
    }

    /// E4: Die Rückfrage nach der neuen Adresse: ein kurzer Satz (auf jedem iPhone höchstens zwei Zeilen), und beide Antworten sind da.
    func testNeueAdresseIstKurz() throws {
        for code in AppLang.codes {
            let b = try texte(code)
            let t = { (k: String) in b.localizedString(forKey: k, value: "FEHLT", table: nil) }
            for k in ["devices.ask.title", "devices.ask.body", "devices.ask.yes", "devices.ask.no"] { XCTAssertNotEqual(t(k), "FEHLT", code) }
            let satz = t("devices.ask.body"), font = UIFont.systemFont(ofSize: 17)
            XCTAssertEqual(satz.filter { $0 == "." }.count, 1, "\(code): ein Satz")
            for w in [CGFloat(320), 402] {
                let hoch = (satz as NSString).boundingRect(with: CGSize(width: w - 48, height: 500), options: [.usesLineFragmentOrigin], attributes: [.font: font], context: nil).height
                XCTAssertLessThanOrEqual(hoch, (w < 360 ? 3 : 2) * font.lineHeight + 1, "\(code) \(w)")
            }
        }
    }

    /// E5: Größte Schrift auf niedrigen iPhones: Unter dem Kaufknopf bleiben mindestens 12 pt, und der Fuß wird nicht höher.
    func testKaufknopfHaeltAbstand() {
        for schmal in [false, true] {
            let fuss = FullView.foot(narrow: schmal, endsLow: true)
            XCTAssertGreaterThanOrEqual(fuss.below, 12)
            XCTAssertGreaterThanOrEqual(fuss.button, 44)
            XCTAssertLessThanOrEqual(10 + fuss.button + fuss.below, 74)
        }
    }

    /// Runde 10, 2: Solange gesucht wird, sagt der Titel genau das, in einer Zeile.
    func testSuchTitelPasst() throws {
        for code in AppLang.codes {
            let b = try texte(code)
            for (k, platz, groesse) in [("search.title", 270, 26), ("search.title", 325, 32), ("search.stopped", 270, 26), ("search.stopped", 325, 32), ("devices.found", 270, 26)] as [(String, CGFloat, CGFloat)] {
                let s = b.localizedString(forKey: k, value: "FEHLT", table: nil)
                XCTAssertNotEqual(s, "FEHLT", "\(code) \(k)")
                XCTAssertLessThanOrEqual(Fit.width(s, Fit.size([s], in: platz, groesse)), platz + 0.5, "\(code) „\(s)“")
            }
        }
    }

    /// Runde 10, 7: Die Tastatur der Adresse hat einen Punkt und kein Komma; ein eingefügtes Komma wird still zum Punkt.
    func testAdresseMitPunkttaste() {
        XCTAssertEqual(Set(AddressPad.rows.flatMap { $0 }), Set((0...9).map(String.init) + [".", ""]))
        var text = "", an = true
        let feld = AddressField(text: Binding(get: { text }, set: { text = $0 }), isActive: Binding(get: { an }, set: { an = $0 }), points: 22, label: "", example: "", onSubmit: {})
        let c = feld.makeCoordinator(), f = PadTextField()
        f.text = "192,168,178,40"
        c.changed(f)
        XCTAssertEqual(f.text, "192.168.178.40")
        XCTAssertEqual(text, "192.168.178.40")
    }

    /// D1: Auf der Tafel steht der Satz frei an der Stelle der Taste, höchstens zweizeilig, auf jedem iPhone.
    func testEinschaltSatzAufDerTafel() throws {
        for code in AppLang.codes {
            let s = try texte(code).localizedString(forKey: "tafel.turnOn", value: "FEHLT", table: nil)
            XCTAssertNotEqual(s, "FEHLT", code)
            for (w, h, top) in [(320, 568, 20), (320, 693, 44), (375, 667, 20), (375, 812, 50), (393, 852, 59), (440, 956, 62)] as [(CGFloat, CGFloat, CGFloat)] { for large in [false, true] {
                let box = TafelLayout(size: CGSize(width: w, height: h), safeTop: top, large: large).power.size
                let look = TurnOnBox.fit(s, in: box, large: large), was = "\(code) \(w)x\(h) \(large)"
                XCTAssertLessThanOrEqual(look.lines.count, 2, was)
                XCTAssertGreaterThanOrEqual(look.size, 16, was)
                XCTAssertLessThanOrEqual(CGFloat(look.lines.count) * look.size * 1.2, box.height, was)
                for z in look.lines { XCTAssertLessThanOrEqual(Fit.width(z, look.size), box.width - 47, was) }
            } }
        }
    }

    /// E2: „Stumm“, „Ton einschalten“ und „Ton ein / aus“ passen in jeder Sprache an dieselbe Stelle neben oder unter dem Fernseher.
    func testTonUndHinweiseAufDerTafel() throws {
        for code in AppLang.codes {
            let b = try texte(code)
            let t = { (k: String) in b.localizedString(forKey: k, value: "FEHLT", table: nil) }
            for (w, h, top) in [(320, 568, 20), (320, 693, 44), (375, 667, 20), (375, 812, 50), (393, 852, 59), (440, 956, 62)] as [(CGFloat, CGFloat, CGFloat)] { for large in [false, true] {
                let l = TafelLayout(size: CGSize(width: w, height: h), safeTop: top, large: large), was = "\(code) \(w)x\(h) \(large)"
                XCTAssertGreaterThanOrEqual(l.mute.height, 44, was)
                for k in ["key.mute", "key.unmute", "key.sound"] {
                    let punkte = TafelMute.points(t(k), in: l.mute.width, large: large)
                    XCTAssertGreaterThanOrEqual(punkte, 15, "\(was) \(k)")
                    // Rand 12 je Seite, Zeichen 26, Abstand 8.
                    XCTAssertLessThanOrEqual(Fit.width(t(k), punkte) + 58, l.mute.width + 0.5, "\(was) \(k)")
                }
            } }
        }
    }

    /// Runde 9, S1: In der Kamera steht genau ein Satz, und er nennt den Ort und die alte Fernbedienung.
    func testKameraSagtWoDasSchildIst() throws {
        XCTAssertEqual(AppRecipe.labelScan.tips, [T("label.tip")])
        let fernbedienung = ["de": "Fernbedienung", "en": "remote", "fr": "télécommande", "es": "mando", "it": "telecomando", "pt": "comando", "nl": "afstandsbediening", "pl": "pilota"]
        for code in AppLang.codes {
            let s = try texte(code).localizedString(forKey: "label.tip", value: "FEHLT", table: nil)
            XCTAssertTrue(s.contains(try XCTUnwrap(fernbedienung[code])), "\(code) „\(s)“")
            XCTAssertEqual(s.filter { $0 == "." }.count, 1, "\(code): ein Satz")
        }
    }

    /// D3: Namen reißen nicht, Angaben brechen nur zwischen zwei Angaben um, und im kleinen Fernseher passt jedes Wort.
    func testZeileEinesFernsehers() {
        for (w, narrow) in [(320, true), (375, false), (393, false), (440, false)] as [(CGFloat, Bool)] {
            let room = DeviceLineMetrics.room(w, narrow: narrow, large: false)
            for name in ["Wohnzimmer", "Schlafzimmer"] {
                let s = Fit.size([name], in: room, 26, least: 0.6)
                XCTAssertLessThanOrEqual(Fit.width(name, s), room + 0.5, "\(name) \(w)")
                XCTAssertGreaterThanOrEqual(s, 16)
            }
            let alle = [["LG", "OLED65C36LC", "2023"], ["Samsung", "GQ43Q60", "2022"], ["Roku"], ["Philips", "42PFL"]]
            let look = DetailLines.fit(alle, in: room, 15)
            XCTAssertGreaterThanOrEqual(look.size, 13.5)
            for d in alle { for z in look.split.text(d).components(separatedBy: "\n") {
                XCTAssertLessThanOrEqual(Fit.width(z, look.size, .regular), room + 0.5, "\(z) \(w)")
                XCTAssertFalse(z.isEmpty || z.hasSuffix("·"))
            } }
        }
        for wort in ["ARD", "Aus", "Netflix", "ARD Mediathek", "Dokumentation", "Prime Video", "Wyłącz", "Ein / Aus", "1234"] {
            let look = ListTV.fit(wort)
            for z in look.lines { XCTAssertLessThanOrEqual(Fit.width(z, look.size), ListTV.size.width - 9, wort) }
            XCTAssertLessThanOrEqual(CGFloat(look.lines.count) * look.size * 1.2, ListTV.size.height, wort)
        }
    }

    /// Bezahlseite: Neben jedem Preis steht der ganze Hinweis, in jeder Sprache und auf jedem iPhone.
    func testHinweisNebenDemPreisPasst() throws {
        for code in AppLang.codes {
            let b = try texte(code)
            let t = { (k: String) in b.localizedString(forKey: k, value: "FEHLT", table: nil) }
            for (preis, zeit, satz) in [("19,99 €", "plus.per.once", "plus.once.note"), ("4,99 €", "plus.per.year", "plus.year.note")] {
                for w in [CGFloat(320), 375, 393, 440] {
                    let room = PriceSide.room(preis, t(zeit), screen: w), look = PriceSide.fit(t(satz), in: room, 15), was = "\(code) \(w) \(look.lines)"
                    XCTAssertLessThanOrEqual(look.lines.count, 2, was)
                    XCTAssertGreaterThanOrEqual(look.size, 11, was)
                    for z in look.lines { XCTAssertLessThanOrEqual(Fit.width(z, look.size, .regular), room + 0.5, was) }
                }
            }
        }
    }

    /// „LG webOS“ nennt die Marke schon: Sie steht nicht noch einmal daneben.
    func testNameNenntDieMarkeNurEinmal() {
        let t = { (name: String, b: TVBrand) in FoundTV(host: "h", brand: b, name: name, model: "").title }
        XCTAssertEqual(t("LG webOS", .lg), ["LG webOS"])
        XCTAssertEqual(t("Google TV", .androidTV), ["Google TV"])
        XCTAssertEqual(t("Wohnzimmer", .lg), ["Wohnzimmer", "LG"])
        XCTAssertEqual(t("", .roku), ["Roku"])
    }

    /// D6: Der Name des Kaufs reißt nur, wo er allein breiter als die Zeile wäre; Angaben tragen bei großer Schrift keinen Punkt am Rand.
    func testNamenUndPunkte() throws {
        for code in AppLang.codes {
            let b = try texte(code)
            XCTAssertTrue(b.localizedString(forKey: "welcome.brands", value: "", table: nil).contains("Google\u{A0}TV"), code)
            for k in ["paywall.headline", "me.see", "plus.buy.once"] {
                XCTAssertTrue(b.localizedString(forKey: k, value: "", table: nil).contains("Zapuno\u{A0}"), "\(code) \(k)")
            }
        }
        XCTAssertEqual(Fit.name("Zapuno\u{A0}Voll ansehen", 37, in: 300), "Zapuno\u{A0}Voll ansehen")
        XCTAssertEqual(Fit.name("Zapuno\u{A0}Voll ansehen", 37, in: 120), "Zapuno Voll ansehen")
        let d = TVDevice(name: "Wohnzimmer", brand: .lg, host: "192.0.2.1", model: "OLED65C3", year: 2023)
        XCTAssertEqual(dotted(d.details, large: false), "LG · OLED65C3 · 2023")
        XCTAssertEqual(dotted(d.details, large: true), "LG\nOLED65C3\n2023")
        XCTAssertEqual(dotted(["", "Roku"], large: false), "Roku")
    }

    func testZeilenImFernseher() {
        XCTAssertEqual(EchoText("ARD", size: 40), EchoText("ARD", size: 40))
        XCTAssertEqual(EchoText("ARD", size: 40).size, 40)
        XCTAssertEqual(EchoText("ARD Mediathek", size: 40).lines, ["ARD", "Mediathek"])
        XCTAssertEqual(EchoText("ARD Mediathek", size: 40).size, 21)
        XCTAssertEqual(EchoText("Sender vor", size: 40).lines, ["Sender", "vor"])
        XCTAssertEqual(EchoText("Sender vor", size: 40).size, 24)
        XCTAssertEqual(EchoText("Dokumentation", size: 40).lines, ["Dokumentation"], "ein Wort wird nie getrennt")
        // Große Bühne auf „Apps“: eine Zeile in 28 pt; nur sehr lange Namen brechen um.
        XCTAssertEqual(EchoText("Prime Video", width: 204).lines, ["Prime Video"])
        XCTAssertEqual(EchoText("Prime Video", width: 204).size, 28)
        XCTAssertEqual(EchoText("Google Play Filme & Serien", width: 204).lines.count, 2)
    }
}

final class SchiebenTests: XCTestCase {
    func testSechzehnPunktSindEinSchritt() {
        var s = SlideSteps(start: 1)
        XCTAssertEqual(s.move(10), 0, "Wackeln beim Tippen zählt nicht")
        XCTAssertEqual(s.move(17), 0, "der erste Schritt kam schon beim Berühren")
        XCTAssertEqual(s.move(50), 2)
        XCTAssertEqual(s.move(33), -1)
    }

    func testGegenrichtungGleichtDenErstenSchrittAus() {
        var s = SlideSteps(start: -1)
        XCTAssertEqual(s.move(16), 2, "unten angefasst, nach oben geschoben: am Ende ein Schritt lauter")
    }

    func testNachFesthaltenZaehltEsAbHier() {
        var s = SlideSteps(start: 1)
        s.held()
        XCTAssertEqual(s.move(16), 0)
        XCTAssertEqual(s.move(32), 1)
    }
}

/// Was die App weiß und was sie nur gesendet hat.
@MainActor
final class EhrlichTests: XCTestCase {
    private func pult(_ brand: TVBrand) -> (TVStore, Mitschrift) {
        let d = TVDevice(name: "Wohnzimmer", brand: brand, host: "192.0.2.1"), c = Mitschrift(d)
        let s = TVStore(defaults: eigene()) { _ in c }
        s.search = { _ in [] }
        s.add(d)
        return (s, c)
    }

    private func aus(_ c: Mitschrift) -> Int { c.keys.filter { $0 == .power }.count }

    /// „Aus“ wird nie dauerhaft wirkungslos: Ausgeschaltet gibt es keine Taste „Ein“, die nicht hält, was sie sagt. Die erste angenommene
    /// Taste bringt das volle Pult zurück, auch wenn der Fernseher nie sagt, ob er an ist.
    func testAusWirktImmerWieder() async throws {
        let (s, c) = pult(.lg)
        s.press(.volumeUp)
        try await warte { await s.volume?.level == 18 }
        s.press(.power)
        try await warte { await s.echo == .off }
        XCTAssertNil(s.volume, "die Zahl ist weg")
        XCTAssertTrue(s.isOff)
        XCTAssertFalse(s.isLit, "das Pult ist grau")
        XCTAssertTrue(s.needsTurnOn, "ein Satz statt einer Taste, die nichts kann")
        XCTAssertFalse(s.turnsOn)
        await s.refreshVolume()
        XCTAssertNil(s.volume, "auch eine späte Meldung bringt sie nicht zurück")
        // Der Finger war schneller als das Bild: Die Taste ist gerade erst verschwunden.
        s.press(.power)
        XCTAssertNil(s.sheet, "kein Blatt mehr")
        XCTAssertEqual(s.said, T("tv.turnOn"), "VoiceOver sagt, was hilft")
        XCTAssertFalse(s.isLit)
        try await Task.sleep(nanoseconds: 300_000_000)
        XCTAssertEqual(aus(c), 1, "nichts gesendet")
        s.press(.up)
        try await warte { await s.isLit }
        XCTAssertFalse(s.needsTurnOn)
        XCTAssertEqual(s.powerTitle, T("key.power"))
        s.press(.power)
        try await warte { c.keys.filter { $0 == .power }.count == 2 }
        XCTAssertNil(s.sheet)
    }

    /// Abends aus, später mit der Original-Fernbedienung ein, die App blieb offen.
    func testAusGiltNurKurz() async throws {
        let (s, c) = pult(.lg)
        s.offHold = 0.3
        s.press(.power)
        try await warte { await s.isOff }
        try await warte { await !s.isOff }
        XCTAssertFalse(s.sentOff)
        s.press(.power)
        try await warte { c.keys.filter { $0 == .power }.count == 2 }
        XCTAssertNil(s.sheet)
    }

    func testAndereTasteUndRueckkehrHebenAusAuf() async throws {
        let (s, c) = pult(.philips)
        s.press(.power)
        try await warte { await s.isOff }
        s.press(.home)
        try await warte { await !s.isOff }
        XCTAssertTrue(s.isLit)
        s.press(.power)
        try await warte { await s.isOff }
        s.pause()
        await s.resume()
        XCTAssertFalse(s.isOff)
        s.press(.power)
        try await warte { c.keys.filter { $0 == .power }.count == 3 }
        XCTAssertNil(s.sheet)
    }

    /// Marken, deren Taste umschaltet: Ein zweiter Druck gleich danach schaltete den Fernseher wieder ein.
    func testUmschaltendeMarkeGehtNichtVersehentlichWiederAn() async throws {
        for b in [TVBrand.samsung, .sony, .roku, .androidTV] {
            let (s, c) = pult(b), t = Date()
            s.press(.power, now: t)
            s.press(.power, now: t.addingTimeInterval(1))
            try await warte { !c.keys.isEmpty }
            try await Task.sleep(nanoseconds: 300_000_000)
            XCTAssertEqual(c.keys, [.power], b.rawValue)
            // Die 3 s zählen ab dem Senden, nicht ab dem Druck.
            s.press(.power, now: Date().addingTimeInterval(4))
            try await warte { c.keys == [.power, .power] }
            XCTAssertNil(s.sheet)
            // „Ein / Aus“: Zapuno weiß nicht, ob er an- oder ausging.
            try await warte { await s.shown == T("tafel.power") }
            XCTAssertTrue(s.isLit)
            // Kam sie nicht an, zählt der nächste Druck sofort.
            c.fehler = .timeout
            let spaeter = Date().addingTimeInterval(8)
            s.press(.power, now: spaeter)
            try await warte { await s.sheet == .error(.powerOff) }
            c.fehler = nil
            s.press(.power, now: spaeter.addingTimeInterval(0.5))
            try await warte { c.keys.count == 3 }
        }
    }

    func testScheitertAusGiltEsNichtAlsAus() async throws {
        let (s, c) = pult(.philips)
        c.fehler = .notReachable
        s.press(.power)
        try await warte { await s.sheet == .error(.powerOff) }
        XCTAssertFalse(s.sentOff)
        XCTAssertNil(s.echo, "kein Echo, wenn nichts ankam")
        XCTAssertEqual(s.link, .silent)
    }

    /// „Aus“ blieb ohne Antwort, und er ging doch noch aus: Der Fehler bleibt nicht stehen.
    func testSpaetesAusNimmtDenFehlerWeg() async throws {
        let (s, c) = pult(.philips)
        s.isOpen = { _ in true }
        s.offHold = 0.6
        c.fehler = .timeout
        s.press(.power)
        try await warte { await s.sheet == .error(.powerOff) }
        c.an = false
        try await warte { await s.isOff }
        XCTAssertNil(s.sheet)
    }

    func testTonAnNurWennGemeldet() async throws {
        let (s, c) = pult(.lg)
        c.stand = TVVolume(level: 18, max: 100, muted: true)
        s.press(.mute)
        try await warte { await s.volume?.muted == true }
        XCTAssertEqual(s.shown, T("key.mute"))
        let (r, stumm) = pult(.roku)
        stumm.stand = nil
        r.press(.mute)
        try await warte { await r.shown == T("key.mute") }
        XCTAssertNil(r.volume)
    }

    func testFehlerJeArt() async throws {
        let (s, c) = pult(.lg)
        c.fehler = .unsupportedKey
        s.press(.red)
        try await warte { await s.note == .unsupportedKey }
        XCTAssertEqual(s.link, .ready, "eine unbekannte Taste ist keine Störung")
        try await warte { await s.note == nil }
        c.fehler = .needsPairing
        s.press(.ok)
        try await warte { await s.link == .unpaired }
        XCTAssertNil(s.note)
        c.fehler = nil
        s.press(.ok)
        try await warte { await s.link == .ready }
        // LG lehnt einen Befehl ab, Samsung und Sony die ganze Verbindung.
        XCTAssertFalse(TVBrand.lg.asksPairing(after: .denied))
        XCTAssertTrue(TVBrand.samsung.asksPairing(after: .denied))
        XCTAssertTrue(TVBrand.sony.asksPairing(after: .denied))
    }

    /// S1: ohne Fernseher nie „nicht mehr gekoppelt“.
    func testOhneFernseher() async {
        let s = TVStore(defaults: eigene())
        s.press(.ok)
        XCTAssertEqual(s.lastError, .noTV)
        XCTAssertFalse(s.unpaired)
        let apps = await s.apps()
        XCTAssertEqual(apps, .failure(.noTV))
    }

    func testAbspielenKannAnhalten() {
        // Ein Befehl, der umschaltet …
        for b in [TVBrand.roku, .philips, .androidTV] { XCTAssertTrue(b.playToggles, b.rawValue); XCTAssertEqual(b.word(.play), T("key.play")) }
        XCTAssertEqual(Keymap.philips(.play), "PlayPause")
        XCTAssertEqual(Keymap.androidTV(.play), 85)
        XCTAssertEqual(Keymap.roku(.play), "Play")
        // … oder zwei getrennte Tasten, die genau das tun, was darauf steht.
        for b in [TVBrand.samsung, .lg, .sony] { XCTAssertFalse(b.playToggles, b.rawValue); XCTAssertEqual(b.word(.play), T("kb.play")) }
        XCTAssertEqual(Keymap.samsung(.pause), "KEY_PAUSE")
        XCTAssertEqual(Keymap.lgButton(.pause), "PAUSE")
        XCTAssertNotEqual(Keymap.sony(.pause), Keymap.sony(.play))
    }

    func testTastenSagenWasSieTun() {
        XCTAssertEqual(TVBrand.roku.word(.source), "HDMI 1")
        XCTAssertEqual(TVBrand.lg.word(.source), T("key.source"))
        XCTAssertEqual(TVBrand.lg.word(.power), T("key.power"))
        XCTAssertEqual(TVBrand.philips.word(.power), T("key.power"))
        XCTAssertEqual(TVBrand.sony.word(.power), T("tafel.power"))
        XCTAssertFalse(TVBrand.roku.hasColors)
        // Roku kennt keine Sendernummern: keine Ziffern, keine Lieblingssender.
        XCTAssertEqual(TVBrand.allCases.filter { !$0.hasDigits }, [.roku])
    }

    /// Der Name des Senders steht erst da, wenn alle Ziffern und OK angekommen sind.
    func testLieblingssenderErstWennAllesAnkam() async throws {
        let (s, c) = pult(.samsung)
        s.tune("12", name: "ARD")
        try await warte { c.keys.count == 1 }
        XCTAssertNil(s.shown)
        try await warte { await s.shown == "ARD" }
        XCTAssertEqual(c.keys, [.digit1, .digit2, .ok])
        XCTAssertEqual(s.tint, .channel)
        let (r, streikt) = pult(.lg)
        streikt.fehler = .unsupportedKey
        r.tune("12", name: "ARD")
        try await warte { await r.note == .unsupportedKey }
        streikt.fehler = nil
        try await Task.sleep(nanoseconds: 800_000_000)
        XCTAssertEqual(streikt.keys, [], "kein halber Sender")
        XCTAssertNil(r.shown)
    }

    /// Im Hintergrund endet alles: Wartendes, Festgehaltenes und Schieben kommen nach der Rückkehr nicht mehr an.
    func testNachDemHintergrundKommtNichtsNach() async throws {
        let (s, c) = pult(.roku)
        c.tor = Schalter()
        s.press(.ok)
        s.press(.home)
        s.slide(6)
        try await warte { c.begonnen == 1 }
        s.pause()
        s.press(.volumeUp, again: true)
        XCTAssertEqual(s.owed, 0)
        await s.resume()
        c.tor = nil
        try await Task.sleep(nanoseconds: 1_500_000_000)
        XCTAssertFalse(c.keys.contains(.home))
        XCTAssertFalse(c.keys.contains(.volumeUp))
        XCTAssertNil(s.sheet)
        XCTAssertNil(s.note, "keine Fehlermeldung für etwas, das niemand mehr erwartet")
        s.press(.back)
        try await warte { c.keys.contains(.back) }
    }

    /// 16 pt = ein Schritt, auch wenn der Finger schneller ist als der Fernseher.
    func testSchnellesSchiebenVerliertKeinenSchritt() async throws {
        let (s, c) = pult(.lg)
        c.bremse = 0.03
        s.slide(10)
        try await warte { c.keys.count == 10 }
        XCTAssertEqual(Set(c.keys), [.volumeUp])
        // Losgelassen: Was noch offen ist, verfällt (höchstens drei sind schon unterwegs).
        s.slide(-10)
        s.endSlide()
        try await Task.sleep(nanoseconds: 500_000_000)
        XCTAssertLessThanOrEqual(c.keys.filter { $0 == .volumeDown }.count, 3)
    }

    func testAntwortHatDieFarbeDerTaste() async throws {
        let (s, _) = pult(.lg)
        for (key, farbe) in [(TVKey.channelUp, TVStore.Tint.channel), (.volumeUp, .tone), (.left, .steer), (.digit4, .steer)] {
            s.press(key)
            try await warte { await s.tint == farbe }
        }
        s.press(.power)
        try await warte { await s.echo == .off }
        XCTAssertNil(s.tint)
    }

    func testTastgefuehl() {
        XCTAssertEqual(TVKey.ok.touch, .medium)
        XCTAssertEqual(TVKey.volumeUp.touch, .soft)
        XCTAssertEqual(TVKey.channelDown.touch, .rigid)
        XCTAssertEqual(TVKey.power.touch, .heavy)
        XCTAssertEqual(TVKey.digit5.touch, .light)
    }

    /// Das Wort „Abo“ steht nur bei dem, der eines hat.
    func testKaufzustand() {
        XCTAssertEqual(MeView.Plan(hasLifetime: true, isPremium: true, isTest: false), .once)
        XCTAssertEqual(MeView.Plan(hasLifetime: false, isPremium: true, isTest: false), .year)
        XCTAssertEqual(MeView.Plan(hasLifetime: false, isPremium: false, isTest: false), .free)
        XCTAssertEqual(MeView.Plan(hasLifetime: false, isPremium: false, isTest: true), .test)
        for k in ["me.once", "me.free", "me.free.all", "me.free.left", "me.free.one", "me.free.none", "me.see", "me.restore"] { XCTAssertFalse(T(k).lowercased().contains("abo"), k) }
    }
}

/// Leitung ohne Netz und ohne Uhr: Jede Antwort liegt sofort bereit. Wartet jemand auf etwas, das nicht kommt, scheitert er sofort.
private actor SofortLeitung: TVLine {
    private let answer: @Sendable (String) -> [String]
    private(set) var received: [String] = []
    private var waiting: [TVMessage] = []
    var isOpen: Bool { true }
    init(_ answer: @escaping @Sendable (String) -> [String]) { self.answer = answer }
    func start() async throws {}
    func alive() async -> Bool { true }
    func send(_ text: String) async throws {
        received.append(text)
        waiting += answer(text).map { TVMessage(text: $0) }
    }
    func wait(seconds: Double, _ match: @escaping @Sendable (TVMessage) -> Bool) async throws -> TVMessage {
        guard let i = waiting.firstIndex(where: match) else { throw TVError.timeout }
        return waiting.remove(at: i)
    }
    nonisolated func close() {}
}

/// Echte Leitung zum nachgebauten Fernseher, nur mit Geduld beim Aufbau und kurzer Wartezeit auf eine Antwort, die nie kommt.
private final class GeduldigeLeitung: TVLine {
    final class Buch: @unchecked Sendable { var fristen: [Double] = [] }
    private let socket: TVSocket, buch: Buch
    init(_ url: URL, _ buch: Buch) { socket = TVSocket(url: url); self.buch = buch }
    var isOpen: Bool { get async { await socket.isOpen } }
    func start() async throws { try await socket.start(within: 60) }
    func alive() async -> Bool { await socket.alive() }
    func send(_ text: String) async throws { try await socket.send(text) }
    func wait(seconds: Double, _ match: @escaping @Sendable (TVMessage) -> Bool) async throws -> TVMessage {
        buch.fristen.append(seconds)
        return try await socket.wait(seconds: 0.5, match)
    }
    func close() { socket.close() }
}

final class KopplungTests: XCTestCase {
    /// Dasselbe Schweigen über eine echte Leitung: Sie steht, der Fernseher sagt nichts. Der Aufbau darf 60 s dauern, und auf Schweigen zu
    /// warten geht immer gleich aus: Ein stockender Mac ändert das Ergebnis nicht.
    func testSamsungSchweigtAuchUeberEineEchteLeitung() async throws {
        let tv = try FakeTV(.socket { _ in [] }), buch = GeduldigeLeitung.Buch()
        let port = try await tv.start()
        defer { tv.stop() }
        // Feste Adresse statt „localhost“: So hängt der Test nicht am Namensdienst des Macs.
        let c = SamsungClient(device: TVDevice(name: "t", brand: .samsung, host: "127.0.0.1"), base: "ws://127.0.0.1:\(port)", secret: { _ in "alt" }, line: { GeduldigeLeitung($0, buch) })
        var fehler: [TVError] = []
        for _ in 0..<2 { do { try await c.send(.ok) } catch { fehler.append(error as? TVError ?? .notReachable) } }
        XCTAssertEqual(fehler, [.timeout, .needsPairing])
        XCTAssertEqual(tv.connectionCount, 2, "beide Male stand eine Leitung")
        XCTAssertEqual(tv.received, [], "ohne Begrüßung geht keine Taste hinaus")
        XCTAssertEqual(buch.fristen, [6, 6], "mit bekanntem Schlüssel wartet Zapuno 6 s")
    }

    /// S2: Einmal Schweigen kann Aufwachen sein, erst das zweite Mal heißt „neu koppeln“.
    /// Die Leitung ist nachgebaut und schweigt: Über eine echte zählte ein stockender Mac beim zweiten Mal als „nicht erreichbar“ (27.12.).
    func testSamsungSchweigtErstNurLangsam() async throws {
        let tv = SofortLeitung { _ in [] }
        let c = SamsungClient(device: TVDevice(name: "t", brand: .samsung, host: "192.0.2.1"), secret: { _ in "alt" }, line: { _ in tv })
        var fehler: [TVError] = []
        for _ in 0..<2 { do { try await c.send(.ok) } catch { fehler.append(error as? TVError ?? .notReachable) } }
        XCTAssertEqual(fehler, [.timeout, .needsPairing])
    }

    /// S3: Neu koppeln übergeht den alten Schlüssel, statt ihn vorher zu löschen.
    /// Die Leitung ist nachgebaut und antwortet im selben Augenblick: Ob der Mac gerade stockt, spielt keine Rolle. Dass Anmelden mit
    /// Schlüssel auch über eine echte Leitung geht, prüft `LGBereitschaftTests`.
    func testNeuKoppelnUebergehtDenSchluessel() async throws {
        let tv = SofortLeitung { $0.contains("register") ? [#"{"type":"registered","id":"register_0","payload":{}}"#] : [] }
        let c = LGClient(device: TVDevice(name: "t", brand: .lg, host: "192.0.2.1"), secret: { _ in "alt" }, line: { _ in tv })
        try await c.connect()
        try await c.connect(anew: true)
        let fragen = await tv.received.filter { $0.contains("register") }
        XCTAssertEqual(fragen.count, 2)
        XCTAssertEqual(TVMessage(text: fragen[0]).payload["client-key"] as? String, "alt")
        XCTAssertTrue(fragen[0].contains("client-key"))
        XCTAssertFalse(fragen[1].contains("client-key"))
        c.disconnect()
    }

    /// „Aus“ ohne Antwort: Sagt der LG danach „aus“, hat es gewirkt. Ist er weiter an oder schweigt er, ist es ein Zeitablauf.
    func testLGAusOhneAntwortWirdNachgefragt() async throws {
        for (zustand, fehler) in [("Active Standby", nil), ("Active", .timeout), ("", .timeout)] as [(String, TVError?)] {
            let tv = SofortLeitung { m in
                let o = TVMessage(text: m).object, id = o["id"] as? String ?? ""
                if o["type"] as? String == "register" { return [#"{"type":"registered","id":"register_0","payload":{}}"#] }
                guard m.contains("getPowerState"), !zustand.isEmpty else { return [] }
                return [#"{"type":"response","id":"\#(id)","payload":{"returnValue":true,"state":"\#(zustand)"}}"#]
            }
            let c = LGClient(device: TVDevice(name: "t", brand: .lg, host: "192.0.2.1"), secret: { _ in "alt" }, line: { _ in tv })
            var kam: TVError?
            do { try await c.send(.power) } catch { kam = error as? TVError ?? .notReachable }
            XCTAssertEqual(kam, fehler, zustand)
            let gesendet = await tv.received.filter { $0.contains("turnOff") }
            XCTAssertEqual(gesendet.count, 1, "nachfragen, nicht noch einmal „Aus“")
        }
    }

    /// W3: Eine alte Kopplung meldet sich mit der alten Rechteliste an und wird nicht nach dem Sender gefragt. Neu gekoppelt kommt das Recht
    /// dazu und bleibt dabei. Lehnt der Fernseher nur diese Frage ab, bleibt er verbunden, und sie wird nicht wiederholt.
    func testSenderRechtNurBeiNeuerKopplung() async throws {
        let recht = "READ_CURRENT_CHANNEL", d = TVDevice(name: "t", brand: .lg, host: "192.0.2.1"), merkt = eigene()
        let ja = SofortLeitung { m in
            let o = TVMessage(text: m).object, id = o["id"] as? String ?? ""
            if o["type"] as? String == "register" { return [#"{"type":"registered","id":"register_0","payload":{}}"#] }
            return [#"{"type":"response","id":"\#(id)","payload":{"returnValue":true,"channelName":"ZDF"}}"#]
        }
        let c = LGClient(device: d, secret: { _ in "alt" }, line: { _ in ja }, defaults: merkt)
        let alt = try await c.station()
        XCTAssertNil(alt)
        try await c.connect()
        var gesendet = await ja.received
        XCTAssertFalse(gesendet.contains { $0.contains(recht) || $0.contains("getCurrentChannel") })
        XCTAssertTrue(gesendet.contains { $0.contains("READ_POWER_STATE") }, "die bisherige Liste")
        try await c.connect(anew: true)
        gesendet = await ja.received
        XCTAssertTrue(gesendet.last?.contains(recht) == true)
        let neu = try await c.station()
        XCTAssertEqual(neu, "ZDF")
        // Nach einem Neustart der App: dieselbe Liste wie beim Koppeln.
        let nein = SofortLeitung { m in
            let o = TVMessage(text: m).object, id = o["id"] as? String ?? ""
            if o["type"] as? String == "register" { return [#"{"type":"registered","id":"register_0","payload":{}}"#] }
            if m.contains("getCurrentChannel") { return [#"{"type":"error","id":"\#(id)","error":"401 insufficient permissions","payload":{}}"#] }
            return [#"{"type":"response","id":"\#(id)","payload":{"returnValue":true}}"#]
        }
        let e = LGClient(device: d, secret: { _ in "neu" }, line: { _ in nein }, defaults: merkt)
        for _ in 0..<2 {
            let sagt = try await e.station()
            XCTAssertNil(sagt)
        }
        try await e.send(.volumeUp)
        gesendet = await nein.received
        XCTAssertEqual(gesendet.filter { $0.contains("getCurrentChannel") }.count, 1)
        XCTAssertEqual(gesendet.filter { $0.contains("register_0") }.count, 1, "nie getrennt")
        XCTAssertTrue(gesendet[0].contains(recht))
        XCTAssertTrue(gesendet.contains { $0.contains("volumeUp") })
        XCTAssertEqual(StationRight.of(d, merkt), .refused)
        StationRight.forget(d, merkt)
        XCTAssertNil(StationRight.of(d, merkt))
    }

    func testKommaWirdPunkt() {
        XCTAssertEqual(LocalNet.typed("192,168,178,40"), "192.168.178.40")
        XCTAssertTrue(LocalNet.isValidIPv4(LocalNet.typed("192,168,178,40")))
        XCTAssertEqual(LocalNet.typed(" 10.0.0.5\n"), "10.0.0.5")
        XCTAssertFalse(LocalNet.isValidIPv4(LocalNet.typed("192,168,178")))
    }
}

@MainActor
final class SucheTests: XCTestCase {
    private func aufbau() -> (TVStore, AppNav, Connector) {
        let s = TVStore(defaults: eigene()) { Mitschrift($0) }, n = AppNav()
        return (s, n, Connector(store: s, nav: n) { false })
    }

    /// Die Uhr ist gestellt: Die Suche endet genau nach `patience`, nicht früher und nicht später.
    func testNichtsGefundenErstNachEinerWeile() async throws {
        let (_, _, c) = aufbau(), uhr = GestellteUhr()
        c.sleep = { try await uhr.schlafe($0) }
        c.patience = 30
        c.onWifi = { true }
        c.scan = { _, _ in [] }
        c.search()
        XCTAssertEqual(c.phase, .searching)
        try await warte { await uhr.verlangt == [30] }
        await uhr.vor(29.9)
        try await Task.sleep(nanoseconds: 100_000_000)
        XCTAssertEqual(c.phase, .searching, "nicht zu früh")
        await uhr.vor(0.1)
        try await warte { await c.phase == .nothing }
        // „Nochmal suchen“ mitten in der Suche: Sie beginnt sofort neu und die Zeit auch.
        c.search()
        try await warte { await uhr.verlangt.count == 2 }
        await uhr.vor(12)
        c.search()
        XCTAssertEqual(c.phase, .searching)
        try await warte { await uhr.verlangt == [30, 30, 30] }
        await uhr.vor(29.9)
        try await Task.sleep(nanoseconds: 100_000_000)
        XCTAssertEqual(c.phase, .searching, "die Zeit der ersten zählt nicht mit")
        await uhr.vor(0.1)
        try await warte { await c.phase == .nothing }
        XCTAssertFalse(c.wasStopped, "„Nichts gefunden“, nicht „beendet“")
        XCTAssertFalse(c.isSearching)
    }

    private let kueche = FoundTV(host: "192.0.2.7", brand: .roku, name: "Küche", model: "")

    /// U1: Die Seite bittet ums Einschalten. Wer das erst jetzt tut, wird im nächsten Durchgang gefunden, ohne etwas zu tippen.
    func testFindetDenErstJetztEingeschalteten() async throws {
        let (_, _, c) = aufbau()
        let an = Schalter(), runden = Zaehlwerk(), tv = kueche
        c.breath = 0.02
        c.onWifi = { true }
        c.scan = { _, _ in runden.n += 1; return an.an ? [tv] : [] }
        c.search()
        try await warte { runden.n >= 3 }
        XCTAssertEqual(c.phase, .searching, "leere Durchgänge beenden die Suche nicht")
        an.an = true
        try await warte { await c.phase == .found }
        XCTAssertEqual(c.found, [tv])
        try await warte { await !c.isSearching }
        let danach = runden.n
        try await Task.sleep(nanoseconds: 200_000_000)
        XCTAssertEqual(runden.n, danach, "mit einem Treffer ist Schluss")
    }

    /// U1: „Abbrechen“ beendet sie sofort; was der abgebrochene Durchgang noch bringt, zählt nicht. Danach geht es von vorn.
    func testSucheAbbrechen() async throws {
        let (_, _, c) = aufbau()
        let weiter = Schalter(), runden = Zaehlwerk(), tv = kueche
        c.breath = 0.02
        c.onWifi = { true }
        c.scan = { _, melde in
            runden.n += 1
            while !weiter.an { try? await Task.sleep(nanoseconds: 10_000_000); await Task.yield() }
            await melde(tv)
            return [tv]
        }
        c.search()
        try await warte { runden.n == 1 }
        c.cancelSearch()
        XCTAssertEqual(c.phase, .nothing)
        XCTAssertTrue(c.wasStopped)
        XCTAssertFalse(c.isSearching)
        weiter.an = true
        try await Task.sleep(nanoseconds: 300_000_000)
        XCTAssertEqual(c.phase, .nothing, "ein später Treffer der alten Suche erscheint nicht")
        XCTAssertEqual(c.found, [])
        XCTAssertEqual(runden.n, 1)
        c.search()
        XCTAssertFalse(c.wasStopped)
        try await warte { await c.phase == .found }
        c.cancelSearch()
        XCTAssertEqual(c.phase, .found, "ein Treffer bleibt stehen")
    }

    /// U1: Ohne WLAN genau ein Durchgang, und die Frage nach dem WLAN steht gleich da.
    func testOhneWlanKeinWeitererDurchgang() async throws {
        let (_, _, c) = aufbau()
        let runden = Zaehlwerk()
        c.breath = 0.02
        c.patience = 600
        c.onWifi = { false }
        c.scan = { _, _ in runden.n += 1; return [] }
        c.search()
        try await warte { await c.phase == .nothing }
        XCTAssertEqual(runden.n, 1)
    }

    /// U1: Der Balken zeigt aus der Uhrzeit, wann die Suche endet.
    func testBalkenDerSuche() throws {
        let (_, _, c) = aufbau()
        XCTAssertEqual(c.patience, 30)
        XCTAssertEqual(c.progress(at: Date()), 0)
        c.onWifi = { true }
        c.scan = { _, _ in [] }
        c.search()
        let start = try XCTUnwrap(c.since)
        XCTAssertEqual(c.progress(at: start.addingTimeInterval(-1)), 0)
        XCTAssertEqual(c.progress(at: start.addingTimeInterval(15)), 0.5, accuracy: 0.001)
        XCTAssertEqual(c.progress(at: start.addingTimeInterval(40)), 1)
        c.stopSearch()
        XCTAssertEqual(c.phase, .idle)
        XCTAssertEqual(c.progress(at: Date()), 0)
    }

    func testTrefferErscheintSofortUndMitDerErwartetenMarke() async throws {
        let (s, n, c) = aufbau()
        n.expectedBrand = .roku
        c.scan = { brand, _ in [FoundTV(host: "192.0.2.7", brand: brand ?? .lg, name: "Küche", model: "")] }
        c.search()
        try await warte(3) { await c.phase == .found }
        XCTAssertEqual(c.found.map(\.brand), [.roku])
        n.path = [.devices, .search]
        c.start(c.found[0])
        try await warte { await s.devices.count == 1 }
        try await warte { await c.step == nil }
        XCTAssertEqual(s.current?.name, "Küche")
        XCTAssertEqual(n.path, [], "zurück am Pult")
    }

    /// Der erste Treffer steht da, während die Suche weiterläuft; spätere kommen darunter.
    func testErsterTrefferWartetNichtAufDasEnde() async throws {
        let (_, _, c) = aufbau()
        let a = FoundTV(host: "192.0.2.9", brand: .roku, name: "A", model: ""), b = FoundTV(host: "192.0.2.3", brand: .philips, name: "B", model: "")
        let weiter = Schalter()
        c.scan = { _, melde in
            await melde(a)
            while !weiter.an { try? await Task.sleep(nanoseconds: 10_000_000); await Task.yield() }
            return [b, a]
        }
        c.search()
        try await warte(2) { await c.phase == .found }
        XCTAssertEqual(c.found, [a])
        XCTAssertTrue(c.isSearching)
        weiter.an = true
        try await warte { await !c.isSearching }
        XCTAssertEqual(c.found, [a, b], "was dasteht, rückt nicht weg")
        c.stopSearch()
        XCTAssertFalse(c.isSearching)
    }

    func testBeispielKostetNichtsZweiterFuehrtZurBezahlseite() async throws {
        let (s, n, c) = aufbau()
        c.addDemo()
        try await warte { await s.devices.count == 1 }
        s.add(TVDevice(name: "Bad", brand: .roku, host: "192.0.2.8"))
        c.addNew(FoundTV(host: "192.0.2.9", brand: .philips, name: "Zwei", model: ""))
        XCTAssertEqual(n.path, [.full])
        XCTAssertEqual(s.devices.count, 2)
    }

    /// Runde 9, D3: Das Zeichen wird nur bei einem wirklich neuen Fernseher zum Pult, nie beim Öffnen oder neu Koppeln.
    func testAnkunftNurEinmalJeFernseher() async throws {
        let (s, n, c) = aufbau()
        XCTAssertNil(n.arrival)
        c.addDemo()
        try await warte { await s.devices.count == 1 }
        XCTAssertEqual(n.arrival, s.current?.id, "auch das Beispiel")
        n.arrival = nil
        c.start(FoundTV(host: "192.0.2.7", brand: .roku, name: "Küche", model: ""))
        try await warte { await s.devices.count == 2 }
        try await warte { await c.step == nil }
        XCTAssertEqual(n.arrival, s.current?.id)
        n.arrival = nil
        c.repair(s.current)
        try await warte { await c.step == nil }
        XCTAssertEqual(s.devices.count, 2)
        XCTAssertNil(n.arrival, "neu gekoppelt ist nicht neu")
        s.select(s.devices[0].id)
        XCTAssertNil(n.arrival)
    }

    func testSonyFragtNachDemSchluessel() {
        let (_, _, c) = aufbau()
        let tv = FoundTV(host: "192.0.2.9", brand: .sony, name: "Sony Bravia", model: "")
        c.start(tv)
        XCTAssertEqual(c.step, .code(tv))
        c.cancel()
        XCTAssertNil(c.step)
    }

    /// P3: Beim Hinzufügen liegt das Typenschild-Foto über der Suche. Ein Treffer nimmt nur die Suche weg, nie die Kamera.
    func testTrefferSchliesstDasFotoNicht() {
        let n = AppNav()
        n.path = [.devices, .search, .label]
        n.drop(.search)
        XCTAssertEqual(n.path, [.devices, .label])
        n.path = [.devices, .search]
        n.drop(.search)
        XCTAssertEqual(n.path, [.devices])
    }

    /// P8: Steht ein Treffer da und die Suche läuft noch, sagt „Geräte“ das.
    func testWeitersuchenIstZuSehen() async throws {
        let (_, _, c) = aufbau()
        let weiter = Schalter()
        c.scan = { _, melde in
            await melde(FoundTV(host: "192.0.2.9", brand: .roku, name: "A", model: ""))
            while !weiter.an { try? await Task.sleep(nanoseconds: 10_000_000); await Task.yield() }
            return []
        }
        c.search()
        XCTAssertFalse(c.keepsLooking, "noch kein Treffer: Das sagt die Suchseite selbst")
        try await warte(3) { await c.phase == .found }
        XCTAssertTrue(c.keepsLooking)
        weiter.an = true
        try await warte { await !c.keepsLooking }
        XCTAssertEqual(c.phase, .found)
    }

    func testSeitenLiegenUebereinander() {
        let n = AppNav()
        n.open(.devices); n.open(.me); n.open(.full)
        n.open(.me)
        XCTAssertEqual(n.path, [.devices, .me], "keine Seite liegt doppelt")
        n.close(.devices)
        XCTAssertEqual(n.path, [])
    }
}

/// Ein/Aus: je Zustand und Ereignis, was gesendet wird und was auf der Taste steht. Die Tabelle steht im Baubericht.
final class EinAusTabelleTests: XCTestCase {
    private let t = Date(timeIntervalSince1970: 1_000_000)

    /// Bringt einen Schalter in den genannten Zustand, nur mit den Wegen, die es in der App gibt.
    private func schalter(_ kind: PowerSwitch.Kind, _ zustand: String) -> PowerSwitch {
        var p = PowerSwitch(kind: kind)
        switch zustand {
        case "unterwegs": _ = p.press(at: t)
        case "gesendet": _ = p.press(at: t); p.ended(.accepted, at: t)
        case "aus gemeldet": p.heard(isOn: false, version: p.version)
        case "an gemeldet": p.heard(isOn: true, version: p.version)
        default: break
        }
        return p
    }

    func testDruck() {
        // Marke, Zustand, Sekunden nach dem Senden → Antwort, was danach an der Stelle der Taste steht
        let zeilen: [(PowerSwitch.Kind, String, Double, PowerSwitch.Answer, PowerSwitch.Face)] = [
            (.offOnly, "unbekannt", 0, .send, .off),
            (.offOnly, "an gemeldet", 0, .send, .off),
            (.offOnly, "unterwegs", 0.2, .busy, .off),
            (.offOnly, "unterwegs", 20, .busy, .off),
            (.offOnly, "gesendet", 0.2, .explain, .atTV),
            (.offOnly, "aus gemeldet", 0.2, .explain, .atTV),
            (.offOnly, "aus gemeldet", 600, .explain, .atTV),
            (.toggles, "unbekannt", 0, .send, .toggle),
            (.toggles, "unterwegs", 0.2, .busy, .toggle),
            (.toggles, "unterwegs", 9, .busy, .toggle),
            (.toggles, "gesendet", 0.2, .settling, .toggle),
            (.toggles, "gesendet", 2.9, .settling, .toggle),
            (.toggles, "gesendet", 3, .send, .toggle),
            (.toggles, "aus gemeldet", 0, .send, .toggle),
            (.both, "unbekannt", 0, .send, .off),
            (.both, "gesendet", 0.2, .send, .on)
        ]
        for (kind, zustand, nach, antwort, danach) in zeilen {
            var p = schalter(kind, zustand)
            let was = "\(kind) \(zustand) \(nach) s", vorher = p.face
            XCTAssertEqual(p.press(at: t.addingTimeInterval(nach)), antwort, was)
            XCTAssertEqual(p.face, danach, was)
            // Stand „Ein“ auf der Taste, schaltet der Druck wirklich ein; wo keine Taste ist, geht nie etwas hinaus.
            if vorher == .on { XCTAssertEqual(p.phase, .sending(on: true), was) }
            if vorher == .atTV { XCTAssertNotEqual(antwort, .send, was) }
            // „Ein“ gibt es nur, wo Zapuno es kann.
            if kind != .both { XCTAssertNotEqual(p.face, .on, was) }
        }
    }

    func testEnde() {
        let zeilen: [(PowerSwitch.Kind, PowerSwitch.Ending, PowerSwitch.Phase)] = [
            (.offOnly, .accepted, .off(told: false)), (.offOnly, .alreadyOff, .off(told: true)),
            (.offOnly, .failed, .ready), (.offOnly, .dropped, .ready), (.offOnly, .unclear, .ready),
            (.toggles, .accepted, .settling(since: t)), (.toggles, .unclear, .settling(since: t)),
            (.toggles, .failed, .ready), (.toggles, .dropped, .ready),
            (.both, .accepted, .off(told: false)), (.both, .failed, .ready)
        ]
        for (kind, ende, phase) in zeilen {
            var p = schalter(kind, "unterwegs")
            p.ended(ende, at: t)
            XCTAssertEqual(p.phase, phase, "\(kind) \(ende)")
        }
    }

    func testAuskunft() {
        for (sagt, aus, kam) in [(true, false, true), (false, true, false), (nil, false, false)] as [(Bool?, Bool, Bool)] {
            var p = schalter(.offOnly, "gesendet")
            XCTAssertEqual(p.heard(isOn: sagt, version: p.version), kam)
            XCTAssertEqual(p.isOff, aus)
        }
        // Gefragt vor dem Druck, geantwortet danach: gilt nicht mehr.
        var p = PowerSwitch(kind: .offOnly)
        let alt = p.version
        _ = p.press(at: t)
        XCTAssertFalse(p.heard(isOn: false, version: alt))
        p.ended(.accepted, at: t)
        p.heard(isOn: true, version: alt)
        XCTAssertTrue(p.isOff)
        // Umschalter behaupten nie, ob er an oder aus ist.
        var u = schalter(.toggles, "gesendet")
        u.heard(isOn: false, version: u.version)
        XCTAssertFalse(u.isOff)
    }

    /// Kein Zustand hält eine Taste fest: Von überall führt ein Weg zurück zu „senden“.
    func testNieDauerhaftWirkungslos() {
        for kind in [PowerSwitch.Kind.offOnly, .toggles, .both] {
            for zustand in ["unbekannt", "unterwegs", "gesendet", "aus gemeldet"] {
                var p = schalter(kind, zustand)
                p.ended(.failed, at: t)
                p.heard(isOn: nil, version: p.version)
                XCTAssertEqual(p.press(at: t.addingTimeInterval(3)), .send, "\(kind) \(zustand)")
            }
        }
    }
}

/// Dasselbe im Zusammenspiel mit Warteschlange, langsamer Leitung, Abbruch und Rückkehr.
@MainActor
final class EinAusAblaufTests: XCTestCase {
    private func pult(_ brand: TVBrand) -> (TVStore, Mitschrift) {
        let d = TVDevice(name: "Wohnzimmer", brand: brand, host: "192.0.2.1"), c = Mitschrift(d)
        let s = TVStore(defaults: eigene()) { _ in c }
        s.search = { _ in [] }
        s.isOpen = { _ in true }
        s.add(d)
        return (s, c)
    }

    private func pause(_ s: Double) async throws { try await Task.sleep(nanoseconds: UInt64(s * 1_000_000_000)) }

    /// P2: Die drei Sekunden zählen ab dem Senden, nicht ab dem Druck.
    func testLangsameLeitungSendetNurEinmal() async throws {
        let (s, c) = pult(.samsung)
        c.bremse = 4
        s.press(.power)
        try await pause(3.5)
        s.press(.power)
        XCTAssertEqual(s.shown, T("tv.moment"), "der gesperrte Druck bleibt nicht stumm")
        XCTAssertEqual(s.said, T("tv.moment"), "und VoiceOver sagt nicht „gesendet“")
        try await warte { c.keys == [.power] }
        try await warte { await s.said == T("a11y.sent", T("tafel.power")) }
        c.bremse = 0
        s.press(.power)
        XCTAssertEqual(s.said, T("tv.moment"), "auch in den 3 s nach dem Senden")
        try await pause(0.3)
        XCTAssertEqual(c.keys, [.power], "er wird gerade erst dunkel")
        try await pause(3)
        s.press(.power)
        try await warte { c.keys == [.power, .power] }
    }

    /// P5: Die Taste davor scheitert, „Aus“ geht nie hinaus. Der nächste Druck sendet sofort.
    func testVerworfenesAusSperrtNicht() async throws {
        for b in [TVBrand.philips, .samsung] {
            let (s, c) = pult(b)
            c.bremse = 0.3
            c.fehler = .notReachable
            s.press(.home)
            s.press(.power)
            try await warte { await s.lastError == .notReachable }
            try await pause(0.3)
            XCTAssertFalse(s.sentOff, b.rawValue)
            XCTAssertEqual(c.keys, [])
            c.fehler = nil
            s.press(.power)
            try await warte { c.keys == [.power] }
            XCTAssertNil(s.sheet, b.rawValue)
        }
    }

    /// P6: Doppeltipp. Solange „Aus“ unterwegs ist, zählt der zweite nicht; danach steht „Am Fernseher einschalten“ da und es geht kein „Aus“ mehr hinaus.
    func testDoppeltipp() async throws {
        let (s, c) = pult(.philips)
        c.bremse = 0.4
        s.press(.power)
        s.press(.power)
        XCTAssertNil(s.sheet)
        XCTAssertEqual(s.powerTitle, T("key.power"))
        try await warte { await s.isOff }
        XCTAssertTrue(s.needsTurnOn)
        s.press(.power)
        XCTAssertTrue(s.needsTurnOn)
        XCTAssertNil(s.sheet)
        try await pause(0.6)
        XCTAssertEqual(c.keys, [.power])
    }

    /// Der Fernseher sagt selbst, dass er aus ist: Es bleibt dabei, bis er etwas anderes sagt.
    func testGemeldetesAusBleibtBisErWiederAnIst() async throws {
        let (s, c) = pult(.philips)
        s.offHold = 0.6
        s.press(.power)
        try await warte { await s.isOff }
        c.an = false
        try await pause(1.6)
        XCTAssertTrue(s.isOff)
        s.press(.power)
        XCTAssertNil(s.sheet)
        XCTAssertTrue(s.needsTurnOn)
        XCTAssertFalse(s.turnsOn, "kein „Ein“, das nichts einschaltet")
        // Mit der Original-Fernbedienung eingeschaltet.
        c.an = true
        try await warte { await !s.isOff }
        XCTAssertEqual(s.echo, .on)
        XCTAssertEqual(s.powerTitle, T("key.power"))
        XCTAssertEqual(c.keys, [.power])
        s.press(.power)
        try await warte { c.keys == [.power, .power] }
    }

    func testRueckkehrFragtNach() async throws {
        let (s, c) = pult(.philips)
        s.press(.power)
        try await warte { await s.isOff }
        c.an = false
        s.pause()
        await s.resume()
        XCTAssertTrue(s.isOff)
        c.an = true
        s.pause()
        await s.resume()
        XCTAssertFalse(s.isOff)
        XCTAssertTrue(s.isLit)
    }

    /// Mitten im Senden in den Hintergrund: Vielleicht kam es an. Ein Umschalter wartet darum kurz, sperrt aber nicht.
    func testAbbruchBeimSenden() async throws {
        let (s, c) = pult(.roku)
        c.tor = Schalter()
        s.press(.power)
        try await warte { c.begonnen == 1 }
        s.pause()
        await s.resume()
        try await pause(0.2)
        c.tor = nil
        s.press(.power)
        try await pause(0.2)
        XCTAssertEqual(c.keys, [])
        try await pause(3)
        s.press(.power)
        try await warte { c.keys == [.power] }
    }

    /// Beispiel-Fernseher: „Aus“ und „Ein“ stimmen mit dem überein, was geschieht.
    func testBeispielGehtAusUndAn() async throws {
        let s = TVStore(defaults: eigene())
        s.add(TVDevice(name: "Beispiel", brand: .demo, host: "demo"))
        XCTAssertEqual(s.powerTitle, T("key.power"))
        s.press(.power)
        try await warte { await s.isOff }
        XCTAssertEqual(s.echo, .off)
        XCTAssertEqual(s.powerTitle, T("key.powerOn"))
        XCTAssertTrue(s.turnsOn, "hier schaltet Zapuno wirklich ein")
        XCTAssertFalse(s.needsTurnOn)
        await s.probe()
        XCTAssertTrue(s.isOff)
        s.press(.power)
        try await warte { await s.echo == .on }
        XCTAssertFalse(s.isOff)
        XCTAssertTrue(s.isLit)
    }

    /// D1, Weg zurück 1: mit der Original-Fernbedienung eingeschaltet, und der Fernseher gibt nie Auskunft. Ohne einen Druck ist das Pult
    /// nach der nächsten Frage wieder voll da.
    func testOhneAuskunftKommtDasPultVonSelbstZurueck() async throws {
        // Philips, weil er ohne Kopplung geht; der LG benutzt dieselbe Regel.
        let (s, c) = pult(.philips)
        s.offHold = 0.4
        s.press(.power)
        try await warte { await s.needsTurnOn }
        try await warte { await s.isLit }
        XCTAssertEqual(s.powerTitle, T("key.power"))
        XCTAssertEqual(c.keys, [.power], "nichts gesendet, nur gefragt")
    }

    /// D1, Weg zurück 2, und Q4: Er verschwindet nach „Aus“ ganz aus dem WLAN und wird später mit der Original-Fernbedienung eingeschaltet.
    func testNachAusGanzWegUndWiederDa() async throws {
        let (s, c) = pult(.philips)
        let da = Schalter()
        da.an = true
        s.isOpen = { _ in da.an }
        s.offHold = 0.3
        s.press(.power)
        try await warte { await s.needsTurnOn }
        da.an = false
        try await warte { await s.link == .silent }
        // Eine Frage, die noch vor dem Verschwinden abging, darf ausreden; danach bleibt er stumm.
        try await pause(0.2)
        try await warte { await s.link == .silent }
        XCTAssertFalse(s.needsTurnOn, "Ob er aus ist, weiß Zapuno jetzt nicht mehr: „Prüfen“ statt einer Behauptung")
        XCTAssertFalse(s.isOff)
        try await pause(1)
        c.an = true
        da.an = true
        try await warte { await s.isLit }
        XCTAssertEqual(s.powerTitle, T("key.power"))
        XCTAssertEqual(c.keys, [.power])
        // Dasselbe, wenn die App dazwischen im Hintergrund lag.
        c.an = false
        s.press(.power)
        try await warte { await s.needsTurnOn }
        da.an = false
        s.pause()
        await s.resume()
        XCTAssertEqual(s.link, .silent)
        c.an = true
        da.an = true
        try await warte { await s.isLit }
    }

    /// Weg zurück 3: Eine Taste scheitert, während er aus ist. Das Pult zeigt dann „Prüfen“, und „Aus“ steht wieder da.
    func testScheiterndeTasteLoestDasAus() async throws {
        let (p, stumm) = pult(.philips)
        p.offHold = 60
        p.press(.power)
        try await warte { await p.needsTurnOn }
        stumm.fehler = .notReachable
        p.press(.up)
        try await warte { await p.link == .silent }
        XCTAssertFalse(p.isOff)
        stumm.fehler = nil
        stumm.an = true
        p.press(.up)
        try await warte { await p.isLit }
        p.press(.power)
        try await warte { stumm.keys.filter { $0 == .power }.count == 2 }
    }

    /// Meldet er sich schon beim Öffnen der App als aus, steht der Satz sofort da, ohne einen Druck.
    func testSchonBeimOeffnenAus() async throws {
        let (s, c) = pult(.philips)
        c.an = false
        await s.probe()
        XCTAssertTrue(s.needsTurnOn)
        XCTAssertEqual(c.keys, [])
        // Eine andere Taste fragt gleich nach: So geht es auch schneller als die 10 s.
        c.an = true
        s.press(.up)
        try await warte { await s.isLit }
    }

    /// Q3: Die Taste ging hinaus, dann brach die Leitung ab. Ein Umschalter wartet 3 s, statt ihn womöglich wieder einzuschalten.
    /// Jeder Schritt baut auf dem vorigen auf: Hängt einer, bricht der Test dort ab und meldet nur diese eine Ursache.
    func testAbrissNachDemSenden() async throws {
        // Feste Adresse statt „localhost“: So hängt der Test nicht am Namensdienst des Macs, der unter Last sekundenlang schweigt.
        let offen = Schalter()
        let tv = try FakeTV(.http { _, _ in (offen.an ? 200 : FakeTV.hangUp, "") })
        let port = try await tv.start()
        defer { tv.stop() }
        let d = TVDevice(name: "Roku", brand: .roku, host: "127.0.0.1")
        let s = TVStore(defaults: eigene()) { RokuClient(device: $0, base: "http://127.0.0.1:\(port)") }
        s.search = { _ in [] }
        s.add(d)
        s.press(.power)
        let lage: () async -> String = {
            let fehler = await s.lastError, gesagt = await s.said
            return "lastError: \(String(describing: fehler)), said: \(gesagt ?? "nichts"), empfangen: \(tv.received)"
        }
        try await brauche("der Abriss kommt als Fehler an", lage: lage) { await s.lastError != nil }
        try await pause(0.2)
        let vorher = zahl(tv, "/keypress/Power")
        XCTAssertEqual(vorher, 1, "auch iOS schickt sie nicht von selbst noch einmal")
        offen.an = true
        s.press(.power)
        XCTAssertEqual(s.said, T("tv.moment"))
        try await pause(0.4)
        XCTAssertEqual(zahl(tv, "/keypress/Power"), vorher, "gesperrt: Die erste kam vielleicht an")
        try await pause(3)
        s.press(.power)
        try await brauche("nach 3 s geht wieder eine hinaus", lage: lage) { zahl(tv, "/keypress/Power") == vorher + 1 }
        // Kam nie eine Verbindung zustande, sperrt nichts.
        tv.stop()
        let zu = TVStore(defaults: eigene()) { RokuClient(device: $0, base: "http://127.0.0.1:1") }
        zu.search = { _ in [] }
        zu.add(d)
        zu.press(.power)
        try await brauche("ohne Anschluss kommt sofort ein Fehler") { await zu.lastError != nil }
        try await pause(0.2)
        zu.press(.power)
        XCTAssertNotEqual(zu.said, T("tv.moment"))
    }

    /// R3: Reißt die Leitung nach „Ein / Aus“ ab, war genau eine Taste unterwegs. Auch über eine Leitung, die von der Taste davor noch
    /// offen ist: Dort wiederholt iOS manche Anfragen von selbst.
    func testEinAusGehtGenauEinmalHinaus() async throws {
        for marke in [TVBrand.roku, .sony] { for offeneLeitung in [false, true] {
            let da = Schalter()
            da.an = true
            let tv = try FakeTV(.http { _, _ in (da.an ? 200 : FakeTV.hangUp, "") })
            tv.keepsAlive = offeneLeitung
            let port = try await tv.start()
            defer { tv.stop() }
            let d = TVDevice(name: "t", brand: marke, host: "127.0.0.1"), base = "http://127.0.0.1:\(port)"
            let c: TVClient = marke == .roku ? RokuClient(device: d, base: base) : SonyClient(device: d, psk: "0000", base: base)
            let was = "\(marke.rawValue), offene Leitung: \(offeneLeitung)"
            try await c.send(.home)
            if offeneLeitung {
                // Ob iOS schon die zweite Taste über die offene Leitung schickt, hängt am Tempo des Macs. Gezählt wird, was der Test braucht:
                // Eine Leitung war schon einmal benutzt und ist wieder frei.
                for _ in 0..<20 where Set(tv.lines).count == tv.lines.count { try await c.send(.home); try await pause(0.1) }
                XCTAssertLessThan(Set(tv.lines).count, tv.lines.count, "keine Leitung wurde wieder benutzt: \(was) \(tv.lines)")
            }
            let vorher = tv.received.count, benutzt = Set(tv.lines)
            da.an = false
            do { try await c.send(.power); XCTFail("kein Fehler: \(was)") } catch { XCTAssertEqual(error as? TVError, .notReachable, was) }
            try await pause(1.5)
            XCTAssertEqual(tv.received.count - vorher, 1, was)
            if offeneLeitung { XCTAssertTrue(tv.lines.last.map { benutzt.contains($0) } == true, "„Ein / Aus“ kam über die offene Leitung: \(was) \(tv.lines)") }
        } }
    }

    /// Der Fernseher nimmt „Ein / Aus“ sofort an, antwortet aber erst nach 6 s; die App wartet 4 s. Hinaus geht die Taste genau einmal: nicht
    /// von selbst noch einmal nach dem Fehler, nicht durch weiteres Drücken davor oder gleich danach, und auch nicht, wenn die Antwort doch kommt.
    func testSpaeteAntwortSendetEinAusNurEinmal() async throws {
        for marke in [TVBrand.roku, .sony] {
            let tv = try FakeTV(.http { _, _ in (200, "") })
            tv.keepsAlive = true
            let port = try await tv.start()
            defer { tv.stop() }
            let base = "http://127.0.0.1:\(port)", code = try XCTUnwrap(marke == .roku ? "/keypress/Power" : Keymap.sony(.power))
            let c: (TVDevice) -> TVClient = { marke == .roku ? RokuClient(device: $0, base: base) : SonyClient(device: $0, psk: "0000", base: base) }
            let s = TVStore(defaults: eigene(), make: c)
            s.search = { _ in [] }
            s.isOpen = { _ in true }
            s.add(TVDevice(name: "t", brand: marke, host: "127.0.0.1"))
            s.press(.home)
            try await brauche("\(marke.rawValue): die Taste davor kommt an") { await s.said == T("a11y.sent", marke.word(.home)) }
            tv.answerDelay = 6
            s.press(.power)
            try await brauche("\(marke.rawValue): „Ein / Aus“ kommt an") { zahl(tv, code) == 1 }
            s.press(.power)
            XCTAssertEqual(s.said, T("tv.moment"), "\(marke.rawValue): noch unterwegs")
            try await brauche("\(marke.rawValue): nach 4 s kommt der Fehler") { await s.lastError != nil }
            s.press(.power)
            try await pause(2.5)
            XCTAssertEqual(zahl(tv, code), 1, "\(marke.rawValue): \(tv.received)")
            s.pause()
        }
    }

    /// R6: „Prüfen“ findet ihn auch unter neuer Adresse, und das Pult dahinter ist gleich wieder da.
    func testPruefenFindetDieNeueAdresse() async throws {
        let (s, c) = pult(.philips)
        s.ownAddress = { "192.0.2.50" }
        let d = try XCTUnwrap(s.current)
        s.rename(d.id, to: "Wohnzimmer")
        s.isOpen = { $0.host == "192.0.2.9" }
        s.search = { brand in [FoundTV(host: "192.0.2.9", brand: brand, name: "Philips 55", model: "")] }
        // Ohne Kennung und Modell zählt nur der eigene Name des Fernsehers.
        s.add(TVDevice(id: d.id, name: "Wohnzimmer", brand: .philips, host: "192.0.2.1", ownName: "Philips 55"))
        await s.probe(searching: false)
        XCTAssertEqual(s.link, .silent)
        _ = await s.check()
        XCTAssertEqual(s.current?.host, "192.0.2.9")
        XCTAssertEqual(s.current?.name, "Wohnzimmer")
        XCTAssertEqual(s.link, .ready)
        XCTAssertEqual(s.devices.count, 1)
        s.press(.up)
        try await warte { c.keys == [.up] }
        // Antwortet auch dort niemand, bleibt es ehrlich bei „Keine Verbindung“.
        s.isOpen = { _ in false }
        _ = await s.check()
        XCTAssertEqual(s.link, .silent)
    }

    /// Runde 9, S2: „Prüfen“ nennt das Pult nie bereit, wenn der Fernseher selbst sagt, dass er aus ist. Auch nicht unter neuer Adresse.
    func testPruefenFragtObErAnIst() async throws {
        let (s, c) = pult(.philips)
        s.offHold = 60
        s.ownAddress = { "192.0.2.50" }
        s.isOpen = { _ in true }
        s.press(.up)
        try await warte { c.keys == [.up] }
        c.an = true
        let gut = await s.check()
        XCTAssertTrue(gut.allGood)
        XCTAssertFalse(gut.isOff)
        c.an = false
        let aus = await s.check()
        XCTAssertTrue(aus.isOff)
        XCTAssertFalse(aus.allGood)
        XCTAssertFalse(aus.lines.contains { $0.status == .fail }, "die Verbindung selbst ist gut")
        XCTAssertEqual(aus.nextStepKey, "tafel.turnOn")
        XCTAssertTrue(s.needsTurnOn, "das Pult dahinter ist grau")
        XCTAssertEqual(c.keys, [.up], "gefragt, nichts gesendet")
        // Neue Adresse vom Router: „aus“ ist vergessen, darum wird neu gefragt.
        let d = try XCTUnwrap(s.current)
        s.move(d, to: FoundTV(host: "192.0.2.9", brand: .philips, name: "Philips", model: ""))
        XCTAssertFalse(s.isOff)
        let umgezogen = await s.check()
        XCTAssertTrue(umgezogen.isOff)
        XCTAssertTrue(s.needsTurnOn)
        c.an = true
        let wieder = await s.check()
        XCTAssertTrue(wieder.allGood)
        XCTAssertTrue(s.isLit)
        // Noch keine Taste angenommen und aus: keine Testtaste an einen, der nichts zeigt.
        let offen = ConnectionCheck.evaluate(onWifi: true, sameSubnet: true, reachable: true, access: .untested, ms: 5)
        XCTAssertTrue(offen.needsKey)
        XCTAssertFalse(offen.whileOff().needsKey)
        XCTAssertNil(offen.whileOff().lines.first { $0.detailKey != nil })
    }

    /// T2: Er galt als aus und beantwortet die Nachfrage nicht: Die Prüfung sagt weder „bereit“ noch „aus“, auch beim zweiten Mal.
    func testPruefenOhneAuskunftBehauptetNichts() async throws {
        let (s, c) = pult(.philips)
        s.offHold = 60
        s.ownAddress = { "192.0.2.50" }
        s.isOpen = { _ in true }
        s.press(.up)
        try await warte { c.keys == [.up] }
        s.press(.power)
        try await warte { await s.needsTurnOn }
        for _ in 0..<2 {
            let r = await s.check()
            XCTAssertTrue(r.isUnsure)
            XCTAssertFalse(r.allGood)
            XCTAssertFalse(r.isOff)
            XCTAssertEqual(r.nextStepKey, "check.unsure")
        }
        c.an = true
        let gut = await s.check()
        XCTAssertTrue(gut.allGood)
        XCTAssertFalse(gut.isUnsure)
        // Hängt es woanders, geht dieser Schritt vor.
        let kaputt = ConnectionCheck.evaluate(onWifi: true, sameSubnet: true, reachable: true, access: .denied, ms: 5)
        XCTAssertFalse(kaputt.whileUnsure().isUnsure)
    }

    /// T4: Eine Taste am ausgeschalteten Beispiel bleibt nicht ohne Wort.
    func testTasteAmAusgeschaltetenBeispiel() async throws {
        let d = TVDevice(name: "Beispiel", brand: .demo, host: "demo"), s = TVStore(defaults: eigene()) { DemoClient(device: $0) }
        s.add(d)
        s.press(.power)
        try await warte { await s.turnsOn }
        s.press(.up)
        try await warte { await s.said == T("key.power") }
        XCTAssertTrue(s.turnsOn)
    }

    /// T5: Zweimal angetippt steht der Hinweis nach dem zweiten Mal die volle Zeit.
    func testSchlossHinweisZaehltAbDemLetztenTipp() async throws {
        let h = LockHint()
        XCTAssertFalse(h.isShown)
        h.show(for: 0.8)
        try await pause(0.5)
        h.show(for: 5)
        try await pause(0.6)
        XCTAssertTrue(h.isShown, "die erste Uhr löscht ihn nicht mehr")
        h.show(for: 0.2)
        try await warte { await !h.isShown }
    }

    /// Runde 10, 1: Still wiederholt wird nur, was der Wechsel in eine andere App abgebrochen hat, und nur einmal.
    func testAuswertungNachDemHintergrund() {
        XCTAssertTrue(LabelRun.repeats(.offline, left: true, retried: false))
        XCTAssertTrue(LabelRun.repeats(.server(retryable: true), left: true, retried: false))
        XCTAssertFalse(LabelRun.repeats(.server(retryable: false), left: true, retried: false))
        XCTAssertFalse(LabelRun.repeats(.rateLimited, left: true, retried: false))
        XCTAssertFalse(LabelRun.repeats(.offline, left: false, retried: false))
        XCTAssertFalse(LabelRun.repeats(.offline, left: true, retried: true))
    }

    /// Marken, die es nicht verraten, werden nicht gefragt: keine Wartezeit, keine Behauptung.
    func testPruefenFragtUmschalterNicht() async throws {
        let (s, c) = pult(.roku)
        s.ownAddress = { "192.0.2.50" }
        s.isOpen = { _ in true }
        s.press(.up)
        try await warte { c.keys == [.up] }
        c.an = false
        let vorher = c.gefragt
        let r = await s.check()
        XCTAssertEqual(c.gefragt, vorher)
        XCTAssertFalse(r.isOff)
        XCTAssertTrue(r.allGood)
    }

    /// Runde 9, S3: „Prüfen“ sucht immer. Ohne WLAN sucht nichts, und die Minute für die Suche von selbst ist dann nicht verbraucht.
    func testPruefenSuchtImmerUndNurMitWlan() async throws {
        let (s, _) = pult(.philips)
        let wlan = Schalter(), suchen = Zaehlwerk()
        s.ownAddress = { wlan.an ? "192.0.2.50" : nil }
        s.isOpen = { _ in false }
        s.search = { _ in suchen.n += 1; return [] }
        await s.probe()
        let ohne = await s.check()
        XCTAssertEqual(suchen.n, 0, "ohne WLAN gibt es nichts zu suchen")
        XCTAssertEqual(ohne.nextStepKey, "check.wifi.off")
        wlan.an = true
        await s.probe()
        XCTAssertEqual(suchen.n, 1, "gleich nach dem Einschalten, nicht erst nach einer Minute")
        await s.probe()
        XCTAssertEqual(suchen.n, 1, "von selbst höchstens einmal je Minute")
        _ = await s.check()
        _ = await s.check()
        XCTAssertEqual(suchen.n, 3, "auf Druck jedes Mal")
        // Läuft schon eine Suche, wartet „Prüfen“ auf sie, statt eine zweite zu beginnen.
        let weiter = Schalter(), fertig = Zaehlwerk()
        s.search = { _ in
            suchen.n += 1
            while !weiter.an { try? await Task.sleep(nanoseconds: 10_000_000); await Task.yield() }
            return []
        }
        let d = try XCTUnwrap(s.current)
        async let eins = s.lookAgain(d, asked: true)
        try await warte { suchen.n == 4 }
        let zweite = Task { () -> Bool in
            let gefunden = await s.lookAgain(d, asked: true)
            fertig.n += 1
            return gefunden
        }
        try await pause(0.3)
        XCTAssertEqual(fertig.n, 0, "sie wartet, solange die erste läuft")
        weiter.an = true
        let zwei = await zweite.value
        XCTAssertFalse(zwei)
        _ = await eins
        XCTAssertEqual(suchen.n, 4)
    }

    /// Ausgeschaltet nimmt er eine Taste an, ist aber weiter aus: Im Fernseher steht dann kein „ARD“.
    func testTasteAnAusgeschaltetenZeigtNichts() async throws {
        let (s, c) = pult(.philips)
        s.offHold = 60
        c.an = false
        await s.probe()
        XCTAssertTrue(s.needsTurnOn)
        s.press(.ok, saying: "ARD")
        try await warte { c.keys == [.ok] }
        try await pause(0.2)
        XCTAssertNil(s.shown)
        XCTAssertTrue(s.needsTurnOn)
        XCTAssertEqual(s.said, T("tv.turnOn"))
    }

    /// Runde 9, D2: „Ton einschalten“ steht da, wenn der Fernseher „stumm“ meldet oder, wo er nichts meldet, Zapuno es gesendet hat.
    func testTonEinschaltenNurWennStumm() async throws {
        let (s, c) = pult(.lg)
        c.stand = TVVolume(level: 18, max: 100, muted: true)
        s.press(.mute)
        try await warte { await s.offersUnmute }
        c.stand = TVVolume(level: 18, max: 100)
        s.press(.mute)
        try await warte { await s.volume?.muted == false }
        XCTAssertFalse(s.offersUnmute, "die Meldung geht vor")
        let (r, stumm) = pult(.roku)
        stumm.stand = nil
        XCTAssertFalse(r.offersUnmute)
        r.press(.mute)
        try await warte { await r.offersUnmute }
        XCTAssertFalse(r.isMuted, "gemeldet hat er es nicht")
        // T1: Vielleicht war er schon stumm und ist jetzt laut. „Ton ein / aus“ stimmt in beiden Fällen.
        XCTAssertEqual(r.unmuteKey, "key.sound")
        XCTAssertEqual(s.unmuteKey, "key.unmute")
        r.press(.mute)
        try await warte { await !r.offersUnmute }
        r.press(.mute)
        try await warte { await r.offersUnmute }
        r.press(.volumeUp)
        try await warte { await !r.offersUnmute }
        r.press(.mute)
        try await warte { await r.offersUnmute }
        r.pause()
        XCTAssertFalse(r.offersUnmute, "in der Zwischenzeit kann alles geschehen sein")
        await r.resume()
        stumm.fehler = .timeout
        r.press(.mute)
        try await warte { await r.note == .timeout }
        XCTAssertFalse(r.offersUnmute, "kam nicht an")
    }

    /// R7: Ein LG in Bereitschaft nimmt Text an, obwohl er aus ist: Das ist kein „Gesendet“.
    func testTextAnAusgeschaltetenIstNichtGesendet() async throws {
        let (s, c) = pult(.philips)
        s.offHold = 60
        s.press(.power)
        try await warte { await s.needsTurnOn }
        c.an = false
        let aus = await s.type("Tatort")
        XCTAssertFalse(aus)
        XCTAssertTrue(s.needsTurnOn, "die Seite zeigt „Am Fernseher einschalten“")
        XCTAssertEqual(s.said, T("tv.turnOn"))
        XCTAssertNil(s.lastError)
        c.an = true
        let an = await s.type("Tatort")
        XCTAssertTrue(an)
        XCTAssertFalse(s.needsTurnOn)
        XCTAssertTrue(s.isLit)
    }

    /// D3: Der kleine Fernseher in der Liste wird nur farbig, wenn der gewählte wirklich geantwortet hat.
    func testListeBehauptetNichts() async throws {
        let (s, c) = pult(.philips)
        let a = try XCTUnwrap(s.current), b = TVDevice(name: "Bad", brand: .roku, host: "192.0.2.2")
        s.add(b)
        s.select(a.id)
        XCTAssertEqual(s.listFace(of: a), .gray, "noch nicht gefragt")
        XCTAssertNil(s.spokenState)
        await s.probe()
        XCTAssertEqual(s.listFace(of: a), .lit)
        XCTAssertEqual(s.listFace(of: b), .gray, "nicht gewählt")
        s.show(.text("ARD"), .channel)
        XCTAssertEqual(s.listFace(of: a), .echo(.text("ARD"), .channel))
        XCTAssertEqual(s.listFace(of: b), .gray)
        try await warte { await s.echo == nil }
        c.stand = TVVolume(level: 18, max: 100, muted: true)
        await s.refreshVolume()
        XCTAssertEqual(s.listFace(of: a), .muted)
        c.an = false
        await s.probe()
        XCTAssertEqual(s.listFace(of: a), .off)
        XCTAssertEqual(s.spokenState, T("key.power"))
        s.isOpen = { _ in false }
        await s.probe(searching: false)
        XCTAssertEqual(s.listFace(of: a), .gray, "ohne Verbindung weder „Aus“ noch Farbe")
        XCTAssertEqual(s.spokenState, T("tv.silent"))
        // Kopplung fehlt (der Test-LG hat keinen Schlüssel).
        let (lg, _) = pult(.lg)
        await lg.probe()
        XCTAssertEqual(lg.link, .unpaired)
        XCTAssertEqual(lg.listFace(of: try XCTUnwrap(lg.current)), .gray)
        // Gewechselt: Was für den vorigen galt, gilt für den neuen nicht.
        s.isOpen = { _ in true }
        await s.probe()
        s.select(b.id)
        XCTAssertEqual(s.listFace(of: b), .gray)
        XCTAssertEqual(s.listFace(of: a), .gray)
    }

    /// Q5: Philips lehnt die Testtaste ab. Die Prüfung sagt „nicht unterstützt“, nicht wieder „Noch nicht geprüft“.
    func testPhilipsLehntDieTesttasteAb() async throws {
        let erlaubt = Schalter()
        let tv = try FakeTV(.http { request, _ in request.hasPrefix("GET") ? (200, #"{"name":"TV"}"#) : (erlaubt.an ? 200 : 403, "") })
        let port = try await tv.start()
        defer { tv.stop() }
        let d = TVDevice(name: "Philips", brand: .philips, host: "localhost")
        let s = TVStore(defaults: eigene()) { PhilipsClient(device: $0, base: "http://localhost:\(port)") }
        s.search = { _ in [] }
        s.add(d)
        let vorher = await s.access(to: d)
        XCTAssertEqual(vorher, .untested)
        await s.tryKey()
        let danach = await s.access(to: d)
        XCTAssertEqual(danach, .unsupported)
        XCTAssertTrue(s.refusedKey, "der Knopf bleibt „Start testen“")
        let zeilen = ConnectionCheck.evaluate(onWifi: true, sameSubnet: true, reachable: true, access: danach, ms: 5)
        XCTAssertEqual(zeilen.nextStepKey, "err.model")
        XCTAssertFalse(zeilen.needsPairing)
        erlaubt.an = true
        await s.tryKey()
        let gut = await s.access(to: d)
        XCTAssertEqual(gut, .ok)
        XCTAssertFalse(s.refusedKey)
    }

    /// D2: Der Name der App steht erst im Fernseher, wenn er sie angenommen hat; sonst der ehrliche Satz.
    func testAppNameErstNachDemSenden() async throws {
        let (s, c) = pult(.lg)
        let app = TVApp(id: "n", name: "Netflix")
        c.fehler = .denied
        let nein = await s.launch(app)
        XCTAssertFalse(nein)
        XCTAssertNil(s.shown)
        XCTAssertEqual(s.note, .denied)
        XCTAssertNil(s.lastApp(for: c.device))
        c.fehler = nil
        let ja = await s.launch(app)
        XCTAssertTrue(ja)
        XCTAssertEqual(s.shown, "Netflix")
        XCTAssertEqual(s.tint, .steer)
        XCTAssertNil(s.note)
        // Er nimmt den Befehl an, sagt aber, dass er aus ist: Dann steht auch kein Name da.
        let (p, aus) = pult(.philips)
        p.offHold = 60
        p.press(.power)
        try await warte { await p.needsTurnOn }
        try await warte { await p.shown == nil }
        aus.an = false
        let dunkel = await p.launch(app)
        XCTAssertFalse(dunkel)
        XCTAssertNil(p.shown)
        XCTAssertTrue(p.needsTurnOn)
    }

    /// D1: „Stumm“ bleibt nur stehen, wo der Fernseher es meldet.
    func testStummNurWennGemeldet() async throws {
        let (s, c) = pult(.lg)
        c.stand = TVVolume(level: 18, max: 100, muted: true)
        s.press(.mute)
        try await warte { await s.isMuted }
        XCTAssertEqual(s.volume?.level, 18, "die letzte Zahl bleibt bekannt")
        let (r, stumm) = pult(.samsung)
        stumm.stand = nil
        r.press(.mute)
        try await warte { await r.shown == T("key.mute") }
        XCTAssertFalse(r.isMuted)
        XCTAssertFalse(TVStore(defaults: eigene()).isMuted)
    }

    /// P4: „Zugriff erlaubt“ erst nach einer angenommenen Taste.
    func testRokuErstNachEinerTaste() async throws {
        let erlaubt = Schalter()
        let tv = try FakeTV(.http { request, _ in request.hasPrefix("GET") || erlaubt.an ? (200, "<device-info></device-info>") : (403, "") })
        let port = try await tv.start()
        defer { tv.stop() }
        let d = TVDevice(name: "Roku", brand: .roku, host: "localhost")
        let s = TVStore(defaults: eigene()) { RokuClient(device: $0, base: "http://localhost:\(port)") }
        s.search = { _ in [] }
        s.add(d)
        let vorher = await s.access(to: d)
        XCTAssertEqual(vorher, .untested)
        XCTAssertFalse(ConnectionCheck.evaluate(onWifi: true, sameSubnet: true, reachable: true, access: vorher, ms: 5).allGood)
        await s.tryKey()
        let danach = await s.access(to: d)
        XCTAssertEqual(danach, .denied)
        let zeilen = ConnectionCheck.evaluate(onWifi: true, sameSubnet: true, reachable: true, access: danach, ms: 5)
        XCTAssertEqual(zeilen.nextStepKey, "check.allow.fail")
        // Am Fernseher erlaubt: Dieselbe Prüfung führt wieder hinaus.
        erlaubt.an = true
        await s.tryKey()
        let gut = await s.access(to: d)
        XCTAssertEqual(gut, .ok)
        XCTAssertTrue(tv.received.contains { $0.contains("/keypress/Home") })
    }

    func testRokuVerweigertSchonDieAuskunft() async throws {
        for status in [401, 403] {
            let tv = try FakeTV(.http { _, _ in (status, "") })
            let port = try await tv.start()
            defer { tv.stop() }
            do {
                try await RokuClient(device: TVDevice(name: "t", brand: .roku, host: "localhost"), base: "http://localhost:\(port)").connect()
                XCTFail("kein Fehler bei \(status)")
            } catch { XCTAssertEqual(error as? TVError, .denied) }
        }
    }
}

private final class Schalter: @unchecked Sendable { var an = false }
private final class Zaehlwerk: @unchecked Sendable { var n = 0 }

/// P1: LG mit „Quick Start+“ bleibt ausgeschaltet im WLAN. Ein zweites „Aus“ könnte ihn einschalten.
@MainActor
final class LGBereitschaftTests: XCTestCase {
    private final class Stand: @unchecked Sendable { var state = "Active"; var processing = ""; var kennt = true }

    private func aufbau(_ stand: Stand) async throws -> (FakeTV, TVStore, TVDevice) {
        let tv = try FakeTV(.socket { m in
            let o = TVMessage(text: m).object
            guard let id = o["id"] as? String else { return [] }
            if o["type"] as? String == "register" { return [#"{"type":"registered","id":"register_0","payload":{}}"#] }
            if (o["uri"] as? String ?? "").contains("getPowerState") {
                return stand.kennt
                    ? [#"{"type":"response","id":"\#(id)","payload":{"returnValue":true,"state":"\#(stand.state)","processing":"\#(stand.processing)"}}"#]
                    : [#"{"type":"error","id":"\#(id)","error":"404 no such service or method","payload":{}}"#]
            }
            return [#"{"type":"response","id":"\#(id)","payload":{"returnValue":true}}"#]
        })
        let port = try await tv.start()
        let d = TVDevice(name: "LG", brand: .lg, host: "localhost")
        let s = TVStore(defaults: eigene()) { LGClient(device: $0, base: "ws://localhost:\(port)", secret: { _ in "k" }) }
        s.search = { _ in [] }
        s.isOpen = { _ in true }
        s.offHold = 60
        s.add(d)
        return (tv, s, d)
    }

    private func aus(_ tv: FakeTV) -> Int { tv.received.filter { $0.contains("turnOff") }.count }

    func testKeinZweitesAusInBereitschaft() async throws {
        let stand = Stand()
        let (tv, s, _) = try await aufbau(stand)
        defer { tv.stop() }
        s.press(.power)
        try await warte { await s.isOff }
        XCTAssertEqual(aus(tv), 1)
        stand.state = "Active Standby"
        s.press(.power)
        try await Task.sleep(nanoseconds: 300_000_000)
        XCTAssertEqual(aus(tv), 1, "kein zweites turnOff")
        XCTAssertTrue(s.needsTurnOn)
        // Wieder an (Original-Fernbedienung): Eine andere Taste merkt es.
        stand.state = "Active"
        s.press(.volumeUp)
        try await warte { await s.isLit }
        // Jetzt schaltet ihn jemand mit der Original-Fernbedienung aus. Zapuno weiß es nicht und zeigt „Aus“: Vor dem Senden
        // fragt es, der Fernseher ist aus, und statt eines turnOff steht der Satz da.
        stand.state = "Active Standby"
        XCTAssertEqual(s.powerTitle, T("key.power"))
        s.press(.power)
        try await warte { await s.needsTurnOn }
        XCTAssertEqual(aus(tv), 1, "kein turnOff an einen, der schon aus ist")
        XCTAssertEqual(s.said, T("tv.turnOn"))
        XCTAssertNil(s.sheet)
        XCTAssertFalse(s.isLit)
        // Wieder an: Danach sendet „Aus“ wieder.
        stand.state = "Active"
        s.press(.volumeUp)
        try await warte { await !s.isOff }
        s.press(.power)
        try await warte { await s.isOff }
        XCTAssertEqual(aus(tv), 2)
    }

    /// Ohne Auskunft wird gesendet wie bisher: lieber einmal zu viel „Aus“ als eine tote Taste.
    func testOhneAuskunftWirdGesendet() async throws {
        let stand = Stand()
        stand.kennt = false
        let (tv, s, _) = try await aufbau(stand)
        defer { tv.stop() }
        s.press(.power)
        try await warte { await s.isOff }
        XCTAssertEqual(aus(tv), 1)
    }

    func testZustandsWoerter() {
        for (state, processing, an) in [("Active", "", true), ("Screen Off", "", true), ("Screen Saver", "Request Screen Saver", true), ("Active Standby", "", false),
                                        ("Suspend", "", false), ("Power Off", "", false), ("Active", "Prepare Active Standby", false), ("Active", "Request Power Off Logo", false)] {
            XCTAssertEqual(LGClient.isOn(["state": state, "processing": processing]), an, "\(state) \(processing)")
        }
        XCTAssertNil(LGClient.isOn(["returnValue": true]))
    }

    func testPhilipsZustand() async throws {
        for (antwort, status, an) in [(#"{"powerstate":"On"}"#, 200, true), (#"{"powerstate":"Standby"}"#, 200, false), (#"{"powerstate":"StandbyKeep"}"#, 200, false), ("", 404, nil), ("{}", 200, nil)] as [(String, Int, Bool?)] {
            let tv = try FakeTV(.http { request, _ in request.contains("powerstate") ? (status, antwort) : (200, #"{"name":"TV"}"#) })
            let port = try await tv.start()
            defer { tv.stop() }
            let sagt = try await PhilipsClient(device: TVDevice(name: "t", brand: .philips, host: "localhost"), base: "http://localhost:\(port)").isOn()
            XCTAssertEqual(sagt, an, antwort)
        }
    }
}

/// D2: Im Dunkeln matte Flächen; alles, was man liest, hat mindestens 4,5 zu 1.
final class KontrastTests: XCTestCase {
    private func hell(_ c: Color, _ stil: UIUserInterfaceStyle) -> CGFloat {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(c).resolvedColor(with: UITraitCollection(userInterfaceStyle: stil)).getRed(&r, green: &g, blue: &b, alpha: &a)
        let l = [r, g, b].map { $0 <= 0.03928 ? $0 / 12.92 : pow(($0 + 0.055) / 1.055, 2.4) }
        return 0.2126 * l[0] + 0.7152 * l[1] + 0.0722 * l[2]
    }

    func testZeichenAufFlaechen() {
        let paare: [(String, Color, Color)] = [
            ("Sender", Palette.onChannel, Palette.channel), ("Ton", Palette.onTone, Palette.tone), ("Steuern und Ecktasten", Palette.onPad, Palette.pad),
            ("Stumm-Taste", Palette.ink, Palette.neutral), ("Stumm-Taste aus", Palette.sub, Palette.neutral),
            ("OK", Palette.onBlue, Palette.blue), ("Nummer am Lieblingssender", Palette.sub, Palette.channel), ("durchgestrichene Zahl", Palette.sub, Palette.tone),
            ("Wischfläche", Palette.ink, Palette.pad), ("Wischfläche klein", Palette.sub, Palette.pad), ("Antwort Sender", Palette.onEchoChannel, Palette.echoChannel),
            ("Antwort Ton", Palette.onEchoTone, Palette.echoTone), ("Antwort Ton leer", Palette.onEchoRest, Palette.echoRest),
            ("Antwort Steuern", Palette.onEchoSteer, Palette.echoSteer), ("stumm", Palette.onMute, Palette.mute), ("ohne Verbindung", Palette.sub, Palette.idle),
            ("OK ausgeschaltet", Palette.onOkOff, Palette.okOff), ("Ton einschalten auf der Tafel", Palette.onSound, Palette.sound),
            ("Einschalt-Satz", Palette.say, Palette.bg),
            // Kamera: weiß auf der Abdunklung, im ungünstigsten Fall vor einer weißen Wand.
            ("Kamera", Color.white, Color(red: 0.4 + 0.6 * 10 / 255, green: 0.4 + 0.6 * 12 / 255, blue: 0.4 + 0.6 * 20 / 255)),
            ("Ziffern der Adresse", Palette.ink, Palette.padKey)
        ]
        for stil in [UIUserInterfaceStyle.light, .dark] {
            for (was, a, b) in paare {
                let x = hell(a, stil), y = hell(b, stil)
                XCTAssertGreaterThanOrEqual((max(x, y) + 0.05) / (min(x, y) + 0.05), 4.5, "\(was) \(stil == .dark ? "dunkel" : "hell")")
            }
        }
        // Dunkel ist OK die einzige kräftige Taste; daneben leuchten nur der Pegel und der Fernseher, bei Sender, Ton und „Stumm“.
        for f in [Palette.channel, Palette.tone, Palette.pad, Palette.echoSteer, Palette.echoRest] {
            XCTAssertLessThan(hell(f, .dark), hell(Palette.blue, .dark) / 4)
        }
        for f in [Palette.echoChannel, Palette.echoTone, Palette.gauge, Palette.mute] { XCTAssertGreaterThan(hell(f, .dark), hell(Palette.blue, .dark)) }
    }

    /// Runde 11: Dunkles Gelb ist Oliv, dunkles Koralle Weinrot. Im Dunkeln ist eine Farbe darum entweder hell oder kühl, nie dunkel und warm.
    func testKeinOlivImDunkeln() {
        for (was, f) in [("Sender", Palette.channel), ("Ton", Palette.tone), ("Steuern", Palette.pad), ("Pegel", Palette.gauge), ("leerer Pegel", Palette.gaugeRest),
                         ("Antwort Ton", Palette.echoTone), ("Antwort Ton leer", Palette.echoRest), ("Antwort Sender", Palette.echoChannel), ("stumm", Palette.mute), ("ohne Verbindung", Palette.idle)] {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            UIColor(f).resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark)).getRed(&r, green: &g, blue: &b, alpha: &a)
            XCTAssertTrue(hell(f, .dark) > 0.4 || b >= max(r, g), was)
        }
        // Der Pegel hebt sich von seiner leeren Bahn deutlich ab.
        XCTAssertGreaterThan((hell(Palette.gauge, .dark) + 0.05) / (hell(Palette.gaugeRest, .dark) + 0.05), 3)
    }
}

/// Wer die App schon benutzt, verliert nichts: gespeichert mit der vorigen Fassung, gelesen mit dieser.
@MainActor
final class AlteDatenTests: XCTestCase {
    func testAllesBleibt() async throws {
        let d = eigene(), a = "7E1F0A52-3B3C-4E1E-9A54-0C7E8C0B7C11", b = "11111111-2222-3333-4444-555555555555"
        let liste = #"[{"id":"\#(a)","name":"Wohnzimmer","brand":"lg","host":"192.168.1.5","model":"OLED65C3","year":2023,"serial":"u1","ownName":"LG webOS","lastSeen":756000000},"#
            + #"{"id":"\#(b)","name":"Oma","brand":"samsung","host":"192.168.1.6","model":""}]"#
        d.set(Data(liste.utf8), forKey: "schaltpult.devices")
        d.set(b, forKey: "schaltpult.current")
        d.set(["x", "y"], forKey: "schaltpult.appOrder.\(b)")
        d.set("y", forKey: "schaltpult.lastApp.\(b)")
        let s = TVStore(defaults: d)
        XCTAssertEqual(s.devices.map(\.name), ["Wohnzimmer", "Oma"])
        XCTAssertEqual(s.devices.map(\.brand), [.lg, .samsung])
        XCTAssertEqual(s.devices[0].serial, "u1")
        let current = try XCTUnwrap(s.current)
        XCTAssertEqual(current.name, "Oma")
        // Unter dieser Kennung liegt der Kopplungs-Schlüssel im Schlüsselbund.
        XCTAssertEqual(current.id.uuidString, b)
        XCTAssertEqual(s.appOrder(for: current), ["x", "y"])
        XCTAssertEqual(s.lastApp(for: current), "y")
        XCTAssertEqual(Prefs.favouritesKey, "schaltpult.favourites")
        XCTAssertEqual(Favourite.list(from: "1|ARD,2|ZDF,").map(\.name), ["ARD", "ZDF", ""])
        XCTAssertEqual(Prefs.stageKey, "core.stage", "die Begrüßung erscheint nicht noch einmal")
        XCTAssertEqual(AppLang.key, "app.language")
    }

    func testKaeufeHeissenWieVorher() {
        let k = AppRecipe.config.subscriptions
        XCTAssertEqual(k.yearlyID, "schaltpult.voll.yearly")
        XCTAssertEqual(k.oneTime.lifetimeID, "schaltpult.voll.lifetime")
        XCTAssertEqual(AppRecipe.config.freeScans, 3)
        XCTAssertEqual(TVStore.freeDevices, 1)
    }
}
