import SwiftUI
import PhotoCore

/// Menü wie beim Leitbild (LEITBILD.md, Entwurf Leiste-B1): Rechnungen · Angebote · [+ Neu] · Kunden · Mehr.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BillingStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @State private var navigator = Navigator()
    @State private var showNew = false
    @State private var showScan = false

    /// Ändert sich, wenn sich Fälligkeit, Versand, Zahlung oder die Sprache ändert.
    private var dueSignature: String {
        InvoiceReminders.signature(store.data.documents, language: LanguageSettings.shared.effectiveCode)
    }

    var body: some View {
        @Bindable var navigator = navigator
        VStack(spacing: 0) {
            StorageNotice()
            shell
        }
        .background(Palette.canvas.ignoresSafeArea())
        .fullScreenCover(item: $navigator.paid) { moment in
            PaidView(moment: moment)
                .environment(navigator)
                .environment(store)
                .environment(\.locale, LanguageSettings.shared.locale)
                .environment(\.calendar, .inApp)
        }
        // Sind die Daten gerade nicht lesbar, wird nichts eingegeben und nichts überschrieben.
        .overlay { if store.loadProblem == .unavailable { StorageUnavailableView() } }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            store.retryLoading()
            store.refreshDay()
            navigator.askNumberIfNeeded(store)
        }
        .onChange(of: navigator.invoicePath) { _, _ in navigator.askNumberIfNeeded(store) }
        .onChange(of: navigator.offerPath) { _, _ in navigator.askNumberIfNeeded(store) }
        .alert(T("number.ask"), isPresented: Binding(get: { navigator.numberQuestion != nil }, set: { if !$0 { navigator.numberQuestion = nil } }),
               presenting: navigator.numberQuestion) { question in
            ForEach(question.options, id: \.self) { option in
                Button(T("number.ask.option", option.next)) { store.answer(question, with: option) }
            }
        } message: { question in
            Text(T("number.ask.message", question.number))
        }
        // Mitternacht oder neue Zeitzone, während die App offen ist.
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in store.refreshDay() }
        // Die Bezahlseite trägt fertige Texte: nach einem Sprachwechsel neu füllen.
        .onChange(of: LanguageSettings.shared.choice) { _, _ in core.paywall = AppRecipe.paywall }
    }

    private var shell: some View {
        @Bindable var navigator = navigator
        return MetrivaShell(
            selection: $navigator.tab,
            hidesBar: navigator.hidesBar,
            onNew: { showNew = true },
            invoices: { InvoiceListView(onNew: { showNew = true }) },
            offers: { OfferListView(onNewOffer: { create(.offer) }, onMeasure: { create(.offer, measuring: true) }, isScanOpen: showScan) },
            customers: { CustomersView() },
            more: { MoreView() }
        )
        .environment(navigator)
        // Fälligkeits-Mitteilungen neu planen, sobald sich Rechnungen ändern (nur wenn in „Mehr“ eingeschaltet).
        .task(id: dueSignature) { await InvoiceReminders.refresh(store.data.documents) }
        .onAppear {
            ScreenshotSupport.seedIfRequested(store: store)
            if let start = ScreenshotSupport.startTab { navigator.tab = start }
            ScreenshotSupport.openIfRequested(store: store, navigator: navigator)
            if ScreenshotSupport.shotOpen == "new" { showNew = true }
        }
        .task { await ScreenshotSupport.scrollIfRequested() }
        .sheet(isPresented: $showNew) {
            NewDocumentSheet { choice in create(choice == .invoice ? .invoice : .offer, measuring: choice == .measure) }
        }
        .fullScreenCover(isPresented: $showScan) {
            TradeGate(onClose: { showScan = false }) {
                ScanFlowView<RepairAnalysis, PhotoSuggestionView>(
                    config: AppRecipe.photoItemsConfig(),
                    countsAsScan: { $0.isUsable },
                    onClose: { showScan = false }
                ) { scan in
                    PhotoSuggestionView(
                        image: ScreenshotSupport.shotImage ?? scan.image, analysis: scan.output, isDemo: scan.isDemo,
                        onClose: { scan.close() },
                        onRetake: {
                            if core.gate.canScan { scan.retake() } else { scan.close(); core.offerPaywallSoon() }
                        },
                        onAdd: { items in
                            // Schon beim Öffnen geprüft; hier noch einmal, damit nie ein Dokument über der Gratis-Grenze entsteht.
                            guard mayStartWithPhoto else {
                                scan.close()
                                core.offerPaywallSoon()
                                return
                            }
                            var doc = store.draft(.invoice)
                            doc.items = items.map { item in
                                var item = item
                                if store.company.isSmallBusiness { item.tax = .smallBusiness }
                                return item
                            }
                            store.save(doc)
                            scan.close()
                            navigator.open(doc)
                        },
                        onWriteOwn: {
                            guard mayStartWithPhoto else {
                                scan.close()
                                core.offerPaywallSoon()
                                return
                            }
                            let doc = store.draft(.invoice)
                            store.save(doc)
                            navigator.writeItemFor = doc.id
                            scan.close()
                            navigator.open(doc)
                        }
                    )
                }
            }
        }
        .reviewPrompt(core: core, isBusy: showScan || showNew || navigator.paid != nil)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            // Bei `.planThenMain` setzt der Kern das nur für Bildschirmfotos und Kamera-Tests (`-shotScan YES`):
            // dann „Aus Foto“ öffnen. Sonst sind die Rechnungen der Einstieg.
            guard wants else { return }
            core.wantsImmediateScan = false
            // Vor dem Foto prüfen, nicht danach: Sonst wäre die Auswertung umsonst.
            if mayStartWithPhoto { showScan = true } else { core.isPaywallPresented = true }
        }
    }

    /// „Aus Foto“ legt hier eine neue Rechnung an und zählt darum wie jedes neue Dokument. Bildschirmfotos dürfen immer.
    private var mayStartWithPhoto: Bool {
        NewDocument.isAllowed(count: store.documentCount, hasAccess: core.purchases.hasAccess) || UserDefaults.standard.bool(forKey: "shotScan")
    }

    private func create(_ kind: DocumentKind, measuring: Bool = false) {
        guard NewDocument.mayCreate(store: store, core: core) else { return }
        let doc = store.draft(kind)
        store.save(doc)
        if measuring { navigator.measureFor = doc.id }
        navigator.open(doc)
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab offers -shotOpen editor`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? {
        guard let raw = UserDefaults.standard.string(forKey: "startTab") else { return nil }
        // Alte Kennungen aus der Zeit vor dem Umbau.
        switch raw {
        case "home", "cases", "ledger": return "invoices"
        case "profile": return "more"
        default: return raw
        }
    }

    /// `-shotOpen …`: öffnet eine Ansicht für die Bildschirmfotos (Liste bei `openIfRequested`).
    static var shotOpen: String? { UserDefaults.standard.string(forKey: "shotOpen") }

    /// `-shotOpen measure`: das Aufmaß mit den Maßen vom Bild; sonst leer.
    static var measurement: SiteMeasurement {
        shotOpen == "measure" ? .example : SiteMeasurement()
    }

    /// Freies Beispielfoto des tropfenden Hahns (Resources/Samples/LIZENZEN.md).
    static var sampleTap: UIImage? {
        Bundle.main.url(forResource: "demo-wasserhahn", withExtension: "jpg").flatMap { UIImage(contentsOfFile: $0.path) }
    }

    /// Legt die freien Beispielfotos (Resources/Samples/LIZENZEN.md) wie eigene Baustellenfotos zu ihren Aufträgen. Fehlt eine Datei,
    /// bleibt der Auftrag ohne Foto und zeigt seine Wandskizze oder das Zeichen der Leistung.
    private static func withPhotos(_ sample: BillingData) -> BillingData {
        var data = sample
        ImageStore.deleteAll()  // Bilder des vorigen Laufs
        for entry in SampleData.photos {  // der jüngste Auftrag des Kunden: Frau Wagner hat auch eine stornierte Rechnung
            guard let index = data.documents.lastIndex(where: { $0.kind == entry.kind && $0.customer.name == entry.customer }),
                  let url = Bundle.main.url(forResource: entry.file, withExtension: "jpg"),
                  let photo = UIImage(contentsOfFile: url.path),
                  let name = ImageStore.save(photo, prefix: "foto") else { continue }
            data.documents[index].photoFileNames = [name]
        }
        return data
    }

    /// Bei automatischen Bildschirmfotos das Beispielfoto statt des einfarbigen Platzhalters.
    static var shotImage: UIImage? {
        UserDefaults.standard.bool(forKey: "shotScan") ? sampleTap : nil
    }

    /// `-shotScrollTo end` rollt die sichtbare Seite für das Foto ganz nach unten, `middle` eine halbe Seite weit.
    static func scrollIfRequested() async {
        let target = UserDefaults.standard.string(forKey: "shotScrollTo")
        guard target == "end" || target == "middle" else { return }
        func scrollViews(in view: UIView) -> [UIScrollView] {
            let own = (view as? UIScrollView).map { [$0] } ?? []
            return own + view.subviews.flatMap { scrollViews(in: $0) }
        }
        // Mehrmals, weil Listen ihre Höhe erst beim Rollen kennen.
        for _ in 0..<12 {
            try? await Task.sleep(nanoseconds: 400_000_000)
            let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
            let long = windows.flatMap { scrollViews(in: $0) }.filter {
                $0.window != nil && !$0.isHidden && $0.bounds.height > 300 && $0.contentSize.height > $0.bounds.height
            }
            guard let view = long.last else { continue }
            let end = view.contentSize.height - view.bounds.height + view.adjustedContentInset.bottom
            let bottom = target == "middle" ? end / 2 : end
            view.setContentOffset(CGPoint(x: view.contentOffset.x, y: max(-view.adjustedContentInset.top, bottom)), animated: false)
        }
    }

    /// Beispiel-Antworten des Fragebogens, damit Plan- und Profil-Fotos echte Werte zeigen.
    nonisolated static func seedAnswersIfRequested() {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), OnboardingStore.load().values.isEmpty else { return }
        OnboardingStore.save(OnboardingAnswers(values: ["trade": "construction", "smallBusiness": "no", "clients": "mixed"]))
    }

    static func seedIfRequested(store: BillingStore) {
        // Bei jedem Bildschirmfoto neu anlegen, damit die Beispiel-Positionen in der Sprache des Fotos erscheinen
        // (sonst bleiben die Daten aus dem ersten Foto, z. B. englisch, für alle Sprachen gespeichert).
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        // `-seedSet empty`: Betrieb ohne Dokumente (Leer-Zustände), `paywall`: der Betrieb mit seinen ersten drei Dokumenten,
        // `dense`: drei Rechnungen am selben Tag, eine am nächsten und zwei überfällige, `gaps`: ein Entwurf ohne die Angaben des Betriebs,
        // `oneOffer`: ein einziges Angebot, `offerMix`: Angebote ohne Foto, eines abgelaufen, mit langen Namen,
        // `offersWaiting`: zwei Angebote, beide ohne Antwort.
        switch UserDefaults.standard.string(forKey: "seedSet") {
        case "empty":
            var data = BillingData()
            data.company = SampleData.company
            store.replaceAll(with: data)
        case "paywall": store.replaceAll(with: SampleData.starter())
        case "dense": store.replaceAll(with: SampleData.dense())
        #if DEBUG
        case "gaps": store.replaceAll(with: SampleData.gaps())
        case "oneOffer": store.replaceAll(with: withPhotos(SampleData.oneOffer()))
        case "offerMix": store.replaceAll(with: SampleData.offerMix())
        case "offersWaiting": store.replaceAll(with: withPhotos(SampleData.offersWaiting()))
        #endif
        default: store.replaceAll(with: withPhotos(SampleData.make()))
        }
    }

    /// `-shotOpen`: editor (Entwurf), measure (Aufmaß über dem Entwurf), paid („… hat bezahlt.“), send (E-Rechnung vollständig),
    /// sendMissing (E-Mail des Kunden fehlt), sendGaps (Angaben des Betriebs fehlen, mit `-seedSet gaps`), locked (gesendet), final (Schlussrechnung mit Abschlag), storno, offer (gesendet),
    /// offerAccepted, converted (Rechnung aus dem Angebot), customer, job (Auftrag im Verlauf), pdf, pdfFinal, pdfStorno,
    /// damaged (gespeicherte Datei unlesbar), skonto (Rückfrage beim Zahlungseingang nach der Skontofrist), overview (Übersicht),
    /// item (Position mit „Löschen“), payments (Zahlungen einer Rechnung), attachments (Fotos und Unterschrift).
    static func openIfRequested(store: BillingStore, navigator: Navigator) {
        func invoice(_ match: (BillingDocument) -> Bool) { if let doc = store.invoices.first(where: match) { navigator.open(doc) } }
        switch shotOpen {
        case "editor", "send", "pdf", "measure", "item": invoice { $0.customer.name == SampleData.draftCustomer && $0.sentAt == nil }
        case "sendMissing":
            if var doc = store.invoices.first(where: { $0.customer.name == SampleData.draftCustomer && $0.sentAt == nil }) {
                doc.customer.email = ""
                store.save(doc)
                navigator.open(doc)
            }
        // Mit `-seedSet gaps`: Die Rechnung ist fertig, aber der Betrieb hat Name, Anschrift und Steuernummer noch nicht eingetragen.
        case "sendGaps": invoice { $0.sentAt == nil }
        case "paid":
            if let doc = store.invoices.first(where: { DocumentStatus.of($0) == .overdue }) {
                store.markPaid(doc.id)
                navigator.celebrate(doc.id, in: store)
            }
        case "overview":
            // Der Skonto steht an einer schon bezahlten Rechnung: So zeigt die Übersicht denselben offenen Betrag wie die Rechnungen.
            var data = store.data
            guard let index = data.documents.firstIndex(where: { $0.kind == .invoice && DocumentStatus.of($0) == .paid }),
                  let day = data.documents[index].payments.first?.date else { break }
            data.documents[index].skonto = Skonto(basisPoints: 200, days: 7)
            data.documents[index].payments = []
            data.documents[index].settle(withSkonto: true, on: day)
            store.replaceAll(with: data)
        case "skonto":
            // Bei der Rechnung vom zehnten Tag davor war Skonto für sieben Tage vereinbart: Die Frist ist um.
            var data = store.data
            guard let index = data.documents.firstIndex(where: { $0.kind == .invoice && DocumentStatus.of($0) == .sent }) else { break }
            data.documents[index].skonto = Skonto(basisPoints: 200, days: 7)
            store.replaceAll(with: data)
            navigator.open(data.documents[index])
        case "payments": invoice { !$0.payments.isEmpty && $0.kind == .invoice }
        case "attachments": if let doc = store.offers.first(where: { !$0.photoFileNames.isEmpty }) { navigator.open(doc) }
        case "locked": invoice { DocumentStatus.of($0) == .overdue }
        case "final", "pdfFinal": invoice { $0.kind == .finalInvoice }
        case "storno", "pdfStorno", "sendStorno": invoice { $0.cancelsNumber != nil }
        case "offer": if let doc = store.offers.first(where: { $0.decision == nil }) { navigator.open(doc) }
        case "offerAccepted":
            if let doc = store.offers.first(where: { $0.decision == .accepted && store.finalInvoice(for: $0.id) == nil }) { navigator.open(doc) }
        case "converted":
            if let doc = store.offers.first(where: { $0.decision == .accepted && store.finalInvoice(for: $0.id) == nil }),
               let made = store.convertToInvoice(doc.id) { navigator.open(made) }
        case "customer":
            if let customer = store.customers.first(where: { $0.party.name == SampleData.finalCustomer }) {
                navigator.tab = "customers"
                navigator.customerPath = [.customer(customer.id)]
            }
        case "job":
            if let customer = store.customers.first(where: { $0.party.name == SampleData.finalCustomer }),
               let offer = store.documents(for: customer).first(where: { $0.kind == .offer }) {
                navigator.tab = "customers"
                navigator.customerPath = [.customer(customer.id), .job(offer.id)]
            }
        case "damaged":
            if let url = BillingStore.defaultURL { try? Data("{".utf8).write(to: url) }
            store.load()
        default: break
        }
    }
}

/// Beispieldaten für Bildschirmfotos und die Beispiele der Bezahlseite (alle Namen erfunden). Alle Tage zählen ab heute.
enum SampleData {
    static let draftCustomer = "Bäckerei Krüger GmbH"
    static let finalCustomer = "Familie Öztürk"
    private static let tileCustomer = "Lenz Immobilien"
    private static let paintCustomer = "Kita Sonnenhang"
    private static let drywallCustomer = "Petra Wagner"
    private static let terraceCustomer = "Hotel Drusel"

    /// Welches Beispielfoto (`Resources/Samples/<file>.jpg`) zu welchem Auftrag aus `make` gehört.
    static let photos: [(customer: String, kind: DocumentKind, file: String)] = [
        (finalCustomer, .offer, "demo-bad"),
        (tileCustomer, .invoice, "demo-fliesen"),
        (paintCustomer, .invoice, "demo-maler"),
        (drywallCustomer, .invoice, "demo-trockenbau"),
        (terraceCustomer, .offer, "demo-terrasse")
    ]

    static var company: Company {
        var company = Company()
        company.party = Party(name: "Becker Ausbau", contactPerson: "Jonas Becker", street: "Werkstraße 12", postcode: "34117",
                              city: "Kassel", email: "info@becker-ausbau.example", phone: "0561 123456", vatID: "DE123456789",
                              taxNumber: "026 123 45678")
        company.iban = "DE02120300000000202051"
        company.bic = "BYLADEM1001"
        company.bankName = "Beispielbank"
        return company
    }

    // MARK: Positionen

    private static func labour(_ milli: Int) -> LineItem {
        LineItem(title: T("sample.labour"), quantityMilli: milli, unit: .hour, unitPriceCents: 6_500)
    }

    private static var travel: LineItem {
        LineItem(title: T("sample.travel"), quantityMilli: 1000, unit: .lumpSum, unitPriceCents: 3_500, isLabour: true)
    }

    private static func tap(_ count: Int = 1) -> LineItem {
        LineItem(title: T("sample.tap"), quantityMilli: count * 1000, unit: .piece, unitPriceCents: 18_900)
    }

    private static var basinTap: LineItem {
        LineItem(title: T("sample.tap.basin"), quantityMilli: 1000, unit: .piece, unitPriceCents: 18_900)
    }

    private static var paint: LineItem {
        LineItem(title: T("sample.paint"), quantityMilli: 1000, unit: .lumpSum, unitPriceCents: 18_900)
    }

    private static func decking(_ packs: Int) -> LineItem {
        LineItem(title: T("sample.decking"), quantityMilli: packs * 1000, unit: .piece, unitPriceCents: 18_900)
    }

    private static func tiles(_ measurement: SiteMeasurement) -> LineItem { wallWork("sample.tiles", measurement) }

    /// Arbeit an einer Wand mit ihrem Aufmaß: Menge, Rechenweg und Skizze stammen aus denselben Maßen.
    private static func wallWork(_ title: String, _ measurement: SiteMeasurement) -> LineItem {
        LineItem(title: T(title), detail: T("measure.detail", measurement.text), quantityMilli: measurement.quantityMilli ?? 0,
                 unit: .squareMetre, unitPriceCents: 7_800, isLabour: true, measurement: measurement)
    }

    /// Eine Wand in Millimetern.
    private static func wall(_ length: Int, _ height: Int) -> SiteMeasurement {
        SiteMeasurement(parts: [SiteMeasurement.Part(length: SiteMeasurement.metres(length), height: SiteMeasurement.metres(height))])
    }

    // MARK: Dokumente

    /// Baut Dokumente um einen Tag herum.
    private struct Maker {
        let today: Date

        func day(_ offset: Int) -> Date { Calendar.inApp.date(byAdding: .day, value: offset, to: today) ?? today }

        /// Der letzte Werktag bis zu diesem Tag: Am Wochenende und an festen Feiertagen arbeitet der Betrieb nicht.
        func workday(_ offset: Int) -> Date {
            let holidays = [[1, 1], [1, 5], [3, 10], [24, 12], [25, 12], [26, 12], [31, 12]]
            var offset = offset
            while true {
                let parts = Calendar.inApp.dateComponents([.day, .month, .weekday], from: day(offset))
                let isFree = parts.weekday == 1 || parts.weekday == 7 || holidays.contains([parts.day ?? 0, parts.month ?? 0])
                if !isFree { return day(offset) }
                offset -= 1
            }
        }

        func number(_ prefix: String, _ value: Int) -> String {
            prefix + "-\(Calendar.inApp.component(.year, from: today))-" + String(format: "%03d", value)
        }

        func offer(_ number: Int, _ customer: Party, _ items: [LineItem], issued: Int, note: String = "", decision: OfferDecision? = nil) -> BillingDocument {
            var doc = BillingDocument(kind: .offer, number: self.number("AN", number), issueDate: day(issued))
            doc.customer = customer
            doc.items = items
            doc.note = note
            doc.dueDate = day(issued + 30)
            doc.sentAt = day(issued)
            doc.decision = decision
            return doc
        }

        func invoice(_ number: Int, _ customer: Party, _ items: [LineItem], issued: Int, note: String = "", sent: Bool = true,
                     paid: Int? = nil) -> BillingDocument {
            var doc = BillingDocument(kind: .invoice, number: self.number("RE", number), issueDate: day(issued))
            doc.customer = customer
            doc.items = items
            doc.note = note
            doc.serviceDate = workday(issued - 1)
            doc.dueDate = day(issued + 14)
            doc.sentAt = sent ? day(issued) : nil
            if let paid { doc.payments = [Payment(date: day(paid), amountCents: doc.totals.grossCents)] }
            return doc
        }

        func partial(_ number: Int, of offer: BillingDocument, issued: Int, paid: Int) -> BillingDocument {
            var doc = Conversion.partial(from: offer, basisPoints: 3_000, number: self.number("RE", number), date: day(issued), paymentDays: 14)
            doc.sentAt = day(issued)
            doc.payments = [Payment(date: day(paid), amountCents: doc.totals.grossCents)]
            return doc
        }
    }

    private static func party(_ name: String, _ street: String, _ postcode: String, email: String = "") -> Party {
        Party(name: name, street: street, postcode: postcode, city: "Kassel", email: email)
    }

    /// Offen sind 2.823,52 € (überfällig 1.348,87 €), auf Antwort warten 5.074,16 €.
    static func make(today: Date = .now) -> BillingData {
        let make = Maker(today: today)
        let lenz = party(tileCustomer, "Lindenallee 40", "34119", email: "post@lenz-immobilien.example")
        let kita = party(paintCustomer, "Am Hang 8", "34121", email: "leitung@kita-sonnenhang.example")
        let wagner = party(drywallCustomer, "Bergstraße 22", "34128")
        let kruger = party(draftCustomer, "Marktplatz 3", "34117", email: "info@baeckerei-krueger.example")
        var ozturk = party(finalCustomer, "Gartenweg 7", "34131")
        ozturk.phone = "0171 3920012"  // für erfundene Personen freigehaltene Nummer
        let drusel = party(terraceCustomer, "Druseltalstraße 90", "34131", email: "technik@hotel-drusel.example")
        let seidel = party("Zahnarztpraxis Seidel", "Königstor 15", "34117", email: "praxis@seidel.example")
        let brenner = party("Autohaus Brenner", "Leipziger Straße 210", "34123", email: "buero@autohaus-brenner.example")
        // Einzeln benannt, damit die lange Liste unten schnell übersetzt.
        let visit: [LineItem] = [labour(2500), travel]
        let painting: [LineItem] = visit + [paint]
        let largeWall: [LineItem] = visit + [tiles(wall(4_800, 2_500))]
        let drywall: [LineItem] = visit + [wallWork("sample.drywall", wall(4_200, 2_000))]

        // Auftrag Öztürk: Abschlag bezahlt, die Schlussrechnung fehlt noch.
        let kitchen = make.offer(17, ozturk, [tiles(wall(4_200, 2_750)), labour(2500), basinTap, travel], issued: -28,
                                 note: T("sample.work.bathroom"), decision: .accepted)
        // Auftrag Brenner: ganz abgerechnet und bezahlt.
        let washroom = make.offer(9, brenner, [labour(8000), tap(2), travel], issued: -70, note: T("sample.work.tap"), decision: .accepted)
        let washroomPartial = make.partial(31, of: washroom, issued: -64, paid: -57)
        var washroomFinal = Conversion.invoice(from: washroom, number: make.number("RE", 34), date: make.day(-50), paymentDays: 14)
        washroomFinal.serviceDate = make.workday(-51)
        washroomFinal.deduct([washroomPartial])
        washroomFinal.sentAt = make.day(-50)
        washroomFinal.payments = [Payment(date: make.day(-44), amountCents: washroomFinal.totals.dueCents)]
        // Storniert: falscher Empfänger, danach neu geschrieben.
        var cancelled = make.invoice(32, wagner, visit, issued: -60)
        var storno = make.invoice(33, wagner, visit, issued: -58)
        cancelled.cancelledByNumber = storno.number
        storno.cancelsNumber = cancelled.number
        storno.dueDate = storno.issueDate
        // Entwurf für eine Firma, alles vollständig: gleich mit XRechnung sendebereit.
        var draft = make.invoice(47, kruger, [tiles(.example), tap(), travel], issued: 0, sent: false)
        draft.buyerReference = T("sample.reference")

        var data = BillingData()
        data.company = company
        let finished: [BillingDocument] = [washroom, washroomPartial, cancelled, storno, washroomFinal]
        data.documents = finished
        data.documents += [
            make.offer(12, kita, visit, issued: -45, decision: .declined),
            kitchen, make.partial(42, of: kitchen, issued: -22, paid: -15),
            make.offer(18, drusel, [labour(18_000), decking(3), travel], issued: -25, note: T("sample.work.terrace")),
            make.offer(19, lenz, [labour(4000), travel, tap()], issued: -9, note: T("sample.work.tap"), decision: .accepted),
            make.offer(20, seidel, [tiles(wall(12_600, 2_500)), travel], issued: -7, note: T("sample.work.waitingRoom")),
            make.invoice(41, lenz, largeWall, issued: -23),
            make.invoice(43, kita, painting, issued: -10, note: T("sample.work.painting")),
            make.invoice(44, wagner, drywall, issued: -6),
            make.invoice(45, brenner, [labour(4000), travel], issued: -5, paid: -2),
            draft
        ]
        data.customers = [lenz, kita, wagner, kruger, ozturk, drusel, seidel, brenner].map { Customer(party: $0) }
        var tileArticle = tiles(.example)
        tileArticle.detail = ""
        tileArticle.measurement = nil
        tileArticle.quantityMilli = 1000
        data.articles = [tileArticle, labour(1000), travel, tap()].map { Article(item: $0) }
        return data
    }

    /// Die schwierigen Fälle am Maßband: 62 und 3 Tage überfällig, drei Rechnungen am selben Tag, die nächste einen Tag später.
    static func dense(today: Date = .now) -> BillingData {
        let make = Maker(today: today)
        let lenz = party("Lenz Immobilien", "Lindenallee 40", "34119", email: "post@lenz-immobilien.example")
        let kita = party("Kita Sonnenhang", "Am Hang 8", "34121", email: "leitung@kita-sonnenhang.example")
        let wagner = party("Petra Wagner", "Bergstraße 22", "34128")
        let drusel = party("Hotel Drusel", "Druseltalstraße 90", "34131", email: "technik@hotel-drusel.example")
        let brenner = party("Autohaus Brenner", "Leipziger Straße 210", "34123", email: "buero@autohaus-brenner.example")
        var data = BillingData()
        data.company = company
        data.documents = [
            make.invoice(29, brenner, [labour(10_000), tap()], issued: -76),
            make.invoice(41, lenz, [labour(2500), travel, tiles(wall(4_800, 2_500))], issued: -17),
            make.invoice(43, kita, [labour(2500), travel, tap()], issued: -13),
            make.invoice(44, wagner, [labour(2500), travel, tiles(wall(4_200, 2_000))], issued: -13),
            make.invoice(45, drusel, [labour(7000), travel], issued: -13),
            make.invoice(46, brenner, [labour(4000), travel], issued: -12)
        ]
        data.customers = [lenz, kita, wagner, drusel, brenner].map { Customer(party: $0) }
        return data
    }

    /// Die ersten drei Dokumente eines Betriebs (Bezahlseite).
    static func starter(today: Date = .now) -> BillingData {
        let make = Maker(today: today)
        let lenz = party("Lenz Immobilien", "Lindenallee 40", "34119", email: "post@lenz-immobilien.example")
        let wagner = party("Petra Wagner", "Bergstraße 22", "34128")
        let job = [labour(4000), travel, tap()]
        var data = BillingData()
        data.company = company
        data.documents = [
            make.offer(1, lenz, job, issued: -5, note: T("sample.work.tap"), decision: .accepted),
            make.invoice(1, lenz, job, issued: -3),
            make.invoice(2, wagner, [labour(2500), travel], issued: 0)
        ]
        data.customers = [lenz, wagner].map { Customer(party: $0) }
        return data
    }

    /// Wie `starter`, aber die Rechnung an Frau Wagner ist noch ein Entwurf, und dem Betrieb fehlen Name, Anschrift und Steuernummer.
    static func gaps(today: Date = .now) -> BillingData {
        var data = starter(today: today)
        data.company.party = Party()
        if let last = data.documents.indices.last { data.documents[last].sentAt = nil }
        return data
    }

    /// Ein einziges Angebot, das auf Antwort wartet: dasselbe wie in `make`.
    static func oneOffer(today: Date = .now) -> BillingData {
        var data = make(today: today)
        data.documents = data.documents.filter { $0.kind == .offer && $0.customer.name == terraceCustomer }
        data.customers = data.customers.filter { $0.party.name == terraceCustomer }
        return data
    }

    /// Nichts zugesagt: zwei Angebote warten auf Antwort.
    static func offersWaiting(today: Date = .now) -> BillingData {
        var data = make(today: today)
        data.documents = data.documents.filter { $0.kind == .offer && $0.decision == nil }
        return data
    }

    /// Angebote ohne Foto: gemessene Wand oder Zeichen der Leistung, ein offener Abschlag, ein abgelaufenes und eines bis morgen.
    static func offerMix(today: Date = .now) -> BillingData {
        let make = Maker(today: today)
        let lenz = party(tileCustomer, "Lindenallee 40", "34119")
        let owners = party("Wohnungseigentümergemeinschaft Friedrich-Ebert-Straße 118", "Friedrich-Ebert-Straße 118", "34119")
        let wagner = party(drywallCustomer, "Bergstraße 22", "34128")
        let kita = party(paintCustomer, "Am Hang 8", "34121")
        let seidel = party("Zahnarztpraxis Seidel", "Königstor 15", "34117")
        let tiled = make.offer(21, owners, [tiles(wall(9_600, 2_500)), travel], issued: -20, note: T("sample.work.waitingRoom"), decision: .accepted)
        var open = make.partial(48, of: tiled, issued: -4, paid: -4)
        open.payments = []
        var draft = make.offer(26, lenz, [labour(3000), travel], issued: 0)
        draft.sentAt = nil
        var data = BillingData()
        data.company = company
        data.documents = [
            tiled, open,
            make.offer(22, lenz, [labour(4000), travel, tap()], issued: -12, note: T("sample.work.tap"), decision: .accepted),
            make.offer(23, wagner, [labour(6000), travel, paint], issued: -33, note: T("sample.work.painting")),
            make.offer(24, kita, [labour(16_000), travel, paint], issued: -29, note: T("sample.work.painting")),
            make.offer(25, seidel, [tiles(wall(6_000, 2_500)), travel], issued: -3, note: T("sample.work.waitingRoom")),
            draft
        ]
        data.customers = [lenz, owners, wagner, kita, seidel].map { Customer(party: $0) }
        return data
    }
}
