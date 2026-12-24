import SwiftUI
import SwiftData
import StoreKit
import UniformTypeIdentifiers
import PhotoCore

/// Profil „Ich“: oben das Ziel, darunter Gruppen wie in den iPhone-Einstellungen: Werte, Anzeige, Erinnerungen, Bericht,
/// Sprache, Daten (sichern und einlesen), Löschen, Abo, Quellen, Über. Eigene Ansicht statt `CoreSettingsView`, weil
/// Calendula nichts überträgt und dessen Datenschutz-Block von Fotos spricht.
struct MeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(CycleStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @AppStorage(AppLanguageChoice.storageKey) private var language = AppLanguageChoice.system.rawValue
    @State private var showManage = false
    @State private var showReport = false
    @State private var confirmDelete = false
    @State private var restoreNote: String?
    @State private var isRestoring = false
    @State private var shared: SharedFile?
    @State private var showImport = false
    @State private var importNote: String?

    private var settings: CycleSettings { store.settings }

    private var spans: [PeriodSpan] { Diary.periodSpans(logs) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    header
                    goalGroup
                    cycleGroup
                    displayGroup
                    reminderGroup
                    reportGroup
                    languageGroup
                    dataGroup
                    deleteGroup
                    accountGroup
                    sourcesGroup
                    aboutGroup
                }
                .padding(.horizontal, 16)
                .padding(.bottom, Leicht.pageBottom)
            }
            .appBackground()
            .coversStatusBar()
            .toolbar(.hidden, for: .navigationBar)
            .manageSubscriptionsSheet(isPresented: $showManage)
            .sheet(isPresented: $showReport) { ReportSheet(values: logs.map(\.value)) }
            .sheet(item: $shared, onDismiss: { SharedFile.removeAll() }) { file in
                ShareSheet(items: [file.url])
                    .ignoresSafeArea()
                    .presentationDetents([.medium, .large])
            }
            .fileImporter(isPresented: $showImport, allowedContentTypes: [.commaSeparatedText, .plainText]) { result in
                importNote = readBackup(result)
            }
            .confirmationDialog(T("me.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("me.delete"), role: .destructive) {
                    store.eraseEverything(in: context, core: core, badges: badges)
                }
                Button(T("common.cancel"), role: .cancel) {}
            }
        }
    }

    // MARK: Kopf

    private var header: some View {
        Text(T("tab.me"))
            .font(Typo.title)
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .accessibilityAddTraits(.isHeader)
            .padding(.horizontal, 4)
            .padding(.top, PremiumMetrics.tight)
    }

    // MARK: Ziel (Kopf-Karte)

    /// Dieselben Namen wie im Fragebogen: „Zyklus verfolgen“ / „Kinderwunsch“ (Blindtest v13: „Zyklus“ allein ist kein
    /// Ziel). Eine Zeile je Feld, ohne Verkleinern; passen beide nicht nebeneinander, stehen sie untereinander.
    private func goalTitle(_ goal: CycleSettings.Goal) -> String {
        goal == .conceive ? T("q.goal.conceive") : T("q.goal.track")
    }

    /// Ziel als Frage „Wofür nutzt du Calendula?“ mit der Ringelblume davor (Blindtest v13: Kalender-Symbol und „Mein
    /// Ziel“ sagten wenig) und zwei gleich breiten Feldern als Umschalter (Blindtest v6).
    private var goalGroup: some View {
        Card(spacing: 14) {
            HStack(spacing: 12) {
                CalendulaMark(size: 24)
                    .frame(width: 26, height: 26)
                // Das gewählte Ziel steht nur einmal: als markierter Knopf darunter (Blindtest v4, Ich 1).
                Text(T("me.goal"))
                    .font(Typo.sheetTitle)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
            }
            // Nebeneinander, gleich breit und gleich hoch: je eine Zeile ohne Haken. Gewählt wie ein Segment getönt mit Koralle-
            // Rand 1,5 pt (Blindtest v24: Auswahl nicht nur an der Farbe) und Koralle-Schrift, nicht voll gefüllt
            // (Blindtest v10: sah aus wie zwei Aktionsknöpfe).
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { goalChips }
                VStack(spacing: 10) { goalChips }
            }
        }
    }

    private var goalChips: some View {
        ForEach(CycleSettings.Goal.allCases, id: \.self) { goal in
            ChoiceChip(title: goalTitle(goal), isOn: settings.goal == goal, fills: true, singleLine: true) { store.settings.goal = goal }
        }
    }

    // MARK: Zyklus

    private var cycleGroup: some View {
        @Bindable var store = store
        let f = store.forecast(spans)
        let cycles = Array(CycleMath.cycleLengths(spans).suffix(CycleMath.maxCyclesForAverage)).count
        let periods = min(CycleMath.periodLengths(spans, today: store.today).count, CycleMath.maxCyclesForAverage)
        // Abschnitt „Deine Werte“ (Blindtest v12: „Zyklus“ doppelte das Ziel-Feld „Zyklus verfolgen“; v14: „Längen“ klang
        // technisch). Die Zeilen sind nur dann bedienbar, wenn der Wert selbst gesetzt ist; dann
        // stehen [−][+] daneben. Berechnete Zeilen sind reine Anzeige, daher kein Pfeil; der Fußtext sagt dann nicht mehr
        // „sonst gilt deine Angabe“ (legte Bearbeiten nahe), sondern nur, woher die Werte kommen.
        let footer: String? = {
            if cycles > 0, periods > 0 { return T("me.calc.note.all") }
            return (cycles > 0 || periods > 0) ? T("me.calc.note") : nil
        }()
        return MeGroup(T("me.lengths"), footer: footer) {
            lengthRow(T("me.cycle.value", f.cycleLength), systemImage: "arrow.triangle.2.circlepath",
                      source: cycles == 1 ? T("me.calc.cycles.one") : cycles > 0 ? T("me.calc.cycles", cycles) : T("me.calc.own"),
                      value: cycles > 0 ? nil : $store.settings.usualCycle, range: 21...45)
            MeDivider()
            lengthRow(T("me.period.value", f.periodLength), systemImage: "drop",
                      source: periods == 1 ? T("me.calc.periods.one") : periods > 0 ? T("me.calc.periods", periods) : T("me.calc.own"),
                      value: periods > 0 ? nil : $store.settings.usualPeriod, range: 2...10)
            if settings.paused {
                MeDivider()
                Button { store.settings.paused = false } label: {
                    LineButtonLabel(title: T("paused.resume"))
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// „Zyklus: 28 Tage“ mit Herkunft („berechnet aus 6 Zyklen“ oder „selbst gesetzt“). Nur selbst gesetzte Werte haben
    /// [−][+] (44 pt); berechnete kommen aus den Einträgen.
    private func lengthRow(_ title: String, systemImage: String, source: String, value: Binding<Int>?,
                           range: ClosedRange<Int>) -> some View {
        HStack(spacing: 14) {
            LineIcon(systemImage: systemImage, color: Palette.mute)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Typo.body)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(source)
                    .font(Typo.note)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let value {
                stepButton("−", label: T("me.less"), enabled: value.wrappedValue > range.lowerBound) { value.wrappedValue -= 1 }
                stepButton("+", label: T("me.more"), enabled: value.wrappedValue < range.upperBound) { value.wrappedValue += 1 }
            }
        }
        .padding(.vertical, 8)
        .frame(minHeight: 48)
        .accessibilityElement(children: value == nil ? .combine : .contain)
    }

    private func stepButton(_ symbol: String, label: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol == "+" ? "plus" : "minus")
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44)
                .background(Palette.inset, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.35)
        .accessibilityLabel(label)
    }

    // MARK: Anzeige

    @ViewBuilder private var displayGroup: some View {
        if FertileWindow.enabled {
            let byPill = store.hidesFertileForPill(logs)
            MeGroup(T("me.display"), footer: byPill ? T("fertile.pill") : T("me.display.note")) {
                MeToggle(title: T("me.showFertile"), systemImage: "eye",
                         isOn: Binding(get: { settings.showFertile }, set: { store.settings.showFertile = $0 }))
            }
        }
    }

    // MARK: Erinnerungen

    private var reminderGroup: some View {
        let plan = store.plan
        let isBlocked = plan.isAnyOn && !store.notificationsAllowed
        return MeGroup(T("me.reminders"), footer: settings.paused ? T("me.reminders.paused") : T("me.reminders.footer")) {
            MeToggle(title: T("me.rem.period"), systemImage: "drop", isOn: reminder(\.periodSoon))
            if FertileWindow.enabled, settings.showFertile, !store.hidesFertileForPill(logs) {
                MeDivider()
                MeToggle(title: T("me.rem.fertile"), systemImage: "diamond", isOn: reminder(\.fertile))
            }
            MeDivider()
            MeToggle(title: T("me.rem.pill"), systemImage: "pills", isOn: reminder(\.pill))
            if plan.pill {
                MeDivider()
                timePicker
                    .font(Typo.body)
                    .foregroundStyle(Palette.ink)
                    .tint(Palette.coralText)
                    .frame(minHeight: 48)
            }
            if plan.isAnyOn {
                MeDivider()
                MeToggle(title: T("me.rem.discreet"), detail: T("me.rem.discreet.d"), systemImage: "eye.slash",
                         isOn: Binding(get: { store.plan.discreet }, set: { store.plan.discreet = $0 }))
            }
            if isBlocked {
                MeDivider()
                Button {
                    if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
                } label: {
                    MeRowLabel(title: T("me.rem.blocked"), value: nil, detail: T("me.rem.blocked.d"), systemImage: "bell.slash",
                               color: Palette.coralText)
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Schalter einer Erinnerung. Beim Einschalten fragt das iPhone nach der Erlaubnis; geplant wird in `RootView`.
    private func reminder(_ path: WritableKeyPath<ReminderPlan, Bool>) -> Binding<Bool> {
        Binding(get: { store.plan[keyPath: path] }, set: { isOn in
            store.plan[keyPath: path] = isOn
            if isOn { Task { _ = await store.askForPermission() } }
        })
    }

    // MARK: Bericht

    private var reportGroup: some View {
        MeGroup(T("me.report")) {
            Button { showReport = true } label: { MeRowLabel(title: T("hist.report"), value: "PDF", systemImage: "doc.text") }
                .buttonStyle(.plain)
                .disabled(spans.isEmpty)
                .opacity(spans.isEmpty ? 0.6 : 1)
        }
    }

    // MARK: Sprache

    private var languageGroup: some View {
        MeGroup(T("me.language")) {
            HStack(spacing: 14) {
                LineIcon(systemImage: "globe", color: Palette.mute)
                Text(T("me.language"))
                    .font(Typo.body)
                    .foregroundStyle(Palette.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Picker(T("me.language"), selection: $language) {
                    ForEach(AppLanguageChoice.allCases) { Text($0.nativeName).tag($0.rawValue) }
                }
                .labelsHidden()
                .pickerStyle(.menu)
                .tint(Palette.mute)
            }
            .frame(minHeight: 48)
        }
    }

    // MARK: Daten

    /// Sichern und einlesen; Löschen getrennt darunter.
    private var dataGroup: some View {
        MeGroup(T("me.data"), footer: importNote ?? T("me.backup.note")) {
            Button {
                shared = SharedFile.make(Data(CycleReport.csv(logs: logs.map(\.value)).utf8), name: T("report.file.csv"))
            } label: {
                MeRowLabel(title: T("me.backup"), value: "CSV", systemImage: "square.and.arrow.up")
            }
            .buttonStyle(.plain)
            .disabled(logs.isEmpty)
            .opacity(logs.isEmpty ? 0.6 : 1)
            MeDivider()
            Button {
                importNote = nil
                showImport = true
            } label: {
                MeRowLabel(title: T("me.import"), value: nil, systemImage: "square.and.arrow.down")
            }
            .buttonStyle(.plain)
        }
    }

    /// Gewählte Datei lesen und neue Tage übernehmen. Rückgabe: Satz für die Nutzerin.
    private func readBackup(_ result: Result<URL, Error>) -> String? {
        guard case .success(let url) = result else { return T("me.import.failed") }
        let isScoped = url.startAccessingSecurityScopedResource()
        defer { if isScoped { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url),
              let days = CycleReport.values(csv: String(decoding: data, as: UTF8.self), today: store.today) else {
            return T("me.import.failed")
        }
        let added = Diary.importDays(days, today: store.today, in: context)
        Haptics.success()
        switch added {
        case 0: return T("me.import.none")
        case 1: return T("me.import.one")
        default: return T("me.import.done", added)
        }
    }

    private var deleteGroup: some View {
        MeGroup(nil, footer: T("me.delete.note")) {
            Button { confirmDelete = true } label: {
                MeRowLabel(title: T("me.delete"), value: nil, systemImage: "trash", color: Palette.coralText,
                           iconColor: Palette.coralText, chevron: false)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: Abo

    private var accountGroup: some View {
        MeGroup(T("me.account")) {
            if core.purchases.hasAccess {
                Text(T("me.premium.active"))
                    .font(Typo.bodyStrong)
                    .foregroundStyle(Palette.ink)
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            } else {
                Button { core.isPaywallPresented = true } label: {
                    MeRowLabel(title: T("me.premium.get"), value: nil, color: Palette.coralText)
                }
                .buttonStyle(.plain)
            }
            MeDivider()
            Button { showManage = true } label: { MeRowLabel(title: T("me.manage"), value: nil) }
                .buttonStyle(.plain)
            MeDivider()
            Button {
                restoreNote = nil
                isRestoring = true
                Task {
                    let outcome = await core.purchases.restorePurchases()
                    isRestoring = false
                    restoreNote = restoreText(outcome)
                }
            } label: { MeRowLabel(title: T("me.restore"), value: nil) }
                .buttonStyle(.plain)
                .disabled(isRestoring)
            if let restoreNote {
                Text(restoreNote)
                    .font(Typo.note)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 12)
            }
        }
    }

    /// Abgebrochen: kein Satz. Nicht erreichbar heißt nicht „kein Kauf“.
    private func restoreText(_ outcome: Purchases.RestoreOutcome) -> String? {
        switch outcome {
        case .restored: return T("me.restore.ok")
        case .notFound: return T("me.restore.none")
        case .unreachable: return T("me.restore.unreachable")
        case .cancelled: return nil
        }
    }

    // MARK: Quellen

    /// Woher die Aussagen und Rechenregeln stammen (Apple-Regel 1.4.1).
    private var sourcesGroup: some View {
        MeGroup(T("me.sources"), footer: T("me.sources.note")) {
            ForEach(Array(HealthSource.all.enumerated()), id: \.offset) { index, source in
                if index > 0 { MeDivider() }
                Button { openURL(source.url) } label: {
                    MeRowLabel(title: source.publisher, value: nil, detail: source.title)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: Über

    private var aboutGroup: some View {
        MeGroup(T("me.about"), footer: T("me.about.note")) {
            HStack(alignment: .firstTextBaseline, spacing: 14) {
                LineIcon(systemImage: "lock", color: Palette.mute)
                Text(T("me.privacy.short"))
                    .font(Typo.body)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 12)
            MeDivider()
            Button { openURL(core.config.legal.privacy) } label: { MeRowLabel(title: T("me.privacy.link"), value: nil) }
                .buttonStyle(.plain)
            MeDivider()
            Button { openURL(core.config.legal.terms) } label: { MeRowLabel(title: T("me.terms"), value: nil) }
                .buttonStyle(.plain)
            if let support = core.config.legal.support {
                MeDivider()
                Button { openURL(support) } label: { MeRowLabel(title: T("me.support"), value: nil) }
                    .buttonStyle(.plain)
            }
        }
    }

    // MARK: Hilfen

    private var timePicker: some View {
        DatePicker(T("me.rem.pill.time"), selection: Binding(
            get: {
                Calendar.current.date(bySettingHour: store.plan.pillHour, minute: store.plan.pillMinute, second: 0, of: .now) ?? .now
            },
            set: { date in
                let c = Calendar.current.dateComponents([.hour, .minute], from: date)
                var plan = store.plan
                plan.pillHour = c.hour ?? 20
                plan.pillMinute = c.minute ?? 0
                store.plan = plan
            }), displayedComponents: .hourAndMinute)
    }
}

/// Öffentliche Gesundheitsseiten, auf die sich die Texte und Rechenregeln stützen (gelesen im Dezember 2026).
struct HealthSource {
    let publisher: String
    let title: String
    let url: URL

    static var all: [HealthSource] { [
        HealthSource(publisher: "gesundheit.gv.at", title: T("source.cycle"),
                     url: URL(string: "https://www.gesundheit.gv.at/leben/frauengesundheit/weiblicher-zyklus.html")!),
        HealthSource(publisher: "NHS", title: T("source.fertile"),
                     url: URL(string: "https://www.nhs.uk/conditions/periods/fertility-in-the-menstrual-cycle/")!),
        HealthSource(publisher: "NHS", title: T("source.late"),
                     url: URL(string: "https://www.nhs.uk/symptoms/missed-or-late-periods/")!),
        HealthSource(publisher: "NHS", title: T("source.irregular"),
                     url: URL(string: "https://www.nhs.uk/symptoms/irregular-periods/")!)
    ] }
}

// MARK: Bausteine der gruppierten Liste

/// Eine Gruppe wie in den iPhone-Einstellungen: kleine Überschrift in normaler Schreibung, weiße Karte (Radius 20,
/// sehr leichter Schatten), Zeilen durch feine Linien getrennt, Fußnote darunter.
struct MeGroup<Content: View>: View {
    let title: String?
    let footer: String?
    let content: Content

    init(_ title: String?, footer: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.footer = footer
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title {
                Text(title)
                    .font(Typo.kicker)
                    .foregroundStyle(Palette.mute)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.horizontal, 4)
            }
            VStack(alignment: .leading, spacing: 0) { content }
                .padding(.horizontal, 16)
                .cardStyle(padding: 0)
            if let footer {
                Text(footer)
                    .font(Typo.note)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 4)
            }
        }
    }
}

/// Trennlinie zwischen zwei Zeilen einer Gruppe.
struct MeDivider: View {
    var body: some View {
        Hairline()
    }
}

/// Schalter-Zeile mit feinem Symbol, optional mit einer erklärenden Zeile.
struct MeToggle: View {
    let title: String
    var detail: String? = nil
    let systemImage: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            HStack(spacing: 14) {
                LineIcon(systemImage: systemImage, color: Palette.mute)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(Typo.body)
                        .foregroundStyle(Palette.ink)
                    if let detail {
                        Text(detail)
                            .font(Typo.note)
                            .foregroundStyle(Palette.mute)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .tint(Palette.action)
        .padding(.vertical, 6)
        .frame(minHeight: 48)
    }
}
