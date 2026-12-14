import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich (SOLL.md P1): schwebende Leiste Sendungen · Abholen · [＋] · Rücksendungen · Ich, Plus in der Mitte.
/// Eigene Leiste, weil `TabShell` des Kerns einen Kamera-Knopf mit Foto-Auswertung startet; hier öffnet ＋ das Hinzufügen.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query private var shipments: [Shipment]
    @Query private var returns: [ReturnCase]
    @State private var nav = AppNav()
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @MainActor private static var didSeed = false

    private var openCount: Int { shipments.filter(\.isOpen).count }
    private var pickupCount: Int { shipments.filter(\.needsPickup).count }

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch nav.tab {
                case .shipments: ShipmentsView()
                case .pickup: PickupView()
                case .returns: ReturnsView()
                case .me: ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 76) }

            bar
        }
        .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        .sheet(isPresented: $nav.showAdd) {
            if nav.addReturn {
                ReturnEditor(existing: nil)
            } else {
                AddShipmentView()
            }
        }
        .environment(nav)
        .reviewPrompt(core: core, isBusy: nav.showAdd)
        .onAppear(perform: start)
        .onChange(of: core.wantsImmediateScan) { _, want in if want { openAdd() } }
        .onChange(of: shipments.map(\.statusRaw) + shipments.map { $0.pickupDeadline?.description ?? "" }) { _, _ in replan() }
        .onChange(of: returns.map { "\($0.phase.rawValue)\($0.returnBy?.description ?? "")\($0.refundBy?.description ?? "")" }) { _, _ in replan() }
    }

    /// Schwebende Pille mit vier Zielen, ＋ in der Mitte erhöht.
    private var bar: some View {
        HStack(spacing: 0) {
            tabButton(.shipments, "tab.shipments", "shippingbox", "shippingbox.fill", badge: 0)
            tabButton(.pickup, "tab.pickup", "building.2", "building.2.fill", badge: pickupCount)
            Button(action: openAdd) {
                Image(systemName: "plus")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(Palette.onAccent)
                    .frame(width: 58, height: 58)
                    .background(LinearGradient(colors: [Palette.accent, Palette.accent2], startPoint: .topLeading,
                                               endPoint: .bottomTrailing),
                                in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: Palette.accent.opacity(0.35), radius: 8, y: 4)
            }
            .buttonStyle(.plain)
            .offset(y: -10)
            .frame(maxWidth: .infinity)
            .accessibilityLabel(T("add.title"))
            .accessibilityIdentifier("addButton")
            tabButton(.returns, "tab.returns", "arrow.uturn.backward.circle", "arrow.uturn.backward.circle.fill", badge: 0)
            tabButton(.me, "tab.me", "person", "person.fill", badge: 0)
        }
        .padding(.horizontal, 8)
        .frame(height: 64)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Palette.line, lineWidth: 1))
        .padding(.horizontal, 14)
        .padding(.bottom, 6)
    }

    private func tabButton(_ tab: AppNav.Tab, _ key: String, _ symbol: String, _ filled: String, badge: Int) -> some View {
        let on = nav.tab == tab
        return Button {
            if !on { Haptics.tick() }
            nav.tab = tab
        } label: {
            VStack(spacing: 3) {
                Image(systemName: on ? filled : symbol)
                    .font(.system(size: 19, weight: .semibold))
                    .frame(height: 24)
                    .overlay(alignment: .topTrailing) {
                        if badge > 0 {
                            Text("\(badge)").font(.caption2.bold()).foregroundStyle(.white)
                                .padding(.horizontal, 5).padding(.vertical, 1)
                                .background(Palette.signal, in: Capsule())
                                .offset(x: 10, y: -6)
                        }
                    }
                Text(T(key)).font(.caption2.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.7)
            }
            .foregroundStyle(on ? Palette.accent : Palette.muted)
            .frame(maxWidth: .infinity, minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(key))
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func openAdd() {
        core.wantsImmediateScan = false
        if nav.tab == .returns {
            guard Ledger.canAddReturn(openCount: returns.filter { $0.phase != .done }.count,
                                      hasAccess: core.purchases.hasAccess) else {
                core.isPaywallPresented = true
                return
            }
            nav.addReturn = true
            nav.showAdd = true
            return
        }
        guard Ledger.canAdd(openCount: openCount, hasAccess: core.purchases.hasAccess) else {
            core.isPaywallPresented = true
            return
        }
        nav.addReturn = false
        nav.showAdd = true
    }

    private func start() {
        let defaults = UserDefaults.standard
        if let raw = defaults.string(forKey: "startTab"), let tab = AppNav.Tab(rawValue: raw) { nav.tab = tab }
        if defaults.bool(forKey: "seedDemo"), !Self.didSeed {
            Self.didSeed = true
            DemoData.seed(into: context)
        }
        if core.wantsImmediateScan { openAdd() }
        replan()
    }

    private func replan() {
        let s = shipments, r = returns
        Task { await ReminderPlanner.refresh(shipments: s, returns: r) }
    }
}

/// Beispieldaten für Bildschirmfotos in der CI (`-seedDemo YES`).
enum DemoData {
    @MainActor
    static func seed(into context: ModelContext) {
        let existing = (try? context.fetch(FetchDescriptor<Shipment>())) ?? []
        guard existing.isEmpty else { return }
        let cal = Calendar.current
        let now = Date()
        func day(_ n: Int) -> Date { cal.date(byAdding: .day, value: n, to: now) ?? now }

        let shoes = Shipment(number: "00340434161234567890", carrierID: "dhl", title: T("demo.shoes"), createdAt: day(-3))
        shoes.record(.inTransit, at: day(-2))
        shoes.record(.outForDelivery, at: day(0))
        shoes.expectedDate = day(0)

        let book = Shipment(number: "H1001234567890123456", carrierID: "hermes", title: T("demo.book"), createdAt: day(-2))
        book.record(.inTransit, at: day(-1))
        book.expectedDate = day(2)

        let cable = Shipment(number: "1Z999AA10123456784", carrierID: "ups", title: T("demo.cable"), createdAt: day(-1))
        cable.expectedDate = day(3)

        let jacket = Shipment(number: "01234567890123", carrierID: "dpd", title: T("demo.jacket"), createdAt: day(-4))
        jacket.record(.inTransit, at: day(-3))
        jacket.record(.pickupReady, at: day(-1))
        jacket.pickupCode = "482 913"
        jacket.pickupPlace = .packstation
        jacket.pickupAddress = "Packstation 127, Lindenstraße 4"
        jacket.pickupDeadline = day(6)

        let lamp = Shipment(number: "TBA123456789012", carrierID: "amazon", title: T("demo.lamp"), createdAt: day(-6))
        lamp.record(.delivered, at: day(-1))

        [shoes, book, cable, jacket, lamp].forEach { context.insert($0) }

        let dress = ReturnCase(title: T("demo.dress"), shop: "Zalando", amount: 49.95, returnBy: day(9), createdAt: day(-5))
        let boots = ReturnCase(title: T("demo.boots"), shop: "About You", amount: 34.95, returnBy: day(20), createdAt: day(-8))
        boots.sentAt = day(-4)
        boots.refundBy = Ledger.defaultRefundBy(sentAt: day(-4))
        let shirt = ReturnCase(title: T("demo.shirt"), shop: "H&M", amount: 19.99, createdAt: day(-20))
        shirt.sentAt = day(-15)
        shirt.refundedAt = day(-3)
        [dress, boots, shirt].forEach { context.insert($0) }
        try? context.save()
    }
}
