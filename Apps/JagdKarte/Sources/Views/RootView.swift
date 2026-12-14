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

/// Auswahl hinter dem Plus (Entwurf „Plus als Daumen-Raster“, Platz 1 in `entwuerfe/bewertung.md`):
/// Abschuss als großer Signal-Block unten in der Daumenzone, die übrigen Einträge als schlichte große Zeilen
/// ohne Untertitel und ohne Symbol-Spalte (SOLL.md 6a „Kein KI-Look“). Getrennt durch 3-px-Linien wie beim Grundstil.
struct EntryMenu: View {
    let onPick: (EntryKind) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(T("entry.title")).jkRole(.note).textCase(.uppercase).foregroundStyle(.secondary)
                Spacer()
                Button(T("common.close")) { dismiss() }.jkRole(.bodyStrong)
            }
            .padding(.bottom, 8)
            ForEach([EntryKind.sighting, .facility, .revier]) { kind in
                Button { onPick(kind) } label: {
                    HStack {
                        Text(kind.title).font(JKFont.heading(24)).foregroundStyle(.primary)
                        Spacer()
                        Image(systemName: "chevron.right").font(.body.weight(.bold)).foregroundStyle(.secondary)
                    }
                    .frame(minHeight: 56)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Rectangle().fill(AppRecipe.ink).frame(height: 3).accessibilityHidden(true)
            }
            Spacer(minLength: 12)
            Button { onPick(.harvest) } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(EntryKind.harvest.title).font(JKFont.display(34))
                    Text(EntryKind.harvest.detail).jkRole(.note)
                }
                .foregroundStyle(AppRecipe.onSignal)
                .frame(maxWidth: .infinity, minHeight: 96, alignment: .leading)
                .padding(.horizontal, 16)
                .background(AppRecipe.signal, in: RoundedRectangle(cornerRadius: 2))
            }
            .buttonStyle(.plain)
            .accessibilityHint(EntryKind.harvest.detail)
        }
        .padding(16)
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
