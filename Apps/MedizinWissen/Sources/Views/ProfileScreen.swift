import SwiftUI
import SwiftData
import PhotoCore

/// „Ich“: Prüfung und Tagesziel, Erinnerung, Fehlerspur je Fach, Sprache, dann Abo, Datenschutz, Hilfe aus dem Kern.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Query private var cards: [StudyCard]
    @Query(sort: \Review.date, order: .reverse) private var reviews: [Review]
    @AppStorage(AppSprache.key) private var language = ""
    @AppStorage(StudyPlan.minutesKey) private var minutes = 20
    @AppStorage(LearnReminder.onKey) private var reminderOn = false
    @AppStorage(LearnReminder.minuteKey) private var reminderMinute = LearnReminder.defaultMinute
    @State private var hasExam = StudyPlan.exam() != nil
    @State private var exam = StudyPlan.exam() ?? Calendar.current.date(byAdding: .month, value: 3, to: .now) ?? .now
    @State private var reminderDenied = false
    @State private var showPlan = false
    @State private var deleteFailed = false
    @Environment(\.openURL) private var openURL

    private var subjects: [String] {
        Array(Set(reviews.map(\.subject))).sorted { Subjects.title($0) < Subjects.title($1) }
    }

    /// Ab heute; liegt die eingetragene Prüfung schon zurück, bleibt ihr Tag trotzdem wählbar.
    private var examRange: PartialRangeFrom<Date> { min(Calendar.current.startOfDay(for: .now), exam)... }

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteAll) {
                planSection
                reminderSection
                trailSection
                languageSection
            }
            .scrollContentBackground(.hidden)
            .bogenHintergrund()
            .navigationTitle(T("tab.me"))
            .onChange(of: hasExam) { _, _ in saveExam() }
            .onChange(of: exam) { _, _ in saveExam() }
            .sheet(isPresented: $showPlan) { PlanView(isReview: true, onContinue: { showPlan = false }) }
            .alert(T("delete.failed"), isPresented: $deleteFailed) { Button(T("common.done"), role: .cancel) {} }
            .task {
                if UserDefaults.standard.bool(forKey: "shotPlan") { showPlan = true }
            }
        }
    }

    private var planSection: some View {
        Section {
            Toggle(T("profile.exam.toggle"), isOn: $hasExam)
            if hasExam {
                DatePicker(T("profile.exam"), selection: $exam, in: examRange, displayedComponents: .date)
            }
            Picker(T("profile.minutes"), selection: $minutes) {
                ForEach([10, 20, 30, 40, 60], id: \.self) { Text(T("minutes.value", $0)).tag($0) }
            }
            Button(T("profile.plan.open")) { showPlan = true }
        } header: {
            Text(T("profile.plan"))
        } footer: {
            Text(T("profile.plan.footer"))
        }
    }

    private var reminderSection: some View {
        Section {
            Toggle(T("reminder.toggle"), isOn: $reminderOn)
                .onChange(of: reminderOn) { _, isOn in reminderChanged(isOn) }
            if reminderOn {
                DatePicker(T("reminder.time"), selection: reminderTime, displayedComponents: .hourAndMinute)
            }
            if reminderDenied {
                Button(T("reminder.settings")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
            }
        } header: {
            Text(T("reminder.title"))
        } footer: {
            Text(reminderDenied ? T("reminder.denied") : T("reminder.footer"))
        }
    }

    private var trailSection: some View {
        Section {
            if subjects.isEmpty {
                Text(T("profile.trail.empty")).foregroundStyle(Palette.muted)
            }
            ForEach(subjects, id: \.self) { subject in
                let trail = Repetition.errorTrail(reviews, subject: subject)
                PairRow {
                    Text(Subjects.title(subject)).foregroundStyle(Palette.ink)
                } trailing: {
                    ErrorTrail(answers: trail, size: 16)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("profile.trail.a11y", Subjects.title(subject), trail.filter { $0 != .again }.count, trail.count))
            }
        } header: {
            Text(T("profile.trail"))
        } footer: {
            Text(T("profile.trail.footer"))
        }
    }

    private var languageSection: some View {
        Section {
            Picker(T("profile.language"), selection: $language) {
                Text(T("profile.language.system")).tag("")
                ForEach(AppSprache.supported, id: \.self) { code in
                    Text(AppSprache.nativeName(code)).tag(code)
                }
            }
        } footer: {
            Text(T("profile.language.footer"))
        }
    }

    private var reminderTime: Binding<Date> {
        Binding(
            get: {
                Calendar.current.date(bySettingHour: reminderMinute / 60, minute: reminderMinute % 60, second: 0, of: .now) ?? .now
            },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                reminderMinute = (parts.hour ?? 18) * 60 + (parts.minute ?? 0)
                syncReminder()
            }
        )
    }

    private func reminderChanged(_ isOn: Bool) {
        guard isOn else { return syncReminder() }
        reminderDenied = false
        Task { @MainActor in
            if await Reminders.requestPermission() {
                syncReminder()
            } else {
                reminderDenied = true
                reminderOn = false
            }
        }
    }

    private func syncReminder() {
        let dues = cards.map(\.due)
        Task { await LearnReminder.sync(dues) }
    }

    private func saveExam() {
        if hasExam {
            UserDefaults.standard.set(exam.timeIntervalSince1970, forKey: StudyPlan.examKey)
        } else {
            UserDefaults.standard.removeObject(forKey: StudyPlan.examKey)
        }
        Repetition.replan(cards, exam: StudyPlan.exam())
        try? context.save()
    }

    /// Alles, was diese App angelegt hat: Karten, Fotos, Protokoll, Prüfungen, Einstellungen, Mitteilungen, Export-Dateien.
    private func deleteAll() {
        do {
            try StudyStore.wipe(context)
        } catch {
            context.rollback()
            deleteFailed = true
            return
        }
        Reminders.cancel(LearnReminder.ids)
        AnkiExport.removeFiles()
        hasExam = false
        reminderDenied = false
        for key in [StudyPlan.examKey, StudyPlan.minutesKey, LearnReminder.onKey, LearnReminder.minuteKey, ExamMode.freeUsedKey, AppSprache.key] {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }
}
