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

/// Wohin ein Eintrag käme, solange das Plus offen ist: der Sitz des laufenden Ansitzes, sonst die Kartenmitte oder der eigene Standort.
struct EntrySpot {
    let coord: Coord
    /// Nur beim laufenden Ansitz.
    let seat: Facility?
    let name: String?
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
    @Environment(\.scenePhase) private var scenePhase
    @Query private var reviere: [Revier]
    @Query private var facilities: [Facility]
    @State private var showMenu = false
    @State private var pendingKind: EntryKind?
    @State private var request: EntryRequest?
    @State private var drawRequest = 0
    @State private var focus = MapFocus()
    @AppStorage("map.kind") private var mapKind = MapKind.standard.rawValue

    var body: some View {
        TabView(selection: $focus.tab) {
            MapScreen(drawRequest: drawRequest, onEntry: openEntry).toolbar(.hidden, for: .tabBar).tag("map")
            LogView { openEntry($0, nil, nil) }.toolbar(.hidden, for: .tabBar).tag("log")
            SitView { openEntry($0, nil, nil) }.toolbar(.hidden, for: .tabBar).tag("sit")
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
            EntryMenu(spot: menuSpot, revierLocked: revierLocked, facilityLocked: facilityLocked) { kind in
                pendingKind = kind
                showMenu = false
            }
            .presentationDetents(typeSize >= .xxLarge ? [.large] : [.height(menuSpot?.name == nil ? 372 : 396), .large])
            .presentationCornerRadius(30)
            .presentationBackground(AppRecipe.page)
        }
        .fullScreenCover(item: $request) { req in
            EntryForm(request: req)
        }
        .notSavedAlert($focus.notSaved)
        .environment(focus)
        .task {
            while !Task.isCancelled {
                focus.clock.tick()
                try? await Task.sleep(for: .seconds(30))
            }
        }
        // Schon beim Auftauchen aus dem Hintergrund, bevor die App aktiv ist.
        .onChange(of: scenePhase) { _, phase in if phase != .background { focus.clock.tick() } }
        .preference(key: DarkPage.self, value: focus.tab == "map" && MapKind(rawValue: mapKind).map { $0 != .standard } ?? false)
        .onAppear {
            DemoData.seedIfNeeded(context)
            // Hier wird noch nicht gefragt: iOS fragt erst, wenn man etwas einträgt, zeichnet oder „Mein Standort“ antippt.
            location.resume()
            switch ScreenshotSupport.open {
            case "menu": showMenu = true
            // Foto zeigt den häufigsten Weg: Abschuss vom Sitz aus (Sitzname statt Koordinaten).
            case "harvest", "harvestFilled", "harvestDrop":
                // Kurz warten, bis die Beispieldaten geladen sind (sonst fehlt der Sitz und das Blatt öffnet zu früh).
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    if let f = facilities.first(where: { $0.name == DemoData.bestSeat }) { openEntry(.harvest, f.coord, f.id) } else { openEntry(.harvest, nil, nil) }
                }
            case "sighting": openEntry(.sighting, nil, nil)
            case "facility", "facilityFilled": openEntry(.facility, DemoData.center, nil)
            case "draw", "drawDrop", "drawFile": openEntry(.revier, nil, nil)
            default: break
            }
        }
    }

    private var revierLocked: Bool { !core.purchases.hasAccess && reviere.filter { $0.sharedAt == nil }.count >= AppRecipe.freeReviere }
    private var facilityLocked: Bool { !core.purchases.hasAccess && facilities.filter { $0.sharedAt == nil }.count >= AppRecipe.freeFacilities }

    /// Sitz des laufenden Ansitzes; nicht nach einem vergessenen und nicht, wenn der Sitz gelöscht ist.
    private var runningSeat: UUID? {
        guard let id = sittings.running?.seatID, !sittings.isForgotten(now: ScreenshotSupport.now) else { return nil }
        return facilities.contains { $0.id == id } ? id : nil
    }

    /// Ort für [+]: auf der Karte die Kartenmitte (dort schaut man hin), sonst der eigene Standort.
    private var here: Coord? { (focus.tab == "map" ? focus.center : nil) ?? location.last }

    /// Dieselbe Regel wie `openEntry` und `startCoord`, damit das Bild im Plus hält, was das Formular übernimmt.
    private var menuSpot: EntrySpot? {
        if let seat = facilities.first(where: { $0.id == runningSeat }) { return EntrySpot(coord: seat.coord, seat: seat, name: seat.name) }
        guard let c = startCoord(here, location: location, reviere: reviere) else { return nil }
        return EntrySpot(coord: c, seat: nil, name: reviere.first { Geo.contains($0.boundary, c) }?.name)
    }

    /// Öffnet ein Formular oder das Zeichnen. Gratis: ein Revier und `AppRecipe.freeFacilities` Einrichtungen.
    private func openEntry(_ kind: EntryKind, _ coord: Coord?, _ facilityID: UUID?) {
        switch kind {
        case .revier:
            if revierLocked { focus.showsPremium = true; return }
            location.request()
            focus.tab = "map"
            drawRequest += 1
        case .facility:
            if facilityLocked { focus.showsPremium = true; return }
            if coord == nil, here == nil { location.request() }
            request = EntryRequest(kind: kind, coord: coord ?? here, facilityID: nil)
        case .harvest, .sighting:
            // Läuft ein Ansitz, übernimmt das Plus seinen Sitz. Ein langer Druck auf die Karte nennt dagegen selbst den Ort.
            let seat = facilityID ?? (coord == nil ? runningSeat : nil)
            if coord == nil, seat == nil, here == nil { location.request() }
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

/// Auswahl hinter dem Plus: oben die Stelle, an die der Eintrag kommt, darunter groß Abschuss und Sichtung (auch mit Handschuhen zu treffen),
/// dann Einrichtung und Revier als ruhige Zeilen.
struct EntryMenu: View {
    let spot: EntrySpot?
    let revierLocked: Bool
    let facilityLocked: Bool
    let onPick: (EntryKind) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                head.padding(.horizontal, 20).padding(.top, 18).padding(.bottom, 12)
                choices
            }
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var head: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("entry.title")).jk(30, .semibold).foregroundStyle(AppRecipe.ink).accessibilityAddTraits(.isHeader)
                // Die Stelle, an die der Eintrag kommt.
                if let name = spot?.name { Text(name).jk(17).foregroundStyle(AppRecipe.muted).lineLimit(big ? 2 : 1) }
            }
            Spacer()
            Button { dismiss() } label: { RoundIcon(symbol: "xmark") }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
        }
    }

    private var choices: some View {
        let layout = big ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        return VStack(alignment: .leading, spacing: 0) {
            layout {
                tile(.harvest)
                tile(.sighting)
            }
            .padding(.bottom, 10)
            row(.facility, locked: facilityLocked)
            JKLine().padding(.leading, 44)
            row(.revier, locked: revierLocked)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
    }

    private func tile(_ kind: EntryKind) -> some View {
        Button { Haptics.tap(); onPick(kind) } label: {
            VStack(spacing: 10) {
                Group {
                    if kind == .harvest { TrackIcon(species: .reh, size: 40) } else { Image(systemName: "eye").font(.system(size: 30, weight: .medium)) }
                }
                .frame(height: 40)
                .accessibilityHidden(true)
                Text(kind.title).jk(17, .semibold).lineLimit(1).minimumScaleFactor(0.7)
            }
            .foregroundStyle(AppRecipe.ink)
            .padding(.horizontal, 8)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 112)
            .background(AppRecipe.soft, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(kind.title)
        .accessibilityHint(kind.detail)
    }

    private func row(_ kind: EntryKind, locked: Bool) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        return Button { onPick(kind) } label: {
            HStack(spacing: 16) {
                icon(kind).foregroundStyle(AppRecipe.ink).frame(width: 28)
                layout {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(kind == .revier && locked ? T("entry.revier.more") : kind.title).jk(17).foregroundStyle(AppRecipe.ink)
                        // Nur wo es etwas erklärt: was gratis ist und was eine Einrichtung ist.
                        if let detail = detail(kind, locked) { Text(detail).jk(15).foregroundStyle(AppRecipe.muted) }
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    if locked {
                        if !big { Spacer(minLength: 0) }
                        PremiumTag()
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 8)
            .frame(minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func detail(_ kind: EntryKind, _ locked: Bool) -> String? {
        if locked { return T(kind == .revier ? "entry.revier.free" : "entry.facility.free") }
        return kind == .facility ? kind.detail : nil
    }

    @ViewBuilder private func icon(_ kind: EntryKind) -> some View {
        if kind == .revier {
            GroundGlyph().stroke(style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round)).frame(width: 27, height: 27)
        } else {
            SeatIcon(size: 26)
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
