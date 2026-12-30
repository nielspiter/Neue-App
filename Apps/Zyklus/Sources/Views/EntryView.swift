import SwiftUI
import SwiftData
import PhotoCore

/// Entwurf des Eintragen-Blatts für einen Tag.
struct EntryDraft: Equatable {
    var day: Date?
    var flow: Flow?
    var symptoms: Set<Symptom> = []
    var temperature: String = ""
    var note: String = ""
    /// Ausdrücklich mit „nein“ beantwortete Fragen. Nicht angekreuzt = nicht erfasst (wird nicht als „nein“ gespeichert).
    var declined: Set<EntryQuestion> = []

    var count: Int {
        symptoms.count + declined.count + (flow == nil ? 0 : 1) + (temperatureValue == nil ? 0 : 1) + (note.isEmpty ? 0 : 1)
    }

    func answer(_ q: EntryQuestion) -> EntryAnswer {
        EntryAnswer.of(q, flow: flow, symptoms: symptoms, declined: declined)
    }

    /// Merkmal an- oder abwählen; ein „nein“ derselben Frage fällt dabei weg.
    mutating func toggle(_ s: Symptom) {
        symptoms = Symptom.toggle(s, in: symptoms)
        declined.remove(.group(s.group))
    }

    /// Blutungsstärke wählen oder abwählen; ein „keine Blutung“ fällt dabei weg.
    mutating func toggle(_ f: Flow) {
        flow = flow == f ? nil : f
        declined.remove(.flow)
    }

    /// „nein“ für eine Frage setzen oder wieder aufheben (zurück zu „nicht erfasst“).
    mutating func toggleNo(_ q: EntryQuestion) {
        EntryQuestion.toggleNo(q, flow: &flow, symptoms: &symptoms, declined: &declined)
    }

    /// Basaltemperatur 34,0–42,0 °C, Komma oder Punkt.
    var temperatureValue: Double? {
        let text = temperature.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        guard let v = Double(text), (34.0...42.0).contains(v) else { return nil }
        return v
    }

    /// Es steht etwas im Temperaturfeld, das keine gültige Temperatur ist. Dann wird nicht gespeichert, statt den Wert
    /// still wegzulassen.
    var hasInvalidTemperature: Bool {
        !temperature.trimmingCharacters(in: .whitespaces).isEmpty && temperatureValue == nil
    }

    /// Ungespeicherte Änderungen gegenüber dem gespeicherten Stand (Tag gleich, Werte verschieden).
    func hasChanges(comparedTo stored: EntryDraft) -> Bool {
        var a = self, b = stored
        a.day = nil
        b.day = nil
        a.note = a.note.trimmingCharacters(in: .whitespacesAndNewlines)
        b.note = b.note.trimmingCharacters(in: .whitespacesAndNewlines)
        if a.temperatureValue == b.temperatureValue, a.hasInvalidTemperature == b.hasInvalidTemperature { a.temperature = ""; b.temperature = "" }
        return a != b
    }

    static func from(_ log: DayLog?, day: Date) -> EntryDraft {
        guard let log else { return EntryDraft(day: day) }
        return EntryDraft(day: day, flow: log.flow, symptoms: log.symptoms,
                          temperature: log.temperature.map { $0.twoDecimals } ?? "", note: log.note, declined: log.declined)
    }
}

/// Eintragen: oben „Abbrechen“ und der Tag (antippen = anderen Tag wählen), dann „Wie gestern“ zum Übernehmen, die Blutung
/// als wachsende Blüte, die Stimmung als kleine Blumen und je Frage runde Auswahlfelder. Nichts gewählt heißt „nicht
/// erfasst“, „keine Blutung“ und „nichts davon“ heißen bewusst nein. Gespeichert wird unten; der Knopf zählt mit. Mit
/// Änderungen lässt sich das Blatt nicht wegwischen, und vor einem Tageswechsel fragt die App.
struct EntryView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(CycleStore.self) private var store
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    let day: Date
    let onDone: () -> Void
    @State private var draft = EntryDraft()
    /// Gespeicherter Stand des gezeigten Tages.
    @State private var stored = EntryDraft()
    @State private var suggestion: RepeatSuggestion?
    @State private var saving = false
    @State private var showMore = false
    @State private var pickDay = false
    @State private var pickedDay: Date?
    @State private var confirmDiscard = false
    @State private var confirmSwitch = false
    @State private var failed = false

    private var settings: CycleSettings { store.settings }
    private var today: Date { store.today }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var selectedDay: Date { draft.day ?? CycleMath.day(day) }
    private var hasChanges: Bool { draft.hasChanges(comparedTo: stored) }
    private var canSave: Bool { hasChanges && !draft.hasInvalidTemperature }

    /// Kinderwunsch-Felder (LH-Test, Schwangerschaftstest, Temperatur) nur im Ziel Kinderwunsch oder wenn an diesem Tag
    /// schon etwas davon steht. Die Pille steht unter „Mehr“.
    private var showsFertility: Bool {
        settings.goal == .conceive || draft.answer(.group(.fertility)) != .notRecorded || !draft.temperature.isEmpty
    }

    private var groups: [SymptomGroup] {
        let pillOpen = showMore || draft.answer(.group(.pill)) != .notRecorded
        return SymptomGroup.allCases.filter { g in
            switch g {
            case .mood: return false
            case .fertility: return showsFertility
            case .pill: return pillOpen
            default: return true
            }
        }
    }

    /// Zyklustag des gewählten Tages, nil ohne Periode davor.
    private var cycleDay: Int? {
        guard let start = Diary.periodSpans(logs).last(where: { $0.start <= selectedDay })?.start else { return nil }
        let d = CycleMath.days(from: start, to: selectedDay) + 1
        return d <= 60 ? d : nil
    }

    var body: some View {
        FootPage {
            VStack(alignment: .leading, spacing: 24) {
                repeatRow
                flowSection
                moodSection
                ForEach(groups) { g in groupSection(g) }
                if !groups.contains(.pill) {
                    Chip(title: T("entry.more.pill"), isOn: false) { withAnimation(Motion.selectAnimation) { showMore = true } }
                }
                noteSection
            }
            .padding(.horizontal, Metrics.gutter)
            .padding(.top, 8)
        } foot: {
            saveButton
        }
        .safeAreaInset(edge: .top, spacing: 0) { topBar }
        .sheet(isPresented: $pickDay, onDismiss: applyPickedDay) { dayPicker }
        .confirmationDialog(T("entry.switch.title"), isPresented: $confirmSwitch, titleVisibility: .visible) {
            if canSave { Button(T("entry.switch.save")) { switchDay(saving: true) } }
            Button(T("entry.discard"), role: .destructive) { switchDay(saving: false) }
            Button(T("entry.keepEditing"), role: .cancel) { pickedDay = nil }
        }
        .confirmationDialog(T("entry.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
            Button(T("entry.discard"), role: .destructive) { discard() }
            Button(T("entry.keepEditing"), role: .cancel) {}
        }
        .saveErrorAlert($failed)
        .interactiveDismissDisabled(hasChanges)
        .limitsLargestType()
        .onAppear {
            guard draft.day == nil else { return }
            load(CycleMath.day(day))
            #if DEBUG
            // Bildschirmfotos: Stand nach drei Tipps.
            if UserDefaults.standard.bool(forKey: "shotDraft") {
                draft.toggle(Flow.light)
                draft.toggle(Symptom.calm)
                draft.toggle(Symptom.cramps)
            }
            #endif
        }
    }

    // MARK: Kopfleiste

    private var topBar: some View {
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            Button { cancelTapped() } label: {
                Text(T("common.cancel"))
                    .font(Typo.body)
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if !isLarge { Spacer(minLength: 0) }
            dayButton
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Metrics.gutter)
        .padding(.top, 10)
        .padding(.bottom, 4)
        .background(Palette.bg)
    }

    private var dayButton: some View {
        let name = selectedDay == today ? T("entry.today", today.dayMonthLong) : selectedDay.longDay
        return Button {
            pickedDay = nil
            pickDay = true
        } label: {
            HStack(spacing: 6) {
                Text(name)
                    .font(Typo.bodyStrong)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Image(systemName: "chevron.down")
                    .font(.system(size: 12, weight: .semibold))
                    .accessibilityHidden(true)
            }
            .foregroundStyle(Palette.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(name + (cycleDay.map { ", " + T("today.cycleDay", $0) } ?? "") + ", " + T("entry.changeDay"))
    }

    // MARK: Wie gestern

    /// Was sich oft wiederholt, mit einem Tipp übernehmen. Verschwindet, sobald es übernommen ist.
    @ViewBuilder private var repeatRow: some View {
        if let suggestion, !suggestion.isTaken(by: draft) {
            let isYesterday = selectedDay == today && CycleMath.days(from: suggestion.day, to: today) == 1
            let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 12))
            layout {
                if !isLarge { LeafView(length: 28) }
                VStack(alignment: .leading, spacing: 2) {
                    Text(isYesterday ? T("entry.repeat.yesterday") : T("entry.repeat.last"))
                        .font(Typo.bodyStrong)
                        .foregroundStyle(Palette.ink)
                    Text(suggestion.text)
                        .font(isLarge ? Typo.body : Typo.label)
                        .foregroundStyle(Palette.mute)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                LinkButton(title: T("entry.repeat.take")) {
                    withAnimation(Motion.selectAnimation) { suggestion.apply(to: &draft) }
                    Haptics.tick()
                }
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 14)
            .background(Palette.soft, in: RoundedRectangle(cornerRadius: Metrics.tile, style: .continuous))
        }
    }

    // MARK: Fragen

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title)
            content()
        }
    }

    private var flowSection: some View {
        section(T("group.flow")) {
            FlowTiles(selected: draft.flow) { draft.toggle($0) }
            Chip(title: T("entry.no.flow"), isOn: draft.declined.contains(.flow)) { draft.toggleNo(.flow) }
            if draft.flow == .spotting { NoteText(T("entry.spotting.note"), font: Typo.note) }
        }
        .accessibilityElement(children: .contain)
        .accessibilityValue(answerText(draft.answer(.flow)))
        .accessibilityHint(T("entry.tristate.hint"))
    }

    /// Sieben Blumen und „nichts davon“ (nur der Stiel). Bei sehr großer Schrift je Stimmung eine Zeile.
    private var moodSection: some View {
        let moods = SymptomGroup.mood.symptoms
        let columns = isLarge ? [GridItem(.flexible())] : Array(repeating: GridItem(.flexible(), spacing: 6), count: 4)
        return section(T("group.mood")) {
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(moods) { s in
                    moodTile(s, title: s.title, isOn: draft.symptoms.contains(s)) { draft.toggle(s) }
                }
                moodTile(nil, title: T("entry.no.group"), isOn: draft.declined.contains(.group(.mood))) {
                    draft.toggleNo(.group(.mood))
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityValue(answerText(draft.answer(.group(.mood))))
        .accessibilityHint(T("entry.tristate.hint"))
    }

    private func moodTile(_ mood: Symptom?, title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button {
            action()
            Haptics.tick()
        } label: {
            let layout = isLarge ? AnyLayout(HStackLayout(spacing: 14)) : AnyLayout(VStackLayout(spacing: 2))
            layout {
                MoodFigure(mood: mood, color: isOn ? Palette.onInk : Palette.passed)
                Text(title)
                    .font(isLarge ? (isOn ? Typo.bodyStrong : Typo.body) : (isOn ? Typo.labelStrong : Typo.label))
                    .foregroundStyle(isOn ? Palette.onInk : Palette.ink)
                    .lineLimit(isLarge ? 2 : 1)
                    .minimumScaleFactor(isLarge ? 1 : 0.6)
                    .frame(maxWidth: .infinity, alignment: isLarge ? .leading : .center)
            }
            .padding(.horizontal, isLarge ? 12 : 0)
            .frame(maxWidth: .infinity, minHeight: 96)
            .background {
                let shape = RoundedRectangle(cornerRadius: Metrics.tile, style: .continuous)
                if isOn { shape.fill(Palette.ink) } else if isLarge { shape.fill(Palette.soft) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
    }

    private func groupSection(_ g: SymptomGroup) -> some View {
        section(g.title) {
            if g == .fertility { NoteText(T("entry.lh.note"), font: Typo.note) }
            // „nein“ steht als letztes Feld in der Reihe; der Ausfluss hat dafür ein eigenes Merkmal.
            FlowRows(spacing: 8) {
                ForEach(g.symptoms.filter { $0 != g.noneSymptom }) { s in
                    Chip(title: s.title, isOn: draft.symptoms.contains(s)) { draft.toggle(s) }
                }
                if let none = g.noneSymptom {
                    Chip(title: none.title, isOn: draft.symptoms.contains(none), isQuiet: true) { draft.toggle(none) }
                } else {
                    noChip(.group(g), title: T("entry.no.group"))
                }
            }
            if g == .fertility { temperatureRow }
        }
        .accessibilityElement(children: .contain)
        .accessibilityValue(answerText(draft.answer(.group(g))))
        .accessibilityHint(T("entry.tristate.hint"))
    }

    private func noChip(_ q: EntryQuestion, title: String) -> some View {
        Chip(title: title, isOn: draft.declined.contains(q), isQuiet: true) { draft.toggleNo(q) }
    }

    private func answerText(_ a: EntryAnswer) -> String {
        switch a {
        case .notRecorded: return T("entry.state.none")
        case .no: return T("entry.state.no")
        case .yes: return T("entry.state.yes")
        }
    }

    private var temperatureRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                Text(T("report.col.temp"))
                    .font(Typo.body)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                TextField(T("entry.temp.placeholder"), text: $draft.temperature)
                    .keyboardType(.decimalPad)
                    .font(Typo.figure)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 130, minHeight: 44)
                Text(verbatim: "°C").font(Typo.label).foregroundStyle(Palette.mute)
            }
            .padding(.top, 6)
            .ruled()
            if draft.hasInvalidTemperature {
                Text(T("entry.temp.invalid")).font(Typo.note).foregroundStyle(Palette.coralText)
            }
        }
        .padding(.top, 6)
    }

    private var noteSection: some View {
        section(T("entry.note")) {
            TextField(T("entry.note.placeholder"), text: $draft.note, axis: .vertical)
                .lineLimit(2...5)
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .padding(14)
                .frame(minHeight: 44)
                .background(Palette.soft, in: RoundedRectangle(cornerRadius: Metrics.tile, style: .continuous))
        }
    }

    // MARK: Speichern

    /// „3 Angaben speichern“; ohne Änderung grau mit dem Grund. Nicht gesperrt: Das System blasst gesperrte Knöpfe so weit
    /// aus, dass man sie kaum lesen kann. `save()` prüft selbst.
    private var saveButton: some View {
        Button { save() } label: { Text(saveTitle) }
            .buttonStyle(PillStyle(kind: canSave ? .main : .idle))
            .disabled(saving)
    }

    private var saveTitle: String {
        if draft.hasInvalidTemperature { return T("entry.temp.invalid") }
        guard hasChanges else { return draft.count == 0 ? T("entry.save.empty") : T("entry.save.same") }
        switch draft.count {
        case 0: return T("entry.save")
        case 1: return T("entry.save.one")
        default: return T("entry.save.count", draft.count)
        }
    }

    private var dayPicker: some View {
        NavigationStack {
            ScrollView {
                DatePicker(T("entry.changeDay"),
                           selection: Binding(get: { pickedDay ?? selectedDay }, set: { pickedDay = CycleMath.day($0) }),
                           in: CycleMath.add(-3650, to: today)...Date.now, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .tint(Palette.action)
                    .environment(\.calendar, TextLanguage.calendar)
                    .padding()
            }
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { pickDay = false } } }
        }
        .presentationDetents([.medium, .large])
        .limitsLargestType()
    }

    /// Nach dem Schließen der Tageswahl: wechseln oder erst fragen.
    private func applyPickedDay() {
        guard let picked = pickedDay, picked != selectedDay else { return }
        if hasChanges { confirmSwitch = true } else { load(picked) }
    }

    private func switchDay(saving: Bool) {
        guard let picked = pickedDay else { return }
        if saving, !write() {
            pickedDay = nil
            return
        }
        load(picked)
    }

    /// Abbrechen: ohne Änderungen sofort schließen, sonst fragen.
    private func cancelTapped() {
        if hasChanges { confirmDiscard = true } else { onDone() }
    }

    private func discard() {
        Haptics.tap()
        onDone()
    }

    private func load(_ d: Date) {
        stored = EntryDraft.from(Diary.log(for: d, in: context), day: d)
        draft = stored
        suggestion = RepeatSuggestion.make(values: Diary.all(context).map(\.value), before: d)
        pickedDay = nil
    }

    /// Entwurf in das Tagebuch schreiben. Ein neuer positiver Schwangerschaftstest hält die Vorausschau an, sein
    /// Löschen setzt sie fort. Rückgabe: gespeichert? Sonst bleibt das Blatt offen und nichts geht verloren.
    private func write() -> Bool {
        switch Diary.write(draft, on: selectedDay, today: today, in: context) {
        case .failed:
            failed = true
            return false
        case .pauses: store.settings.paused = true
        case .resumes: store.settings.paused = false
        case .saved: break
        }
        store.noteChange()
        Haptics.success()
        Achievements.evaluate(periods: Diary.periodSpans(Diary.all(context)), hasEntries: !Diary.all(context).isEmpty, badges: badges)
        return true
    }

    /// Ein Satz zum gerade gespeicherten Tag; er steht danach auf „Heute“ und im Kalender und hält nichts auf.
    private func answer() {
        guard !settings.paused else { return }
        let values = Diary.all(context).map(\.value)
        guard let saved = values.first(where: { $0.day == selectedDay }) else { return }
        let periods = Diary.periodSpans(Diary.all(context), facts: store.facts)
        store.echo = EntryEcho.make(saved: saved, values: values, periods: periods, today: today)
    }

    private func save() {
        guard !saving, canSave else { return }
        saving = true
        guard write() else {
            saving = false
            return
        }
        answer()
        core.notePositiveMoment()
        onDone()
    }
}
