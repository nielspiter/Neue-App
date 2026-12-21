import SwiftUI
import SwiftData
import PhotoCore

/// Was über das Plus (oder den langen Druck auf die Karte) eingetragen wird.
enum EntryKind: String, Identifiable, CaseIterable {
    case harvest, sighting, facility, revier
    var id: String { rawValue }
    var title: String { T("entry.\(rawValue)") }
    var detail: String { T("entry.\(rawValue).d") }
    var symbol: String {
        switch self {
        case .harvest: return "scope"
        case .sighting: return "eye"
        case .facility: return "chair.lounge"
        case .revier: return "pencil.and.outline"
        }
    }
}

/// Offenes Formular mit Startwerten.
struct EntryRequest: Identifiable {
    let id = UUID()
    var kind: EntryKind
    var coord: Coord?
    var facilityID: UUID?
}

/// Menü wie beim Leitbild: Karte · Strecke · [+] · Ansitz · Ich (Kern-Leiste `.dock`).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(LocationProvider.self) private var location
    @Environment(WindStore.self) private var wind
    @Environment(SitPlan.self) private var plan
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @AppStorage(Ground.storageKey) private var revierRaw = ""
    @State private var now = AppClock.now
    @State private var tab = ScreenshotSupport.startTab
    @State private var showMenu = false
    @State private var pendingKind: EntryKind?
    @State private var request: EntryRequest?
    @State private var drawRequest = 0

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "map", title: T("tab.map"), systemImage: "map") {
                    MapScreen(drawRequest: drawRequest, onEntry: openEntry, onSit: { tab = "sit" })
                },
                ShellTab(id: "log", title: T("tab.log"), systemImage: "list.bullet") { LogView() },
                ShellTab(id: "sit", title: T("tab.sit"), systemImage: "binoculars") { SitView() },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person") { ProfileScreen() }
            ],
            selection: $tab,
            scanLabel: T("entry.title"),
            onScan: { showMenu = true }
        )
        .sheet(isPresented: $showMenu, onDismiss: {
            if let kind = pendingKind {
                pendingKind = nil
                openEntry(kind, nil, nil)
            }
        }) {
            EntryMenu { kind in
                pendingKind = kind
                showMenu = false
            }
            .presentationDetents([.height(400), .large])
            // Blindtest Runde 2, Nr. 2: heller, leicht unscharfer Grund statt grauer Fläche.
            .presentationBackground(.regularMaterial)
        }
        .sheet(item: $request) { req in
            EntryForm(request: req)
        }
        .onAppear {
            DemoData.seedIfNeeded(context)
            location.request()
            switch ScreenshotSupport.open {
            case "menu": showMenu = true
            case "harvest": openEntry(.harvest, nil, nil)
            case "sighting": openEntry(.sighting, nil, nil)
            case "facility": openEntry(.facility, nil, nil)
            case "draw": openEntry(.revier, nil, nil)
            default: break
            }
        }
        // Uhr, Verfall des Windes und Nachladen: jede halbe Minute und sofort bei der Rückkehr in die App.
        .task {
            while !Task.isCancelled {
                await tick()
                try? await Task.sleep(for: .seconds(30))
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await tick() } }
        }
        .onChange(of: revierRaw) { _, _ in Task { await tick() } }
        .onChange(of: reviere.count + facilities.count) { _, _ in Task { await tick() } }
        .environment(\.now, now)
    }

    private func tick() async {
        let t = AppClock.now
        if !Calendar.current.isDate(t, equalTo: now, toGranularity: .minute) { now = t }
        plan.expire()
        wind.expire()
        if let place = Ground.place(Ground.current(reviere, revierRaw), facilities) { await wind.refresh(at: place) }
    }

    /// Öffnet ein Formular oder das Zeichnen. Gratis: ein Revier und `AppRecipe.freeFacilities` Einrichtungen.
    private func openEntry(_ kind: EntryKind, _ coord: Coord?, _ facilityID: UUID?) {
        let premium = core.purchases.hasAccess
        switch kind {
        case .revier:
            if !premium, reviere.count >= AppRecipe.freeReviere {
                core.isPaywallPresented = true
                return
            }
            tab = "map"
            drawRequest += 1
        case .facility:
            if !premium, facilities.count >= AppRecipe.freeFacilities {
                core.isPaywallPresented = true
                return
            }
            request = EntryRequest(kind: kind, coord: coord, facilityID: nil)
        case .harvest, .sighting:
            request = EntryRequest(kind: kind, coord: coord, facilityID: facilityID)
        }
    }
}

/// Auswahl hinter dem Plus (Blindtest-Runde 2, `entwuerfe/v4/blindtest.md`): ruhiges Raster aus vier Kacheln mit eigenen Linien-Symbolen,
/// Abschuss oben über die ganze Breite zuerst (gelbe Fläche, schwarze Schrift), darunter Sichtung, Einrichtung und Revier zeichnen.
struct EntryMenu: View {
    let onPick: (EntryKind) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(T("entry.title")).font(JKFont.heading(22))
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.body.weight(.semibold)).foregroundStyle(.secondary)
                        .frame(width: 32, height: 32).background(Color(uiColor: .tertiarySystemFill), in: Circle())
                }
                .accessibilityLabel(T("common.close"))
            }
            // Runde 5, Nr. 2: vier gleichwertige Zeilen statt großer Kachel + Raster; Abschuss zuerst und als einziger mit Akzent-Kreis.
            VStack(spacing: 0) {
                ForEach([EntryKind.harvest, .sighting, .facility, .revier]) { kind in
                    Button { onPick(kind) } label: {
                        HStack(spacing: 14) {
                            Image(systemName: kind.symbol).font(.body.weight(.semibold))
                                .foregroundStyle(kind == .harvest ? AppRecipe.onSignal : AppRecipe.ink)
                                .frame(width: 40, height: 40)
                                .background(kind == .harvest ? AnyShapeStyle(AppRecipe.signal) : AnyShapeStyle(Color(uiColor: .tertiarySystemFill)), in: Circle())
                            VStack(alignment: .leading, spacing: 2) {
                                Text(kind.title).jkRole(.bodyStrong).foregroundStyle(.primary)
                                Text(kind.detail).jkRole(.note).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.85)
                            }
                            Spacer(minLength: 0)
                            Image(systemName: "chevron.right").foregroundStyle(.tertiary).accessibilityHidden(true)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 12)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    if kind != .revier { Divider().padding(.leading, 70) }
                }
            }
            .jkCard()
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(Color.clear)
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
