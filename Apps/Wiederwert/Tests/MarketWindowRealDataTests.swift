import XCTest
import WebKit
@testable import Wiederwert

/// Nachprüfung 22.12.2026 (N1–N5): das Fenster der Börse mit den ECHTEN Daten der App (`Video12Offer.steps` und
/// `MarketWindow.payload` über `Video12Offer.windowPayload`), nicht mit von Hand gebauten. Formulare nachgebaut, im Browser des
/// iPhones (WebKit) und mit demselben Beobachter wie in der App. Die echten Seiten verlangen eine Anmeldung, also nicht geprüft.
@MainActor
final class MarketWindowRealDataTests: XCTestCase {
    private var windows: [UIWindow] = []

    override func tearDown() async throws {
        windows.forEach { $0.isHidden = true }
        windows = []
    }

    private func item(price: Double = 1299) throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        PriceStep.apply(PriceDecision(askingPrice: price, origin: .own), to: item)
        return item
    }

    private let photo = Data([0xFF, 0xD8, 0xFF, 0xD9])

    private func payload(_ id: Boerse.ID, item: ClosetItem) -> MarketWindow.Payload {
        Video12Offer.windowPayload(for: item, boerse: id, showPrice: true, photos: [photo, photo])
    }

    /// Fenster wie in der App, sichtbar (sonst bremst WebKit die Zeitgeber), mit einer Seite unter der Adresse der Börse.
    private func holder(_ id: Boerse.ID, html: String, base: String? = nil, item: ClosetItem) throws -> MarketWebHolder {
        let holder = MarketWebHolder(boerse: Boerse.find(id), payload: payload(id, item: item))
        let view = holder.makeWebView()
        view.frame = CGRect(x: 0, y: 0, width: 390, height: 700)
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        let window = scene.map(UIWindow.init(windowScene:)) ?? UIWindow(frame: view.frame)
        window.addSubview(view)
        window.isHidden = false
        windows.append(window)
        let address = try XCTUnwrap(base.flatMap(URL.init(string:)) ?? MarketWindow.startURL(id))
        // Derselbe Ladeweg wie im Fenster, damit auch „Nochmal laden“ und ein Absturz der Seite geprüft sind.
        holder.open(html: "<meta name=viewport content='width=device-width'><body>" + html, base: address)
        return holder
    }

    private func value(_ script: String, _ holder: MarketWebHolder) async throws -> String {
        let view = try XCTUnwrap(holder.webView)
        return try await view.evaluateJavaScript("String(" + script + ")") as? String ?? ""
    }

    private func wait(_ seconds: Double, until done: () async throws -> Bool) async throws -> Bool {
        let end = Date().addingTimeInterval(seconds)
        while Date() < end {
            if try await done() { return true }
            try await Task.sleep(for: .milliseconds(250))
        }
        return try await done()
    }

    // MARK: N1: echte Daten für alle 7 Börsen

    func testEveryMarketplaceGetsTitleTextAndPrice() throws {
        let item = try item()
        for boerse in Boerse.all {
            let steps = Video12Offer.steps(for: item, boerse: boerse.id, showPrice: true)
            let payload = self.payload(boerse.id, item: item)
            XCTAssertFalse(payload.title.isEmpty, "\(boerse.name): Titel fehlt")
            XCTAssertEqual(payload.description, steps.first { $0.field == .description }?.value, boerse.name)
            XCTAssertFalse(payload.description.isEmpty, boerse.name)
            XCTAssertEqual(payload.price, "1299", boerse.name)
            XCTAssertEqual(payload.photos.count, 2, boerse.name)
            XCTAssertEqual(MarketWindow.wanted(payload), ["title", "description", "price", "photos"], boerse.name)
            if let shown = steps.first(where: { $0.field == .title })?.value { XCTAssertEqual(payload.title, shown, boerse.name) }
        }
    }

    func testMissingTitleIsReported() {
        let empty = MarketWindow.Payload(title: "", description: "Text", price: "28", photos: ["AA=="])
        XCTAssertTrue(MarketWindow.wanted(empty).contains("title"))
        XCTAssertTrue(MarketWindow.resultText("description,price,photos", boerse: Boerse.find(.kleinanzeigen), payload: empty)
            .contains(T("ww.window.missing", T("ww.window.field.title"))))
    }

    func testHandOverNoteSaysWhatIsCopied() throws {
        let item = try item()
        let kleinanzeigen = Video12Offer.steps(for: item, boerse: .kleinanzeigen, showPrice: true)
        XCTAssertEqual(Video12Offer.handOverNoteKey(kleinanzeigen), "ww277.publish.handOver.note.text", "nur die Beschreibung ist kopiert")
        XCTAssertFalse(Video12Offer.clipboardText(kleinanzeigen).hasPrefix(payload(.kleinanzeigen, item: item).title + "\n\n"))
        XCTAssertEqual(Video12Offer.handOverNoteKey(Video12Offer.steps(for: item, boerse: .vinted, showPrice: true)), "ww277.publish.handOver.note")
        XCTAssertEqual(T("ww277.publish.handOver.note.text", "Kleinanzeigen").components(separatedBy: "Kleinanzeigen").count, 3)
    }

    func testKleinanzeigenFormIsFilledWithoutATap() async throws {
        let item = try item()
        let holder = try holder(.kleinanzeigen, html: """
        <input id=ad-title><textarea id=ad-description></textarea><input id=ad-price-amount><input type=file multiple accept='image/*'>
        """, item: item)
        let filled = try await wait(20) { holder.filledAll }
        XCTAssertTrue(filled, "\(holder.done)")
        let title = try await value("document.getElementById('ad-title').value", holder)
        XCTAssertEqual(title, payload(.kleinanzeigen, item: item).title)
        let price = try await value("document.getElementById('ad-price-amount').value", holder)
        XCTAssertEqual(price, "1299")
        let files = try await value("document.querySelector('input[type=file]').files.length", holder)
        XCTAssertEqual(files, "2")
    }

    // MARK: N3: spät und in Schritten

    func testLateSecondStepIsFilledWithoutATap() async throws {
        let item = try item()
        let holder = try holder(.willhaben, html: """
        <div id=r><label>Titel<input id=t></label></div><script>setTimeout(function(){ r.innerHTML =
        '<label>Beschreibung<textarea id=b></textarea></label><label>Preis<input id=p value="0,00"></label><input type=file>' }, 30000)</script>
        """, item: item)
        let first = try await wait(25) { holder.done == ["title"] }
        XCTAssertTrue(first, "Schritt 1: \(holder.done)")
        let second = try await wait(45) { holder.filledAll }
        XCTAssertTrue(second, "Schritt 2: \(holder.done)")
        let price = try await value("document.getElementById('p').value", holder)
        XCTAssertEqual(price, "1299", "vorbelegte 0,00 ersetzt")
    }

    // MARK: M1, M3 (Nachprüfung 23.12.2026): nur melden, was stehen bleibt; auch nach eigener Eingabe fragen

    func testFieldsEmptiedByThePageAreFilledAgain() async throws {
        let item = try item()
        let holder = try holder(.vinted, html: """
        <label>Titel<input id=t></label><label>Beschreibung<textarea id=b></textarea></label><label>Preis<input id=p></label>
        <input id=f type=file multiple><script>window.fotos = 0; setTimeout(function(){
        [t, b, p, f].forEach(function(e){ e['__reactProps$x'] = {}; if (e !== f) e.value = ''; });
        f.addEventListener('change', function(){ window.fotos += f.files.length }); }, 3000)</script>
        """, item: item)
        // Vor dem Laden der Seite gibt es das Feld noch nicht: dann „noch nicht“ statt eines Fehlers.
        let kept = "!!document.getElementById('t') && document.getElementById('t').value !== '' && window.fotos === 2"
        let filled = try await wait(25) { try await self.value(kept, holder) == "true" && holder.filledAll }
        XCTAssertTrue(filled, "\(holder.done) \(holder.status ?? "")")
        let price = try await value("p.value", holder)
        XCTAssertEqual(price, "1299")
    }

    func testFieldsThatDoNotStayAreNotReported() async throws {
        let item = try item()
        let holder = try holder(.vinted, html: """
        <label>Titel<input id=t></label><label>Beschreibung<textarea id=b></textarea></label>
        <script>setInterval(function(){ t.value = '' }, 100)</script>
        """, item: item)
        let told = try await wait(20) { holder.done == ["description"] }
        XCTAssertTrue(told, "\(holder.done)")
        try await Task.sleep(for: .seconds(9))
        XCTAssertEqual(holder.done, ["description"])
        let open = [T("ww.window.field.title"), T("ww.window.field.price"), T("ww.window.field.photos")].joined(separator: ", ")
        XCTAssertTrue(holder.status?.contains(T("ww.window.missing", open)) == true, holder.status ?? "")
    }

    func testStandSplitsTheSecondLook() {
        let stand = MarketWindow.Stand("title,!price,?description,login,!title")
        XCTAssertEqual(stand.kept, ["title"])
        XCTAssertEqual(stand.lost, ["price"])
        XCTAssertEqual(stand.own, ["description"])
        XCTAssertTrue(MarketWindow.Stand("").isEmpty)
    }

    func testOwnEntryWithoutAKnownFieldAsksWhenClosing() async throws {
        let item = try item()
        let holder = try holder(.ricardo, html: "<input id=x aria-label=Bezeichnung>", item: item)
        let loaded = try await wait(10) { try await self.value("document.getElementById('x') !== null", holder) == "true" }
        XCTAssertTrue(loaded)
        XCTAssertFalse(holder.worthAsking)
        // Echte Tasten gibt es im Test nicht; dass der Beobachter bei ihnen so meldet, prüft qa/schwere-formulare.js.
        let view = try XCTUnwrap(holder.webView)
        view.evaluateJavaScript("window.webkit.messageHandlers.wwFormular.postMessage('eingabe'); 1", in: nil, in: .defaultClient) { _ in }
        let asks = try await wait(10) { holder.worthAsking }
        XCTAssertTrue(asks)
        XCTAssertTrue(holder.done.isEmpty)
    }

    func testPriceFilterStaysEmpty() async throws {
        let item = try item()
        let holder = try holder(.tutti, html: "<input id=v name=priceFrom placeholder='Preis von'><input id=z name=zip placeholder=PLZ>", item: item)
        try await Task.sleep(for: .seconds(4))
        await holder.fillAgain()
        let values = try await value("v.value + z.value", holder)
        XCTAssertEqual(values, "")
        XCTAssertFalse(holder.worthAsking)
    }

    // MARK: N4: schwierige Felder, Unterrahmen, fremde Adressen

    func testShadowDOMAndRichTextInWebKit() async throws {
        let item = try item()
        let holder = try holder(.tutti, html: """
        <div id=h></div><label>Beschreibung</label><div class=ql-container><div class=ql-editor contenteditable=true style='min-height:60px'><p><br></p></div></div>
        <script>h.attachShadow({mode:'open'}).innerHTML = '<label>Titel<input></label><label>Preis<input></label>'</script>
        """, item: item)
        let filled = try await wait(20) { holder.done == ["title", "description", "price"] }
        XCTAssertTrue(filled, "\(holder.done) \(holder.status ?? "-") \(holder.log)")
    }

    // MARK: F4, F5 (Runde 4): wiederholt anstoßen, Fehler zeigen, nochmal laden

    private let form = """
    <label>Titel<input id=t></label><label>Beschreibung<textarea id=b></textarea></label><label>Preis<input id=p></label>
    """
    private let formFields: Set<String> = ["title", "description", "price"]

    func testLostAnswersAreTriedAgain() async throws {
        let holder = try holder(.tutti, html: form, item: item())
        holder.lostAnswers = 2
        let filled = try await wait(20) { holder.done == self.formFields }
        XCTAssertTrue(filled, "\(holder.done) \(holder.log)")
        XCTAssertFalse(holder.fillFailed)
    }

    func testFillingThatNeverWorksIsSaidAndTheButtonHelps() async throws {
        let holder = try holder(.tutti, html: form, item: item())
        holder.lostAnswers = 1000
        let said = try await wait(40) { holder.fillFailed }
        XCTAssertTrue(said, "\(holder.log)")
        XCTAssertEqual(holder.status, T("ww.window.trouble"))
        holder.lostAnswers = 0
        await holder.fillAgain()
        let filled = try await wait(15) { holder.done == self.formFields }
        XCTAssertTrue(filled, "\(holder.done) \(holder.log)")
        XCTAssertFalse(holder.fillFailed)
    }

    /// Beendet iOS das Programm der Seite, wäre das Fenster weiß: zweimal von selbst neu, danach eine Meldung.
    func testCrashedPageIsLoadedAndFilledAgain() async throws {
        let holder = try holder(.tutti, html: form, item: item())
        let view = try XCTUnwrap(holder.webView)
        let first = try await wait(20) { holder.done == self.formFields }
        XCTAssertTrue(first, "\(holder.log)")
        holder.webViewWebContentProcessDidTerminate(view)
        XCTAssertTrue(holder.done.isEmpty, "die Seite ist weg, also auch die Meldung")
        XCTAssertNil(holder.problem)
        let again = try await wait(20) { holder.done == self.formFields }
        XCTAssertTrue(again, "\(holder.done) \(holder.log)")
        for _ in 0..<MarketWindow.maxCrashReloads { holder.webViewWebContentProcessDidTerminate(view) }
        XCTAssertEqual(holder.problem, .failed)
        holder.loadAgain()
        XCTAssertNil(holder.problem)
        let third = try await wait(20) { holder.done == self.formFields }
        XCTAssertTrue(third, "\(holder.done) \(holder.log)")
    }

    func testPageThatNeverRestsIsStillFilled() async throws {
        let holder = try holder(.tutti, html: form + """
        <div id=x></div><script>var n = 0; setInterval(function(){ x.innerHTML = '<input name=n' + (n++) + '>' }, 300)</script>
        """, item: item())
        let filled = try await wait(20) { holder.done == self.formFields }
        XCTAssertTrue(filled, "\(holder.done) \(holder.log)")
    }

    func testStepInsideThePageIsFilled() async throws {
        let holder = try holder(.tutti, html: """
        <p id=k>Kategorie</p><script>setTimeout(function(){ location.hash = 'formular';
        document.body.innerHTML = '<label>Titel<input id=t></label>' }, 3000)</script>
        """, item: item())
        let filled = try await wait(20) { holder.done == ["title"] }
        XCTAssertTrue(filled, "\(holder.done) \(holder.log)")
    }

    func testOwnTextIsNeverOverwritten() async throws {
        let holder = try holder(.tutti, html: "<label>Titel<input id=t value='Mein Titel'></label><label>Preis<input id=p></label>", item: item())
        let filled = try await wait(20) { holder.done == ["price"] }
        XCTAssertTrue(filled, "\(holder.done) \(holder.log)")
        await holder.fillAgain()
        let title = try await value("document.getElementById('t').value", holder)
        XCTAssertEqual(title, "Mein Titel")
    }

    func testOfflineShowsAMessageAndLoadsAgain() async throws {
        let holder = try holder(.tutti, html: "<p id=x>x</p>", item: item())
        let view = try XCTUnwrap(holder.webView)
        let there = "document.getElementById('x') !== null"
        let loaded = try await wait(10) { try await self.value(there, holder) == "true" }
        XCTAssertTrue(loaded)
        holder.webView(view, didFailProvisionalNavigation: nil, withError: URLError(.cancelled))
        XCTAssertNil(holder.problem, "abgebrochen ist kein Fehler")
        holder.webView(view, didFailProvisionalNavigation: nil, withError: URLError(.notConnectedToInternet))
        XCTAssertEqual(holder.problem, .offline)
        XCTAssertFalse(holder.loading)
        holder.loadAgain()
        XCTAssertNil(holder.problem)
        let back = try await wait(10) { !holder.loading }
        XCTAssertTrue(back, "\(holder.log)")
    }

    /// Steht das Formular schon da, verdeckt ein Ladefehler es nicht.
    func testLoadErrorKeepsAFilledForm() async throws {
        let holder = try holder(.tutti, html: form, item: item())
        let view = try XCTUnwrap(holder.webView)
        let filled = try await wait(20) { holder.done == self.formFields }
        XCTAssertTrue(filled, "\(holder.log)")
        holder.webView(view, didFailProvisionalNavigation: nil, withError: URLError(.notConnectedToInternet))
        XCTAssertNil(holder.problem)
        XCTAssertEqual(holder.status, T("ww.window.offline.body", Boerse.find(.tutti).name))
    }

    func testProblemKinds() {
        typealias Problem = MarketWindow.Problem
        XCTAssertEqual(Problem.of(URLError(.notConnectedToInternet)), .offline)
        XCTAssertEqual(Problem.of(URLError(.networkConnectionLost)), .offline)
        XCTAssertEqual(Problem.of(URLError(.timedOut)), .failed)
        XCTAssertEqual(Problem.of(URLError(.cannotFindHost)), .failed)
        XCTAssertNil(Problem.of(URLError(.cancelled)))
        XCTAssertNil(Problem.of(NSError(domain: "WebKitErrorDomain", code: 102)))
    }

    func testFewerPhotosThanTheItemHasAreCounted() {
        let payload = MarketWindow.payload(steps: [], photos: Array(repeating: photo, count: 9), title: "Pullover")
        XCTAssertEqual(payload.photos.count, MarketWindow.maxPhotos)
        let text = MarketWindow.resultText("photos", boerse: Boerse.find(.vinted), payload: payload, photos: MarketWindow.Stand("photos,#6").photos)
        XCTAssertTrue(text.contains(T("ww.window.photosPart", 6, 9)), text)
        XCTAssertFalse(MarketWindow.resultText("photos", boerse: Boerse.find(.vinted), payload: payload, photos: 9).contains("("))
    }

    // MARK: F8: Webdaten

    func testDeletingRemovesTheSignIn() async throws {
        let store = WKWebsiteDataStore.nonPersistent()
        let cookie = try XCTUnwrap(HTTPCookie(properties: [.domain: "www.vinted.de", .path: "/", .name: "sitzung", .value: "1"]))
        await store.httpCookieStore.setCookie(cookie)
        let before = await store.httpCookieStore.allCookies()
        XCTAssertEqual(before.count, 1)
        let gone = expectation(description: "gelöscht")
        MarketWebData.clear(store) { gone.fulfill() }
        await fulfillment(of: [gone], timeout: 10)
        let after = await store.httpCookieStore.allCookies()
        XCTAssertTrue(after.isEmpty)
    }

    func testForeignPageGetsNothing() async throws {
        let item = try item()
        let html = "<label>Titel<input id=t></label><label>Preis<input id=p></label>"
        let holder = try holder(.kleinanzeigen, html: html, base: "https://example.com/", item: item)
        // Erst wenn die Seite steht, zählt die Prüfung; unter Last dauert das Laden länger.
        let steht = try await wait(20) { try await value("!!document.getElementById('t')", holder) == "true" }
        XCTAssertTrue(steht)
        try await Task.sleep(for: .seconds(4))
        await holder.fillAgain()
        let title = try await value("document.getElementById('t').value", holder)
        XCTAssertEqual(title, "", "nur auf Seiten der Börse")
        XCTAssertTrue(holder.done.isEmpty)
    }

    func testAllowedHosts() {
        for boerse in Boerse.all {
            XCTAssertTrue(MarketWindow.allowsFilling(host: MarketWindow.startURL(boerse.id)?.host ?? "", boerse: boerse.id), boerse.name)
        }
        XCTAssertFalse(MarketWindow.allowsFilling(host: "notkleinanzeigen.de", boerse: .kleinanzeigen))
        XCTAssertFalse(MarketWindow.allowsFilling(host: "kleinanzeigen.de.example.com", boerse: .kleinanzeigen))
        XCTAssertFalse(MarketWindow.allowsFilling(host: "accounts.google.com", boerse: .vinted))
        XCTAssertTrue(MarketWindow.isGoogleSignIn(host: "accounts.google.com"))
    }

    // MARK: N5: neue Fenster und Rückfragen

    /// Aufrufe über `evaluateJavaScript` gelten in WebKit als Tipp des Nutzers, also wie im echten Fenster.
    func testBlankLinkOpensInTheSameWindow() async throws {
        let holder = try holder(.vinted, html: "<a id=l target=_blank href='about:blank'>Weiter</a>", item: item())
        let loaded = try await wait(10) { try await self.value("document.getElementById('l') !== null", holder) == "true" }
        XCTAssertTrue(loaded)
        _ = try await value("document.getElementById('l').click()", holder)
        let left = try await wait(10) { try await self.value("document.getElementById('l') === null", holder) == "true" }
        XCTAssertTrue(left, "der Link lädt im selben Fenster")
        XCTAssertNil(holder.popup, "kein zweites Fenster")
    }

    func testSignInWindowComesAsItsOwnSheet() async throws {
        let holder = try holder(.vinted, html: "<p id=x>x</p>", item: item())
        _ = try await wait(10) { try await self.value("document.getElementById('x') !== null", holder) == "true" }
        _ = try await value("(window.w = window.open('about:blank', 'anmelden', 'width=300,height=300')) !== null", holder)
        let popup = try XCTUnwrap(holder.popup, "Anmelde-Fenster der Seite fehlt")
        XCTAssertFalse(popup.webView === holder.webView)
        holder.webViewDidClose(popup.webView)
        XCTAssertNil(holder.popup)
    }

    func testPageQuestionsGetTheUsersAnswer() async throws {
        let holder = try holder(.vinted, html: "<p id=x>x</p>", item: item())
        _ = try await wait(10) { try await self.value("document.getElementById('x') !== null", holder) == "true" }
        var asked: [String] = []
        holder.showQuestion = { question in
            asked.append(question.message)
            question.answer("")
        }
        let yes = try await value("confirm('Entwurf verwerfen?')", holder)
        XCTAssertEqual(yes, "true")
        holder.showQuestion = { $0.answer(nil) }
        let no = try await value("confirm('Entwurf verwerfen?')", holder)
        XCTAssertEqual(no, "false")
        // Verschwindet die Rückfrage unbeantwortet, gilt „nein“ (kein Absturz, kein Hängen).
        holder.showQuestion = { _ in }
        let gone = try await value("confirm('weg')", holder)
        XCTAssertEqual(gone, "false")
        XCTAssertEqual(asked, ["Entwurf verwerfen?"])
    }

    // MARK: N2: nach dem Fenster

    func testAnswerAfterTheWindowSetsTheStateAndWarnsNextTime() throws {
        let suite = "MarketWindowRealData-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let now = Date(timeIntervalSince1970: 1_798_000_000)
        for (sent, wanted) in [(true, BoerseListing.Status.listed), (false, .handedOver)] {
            let item = try item()
            Video12Offer.create(on: item, boersen: [.willhaben], now: now)
            func check(again: Bool = false) -> BoerseSafety.Decision {
                BoerseSafety.check(.willhaben, itemID: item.id, listed: item.isListed(on: .willhaben), now: now, again: again, defaults: defaults)
            }
            BoerseSafety.revokeConsent(.willhaben, defaults: defaults)
            XCTAssertEqual(check(), .needsConsent)
            BoerseSafety.giveConsent(.willhaben, now: now, defaults: defaults)
            XCTAssertEqual(check(), .allowed)
            Video12Offer.finishWindow(item, boerse: .willhaben, sent: sent, steps: Video12Offer.steps(for: item, boerse: .willhaben, showPrice: true),
                                      now: now, defaults: defaults)
            XCTAssertEqual(item.listing(on: .willhaben)?.status, wanted)
            XCTAssertEqual(item.isListed(on: .willhaben), sent)
            XCTAssertNotNil(item.listing(on: .willhaben)?.handedOverValues)
            XCTAssertEqual(check(), .alreadyListed, "zweites Öffnen warnt")
            XCTAssertEqual(check(again: true), .allowed, "nach der Warnung auf Wunsch")
        }
        for _ in 0..<BoerseSafety.dailyLimit { BoerseSafety.record(.willhaben, itemID: UUID(), now: now, defaults: defaults) }
        XCTAssertEqual(BoerseSafety.check(.willhaben, itemID: UUID(), listed: false, now: now, defaults: defaults),
                       .dailyLimitReached(limit: BoerseSafety.dailyLimit))
        XCTAssertEqual(BoerseSafety.check(.willhaben, itemID: UUID(), listed: true, now: now, again: true, defaults: defaults),
                       .dailyLimitReached(limit: BoerseSafety.dailyLimit), "die Tagesgrenze gilt auch nach der Warnung")
    }
}
