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
    /// Nur in der neuen Gestaltung; sonst eine Meldung.
    case unread(UnreadStatement)

    var id: String {
        switch self {
        case .type(let income): return income ? "income" : "expense"
        case .scan: return "scan"
        case .profile: return "profile"
        case .statement: return "statement"
        case .unread: return "unread"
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
    /// Zeile mit „Rückgängig“ für alles andere: was geschehen ist, woran, und der Weg zurück.
    var undo: @MainActor (_ text: String, _ detail: String, _ back: @escaping @MainActor () -> Void) -> Void = { _, _, _ in }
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
            // Angedockt über der Menüleiste: Die Zeile verdeckt nichts.
            if store.unsaved { unsavedBar }
            if let undo { undoBar(undo).transition(.asymmetric(insertion: .identity, removal: .opacity)) }
            MRDock(selection: $tab) { sheet = .plus }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .background(MR.bg.ignoresSafeArea())
        .environment(\.mrActions, actions)
        .sheet(item: $sheet, onDismiss: openNext) { sheetView($0) }
        .fullScreenCover(item: $cover, onDismiss: openNext) { coverView($0) }
        .fileImporter(isPresented: $pickFile, allowedContentTypes: StatementDraft.types) { openStatement($0) }
        .modifier(DayChange(store: store))
        .modifier(WidgetUpdate(store: store, open: openLink))
        .reviewPrompt(core: core, isBusy: cover != nil)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            cover = .scan
        }
        // Verglichen werden Verträge und Schalter: Was die Erinnerungen ändert, plant neu.
        .onChange(of: store.fixed) { _, _ in Task { await NoticeReminders.refresh(store) } }
        .onAppear(perform: prepare)
        // War die Datei beim Start noch verschlossen, zeigt sich erst jetzt, ob sie lesbar ist.
        .onChange(of: store.loaded) { _, _ in reportDamage() }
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
            undo: { text, detail, back in show(Undo(text: text, detail: detail, back: back)) },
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
            StatementReviewView(draft: draft, today: store.today) { take($0) }
        case .unread(let file):
            StatementUnreadView(file: file) { choice in
                next = choice
                cover = nil
            } onClose: { cover = nil }
        }
    }

    /// Auszug übernehmen: Buchungen, schon Abgehaktes, neue Abbuchungstage und neue Fixkosten, zusammen zurückzunehmen.
    private func take(_ draft: StatementDraft) {
        let entries = draft.chosen
        let back = store.take(draft)
        cover = nil
        let open = draft.open
        var text = T("undo.imported", entries.count)
        if entries.isEmpty, let known = draft.paid.first {
            text = !draft.dayMoves.isEmpty ? T("undo.day")
                : known.amount == known.option.amount ? T("statement.booked", known.option.name).capitalizedFirst
                : T("undo.booked", known.option.name + ", " + known.amount.money(store.currency))
        }
        let new = draft.adopted.count
        if entries.isEmpty, new > 0 { text = T("undo.fixed", new) }
        let detail = open > 0 ? T("undo.notBooked", String(open)) : new > 0 && !entries.isEmpty ? T("undo.fixed", new) : ""
        show(Undo(text: text, detail: detail, back: back))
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
        // Ging das Foto nicht mit, steht das da, statt dass es später fehlt.
        let isPhotoLost = photo != nil && name == nil
        offerUndo(list, text: T("undo.booked", total.money(store.currency)), detail: isPhotoLost ? T("receipt.noPhoto") : list.first?.merchant ?? "")
    }

    private func openStatement(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else {
            reportUnread("", CocoaError(.fileReadUnknown))
            return
        }
        let entries = store.entries, fixed = store.fixed, currency = store.currency, startDay = store.monthStartDay
        Task { @MainActor in
            do {
                let draft = try await StatementDraft.load(url, entries: entries, fixed: fixed, currency: currency, monthStartDay: startDay)
                cover = .statement(draft)
            } catch {
                reportUnread(url.lastPathComponent, error)
            }
        }
    }

    private func reportUnread(_ name: String, _ error: Error) {
        let look: String = UserDefaults.standard.string(forKey: LookVariant.storageKey) ?? ""
        if LookVariant.shown(look) == .bold {
            cover = .unread(UnreadStatement(name: name, error: error))
        } else {
            message = Message(title: T("statement.error.title"), text: StatementDraft.text(for: error))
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

    // MARK: Widget

    /// Taste im Widget: sofort das Ausgabe-Tastenfeld. Ein offener Bon, ein Auszug oder ein Blatt mit Eingaben bleibt, wie es ist; es
    /// ginge sonst verloren.
    private func openLink(_ url: URL) {
        guard QuedoLink.opensPad(url) else { return }
        Task { @MainActor in
            // Beim Kaltstart steht die Seite noch nicht ganz; ein Vollbild mitten im Aufbau bliebe hängen.
            try? await Task.sleep(nanoseconds: 350_000_000)
            guard !core.isPaywallPresented, !pickFile else { return }
            switch cover {
            case .type(_), .scan, .statement(_): return
            // Nur das Profil selbst liegt oben: Ein Blatt darüber bleibt offen.
            case .profile: if MRStack.count > 1 { return }
            case .unread(_), nil: break
            }
            switch sheet {
            case .edit(_): return
            case .plus:
                next = .expense
                sheet = nil
            case nil:
                // Topf oder Fixkosten gerade in Bearbeitung.
                if cover == nil && MRStack.count > 0 { return }
                cover = .type(income: false)
            }
        }
    }

    // MARK: Rückgängig

    private func remove(_ entry: Entry) {
        let paidFixed = store.paysFixed(entry)
        store.delete(entry)
        show(Undo(text: T("undo.deleted"), detail: store.title(of: entry)) { store.restore(entry, paidFixed: paidFixed) })
    }

    private func offerUndo(_ entries: [Entry], text: String, detail: String) {
        show(Undo(text: text, detail: detail) { store.delete(entries) })
    }

    private func show(_ new: Undo) {
        // Ohne Einblenden: Der Weg zurück steht sofort da.
        undo = new
        UIAccessibility.post(notification: .announcement, argument: [new.text, new.detail, T("undo.action")].filter { !$0.isEmpty }.joined(separator: ", "))
        // Mit VoiceOver dauert der Weg zum Knopf länger.
        var seconds: UInt64 = UIAccessibility.isVoiceOverRunning ? 20 : 6
        #if DEBUG
        // Bildschirmfotos: Die Zeile bleibt stehen, bis das Foto gemacht ist.
        if UserDefaults.standard.object(forKey: "shotOpen") != nil { seconds = 600 }
        #endif
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: seconds * 1_000_000_000)
            if undo?.id == new.id { withAnimation(.easeOut(duration: 0.2)) { undo = nil } }
        }
    }

    /// Zeile „4,60 € gebucht · Rückgängig“ über der Menüleiste.
    private func undoBar(_ item: Undo) -> some View {
        VStack(spacing: 0) {
            MRRule()
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(item.text).mr(.text).foregroundStyle(MR.ink)
                    if !item.detail.isEmpty { Text(item.detail).mr(.note).foregroundStyle(MR.sub).lineLimit(1) }
                }
                .mrWrap()
                Spacer(minLength: 0)
                Button {
                    // Der zweite von zwei schnellen Tipps kommt noch an, während die Zeile ausblendet.
                    guard undo?.id == item.id else { return }
                    item.back()
                    withAnimation(.easeOut(duration: 0.2)) { undo = nil }
                    Haptics.tick()
                } label: {
                    Text(T("undo.action")).mr(.strong).foregroundStyle(MR.ac).lineLimit(1).fixedSize().mrTap(12, 12)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("undo")
            }
            .padding(.vertical, 12)
            .padding(.horizontal, MRGrid.margin)
        }
        .background(MR.bg)
        .accessibilityElement(children: .contain)
    }

    /// Bleibt stehen, bis die Änderung wirklich auf dem iPhone liegt.
    private var unsavedBar: some View {
        VStack(spacing: 0) {
            MRRule()
            HStack(spacing: 14) {
                Text(T("save.failed").mrTied).mr(.link).foregroundStyle(MR.over).mrWrap()
                Spacer(minLength: 0)
                Button { store.saveAgain() } label: { Text(T("save.again")).mr(.strong).foregroundStyle(MR.ac).lineLimit(1).fixedSize().mrTap(12, 12) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("saveAgain")
            }
            .padding(.vertical, 12)
            .padding(.horizontal, MRGrid.margin)
        }
        .background(MR.bg)
        .accessibilityElement(children: .contain)
        .onAppear { UIAccessibility.post(notification: .announcement, argument: T("save.failed")) }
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
        reportDamage()
        shotStart(values)
        Task { await NoticeReminders.refresh(store) }
    }

    /// Nie still leer weitermachen: Fehlt etwas, sagt es die App und nennt die Datei, die noch da ist.
    private func reportDamage() {
        switch store.loaded {
        case .damaged: message = Message(title: T("damaged.title"), text: T("damaged.text"))
        case .partly: message = Message(title: T("damaged.partly.title"), text: T("damaged.partly.text"))
        case .fresh, .ok, .locked: break
        }
    }

    /// Startargumente der CI für Bildschirmfotos (`screenshots.txt`). Ohne sie passiert hier nichts.
    private func shotStart(_ values: UserDefaults) {
        if let start = values.string(forKey: "startTab"), let t = MRTab(rawValue: start) { tab = t }
        guard let open = values.string(forKey: "shotOpen") else { return }
        // Erst wenn der Hauptbereich steht: Ein Blatt mitten im Aufbau blieb auf langsamen Rechnern hängen.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { shotOpen(open) }
    }

    private func shotOpen(_ target: String) {
        let values = UserDefaults.standard
        switch target {
        case "plus": sheet = .plus
        case "pad": cover = .type(income: values.bool(forKey: "shotIncome"))
        case "profile":
            // Mit Zustimmung zur KI-Auswertung, damit auch ihre Zeile zu sehen ist.
            core.giveAIConsent()
            cover = .profile
        case "statement": cover = .statement(DemoData.statement(store))
        #if DEBUG
        // Eine Datei, die sich nicht lesen ließ: falsche Art, ohne Umsätze, gepackt.
        case "unreadpdf": reportUnread("Auszug-2026-12.pdf", StatementReader.Failure.pdf)
        case "unreadtable": reportUnread("Auszug-2026-12.csv", StatementReader.Failure.noTable)
        case "unreadzip": reportUnread("Auszug-2026-12.zip", StatementReader.Failure.zip)
        #endif
        case "potgone": if let pot = store.pots.first {
            store.setPot(pot.category, limit: nil)
            show(Undo(text: T("undo.potDeleted"), detail: pot.category.title) { store.setPot(pot.category, limit: pot.limit) })
        }
        case "imported": take(DemoData.statement(store))
        case "edit": if let entry = store.entries.first(where: { $0.photo != nil }) { sheet = .edit(entry) }
        case "undo":
            let entry = Entry(amount: Decimal(4.6).cents, category: .groceries, date: store.today)
            store.add(entry)
            offerUndo([entry], text: T("undo.booked", entry.amount.money(store.currency)), detail: entry.category.title)
        default: break
        }
    }
}

/// Was gerade über dem Hauptbereich liegt.
@MainActor
enum MRStack {
    /// Zahl der Blätter und Vollbilder übereinander; das Fenster der App-Sperre zählt nicht.
    static var count: Int {
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        var top = windows.first { $0.windowLevel == .normal && $0.rootViewController != nil }?.rootViewController
        var count = 0
        while let next = top?.presentedViewController {
            count += 1
            top = next
        }
        return count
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

/// Eigene Menüleiste, 56 hoch: vier Reiter und in der Mitte das runde Plus, ganz in der Leiste.
struct MRDock: View {
    @Binding var selection: MRTab
    let onPlus: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 0) {
            MRRule()
            HStack(alignment: .top, spacing: 0) {
                item(.month)
                item(.bookings)
                plusButton
                item(.pots)
                item(.fixed)
            }
            .padding(.horizontal, 6)
            .frame(height: MRGrid.isSmall ? 57 : 55, alignment: .top)
        }
        .background(MR.bg.ignoresSafeArea(edges: .bottom))
    }

    private func item(_ tab: MRTab) -> some View {
        let active = selection == tab
        let large = typeSize.isAccessibilitySize
        return Button {
            if selection != tab { Haptics.tick() }
            selection = tab
        } label: {
            VStack(spacing: 3) {
                MRIcon(glyph: tab.glyph, large: 36, lineWidth: active ? 1.9 : 1.55)
                // Bei sehr großer Schrift nur das Symbol; der Name kommt über „Größerer Text“ beim langen Drücken.
                if !large { Text(T(tab.titleKey)).mr(.tab).lineLimit(1).fixedSize() }
            }
            .foregroundStyle(active ? MR.ac : MR.mute)
            .padding(.top, large ? 10 : 6)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .top)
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
            MRIcon(glyph: .plus, size: 26, lineWidth: 2.1).foregroundStyle(MR.onBtn)
                .frame(width: 48, height: 48)
                .background(MR.btn, in: Circle())
                .padding(.top, typeSize.isAccessibilitySize ? 9 : 5)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("plus.title"))
        .accessibilityIdentifier("plus")
    }
}

/// Blatt hinter dem Plus: Bon fotografieren · Ausgabe · Einnahme · Kontoauszug.
struct PlusMenu: View {
    let receiptsLeft: Int
    let premium: Bool
    let choose: (MRPlusChoice) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        MRSheetPage(fits: true, bottom: 5) {
            MRCloseHead(title: T("plus.title")) { dismiss() }.padding(.bottom, 12)
            row(.camera, T("plus.scan"), T(premium ? "plus.scan.subPremium" : "plus.scan.sub", receiptsLeft), .scan)
            MRRule()
            row(.pencil, T("plus.expense"), T("plus.expense.sub"), .expense)
            MRRule()
            row(.plus, T("plus.income"), T("plus.income.sub"), .income)
            MRRule()
            row(.doc, T("plus.statement"), T("plus.statement.sub"), .statement)
        } foot: { EmptyView() }
    }

    private func row(_ glyph: MRGlyph, _ title: String, _ sub: String, _ choice: MRPlusChoice) -> some View {
        Button { choose(choice) } label: {
            HStack(spacing: 16) {
                MRIcon(glyph: glyph, size: 26, lineWidth: 1.6).foregroundStyle(MR.ac)
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).mr(.text).foregroundStyle(MR.ink)
                    Text(sub).mr(.note).foregroundStyle(MR.sub)
                }
                .mrWrap()
                Spacer(minLength: 0)
            }
            .padding(.vertical, 13)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
