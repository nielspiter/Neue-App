import SwiftUI
import SwiftData
import PhotoCore

/// Was über das Plus (oder den langen Druck auf die Karte) eingetragen wird.
enum EntryKind: String, Identifiable, CaseIterable {
    case harvest, sighting, facility, revier
    var id: String { rawValue }
    var title: String { T("entry.\(rawValue)") }
    var detail: String { T("entry.\(rawValue).d") }
}

/// Offenes Formular mit Startwerten.
struct EntryRequest: Identifiable {
    let id = UUID()
    var kind: EntryKind
    var coord: Coord?
    var facilityID: UUID?
}

/// Karte · Strecke · [+] · Ansitz · Ich, unten die feste Leiste.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(LocationProvider.self) private var location
    @Environment(SittingLog.self) private var sittings
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var reviere: [Revier]
    @Query private var facilities: [Facility]
    @State private var showMenu = false
    @State private var pendingKind: EntryKind?
    @State private var request: EntryRequest?
    @State private var drawRequest = 0
    @State private var focus = MapFocus()

    var body: some View {
        TabView(selection: $focus.tab) {
            MapScreen(drawRequest: drawRequest, onEntry: openEntry).toolbar(.hidden, for: .tabBar).tag("map")
            LogView { openEntry($0, nil, nil) }.toolbar(.hidden, for: .tabBar).tag("log")
            SitView().toolbar(.hidden, for: .tabBar).tag("sit")
            ProfileScreen().toolbar(.hidden, for: .tabBar).tag("me")
        }
        .overlay(alignment: .bottom) {
            if !focus.hidesBar {
                TabStrip(tab: $focus.tab, showsLine: focus.tab != "map") { showMenu = true }
            }
        }
        // Die Leiste bleibt unten stehen, wenn die Tastatur kommt.
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .fullScreenCover(isPresented: $focus.showsPremium) {
            PremiumView { focus.showsPremium = false }.environment(core)
        }
        .sheet(isPresented: $showMenu, onDismiss: {
            if let kind = pendingKind {
                pendingKind = nil
                openEntry(kind, nil, nil)
            }
        }) {
            EntryMenu(revierLocked: revierLocked, facilityLocked: facilityLocked) { kind in
                pendingKind = kind
                showMenu = false
            }
            .presentationDetents(typeSize >= .xxLarge ? [.large] : [.height(438), .large])
            .presentationCornerRadius(30)
            .presentationBackground(AppRecipe.page)
        }
        .fullScreenCover(item: $request) { req in
            EntryForm(request: req)
        }
        .environment(focus)
        .onAppear {
            DemoData.seedIfNeeded(context)
            location.request()
            switch ScreenshotSupport.open {
            case "menu": showMenu = true
            // Foto zeigt den häufigsten Weg: Abschuss vom Sitz aus (Sitzname statt Koordinaten).
            case "harvest", "harvestFilled":
                // Kurz warten, bis die Beispieldaten geladen sind (sonst fehlt der Sitz und das Blatt öffnet zu früh).
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    if let f = facilities.first(where: { $0.name == DemoData.bestSeat }) { openEntry(.harvest, f.coord, f.id) } else { openEntry(.harvest, nil, nil) }
                }
            case "sighting": openEntry(.sighting, nil, nil)
            case "facility", "facilityFilled": openEntry(.facility, DemoData.center, nil)
            case "draw": openEntry(.revier, nil, nil)
            default: break
            }
        }
    }

    private var revierLocked: Bool { !core.purchases.hasAccess && reviere.count >= AppRecipe.freeReviere }
    private var facilityLocked: Bool { !core.purchases.hasAccess && facilities.count >= AppRecipe.freeFacilities }

    /// Sitz des laufenden Ansitzes; nicht nach einem vergessenen und nicht, wenn der Sitz gelöscht ist.
    private var runningSeat: UUID? {
        guard let id = sittings.running?.seatID, !sittings.isForgotten(now: ScreenshotSupport.now) else { return nil }
        return facilities.contains { $0.id == id } ? id : nil
    }

    /// Ort für [+]: auf der Karte die Kartenmitte (dort schaut man hin), sonst der eigene Standort.
    private var here: Coord? { (focus.tab == "map" ? focus.center : nil) ?? location.last }

    /// Öffnet ein Formular oder das Zeichnen. Gratis: ein Revier und `AppRecipe.freeFacilities` Einrichtungen.
    private func openEntry(_ kind: EntryKind, _ coord: Coord?, _ facilityID: UUID?) {
        switch kind {
        case .revier:
            if revierLocked { focus.showsPremium = true; return }
            focus.tab = "map"
            drawRequest += 1
        case .facility:
            if facilityLocked { focus.showsPremium = true; return }
            request = EntryRequest(kind: kind, coord: coord ?? here, facilityID: nil)
        case .harvest, .sighting:
            // Läuft ein Ansitz, übernimmt das Plus seinen Sitz. Ein langer Druck auf die Karte nennt dagegen selbst den Ort.
            let seat = facilityID ?? (coord == nil ? runningSeat : nil)
            request = EntryRequest(kind: kind, coord: coord ?? (seat == nil ? here : nil), facilityID: seat)
        }
    }
}

/// Feste Leiste: fünf gleiche Spalten auf dem Grund der Seite, das Plus in der Farbe des Hauptknopfs. Wächst nicht mit der Schrift;
/// langes Drücken zeigt jedes Feld groß.
struct TabStrip: View {
    @Binding var tab: String
    /// Auf rollenden Seiten eine feine Oberkante; auf der Karte setzt die Leiste das Blatt fort.
    let showsLine: Bool
    let onPlus: () -> Void

    /// Höhe ab dem unteren Bildschirmrand.
    static let height: CGFloat = 84
    /// Platz, den rollende Seiten unten freihalten.
    static let reserve: CGFloat = 76

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            bar
        }
        .ignoresSafeArea(edges: .bottom)
    }

    private var bar: some View {
        HStack(spacing: 0) {
            item("map", "tab.map") { Image(systemName: "map") }
            item("log", "tab.log") { Image(systemName: "list.bullet") }
            Button { Haptics.tap(); onPlus() } label: {
                Image(systemName: "plus").font(.system(size: 21, weight: .medium)).foregroundStyle(AppRecipe.onAction)
                    .frame(width: 48, height: 48)
                    .background(AppRecipe.action, in: Circle())
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("entry.title"))
            .accessibilityShowsLargeContentViewer { Label(T("entry.title"), systemImage: "plus") }
            item("sit", "tab.sit") { SeatIcon(size: 24, line: tab == "sit" ? 2.2 : 1.8) }
            item("me", "tab.me") { Image(systemName: "person") }
        }
        .padding(.horizontal, 8)
        .frame(height: 56)
        .frame(height: Self.height, alignment: .top)
        .frame(maxWidth: .infinity)
        .background(AppRecipe.page)
        .overlay(alignment: .top) { if showsLine { JKLine() } }
        .accessibilityElement(children: .contain)
    }

    private func item(_ id: String, _ key: String, @ViewBuilder icon: () -> some View) -> some View {
        let isOn = tab == id
        return Button { Haptics.tick(); tab = id } label: {
            VStack(spacing: 3) {
                icon().font(.system(size: 20, weight: isOn ? .semibold : .regular)).frame(height: 25)
                Text(T(key)).font(.system(size: 11, weight: isOn ? .semibold : .regular)).lineLimit(1).minimumScaleFactor(0.8)
            }
            .foregroundStyle(isOn ? AppRecipe.ink : AppRecipe.muted)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T(key))
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { tab = id }
        .accessibilityShowsLargeContentViewer { Text(T(key)) }
    }
}

/// Auswahl hinter dem Plus: vier hohe Zeilen (76, auch mit Handschuhen zu treffen), Abschuss zuerst.
struct EntryMenu: View {
    let revierLocked: Bool
    let facilityLocked: Bool
    let onPick: (EntryKind) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(T("entry.title")).jk(30, .semibold).foregroundStyle(AppRecipe.ink).accessibilityAddTraits(.isHeader)
                    Spacer()
                    Button { dismiss() } label: { RoundIcon(symbol: "xmark") }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("common.close"))
                }
                .padding(.bottom, 8)
                ForEach(EntryKind.allCases) { kind in
                    row(kind)
                    if kind != .revier { JKLine().padding(.leading, 46) }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private func row(_ kind: EntryKind) -> some View {
        let locked = kind == .revier ? revierLocked : kind == .facility && facilityLocked
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        return Button { onPick(kind) } label: {
            HStack(spacing: 18) {
                icon(kind).foregroundStyle(AppRecipe.ink).frame(width: 28)
                layout {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(kind == .revier && locked ? T("entry.revier.more") : kind.title).jk(17, .semibold).foregroundStyle(AppRecipe.ink)
                        Text(detail(kind, locked)).jk(15).foregroundStyle(AppRecipe.muted)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    if locked {
                        if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                        PremiumTag()
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 10)
            .frame(minHeight: 76)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func detail(_ kind: EntryKind, _ locked: Bool) -> String {
        guard locked else { return kind.detail }
        return T(kind == .revier ? "entry.revier.free" : "entry.facility.free")
    }

    @ViewBuilder private func icon(_ kind: EntryKind) -> some View {
        switch kind {
        case .harvest: Image(systemName: "scope").font(.system(size: 23))
        case .sighting: Image(systemName: "eye").font(.system(size: 21))
        case .facility: SeatIcon(size: 26)
        case .revier: GroundGlyph().stroke(style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round)).frame(width: 27, height: 27)
        }
    }
}

/// Öffnet das passende Formular.
struct EntryForm: View {
    let request: EntryRequest

    var body: some View {
        switch request.kind {
        case .harvest: HarvestForm(start: request.coord, facilityID: request.facilityID)
        case .sighting: SightingForm(start: request.coord, facilityID: request.facilityID)
        case .facility: FacilityForm(facility: nil, start: request.coord)
        case .revier: EmptyView()
        }
    }
}
