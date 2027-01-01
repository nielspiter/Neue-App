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

/// „Mitteilungen sind aus …“, wo eine Seite Erinnerungen zusagt.
private struct DeniedNote: View {
    let isDenied: Bool

    var body: some View {
        if isDenied { Text(T("reminder.denied")).font(.subheadline).foregroundStyle(Smile.lamp).fixedSize(horizontal: false, vertical: true) }
    }

    @MainActor
    static func check() async -> Bool { await ReminderDesk.current.isDenied() && !ScreenshotSupport.isShot }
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
    @Environment(\.modelContext) private var context
    @State private var days = PhotoRhythm.intervalDays
    @State private var isDenied = false

    var body: some View {
        SubPage(T("profile.photo.rhythm")) {
            ChoiceList(options: [7, 14, 28].map { (value: $0, title: ProfileScreen.rhythmText($0)) }, selection: $days)
                .onChange(of: days) { _, value in
                    PhotoRhythm.choose(value)
                    Task {
                        await PhotoRhythm.replan(context, asks: true).value
                        isDenied = await DeniedNote.check()
                    }
                }
            DeniedNote(isDenied: isDenied)
            if WhiteningPlan.isAllowed { Note(T("profile.reminders.footer")) }
        }
        .task { isDenied = await DeniedNote.check() }
    }
}

/// Laufende Aufhellung: das Fotopaar seit dem Beginn, die gewählte Methode und das Startdatum. Die Hinweise zu Schwangerschaft,
/// Dauer und Schmerzen stehen bei jeder Methode offen da; Erwartung, EU-Regel und Füllungen unter „Mehr dazu“.
/// Unter 18 steht hier nur der Verweis auf die Zahnarztpraxis.
struct WhiteningPage: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]
    @State private var method = WhiteningPlan.method
    @State private var start = WhiteningPlan.start ?? .now
    @State private var isDenied = false
    @State private var asksForStart = false
    @State private var ended: WhiteningUndo?

    private var options: [(value: WhiteningMethod, title: String)] {
        WhiteningMethod.allCases.map { (value: $0, title: $0.title) }
    }

    var body: some View {
        SubPage(T("diary.whitening")) {
            if WhiteningPlan.isAllowed { plan } else { minor }
        }
        .onChange(of: method) { old, value in change(from: old, to: value) }
        .confirmationDialog(T("whitening.switch.title", method.title), isPresented: $asksForStart, titleVisibility: .visible) {
            Button(T("whitening.switch.today")) {
                start = .now
                WhiteningPlan.start = start
            }
            Button(T("whitening.switch.keep", Day.long(start))) {}
        }
        .task { isDenied = await DeniedNote.check() }
    }

    private var minor: some View {
        VStack(alignment: .leading, spacing: 12) {
            TitleBlock(title: T("whitening.minor.title"), detail: T("whitening.minor.detail"))
            Note(T("whitening.eu.source"))
        }
    }

    /// Drei kurze Regeln für jede Methode, mit der Quelle.
    private var care: some View {
        VStack(alignment: .leading, spacing: 8) {
            Fact(title: T("whitening.care.title"), detail: T("whitening.care"))
            Note(T("whitening.care.source"))
        }
    }

    private var plan: some View {
        VStack(alignment: .leading, spacing: 20) {
            if let ended, method == .none { endedRow(ended) }
            if method == .none {
                ChoiceList(options: options, selection: $method)
            } else {
                photos
                VStack(alignment: .leading, spacing: 0) {
                    methodRow
                    Rule()
                    DatePicker(T("diary.whitening.start"), selection: $start, in: ...Date.now, displayedComponents: .date)
                        .tint(Smile.accent)
                        .frame(minHeight: 52)
                        .onChange(of: start) { _, value in WhiteningPlan.start = value }
                    Rule()
                }
                DeniedNote(isDenied: isDenied)
            }
            care
            DisclosureGroup {
                facts.padding(.top, 8)
            } label: {
                Text(T("whitening.more")).font(.body).foregroundStyle(Smile.ink).frame(minHeight: 44)
            }
            .disclosureGroupStyle(RowDisclosure())
        }
    }

    private func endedRow(_ undo: WhiteningUndo) -> some View {
        HStack(spacing: 12) {
            Note(T("whitening.ended"))
            Spacer(minLength: 0)
            Button(T("common.undo")) {
                Haptics.tick()
                undo.restore()
                start = undo.start
                method = undo.method
                ended = nil
            }
            .font(.body.weight(.semibold)).foregroundStyle(Smile.accent)
            .frame(minWidth: 44, minHeight: 44)
            .accessibilityIdentifier("whitening.undo")
        }
    }

    /// Erstes und neuestes zählendes Foto seit dem Beginn; was noch fehlt, hat schon seinen Platz.
    @ViewBuilder
    private var photos: some View {
        if let pair = WhiteningPlan.pair(checks: checks, since: start), let balance = WhiteningPlan.balance(checks: checks, since: start) {
            let story = SmileStory.against(balance, date: pair.first.date)
            TitleBlock(title: story.title, detail: story.detail)
            VStack(spacing: typeSize.isAccessibilitySize ? 10 : 0) {
                CheckStrip(check: pair.first, height: 150)
                CheckStrip(check: pair.last, height: 150)
            }
            .padding(.horizontal, -Smile.margin)
        } else {
            VStack(spacing: 0) {
                if let first = firstSinceStart {
                    CheckStrip(check: first, height: 150)
                } else {
                    SheetStrip(label: T("tab.today"), height: 120, title: T("sheet.first.title"), detail: T("sheet.first.detail"))
                }
                SheetStrip(label: nextLabel, height: 120, title: T("sheet.second.title"), detail: T("sheet.second.detail"))
                Rule()
            }
            .padding(.horizontal, -Smile.margin)
        }
    }

    /// Dasselbe Ausgangsfoto wie in der Bilanz.
    private var firstSinceStart: SmileCheck? { WhiteningPlan.baseline(checks: checks, since: start) }

    private var nextLabel: String {
        guard let next = PhotoRhythm.nextPhoto(after: firstSinceStart?.date ?? .now), next > .now else { return T("tab.today") }
        return Day.short(next)
    }

    /// Nur die gewählte Methode; ein Tipp zeigt die anderen.
    private var methodRow: some View {
        Menu {
            Picker(T("whitening.method"), selection: $method) {
                ForEach(options, id: \.value) { option in Text(option.title).tag(option.value) }
            }
        } label: {
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 12))
            layout {
                Text(T("whitening.method")).foregroundStyle(Smile.ink)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                HStack(spacing: 6) {
                    Text(method.title).fontWeight(.semibold).foregroundStyle(Smile.accent).multilineTextAlignment(.leading)
                    Image(systemName: "chevron.up.chevron.down").font(.footnote.weight(.semibold)).foregroundStyle(Smile.mute)
                        .accessibilityHidden(true)
                }
            }
            .font(.body)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .contentShape(Rectangle())
        }
    }

    private var facts: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(method.expectation).font(.body).foregroundStyle(Smile.ink).fixedSize(horizontal: false, vertical: true)
            if method != .none && method != .toothpaste {
                Fact(title: T("whitening.eu.title"), detail: T("whitening.eu.body"))
                Note(T("whitening.eu.source"))
            }
            Note(Restorations.line)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Von einer Methode zur anderen: Die Seite fragt nach dem Beginn, bis dahin bleibt der alte.
    private func change(from old: WhiteningMethod, to value: WhiteningMethod) {
        if value == .none, old != .none, let begin = WhiteningPlan.start { ended = WhiteningUndo(method: old, start: begin) }
        WhiteningPlan.choose(value, keepsStart: true)
        asksForStart = old != .none && value != .none
        if let begin = WhiteningPlan.start { start = begin }
        PhotoRhythm.applyDefault(for: value)
        Task {
            await PhotoRhythm.replan(context, asks: true).value
            isDenied = await DeniedNote.check()
        }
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
    @State private var isEstimate = DentistPlan.isEstimate
    @State private var isDenied = false

    private var due: Date? { knowsVisit ? DentistPlan.nextDue(lastVisit: lastVisit, months: months) : nil }

    var body: some View {
        SubPage(T("profile.dentist")) {
            if let due {
                TitleBlock(title: DentistPlan.isDue(due) ? T("today.dentist.overdue") : DentistPlan.monthText(due, isEstimate: isEstimate),
                           detail: T("profile.dentist.next"))
                if isEstimate { Text(T("dentist.approx.detail")).font(.body).foregroundStyle(Smile.ink).fixedSize(horizontal: false, vertical: true) }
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
            DeniedNote(isDenied: isDenied)
            Note(T("profile.dentist.footer"))
            Note(T("today.dentist.body"))
        }
        // Ein selbst gewähltes Datum ist keine Schätzung mehr.
        .onChange(of: knowsVisit) { _, _ in
            isEstimate = false
            save()
        }
        .onChange(of: lastVisit) { _, _ in
            isEstimate = false
            save()
        }
        .onChange(of: months) { _, _ in save() }
        // Die Seite sagt eine Erinnerung zu, also muss sie auch geplant sein.
        .task { if knowsVisit { isDenied = await !DentistPlan.scheduleReminder(asks: !ScreenshotSupport.isShot) && !ScreenshotSupport.isShot } }
    }

    private func save() {
        DentistPlan.lastVisit = knowsVisit ? lastVisit : nil
        DentistPlan.isEstimate = isEstimate
        DentistPlan.intervalMonths = months
        Achievements.evaluate(checks: checks, diary: diary, badges: badges)
        Task { isDenied = await !DentistPlan.scheduleReminder(asks: true) }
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
