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
        VStack(spacing: 0) {
            StorageNotice()
            shell
        }
        .background(Palette.canvas.ignoresSafeArea())
        // Sind die Daten gerade nicht lesbar, wird nichts eingegeben und nichts überschrieben.
        .overlay { if store.loadProblem == .unavailable { StorageUnavailableView() } }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            store.retryLoading()
            store.refreshDay()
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
            offers: { OfferListView(onNewOffer: { create(.offer) }, onMeasure: { create(.offer, measuring: true) }) },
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
        .task { await ScreenshotSupport.scrollToEndIfRequested() }
        .sheet(isPresented: $showNew) {
            NewDocumentSheet { choice in create(choice == .invoice ? .invoice : .offer, measuring: choice == .measure) }
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<RepairAnalysis, PhotoSuggestionView>(
                config: AppRecipe.photoItemsConfig(),
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                PhotoSuggestionView(
                    image: ScreenshotSupport.shotImage ?? scan.image, analysis: scan.output, isDemo: scan.isDemo,
                    isSmallBusiness: store.company.isSmallBusiness,
                    onRetake: {
                        if core.gate.canScan { scan.retake() } else { scan.close(); core.offerPaywallSoon() }
                    },
                    onAdd: { items in
                        var doc = store.draft(.invoice)
                        doc.items = items.map { item in
                            var item = item
                            if store.company.isSmallBusiness { item.tax = .smallBusiness }
                            return item
                        }
                        store.save(doc)
                        scan.close()
                        navigator.open(doc)
                    }
                )
            }
        }
        .reviewPrompt(core: core, isBusy: showScan || showNew)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            // Bei `.planThenMain` setzt der Kern das nur für Bildschirmfotos und Kamera-Tests (`-shotScan YES`):
            // dann „Aus Foto“ öffnen. Sonst sind die Rechnungen der Einstieg.
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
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
        guard shotOpen == "measure" else { return SiteMeasurement() }
        var measurement = SiteMeasurement()
        measurement.parts = [
            SiteMeasurement.Part(length: SiteMeasurement.metres(4_800), height: SiteMeasurement.metres(2_500)),
            SiteMeasurement.Part(length: SiteMeasurement.metres(900), height: SiteMeasurement.metres(2_100), isDeduction: true)
        ]
        return measurement
    }

    /// Freies Beispielfoto des tropfenden Hahns (Resources/Samples/LIZENZEN.md).
    static var sampleTap: UIImage? {
        Bundle.main.url(forResource: "demo-wasserhahn", withExtension: "jpg").flatMap { UIImage(contentsOfFile: $0.path) }
    }

    /// Bei automatischen Bildschirmfotos das Beispielfoto statt des einfarbigen Platzhalters.
    static var shotImage: UIImage? {
        UserDefaults.standard.bool(forKey: "shotScan") ? sampleTap : nil
    }

    /// `-shotScrollTo end`: rollt die sichtbare Seite für das Foto ganz nach unten (Mehr, langes Blatt, Bezahlseite).
    static func scrollToEndIfRequested() async {
        guard UserDefaults.standard.string(forKey: "shotScrollTo") == "end" else { return }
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
            let bottom = view.contentSize.height - view.bounds.height + view.adjustedContentInset.bottom
            view.setContentOffset(CGPoint(x: view.contentOffset.x, y: max(-view.adjustedContentInset.top, bottom)), animated: false)
        }
    }

    /// Beispiel-Antworten des Fragebogens, damit Plan- und Profil-Fotos echte Werte zeigen.
    nonisolated static func seedAnswersIfRequested() {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), OnboardingStore.load().values.isEmpty else { return }
        OnboardingStore.save(OnboardingAnswers(values: ["trade": "plumbing", "smallBusiness": "no", "clients": "mixed"]))
    }

    static func seedIfRequested(store: BillingStore) {
        // Bei jedem Bildschirmfoto neu anlegen, damit die Beispiel-Positionen in der Sprache des Fotos erscheinen
        // (sonst bleiben die Daten aus dem ersten Foto, z. B. englisch, für alle Sprachen gespeichert).
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        store.replaceAll(with: SampleData.make())
    }

    /// `-shotOpen`: editor (Entwurf), measure (Aufmaß über dem Entwurf), paid (gerade bezahlt), send (E-Rechnung vollständig), sendMissing (E-Mail des Kunden fehlt), locked (gesendet),
    /// final (Schlussrechnung mit Abschlag), storno, offer (gesendet), offerAccepted, converted (Stempel umgeklappt),
    /// customer, job (Auftrag im Verlauf), pdf, pdfFinal, pdfStorno, damaged (gespeicherte Datei unlesbar).
    static func openIfRequested(store: BillingStore, navigator: Navigator) {
        func invoice(_ match: (BillingDocument) -> Bool) { if let doc = store.invoices.first(where: match) { navigator.open(doc) } }
        switch shotOpen {
        case "editor", "send", "pdf", "measure": invoice { $0.customer.name == SampleData.draftCustomer && $0.sentAt == nil }
        case "sendMissing": invoice { !$0.buyerReference.isEmpty && $0.customer.email.isEmpty }
        case "paid":
            if let doc = store.invoices.first(where: { DocumentStatus.of($0) == .overdue }) {
                store.markPaid(doc.id)
                navigator.open(doc)
            }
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
                navigator.customerPath = [customer.id]
            }
        case "job":
            if let customer = store.customers.first(where: { $0.party.name == SampleData.finalCustomer }),
               let offer = store.documents(for: customer).first(where: { $0.kind == .offer }) {
                navigator.tab = "customers"
                navigator.shotJob = offer.id
                navigator.customerPath = [customer.id]
            }
        case "damaged":
            if let url = BillingStore.defaultURL { try? Data("{".utf8).write(to: url) }
            store.load()
        default: break
        }
    }
}

/// Beispieldaten für Bildschirmfotos (alle Namen erfunden).
enum SampleData {
    static let draftCustomer = "Malerei Brandt"
    static let finalCustomer = "Familie Öztürk"

    /// Dieselbe Wand wie auf der ersten Seite: 4,80 × 2,50 m, 12 m².
    static var wall: SiteMeasurement {
        var wall = SiteMeasurement()
        wall.parts = [SiteMeasurement.Part(length: SiteMeasurement.metres(4_800), height: SiteMeasurement.metres(2_500))]
        return wall
    }

    static func make(today: Date = .now) -> BillingData {
        let cal = Calendar.current
        func day(_ offset: Int) -> Date { cal.date(byAdding: .day, value: offset, to: today) ?? today }
        func party(_ name: String, _ street: String, _ postcode: String, _ city: String, email: String = "") -> Party {
            Party(name: name, street: street, postcode: postcode, city: city, email: email)
        }
        var company = Company()
        company.party = Party(name: "Sanitär Becker", contactPerson: "Jonas Becker", street: "Werkstraße 12", postcode: "34117",
                              city: "Kassel", email: "info@sanitaer-becker.example", phone: "0561 123456", vatID: "DE123456789",
                              taxNumber: "026 123 45678")
        company.iban = "DE02120300000000202051"
        company.bic = "BYLADEM1001"
        company.bankName = "Beispielbank"

        let hour = LineItem(title: T("sample.labour"), quantityMilli: 2500, unit: .hour, unitPriceCents: 6_500)
        let travel = LineItem(title: T("sample.travel"), quantityMilli: 1000, unit: .lumpSum, unitPriceCents: 3_500, isLabour: true)
        let tap = LineItem(title: T("sample.tap"), quantityMilli: 1000, unit: .piece, unitPriceCents: 18_900)
        let tiles = LineItem(title: T("sample.tiles"), detail: T("measure.detail", SampleData.wall.text), quantityMilli: 12_000, unit: .squareMetre, unitPriceCents: 7_800, isLabour: true)

        func doc(_ kind: DocumentKind, _ number: String, _ customer: Party, _ items: [LineItem], issued: Int,
                 sent: Bool = true, paid: Bool = false, partly: Int = 0) -> BillingDocument {
            var d = BillingDocument(kind: kind, number: number, issueDate: day(issued))
            d.customer = customer
            d.items = items
            d.serviceDate = kind.isInvoice ? day(issued - 1) : nil
            d.dueDate = day(issued + (kind.isInvoice ? 14 : 30))
            d.sentAt = sent ? day(issued) : nil
            if paid { d.payments = [Payment(date: day(issued + 6), amountCents: d.totals.grossCents)] }
            if partly > 0 { d.payments = [Payment(date: day(issued + 3), amountCents: partly)] }
            return d
        }
        let kruger = party("Bäckerei Krüger GmbH", "Marktplatz 3", "34117", "Kassel", email: "buchhaltung@krueger.example")
        let lenz = party("Hausverwaltung Lenz", "Lindenallee 40", "34119", "Kassel")
        let ozturk = party(finalCustomer, "Gartenweg 7", "34131", "Kassel")
        let stadt = party("Stadtwerke Beispielstadt", "Am Rathaus 1", "34121", "Kassel", email: "rechnung@stadtwerke.example")
        let wagner = party("Petra Wagner", "Bergstraße 22", "34128", "Kassel")
        let brandt = party(draftCustomer, "Hafenstraße 5", "34125", "Kassel", email: "buero@malerei-brandt.example")

        let year = cal.component(.year, from: today)
        func number(_ prefix: String, _ value: Int) -> String { prefix + "-\(year)-" + String(format: "%03d", value) }

        // Angebote; Lenz ist angenommen und noch nicht abgerechnet, Öztürk hat Abschlag und Schlussrechnung.
        var offerLenz = doc(.offer, number("AN", 3), lenz, [hour, tap, travel], issued: -9)
        offerLenz.decision = .accepted
        var offerOzturk = doc(.offer, number("AN", 2), ozturk, [hour, tap, tiles], issued: -22)
        offerOzturk.decision = .accepted
        var offerBrandt = doc(.offer, number("AN", 1), brandt, [hour, travel], issued: -30)
        offerBrandt.decision = .declined
        let offerKruger = doc(.offer, number("AN", 4), kruger, [hour, tiles, travel], issued: -2)

        // Storniert: falscher Empfänger, danach neu geschrieben.
        var cancelled = doc(.invoice, number("RE", 1), wagner, [hour, travel], issued: -28)
        var storno = doc(.invoice, number("RE", 3), wagner, [hour, travel], issued: -20)
        cancelled.cancelledByNumber = storno.number
        storno.cancelsNumber = cancelled.number
        storno.dueDate = storno.issueDate

        var partial = Conversion.partial(from: offerOzturk, basisPoints: 3_000, number: number("RE", 4), date: day(-16), paymentDays: 14)
        partial.sentAt = day(-16)
        partial.payments = [Payment(date: day(-9), amountCents: partial.totals.grossCents)]
        var final = Conversion.invoice(from: offerOzturk, number: number("RE", 9), date: today, paymentDays: 14)
        final.serviceDate = day(-1)
        final.deduct([partial])

        // Stadtwerke: E-Rechnung mit Leitweg-ID vollständig; Krüger: E-Mail fehlt noch.
        var eInvoice = doc(.invoice, number("RE", 5), stadt, [hour, travel, tap], issued: -8)
        eInvoice.buyerReference = "04011000-12345-67"
        var gap = doc(.invoice, number("RE", 7), kruger, [hour, travel, tap], issued: 0, sent: false)
        gap.buyerReference = "Best. 4711"
        gap.customer.email = ""

        // Entwurf für eine Firma, alles vollständig: gleich mit XRechnung sendebereit.
        var draft = doc(.invoice, number("RE", 8), brandt, [hour, travel, tap], issued: 0, sent: false)
        draft.buyerReference = T("sample.reference")
        draft.note = T("sample.note")

        let docs: [BillingDocument] = [
            offerBrandt, offerOzturk, offerLenz, offerKruger,
            cancelled, storno, partial, final, eInvoice, gap,
            doc(.invoice, number("RE", 2), lenz, [hour, travel, tiles], issued: -23),
            doc(.invoice, number("RE", 6), wagner, [hour, travel, tiles], issued: -6, partly: 30_000),
            draft
        ]

        var data = BillingData()
        data.company = company
        data.documents = docs
        data.customers = [kruger, lenz, ozturk, stadt, wagner, brandt].map { Customer(party: $0) }
        var tileArticle = tiles
        tileArticle.detail = ""
        tileArticle.quantityMilli = 1000
        data.articles = [hour, travel, tap, tileArticle].map { Article(item: $0) }
        return data
    }
}
