import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Profil „Ich“ (Entwurfssatz 2, Ich-3 „Gruppierte Liste wie in den iPhone-Einstellungen“, Abstimmung Einbau Nr. 5):
/// Gruppen Ziel, Zyklus, Anzeige, Erinnerungen, Bericht, Sprache, Daten, Abo, Über – im Stil „Taschenkalender“
/// (umrandete Gruppen mit Linien, keine Symbole, keine Schatten). „Sichern/Übertragen“ steht getrennt von „Alle Daten
/// löschen“ (mit Rückfrage). Zyklus- und Periodenlänge als eigene Zeilen, jeweils mit „berechnet“ oder „selbst gesetzt“.
/// Eigene Ansicht statt `CoreSettingsView`, weil dessen Datenschutz-Block von Fotos und KI spricht – Zyklusbuch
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
                .padding(.horizontal, 18)
                .padding(.bottom, PremiumMetrics.section)
            }
            .paperBackground()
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
            .padding(.top, PremiumMetrics.tight)
    }

    // MARK: Ziel

    private var goalGroup: some View {
        MeGroup(T("me.goal")) {
            goalRow(.track, T("q.goal.track"))
            MeDivider()
            goalRow(.conceive, T("q.goal.conceive"))
        }
    }

    private func goalRow(_ goal: CycleSettings.Goal, _ title: String) -> some View {
        let on = settings.goal == goal
        return Button { settings.goal = goal } label: {
            HStack(spacing: 8) {
                Text(title)
                    .font(on ? Typo.bodyStrong : Typo.body)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if on {
                    Text(verbatim: "✓").font(Typo.bodyStrong).foregroundStyle(Palette.pencil).accessibilityHidden(true)
                }
            }
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? [.isSelected] : [])
    }

    // MARK: Zyklus

    private var forecast: Forecast {
        CycleMath.forecast(periods: spans, today: .now, usualCycle: settings.usualCycle, usualPeriod: settings.usualPeriod)
    }

    private var cycleGroup: some View {
        let f = forecast
        let cycles = Array(CycleMath.cycleLengths(spans).suffix(CycleMath.maxCyclesForAverage)).count
        let periods = min(spans.filter { $0.start <= CycleMath.day(.now) }.count, CycleMath.maxCyclesForAverage)
        return MeGroup(T("me.cycle"), footer: (cycles > 0 || periods > 0) ? T("me.calc.note") : nil) {
            lengthRow(T("me.cycle.value", f.cycleLength),
                      source: cycles > 0 ? T("me.calc.cycles", cycles) : T("me.calc.own"),
                      value: cycles > 0 ? nil : $settings.usualCycle, range: 21...45)
            MeDivider()
            lengthRow(T("me.period.value", f.periodLength),
                      source: periods > 0 ? T("me.calc.periods", periods) : T("me.calc.own"),
                      value: periods > 0 ? nil : $settings.usualPeriod, range: 2...10)
            if settings.paused {
                MeDivider()
                Button { settings.paused = false } label: {
                    LineButtonLabel(title: T("paused.resume"), color: Palette.stampText)
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// „Zyklus: 28 Tage“ mit Herkunft („berechnet aus 6 Zyklen“ oder „selbst gesetzt“). Nur selbst gesetzte Werte haben
    /// [−][+] (44 pt); berechnete kommen aus den Einträgen.
    private func lengthRow(_ title: String, source: String, value: Binding<Int>?, range: ClosedRange<Int>) -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Typo.bodyStrong)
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
            Text(verbatim: symbol)
                .font(Typo.bodyStrong)
                .foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44)
                .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(Palette.ink, lineWidth: 1.5))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.35)
        .accessibilityLabel(label)
    }

    // MARK: Anzeige

    @ViewBuilder private var displayGroup: some View {
        if FertileWindow.enabled {
            MeGroup(T("me.display"), footer: T("note.estimate")) {
                Toggle(T("me.showFertile"), isOn: $settings.showFertile).toggleStyle(BoxToggleStyle())
            }
        }
    }

    // MARK: Erinnerungen

    private var reminderGroup: some View {
        MeGroup(T("me.reminders"), footer: T("me.reminders.footer")) {
            Toggle(T("me.rem.period"), isOn: $plan.periodSoon).toggleStyle(BoxToggleStyle())
            if FertileWindow.enabled, settings.showFertile {
                MeDivider()
                Toggle(T("me.rem.fertile"), isOn: $plan.fertile).toggleStyle(BoxToggleStyle())
            }
            MeDivider()
            Toggle(T("me.rem.pill"), isOn: $plan.pill).toggleStyle(BoxToggleStyle())
            if plan.pill {
                MeDivider()
                timePicker(T("me.rem.pill.time"), hour: $plan.pillHour, minute: $plan.pillMinute)
                    .font(Typo.body)
                    .tint(Palette.pencil)
                    .frame(minHeight: 44)
            }
        }
    }

    // MARK: Bericht

    private var reportGroup: some View {
        MeGroup(T("me.report")) {
            Button { showReport = true } label: { MeRowLabel(title: T("hist.report"), value: "PDF") }
                .buttonStyle(.plain)
                .disabled(logs.isEmpty)
                .opacity(logs.isEmpty ? 0.45 : 1)
        }
    }

    // MARK: Sprache

    private var languageGroup: some View {
        MeGroup(T("me.language")) {
            HStack(spacing: 8) {
                Text(T("me.language"))
                    .font(Typo.body)
                    .foregroundStyle(Palette.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Picker(T("me.language"), selection: $language) {
                    ForEach(AppLanguageChoice.allCases) { Text($0.nativeName).tag($0.rawValue) }
                }
                .labelsHidden()
                .pickerStyle(.menu)
                .tint(Palette.ink)
            }
            .frame(minHeight: 48)
        }
    }

    // MARK: Daten

    /// Sichern/Übertragen als eigene Gruppe; Löschen getrennt darunter (Abstimmung Einbau Nr. 5).
    private var dataGroup: some View {
        MeGroup(T("me.data"), footer: T("me.backup.note")) {
            ShareLink(item: CycleReport.file(Data(CycleReport.csv(logs: logs.map(\.value)).utf8), name: T("report.file.csv"))) {
                MeRowLabel(title: T("me.backup"), value: "CSV")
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
                MeRowLabel(title: T("me.delete"), value: nil, color: Palette.stampText, chevron: false)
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
                    .foregroundStyle(Palette.pencil)
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            } else {
                Button { core.isPaywallPresented = true } label: {
                    MeRowLabel(title: T("me.premium.get"), value: nil, color: Palette.stampText)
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
        MeGroup(T("me.about"), footer: T("disclaimer.long")) {
            Text(T("me.privacy.short"))
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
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

/// Eine Gruppe wie in den iPhone-Einstellungen, im Stil „Taschenkalender“: kleine Überzeile, Tintenrand mit 3-pt-Ecken
/// (keine Fläche, kein Schatten), Zeilen durch Linien getrennt, Fußnote darunter.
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
        VStack(alignment: .leading, spacing: 6) {
            if let title { Kicker(text: title) }
            VStack(alignment: .leading, spacing: 0) { content }
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(Palette.ink, lineWidth: 1.5))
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
        Rule().opacity(0.35)
    }
}

/// Zeile „Titel ………… Wert ›“ (mindestens 48 pt hoch, ganze Zeile antippbar).
struct MeRowLabel: View {
    let title: String
    let value: String?
    var color: Color = Palette.ink
    var chevron: Bool = true

    var body: some View {
        HStack(spacing: 8) {
            Text(title)
                .font(Typo.body)
                .foregroundStyle(color)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let value {
                Text(verbatim: value).font(Typo.body).foregroundStyle(Palette.mute)
            }
            if chevron {
                Text(verbatim: "›").font(Typo.bodyStrong).foregroundStyle(Palette.mute).accessibilityHidden(true)
            }
        }
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
        .contentShape(Rectangle())
    }
}
