import XCTest
import SwiftUI
import UIKit
@testable import Kartenwert

/// Ordnerseiten, Beträge, Zahlformen, Farben.
@MainActor
final class BinderAndTextTests: XCTestCase {
    private func entry(_ number: String, set: String = "Glutküste", game: String = "other") -> BinderEntry {
        BinderEntry(id: UUID(), game: game, set: set, number: number)
    }

    // MARK: Ordner

    func testPrintedNumbers() {
        XCTAssertEqual(BinderPages.printed("112/180"), BinderPages.Printed(value: 112, total: 180, width: 3))
        XCTAssertEqual(BinderPages.printed("025"), BinderPages.Printed(value: 25, total: nil, width: 3))
        XCTAssertNil(BinderPages.printed("LOB-EN005"))
        XCTAssertNil(BinderPages.printed("TG12/TG30"))
        XCTAssertNil(BinderPages.printed(""))
    }

    func testMissingNumbersStayVisible() throws {
        let cards = [entry("112/180"), entry("110/180")]
        let sheet = try XCTUnwrap(BinderPages.sheets(cards).first)
        XCTAssertEqual(BinderPages.sheets(cards).count, 1)
        XCTAssertEqual(sheet.pockets.count, 9)
        XCTAssertEqual(sheet.pockets[0], .missing("109"))
        XCTAssertEqual(sheet.pockets[1], .card(cards[1].id))
        XCTAssertEqual(sheet.pockets[3], .card(cards[0].id))
        XCTAssertEqual(sheet.owned, 2)
        XCTAssertEqual(sheet.total, 180)
    }

    func testNoGapBeyondTheEndOfTheSet() throws {
        let sheet = try XCTUnwrap(BinderPages.sheets([entry("010/012")]).first)
        XCTAssertEqual(sheet.pockets[2], .missing("012"))
        XCTAssertEqual(sheet.pockets[3], .free)
    }

    func testEveryCardAppearsExactlyOnce() {
        let cards = [entry("1/20"), entry("1/20"), entry("20/20"), entry("SWSH001"), entry("5", set: ""), entry("7/20", game: "magic")]
        let ids = BinderPages.sheets(cards).flatMap(\.pockets).compactMap { pocket -> UUID? in
            if case .card(let id) = pocket { return id }
            return nil
        }
        XCTAssertEqual(ids.count, cards.count)
        XCTAssertEqual(Set(ids), Set(cards.map(\.id)))
        XCTAssertEqual(Set(BinderPages.sheets(cards).map(\.id)).count, BinderPages.sheets(cards).count, "Seiten-Kennungen sind eindeutig")
    }

    /// Nummern über der Set-Größe sind Sonderkarten: Sie zählen extra und erzeugen keine Lücken.
    func testSpecialCardsAreCountedApart() throws {
        let full = (1...197).map { entry("\($0)/197") }, special = entry("201/197")
        let sheets = BinderPages.sheets(full + [special])
        let first = try XCTUnwrap(sheets.first), last = try XCTUnwrap(sheets.last)
        XCTAssertEqual(first.owned, 197)
        XCTAssertEqual(first.total, 197)
        XCTAssertEqual(first.extra, 1)
        XCTAssertEqual(first.progress, TN("binder.extra", 1, T("binder.progress", 197, 197), 1))
        XCTAssertEqual(last.pockets, [.card(special.id)] + Array(repeating: .free, count: 8))
        XCTAssertEqual(last.pageInSet?.page, 23, "197 Nummern brauchen 22 Seiten, die Sonderkarte steckt dahinter")
        XCTAssertEqual(last.pageInSet?.count, 23)
        XCTAssertFalse(sheets.flatMap(\.pockets).contains { if case .missing = $0 { return true } else { return false } }, "Dem vollen Set fehlt nichts")
        let old = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(old, forKey: AppLang.key) }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        XCTAssertEqual(first.progress, "197 von 197 Karten und 1 Sonderkarte")
        XCTAssertEqual(BinderPages.sheets([entry("5/197")]).first?.progress, "1 von 197 Karten")
    }

    /// Dasselbe Set auf Deutsch und Englisch steckt in einem Ordner; verschiedene Sets bleiben getrennt.
    func testOneBinderPerSetInEveryLanguage() {
        func card(_ set: String, _ number: String, code: String, language: String) -> BinderEntry {
            BinderEntry(id: UUID(), game: "pokemon", set: set, number: number, code: code, language: language)
        }
        let german = card("Obsidianflammen", "125/197", code: "SV03", language: "DE")
        let german2 = card("Obsidianflammen", "12/197", code: "sv3", language: "DE")
        let english = card("Obsidian Flames", "26/197", code: "SV3", language: "EN")
        let sheets = BinderPages.sheets([german, german2, english])
        XCTAssertEqual(BinderBook.firstSheets(sheets).count, 1)
        XCTAssertEqual(sheets.first?.set, "Obsidianflammen", "Der häufigste Name steht oben")
        XCTAssertEqual(sheets.first?.owned, 3)
        XCTAssertEqual(Set(BinderBook.ownSets(sheets).flatMap(\.ids)), [german.id, german2.id, english.id])
        XCTAssertEqual(BinderPages.sets([german, card("Obsidian Flames", "26/200", code: "SV3", language: "EN")]).count, 2, "Andere Set-Größe")
        XCTAssertEqual(BinderPages.sets([german, card("Paradox Rift", "26/197", code: "SV4", language: "EN")]).count, 2, "Anderes Kürzel")
        XCTAssertEqual(BinderPages.sets([german, card("Obsidian Flames", "26/197", code: "", language: "EN")]).count, 2, "Ohne Kürzel keine Behauptung")
        XCTAssertEqual(BinderPages.sets([german, card("Promos", "26/197", code: "SV3", language: "DE")]).count, 2, "Gleiche Sprache, anderer Name")
    }

    /// „&“ und „und“ im Set-Namen sind dasselbe, in jeder Sprache; andere Namen bleiben getrennt.
    func testAndInTheSetNameMakesNoSecondBinder() {
        for (first, second) in [("Karmesin & Purpur", "Karmesin und Purpur"), ("Scarlet & Violet", "Scarlet and Violet"), ("Écarlate & Violet", "Écarlate et Violet"),
                                ("Escarlata & Púrpura", "Escarlata y Púrpura"), ("Scarlatto&Violetto", "Scarlatto e Violetto")] {
            XCTAssertEqual(BinderPages.sets([entry("1/198", set: first), entry("2/198", set: second)]).count, 1, first)
        }
        XCTAssertEqual(BinderPages.sets([entry("1/198", set: "Karmesin & Purpur"), entry("2/198", set: "Karmesin")]).count, 2)
        XCTAssertNotEqual(BinderPages.plainSet("Serie E"), BinderPages.plainSet("Serie &"), "Ein einzelner Buchstabe am Ende gehört zum Namen")
    }

    /// Eine falsch gelesene Set-Größe macht aus dem Set kein kleines mit Sonderkarten.
    func testMisreadSetSizeDoesNotShrinkTheSet() throws {
        let sheet = try XCTUnwrap(BinderPages.sheets([entry("150/197"), entry("20/19")]).first)
        XCTAssertEqual(sheet.total, 197)
        XCTAssertEqual(sheet.owned, 2)
        XCTAssertEqual(sheet.extra, 0)
        XCTAssertEqual(BinderPages.sheets([entry("5/19"), entry("6/19"), entry("7/197")]).first?.total, 19, "Sonst zählt die häufigste")
    }

    func testNinePocketsFitOnTheScreen() {
        // Freie Fläche auf iPhone 16 und SE (ohne Kopfzeile und Menüleiste).
        for size in [CGSize(width: 393, height: 649), CGSize(width: 375, height: 533)] {
            let pocket = BinderBook.pocketWidth(in: size, caption: 20)
            XCTAssertLessThanOrEqual(pocket * 3 + 2 * BinderBook.columnGap(size.width, pocket: pocket), size.width - 40 + 0.01)
            XCTAssertGreaterThan(pocket, 70)
        }
        XCTAssertGreaterThan(BinderBook.pocketWidth(in: CGSize(width: 393, height: 649), caption: 20), 88)
    }

    /// Neue Gestaltung: Drei Fächer füllen die Albumseite, jeder Preis hat Abstand zur Karte und zur Naht, und nur das kleine iPhone rollt.
    func testAlbumPageFitsAndPricesHaveRoom() {
        for size in [CGSize(width: 420, height: 709), CGSize(width: 393, height: 649), CGSize(width: 375, height: 533)] {
            let pocket = BinderBook.albumPocket(in: size, caption: 20)
            let cell = AlbumPage.cellWidth(size.width)
            XCTAssertEqual(cell * 3, size.width - 2 * AlbumPage.margin, accuracy: 0.01)
            XCTAssertLessThanOrEqual(pocket, cell - 2 * AlbumPage.aside + 0.01)
            XCTAssertGreaterThanOrEqual(pocket, 74 - 0.01, "\(size)")
            let height = AlbumPage.cellHeight(pocket: pocket, caption: 20)
            XCTAssertEqual(height, AlbumPage.top + pocket / cardAspect + AlbumPage.priceGap + 20 + AlbumPage.bottom, accuracy: 0.01)
            if size.height > 600 { XCTAssertLessThan(height * 3, size.height - 170, "Passt ohne Rollen: \(size)") }
        }
        XCTAssertGreaterThanOrEqual(AlbumPage.priceGap, 6)
        XCTAssertGreaterThanOrEqual(AlbumPage.bottom, 8)
        XCTAssertGreaterThanOrEqual(BinderBook.markWidth(280), 44, "Seitenzahlen bleiben gut zu treffen")
    }

    /// Im Streifen passt immer eine ungerade Zahl ganzer Seiten: Die offene steht in der Mitte, keine ist angeschnitten.
    func testStripShowsWholePagesOnly() {
        for available: CGFloat in [280, 335, 353, 362, 390, 400] {
            let width = BinderBook.markWidth(available)
            XCTAssertGreaterThanOrEqual(width, 44)
            let count = (available + 2) / (width + 2)
            XCTAssertEqual(count, count.rounded(), accuracy: 0.001, "\(available)")
            XCTAssertEqual(Int(count.rounded()) % 2, 1, "\(available)")
        }
    }

    /// Über dem Streifen steht, wie viele Karten auf der offenen Seite fehlen.
    func testPageLineCountsTheGaps() throws {
        let sheet = try XCTUnwrap(BinderPages.sheets([entry("110/180"), entry("112/180"), entry("114/180")]).first)
        XCTAssertEqual(BinderBook.pageLine(sheet, page: 13, count: 20), TN("binder.pageMissing", 6, T("binder.page", 13, 20), 6))
        var full = sheet
        full.pockets = Array(repeating: .free, count: 9)
        XCTAssertEqual(BinderBook.pageLine(full, page: 13, count: 20), T("binder.page", 13, 20))
    }

    /// Der Streifen zeigt alle Seiten des Sets und öffnet nur solche mit Karten.
    func testStripKnowsThePagesOfItsSet() throws {
        let sheets = BinderPages.sheets([entry("1/180"), entry("112/180"), entry("5/20", set: "Anderes"), entry("LOB-EN005")])
        let sheet = try XCTUnwrap(sheets.first { $0.page == 13 })
        let own = BinderBook.pages(of: sheet, in: sheets)
        XCTAssertEqual(own.keys.sorted(), [1, 13])
        XCTAssertEqual(BinderBook.filled(own[1]), [true] + Array(repeating: false, count: 8))
        XCTAssertEqual(BinderBook.filled(nil).count, 9)
        XCTAssertEqual(BinderBook.firstSheets(sheets).count, 2, "Zwei Sets zur Auswahl")
    }

    /// „Nur meine“ zeigt jede eigene Karte genau einmal, Set für Set, ohne Lücken.
    func testOnlyMineShowsEveryCardWithoutGaps() {
        let cards = [entry("112/180"), entry("1/180"), entry("5/20", set: "Anderes"), entry("LOB-EN005")]
        let sheets = BinderPages.sheets(cards), sets = BinderBook.ownSets(sheets)
        XCTAssertEqual(sets.count, BinderBook.firstSheets(sheets).count)
        XCTAssertEqual(sets.flatMap(\.ids).count, cards.count)
        XCTAssertEqual(Set(sets.flatMap(\.ids)), Set(cards.map(\.id)))
        for available in [CGFloat(335), 353, 780] {
            let columns = OwnCards.columns(available)
            XCTAssertGreaterThanOrEqual(columns.count, 2)
            XCTAssertLessThanOrEqual(columns.width * CGFloat(columns.count) + 25 * CGFloat(columns.count - 1), available + 0.01)
        }
    }

    /// 180 Nummern stecken auf 20 Seiten; Nummer 112 liegt auf Seite 13.
    func testPageInTheSet() throws {
        let page = try XCTUnwrap(BinderPages.sheets([entry("112/180")]).first?.pageInSet)
        XCTAssertEqual(page.page, 13)
        XCTAssertEqual(page.count, 20)
        XCTAssertNil(BinderPages.sheets([entry("112")]).first?.pageInSet, "Ohne gedruckte Set-Größe keine Behauptung")
        XCTAssertNil(BinderPages.sheets([entry("LOB-EN005")]).first?.pageInSet)
    }

    // MARK: Beträge

    func testAmountsRoundTripInEveryLanguage() {
        for id in ["de_DE", "en_US", "fr_FR", "es_ES", "it_IT", "pt_PT", "nl_NL", "pl_PL", "de_CH"] {
            let locale = Locale(identifier: id)
            for value in [0.35, 7, 12.5, 1_250, 12_345.6] {
                XCTAssertEqual(AmountText.parse(AmountText.string(value, locale: locale), locale: locale) ?? -1, value, accuracy: 0.001, "\(id) \(value)")
            }
        }
        XCTAssertNil(AmountText.parse("abc", locale: Locale(identifier: "de_DE")))
    }

    func testPluralForms() {
        XCTAssertEqual([0, 1, 2].map { PluralForm.of($0, language: "de") }, ["other", "one", "other"])
        XCTAssertEqual([0, 1, 2].map { PluralForm.of($0, language: "fr") }, ["one", "one", "other"])
        XCTAssertEqual([1, 2, 4, 5, 12, 22, 25].map { PluralForm.of($0, language: "pl") }, ["one", "few", "few", "other", "other", "few", "other"])
    }

    func testCountedTextsExistInAllForms() throws {
        for code in AppLang.codes {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in ["start.free", "start.priced", "change.priced", "change.these", "start.unpriced", "start.more", "paywall.trialDays", "count.cards", "count.coins", "count.pieces", "pile.title", "bundle.title", "binder.refreshed", "next.refresh.title", "value.foreign", "detail.total", "binder.extra", "value.old", "value.doubt"] {
                for form in ["one", "few", "other"] {
                    XCTAssertNotEqual(bundle.localizedString(forKey: "\(key).\(form)", value: "FEHLT", table: nil), "FEHLT", "\(code) \(key).\(form)")
                }
            }
        }
    }

    // MARK: Aussehen

    func testHistoryAxis() {
        let domain = ValueHistoryChart.yDomain([100, 101])
        XCTAssertGreaterThan(domain.upperBound - domain.lowerBound, 20, "Ein Euro Unterschied sieht nicht nach einem Sprung aus")
        XCTAssertTrue(domain.contains(100) && domain.contains(101))
        let wide = ValueHistoryChart.yDomain([0, 1_120])
        XCTAssertGreaterThanOrEqual(wide.lowerBound, 0)
        XCTAssertTrue(wide.contains(1_120))
        XCTAssertGreaterThan(ValueHistoryChart.yDomain([]).upperBound, 0)
        let days = (0..<7).map { Date(timeIntervalSince1970: Double($0) * 2_600_000) }
        let six = Array(days.prefix(6))
        XCTAssertEqual(ValueHistoryChart.axisDates(six), six)
        XCTAssertEqual(ValueHistoryChart.axisDates(six, isLarge: true), [days[0], days[5]], "Große Schrift: nur Anfang und Ende")
        XCTAssertEqual(ValueHistoryChart.axisDates(days), [days[0], days[6]], "Mehr als sechs Monate stoßen zusammen")
        XCTAssertEqual(ValueHistoryChart.axisDates([days[0]]), [days[0]])
    }

    /// Die Verlaufslinie reicht über die volle Breite, die Punkte stehen in zeitlicher Folge.
    func testHistoryLineUsesTheWholeWidth() throws {
        let points = ["2026-07", "2026-08", "2026-09", "2026-12"].enumerated().map { Valuation.MonthValue(month: $0.element, value: 48 + Double($0.offset)) }
        let spots = HistoryLine.spots(points, width: 353)
        XCTAssertEqual(try XCTUnwrap(spots.first).x, HistoryLine.inset, accuracy: 0.01)
        XCTAssertEqual(try XCTUnwrap(spots.last).x, 353 - HistoryLine.inset, accuracy: 0.01)
        XCTAssertEqual(spots.map(\.x), spots.map(\.x).sorted())
        XCTAssertGreaterThan(spots[3].x - spots[2].x, spots[2].x - spots[1].x, "Drei Monate Abstand sind breiter als einer")
        XCTAssertLessThan(spots[3].y, spots[0].y, "Mehr wert steht höher")
        XCTAssertTrue(HistoryLine.spots([], width: 353).isEmpty)
    }

    /// Die kleine Linie der Wertseite zeigt denselben Verlauf und bleibt samt Beschriftung in ihrem Feld.
    func testSmallHistoryLineStaysInItsField() throws {
        let points = ["2026-08", "2026-09", "2026-10", "2027-01"].enumerated().map { Valuation.MonthValue(month: $0.element, value: 148 + 5 * Double($0.offset)) }
        XCTAssertGreaterThanOrEqual(points.count, ChangeLine.least)
        for height in [CGFloat(52), 62, 64, 84] {
            let spots = ChangeLine.spots(points, width: 240, height: height)
            XCTAssertEqual(try XCTUnwrap(spots.first).x, ChangeLine.inset, accuracy: 0.01)
            XCTAssertEqual(try XCTUnwrap(spots.last).x, 240 - ChangeLine.inset, accuracy: 0.01)
            XCTAssertTrue(spots.allSatisfy { $0.y >= 0 && $0.y <= height })
            XCTAssertLessThan(spots[3].y, spots[0].y, "Mehr wert steht höher")
        }
        XCTAssertEqual(ChangeLine.middle(2, label: 34, height: 62), 17)
        XCTAssertEqual(ChangeLine.middle(30, label: 34, height: 62), 30)
        XCTAssertEqual(ChangeLine.middle(60, label: 34, height: 62), 45)
        XCTAssertEqual(ChangeLine.middle(10, label: 70, height: 62), 31)
        XCTAssertTrue(ChangeLine.spots([], width: 240, height: 62).isEmpty)
    }

    /// Fehlt der Preis, sagt die Liste, was zu tun ist.
    func testListOffersTheNextStepInsteadOfUnknown() {
        XCTAssertEqual(PieceRow.price(.unknown, currency: "EUR"), T("coin.price.add"))
        XCTAssertEqual(PieceRow.price(.open, currency: "EUR"), T("choose.navTitle"))
        XCTAssertEqual(PieceRow.price(.own(unit: 2, date: .now), currency: "EUR", quantity: 3), valueText(6))
    }

    /// Kein kurzes Wort allein in der letzten Zeile; der Wortlaut bleibt gleich.
    func testLastWordsStayTogether() {
        XCTAssertEqual(keepTogether("Sammlung und Marktpreise bleiben ohne Abo frei."), "Sammlung und Marktpreise bleiben ohne\u{00A0}Abo\u{00A0}frei.")
        XCTAssertEqual(keepTogether("Zwei Wörter"), "Zwei Wörter")
        XCTAssertTrue(keepTogether("Kupisz w sklepie i masz spokój na bardzo długo").contains("w\u{00A0}sklepie i\u{00A0}masz"))
        let text = "Od 1\u{00A0}stycznia 2027: 29,99\u{00A0}zł rocznie. Możesz anulować w każdej chwili."
        XCTAssertEqual(keepTogether(text).replacingOccurrences(of: "\u{00A0}", with: " "), text.replacingOccurrences(of: "\u{00A0}", with: " "))
    }

    /// Die Tastatur lässt das erste Bild einer Seite nicht schrumpfen, ein höherer Knopf schon.
    func testPageHeightIgnoresTheKeyboard() {
        XCTAssertEqual(KWPageSpace.settled(old: 0, new: 630), 630)
        XCTAssertEqual(KWPageSpace.settled(old: 630, new: 330), 630)
        XCTAssertEqual(KWPageSpace.settled(old: 630, new: 580), 580)
    }

    func testGradingCostSteps() {
        XCTAssertEqual(ProfileScreen.gradingSteps.first, 10)
        XCTAssertEqual(ProfileScreen.gradingSteps.last, 200)
        XCTAssertTrue(ProfileScreen.gradingSteps.contains(Valuation.gradingCost))
    }

    /// Ohne Auskunft von Apple verspricht der Beleg keine Abbuchung.
    func testReceiptSaysOnlyWhatIsKnown() {
        func key(_ renews: Bool?, trial: Bool = false) -> String {
            SubscriptionReceipt.ReceiptInfo(productID: "x", periodEnd: .now, isTrial: trial, willRenew: renews).dateKey
        }
        XCTAssertEqual(key(nil), "receipt.until")
        XCTAssertEqual(key(false), "receipt.ends")
        XCTAssertEqual(key(true), "receipt.next")
        XCTAssertEqual(key(true, trial: true), "receipt.firstPayment")
    }

    /// Unter dem Kaufknopf stehen Tag und Betrag der ersten Abbuchung, passend zur gewählten Laufzeit.
    func testPaywallTermsNameDayAndAmount() throws {
        let old = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(old, forKey: AppLang.key) }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        let now = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 25, hour: 12)))
        let year = CardPaywall.Offer(id: "y", isYearly: true, price: "29,99 €", perMonth: "2,50 €", trialDays: 7)
        let text = year.terms(now: now)
        XCTAssertTrue(text.contains("29,99 €") && text.contains("Januar") && text.contains("2027"), text)
        let month = CardPaywall.Offer(id: "m", isYearly: false, price: "5,99 €", perMonth: nil, trialDays: 7)
        XCTAssertTrue(month.terms(now: now).contains("5,99 € im Monat"), month.terms(now: now))
        XCTAssertFalse(text.contains("kündbar"), "Kündigen steht einmal, unter dem Knopf")
        // Ohne Gratis-Tage wird sofort abgebucht: kein späteres Datum versprechen.
        let direct = CardPaywall.Offer(id: "y", isYearly: true, price: "29,99 €", perMonth: "2,50 €", trialDays: 0)
        XCTAssertFalse(direct.terms(now: now).contains("2027"))
        XCTAssertTrue(direct.terms(now: now).contains("29,99 €"))
        // Sehr große Schrift: Betrag, Zeitraum und Verlängerung stehen fest am Knopf.
        for offer in [year, month, direct] {
            XCTAssertTrue(offer.renewalLine.contains(offer.price) && offer.renewalLine.contains("verlängert sich"), offer.renewalLine)
            XCTAssertFalse(offer.renewalLine.contains("%"), offer.renewalLine)
        }
        XCTAssertNotEqual(year.renewalLine, direct.renewalLine, "Mit Gratis-Tagen „danach“")
    }

    // MARK: Geräte mit anderem Kalender

    /// Region Saudi-Arabien: islamischer Kalender, die Woche beginnt am Sonntag.
    private func islamic() throws -> Calendar {
        var calendar = Calendar(identifier: .islamicUmmAlQura)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Riyadh"))
        calendar.firstWeekday = 1
        return calendar
    }

    /// 17. Dezember 2026, 12 Uhr in Greenwich: überall derselbe Tag.
    private let noon = Date(timeIntervalSince1970: 1_797_508_800)

    func testCalendarIsGregorianAndKeepsDevice() throws {
        for device in [try islamic(), Calendar(identifier: .buddhist), Calendar(identifier: .persian)] {
            let own = AppLang.calendar(device: device)
            XCTAssertEqual(own.identifier, .gregorian)
            XCTAssertEqual(own.timeZone, device.timeZone)
            XCTAssertEqual(own.firstWeekday, device.firstWeekday)
        }
        var berlin = Calendar(identifier: .gregorian)
        berlin.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        berlin.firstWeekday = 2
        XCTAssertEqual(AppLang.calendar(device: berlin), berlin, "Wo der Kalender stimmt, ändert sich nichts")
    }

    func testDatesAreGregorianInEveryLanguage() throws {
        let old = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(old, forKey: AppLang.key) }
        let device = try islamic()
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            for text in [dateText(noon, device: device), longDateText(noon, device: device)] {
                XCTAssertTrue(text.contains("17") && text.contains("2026"), code + " " + text)
            }
        }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        XCTAssertEqual(longDateText(noon, device: device), "17.\u{00A0}Dezember\u{00A0}2026")
        XCTAssertEqual(ValueHistoryChart.monthShort(noon, device: device), "Dez")
        // 17. Juni 2026: dasselbe Jahr, aber ein anderes islamisches.
        let june = noon.addingTimeInterval(-183 * 86_400)
        XCTAssertEqual(ValueHistoryChart.monthLabel(june, now: noon, device: device), "Juni")
        XCTAssertTrue(ValueHistoryChart.monthLabel(june.addingTimeInterval(-365 * 86_400), now: noon, device: device).contains("2025"))
        let offer = CardPaywall.Offer(id: "y", isYearly: true, price: "29,99 €", perMonth: "2,50 €", trialDays: 7)
        XCTAssertTrue(offer.terms(now: noon, device: device).contains("24.\u{00A0}Dezember\u{00A0}2026"))
    }

    /// Der Leerraum der großen Zahl schrumpft nur zum Teil: Ziffern und Text berühren sich nie.
    func testPriceKeepsSomeAir() {
        for size in [44, 64, 84] as [CGFloat] {
            let trim = PriceBlock.trim(size), font = UIFont.systemFont(ofSize: size, weight: .light)
            XCTAssertLessThan(trim.top, font.ascender - font.capHeight)
            XCTAssertLessThan(trim.bottom, -font.descender)
        }
    }

    /// Mit Gratis-Tagen sagt die Bezahlseite in jeder Sprache, dass sich das Abo danach von selbst verlängert; ohne sie steht es genau
    /// einmal, in der Zeile über dem Knopf.
    func testPaywallSaysThatItRenews() throws {
        let trial = CardPaywall.notes(trialDays: 7, canRemind: true)
        XCTAssertEqual(trial.first, T("paywall.renews"))
        XCTAssertEqual(trial.last, T("paywall.free"))
        XCTAssertEqual(trial.count, 3)
        XCTAssertEqual(CardPaywall.notes(trialDays: 7, canRemind: false), [T("paywall.renews"), T("paywall.free")], "Keine Erinnerung versprechen, die nicht kommt")
        XCTAssertEqual(CardPaywall.notes(trialDays: 0, canRemind: true), [T("paywall.free")])
        let words = ["de": "verlängert", "en": "renew", "es": "renueva", "fr": "renouvel", "it": "rinnov", "nl": "verlengd", "pl": "odnawia", "pt": "renova"]
        for code in AppLang.codes {
            let bundle = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))))
            let word = try XCTUnwrap(words[code], code)
            for key in ["paywall.renews", "paywall.plain.year", "paywall.plain.month"] {
                let text = bundle.localizedString(forKey: key, value: "", table: nil)
                XCTAssertTrue(text.lowercased().contains(word), "\(code) \(key): \(text)")
            }
        }
    }

    /// In der größten Schrift bricht kein Wort in der Mitte: Zu breite Wörter machen den Text kleiner, andere bleiben groß.
    func testLargeTextShrinksOnlyForWideWords() {
        XCTAssertEqual(KWStyle.fitted("Zustand: fast neu", size: 53, width: 335), 53)
        let long = "Zentrierungsmessungsergebnis"
        let size = KWStyle.fitted(long, size: 53, width: 335)
        XCTAssertLessThan(size, 53)
        let width = (long as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: .semibold)]).width
        XCTAssertLessThanOrEqual(width, 335)
        XCTAssertEqual(KWStyle.fitted(long, size: 17, width: 50), 17, "Normale Schrift bleibt, wie sie ist")
    }

    func testLanguageCodes() {
        XCTAssertEqual(KWStyle.languageCode("Deutsch"), "DE")
        XCTAssertEqual(KWStyle.languageCode("English"), "EN")
        XCTAssertEqual(KWStyle.languageCode("Japanisch"), "JP")
        XCTAssertEqual(KWStyle.languageCode(""), "")
    }

    func testContrast() {
        let pairs: [(String, Color, Color, Double)] = [
            ("Knopf", KWStyle.onFg, KWStyle.fg, 4.5), ("Akzentknopf", KWStyle.onAc, KWStyle.ac, 4.5),
            ("gesperrter Knopf", KWStyle.onOff, KWStyle.off, 4.5), ("Messwert", KWStyle.ac, KWStyle.bg, 4.5),
            ("Text", KWStyle.fg, KWStyle.bg, 7), ("Nebentext", KWStyle.mute, KWStyle.bg, 4.5),
            ("Nebentext auf Fläche", KWStyle.mute, KWStyle.soft, 4.5), ("Pille", KWStyle.fg, KWStyle.soft, 4.5),
            ("Löschen", KWStyle.red, KWStyle.bg, 4.5), ("Zuwachs", KWStyle.gain, KWStyle.bg, 4.5)
        ]
        for style in [UIUserInterfaceStyle.light, .dark] {
            for (name, first, second, minimum) in pairs {
                XCTAssertGreaterThanOrEqual(contrast(first, second, UITraitCollection(userInterfaceStyle: style)), minimum, "\(name) \(style.rawValue)")
            }
        }
    }

    private func contrast(_ first: Color, _ second: Color, _ traits: UITraitCollection) -> Double {
        func luminance(_ color: Color) -> Double {
            var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
            UIColor(color).resolvedColor(with: traits).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
            func linear(_ value: CGFloat) -> Double {
                let v = Double(value)
                return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
        }
        let a = luminance(first), b = luminance(second)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }
}
