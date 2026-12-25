import SwiftUI
import SwiftData
import PhotoCore

/// Rahmen einer Unterseite von „Ich“: Titel in der Leiste, eine Spalte auf Weiß.
private struct SubPage<Content: View>: View {
    let title: String
    let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) { content }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Smile.margin)
                .padding(.top, 12)
                .padding(.bottom, 28)
        }
        .background(Smile.page.ignoresSafeArea())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct Note: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(.subheadline).foregroundStyle(Smile.mute).fixedSize(horizontal: false, vertical: true)
    }
}

/// Auswahl als Zeilen mit Haken.
private struct ChoiceList<Value: Hashable>: View {
    let options: [(value: Value, title: String)]
    @Binding var selection: Value

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(options, id: \.value) { option in
                Button {
                    Haptics.tick()
                    selection = option.value
                } label: {
                    HStack(spacing: 12) {
                        Text(option.title).font(.body).foregroundStyle(Smile.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        if option.value == selection {
                            Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Smile.accent).accessibilityHidden(true)
                        }
                    }
                    .padding(.vertical, 8)
                    .frame(minHeight: 52)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(option.value == selection ? .isSelected : [])
                Rule()
            }
        }
    }
}

/// Wie oft ein Vergleichsfoto dran ist.
struct RhythmPage: View {
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]
    @State private var days = PhotoRhythm.intervalDays

    var body: some View {
        SubPage(T("profile.photo.rhythm")) {
            ChoiceList(options: [7, 14, 28].map { (value: $0, title: ProfileScreen.rhythmText($0)) }, selection: $days)
                .onChange(of: days) { _, value in
                    PhotoRhythm.intervalDays = value
                    if let last = checks.first?.date { Task { await PhotoRhythm.schedule(after: last) } }
                }
            Note(T("profile.reminders.footer"))
        }
    }
}

/// Laufende Aufhellung: was sich seit dem Beginn verändert hat, dann Methode, Beginn, ehrliche Erwartung, EU-Regel.
struct WhiteningPage: View {
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]
    @State private var method = WhiteningPlan.method
    @State private var start = WhiteningPlan.start ?? .now

    var body: some View {
        SubPage(T("diary.whitening")) {
            if method != .none, let balance = WhiteningPlan.balance(checks: checks, since: start) {
                TitleBlock(title: balance.title, detail: T("history.balance.since", method.title, Day.long(start)))
            }
            ChoiceList(options: WhiteningMethod.allCases.map { (value: $0, title: $0.title) }, selection: $method)
                .onChange(of: method) { _, value in change(to: value) }
            if method != .none {
                DatePicker(T("diary.whitening.start"), selection: $start, in: ...Date.now, displayedComponents: .date)
                    .tint(Smile.accent)
                    .onChange(of: start) { _, value in WhiteningPlan.start = value }
            }
            Text(method.expectation).font(.body).foregroundStyle(Smile.ink).fixedSize(horizontal: false, vertical: true)
            if method == .homeKit || method == .dentistHome {
                Fact(title: T("whitening.eu.title"), detail: T("whitening.eu.body"))
                Note(T("whitening.eu.source"))
            }
            Note(T("whitening.restorations"))
        }
    }

    private func change(to value: WhiteningMethod) {
        WhiteningPlan.method = value
        if value == .none {
            WhiteningPlan.start = nil
        } else if WhiteningPlan.start == nil {
            WhiteningPlan.start = .now
            start = .now
        }
        PhotoRhythm.intervalDays = value == .none ? 28 : 7
    }
}

/// Letzter Besuch, Abstand und Erinnerung an die nächste Kontrolle.
struct DentistPage: View {
    @Environment(BadgeStore.self) private var badges
    @Query private var checks: [SmileCheck]
    @Query private var diary: [StainEntry]
    @State private var lastVisit = DentistPlan.lastVisit ?? .now
    @State private var knowsVisit = DentistPlan.lastVisit != nil
    @State private var months = DentistPlan.intervalMonths

    private var due: Date? { knowsVisit ? DentistPlan.nextDue(lastVisit: lastVisit, months: months) : nil }

    var body: some View {
        SubPage(T("profile.dentist")) {
            if let due {
                TitleBlock(title: due <= .now ? T("today.dentist.overdue") : due.formatted(.dateTime.month(.wide).year()),
                           detail: T("profile.dentist.next"))
            } else {
                Text(T("today.dentist.unknown")).font(.body).foregroundStyle(Smile.ink).fixedSize(horizontal: false, vertical: true)
            }
            Toggle(T("profile.dentist.known"), isOn: $knowsVisit).tint(Smile.accent).frame(minHeight: 44)
            if knowsVisit {
                DatePicker(T("profile.dentist.last"), selection: $lastVisit, in: ...Date.now, displayedComponents: .date)
                    .tint(Smile.accent)
                VStack(alignment: .leading, spacing: 4) {
                    SubTitle(T("profile.dentist.every"))
                    ChoiceList(options: [6, 12].map { (value: $0, title: T("profile.months", $0)) }, selection: $months)
                }
            }
            Note(T("profile.dentist.footer"))
            Note(T("today.dentist.body"))
        }
        .onChange(of: knowsVisit) { _, _ in save() }
        .onChange(of: lastVisit) { _, _ in save() }
        .onChange(of: months) { _, _ in save() }
    }

    private func save() {
        DentistPlan.lastVisit = knowsVisit ? lastVisit : nil
        DentistPlan.intervalMonths = months
        Achievements.evaluate(checks: checks, diary: diary, badges: badges)
        Task {
            if knowsVisit, await Reminders.requestPermission() {
                await DentistPlan.scheduleReminder()
            } else {
                Reminders.cancel([DentistPlan.reminderID])
            }
        }
    }
}

/// Abzeichen, Putz-Serie und die Antworten aus dem Fragebogen.
struct BadgesPage: View {
    @Environment(BadgeStore.self) private var badges

    var body: some View {
        let streak = BrushLog.streak.current
        let answers = OnboardingStore.load()
        SubPage(T("me.badges")) {
            TitleBlock(title: streak == 0 ? T("streak.none") : (streak == 1 ? T("streak.one") : T("streak.many", streak)),
                       detail: streak == 0 ? T("today.streak.none") : T("streak.detail"))
            BadgeGrid(store: badges)
            PageSection(T("profile.you")) {
                Fact(title: T("profile.goal"), detail: ProfileScreen.goalText(answers))
                Fact(title: T("profile.habits"), detail: ProfileScreen.habitsText(answers))
                Button(T("profile.redo")) { OnboardingStore.reset() }.buttonStyle(PillStyle(.soft))
            }
        }
    }
}

/// Abo, Datenschutz, Hilfe und Rechtliches: Seite des Kerns.
struct SettingsPage: View {
    let onDeleteAll: () -> Void

    var body: some View {
        CoreSettingsView(onDeleteAllData: onDeleteAll) { EmptyView() }
            .scrollContentBackground(.hidden)
            .background(Smile.soft.ignoresSafeArea())
            .navigationTitle(T("me.settings"))
            .navigationBarTitleDisplayMode(.inline)
    }
}
