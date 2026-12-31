import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Neue Oberfläche, Paket P13: das schlanke Profil. Eine kurze Liste in Karten; jede Zeile öffnet eine vorhandene Seite
/// (keine neue Einstellungslogik). Trainingstage, Phase und Sperre, Feineinstellungen, Wochenplan und Rezepte stehen hier
/// nicht (abgeschaltet, nicht gelöscht: sie bleiben im alten `PlanScreen`). Aussehen nur über `SurfaceStyle.current`.

// MARK: - Zeilen (ohne Oberfläche, testbar)

enum NewProfileRows {
    /// Wohin eine Zeile führt.
    enum Destination: Equatable {
        /// Eine vorhandene Seite aus `SettingsPage` (`SettingsDestination`).
        case page(SettingsPage)
        /// Eine kurze Unterliste vorhandener Seiten.
        case pages([SettingsPage])
        case subscription
        case legal
        /// Eigene Angaben-Seite (`NewPersonalDataView`); der Profilname ist von dort erreichbar.
        case personalData
        /// Kein Ziel, sondern der vorhandene Löschweg mit Rückfrage.
        case deleteAll

        var id: String {
            switch self {
            case .page(let page): return "page:" + page.rawValue
            case .pages(let pages): return "pages:" + pages.map { $0.rawValue }.joined(separator: "+")
            case .subscription: return "subscription"
            case .legal: return "legal"
            case .personalData: return "personalData"
            case .deleteAll: return "deleteAll"
            }
        }

        /// Alle `SettingsPage`, die dahinter liegen.
        var settingsPages: [SettingsPage] {
            switch self {
            case .page(let page): return [page]
            case .pages(let pages): return pages
            case .legal: return [.sources]
            case .personalData: return [.profileName]
            case .subscription, .deleteAll: return []
            }
        }
    }

    enum Row: String, CaseIterable, Identifiable {
        case angaben, goals, reminders, health, settings, subscription, data, help, legal, deleteAll

        var id: String { rawValue }
        var titleKey: String { "np13.row." + rawValue }
        var purposeKey: String { "np13.row." + rawValue + ".d" }

        var destination: Destination {
            switch self {
            case .angaben: return .personalData
            case .goals: return .pages([.goalEditor, .dailyTargets])
            case .reminders: return .page(.reminders)
            case .health: return .page(.health)
            // Einstellungen wie im Leitbild (D31): Einheiten, Widgets, Aufbau von Heute.
            case .settings: return .pages([.units, .widgets, .todayLayout])
            case .subscription: return .subscription
            case .data: return .pages([.export, .backup])
            case .help: return .page(.helpCenter)
            case .legal: return .legal
            case .deleteAll: return .deleteAll
            }
        }

        var destinationID: String { destination.id }

        var symbol: String {
            switch self {
            case .angaben: return "person.crop.circle"
            case .goals: return "scope"
            case .reminders: return "bell"
            case .health: return "heart"
            case .settings: return "gearshape"
            case .subscription: return "creditcard"
            case .data: return "tray.and.arrow.up"
            case .help: return "questionmark.circle"
            case .legal: return "doc.text"
            case .deleteAll: return "trash"
            }
        }

        /// Stufe 2 (Nr. 21): eine Symbolfamilie, durchgehend Linie (keine gefüllten Symbole), eine Akzentfarbe.
        var stage2Symbol: String {
            switch self {
            case .angaben: return "person"
            case .goals: return "target"
            case .reminders: return "bell"
            case .health: return "heart"
            case .settings: return "slider.horizontal.3"
            case .subscription: return "star"
            case .data: return "externaldrive"
            case .help: return "lifepreserver"
            case .legal: return "doc.text"
            case .deleteAll: return "trash"
            }
        }

        /// Sichtbar nach der Schutzprüfung: dieselbe Regel wie die Zeilen von „App und Daten“ und „Mein Ziel“
        /// (`FunctionRoute.isShown`). Eine Zeile ist sichtbar, wenn mindestens eine ihrer Seiten sichtbar ist.
        func visibility(gate: GateState) -> Bool {
            let pages: [SettingsPage] = destination.settingsPages
            if pages.isEmpty || self == .legal { return true }
            let audience = SettingsAudience(gate: gate)
            return pages.contains { NewProfileRows.pageShown($0, for: audience) }
        }
    }

    /// Stufe 2 (GP-0026, Nr. 21): Gruppen statt einer langen Liste. Nur Stufe 2 zeigt sie; die Zeilen selbst sind dieselben.
    enum Group: String, CaseIterable, Identifiable {
        case me, goals, data, help

        var id: String { rawValue }
        var titleKey: String { "gp26.group." + rawValue }
    }

    /// Feste Reihenfolge der Gruppen. Im Schutzfall steht die Gruppe Hilfe zuerst (wie die Zeile Hilfe in `rows(gate:)`).
    static let groupOrder: [Group] = [.me, .goals, .data, .help]

    /// Reine Zuordnung Zeile → Gruppe. Jede Zeile gehört genau einer Gruppe.
    static func group(of row: Row) -> Group {
        switch row {
        case .angaben, .settings, .subscription: return .me
        // GP-0132 (Nr. 97): Apple Health steht wie die übrigen Tracking-Zeilen in „Ziele und Tracking“.
        case .goals, .reminders, .health: return .goals
        case .data, .deleteAll: return .data
        case .help, .legal: return .help
        }
    }

    /// Zeilen (z. B. aus `rows(gate:)`) in Gruppen. Innerhalb einer Gruppe bleibt die Reihenfolge der Eingabe, leere
    /// Gruppen entfallen, keine Zeile geht verloren. Im Schutzfall steht die Gruppe Hilfe vorn.
    static func grouped(_ rows: [Row], protection: Bool, order: [Group] = groupOrder) -> [(group: Group, rows: [Row])] {
        var groups: [Group] = order
        if protection, let index = groups.firstIndex(of: .help), index > 0 {
            groups.remove(at: index)
            groups.insert(.help, at: 0)
        }
        return groups.compactMap { group in
            let members: [Row] = rows.filter { NewProfileRows.group(of: $0) == group }
            return members.isEmpty ? nil : (group: group, rows: members)
        }
    }

    /// Feste Reihenfolge.
    static let order: [Row] = [.angaben, .goals, .reminders, .health, .settings, .subscription, .data, .help, .legal, .deleteAll]

    /// Seiten des alten Plan-Reiters, die auf der neuen Oberfläche nicht als Zeile stehen.
    static let hiddenOldPages: [SettingsPage] = [
        .training, .goalMode, .goalHistory, .goalFine, .program, .weekPlan, .recipes, .shopping, .fixedMeals,
        .myFoods, .exclusions, .foodFine
    ]

    /// Zeilen für diesen Zustand. Im Schutzfall steht die Hilfe zuerst (wie die Hilfekarte oben im alten Plan).
    static func rows(gate: GateState) -> [Row] {
        var out: [Row] = order.filter { $0.visibility(gate: gate) }
        if gate.protection, let index = out.firstIndex(of: .help), index > 0 {
            out.remove(at: index)
            out.insert(.help, at: 0)
        }
        return out
    }

    /// Eine Seite ist sichtbar, wenn eine ihrer Funktionen für die Zielgruppe sichtbar ist; ohne Funktion immer.
    static func pageShown(_ page: SettingsPage, for audience: SettingsAudience) -> Bool {
        let routes: [FunctionRoute] = FunctionRoute.all.filter { $0.editor == page }
        if routes.isEmpty { return true }
        return routes.contains { $0.isShown(for: audience) }
    }
}

/// GP-0296 (Soll-Video 9.12.2026, Paket 6): Profil umsortiert und leicht umbenannt (Stufe 2). Alle Zeilen bleiben, nichts
/// fällt weg; Instagram, TikTok oder eine Gruppe gibt es im Profil nicht. „Meine Angaben“ und „Export und Sicherung“
/// behalten ihren Namen (Wege in den UI-Tests und in der Hilfe).
enum Z2ProfileOrder {
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Der Plan zuerst, dann Person und App, Daten, Hilfe.
    static let groupOrder: [NewProfileRows.Group] = [.goals, .me, .data, .help]

    static func groupTitleKey(_ group: NewProfileRows.Group) -> String { "gp296.group." + group.rawValue }

    /// Zeilen mit neuem Namen; die übrigen behalten ihren bisherigen.
    static let renamed: Set<NewProfileRows.Row> = [.goals, .settings, .help, .legal, .deleteAll]

    static func titleKey(_ row: NewProfileRows.Row, on: Bool = Z2ProfileOrder.isOn()) -> String {
        on && renamed.contains(row) ? "gp296.row." + row.rawValue : row.titleKey
    }
}

/// D232 (GP-0062): „Ringfarben erklärt“ auch im Profil unter Hilfe, nur in der neuen Oberfläche und in Stufe 2.
/// Stufe 2 kommt aus `SurfaceStyle.current(defaults:)`, nicht aus dem rohen Schalter. Stufe 1 bleibt ohne diese Zeile.
enum NewProfileRingsLink {
    static func isShown(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }
}

// MARK: - Seite

struct NewProfileView: View {
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    /// Für den Zielbogen in „Ziel und Zielbereich“ (letzte Wiegung, wie auf „Heute“).
    @Query(sort: \WeightEntry.date, order: .reverse) private var latestWeights: [WeightEntry]
    /// GP-0383: Der Teller in „Mein Ziel“ zeigt, was heute schon darauf liegt.
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    /// Stufe 2 (GP-0026): Gruppen, einheitliche Symbole, Datenkarte. Ab Werk aus.
    /// GP-0370: über `isStage2` (in ausgelieferten Fassungen immer an), nie der rohe Schlüssel.
    private var stage2: Bool { SurfaceStyle.isStage2() }
    @AppStorage(Z2PreviewFlags.profileGroupsKey) private var previewGroups = false
    @AppStorage(Z2PreviewFlags.profileVariantKey) private var previewProfile = ""
    /// GP-0357: in der App gewählte Sprache ("" = wie das iPhone); `.appLanguageRoot()` zeichnet danach alles neu.
    @AppStorage(AppLanguage.defaultsKey) private var appLanguageCode = ""
    /// Pfad der Unterseiten: Zeilen, Zusatzseiten, neue Gliederung und Direktlinks auf Einstellungsseiten.
    @State private var steps = PageSteps()
    @State private var confirmDelete = false
    /// GP-0132 (Nr. 97): Gewichtsverlauf als Blatt, wie aus dem Fortschritt.
    @State private var showWeightLog = false
    /// GP-0099 (D269): Die Sprach-Zeile öffnet die App-Einstellungen von iOS.
    @Environment(\.openURL) private var openURL
    /// GP-0355: Archiv-Schalter (ab Werk aus); lösen das Neuzeichnen aus.
    @AppStorage(Z2Archive.Item.profileOld.key) private var archiveProfileOld = false
    /// GP-0356: Profil nach Themen (Video 10) nur noch über das Archiv; ab Werk Gruppen nach Häufigkeit (Platz 3).
    @AppStorage(Z2Archive.Item.profileTen.key) private var archiveProfileTen = false
    @AppStorage(Z2Archive.Item.settingsExtras.key) private var archiveSettingsExtras = false
    @AppStorage(Z2Archive.Item.ringsExplained.key) private var archiveRings = false

    /// „Gestaltung zum Testen“ (`LookVariant`), nur in Testfassungen: leisere Gruppentitel, größere Zahl im Kopf; Reihenfolge gleich.
    @AppStorage(LookVariant.defaultsKey) private var lookVariant = LookVariant.classic.rawValue
    private var isBold: Bool { LookVariant.isBold(lookVariant) }
    @ScaledMetric(relativeTo: .largeTitle) private var heroSize: CGFloat = 40

    private var style: SurfaceStyle { SurfaceStyle.current }

    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers,
                  planLocked: planStore.plan?.isGoalLocked ?? false)
    }

    var body: some View {
        NavigationStack(path: $steps.path) {
            ScrollView {
                VStack(spacing: style.spacing.s) {
                    // GP-0372: Titel wie auf „Fortschritt“ direkt oben, ohne leere Titelleiste darüber.
                    if stage2 {
                        Z2PageTitle(T("np13.title"))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        stage2Content
                    } else {
                        ForEach(NewProfileRows.rows(gate: gate)) { row in
                            rowCard(row)
                        }
                    }
                    // Nur Test-Fassung: zurück zu Fassung 1 (`TestSurfaceSwitch`).
                    if DepthTestLog.isAvailable && !NewSurface.released {
                        TestSurfaceSwitch().surfaceCard()
                    }
                    // GP-0317: Vorschau der vorbereiteten Schalter, nur Test-Fassungen (nie App Store).
                    // GP-0355 (Video 10.12.): dieselbe Seite ist jetzt der Bereich „Archiv“ (zuschaltbare Teile, Vorschau).
                    if Z2Preview.isShown {
                        NavigationLink {
                            Z2PreviewPage()
                        } label: {
                            Label(T("gp355.archive.title"), systemImage: "archivebox")
                                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        }
                        .buttonStyle(.plain)
                        .surfaceCard()
                    }
                    // GP-0355 (Video 10.12., „erinnere gelegentlich“): eine leise Zeile, nur Test-Fassungen, kein Fenster.
                    if stage2, Z2ProfileTen.showsArchiveHint(previewShown: Z2Preview.isShown) {
                        Text(T("gp355c.profile.archiveHint"))
                            .font(.footnote)
                            .foregroundColor(style.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, style.spacing.xs)
                    }
                    // Neue Gestaltung vergleichen, nur Test-Fassungen (nie App Store).
                    if stage2, Z2Preview.isShown { Z2LookRow() }
                    // D99: Fassung unten klein (hilft bei Rückmeldungen aus TestFlight), wie im Leitbild.
                    Text(T("ns.profile.version", AppName.display, HelpCenter.appVersion,
                           (Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String) ?? "–"))
                        .font(.caption)
                        .foregroundColor(style.secondaryText.color)
                        .frame(maxWidth: .infinity)
                        .padding(.top, style.spacing.m)
                }
                .padding(.horizontal, stage2 ? 20 : style.spacing.m)
                .padding(.vertical, style.spacing.m)
                .padding(.bottom, style.spacing.xl)
            }
            .background(style.background.color.ignoresSafeArea())
            .z2BottomFade()
            .navigationTitle(T("np13.title"))
            .navigationBarTitleDisplayMode(.large)
            .surfaceStatusBarCover()
            .toolbar(stage2 ? .hidden : .automatic, for: .navigationBar)
            .navigationDestination(for: NewProfileRows.Row.self) { row in
                destinationView(row)
            }
            .pageSteps()
            // GP-0132: Zusatzseite aus „Ziele und Tracking“ oder „Support und Rechtliches“ (Ringfarben, PDF-Bericht; Stufe 2).
            .navigationDestination(for: Z2ProfileExtras.Extra.self) { extra in
                extraDestination(extra)
            }
            // GP-0355 Stufe 3 (I31–I37): Seite hinter einer Zeile der neuen Gliederung.
            .navigationDestination(for: Z2ProfileTen.Entry.self) { entry in
                tenDestination(entry)
            }
            .sheet(isPresented: $showWeightLog) {
                NavigationStack { WeightLogView() }
            }
            // Bilder: dieselben Startargumente wie im alten Plan (`-showTargets YES` öffnet die Tagesziele).
            .onAppear {
                if steps.path.isEmpty, let route = ScreenshotSupport.planRoute { steps.open(.settings(route)) }
                // D130: `-adPage reminders` usw. öffnet eine Einstellungsseite direkt (nur Bildschirmfotos).
                if steps.path.isEmpty, let page = ScreenshotSupport.appDataPageArgument { steps.open(.settings(SettingsRoute(page: page))) }
                // GP-0199: Belegfoto 5 (`-npRow subscription`), nur im Fotolauf.
                if steps.path.isEmpty, let row = Z2BelegShots.profileRow() { steps.push(row) }
                if Z2StoreShots.asksDelete() { confirmDelete = true }
            }
            .confirmationDialog(T("np13.delete.confirmTitle"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("np13.delete.confirm"), role: .destructive) { deleteEverything() }
                Button(T("np13.delete.cancel"), role: .cancel) {}
            } message: {
                Text(T("np13.delete.message"))
            }
            .onChange(of: TabRouter.shared.requestedSettings, initial: true) { _, route in
                guard let route else { return }
                TabRouter.shared.requestedSettings = nil
                steps.open(.settings(route))
            }
        }
        .environment(steps)
    }

    /// Stufe 2: Gruppen Ich, Ziele, Daten, Hilfe; in „Daten“ vorn die ehrliche Datenkarte (Nr. 20).
    @ViewBuilder
    private var stage2Content: some View {
        // GP-0355 Stufe 3 (I31): ab Werk nach Themen; das bisherige Profil (Gruppen, Vorschau-Fassungen GP-0352, flache
        // Liste, Plan-Karte) über Archiv → „Bisheriges Profil“. Der Text darunter ist bewusst nicht eingerückt.
        if tenOn {
            tenContent
        } else {
        let groups = NewProfileRows.grouped(NewProfileRows.rows(gate: gate), protection: gate.protection,
                                            order: Z2ProfileOrder.isOn() ? Z2ProfileOrder.groupOrder : NewProfileRows.groupOrder)
        if Z2ProfileHeader.isOn(), let head = Z2ProfileHeader.model(plan: planStore.plan, gate: gate) {
            headerCard(head)
        }
        // GP-0305: Profil-Reihenfolge nach der Zweitmeinung (Schalter, ab Werk aus).
        if Z2ProfileFlat.isOn() {
            flatContent
        } else {
            // GP-0304: Plan-Karte oben (Vorschlag, hinter Schalter).
            if Z2ProfilePlanCard.isOn(), !gate.numberFree {
                Z2ProfilePlanCardView(protection: gate.protection)
            }
            groupedContent(groups)
        }
        } // Ende des bisherigen Profils (Archiv „Bisheriges Profil“).
    }

    // MARK: GP-0355 Stufe 3: Profil nach Themen (I31–I37)

    private var tenOn: Bool {
        _ = archiveProfileOld
        return Z2ProfileTen.isOn()
    }

    private var tenContext: Z2ProfileTen.Context {
        _ = archiveSettingsExtras
        return Z2ProfileTen.Context(
            unitsCard: Z2Units.isOn(), language: Z2LanguageRow.isShown(),
            settingsExtras: Z2ProfileTen.showsSettingsExtras(countsAppearance: archiveProfileTen), rings: archiveRings,
            mailRows: Z2ProfileExtras.extras(in: .help, gate: gate).contains(.supportMail))
    }

    @ViewBuilder
    private var tenContent: some View {
        if archiveProfileTen {
            topicContent
        } else {
            frequentContent
        }
    }

    /// GP-0356 (Auswahl 13.12., Punkt 6): Platz 3 „Häufiges zuerst“, ohne Plan-Karte. „Ziel neu berechnen“ über „Ziel und
    /// Sollbereich“ (mit Sollbereich auf dessen Seite, sonst als eigene Zeile direkt darunter).
    @ViewBuilder
    private var frequentContent: some View {
        let sections = Z2ProfileTen.frequentSections(gate: gate, context: tenContext)
        // Das eigene Ziel steht groß unter dem Titel. Im Schutzfall und zahlenarm bleibt es eine ruhige Zeile; die Hilfe
        // bleibt dann vorn.
        let hero: Bool = !gate.protection && !gate.numberFree && sections.first?.entries.first == .nutritionGoals
        if hero { goalHero }
        ForEach(sections, id: \.group.id) { entry in
            VStack(alignment: .leading, spacing: style.spacing.s) {
                Text(T(entry.group.titleKey))
                    .font(isBold ? .subheadline : .title3.weight(.semibold))
                    .foregroundStyle(isBold ? style.secondaryText.color : style.primaryText.color)
                    .padding(.top, style.spacing.s)
                    .accessibilityAddTraits(.isHeader)
                let items: [Z2ProfileTen.Entry] = Z2ProfileTen.merged(entry.entries)
                VStack(spacing: 0) {
                    ForEach(items) { item in
                        let isHero: Bool = hero && item == .nutritionGoals
                        let recalculates: Bool = item == .nutritionGoals && !Z2TargetRange.isOn() && !gate.numberFree
                        if !isHero { compactRow(item) }
                        // „Ziel neu berechnen“ steht mit Sollbereich auf dessen Seite, sonst direkt darunter.
                        if item == .nutritionGoals {
                            if !Z2TargetRange.isOn(), !gate.numberFree {
                                if !isHero { Divider() }
                                NavigationLink {
                                    Z2RecalculateView()
                                } label: {
                                    compactLabel(title: T("gp302.title"), value: nil)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        if item != items.last, !isHero || recalculates { Divider() }
                    }
                }
                .padding(.vertical, -style.spacing.s)
                .surfaceCard()
                // Die ehrliche Datenkarte (Nr. 20) bleibt, unter der Gruppe mit „Export und Sicherung“.
                if items.contains(.data) { dataCard }
            }
        }
    }

    /// GP-0371 (D12): eine Zeile von 52 pt ohne Untertext; was dahinter steht, sagt VoiceOver als Hinweis.
    @ViewBuilder
    private func compactRow(_ entry: Z2ProfileTen.Entry) -> some View {
        let info = compactInfo(entry)
        if entry == .language {
            Menu {
                languageChoices
            } label: {
                compactLabel(title: info.title, value: info.value)
            }
            .buttonStyle(.plain)
        } else {
            Button {
                openCompact(entry)
            } label: {
                if entry == .nutritionGoals {
                    goalLabel(title: info.title, value: info.value)
                } else {
                    compactLabel(title: info.title, value: info.value, destructive: entry == .deleteAll)
                }
            }
            .buttonStyle(.plain)
            .accessibilityHint(info.hint)
        }
    }

    /// Das eigene Ziel als Hauptbild der Seite: Teller mit den Mahlzeiten von heute, groß das Zielgewicht, darunter der
    /// Zielbereich. Antippen führt wie die Zeile zu Ziel und Zielbereich.
    private var goalHero: some View {
        let info = compactInfo(.nutritionGoals)
        let range: Z2TargetRange.Range? = Z2TargetRange.isOn()
            ? Z2TargetRange.current(plan: planStore.plan, latest: Z2TargetRange.weighing(latestWeights.first),
                                    protection: gate.protection) : nil
        let band: String? = range.map {
            Z2Units.sentence("gp300.numbers.range", Z2Balance.energy($0.low), Z2Balance.energy($0.high))
        }
        let big: String = info.value ?? band ?? info.title
        let small: String? = info.value == nil ? nil : band
        let today: [Meal] = range == nil ? [] : meals.on(.now)
        let plate: Z2PlateDay? = range.flatMap { Z2TodayPlate.make(today, goal: $0.high, range: $0) }
        return Button {
            openCompact(.nutritionGoals)
        } label: {
            // Bei Bedienungshilfen-Größen steht der Text unter dem Teller.
            Z2XxlStack(spacing: style.spacing.m) {
                Z2PlateRing(plate: plate ?? Z2PlateDay(segments: []), side: 128, photos: Z2TodayPlate.photos(today))
                    .scaleEffect(0.75)
                    .frame(width: 96, height: 96)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    if big != info.title {
                        Text(info.title).font(.subheadline).foregroundStyle(style.secondaryText.color)
                    }
                    Text(big)
                        .font(isBold && info.value != nil ? .system(size: heroSize, weight: .semibold) : .largeTitle.weight(.semibold))
                        .foregroundStyle(style.primaryText.color)
                        .minimumScaleFactor(0.7)
                    if let small {
                        Text(small).font(.body).foregroundStyle(style.primaryText.color)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(style.secondaryText.color)
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: 96, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(info.hint)
        .surfaceCard()
    }

    /// GP-0374: erste Zeile mit dem kleinen Teller und dem eigenen Zielbogen; das einzige Bild auf der Seite. GP-0383: Auf dem
    /// Teller liegen die Mahlzeiten von heute, so ist zu sehen, wie weit es bis zum Ziel ist. Ohne Zahlen bleibt er leer.
    private func goalLabel(title: String, value: String?) -> some View {
        let range: Z2TargetRange.Range? = Z2TargetRange.isOn() && !gate.numberFree
            ? Z2TargetRange.current(plan: planStore.plan, latest: Z2TargetRange.weighing(latestWeights.first),
                                    protection: gate.protection) : nil
        let band: String? = range.map {
            Z2Units.sentence("gp300.numbers.range", Z2Balance.energy($0.low), Z2Balance.energy($0.high))
        }
        let detail: String = [value, band].compactMap { $0 }.joined(separator: " · ")
        let today: [Meal] = range == nil ? [] : meals.on(.now)
        let plate: Z2PlateDay? = range.flatMap { Z2TodayPlate.make(today, goal: $0.high, range: $0) }
        return HStack(spacing: style.spacing.m) {
            // Als großer Teller gezeichnet und verkleinert: Die kleine Fassung hat keine Zielkapsel, sondern eine Wertung.
            Z2PlateRing(plate: plate ?? Z2PlateDay(segments: []), side: 128, photos: Z2TodayPlate.photos(today))
                .scaleEffect(0.5)
                .frame(width: 64, height: 64)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body).foregroundStyle(style.primaryText.color)
                if !detail.isEmpty {
                    Text(detail).font(.subheadline).foregroundStyle(style.secondaryText.color)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: style.spacing.s)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(style.secondaryText.color)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, minHeight: 88, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func compactLabel(title: String, value: String?, destructive: Bool = false) -> some View {
        HStack(spacing: style.spacing.m) {
            // Bei Bedienungshilfen-Größen steht der Wert unter dem Titel, damit kein Wort mitten durchbricht.
            Z2XxlStack(spacing: style.spacing.s) {
                Text(title)
                    .font(.body)
                    .foregroundStyle(destructive ? style.destructiveText.color : style.primaryText.color)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let value {
                    Text(value)
                        .font(.subheadline)
                        .foregroundStyle(style.secondaryText.color)
                }
            }
            if !destructive {
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(style.secondaryText.color)
                    .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func compactInfo(_ entry: Z2ProfileTen.Entry) -> (title: String, symbol: String, value: String?, hint: String) {
        switch entry {
        case .nutritionGoals:
            // Das Zielgewicht nie im Schutzfall und nie in der zahlenarmen Ansicht.
            let kg: Double? = gate.numberFree ? nil : planStore.plan?.targetWeight
            return (T(gate.numberFree ? "gp371.profile.goal" : "gp356.profile.goal"), "target", kg.map { Units.localize("\($0.oneDecimal) kg") }, T("gp356.profile.goal.d"))
        case .goalWeight: return (T("gp355c.profile.goalWeight"), "target", nil, T("gp355c.profile.goalWeight.d"))
        case .units: return (T("gp296.row.settings"), "ruler", Z2ProfileTen.unitsValue(), T("gp379.profile.display.d"))
        case .language: return (T("ns.language"), "globe", Z2LanguageRow.currentName(), "")
        case .fewNumbers:
            return (Z2FewNumbersLink.page.title, Z2FewNumbersLink.page.symbol, nil, Z2FewNumbersLink.page.purpose)
        case .moreSettings: return (T("gp194.title"), "slider.horizontal.3", nil, T("gp194.d"))
        case .settingsExtras: return (T("gp355c.profile.extras"), "paintbrush", nil, T("gp355c.profile.extras.d"))
        case .sources: return (T("np13.legal.sources"), "books.vertical", nil, T("gp355c.profile.sources.d"))
        case .privacy: return (T("gp375.privacy.title"), "hand.raised", nil, T("gp375.privacy.d"))
        default:
            if let extra = entry.extra { return (T(extra.titleKey), extra.symbol, nil, T(extra.purposeKey)) }
            if let row = entry.row { return (T(row.titleKey), row.stage2Symbol, nil, T(row.purposeKey)) }
            return (entry.rawValue, "circle", nil, "")
        }
    }

    /// Seiten hinter „Mein Ziel“, nur die in diesem Zustand erlaubten (Schutz unverändert).
    private var goalPages: [SettingsPage] {
        let audience = SettingsAudience(gate: gate)
        let pages: [SettingsPage] = [.dailyTargets, .goalEditor]
        return pages.filter { NewProfileRows.pageShown($0, for: audience) }
    }

    private func openCompact(_ entry: Z2ProfileTen.Entry) {
        switch entry {
        case .units, .fewNumbers, .moreSettings, .settingsExtras, .nutritionGoals, .goalWeight, .sources, .privacy: steps.push(entry)
        case .language: break
        case .deleteAll: confirmDelete = true
        default:
            if let extra = entry.extra { openExtra(extra) } else if let row = entry.row { steps.push(row) }
        }
    }

    /// Gliederung nach Themen aus Video 10 (Archiv „Profil aus Video 10“).
    @ViewBuilder
    private var topicContent: some View {
        ForEach(Z2ProfileTen.sections(gate: gate, context: tenContext), id: \.section.id) { entry in
            VStack(alignment: .leading, spacing: style.spacing.s) {
                Text(T(entry.section.titleKey))
                    .font(.footnote.weight(.semibold))
                    .textCase(.uppercase)
                    .foregroundStyle(style.secondaryText.color)
                    .padding(.horizontal, style.spacing.xs)
                    .padding(.top, style.spacing.s)
                    .accessibilityAddTraits(.isHeader)
                ForEach(entry.entries) { item in
                    tenCard(item)
                }
            }
        }
    }

    @ViewBuilder
    private func tenCard(_ entry: Z2ProfileTen.Entry) -> some View {
        switch entry {
        case .units:
            if Z2Units.isOn() {
                Z2UnitsCardView()
            } else {
                tenRow(entry, title: T("gp355c.profile.units"), purpose: T("gp355c.profile.units.d"), symbol: "ruler")
            }
        case .language:
            languageCard
        case .fewNumbers:
            tenRow(entry, title: Z2FewNumbersLink.page.title, purpose: Z2FewNumbersLink.page.purpose,
                   symbol: Z2FewNumbersLink.page.symbol)
        case .moreSettings:
            tenRow(entry, title: T("gp194.title"), purpose: T("gp194.d"), symbol: "slider.horizontal.3")
        case .settingsExtras:
            tenRow(entry, title: T("gp355c.profile.extras"), purpose: T("gp355c.profile.extras.d"), symbol: "paintbrush")
        case .nutritionGoals:
            tenRow(entry, title: T("gp355c.profile.nutrition"), purpose: T("gp355c.profile.nutrition.d"), symbol: "fork.knife")
        case .goalWeight:
            tenRow(entry, title: T("gp355c.profile.goalWeight"), purpose: T("gp355c.profile.goalWeight.d"), symbol: "target")
        case .sources:
            tenRow(entry, title: T("np13.legal.sources"), purpose: T("gp355c.profile.sources.d"), symbol: "books.vertical")
        case .privacy:
            tenRow(entry, title: T("gp375.privacy.title"), purpose: T("gp375.privacy.d"), symbol: "hand.raised")
        case .data:
            dataCard
            if let row = entry.row { rowCard(row, titleKey: row.titleKey) }
        default:
            if let extra = entry.extra {
                extraCard(extra)
            } else if let row = entry.row {
                // Bisherige Namen („Meine Angaben“, „Hilfe“, „Rechtliches“, „Alle Daten löschen“).
                rowCard(row, titleKey: row.titleKey)
            }
        }
    }

    private func tenRow(_ entry: Z2ProfileTen.Entry, title: String, purpose: String, symbol: String) -> some View {
        Button {
            steps.push(entry)
        } label: {
            HStack(spacing: style.spacing.m) {
                Image(systemName: symbol)
                    .font(.body.weight(.regular))
                    .foregroundStyle(style.kcalAccent.color)
                    .z2IconSlot(28)
                VStack(alignment: .leading, spacing: style.spacing.xs) {
                    Text(title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(style.primaryText.color)
                    Text(purpose)
                        .font(.footnote)
                        .foregroundStyle(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: style.spacing.s)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(style.secondaryText.color)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .surfaceCard()
        .accessibilityLabel(title)
        .accessibilityHint(purpose)
    }

    @ViewBuilder
    private func tenDestination(_ entry: Z2ProfileTen.Entry) -> some View {
        switch entry {
        case .units:
            if archiveProfileTen { SettingsDestination(page: .units, anchor: nil) } else { Z2DisplayUnitsPage() }
        case .fewNumbers: SettingsDestination(page: Z2FewNumbersLink.page, anchor: nil)
        case .moreSettings: Z2MoreSettingsView()
        case .settingsExtras: Z2SettingsExtrasPage()
        case .nutritionGoals:
            // Mit Sollbereich (Schalter, nie im Schutzfall und zahlenarm) dessen Seite, sonst die Tagesziele.
            if Z2TargetRange.isOn(), !gate.numberFree {
                Z2GoalRangeView()
            } else {
                let pages: [SettingsPage] = goalPages
                if !archiveProfileTen, pages.count > 1 {
                    // GP-0371: ohne Sollbereich führt „Mein Ziel“ zu Tagesmengen und Zielgewicht (eine Zeile weniger im Profil).
                    NewProfileSubpage(title: T("gp371.profile.goal"), pages: pages)
                } else {
                    SettingsDestination(page: pages.first ?? .dailyTargets, anchor: nil)
                }
            }
        case .goalWeight: SettingsDestination(page: .goalEditor, anchor: nil)
        case .sources: SettingsDestination(page: .sources, anchor: nil)
        case .privacy: Z2PrivacyPage()
        default: EmptyView()
        }
    }

    @ViewBuilder
    private var flatContent: some View {
        let visible: [NewProfileRows.Row] = NewProfileRows.rows(gate: gate)
        let cardShown: Bool = Z2TargetRange.isOn() && !gate.numberFree
        // GP-0327: Profil-Fassung der Vorschau (die @AppStorage-Werte oben lösen das Neuzeichnen aus).
        let variant: Z2PreviewFlags.ProfileVariant = previewProfile.isEmpty && !previewGroups
            ? .standard : Z2PreviewFlags.profileVariant()
        let flatRows: [NewProfileRows.Row] = Z2ProfileFlat.rows(visible, cardShown: cardShown, protection: gate.protection,
                                                                variant: variant)
        // GP-0352: die Plan-Karte steht direkt vor „Ziel“ (Bisher und „Plan zuerst“: ganz oben).
        let cardIndex: Int = Z2ProfileFlat.planCardIndex(in: flatRows)
        if cardShown && flatRows.isEmpty {
            Z2ProfilePlanCardView(protection: gate.protection, showsRangeLink: true)
        }
        ForEach(Array(flatRows.enumerated()), id: \.element) { index, row in
            // Ersetzt die Karte die Zeile „Ziel“, steht sie über dem ersten Titel; sonst unter dem Titel vor „Ziel“.
            if cardShown && index == cardIndex && row != .goals {
                Z2ProfilePlanCardView(protection: gate.protection, showsRangeLink: true)
            }
            // GP-0323 / GP-0352 (Vorschau „Plan zuerst“, „Ich zuerst“, „Alltag zuerst“): Gruppentitel.
            if let key = Z2ProfileFlat.previewTitleKey(variant: variant, before: row, in: flatRows) {
                Text(T(key))
                    .font(.footnote.weight(.semibold))
                    .textCase(.uppercase)
                    .foregroundStyle(style.secondaryText.color)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, style.spacing.xs)
                    .padding(.top, style.spacing.s)
                    .accessibilityAddTraits(.isHeader)
            }
            if cardShown && index == cardIndex && row == .goals {
                Z2ProfilePlanCardView(protection: gate.protection, showsRangeLink: true)
            }
            if row == .data { dataCard }
            rowCard(row)
            // Zusatzkarten bleiben bei ihrer Zeile (nichts fällt weg).
            if row == .settings && Z2LanguageRow.isShown() { languageCard }
            if row == .settings && Z2Units.isOn() { Z2UnitsCardView() }
        }
        ForEach(NewProfileRows.Group.allCases) { group in
            ForEach(Z2ProfileExtras.extras(in: group, gate: gate)) { extra in
                extraCard(extra)
            }
        }
        if Z2ProfileFlat.showsDelete(visible) {
            Divider().padding(.vertical, style.spacing.s)
            rowCard(.deleteAll)
        }
    }

    @ViewBuilder
    private func groupedContent(_ groups: [(group: NewProfileRows.Group, rows: [NewProfileRows.Row])]) -> some View {
        ForEach(groups, id: \.group.id) { entry in
            VStack(alignment: .leading, spacing: style.spacing.s) {
                Text(T(Z2ProfileOrder.isOn() ? Z2ProfileOrder.groupTitleKey(entry.group) : entry.group.titleKey))
                    .font(.footnote.weight(.semibold))
                    .textCase(.uppercase)
                    .foregroundStyle(style.secondaryText.color)
                    .padding(.horizontal, style.spacing.xs)
                    .padding(.top, style.spacing.s)
                    .accessibilityAddTraits(.isHeader)
                if entry.group == .data { dataCard }
                ForEach(entry.rows) { row in
                    rowCard(row)
                }
                if entry.group == .me && Z2LanguageRow.isShown() { languageCard }
                if entry.group == .me && Z2Units.isOn() { Z2UnitsCardView() }
                // GP-0132: Gewichtsverlauf und Ringfarben in „Ziele und Tracking“; Vorschlag, Support und Bericht unter
                // „Support und Rechtliches“ (D232: Ringfarben vorher unter Hilfe).
                ForEach(Z2ProfileExtras.extras(in: entry.group, gate: gate)) { extra in
                    extraCard(extra)
                }
            }
        }
    }

    /// GP-0092 (D262): Kopf mit Ziel und kurzer Zusammenfassung (ca.-Werte); im Schutzfall nur der ruhige Titel.
    private func headerCard(_ head: Z2ProfileHeader.Model) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Text(T(head.labelKey))
                .font(.footnote.weight(.semibold))
                .textCase(.uppercase)
                .foregroundStyle(style.secondaryText.color)
                .accessibilityAddTraits(.isHeader)
            if let goalKey = head.goalKey {
                Text(T(goalKey))
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let summary = head.summary {
                Text(Z2ProfileHeader.summaryText(summary))
                    .font(.footnote)
                    .foregroundStyle(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(Z2ProfileHeader.spokenText(summary))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }

    /// Die Auswahl im Sprach-Menü: wie das iPhone oder eine der acht Sprachen.
    @ViewBuilder
    private var languageChoices: some View {
        let chosen: String? = AppLanguage.chosen()
        Button {
            appLanguageCode = ""
        } label: {
            if chosen == nil { Label(T("gp357.language.system"), systemImage: "checkmark") } else { Text(T("gp357.language.system")) }
        }
        ForEach(AppLanguage.available(), id: \.self) { code in
            Button {
                appLanguageCode = code
            } label: {
                if chosen == code {
                    Label(AppLanguage.ownName(code), systemImage: "checkmark")
                } else {
                    Text(AppLanguage.ownName(code))
                }
            }
        }
    }

    /// GP-0099 (D269): Zeile „Sprache“ mit der aktuellen App-Sprache (Stufe 2).
    /// GP-0357 (Inhaber 14.12.): wählt die Sprache direkt in der App, „Wie das iPhone“ oder eine der mitgelieferten Sprachen
    /// im eigenen Namen; wirkt sofort (`AppLanguage`, `.appLanguageRoot()`).
    @ViewBuilder
    private var languageCard: some View {
        let name: String = Z2LanguageRow.currentName()
        Menu {
            languageChoices
        } label: {
            HStack(spacing: style.spacing.m) {
                Image(systemName: "globe")
                    .font(.body.weight(.regular))
                    .foregroundStyle(style.kcalAccent.color)
                    .z2IconSlot(28)
                VStack(alignment: .leading, spacing: style.spacing.xs) {
                    Text(T("ns.language"))
                        .font(.body.weight(.semibold))
                        .foregroundStyle(style.primaryText.color)
                    Text(name)
                        .font(.footnote)
                        .foregroundStyle(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: style.spacing.s)
                Image(systemName: "chevron.up.chevron.down")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(style.secondaryText.color)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .surfaceCard()
        .accessibilityLabel(T("gp99.language.spoken", name))
        .accessibilityHint(T("gp357.language.hint"))
    }

    /// GP-0132: Zusatzzeile (gleicher Aufbau wie `rowCard`). Mail-Zeilen öffnen nur die Mail-App (Pfeil nach außen).
    private func extraCard(_ extra: Z2ProfileExtras.Extra) -> some View {
        Button {
            openExtra(extra)
        } label: {
            HStack(spacing: style.spacing.m) {
                Image(systemName: extra.symbol)
                    .font(.body.weight(.regular))
                    .foregroundStyle(style.kcalAccent.color)
                    .z2IconSlot(28)
                VStack(alignment: .leading, spacing: style.spacing.xs) {
                    Text(T(extra.titleKey))
                        .font(.body.weight(.semibold))
                        .foregroundStyle(style.primaryText.color)
                    Text(T(extra.purposeKey))
                        .font(.footnote)
                        .foregroundStyle(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: style.spacing.s)
                Image(systemName: extra.opensMail ? "arrow.up.forward" : "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(style.secondaryText.color)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .surfaceCard()
        .accessibilityLabel(T(extra.titleKey))
        .accessibilityHint(T(extra.purposeKey))
    }

    private func openExtra(_ extra: Z2ProfileExtras.Extra) {
        switch extra {
        case .weightHistory: showWeightLog = true
        case .rings, .report: steps.push(extra)
        case .featureRequest: if let url = FeatureSuggestion.mailURL() { openURL(url) }
        case .supportMail: if let url = SupportMail.mailURL() { openURL(url) }
        }
    }

    @ViewBuilder
    private func extraDestination(_ extra: Z2ProfileExtras.Extra) -> some View {
        switch extra {
        case .rings: NewRingsExplainedView()
        case .report: Z2SummaryReportView()
        case .weightHistory, .featureRequest, .supportMail: EmptyView()
        }
    }

    /// Nr. 20: eigener Datenkarten-Text `gp26.dataCard.body` (alle Datenflüsse laut Datenblatt; `priv9.sentence` bleibt die Begrüßung).
    private var dataCard: some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Text(T("gp26.dataCard.title"))
                .font(.body.weight(.semibold))
                .foregroundStyle(style.primaryText.color)
            Text(T("gp26.dataCard.body"))
                .font(.footnote)
                .foregroundStyle(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }

    private func rowCard(_ row: NewProfileRows.Row, titleKey: String? = nil) -> some View {
        let destructive: Bool = row == .deleteAll
        let title: String = T(titleKey ?? Z2ProfileOrder.titleKey(row))
        return Button {
            if row == .deleteAll { confirmDelete = true } else { steps.push(row) }
        } label: {
            HStack(spacing: style.spacing.m) {
                Image(systemName: stage2 ? row.stage2Symbol : row.symbol)
                    .font(stage2 ? .body.weight(.regular) : .body)
                    .foregroundStyle(destructive ? (stage2 ? style.destructiveText.color : Color.red) : (stage2 ? style.kcalAccent.color : style.secondaryText.color))
                    .z2IconSlot(28)
                VStack(alignment: .leading, spacing: style.spacing.xs) {
                    Text(title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(destructive ? (stage2 ? style.destructiveText.color : Color.red) : style.primaryText.color)
                    Text(T(row.purposeKey))
                        .font(.footnote)
                        .foregroundStyle(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: style.spacing.s)
                if !destructive {
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(style.secondaryText.color)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .surfaceCard()
        .accessibilityLabel(title)
        .accessibilityHint(T(row.purposeKey))
    }

    private func destinationView(_ row: NewProfileRows.Row) -> some View {
        // GP-0300: eigener Ziel-Bildschirm mit Sollbereich (nur mit Schalter, bis Niels die Grenzen bestätigt).
        // GP-0310 (D227): im Schutzfall und bei „wenige Zahlen“ der bisherige ruhige Weg, keine Bedarfs- und Bereichszahlen.
        if row == .goals, Z2TargetRange.isOn(), !gate.numberFree {
            return AnyView(Z2GoalRangeView())
        }
        return AnyView(destinationBody(row))
    }

    @ViewBuilder
    private func destinationBody(_ row: NewProfileRows.Row) -> some View {
        switch row.destination {
        case .page(let page):
            SettingsDestination(page: page, anchor: nil)
        case .pages(let pages):
            NewProfileSubpage(title: T(Z2ProfileOrder.titleKey(row)), pages: pages, showsLanguage: row == .settings)
        case .subscription:
            NewProfileSubscriptionPage()
        case .legal:
            NewProfileLegalPage()
        case .personalData:
            NewPersonalDataView()
        case .deleteAll:
            EmptyView()
        }
    }

    /// Derselbe Löschweg wie in „App und Daten“, danach beginnt der Fragebogen neu (wie `CoreSettingsView`).
    private func deleteEverything() {
        AppDataScreen.deleteAllData(context: context, planStore: planStore, badges: badges)
        core.resetOnboarding()
    }
}

// MARK: - Unterseiten (nur Listen vorhandener Seiten)

/// Kurze Liste vorhandener Seiten, z. B. „Ziel und Tempo“ und „Tagesziele“.
struct NewProfileSubpage: View {
    let title: String
    let pages: [SettingsPage]
    /// D43: Zeile „Sprache“ (Leitbild Nr. 95). Öffnet die iPhone-Einstellungen dieser App, dort gibt es die Sprache je App.
    var showsLanguage: Bool = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        List {
            ForEach(pages) { page in
                NavigationLink {
                    SettingsDestination(page: page, anchor: nil)
                } label: {
                    // D107 (GP-0007): Die Export-Zeile sagt vorab, was in der Datei steht.
                    if page == .export {
                        ExportPreviewRow(page: page)
                    } else {
                        PurposeRow(title: page.title, purpose: page.purpose, systemImage: page.symbol)
                    }
                }
            }
            // GP-0190: Zustimmung zur KI-Auswertung zurücknehmen (unter Daten), nur Stufe 2.
            if Z2ConsentLink.shows(pages: pages, on: Z2ConsentLink.isOn()) {
                Z2ConsentSection()
            }
            // GP-0194: alle übrigen Einstellungen der alten Oberfläche, eine Ebene tiefer (nur Stufe 2).
            if showsLanguage, Z2MoreSettings.isOn() {
                NavigationLink(value: PageStep.moreSettings) {
                    PurposeRow(title: T("gp194.title"), purpose: T("gp194.d"), systemImage: "slider.horizontal.3")
                }
            }
            // GP-0174: zahlenarme Ansicht (E-31) als eigene Zeile, nur Stufe 2 (vorher ohne Weg in der neuen Oberfläche).
            if showsLanguage, Z2FewNumbersLink.isOn() {
                NavigationLink {
                    SettingsDestination(page: Z2FewNumbersLink.page, anchor: nil)
                } label: {
                    PurposeRow(title: Z2FewNumbersLink.page.title, purpose: Z2FewNumbersLink.page.purpose,
                               systemImage: Z2FewNumbersLink.page.symbol)
                }
            }
            if showsLanguage, let url = URL(string: UIApplication.openSettingsURLString) {
                Button {
                    openURL(url)
                } label: {
                    PurposeRow(title: T("ns.language"), purpose: T("ns.language.d"), systemImage: "globe")
                }
                .buttonStyle(.plain)
            }
            // GP-0132 (Nr. 94): Live-Aktivität; zeigt sich nur in Stufe 2, nie im Schutzfall, nie zahlenarm.
            if showsLanguage {
                Z2LiveActivitySection()
            }
            // GP-0063 (D233): Erscheinungsbild nur in der neuen Oberfläche mit Stufe 2.
            if showsLanguage, Z2Appearance.isActive() {
                Z2AppearancePicker()
            }
            // GP-0132 (Nr. 94): Übertrag übriger Kalorien; zeigt sich nur in Stufe 2 und nie im Schutzfall.
            if showsLanguage {
                Z2RolloverSection()
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// D107 (GP-0007): Zeile „Export“ mit Vorschau, was die Datei enthält (`ExportPreview`, aus der Datei selbst gelesen).
/// Nur Anzeige: nichts wird gesendet oder gespeichert. Sind Zahlen gerade ausgeblendet (Schutz, zahlenarm), ohne Anzahl.
private struct ExportPreviewRow: View {
    let page: SettingsPage
    @Query(sort: \Meal.date) private var meals: [Meal]
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers

    var body: some View {
        let gate = GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
        let preview = ExportPreview.make(meals: meals, weights: weights)
        PurposeRow(title: page.title,
                   purpose: preview.text(showCounts: ProtectionGate.showsNumbers(.shareExport, gate)),
                   systemImage: page.symbol)
    }
}

/// Abo: Übersicht und Gutschein aus `PremiumSubscriptionSection`, dazu Kaufen, Wiederherstellen und Verwalten.
private struct NewProfileSubscriptionPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @State private var showManage = false
    @State private var restoring = false
    @State private var restoreNote: String?

    var body: some View {
        let access: Bool = PremiumGate.hasAccess(core)
        let hints: Bool = PremiumGate.showsPurchaseHints(GateState.current(plan: planStore.plan))
        List {
            PremiumSubscriptionSection()
            Section {
                if !access && hints {
                    Button(T("np13.sub.get")) { Z2PaywallDoor.shared.open(core) }
                }
                Button {
                    restore()
                } label: {
                    HStack {
                        Text(restoring ? T("own4.restore.purchases.busy") : T("np13.sub.restore"))
                        if restoring { Spacer(); ProgressView() }
                    }
                }
                .disabled(restoring)
                if let restoreNote {
                    Text(restoreNote)
                        .font(.footnote)
                        .foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button(T("np13.sub.manage")) { showManage = true }
            } footer: {
                Text(T("np13.sub.footer"))
            }
        }
        .manageSubscriptionsSheet(isPresented: $showManage)
        .navigationTitle(T("np13.row.subscription"))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// GP-0372: sagt, was herauskam (gefunden, nichts gefunden, App Store nicht erreichbar). Vorher blieb der Tipp stumm.
    private func restore() {
        restoring = true
        restoreNote = nil
        Task { @MainActor in
            let outcome: Purchases.RestoreOutcome = await core.purchases.restorePurchases()
            restoring = false
            restoreNote = Z2RestoreNote.key(outcome).map { T($0) }
        }
    }
}

/// GP-0372: Text zum Ausgang von „Käufe wiederherstellen“. „Keine Käufe gefunden“ nur, wenn Apple wirklich geantwortet hat.
enum Z2RestoreNote {
    static func key(_ outcome: Purchases.RestoreOutcome) -> String? {
        switch outcome {
        case .restored: return "own4.restore.purchases.ok"
        case .notFound: return "own4.restore.purchases.none"
        case .unreachable: return "gp372.restore.unreachable"
        case .cancelled: return nil
        }
    }
}

/// Rechtliches: Datenschutz, Nutzungsbedingungen und die Quellenliste (mit den Quellen der Zahlen).
private struct NewProfileLegalPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL

    var body: some View {
        List {
            Section {
                Button(T("np13.legal.privacy")) { openURL(core.config.legal.privacy) }
                Button(T("np13.legal.terms")) { openURL(core.config.legal.terms) }
                // GP-0355 (G24, I31): ab Werk steht „Quellen und Methoden“ im Profil unter „Sonstiges“.
                if !Z2ProfileTen.isOn() {
                    NavigationLink {
                        SettingsDestination(page: .sources, anchor: nil)
                    } label: {
                        Text(T("np13.legal.sources"))
                    }
                }
                // GP-0134 (Nr. 43): kurze Seite „So rechnet GainPlate“, nur Stufe 2.
                if Z2Science.isOn() {
                    NavigationLink {
                        Z2SciencePage()
                    } label: {
                        Text(T("z2.science.row"))
                    }
                    .accessibilityHint(T("z2.science.row.hint"))
                }
            }
        }
        .navigationTitle(T("np13.row.legal"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
