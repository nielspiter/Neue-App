import SwiftUI
import PhotoCore

/// Was über dem Hauptbereich geöffnet ist.
enum LupeSheet: Identifiable {
    /// Neues Auto anlegen (Angaben aus dem Inserat), danach Rundgang.
    case newInspection
    /// Fahrgestellnummer eintippen und entschlüsseln.
    case vin
    /// Auto bearbeiten.
    case editCar(Car)

    var id: String {
        switch self {
        case .newInspection: return "new"
        case .vin: return "vin"
        case .editCar(let car): return "edit-\(car.id)"
        }
    }
}

/// Laufender Rundgang (Vollbild), optional gleich an einer Station.
struct OpenWalk: Identifiable {
    let id: UUID
    var station: StationID?
}

/// Hauptbereich: Garage · Berichte · Checklisten · Profil (klassische Leiste, eigene Zeichnung).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(GarageStore.self) private var store
    @State private var tab = RootView.lastTab
    @State private var sheet: LupeSheet?
    @State private var walk: OpenWalk?
    /// Geöffneter Bericht im Reiter „Berichte“.
    @State private var reportPath: [UUID] = []
    @MainActor private static var didSeed = false
    /// Zuletzt gewählter Reiter: bleibt, wenn im Profil Sprache oder Einheit wechseln und die Ansichten neu entstehen.
    @MainActor private static var lastTab = "garage"

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $tab) {
                GarageView(sheet: $sheet, openWalk: openWalk, resumeWalk: resumeWalk, newWalk: newWalk, openReport: openReport)
                    .tag("garage")
                    .toolbar(.hidden, for: .tabBar)
                ReportsView(path: $reportPath, resumeWalk: resumeWalk)
                    .tag("reports")
                    .toolbar(.hidden, for: .tabBar)
                ChecklistsView()
                    .tag("lists")
                    .toolbar(.hidden, for: .tabBar)
                ProfileView()
                    .tag("profile")
                    .toolbar(.hidden, for: .tabBar)
            }
            LupeTabBar(selection: $tab, running: runningElsewhere) {
                if let running = store.runningInspection {
                    walk = OpenWalk(id: running.id)
                } else {
                    sheet = .newInspection
                }
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .lupeScreen()
        .sheet(item: $sheet) { item in
            switch item {
            case .newInspection:
                CarFormView(mode: .new) { car, walkNow in finishSheet(walkNow ? car : nil) }
            case .vin:
                VinView(car: store.currentCar) { car in finishSheet(car) }
            case .editCar(let car):
                CarFormView(mode: .edit(car)) { _, _ in sheet = nil }
            }
        }
        .fullScreenCover(item: $walk) { item in
            WalkView(inspectionID: item.id, startAt: item.station) { showReport in
                walk = nil
                if showReport { openReport(item.id) }
            }
        }
        .reviewPrompt(core: core, isBusy: sheet != nil || walk != nil)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            // Nur für Bildschirmfotos (`-shotScan YES`): Rundgang des Beispiel-Autos mit Ergebnis öffnen.
            if UserDefaults.standard.bool(forKey: "shotScan") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    if let car = store.currentCar { newWalk(car.id) }
                }
                return
            }
            // Einstieg `.straightToScan`: direkt zur ersten Besichtigung (Angaben sind freiwillig).
            if store.reports.isEmpty, sheet == nil { sheet = .newInspection }
        }
        .onChange(of: tab) { _, new in Self.lastTab = new }
        .onAppear(perform: prepare)
    }

    /// Zeile „Rundgang fortsetzen“ über der Leiste. In der Garage nur, wenn gerade ein anderes Auto zu sehen ist,
    /// sonst stünde dieselbe Aufforderung zweimal auf dem Bildschirm.
    private var runningElsewhere: Inspection? {
        guard let running = store.runningInspection else { return nil }
        return tab == "garage" && running.carID == store.currentCar?.id ? nil : running
    }

    private func finishSheet(_ car: Car?) {
        sheet = nil
        guard let car else { return }
        // Erst das Blatt schließen lassen, dann den Vollbild-Rundgang öffnen.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { openWalk(car.id, nil) }
    }

    private func openWalk(_ carID: UUID, _ station: StationID?) {
        walk = OpenWalk(id: store.startInspection(for: carID).id, station: station)
    }

    /// Genau dieser Rundgang, nicht der neueste desselben Autos.
    private func resumeWalk(_ inspectionID: UUID, _ station: StationID?) {
        guard let inspection = store.resumeInspection(inspectionID) else { return }
        walk = OpenWalk(id: inspection.id, station: station)
    }

    private func newWalk(_ carID: UUID) {
        walk = OpenWalk(id: store.newInspection(for: carID).id)
    }

    private func openReport(_ inspectionID: UUID) {
        tab = "reports"
        reportPath = [inspectionID]
    }

    private func prepare() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab"), !Self.didSeed { tab = start }
        guard defaults.bool(forKey: "seedDemo"), !Self.didSeed else { return }
        Self.didSeed = true
        DemoData.seed(into: store, partial: defaults.bool(forKey: "shotPartial"))
        // Nur für Bildschirmfotos: `-shotOpen vin` Fahrgestellnummer, `-shotOpen walk` Rundgang des ersten Autos,
        // `-shotOpen form` Angaben zum Auto.
        let open = defaults.string(forKey: "shotOpen")
        guard let open, ["vin", "walk", "form"].contains(open) else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            if open == "vin" {
                sheet = .vin
            } else if let car = store.currentCar {
                if open == "form" { sheet = .editCar(car) } else { openWalk(car.id, nil) }
            }
        }
    }
}

/// Klassische Leiste: vier Reiter, aktiver Reiter mit 3-pt-Strich oben und fettem Wort, darüber mittig der
/// beschriftete Knopf „Besichtigung starten“ (Zinnober, ragt über die Leiste). Während eines Rundgangs: „Rundgang fortsetzen 3/12“.
struct LupeTabBar: View {
    @Binding var selection: String
    let running: Inspection?
    let onStart: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if Lupe.light { flatBar } else { classicBar }
    }

    /// v2.2 (bewertung-v2.md Nr. 5): flache Leiste ohne schwebenden Knopf und ohne Farbstrich. Der Start liegt als
    /// Hauptaktion in der Garage; ein laufender Rundgang erscheint als schmale Zeile über der Leiste.
    private var flatBar: some View {
        VStack(spacing: 0) {
            if running != nil {
                Button {
                    Haptics.tap()
                    onStart()
                } label: {
                    HStack(spacing: 8) {
                        Glyph(kind: .walk, size: 16)
                        Text(startTitle).lupe(.noteStrong).lineLimit(typeSize.isAccessibilitySize ? 2 : 1).minimumScaleFactor(0.8)
                        Spacer(minLength: 4)
                        Glyph(kind: .chevron, size: 12)
                    }
                    .foregroundStyle(Lupe.onInk)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 44)
                    .background(Lupe.ink, in: RoundedRectangle(cornerRadius: Lupe.radius, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, Lupe.margin)
                .padding(.bottom, 8)
                .accessibilityLabel(startTitle)
            }
            LupeRule()
            HStack(alignment: .top, spacing: 0) {
                item("garage", T("tab.garage"), .garage)
                item("reports", T("tab.reports"), .reports)
                item("lists", T("tab.lists"), .checklist)
                item("profile", T("tab.profile"), .profile)
            }
            .padding(.horizontal, 4)
            .padding(.top, 6)
        }
        .background(Lupe.bg.ignoresSafeArea(edges: .bottom))
    }

    private var classicBar: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                LupeRule(thick: true)
                HStack(alignment: .top, spacing: 0) {
                    item("garage", T("tab.garage"), .garage)
                    item("reports", T("tab.reports"), .reports)
                    Color.clear.frame(maxWidth: .infinity).frame(height: 1)
                    item("lists", T("tab.lists"), .checklist)
                    item("profile", T("tab.profile"), .profile)
                }
                .padding(.horizontal, 4)
            }
            .background(Lupe.bg.ignoresSafeArea(edges: .bottom))
            startButton
                .offset(y: -18)
        }
        .padding(.top, 18)
    }

    private var startTitle: String {
        if let running { return T("tab.continue", running.doneCount) }
        return typeSize.isAccessibilitySize ? T("tab.start.short") : T("tab.start")
    }

    private var startButton: some View {
        Button {
            Haptics.tap()
            onStart()
        } label: {
            HStack(spacing: 6) {
                Glyph(kind: .walk, size: 18)
                Text(startTitle)
                    .font(Lupe.font(.bodyStrong))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .multilineTextAlignment(.leading)
            }
            .foregroundStyle(Lupe.onAc)
            .padding(.horizontal, 10)
            .frame(width: 116, height: 60)
            .background(Lupe.ac, in: RoundedRectangle(cornerRadius: Lupe.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Lupe.radius, style: .continuous).strokeBorder(Lupe.light ? Lupe.ac : Lupe.fg, lineWidth: Lupe.border))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(running == nil ? T("tab.start") : T("tab.continue", running?.doneCount ?? 0))
    }

    private func item(_ id: String, _ title: String, _ glyph: GlyphKind) -> some View {
        let isSelected = selection == id
        return Button {
            if selection != id { Haptics.tick() }
            selection = id
        } label: {
            VStack(spacing: 4) {
                if !Lupe.light {
                    Rectangle().fill(isSelected ? Lupe.ac : Color.clear).frame(height: 3)
                }
                Glyph(kind: glyph, size: 22)
                if !typeSize.isAccessibilitySize {
                    Text(title)
                        .font(Lupe.font(.tab))
                        .fontWeight(isSelected ? (Lupe.light ? .semibold : .bold) : .regular)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }
            .foregroundStyle(isSelected ? (Lupe.light ? Lupe.onInk : Lupe.fg) : Lupe.mute) // onInk = dunkler Akzent, Kontrast ≥ 4,5:1
            .frame(maxWidth: .infinity, minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        // Bei sehr großer Schrift zeigt die Leiste nur Zeichen; gedrückt halten zeigt das Wort groß.
        .accessibilityShowsLargeContentViewer {
            Glyph(kind: glyph, size: 60)
            Text(title)
        }
    }
}
