import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich (SOLL.md P1): flache Leiste mit Beschriftung Sendungen · Abholen · [＋] · Rücksendungen · Ich, Plus in der Mitte.
/// Eigene Leiste, weil `TabShell` des Kerns einen Kamera-Knopf mit Foto-Auswertung startet; hier öffnet ＋ das Hinzufügen.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query private var shipments: [Shipment]
    @Query private var returns: [ReturnCase]
    @State private var nav = AppNav()
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @Environment(\.dynamicTypeSize) private var typeSize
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
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 70) }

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
        .sheet(isPresented: $nav.showPlus) {
            PlusSheet(
                addShipment: { nav.showPlus = false; openAddShipment() },
                addReturn: { nav.showPlus = false; openAddReturn() }
            )
            .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.height(262)])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(28)
        }
        .environment(nav)
        .reviewPrompt(core: core, isBusy: nav.showAdd)
        .onAppear(perform: start)
        .onChange(of: core.wantsImmediateScan) { _, want in if want { openAdd() } }
        // Verglichen werden die Erinnerungen selbst: Was sie ändert (Termin, Frist, Code, Name, Betrag), plant neu.
        .onChange(of: ReminderPlanner.plans(shipments: shipments, returns: returns)) { _, _ in replan() }
    }

    /// Flache Leiste mit Linie oben, Beschriftung immer sichtbar, ＋ als Wertmarke in der Mitte (Entwurf Runde 2).
    private var bar: some View {
        HStack(spacing: 0) {
            tabButton(.shipments, "tab.shipments", "shippingbox", "shippingbox.fill", badge: 0)
            tabButton(.pickup, "tab.pickup", "building.2", "building.2.fill", badge: pickupCount)
            Button { Haptics.tap(); nav.showPlus = true } label: {
                Image(systemName: "plus")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(Palette.onAccent)
                    .frame(width: 56, height: 46)
                    .background(Palette.accent, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)
            .accessibilityLabel(T("add.title"))
            .accessibilityIdentifier("addButton")
            tabButton(.returns, "tab.returns", "arrow.uturn.backward", "arrow.uturn.backward", badge: 0)
            tabButton(.me, "tab.me", "person", "person.fill", badge: 0)
        }
        .padding(.horizontal, 6)
        .padding(.top, 8)
        .frame(maxWidth: .infinity)
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Palette.frame).frame(height: 1) }
        // Feste Größe wie in Apples Leisten, auch für die Zahl am Symbol.
        .dynamicTypeSize(.large)
    }

    private func tabButton(_ tab: AppNav.Tab, _ key: String, _ symbol: String, _ filled: String, badge: Int) -> some View {
        let on = nav.tab == tab
        return Button {
            if !on { Haptics.tick() }
            nav.tab = tab
        } label: {
            VStack(spacing: 3) {
                Rectangle().fill(on ? Palette.accent : Color.clear).frame(width: 22, height: 3)
                Image(systemName: on ? filled : symbol)
                    .font(.system(size: 19, weight: .semibold))
                    .frame(height: 24)
                    .overlay(alignment: .topTrailing) {
                        if badge > 0 {
                            Text(verbatim: "\(badge)").font(.system(size: 11, weight: .bold)).foregroundStyle(Palette.onAccent)
                                .padding(.horizontal, 5).padding(.vertical, 1)
                                .background(Palette.accent, in: Capsule())
                                .offset(x: 10, y: -6)
                        }
                    }
                // Feste Größe wie in Apples Leisten; langes Drücken zeigt den Reiter groß.
                Text(T(key)).font(.system(size: 11, weight: .semibold)).lineLimit(1)
            }
            .foregroundStyle(on ? Palette.ink : Palette.muted)
            .frame(maxWidth: .infinity, minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(key))
        .accessibilityShowsLargeContentViewer { Label(T(key), systemImage: symbol) }
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    /// Direkt hinzufügen (Kamera-Schnellstart, Retouren-Bereich): ohne Aktionsblatt.
    private func openAdd() {
        core.wantsImmediateScan = false
        if nav.tab == .returns { openAddReturn() } else { openAddShipment() }
    }

    private func openAddShipment() {
        guard Ledger.canAdd(openCount: openCount, hasAccess: core.purchases.hasAccess) else {
            Kasse.shared.offen = true
            return
        }
        nav.addReturn = false
        presentAdd()
    }

    private func openAddReturn() {
        guard Ledger.canAddReturn(openCount: returns.filter { $0.phase != .done }.count,
                                  hasAccess: core.purchases.hasAccess) else {
            Kasse.shared.offen = true
            return
        }
        nav.addReturn = true
        presentAdd()
    }

    /// Das Aktionsblatt schließt erst; danach öffnet sich das Hinzufügen (zwei Blätter gleichzeitig gehen nicht).
    private func presentAdd() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { nav.showAdd = true }
    }

    private func start() {
        let defaults = UserDefaults.standard
        if let raw = defaults.string(forKey: "startTab"), let tab = AppNav.Tab(rawValue: raw) { nav.tab = tab }
        if defaults.bool(forKey: "seedDemo"), !Self.didSeed {
            Self.didSeed = true
            DemoData.seed(into: context)
        }
        if core.wantsImmediateScan { openAdd() }
        // Nur für Bildschirmfotos (`-shotAdd YES`): Hinzufügen sofort öffnen.
        if defaults.bool(forKey: "shotAdd") { openAddShipment() }
        if defaults.bool(forKey: "shotReturn") { openAddReturn() }
        if defaults.bool(forKey: "shotPlus") { nav.showPlus = true }
        // „Alle Daten löschen“ im Betrieb: Das Foto danach muss leere Listen zeigen.
        if defaults.bool(forKey: "shotWipe") {
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 700_000_000)
                Ledger.deleteAll(in: context)
            }
        }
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

        let dress = ReturnCase(title: T("demo.dress"), shop: "Modehaus", amount: 49.95, returnBy: day(9), createdAt: day(-5))
        let boots = ReturnCase(title: T("demo.boots"), shop: "Schuhladen", amount: 34.95, returnBy: day(20), createdAt: day(-8))
        boots.sentAt = day(-4)
        boots.refundBy = Ledger.defaultRefundBy(sentAt: day(-4))
        let shirt = ReturnCase(title: T("demo.shirt"), shop: "Modehaus", amount: 19.99, returnBy: day(-10), createdAt: day(-20))
        shirt.sentAt = day(-15)
        shirt.refundedAt = day(-3)
        [dress, boots, shirt].forEach { context.insert($0) }
        try? context.save()
    }
}

/// Aktionsblatt nach ＋: zwei klare Wege mit feinen Symbolen, hell und rund (DESIGN_STANDARD.md).
struct PlusSheet: View {
    let addShipment: () -> Void
    let addReturn: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
            Text(T("plus.title")).font(Typo.head(20)).foregroundStyle(Palette.ink)
                .padding(.bottom, 4)
            row("barcode.viewfinder", T("plus.shipment"), T("plus.shipment.sub"), addShipment)
                .accessibilityIdentifier("plusShipment")
            row("arrow.uturn.backward", T("plus.return"), T("plus.return.sub"), addReturn)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Palette.paper)
    }

    private func row(_ symbol: String, _ title: String, _ sub: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: symbol).font(.system(size: 20, weight: .regular)).foregroundStyle(Palette.accent)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                    Text(sub).font(Typo.text(15)).foregroundStyle(Palette.muted)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
            }
            .padding(14)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
