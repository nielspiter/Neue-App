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

    /// Ungespeicherte Änderungen gegenüber dem gespeicherten Stand (Tag gleich, Werte verschieden).
    func hasChanges(comparedTo stored: EntryDraft) -> Bool {
        var a = self, b = stored
        a.day = nil
        b.day = nil
        a.note = a.note.trimmingCharacters(in: .whitespacesAndNewlines)
        b.note = b.note.trimmingCharacters(in: .whitespacesAndNewlines)
        if a.temperatureValue == b.temperatureValue { a.temperature = ""; b.temperature = "" }
        return a != b
    }

    static func from(_ log: DayLog?, day: Date) -> EntryDraft {
        guard let log else { return EntryDraft(day: day) }
        return EntryDraft(day: day, flow: log.flow, symptoms: log.symptoms,
                          temperature: log.temperature.map { $0.twoDecimals } ?? "", note: log.note, declined: log.declined)
    }
}

/// Eintragen (Entwürfe v3, Eintragen-a, Blindtest 15.12.2026 und v6 18.12.): eine Datumszeile (antippen = Tag wählen),
/// je Frage ein Gruppen-Symbol in der Farbe der Gruppe (ohne getönten Kreis) und runde Auswahlfelder (44 pt, gewählt voll
/// gefüllt), „keine Blutung“/„nichts davon“ jeweils am Ende. Kinderwunsch mit Temperatur und LH-Test in einer eigenen
/// hellen Karte. Übliche Leiste: „Abbrechen“ links, „Speichern (n)“ rechts in Orange (vorher eine einzelne Pille links und
/// ein grauer, kaum lesbarer Knopf unten). „Abbrechen“ fragt bei Änderungen, ob sie verworfen werden sollen. Nichts
/// gewählt heißt „nicht erfasst“, „keine“/„nichts davon“ heißt bewusst nein (Hinweis nur für VoiceOver).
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
    @State private var confirmDiscard = false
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
                VStack(alignment: .leading, spacing: 28) {
                    dayHeader
                    flowRow
                    ForEach(groups) { g in
                        if g == .fertility { fertilityCard } else { groupRow(g) }
                    }
                    if hasHiddenGroups {
                        Button { withAnimation(Motion.selectAnimation) { showMore = true } } label: {
                            LineButtonLabel(title: "+ " + T("entry.more.pill"), chevron: false)
                        }
                        .buttonStyle(.plain)
                    }
                    noteRow
                }
                .padding(.horizontal, 20)
                .padding(.bottom, PremiumMetrics.section)
            }
            .background(Palette.surface.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { cancelTapped() }.tint(Palette.ink)
                }
                ToolbarItem(placement: .confirmationAction) { saveButton }
            }
            .sheet(isPresented: $pickDay) { dayPicker }
            .confirmationDialog(T("entry.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
                Button(T("entry.discard"), role: .destructive) { discard() }
                Button(T("entry.keepEditing"), role: .cancel) {}
            }
        }
        .onAppear {
            // Entwurf behalten; nur bei leerem Entwurf die Werte des gewünschten Tages laden.
            let d = CycleMath.day(day)
            loadIfNeeded(for: d, force: draft.day != d && draft.count == 0)
        }
    }

    // MARK: Kopf: eine Datumszeile

    private var dayHeader: some View {
        Button { pickDay = true } label: {
            VStack(spacing: 2) {
                HStack(spacing: 6) {
                    Text(selectedDay.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguageChoice.locale)))
                        .font(Typo.sheetTitle)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(Palette.mute)
                        .accessibilityHidden(true)
                }
                Text(cycleDay.map { T("today.cycleDay", $0) } ?? T("entry.changeDay"))
                    .font(Typo.label)
                    .foregroundStyle(Palette.mute)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(selectedDay.longDay + (cycleDay.map { ", " + T("today.cycleDay", $0) } ?? "") + ", " + T("entry.changeDay"))
        .padding(.top, 8)
    }

    // MARK: Fragen

    /// Frage als Überschrift mit Gruppen-Symbol, darunter die Auswahlfelder. Alle Symbole in einem Stil (Blindtest v9):
    /// Umriss, gleiche Strichstärke und Größe (`LineIcon`), alle in Tinte; Farbe tragen nur die gewählten Felder.
    private func section<Content: View>(_ title: String, systemImage: String? = nil,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                if let systemImage { LineIcon(systemImage: systemImage) }
                Text(title)
                    .font(Typo.sheetTitle)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Symbol je Gruppe (SF Symbols, nur Umriss-Symbole, gleiche Strichstärke).
    private func symbol(_ g: SymptomGroup) -> String {
        switch g {
        case .mood: return "face.smiling"
        // Pflaster als Umriss (Blindtest v9: `figure.stand` ist ein gefülltes Männchen und brach den Linien-Stil; v7: das
        // Herz mit Blitz las sich wie Stimmung).
        case .body: return "bandage"
        case .discharge: return "humidity"
        case .sleep: return "moon.zzz"
        case .digestion: return "fork.knife"
        case .sex: return "heart"
        case .fertility: return "leaf"
        case .pill: return "pills"
        }
    }

    /// Ton der gewählten Felder je Gruppe: Himmelblau für Ausfluss und Kinderwunsch, sonst Handlungs-Orange (Blutung,
    /// Körper, Sex, Stimmung, Schlaf, Verdauung, Pille).
    private func tone(_ g: SymptomGroup) -> GroupTone {
        switch g {
        case .body, .sex: return .marigold
        case .discharge, .fertility: return .teal
        case .mood, .sleep, .digestion, .pill: return .neutral
        }
    }

    private var flowRow: some View {
        section(T("group.flow"), systemImage: "drop") {
            FlowRows(spacing: 10) {
                ForEach(Flow.allCases) { f in
                    ChoiceChip(title: f.title, isOn: draft.flow == f, tone: .marigold) {
                        draft.toggle(f)
                        Haptics.tick()
                    }
                }
                noBox(.flow, title: T("entry.no.flow"), tone: .marigold)
            }
        }
        .accessibilityValue(answerText(draft.answer(.flow)))
        .accessibilityHint(T("entry.tristate.hint"))
    }

    private func groupRow(_ g: SymptomGroup) -> some View {
        section(g.title, systemImage: symbol(g)) {
            if g == .fertility {
                Text(T("entry.lh.note"))
                    .font(Typo.note)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            FlowRows(spacing: 10) {
                // Eigenes „nein“-Merkmal (z. B. „kein Ausfluss“) ans Ende, wie „nichts davon“.
                ForEach(g.symptoms.filter { $0 != g.noneSymptom }) { s in
                    chip(s, tone: tone(g))
                }
                if let none = g.noneSymptom {
                    chip(none, tone: tone(g))
                } else {
                    noBox(.group(g), title: T("entry.no.group"), tone: tone(g))
                }
            }
        }
        .accessibilityValue(answerText(draft.answer(.group(g))))
        .accessibilityHint(T("entry.tristate.hint"))
    }

    /// Kinderwunsch (LH-Test, Schwangerschaftstest) und Temperatur in einer eigenen hellen Karte.
    private var fertilityCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            groupRow(.fertility)
            Hairline()
            temperatureRow
        }
        .padding(16)
        .background(Palette.inset, in: RoundedRectangle(cornerRadius: Leicht.radius, style: .continuous))
    }

    private func chip(_ s: Symptom, tone: GroupTone) -> some View {
        ChoiceChip(title: s.title, isOn: draft.symptoms.contains(s), tone: tone) {
            draft.toggle(s)
            Haptics.tick()
        }
    }

    /// Auswahlfeld „nein“ einer Frage („keine Blutung“, „nichts davon“), steht am Ende der Gruppe.
    private func noBox(_ q: EntryQuestion, title: String, tone: GroupTone) -> some View {
        ChoiceChip(title: title, isOn: draft.declined.contains(q), tone: tone) {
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
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center, spacing: 10) {
                LineIcon(systemImage: "thermometer.medium")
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
            if !draft.temperature.isEmpty, draft.temperatureValue == nil {
                Text(T("entry.temp.invalid")).font(Typo.note).foregroundStyle(Palette.marigoldText)
            }
        }
    }

    private var noteRow: some View {
        section(T("entry.note")) {
            TextField(T("entry.note.placeholder"), text: $draft.note, axis: .vertical)
                .lineLimit(2...5)
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .padding(14)
                .frame(minHeight: 44)
                .background(Palette.inset, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    /// „Speichern“ oben rechts: mit Angaben als orange gefüllter Knopf mit Zahl („Speichern (2)“), ohne Angaben in
    /// Nebentext-Grau (4,5:1, lesbar). Blindtest v7: das System-Grau der deaktivierten Leiste war kaum zu sehen; deshalb
    /// bleibt der Knopf bedienbar und tut ohne Angaben nichts (VoiceOver-Hinweis: erst etwas auswählen).
    @ViewBuilder private var saveButton: some View {
        if draft.count > 0 {
            Button(action: save) {
                Text(T("entry.save.count", draft.count))
                    .font(Typo.bodyStrong)
                    .foregroundStyle(Palette.onAction)
                    .lineLimit(1)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .tint(Palette.action)
            .disabled(saving)
        } else {
            Button {} label: {
                Text(T("entry.save"))
                    .font(Typo.bodyStrong)
                    .foregroundStyle(Palette.mute)
                    .lineLimit(1)
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("entry.save.empty"))
        }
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

    /// Gespeicherter Stand des gewählten Tages (zum Vergleich: gibt es ungespeicherte Änderungen?).
    private var storedDraft: EntryDraft {
        EntryDraft.from(Diary.log(for: selectedDay, in: context), day: selectedDay)
    }

    /// Abbrechen: ohne Änderungen sofort schließen, sonst fragen, ob die Änderungen verworfen werden sollen.
    private func cancelTapped() {
        if draft.hasChanges(comparedTo: storedDraft) {
            confirmDiscard = true
        } else {
            draft = EntryDraft()
            onDone()
        }
    }

    /// Ungespeicherte Änderungen verwerfen und schließen (gespeicherte Einträge bleiben unverändert).
    private func discard() {
        draft = EntryDraft()
        Haptics.tap()
        onDone()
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
