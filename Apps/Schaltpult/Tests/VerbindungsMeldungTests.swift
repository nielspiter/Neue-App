import UIKit
import XCTest
@testable import Schaltpult

private final class Netz: @unchecked Sendable {
    var antwortet = false
    var fragen = 0
}

/// Die große Meldung auf dem Pult: was los ist, was hilft, ein Knopf. Sie geht von selbst, sobald der Fernseher wieder antwortet.
@MainActor
final class VerbindungsMeldungTests: XCTestCase {
    private func pult(_ brand: TVBrand, _ netz: Netz) throws -> TVStore {
        let ablage = try XCTUnwrap(UserDefaults(suiteName: "meldung.\(UUID().uuidString)"))
        let s = TVStore(defaults: ablage) { DemoClient(device: $0) }
        s.isOpen = { _ in netz.fragen += 1; return netz.antwortet }
        s.ownAddress = { nil }
        s.search = { _ in [] }
        s.silentHold = 0.1
        s.add(TVDevice(name: "Küche", brand: brand, host: "192.0.2.9"))
        return s
    }

    func testMeldungNenntGrundUndNaechstenSchritt() async throws {
        let netz = Netz(), s = try pult(.roku, netz)
        XCTAssertNil(NoticeWords(s), "Noch nicht gefragt: keine Behauptung")
        await s.probe()
        XCTAssertEqual(s.link, .silent)
        let stumm = try XCTUnwrap(NoticeWords(s))
        XCTAssertEqual(stumm.title, T("tv.silent"))
        XCTAssertEqual(stumm.text, T("check.reach.fail"))
        XCTAssertEqual(stumm.button, T("check.title"))
        XCTAssertEqual(stumm.action, .check)
        netz.antwortet = true
        await s.probe()
        XCTAssertEqual(s.link, .ready)
        XCTAssertNil(NoticeWords(s))
    }

    /// Ein LG ohne Schlüssel antwortet, kennt Zapuno aber nicht.
    func testOhneKopplungFuehrtDerKnopfZumKoppeln() async throws {
        let netz = Netz()
        netz.antwortet = true
        let s = try pult(.lg, netz)
        await s.probe()
        XCTAssertEqual(s.link, .unpaired)
        XCTAssertEqual(NoticeWords(s)?.action, .pair)
        XCTAssertEqual(NoticeWords(s)?.title, T("tv.repair"))
    }

    func testMeldungGehtVonSelbst() async throws {
        let netz = Netz(), s = try pult(.roku, netz)
        await s.probe()
        XCTAssertEqual(s.link, .silent)
        let vorher = netz.fragen
        let warten = Task { await s.awaitReply() }
        try await Task.sleep(nanoseconds: 600_000_000)
        XCTAssertGreaterThan(netz.fragen, vorher, "fragt von selbst nach")
        XCTAssertEqual(s.link, .silent)
        netz.antwortet = true
        // Endet von selbst, ohne Druck.
        await warten.value
        XCTAssertEqual(s.link, .ready)
    }

    /// Im Hintergrund wird nicht gefragt, und mit der Seite endet das Fragen.
    func testKeineFragenImHintergrund() async throws {
        let netz = Netz(), s = try pult(.roku, netz)
        await s.probe()
        s.pause()
        let vorher = netz.fragen
        let warten = Task { await s.awaitReply() }
        try await Task.sleep(nanoseconds: 400_000_000)
        XCTAssertEqual(netz.fragen, vorher)
        warten.cancel()
        await warten.value
        XCTAssertEqual(netz.fragen, vorher)
        XCTAssertEqual(s.link, .silent)
    }

    /// „Ein / Aus“ bleibt ohne Antwort nur dort kräftig, wo der Befehl den Fernseher auch einschalten kann.
    func testEinAusNurWoEsWeckenKann() async throws {
        for (marke, hilft) in [(TVBrand.roku, true), (.samsung, true), (.sony, true), (.androidTV, true), (.lg, false), (.philips, false)] {
            let s = try pult(marke, Netz())
            XCTAssertTrue(s.powerMayHelp, "\(marke): verbunden")
            await s.probe()
            XCTAssertEqual(s.link, .silent, "\(marke)")
            XCTAssertEqual(s.powerMayHelp, hilft, "\(marke)")
        }
    }

    private let schirme: [(CGFloat, CGFloat, CGFloat)] = [
        (320, 568, 20), (320, 693, 24), (375, 667, 20), (375, 812, 50), (390, 844, 47), (393, 852, 59), (402, 874, 62), (420, 912, 68), (440, 956, 62), (820, 1180, 24)
    ]

    /// Jede Meldung passt in jeder Sprache ganz in ihr Feld, und das Feld berührt weder Säulen noch untere Reihe.
    func testMeldungPasstUeberall() throws {
        for code in AppLang.codes {
            let b = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)), code)
            let t = { (k: String) in b.localizedString(forKey: k, value: "FEHLT", table: nil) }
            let meldungen = [
                NoticeWords(title: t("tv.silent"), text: t("check.reach.fail"), button: t("check.title"), action: .check),
                NoticeWords(title: t("tv.silent"), text: t("err.access.maybe"), button: t("check.title"), action: .check),
                NoticeWords(title: t("search.access"), text: t("err.access"), button: "Einstellungen öffnen", action: .settings),
                NoticeWords(title: t("tv.repair"), text: t("err.pair"), button: t("devices.repair"), action: .pair)
            ]
            for (w, h, top) in schirme { for large in [false, true] {
                let l = PultLayout(size: CGSize(width: w, height: h), safeTop: top, large: large), feld = l.notice
                XCTAssertGreaterThanOrEqual(feld.minY - l.channel.maxY, 7.9, "\(w)x\(h) \(large)")
                XCTAssertLessThanOrEqual(feld.maxY, l.rowY - l.rowHeight / 2 + 0.1, "\(w)x\(h) \(large)")
                for m in meldungen {
                    let was = "\(code) \(w)x\(h) \(large) „\(m.title)“", look = NoticeLook(m, layout: l)
                    XCTAssertFalse([m.title, m.text, m.button].contains("FEHLT"), was)
                    XCTAssertGreaterThanOrEqual(look.title, 18, was)
                    XCTAssertGreaterThanOrEqual(look.text, 14.5, was)
                    XCTAssertGreaterThanOrEqual(look.buttonHeight, 44, was)
                    XCTAssertLessThanOrEqual(Fit.width(m.title, look.title), look.room + 0.5, was)
                    XCTAssertLessThanOrEqual(Fit.width(m.button, look.button), look.room - 31.5, was)
                    let font = UIFont.systemFont(ofSize: look.text)
                    let platz = CGSize(width: look.room, height: 2000)
                    let hoch: CGFloat = (m.text as NSString).boundingRect(with: platz, options: [.usesLineFragmentOrigin], attributes: [.font: font], context: nil).height
                    XCTAssertLessThanOrEqual(hoch, look.textHeight + 1, was)
                }
            } }
        }
    }
}
