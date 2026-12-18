import SwiftUI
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

/// Was über dem Hauptbereich geöffnet ist.
enum MRSheet: Identifiable {
    case plus
    case expense
    case income
    case edit(Entry)

    var id: String {
        switch self {
        case .plus: return "plus"
        case .expense: return "expense"
        case .income: return "income"
        case .edit(let e): return "edit-\(e.id)"
        }
    }

    var isIncome: Bool {
        if case .income = self { return true }
        return false
    }
}

/// Aktionen, die jeder Bildschirm auslösen kann (Bon, Tippen, Bearbeiten).
struct MRActions {
    var scan: @MainActor () -> Void = {}
    var type: @MainActor (_ income: Bool) -> Void = { _ in }
    var edit: @MainActor (Entry) -> Void = { _ in }
    /// Zu einem Reiter wechseln („Alle“ auf „Monat“).
    var show: @MainActor (MRTab) -> Void = { _ in }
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
    @State private var cover: MRSheet?
    @State private var showScan = false
    @State private var undo: Entry?
    @State private var undoTask: Task<Void, Never>?
    @State private var countedCaptures: Set<UUID> = []
    @State private var receiptLimitReached = false
    @MainActor private static var didSeed = false

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $tab) {
                MonthView()
                    .id(hideAmounts)
                    .tag(MRTab.month)
                    .toolbar(.hidden, for: .tabBar)
                BookingsView()
                    .id(hideAmounts)
                    .tag(MRTab.bookings)
                    .toolbar(.hidden, for: .tabBar)
                PotsView()
                    .id(hideAmounts)
                    .tag(MRTab.pots)
                    .toolbar(.hidden, for: .tabBar)
                FixedView()
                    .id(hideAmounts)
                    .tag(MRTab.fixed)
                    .toolbar(.hidden, for: .tabBar)
            }
            .overlay(alignment: .bottom) {
                if let undo { undoBar(undo).transition(.move(edge: .bottom).combined(with: .opacity)) }
            }
            MRDock(selection: $tab) { sheet = .plus }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .mrScreen()
        .environment(\.mrActions, MRActions(
            scan: openScan,
            type: { income in cover = income ? .income : .expense },
            edit: { entry in sheet = .edit(entry) },
            show: { next in tab = next }
        ))
        .sheet(item: $sheet) { item in
            switch item {
            case .plus:
                PlusMenu(receiptsLeft: receiptsLeft, premium: core.purchases.hasAccess) { next in
                    sheet = nil
                    Task { @MainActor in
                        try? await Task.sleep(nanoseconds: 350_000_000)
                        switch next {
                        case .plus: break
                        case .expense, .income: cover = next
                        case .edit: sheet = next
                        }
                    }
                } onScan: {
                    sheet = nil
                    Task { @MainActor in
                        try? await Task.sleep(nanoseconds: 350_000_000)
                        openScan()
                    }
                }
                .presentationDetents([.height(320), .medium])
                .presentationCornerRadius(20)
            case .edit(let entry):
                EntryEditView(entry: entry, isNew: false)
            case .expense, .income:
                EmptyView()
            }
        }
        .fullScreenCover(item: $cover) { item in
            EntryPadView(income: item.isIncome) { saved in
                cover = nil
                showUndo(saved)
            }
            .environment(core)
            .environment(store)
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<ReceiptReading, ReceiptResultView>(
                config: AppRecipe.scanConfig(store: store),
                rejection: { reading in
                    reading.is_receipt ? nil : ScanRejection(title: T("scan.reject.title"), tip: T("scan.reject.tip"))
                },
                onClose: { showScan = false }
            ) { scan in
                ReceiptResultView(scan: scan) { entries in
                    for e in entries { store.add(e) }
                    core.notePositiveMoment()
                    Haptics.success()
                    scan.close()
                } onShown: {
                    if !countedCaptures.contains(scan.captureID) {
                        countedCaptures.insert(scan.captureID)
                        store.countReceipt()
                    }
                }
            }
            .environment(store)
        }
        .reviewPrompt(core: core, isBusy: showScan || cover != nil)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
        .onAppear(perform: prepare)
        .alert(T("scan.limit.title"), isPresented: $receiptLimitReached) {
            Button(T("common.done"), role: .cancel) {}
        } message: {
            Text(T("scan.limit.text", AppRecipe.premiumReceiptsPerMonth))
        }
    }

    /// Bon-Fotos, die in diesem Monat noch gehen (gratis 10, mit Abo die faire Grenze).
    private var receiptsLeft: Int {
        let limit = core.purchases.hasAccess ? AppRecipe.premiumReceiptsPerMonth : AppRecipe.freeReceiptsPerMonth
        return max(0, limit - store.receiptsThisMonth)
    }

    /// Bon-Foto nur innerhalb der Grenze: ohne Abo ehrlich die Bezahlseite, mit Abo ein Hinweis auf die Monatsgrenze.
    private func openScan() {
        guard receiptsLeft > 0 else {
            if core.purchases.hasAccess {
                receiptLimitReached = true
            } else {
                core.isPaywallPresented = true
            }
            return
        }
        showScan = true
    }

    private func showUndo(_ entry: Entry) {
        undoTask?.cancel()
        withAnimation { undo = entry }
        undoTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 5_000_000_000)
            guard !Task.isCancelled else { return }
            withAnimation { undo = nil }
        }
    }

    /// Leiste „4,80 € gebucht · Rückgängig“ (5 Sekunden) über der Menüleiste.
    private func undoBar(_ entry: Entry) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(T("undo.booked", entry.amount.money(store.currency))).mr(.noteStrong)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(verbatim: entry.category.title)
                    .mr(.note)
                    .lineLimit(1)
            }
            .foregroundStyle(MR.toastText)
            Spacer(minLength: 8)
            Button {
                store.delete(entry)
                undoTask?.cancel()
                withAnimation { undo = nil }
                Haptics.tick()
            } label: {
                Text(T("undo.action")).mr(.bodyBold).underline().foregroundStyle(MR.toastAction)
            }
            .buttonStyle(.plain)
            .frame(minHeight: 44)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .background(MR.toastFill, in: RoundedRectangle(cornerRadius: MR.radiusSmall + 2, style: .continuous))
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
        .accessibilityElement(children: .contain)
    }

    private func prepare() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab"), let t = MRTab(rawValue: start) { tab = t }
        guard defaults.bool(forKey: "seedDemo"), !Self.didSeed else { return }
        Self.didSeed = true
        DemoData.seed(into: store)
    }
}

/// Eigene Menüleiste: fünf Plätze, oben 1 pt `hair`; aktiv = `active` (Tagspur violett) statt `mute`,
/// ＋ als Fläche `plusFill` (Tagspur hell-violett mit violettem Zeichen, 52 × 40, Radius 14).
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
            .padding(.horizontal, 4)
            .padding(.top, 8)
        }
        .background(MR.bg.ignoresSafeArea(edges: .bottom))
    }

    private var showsLabels: Bool { !typeSize.isAccessibilitySize }

    private func item(_ tab: MRTab) -> some View {
        let active = selection == tab
        return Button {
            if selection != tab { Haptics.tick() }
            selection = tab
        } label: {
            VStack(spacing: 4) {
                MRIcon(glyph: tab.glyph, size: 22)
                if showsLabels {
                    Text(T(tab.titleKey))
                        .mr(.tab)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .foregroundStyle(active ? MR.active : MR.mute)
            .frame(maxWidth: .infinity, minHeight: 46, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(tab.titleKey))
        .accessibilityAddTraits(active ? [.isSelected] : [])
    }

    private var plusButton: some View {
        Button {
            Haptics.tap()
            onPlus()
        } label: {
            MRIcon(glyph: .plus, size: 22, lineWidth: 1.8)
                .foregroundStyle(MR.plusText)
                .frame(width: 52, height: 40)
                .background(MR.plusFill, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
        .accessibilityLabel(T("plus.title"))
    }
}

/// Menü hinter ＋: Bon fotografieren · Ausgabe tippen · Einnahme tippen (Blatt mit Radius 20 oben, feine Trennlinien).
struct PlusMenu: View {
    @Environment(\.dismiss) private var dismiss
    let receiptsLeft: Int
    let premium: Bool
    let choose: (MRSheet) -> Void
    let onScan: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(T("plus.title")).mr(.title).foregroundStyle(MR.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button { dismiss() } label: { MRRoundIcon(glyph: .close) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.close"))
            }
            .padding(.bottom, 8)
            row(.camera, T("plus.scan"), T(premium ? "plus.scan.subPremium" : "plus.scan.sub", receiptsLeft), action: onScan)
            MRRule()
            row(.pencil, T("plus.expense"), T("plus.expense.sub")) { choose(.expense) }
            MRRule()
            row(.plus, T("plus.income"), T("plus.income.sub")) { choose(.income) }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .mrScreen()
    }

    private func row(_ glyph: MRGlyph, _ title: String, _ sub: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                MRIcon(glyph: glyph, size: 22)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).mr(.bodyStrong)
                    Text(sub).mr(.note).foregroundStyle(MR.sub)
                }
                Spacer(minLength: 8)
                MRIcon(glyph: .chevronRight, size: 16).foregroundStyle(MR.mute)
            }
            .foregroundStyle(MR.ink)
            .padding(.vertical, 13)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
