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
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var reviere: [Revier]
    @Query private var facilities: [Facility]
    @State private var tab = ScreenshotSupport.startTab
    @State private var showMenu = false
    @State private var pendingKind: EntryKind?
    @State private var request: EntryRequest?
    @State private var drawRequest = 0
    @State private var focus = MapFocus()

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "map", title: T("tab.map"), systemImage: "map") {
                    MapScreen(drawRequest: drawRequest, onEntry: openEntry)
                },
                ShellTab(id: "log", title: T("tab.log"), systemImage: "list.bullet") { LogView() },
                ShellTab(id: "sit", title: T("tab.sit"), systemImage: "binoculars") { SitView() },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person") { ProfileScreen() }
            ],
            selection: $tab,
            scanLabel: T("entry.title"),
            onScan: { showMenu = true }
        )
        .environment(focus)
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
            .presentationDetents(typeSize >= .xxLarge ? [.large] : [.height(420), .large])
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
            // Foto zeigt den häufigsten Weg: Abschuss vom Sitz aus (Sitzname statt Koordinaten).
            case "harvest", "harvestFilled":
                // Kurz warten, bis die Beispieldaten geladen sind (sonst fehlt der Sitz und das Blatt öffnet zu früh).
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    if let f = facilities.first(where: { $0.name == "Bachsitz" }) { openEntry(.harvest, f.coord, f.id) } else { openEntry(.harvest, nil, nil) }
                }
            case "sighting": openEntry(.sighting, nil, nil)
            case "facility": openEntry(.facility, nil, nil)
            case "draw": openEntry(.revier, nil, nil)
            default: break
            }
        }
    }

    /// Ort für [+]: auf der Karte die Kartenmitte (dort schaut man hin), sonst der eigene Standort (P2).
    private var here: Coord? { (tab == "map" ? focus.center : nil) ?? location.last }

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
            request = EntryRequest(kind: kind, coord: coord ?? here, facilityID: nil)
        case .harvest, .sighting:
            request = EntryRequest(kind: kind, coord: coord ?? (facilityID == nil ? here : nil), facilityID: facilityID)
        }
    }
}

/// Auswahl hinter dem Plus (Blindtest-Runde 2, `entwuerfe/v4/blindtest.md`): ruhiges Raster aus vier Kacheln mit eigenen Linien-Symbolen,
/// Abschuss oben über die ganze Breite zuerst (gelbe Fläche, schwarze Schrift), darunter Sichtung, Einrichtung und Revier zeichnen.
struct EntryMenu: View {
    let onPick: (EntryKind) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(T("entry.title")).font(JKFont.heading(22))
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.system(size: 17, weight: .semibold)).foregroundStyle(Color.readableSecondary)
                        .frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .accessibilityLabel(T("common.close"))
            }
            // Runde 5, Nr. 2: vier gleichwertige Zeilen statt großer Kachel + Raster; Abschuss zuerst und als einziger mit Akzent-Kreis.
            VStack(spacing: 0) {
                ForEach([EntryKind.harvest, .sighting, .facility, .revier]) { kind in
                    Button { onPick(kind) } label: {
                        HStack(spacing: 14) {
                            // Designprüfung D17: Symbole frei stehend 22 pt statt im runden Kästchen; Abschuss als einziges in Akzentfarbe.
                            Image(systemName: kind.symbol).font(.system(size: 22, weight: .medium))
                                .foregroundStyle(AppRecipe.ink)  // Lauf 4 (D20): eine Akzentfarbe, kein Gold
                                .frame(width: 32)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(kind.title).jkRole(.bodyStrong).foregroundStyle(.primary)
                                Text(kind.detail).font(JKFont.sub).foregroundStyle(Color.readableSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                            Image(systemName: "chevron.right").foregroundStyle(.tertiary).accessibilityHidden(true)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 12)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    if kind != .revier { Divider().padding(.leading, 62) }
                }
            }
            .jkCard()
        }
        .padding(16)
        }
        .scrollBounceBehavior(.basedOnSize)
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
