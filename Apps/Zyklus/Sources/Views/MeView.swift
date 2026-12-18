import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Profil „Ich“ (Entwürfe v3, Ich-a, Abstimmung Einbau Nr. 5, Blindtest 15.12.2026): oben das Ziel als Kopf-Karte,
/// darunter Gruppen wie in den iPhone-Einstellungen als weiße Karten mit einer Symbolfamilie (feine SF Symbols, je
/// Bedeutung ein Symbol) – Längen, Anzeige, Erinnerungen, Bericht, Sprache, Daten, Abo, Über. Erklärtexte je eine
/// kurze Zeile.
/// „Sichern/Übertragen“ steht getrennt von „Alle Daten löschen“ (mit Rückfrage). Zyklus- und Periodenlänge als eigene Zeilen, jeweils mit „berechnet“ oder „selbst gesetzt“.
/// Eigene Ansicht statt `CoreSettingsView`, weil dessen Datenschutz-Block von Fotos und KI spricht – Calendula
/// überträgt nichts.
struct MeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var settings = CycleSettings.load()
    @State private var plan = ReminderPlan.load()
    @AppStorage(AppLanguageChoice.storageKey) private var language = AppLanguageChoice.system.rawValue
    @State private var showManage = false
    @State private var showReport = false
    @State private var confirmDelete = false
    @State private var restoreNote: String?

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
                    aboutGroup
                }
                .padding(.horizontal, 16)
                .padding(.bottom, Leicht.pageBottom)
            }
            .fadesAboveTabBar()
            .appBackground()
            .toolbar(.hidden, for: .navigationBar)
            .manageSubscriptionsSheet(isPresented: $showManage)
            .sheet(isPresented: $showReport) { ReportSheet(values: logs.map(\.value)) }
            .onChange(of: settings) { _, s in
                s.save()
                reschedule()
            }
            .onChange(of: plan) { _, p in
                p.save()
                reschedule()
            }
            .confirmationDialog(T("me.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("me.delete"), role: .destructive) {
                    Diary.deleteAll(in: context)
                    Reminders.cancel(ReminderPlan.ids)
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
            // Nebeneinander, gleich breit und gleich hoch: je eine Zeile ohne Haken. Gewählt wie ein Segment getönt mit orangem
            // Rand und oranger Schrift, nicht voll gefüllt (Blindtest v10: sah aus wie zwei Aktionsknöpfe).
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { goalChips }
                VStack(spacing: 10) { goalChips }
            }
        }
    }

    private var goalChips: some View {
        ForEach(CycleSettings.Goal.allCases, id: \.self) { goal in
            ChoiceChip(title: goalTitle(goal), isOn: settings.goal == goal, fills: true, singleLine: true) { settings.goal = goal }
        }
    }

    // MARK: Zyklus

    private var forecast: Forecast {
        CycleMath.forecast(periods: spans, today: .now, usualCycle: settings.usualCycle, usualPeriod: settings.usualPeriod)
    }

    private var cycleGroup: some View {
        let f = forecast
        let cycles = Array(CycleMath.cycleLengths(spans).suffix(CycleMath.maxCyclesForAverage)).count
        let periods = min(spans.filter { $0.start <= CycleMath.day(.now) }.count, CycleMath.maxCyclesForAverage)
        // Abschnitt „Längen“ statt „Zyklus“ (Blindtest v12: direkt unter dem Ziel-Feld „Zyklus“ stand die Überschrift
        // „Zyklus“ – ein Wort, zwei Bedeutungen). Die Zeilen sind nur dann bedienbar, wenn der Wert selbst gesetzt ist; dann
        // stehen [−][+] daneben. Berechnete Zeilen sind reine Anzeige, daher kein Pfeil; der Fußtext sagt dann nicht mehr
        // „sonst gilt deine Angabe“ (legte Bearbeiten nahe), sondern nur, woher die Werte kommen.
        let footer: String? = {
            if cycles > 0, periods > 0 { return T("me.calc.note.all") }
            return (cycles > 0 || periods > 0) ? T("me.calc.note") : nil
        }()
        return MeGroup(T("me.lengths"), footer: footer) {
            lengthRow(T("me.cycle.value", f.cycleLength), systemImage: "arrow.triangle.2.circlepath",
                      source: cycles > 0 ? T("me.calc.cycles", cycles) : T("me.calc.own"),
                      value: cycles > 0 ? nil : $settings.usualCycle, range: 21...45)
            MeDivider()
            lengthRow(T("me.period.value", f.periodLength), systemImage: "drop",
                      source: periods > 0 ? T("me.calc.periods", periods) : T("me.calc.own"),
                      value: periods > 0 ? nil : $settings.usualPeriod, range: 2...10)
            if settings.paused {
                MeDivider()
                Button { settings.paused = false } label: {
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
            MeGroup(T("me.display"), footer: T("me.display.note")) {
                Toggle(isOn: $settings.showFertile) {
                    HStack(spacing: 14) {
                        LineIcon(systemImage: "eye", color: Palette.mute)
                        Text(T("me.showFertile")).font(Typo.body).foregroundStyle(Palette.ink)
                    }
                }
                .tint(Palette.action)
                .frame(minHeight: 48)
            }
        }
    }

    // MARK: Erinnerungen

    private var reminderGroup: some View {
        MeGroup(T("me.reminders"), footer: T("me.reminders.footer")) {
            MeToggle(title: T("me.rem.period"), systemImage: "drop", isOn: $plan.periodSoon)
            if FertileWindow.enabled, settings.showFertile {
                MeDivider()
                // Zeichen der App für fruchtbare Tage (blaues Band mit Raute) statt Blatt (Blindtest v13).
                MeToggle(title: T("me.rem.fertile"), systemImage: nil, isOn: $plan.fertile)
            }
            MeDivider()
            MeToggle(title: T("me.rem.pill"), systemImage: "pills", isOn: $plan.pill)
            if plan.pill {
                MeDivider()
                timePicker(T("me.rem.pill.time"), hour: $plan.pillHour, minute: $plan.pillMinute)
                    .font(Typo.body)
                    .foregroundStyle(Palette.ink)
                    .tint(Palette.marigoldText)
                    .frame(minHeight: 48)
            }
        }
    }

    // MARK: Bericht

    private var reportGroup: some View {
        MeGroup(T("me.report")) {
            Button { showReport = true } label: { MeRowLabel(title: T("hist.report"), value: "PDF", systemImage: "doc.text") }
                .buttonStyle(.plain)
                .disabled(logs.isEmpty)
                .opacity(logs.isEmpty ? 0.45 : 1)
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

    /// Sichern/Übertragen als eigene Gruppe; Löschen getrennt darunter (Abstimmung Einbau Nr. 5).
    private var dataGroup: some View {
        MeGroup(T("me.data"), footer: T("me.backup.note")) {
            ShareLink(item: CycleReport.file(Data(CycleReport.csv(logs: logs.map(\.value)).utf8), name: T("report.file.csv"))) {
                MeRowLabel(title: T("me.backup"), value: "CSV", systemImage: "square.and.arrow.up")
            }
            .buttonStyle(.plain)
            MeDivider()
            Text(T("me.health.later"))
                .font(Typo.note)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        }
    }

    private var deleteGroup: some View {
        MeGroup(nil, footer: T("me.delete.note")) {
            Button { confirmDelete = true } label: {
                MeRowLabel(title: T("me.delete"), value: nil, systemImage: "trash", color: Palette.marigoldText,
                           iconColor: Palette.marigoldText, chevron: false)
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
                    MeRowLabel(title: T("me.premium.get"), value: nil, color: Palette.marigoldText)
                }
                .buttonStyle(.plain)
            }
            MeDivider()
            Button { showManage = true } label: { MeRowLabel(title: T("me.manage"), value: nil) }
                .buttonStyle(.plain)
            MeDivider()
            Button {
                Task { restoreNote = await core.purchases.restore() ? T("me.restore.ok") : T("me.restore.none") }
            } label: { MeRowLabel(title: T("me.restore"), value: nil) }
                .buttonStyle(.plain)
            if let restoreNote {
                Text(restoreNote).font(Typo.note).foregroundStyle(Palette.mute).padding(.bottom, 8)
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

    private func reschedule() {
        let f = CycleMath.forecast(periods: Diary.periodSpans(logs), today: .now,
                                   usualCycle: settings.usualCycle, usualPeriod: settings.usualPeriod)
        let p = plan, s = settings
        Task { await p.schedule(forecast: f, settings: s) }
    }

    private func timePicker(_ title: String, hour: Binding<Int>, minute: Binding<Int>) -> some View {
        DatePicker(title, selection: Binding(
            get: { Calendar.current.date(bySettingHour: hour.wrappedValue, minute: minute.wrappedValue, second: 0, of: .now) ?? .now },
            set: { date in
                let c = Calendar.current.dateComponents([.hour, .minute], from: date)
                hour.wrappedValue = c.hour ?? 20
                minute.wrappedValue = c.minute ?? 0
            }), displayedComponents: .hourAndMinute)
    }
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

/// Schalter-Zeile mit feinem Symbol und Schalter im Handlungs-Orange wie die Knöpfe (Blindtest v10; mindestens 48 pt hoch).
/// Ohne `systemImage` steht das Zeichen der fruchtbaren Tage (`FertileMark`) davor.
struct MeToggle: View {
    let title: String
    let systemImage: String?
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            HStack(spacing: 14) {
                if let systemImage {
                    LineIcon(systemImage: systemImage, color: Palette.mute)
                } else {
                    FertileMark()
                }
                Text(title)
                    .font(Typo.body)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .tint(Palette.action)
        .frame(minHeight: 48)
    }
}

/// Zeichen der fruchtbaren Tage wie im Kalender und auf dem Bogen: schmales himmelblaues Band mit der Eisprung-Raute,
/// so groß wie ein `LineIcon` (26 × 26 pt). Nur Schmuck, für VoiceOver verborgen.
struct FertileMark: View {
    var body: some View {
        ZStack {
            Capsule().fill(Palette.fertile).frame(width: 22, height: 5)
            Diamond()
                .fill(Palette.ovulation)
                .overlay(Diamond().stroke(Palette.surface, lineWidth: 1.5))
                .frame(width: 11, height: 11)
        }
        .frame(width: 26, height: 26)
        .accessibilityHidden(true)
    }
}
