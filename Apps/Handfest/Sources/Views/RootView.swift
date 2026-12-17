import SwiftUI
import PhotoCore

/// Menü wie beim Leitbild (LEITBILD.md, Entwurf Leiste-B1): Rechnungen · Angebote · [+ Neu] · Kunden · Mehr.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BillingStore.self) private var store
    @State private var navigator = Navigator()
    @State private var showNew = false
    @State private var showScan = false

    /// Ändert sich, wenn sich Fälligkeit, Versand oder Zahlung einer Rechnung ändert.
    private var dueSignature: String {
        store.data.documents.filter(\.kind.isInvoice)
            .map { "\($0.id)\($0.dueDate?.timeIntervalSince1970 ?? 0)\($0.sentAt != nil)\($0.totals.dueCents)" }
            .joined()
    }

    var body: some View {
        @Bindable var navigator = navigator
        TabShell(
            tabs: [
                ShellTab(id: "invoices", title: T("tab.invoices"), systemImage: "doc.text") {
                    InvoiceListView(onNew: { showNew = true })
                        .environment(\.shellClearance, ShellClearance.dock)
                },
                ShellTab(id: "offers", title: T("tab.offers"), systemImage: "doc.badge.clock") {
                    OfferListView(onNewOffer: { create(.offer) })
                        .environment(\.shellClearance, ShellClearance.dock)
                },
                ShellTab(id: "customers", title: T("tab.customers"), systemImage: "person.2") {
                    CustomersView()
                        .environment(\.shellClearance, ShellClearance.dock)
                },
                ShellTab(id: "more", title: T("tab.more"), systemImage: "ellipsis") {
                    MoreView()
                        .environment(\.shellClearance, ShellClearance.dock)
                }
            ],
            selection: $navigator.tab,
            scanLabel: T("new.a11y"),
            scanTitle: T("tab.new"),
            onScan: { showNew = true }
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
        .sheet(isPresented: $showNew) {
            NewDocumentSheet { choice in
                switch choice {
                case .invoice: create(.invoice)
                case .offer: create(.offer)
                case .photo: startPhoto()
                }
            }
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
                    onRetake: scan.retake,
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

    private func create(_ kind: DocumentKind) {
        guard NewDocument.mayCreate(store: store, core: core) else { return }
        let doc = store.draft(kind)
        store.save(doc)
        navigator.open(doc)
    }

    private func startPhoto() {
        guard NewDocument.mayCreate(store: store, core: core) else { return }
        // Erst öffnen, wenn das Blatt „Was möchten Sie schreiben?“ zu ist (sonst geht die Kamera beim Schließen verloren).
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 450_000_000)
            showScan = true
        }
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

    /// `-shotOpen editor|offer|send|new`: öffnet eine Ansicht für die Bildschirmfotos.
    static var shotOpen: String? { UserDefaults.standard.string(forKey: "shotOpen") }

    /// Freies Beispielfoto des tropfenden Hahns (Resources/Samples/LIZENZEN.md).
    static var sampleTap: UIImage? {
        Bundle.main.url(forResource: "demo-wasserhahn", withExtension: "jpg").flatMap { UIImage(contentsOfFile: $0.path) }
    }

    /// Bei automatischen Bildschirmfotos das Beispielfoto statt des einfarbigen Platzhalters.
    static var shotImage: UIImage? {
        UserDefaults.standard.bool(forKey: "shotScan") ? sampleTap : nil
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

    static func openIfRequested(store: BillingStore, navigator: Navigator) {
        switch shotOpen {
        case "editor", "send":
            if let doc = store.invoices.first(where: { $0.sentAt == nil }) ?? store.invoices.first { navigator.open(doc) }
        case "offer":
            if let doc = store.offers.first(where: { $0.decision == nil }) { navigator.open(doc) }
        default: break
        }
    }
}

/// Beispieldaten für Bildschirmfotos (alle Namen erfunden).
enum SampleData {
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
        let travel = LineItem(title: T("sample.travel"), quantityMilli: 1000, unit: .lumpSum, unitPriceCents: 3_500)
        let tap = LineItem(title: T("sample.tap"), quantityMilli: 1000, unit: .piece, unitPriceCents: 18_900)
        let tiles = LineItem(title: T("sample.tiles"), quantityMilli: 12_000, unit: .squareMetre, unitPriceCents: 7_800)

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
        let ozturk = party("Familie Öztürk", "Gartenweg 7", "34131", "Kassel")
        let stadt = party("Stadtwerke Beispielstadt", "Am Rathaus 1", "34121", "Kassel")
        let wagner = party("Petra Wagner", "Bergstraße 22", "34128", "Kassel")
        let brandt = party("Malerei Brandt", "Hafenstraße 5", "34125", "Kassel")

        var docs: [BillingDocument] = [
            doc(.invoice, "RE-2026-006", kruger, [hour, travel, tap], issued: -4),
            doc(.invoice, "RE-2026-005", lenz, [hour, travel, tiles], issued: -23),
            doc(.invoice, "RE-2026-004", ozturk, [hour, tap], issued: -12, paid: true),
            doc(.invoice, "RE-2026-003", wagner, [hour, travel, tiles], issued: -6, partly: 30_000),
            doc(.invoice, "RE-2026-007", brandt, [hour, travel], issued: 0, sent: false),
            doc(.offer, "AN-2026-004", kruger, [hour, tiles, travel], issued: -2),
            doc(.offer, "AN-2026-003", lenz, [hour, tap, travel], issued: -9),
            doc(.offer, "AN-2026-002", ozturk, [hour, tap], issued: -15),
            doc(.offer, "AN-2026-001", brandt, [hour, travel], issued: -30)
        ]
        var eInvoice = doc(.invoice, "RE-2026-002", stadt, [hour, travel, tap], issued: -8)
        eInvoice.buyerReference = "04011000-12345-67"
        docs.append(eInvoice)
        docs[6].decision = .accepted
        docs[7].decision = .accepted
        docs[8].decision = .declined

        var data = BillingData()
        data.company = company
        data.documents = docs
        data.customers = [kruger, lenz, ozturk, stadt, wagner, brandt].map { Customer(party: $0) }
        data.articles = [hour, travel, tap, tiles].map { Article(item: $0) }
        return data
    }
}
