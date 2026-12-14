import SwiftUI
import SwiftData
import PhotoCore

/// Entwurf des Eintragen-Blatts. Bleibt beim Wegwischen erhalten (liegt in `RootView`), wird nach dem Speichern geleert.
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
        guard let v = Double(temperature.replacingOccurrences(of: ",", with: ".")), (34.0...42.0).contains(v) else { return nil }
        return v
    }

    static func from(_ log: DayLog?, day: Date) -> EntryDraft {
        guard let log else { return EntryDraft(day: day) }
        return EntryDraft(day: day, flow: log.flow, symptoms: log.symptoms,
                          temperature: log.temperature.map { $0.twoDecimals } ?? "", note: log.note, declined: log.declined)
    }
}

/// Eintragen (Entwurfssatz 2, Eintragen-2 „Tagesformular zum Ankreuzen“): linierte Zeilen, Frage links, Kästchen rechts
/// (mindestens 44 pt), Temperatur auf einer Skala, Tag vor/zurück im Kopf, breiter Streifen „Eintrag speichern · n Angaben“.
struct EntryView: View {
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    let day: Date
    @Binding var draft: EntryDraft
    let onDone: () -> Void
    @State private var saving = false
    @State private var pickDay = false
    private let settings = CycleSettings.load()

    private var selectedDay: Date { draft.day ?? CycleMath.day(day) }
    private var today: Date { CycleMath.day(.now) }
    @State private var showMore = false
    /// Blutung zuerst, dann die häufigen Merkmale. Kinderwunsch-Felder (LH-Test, Schwangerschaftstest, Temperatur) nur im
    /// Ziel Kinderwunsch – oder wenn an diesem Tag schon etwas davon eingetragen ist (nichts wird versteckt).
    /// Pille unter „Mehr“.
    private var showsFertility: Bool {
        settings.goal == .conceive || draft.answer(.group(.fertility)) != .notRecorded || !draft.temperature.isEmpty
    }
    private var groups: [SymptomGroup] {
        let pillOpen = showMore || draft.answer(.group(.pill)) != .notRecorded
        return SymptomGroup.allCases.filter { g in
            switch g {
            case .fertility: return showsFertility
            case .pill: return pillOpen
            default: return true
            }
        }
    }
    private var hasHiddenGroups: Bool { !groups.contains(.pill) }

    /// Zyklustag des gewählten Tages (für den kleinen Stempel „Zyklustag n“), nil ohne Periode davor.
    private var cycleDay: Int? {
        guard let start = Diary.periodSpans(logs).last(where: { $0.start <= selectedDay })?.start else { return nil }
        let d = CycleMath.days(from: start, to: selectedDay) + 1
        return d <= 60 ? d : nil
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    dayHeader
                    Text(T("entry.tristate.hint"))
                        .font(Typo.note)
                        .foregroundStyle(Palette.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 10)
                        .overlay(alignment: .bottom) { Rule() }
                    flowRow
                    ForEach(groups) { g in
                        groupRow(g)
                        if g == .fertility { temperatureRow }
                    }
                    if hasHiddenGroups {
                        Button { withAnimation(Motion.selectAnimation) { showMore = true } } label: {
                            LineButtonLabel(title: "+ " + T("entry.more.pill"), color: Palette.stampText, chevron: false)
                        }
                        .buttonStyle(.plain)
                        .overlay(alignment: .bottom) { Rule() }
                    }
                    noteRow
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .paperBackground()
            .safeAreaInset(edge: .bottom) { saveBar }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone() }.tint(Palette.ink)
                }
            }
            .sheet(isPresented: $pickDay) { dayPicker }
        }
        .onAppear {
            // Entwurf behalten; nur bei leerem Entwurf die Werte des gewünschten Tages laden.
            let d = CycleMath.day(day)
            loadIfNeeded(for: d, force: draft.day != d && draft.count == 0)
        }
    }

    // MARK: Kopf: Tag vor/zurück

    private var dayHeader: some View {
        let prev = CycleMath.add(-1, to: selectedDay)
        let next = CycleMath.add(1, to: selectedDay)
        return VStack(spacing: 0) {
            HStack(alignment: .center, spacing: 8) {
                Button { shiftDay(-1) } label: {
                    Text(verbatim: "‹ " + shortDay(prev))
                        .font(Typo.label)
                        .foregroundStyle(Palette.mute)
                        .frame(minWidth: 44, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("entry.prevDay"))
                Spacer(minLength: 4)
                Button { pickDay = true } label: {
                    VStack(spacing: 0) {
                        Text(selectedDay.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(AppLanguageChoice.locale)))
                            .font(Typo.sheetTitle)
                            .foregroundStyle(Palette.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                        Text(T("entry.changeDay"))
                            .font(Typo.note)
                            .foregroundStyle(Palette.mute)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(selectedDay.longDay + ", " + T("entry.changeDay"))
                Spacer(minLength: 4)
                Button { shiftDay(1) } label: {
                    Text(verbatim: shortDay(next) + " ›")
                        .font(Typo.label)
                        .foregroundStyle(Palette.mute)
                        .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(next > today)
                .opacity(next > today ? 0.3 : 1)
                .accessibilityLabel(T("entry.nextDay"))
            }
            if let cd = cycleDay {
                TagStamp(text: T("today.cycleDay", cd), color: Palette.stampText, angle: -6)
                    .padding(.bottom, 8)
                    .accessibilityLabel(T("today.cycleDay", cd))
            }
        }
        .padding(.bottom, 8)
        .overlay(alignment: .bottom) { Rule(weight: 3) }
    }

    private func shortDay(_ d: Date) -> String {
        d.formatted(.dateTime.weekday(.abbreviated).day().locale(AppLanguageChoice.locale))
    }

    private func shiftDay(_ by: Int) {
        let d = CycleMath.add(by, to: selectedDay)
        guard d <= today else { return }
        loadIfNeeded(for: d, force: true)
        Haptics.tick()
    }

    // MARK: Zeilen

    private var flowRow: some View {
        RuledRow(T("group.flow")) {
            FlowRows(spacing: 8) {
                ForEach(Flow.allCases) { f in
                    TickBox(title: f.title, isOn: draft.flow == f, fill: Palette.stampText, onFill: Palette.onStamp) {
                        draft.toggle(f)
                        Haptics.tick()
                    }
                }
                noBox(.flow, title: T("entry.no.flow"))
            }
        }
        .accessibilityValue(answerText(draft.answer(.flow)))
    }

    private func groupRow(_ g: SymptomGroup) -> some View {
        let tint: Color = g == .fertility ? Palette.pencil : Palette.ink
        let onTint: Color = g == .fertility ? Palette.onStamp : Palette.paper
        return RuledRow(g.title) {
            FlowRows(spacing: 8) {
                ForEach(g.symptoms) { s in
                    TickBox(title: s.title, isOn: draft.symptoms.contains(s), fill: tint, onFill: onTint) {
                        draft.toggle(s)
                        Haptics.tick()
                    }
                }
                if g.noneSymptom == nil {
                    noBox(.group(g), title: T("entry.no.group"))
                }
            }
            if g == .fertility {
                Text(T("entry.lh.note"))
                    .font(Typo.note)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityValue(answerText(draft.answer(.group(g))))
    }

    /// Kästchen „nein“ einer Frage („keine Blutung“, „nichts davon“); angekreuzt grau gefüllt.
    private func noBox(_ q: EntryQuestion, title: String) -> some View {
        TickBox(title: title, isOn: draft.declined.contains(q), fill: Palette.mute, onFill: Palette.paper) {
            draft.toggleNo(q)
            Haptics.tick()
        }
    }

    private func answerText(_ a: EntryAnswer) -> String {
        switch a {
        case .notRecorded: return T("entry.state.none")
        case .no: return T("entry.state.no")
        case .yes: return T("entry.state.yes")
        }
    }

    private var temperatureRow: some View {
        RuledRow(T("report.col.temp")) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                TextField(T("entry.temp.placeholder"), text: $draft.temperature)
                    .keyboardType(.decimalPad)
                    .font(Typo.figure)
                    .foregroundStyle(Palette.ink)
                    .frame(minHeight: 44)
                Text(verbatim: "°C").font(Typo.label).foregroundStyle(Palette.mute)
            }
            TemperatureScale(value: draft.temperatureValue)
            if !draft.temperature.isEmpty, draft.temperatureValue == nil {
                Text(T("entry.temp.invalid")).font(Typo.note).foregroundStyle(Palette.stampText)
            }
        }
    }

    private var noteRow: some View {
        RuledRow(T("entry.note")) {
            TextField(T("entry.note.placeholder"), text: $draft.note, axis: .vertical)
                .lineLimit(2...5)
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .frame(minHeight: 44)
        }
    }

    private var countText: String {
        switch draft.count {
        case 0: return T("entry.count.none")
        case 1: return T("entry.count.one")
        default: return T("entry.count", draft.count)
        }
    }

    private var saveBar: some View {
        Button(action: save) {
            HStack(spacing: 8) {
                Text(T("entry.saveEntry"))
                Spacer(minLength: 8)
                Text(countText).foregroundStyle(Palette.paper.opacity(0.8))
            }
            .font(Typo.bodyStrong)
            .foregroundStyle(Palette.paper)
            .padding(.horizontal, 22)
            .frame(maxWidth: .infinity, minHeight: 60)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(saving || draft.count == 0)
        .opacity(draft.count == 0 ? 0.6 : 1)
        .background(Palette.ink.ignoresSafeArea(edges: .bottom))
        .accessibilityLabel(T("entry.saveEntry") + ", " + countText)
    }

    private var dayPicker: some View {
        NavigationStack {
            DatePicker(T("entry.changeDay"), selection: Binding(get: { selectedDay }, set: { loadIfNeeded(for: CycleMath.day($0), force: true) }),
                       in: CycleMath.add(-400, to: .now)...Date.now, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .padding()
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { pickDay = false } } }
        }
        .presentationDetents([.medium, .large])
    }

    /// Vorhandene Werte des Tages laden (nur wenn der Entwurf leer ist oder ein anderer Tag gewählt wurde).
    private func loadIfNeeded(for d: Date, force: Bool) {
        if draft.day == nil || force {
            draft = EntryDraft.from(Diary.log(for: d, in: context), day: d)
        }
    }

    private func save() {
        guard !saving else { return }
        saving = true
        let log = Diary.ensureLog(for: selectedDay, in: context)
        log.flow = draft.flow
        // Blutung (außer Schmierblutung) macht den Tag zum Periodentag; abwählen geht im Kalender („Periodentage bearbeiten“).
        if let f = draft.flow, f.countsAsPeriod { log.isPeriod = true }
        log.symptoms = draft.symptoms
        log.temperature = draft.temperatureValue
        log.note = draft.note.trimmingCharacters(in: .whitespacesAndNewlines)
        log.declined = draft.declined
        if log.isEmpty { context.delete(log) }
        try? context.save()
        if draft.symptoms.contains(.testPositive) {
            var s = CycleSettings.load()
            s.paused = true
            s.save()
        }
        Haptics.success()
        core.notePositiveMoment()
        Achievements.evaluate(periods: Diary.periodSpans(Diary.all(context)), hasEntries: true, badges: badges)
        draft = EntryDraft()
        onDone()
    }
}
