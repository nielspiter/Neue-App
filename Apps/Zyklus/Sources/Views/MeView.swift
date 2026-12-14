import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Profil „Ich“ (Entwurfssatz 2, Ich-2 „Karteikarte ohne Symbole“): Fragen links, Einstellungen direkt rechts, keine
/// Unterseiten, keine Symbole, Stempel „Nur auf diesem iPhone“. Daten (sichern, löschen) als eigene gut lesbare Zeilen.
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

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    goalSection
                    cycleSection
                    reminderSection
                    reportSection
                    languageSection
                    dataSection
                    accountSection
                    privacySection
                    Rule(weight: 2)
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
            }
        }
    }

    // MARK: Kopf

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(T("tab.me"))
                .font(Typo.title)
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            TagStamp(text: T("tile.private"), color: Palette.pencil, angle: 4)
                .frame(maxWidth: 150)
                .padding(.top, 14)
        }
        .padding(.top, PremiumMetrics.tight)
        .padding(.bottom, 10)
    }

    // MARK: Karteikarten-Zeilen

    private func section<C: View>(_ label: String, @ViewBuilder _ content: () -> C) -> some View {
        RuledRow(label, ruleWeight: 2, ruleOnTop: true) { content() }
    }

    private var goalSection: some View {
        section(T("me.goal")) {
            HStack(spacing: 0) {
                goalOption(.track, T("q.goal.track"))
                Rectangle().fill(Palette.ink).frame(width: 2)
                goalOption(.conceive, T("q.goal.conceive"))
            }
            .fixedSize(horizontal: false, vertical: true)
            .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(Palette.ink, lineWidth: 2))
        }
    }

    private func goalOption(_ goal: CycleSettings.Goal, _ title: String) -> some View {
        let on = settings.goal == goal
        return Button { settings.goal = goal } label: {
            Text(title)
                .font(Typo.label)
                .multilineTextAlignment(.center)
                .foregroundStyle(on ? Palette.paper : Palette.ink)
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(on ? Palette.ink : Color.clear)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? [.isSelected] : [])
    }

    private var cycleSection: some View {
        section(T("me.cycle")) {
            stepperLine(T("me.usualCycle"), value: $settings.usualCycle, range: 21...45)
            stepperLine(T("me.usualPeriod"), value: $settings.usualPeriod, range: 2...10)
            if FertileWindow.enabled {
                Toggle(T("me.showFertile"), isOn: $settings.showFertile).toggleStyle(BoxToggleStyle())
                Text(T("note.estimate")).font(Typo.note).foregroundStyle(Palette.mute).fixedSize(horizontal: false, vertical: true)
            }
            if settings.paused {
                Button { settings.paused = false } label: {
                    LineButtonLabel(title: T("paused.resume"), color: Palette.stampText)
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// „Üblicher Zyklus 28 Tage [−][+]“ mit 44-pt-Knöpfen; für VoiceOver ein einstellbarer Wert.
    private func stepperLine(_ title: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(Typo.body).foregroundStyle(Palette.ink)
                Text(T("hist.days", value.wrappedValue))
                    .font(Typo.figure)
                    .foregroundStyle(Palette.ink)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            stepButton("−", enabled: value.wrappedValue > range.lowerBound) { value.wrappedValue -= 1 }
            stepButton("+", enabled: value.wrappedValue < range.upperBound) { value.wrappedValue += 1 }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(T("hist.days", value.wrappedValue))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: if value.wrappedValue < range.upperBound { value.wrappedValue += 1 }
            case .decrement: if value.wrappedValue > range.lowerBound { value.wrappedValue -= 1 }
            @unknown default: break
            }
        }
    }

    private func stepButton(_ symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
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
    }

    private var reminderSection: some View {
        section(T("me.reminders")) {
            Toggle(T("me.rem.period"), isOn: $plan.periodSoon).toggleStyle(BoxToggleStyle())
            if FertileWindow.enabled, settings.showFertile {
                Toggle(T("me.rem.fertile"), isOn: $plan.fertile).toggleStyle(BoxToggleStyle())
            }
            Toggle(T("me.rem.pill"), isOn: $plan.pill).toggleStyle(BoxToggleStyle())
            if plan.pill {
                timePicker(T("me.rem.pill.time"), hour: $plan.pillHour, minute: $plan.pillMinute)
                    .font(Typo.body)
                    .tint(Palette.pencil)
                    .frame(minHeight: 44)
            }
            Text(T("me.reminders.footer")).font(Typo.note).foregroundStyle(Palette.mute)
        }
    }

    private var reportSection: some View {
        section(T("me.report")) {
            HStack(spacing: 10) {
                Text(T("hist.report"))
                    .font(Typo.body)
                    .foregroundStyle(Palette.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                Button { showReport = true } label: {
                    Text(T("me.report.make"))
                        .font(Typo.label)
                        .foregroundStyle(Palette.ink)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 44)
                        .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(Palette.ink, lineWidth: 2))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(logs.isEmpty)
                .opacity(logs.isEmpty ? 0.45 : 1)
            }
        }
    }

    private var languageSection: some View {
        section(T("me.language")) {
            Picker(T("me.language"), selection: $language) {
                ForEach(AppLanguageChoice.allCases) { Text($0.nativeName).tag($0.rawValue) }
            }
            .pickerStyle(.menu)
            .tint(Palette.ink)
            .font(Typo.body)
            .frame(minHeight: 44)
        }
    }

    /// Pflicht-Verbesserung Nr. 5: sichern/übertragen und löschen als eigene, gut lesbare Zeilen.
    private var dataSection: some View {
        section(T("me.data")) {
            ShareLink(item: CycleReport.file(Data(CycleReport.csv(logs: logs.map(\.value)).utf8), name: T("report.file.csv"))) {
                LineButtonLabel(title: T("me.export"))
            }
            .buttonStyle(.plain)
            Rule()
            Text(T("me.health.later"))
                .font(Typo.note)
                .foregroundStyle(Palette.mute)
                .frame(maxWidth: .infinity, minHeight: 36, alignment: .leading)
            Rule()
            Button { confirmDelete = true } label: {
                LineButtonLabel(title: T("me.delete"), color: Palette.stampText)
            }
            .buttonStyle(.plain)
        }
    }

    private var accountSection: some View {
        section(T("me.account")) {
            if core.purchases.hasAccess {
                Text(T("me.premium.active"))
                    .font(Typo.bodyStrong)
                    .foregroundStyle(Palette.pencil)
                    .frame(minHeight: 44, alignment: .leading)
            } else {
                Button { core.isPaywallPresented = true } label: {
                    LineButtonLabel(title: T("me.premium.get"), color: Palette.stampText)
                }
                .buttonStyle(.plain)
            }
            Button { showManage = true } label: { LineButtonLabel(title: T("me.manage")) }
                .buttonStyle(.plain)
            Button {
                Task { restoreNote = await core.purchases.restore() ? T("me.restore.ok") : T("me.restore.none") }
            } label: { LineButtonLabel(title: T("me.restore")) }
                .buttonStyle(.plain)
            if let restoreNote { Text(restoreNote).font(Typo.note).foregroundStyle(Palette.mute) }
        }
    }

    private var privacySection: some View {
        section(T("me.privacy")) {
            Text(T("me.privacy.body")).font(Typo.note).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            Button { openURL(core.config.legal.privacy) } label: { LineButtonLabel(title: T("me.privacy.link")) }
                .buttonStyle(.plain)
            Button { openURL(core.config.legal.terms) } label: { LineButtonLabel(title: T("me.terms")) }
                .buttonStyle(.plain)
            if let support = core.config.legal.support {
                Button { openURL(support) } label: { LineButtonLabel(title: T("me.support")) }
                    .buttonStyle(.plain)
            }
            Text(T("disclaimer.long")).font(Typo.note).foregroundStyle(Palette.mute).fixedSize(horizontal: false, vertical: true)
        }
    }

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
