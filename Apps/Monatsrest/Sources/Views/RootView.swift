import SwiftUI
import Combine
import UIKit
import PhotoCore

/// Reiter der eigenen Menüleiste.
enum MRTab: String, CaseIterable {
    case month, bookings, pots, fixed

    var titleKey: String { "tab.\(rawValue)" }

    var glyph: MRGlyph {
        switch self {
        case .month: return .month
        case .bookings: return .bookings
        case .pots: return .pots
        case .fixed: return .fixed
        }
    }
}

/// Blätter über dem Hauptbereich.
enum MRSheet: Identifiable {
    case plus
    case edit(Entry)

    var id: String {
        switch self {
        case .plus: return "plus"
        case .edit(let e): return "edit-\(e.id)"
        }
    }
}

/// Vollbilder über dem Hauptbereich.
enum MRCover: Identifiable {
    case type(income: Bool)
    case scan
    case profile
    case statement(StatementDraft)

    var id: String {
        switch self {
        case .type(let income): return income ? "income" : "expense"
        case .scan: return "scan"
        case .profile: return "profile"
        case .statement: return "statement"
        }
    }
}

/// Weg aus dem ＋-Blatt.
enum MRPlusChoice { case scan, expense, income, statement }

/// Aktionen, die jeder Bildschirm auslösen kann (Bon, Tippen, Bearbeiten).
struct MRActions {
    var scan: @MainActor () -> Void = {}
    var type: @MainActor (_ income: Bool) -> Void = { _ in }
    var edit: @MainActor (Entry) -> Void = { _ in }
    /// Löschen mit „Rückgängig“.
    var delete: @MainActor (Entry) -> Void = { _ in }
    /// Zu einem Reiter wechseln („Alle“ auf „Monat“).
    var show: @MainActor (MRTab) -> Void = { _ in }
    /// Buchungen einer Kategorie zeigen, `offset` Monate zurück.
    var showCategory: @MainActor (Category, Int) -> Void = { _, _ in }
    var profile: @MainActor () -> Void = {}
    var importStatement: @MainActor () -> Void = {}
}

private struct MRActionsKey: EnvironmentKey {
    static let defaultValue = MRActions()
}

extension EnvironmentValues {
    var mrActions: MRActions {
        get { self[MRActionsKey.self] }
        set { self[MRActionsKey.self] = newValue }
    }
}

/// Hauptbereich: Monat · Buchungen · ＋ · Töpfe · Fix, eigene Menüleiste unten.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BudgetStore.self) private var store
    @State private var tab: MRTab = .month
    /// Sichtschutz: Übersichten neu aufbauen, wenn „Beträge verbergen“ umgeschaltet wird.
    @AppStorage(MRPrivacy.hideKey) private var hideAmounts = false
    @State private var sheet: MRSheet?
    @State private var cover: MRCover?
    /// Erst wenn das ＋-Blatt ganz zu ist, nimmt iOS das nächste Vollbild an.
    @State private var next: MRPlusChoice?
    @State private var bookingFilter = BookingFilter()
    @State private var undo: Undo?
    @State private var countedCaptures: Set<UUID> = []
    @State private var message: Message?
    @State private var pickFile = false
    @MainActor private static var didSeed = false

    /// Letzte Änderung, zurückzunehmen für einige Sekunden.
    private struct Undo {
        let id = UUID()
        let text: String
        let detail: String
        let back: @MainActor () -> Void
    }

    private struct Message {
        let title: String
        let text: String
    }

    var body: some View {
        VStack(spacing: 0) {
            pages
                .overlay(alignment: .bottom) {
                    if let undo { undoBar(undo).transition(.opacity) }
                }
            MRDock(selection: $tab) { sheet = .plus }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .mrScreen()
        .environment(\.mrActions, actions)
        .sheet(item: $sheet, onDismiss: openNext) { sheetView($0) }
        .fullScreenCover(item: $cover) { coverView($0) }
        .fileImporter(isPresented: $pickFile, allowedContentTypes: StatementDraft.types) { openStatement($0) }
        .modifier(DayChange(store: store))
        .reviewPrompt(core: core, isBusy: cover != nil)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            cover = .scan
        }
        // Verglichen werden Verträge und Schalter: Was die Erinnerungen ändert, plant neu.
        .onChange(of: store.fixed) { _, _ in Task { await NoticeReminders.refresh(store) } }
        .onAppear(perform: prepare)
        .alert(message?.title ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button(T("common.done"), role: .cancel) {}
        } message: {
            Text(message?.text ?? "")
        }
    }

    private var pages: some View {
        TabView(selection: $tab) {
            page(.month) { MonthView() }
            page(.bookings) { BookingsView(filter: $bookingFilter) }
            page(.pots) { PotsView() }
            page(.fixed) { FixedView() }
        }
    }

    private func page<Content: View>(_ kind: MRTab, @ViewBuilder content: () -> Content) -> some View {
        content()
            .id(hideAmounts)
            .tag(kind)
            .toolbar(.hidden, for: .tabBar)
    }

    private var actions: MRActions {
        MRActions(
            scan: openScan,
            type: { income in cover = .type(income: income) },
            edit: { entry in sheet = .edit(entry) },
            delete: remove,
            show: { next in tab = next },
            showCategory: { category, offset in
                bookingFilter = BookingFilter(offset: offset, category: category)
                tab = .bookings
            },
            profile: { cover = .profile },
            importStatement: { pickFile = true }
        )
    }

    // MARK: Blätter

    @ViewBuilder
    private func sheetView(_ item: MRSheet) -> some View {
        switch item {
        case .plus:
            PlusMenu(receiptsLeft: receiptsLeft, premium: core.purchases.hasAccess) { choice in
                next = choice
                sheet = nil
            }
        case .edit(let entry):
            EntryEditView(entry: entry, onDelete: remove)
        }
    }

    private func openNext() {
        guard let choice = next else { return }
        next = nil
        switch choice {
        case .scan: openScan()
        case .expense: cover = .type(income: false)
        case .income: cover = .type(income: true)
        case .statement: pickFile = true
        }
    }

    @ViewBuilder
    private func coverView(_ item: MRCover) -> some View {
        switch item {
        case .type(let income):
            EntryPadView(income: income) { saved in
                cover = nil
                offerUndo([saved], text: T("undo.booked", saved.amount.money(store.currency)), detail: saved.category.title)
            }
        case .scan:
            scanFlow
        case .profile:
            ProfileView()
        case .statement(let draft):
            StatementReviewView(draft: draft) { entries, moves in
                store.add(entries)
                let old = moves.compactMap { store.move($0) }
                cover = nil
                show(Undo(text: entries.isEmpty ? T("undo.day") : T("undo.imported", entries.count), detail: "") {
                    store.delete(entries)
                    for cost in old { store.upsertFixed(cost) }
                })
            }
        }
    }

    private var scanFlow: some View {
        ScanFlowView<ReceiptReading, ReceiptResultView>(
            config: AppRecipe.scanConfig(store: store),
            rejection: { reading in
                reading.is_receipt ? nil : ScanRejection(title: T("scan.reject.title"), tip: T("scan.reject.tip"))
            },
            onClose: { cover = nil }
        ) { scan in
            ReceiptResultView(scan: scan) { entries in
                book(entries, photo: scan.images.first)
                scan.close()
            } onShown: {
                if !countedCaptures.contains(scan.captureID) {
                    countedCaptures.insert(scan.captureID)
                    store.countReceipt()
                }
            }
        }
    }

    /// Bon buchen: Das Foto bleibt auf dem iPhone bei der Buchung.
    private func book(_ entries: [Entry], photo: UIImage?) {
        let name = photo.flatMap { store.photos.save($0) }
        let list = entries.map { entry -> Entry in
            var e = entry
            e.photo = name
            return e
        }
        store.add(list)
        core.notePositiveMoment()
        Haptics.success()
        let total = list.reduce(Decimal(0)) { $0 + $1.amount }
        offerUndo(list, text: T("undo.booked", total.money(store.currency)), detail: list.first?.merchant ?? "")
    }

    private func openStatement(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else { return }
        let entries = store.entries, fixed = store.fixed, currency = store.currency, startDay = store.monthStartDay
        Task { @MainActor in
            do {
                let draft = try await StatementDraft.load(url, entries: entries, fixed: fixed, currency: currency, monthStartDay: startDay)
                cover = .statement(draft)
            } catch {
                message = Message(title: T("statement.error.title"), text: StatementDraft.text(for: error))
            }
        }
    }

    // MARK: Bon

    /// Bon-Fotos, die in diesem Monat noch gehen (gratis 10, mit Abo die faire Grenze).
    private var receiptsLeft: Int {
        let limit = core.purchases.hasAccess ? AppRecipe.premiumReceiptsPerMonth : AppRecipe.freeReceiptsPerMonth
        return max(0, limit - store.receiptsThisMonth)
    }

    /// Bon-Foto nur innerhalb der Grenze: ohne Abo ehrlich die Bezahlseite, mit Abo ein Hinweis auf die Monatsgrenze.
    private func openScan() {
        if receiptsLeft > 0 {
            cover = .scan
        } else if core.purchases.hasAccess {
            message = Message(title: T("scan.limit.title"), text: T("scan.limit.text", AppRecipe.premiumReceiptsPerMonth))
        } else {
            core.isPaywallPresented = true
        }
    }

    // MARK: Rückgängig

    private func remove(_ entry: Entry) {
        store.delete(entry)
        show(Undo(text: T("undo.deleted"), detail: store.title(of: entry)) { store.add(entry) })
    }

    private func offerUndo(_ entries: [Entry], text: String, detail: String) {
        show(Undo(text: text, detail: detail) { store.delete(entries) })
    }

    private func show(_ new: Undo) {
        withAnimation(.easeOut(duration: 0.2)) { undo = new }
        UIAccessibility.post(notification: .announcement, argument: new.text + ", " + T("undo.action"))
        // Mit VoiceOver dauert der Weg zum Knopf länger.
        let seconds: UInt64 = UIAccessibility.isVoiceOverRunning ? 20 : 6
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: seconds * 1_000_000_000)
            if undo?.id == new.id { withAnimation(.easeOut(duration: 0.2)) { undo = nil } }
        }
    }

    /// Leiste „4,80 € gebucht · Rückgängig“ über der Menüleiste.
    private func undoBar(_ item: Undo) -> some View {
        MRRow(minHeight: 56) {
            VStack(alignment: .leading, spacing: 1) {
                Text(item.text).mr(.bodyStrong)
                if !item.detail.isEmpty { Text(item.detail).mr(.note).lineLimit(1) }
            }
            .foregroundStyle(MR.toastText)
        } value: {
            Button {
                item.back()
                withAnimation(.easeOut(duration: 0.2)) { undo = nil }
                Haptics.tick()
            } label: {
                MRLink(T("undo.action"), type: .bodyBold, color: MR.toastAction)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("undo")
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.horizontal, 18)
        .background(MR.toastFill, in: RoundedRectangle(cornerRadius: MR.radius, style: .continuous))
        .padding(.horizontal, 16)
        .padding(.bottom, 22)
        .accessibilityElement(children: .contain)
    }

    // MARK: Start

    private func prepare() {
        ExportFile.clear()
        store.removeOrphanPhotos()
        let values = UserDefaults.standard
        #if DEBUG
        // Bildschirmfotos: jedes Bild beginnt mit leeren Daten, sonst zeigt es die Beispiele des vorigen.
        if values.object(forKey: "shotStage") != nil, !Self.didSeed { store.eraseAll() }
        #endif
        if values.bool(forKey: "seedDemo"), !Self.didSeed {
            DemoData.seed(into: store, kind: values.string(forKey: "demo") ?? "")
        }
        Self.didSeed = true
        if store.loaded == .damaged { message = Message(title: T("damaged.title"), text: T("damaged.text")) }
        shotStart(values)
        Task { await NoticeReminders.refresh(store) }
    }

    /// Startargumente der CI für Bildschirmfotos (`screenshots.txt`). Ohne sie passiert hier nichts.
    private func shotStart(_ values: UserDefaults) {
        if let start = values.string(forKey: "startTab"), let t = MRTab(rawValue: start) { tab = t }
        guard let open = values.string(forKey: "shotOpen") else { return }
        // Erst wenn der Hauptbereich steht: Ein Blatt mitten im Aufbau blieb auf langsamen Rechnern hängen.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { shotOpen(open) }
    }

    private func shotOpen(_ target: String) {
        switch target {
        case "plus": sheet = .plus
        case "pad": cover = .type(income: false)
        case "profile": cover = .profile
        case "statement": cover = .statement(DemoData.statement(store))
        case "edit": if let entry = store.entries.last(where: { $0.source == .receipt }) { sheet = .edit(entry) }
        case "undo":
            show(Undo(text: T("undo.booked", Decimal(4.6).cents.money(store.currency)), detail: Category.groceries.title) {})
        default: break
        }
    }
}

/// Hält „heute“ aktuell: beim Zurückkommen, um Mitternacht, bei Zeitumstellung, neuer Uhrzeit oder Zeitzone.
private struct DayChange: ViewModifier {
    let store: BudgetStore
    @Environment(\.scenePhase) private var phase

    func body(content: Content) -> some View {
        content
            .onChange(of: phase) { _, new in if new == .active { store.refreshDay() } }
            .onReceive(note(UIApplication.significantTimeChangeNotification)) { _ in store.refreshDay() }
            .onReceive(note(.NSSystemTimeZoneDidChange)) { _ in store.refreshDay() }
    }

    private func note(_ name: Notification.Name) -> some Publisher<Notification, Never> {
        NotificationCenter.default.publisher(for: name).receive(on: DispatchQueue.main)
    }
}

/// Eigene Menüleiste: vier Reiter und in der Mitte das runde ＋, der einzige Hauptknopf der App.
struct MRDock: View {
    @Binding var selection: MRTab
    let onPlus: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            item(.month)
            item(.bookings)
            plusButton
            item(.pots)
            item(.fixed)
        }
        .padding(.horizontal, 6)
        .padding(.top, 9)
        .background(alignment: .top) { MRRule() }
        .background(MR.bg.ignoresSafeArea(edges: .bottom))
    }

    private func item(_ tab: MRTab) -> some View {
        let active = selection == tab
        return Button {
            if selection != tab { Haptics.tick() }
            selection = tab
        } label: {
            VStack(spacing: 4) {
                MRIcon(glyph: tab.glyph, size: 24, lineWidth: active ? 1.9 : 1.5)
                // Bei sehr großer Schrift nur das Symbol; der Name kommt über „Größerer Text“ beim langen Drücken.
                if !typeSize.isAccessibilitySize {
                    Text(T(tab.titleKey)).mr(.tab).lineLimit(1).fixedSize()
                        .dynamicTypeSize(...DynamicTypeSize.xLarge)
                }
            }
            .foregroundStyle(active ? MR.active : MR.mute)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(tab.titleKey))
        .accessibilityAddTraits(active ? [.isSelected] : [])
        .accessibilityShowsLargeContentViewer { Text(T(tab.titleKey)) }
    }

    private var plusButton: some View {
        Button {
            Haptics.tap()
            onPlus()
        } label: {
            MRGlyphShape(glyph: .plus)
                .stroke(MR.onBtn, style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                .frame(width: 30, height: 30)
                .frame(width: 56, height: 56)
                .background(MR.btn, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .padding(.top, -20)
        .frame(width: 72)
        .accessibilityLabel(T("plus.title"))
        .accessibilityIdentifier("plus")
    }
}

/// Blatt hinter ＋: Bon fotografieren · Ausgabe · Einnahme · Kontoauszug.
struct PlusMenu: View {
    let receiptsLeft: Int
    let premium: Bool
    let choose: (MRPlusChoice) -> Void
    @State private var height: CGFloat = 340

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                row(.camera, T("plus.scan"), T(premium ? "plus.scan.subPremium" : "plus.scan.sub", receiptsLeft), .scan)
                MRRule()
                row(.pencil, T("plus.expense"), T("plus.expense.sub"), .expense)
                MRRule()
                row(.plus, T("plus.income"), T("plus.income.sub"), .income)
                MRRule()
                row(.doc, T("plus.statement"), T("plus.statement.sub"), .statement)
            }
            .padding(.horizontal, 24)
            .padding(.top, 26)
            .padding(.bottom, 8)
            .background(GeometryReader { geo in
                Color.clear.onAppear { height = geo.size.height }.onChange(of: geo.size.height) { _, new in height = new }
            })
        }
        .scrollBounceBehavior(.basedOnSize)
        .mrScreen()
        .presentationDetents([.height(height)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(28)
    }

    private func row(_ glyph: MRGlyph, _ title: String, _ sub: String, _ choice: MRPlusChoice) -> some View {
        Button { choose(choice) } label: {
            HStack(spacing: 18) {
                MRIcon(glyph: glyph, size: 26).foregroundStyle(MR.ac)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).mr(.bodyLarge).foregroundStyle(MR.ink)
                    Text(sub).mr(.note).foregroundStyle(MR.sub)
                }
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 15)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
