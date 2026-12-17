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
    @Query private var reviere: [Revier]
    @Query private var facilities: [Facility]
    @State private var tab = ScreenshotSupport.startTab
    @State private var showMenu = false
    @State private var pendingKind: EntryKind?
    @State private var request: EntryRequest?
    @State private var drawRequest = 0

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
            .presentationDetents([.medium, .large])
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
            request = EntryRequest(kind: kind, coord: coord ?? location.last, facilityID: nil)
        case .harvest, .sighting:
            request = EntryRequest(kind: kind, coord: coord ?? location.last, facilityID: facilityID)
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
            Button { onPick(.harvest) } label: {
                // Runde 4, Nr. 3: leiser – weiße Karte, Akzent nur im Symbol-Kreis (statt gelber Vollfläche).
                HStack(spacing: 14) {
                    Image(systemName: EntryKind.harvest.symbol).font(.title2.weight(.semibold))
                        .foregroundStyle(AppRecipe.onSignal)
                        .frame(width: 48, height: 48)
                        .background(AppRecipe.signal, in: Circle())
                    VStack(alignment: .leading, spacing: 2) {
                        Text(EntryKind.harvest.title).font(JKFont.heading(24)).foregroundStyle(.primary)
                        Text(EntryKind.harvest.detail).jkRole(.note).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").foregroundStyle(.tertiary).accessibilityHidden(true)
                }
                .padding(16)
                .frame(maxWidth: .infinity, minHeight: 88, alignment: .leading)
                .jkCard()
            }
            .buttonStyle(.plain)
            HStack(spacing: 12) {
                ForEach([EntryKind.sighting, .facility, .revier]) { kind in
                    Button { onPick(kind) } label: {
                        VStack(alignment: .leading, spacing: 10) {
                            Image(systemName: kind.symbol).font(.title3).foregroundStyle(AppRecipe.ink)
                            Text(kind.title).jkRole(.bodyStrong).foregroundStyle(.primary)
                                .lineLimit(2).minimumScaleFactor(0.85).fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
                        .jkCard()
                    }
                    .buttonStyle(.plain)
                }
            }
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
