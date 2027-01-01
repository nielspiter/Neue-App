import SwiftUI
import SwiftData
import PhotoCore

/// „Ich“: Tage bis zur Prüfung, was an den nächsten Tagen verdeckt wird, darunter die Einstellungen als eigene Seiten.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Query private var cards: [StudyCard]
    @Query(sort: \Review.date, order: .reverse) private var reviews: [Review]
    @AppStorage(AppSprache.key) private var language = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @AppStorage(StudyPlan.minutesKey) private var minutes = 20
    @AppStorage(LearnReminder.onKey) private var reminderOn = false
    @AppStorage(LearnReminder.minuteKey) private var reminderMinute = LearnReminder.defaultMinute
    @State private var hasExam = StudyPlan.exam() != nil
    @State private var exam = StudyPlan.exam() ?? Calendar.current.date(byAdding: .month, value: 3, to: .now) ?? .now
    @State private var reminderDenied = false
    @State private var showPlan = false
    @State private var path: [Page] = []
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var deleteFailed = false
    @State private var saveFailed = false
    @Environment(\.openURL) private var openURL

    private var subjects: [String] {
        Array(Set(reviews.map(\.subject))).sorted { Subjects.title($0) < Subjects.title($1) }
    }

    /// Ab heute; liegt die eingetragene Prüfung schon zurück, bleibt ihr Tag trotzdem wählbar.
    private var examRange: PartialRangeFrom<Date> { min(Calendar.current.startOfDay(for: .now), exam)... }

    private enum Page: String, Hashable { case plan, reminder, trail, settings }

    private var languageName: String { language.isEmpty ? T("profile.language.system") : AppSprache.nativeName(language) }

    private var examLeft: Int? { hasExam ? Repetition.daysLeft(until: exam) : nil }

    var body: some View {
        GeometryReader { stack(bottom: $0.safeAreaInsets.bottom, fold: $0.size.height) }
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    private var lookRow: some View {
        ValueRow(title: T("look.title")) {
            ValueMenu(title: T("look.title"), value: LookVariant.shown(lookRaw).title, selection: $lookRaw) {
                ForEach(LookVariant.allCases) { look in Text(look.title).tag(look.rawValue) }
            }
        }
    }

    private func stack(bottom: CGFloat, fold: CGFloat) -> some View {
        NavigationStack(path: $path) {
            ScrollView {
                // Schnitte die Menüleiste den Hinweis unten durch, beginnt er erst darunter.
                FoldStack(fold: fold) {
                    VStack(alignment: .leading, spacing: 0) {
                        headline.padding(.top, 12)
                        if !cards.isEmpty { days.padding(.top, 20) }
                        VStack(spacing: 0) {
                            link(.plan, T("profile.plan"), T("minutes.value", minutes))
                            link(.reminder, T("reminder.title"), reminderOn ? reminderTime.wrappedValue.local(date: .omitted, time: .shortened) : T("common.off"))
                            link(.trail, T("profile.trail"), hardest.map { Subjects.title($0) } ?? "")
                            ValueRow(title: T("profile.language")) {
                                ValueMenu(title: T("profile.language"), value: languageName, selection: $language) {
                                    Text(T("profile.language.system")).tag("")
                                    ForEach(AppSprache.supported, id: \.self) { code in
                                        Text(AppSprache.nativeName(code)).tag(code)
                                    }
                                }
                            }
                            if LookVariant.isTestBuild { lookRow }
                            link(.settings, T("profile.settings"), "")
                        }
                        .padding(.top, 16)
                    }
                    Text(T("profile.language.footer")).font(.footnote).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 10)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Palette.margin)
                .padding(.bottom, 28)
            }
            .topCover()
            .bogenHintergrund()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Page.self) { page in destination(page).modifier(AboveTabBar(outer: bottom)) }
            .onChange(of: hasExam) { _, _ in saveExam() }
            .onChange(of: exam) { _, _ in saveExam() }
            .sheet(isPresented: $showPlan) { PlanView(isReview: true, onContinue: { showPlan = false }) }
            .alert(T("delete.failed"), isPresented: $deleteFailed) { Button(T("common.done"), role: .cancel) {} }
            .task {
                if UserDefaults.standard.bool(forKey: "shotPlan") { showPlan = true }
                if let name = UserDefaults.standard.string(forKey: "shotPage"), let page = Page(rawValue: name) { path = [page] }
            }
        }
    }

    // MARK: Übersicht

    @ViewBuilder private var headline: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let examLeft {
                PageTitle(examLeft > 0 ? TN("profile.left", examLeft) : (examLeft == 0 ? T("profile.left.today") : T("profile.left.past")))
                Text(exam.local(.dateTime.weekday(.wide).day().month(.wide))).foregroundStyle(Palette.muted)
            } else {
                PageTitle(T("tab.me"))
                Text(T("profile.noexam")).foregroundStyle(Palette.muted)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Je Tag so viele Felder, wie Fragen drankommen; ab acht nur noch sieben und die Zahl. Heute sind sie verdeckt (grün),
    /// an den Tagen danach noch aufgedeckt (heller Marker), wie auf den Seiten selbst.
    private var days: some View {
        let counts = Repetition.forecast(cards)
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("plan.forecast")).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 8)
            ForEach(counts.indices, id: \.self) { i in dayRow(i, counts[i]) }
        }
    }

    private func dayRow(_ i: Int, _ count: Int) -> some View {
        let date = Repetition.forecastDay(i)
        let name = i == 0 ? T("day.today") : date.local(.dateTime.weekday(typeSize.isAccessibilitySize ? .wide : .abbreviated))
        return HStack(spacing: 0) {
            Text(name).fontWeight(i == 0 ? .semibold : .regular)
                .foregroundStyle(i == 0 ? Palette.ink : Palette.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(minWidth: 62, alignment: .leading)
            if typeSize.isAccessibilitySize {
                Spacer(minLength: 8)
            } else if count == 0 {
                Text(i == 0 ? T("profile.day.done") : T("profile.day.none")).font(.subheadline).foregroundStyle(Palette.muted)
                Spacer(minLength: 0)
            } else {
                HStack(spacing: 5) {
                    ForEach(0..<min(count, 7), id: \.self) { _ in MiniStrip(mark: i == 0 ? .covered : .known, width: 31, height: 19) }
                }
                Spacer(minLength: 8)
            }
            if count > 0 || typeSize.isAccessibilitySize {
                Text("\(count)").monospacedDigit().foregroundStyle(i == 0 ? Palette.ink : Palette.muted)
            }
        }
        .frame(minHeight: 33)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(date.local(.dateTime.weekday(.wide)) + ": " + (count == 0 ? T("profile.day.none") : TN("decks.due", count)))
    }

    private func link(_ page: Page, _ title: String, _ value: String) -> some View {
        NavigationLink(value: page) {
            ValueRow(title: title) {
                HStack(spacing: 8) {
                    Text(value).foregroundStyle(Palette.muted)
                    Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Palette.muted)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Fach mit den meisten zuletzt falschen Antworten.
    private var hardest: String? {
        let wrong = subjects.map { subject in
            (subject: subject, count: Repetition.errorTrail(reviews, subject: subject).filter { $0 == .again }.count)
        }
        guard let top = wrong.max(by: { $0.count < $1.count }), top.count > 0 else { return nil }
        return top.subject
    }

    @ViewBuilder
    private func destination(_ page: Page) -> some View {
        Group {
            switch page {
            case .plan: List { planSection }.navigationTitle(T("profile.plan")).saveFailedAlert($saveFailed)
            case .reminder: List { reminderSection }.navigationTitle(T("reminder.title"))
            case .trail: List { trailSection }.navigationTitle(T("profile.trail"))
            case .settings:
                CoreSettingsView(appSectionFirst: false, onDeleteAllData: deleteAll) { EmptyView() }
                    .navigationTitle(T("profile.settings"))
            }
        }
        .scrollContentBackground(.hidden)
        .bogenHintergrund()
        .navigationBarTitleDisplayMode(.inline)
        .tint(Palette.ink)
    }

    private var planSection: some View {
        Section {
            Toggle(T("profile.exam.toggle"), isOn: $hasExam).tint(Palette.toggle)
            if hasExam {
                DatePicker(T("profile.exam"), selection: $exam, in: examRange, displayedComponents: .date)
                    .environment(\.calendar, Calendar(identifier: .gregorian))
            }
            Picker(T("profile.minutes"), selection: $minutes) {
                ForEach([10, 20, 30, 40, 60], id: \.self) { Text(T("minutes.value", $0)).tag($0) }
            }
            Button(T("profile.plan.open")) { showPlan = true }
        } footer: {
            Text(T("profile.plan.footer"))
        }
    }

    private var reminderSection: some View {
        Section {
            Toggle(T("reminder.toggle"), isOn: $reminderOn).tint(Palette.toggle)
                .onChange(of: reminderOn) { _, isOn in reminderChanged(isOn) }
            if reminderOn {
                DatePicker(T("reminder.time"), selection: reminderTime, displayedComponents: .hourAndMinute)
            }
            if reminderDenied {
                Button(T("reminder.settings")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
            }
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
                    HStack(spacing: 5) {
                        ForEach(Array(trail.enumerated()), id: \.offset) { _, answer in
                            MiniStrip(mark: answer == .again ? .wrong : .known, width: 22)
                        }
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("profile.trail.a11y", Subjects.title(subject), trail.filter { $0 != .again }.count, trail.count))
            }
        } footer: {
            Text(T("profile.trail.footer"))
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
        let dues = cards.map { $0.dueStart() }
        Task { await LearnReminder.sync(dues) }
    }

    private func saveExam() {
        StudyPlan.setExam(hasExam ? exam : nil)
        Repetition.replan(cards, exam: StudyPlan.exam())
        // Der gewählte Tag gilt schon; nur die neu verteilten Karten sind noch nicht gesichert.
        if !StudyStore.keep(context) { saveFailed = true }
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
        Unfinished.removeAll()
        AnalysisCache.clear()
        hasExam = false
        path = []
        reminderDenied = false
        for key in Self.ownKeys { UserDefaults.standard.removeObject(forKey: key) }
    }

    /// Einstellungen, die beim Löschen verschwinden. Der Zähler der Gratis-Prüfung (`ExamMode.freeUsedKey`) gehört nicht dazu, wie der der Gratis-Fotos.
    static let ownKeys = [StudyPlan.examKey, StudyPlan.startKey, StudyPlan.minutesKey, LearnReminder.onKey, LearnReminder.minuteKey, AppSprache.key,
                          PageSections.savedKey, PageRows.savedKey, LookVariant.storageKey]
}
