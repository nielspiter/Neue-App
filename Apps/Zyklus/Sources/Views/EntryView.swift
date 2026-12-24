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

/// Eintragen: oben „Abbrechen“ und „Speichern“, dann der Tag (antippen = anderen Tag wählen), Blutung als Tropfen-Stufen
/// und je Frage runde Auswahlfelder. Nichts gewählt heißt „nicht erfasst“, „keine Blutung“ und „nichts davon“ heißen
/// bewusst nein. Speichern geht, sobald sich etwas geändert hat, auch wenn dabei alles abgewählt wurde. Mit Änderungen
/// lässt sich das Blatt nicht wegwischen, und vor einem Tageswechsel fragt die App.
struct EntryView: View {
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(CycleStore.self) private var store
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    let day: Date
    let onDone: () -> Void
    @State private var draft = EntryDraft()
    /// Gespeicherter Stand des gezeigten Tages.
    @State private var stored = EntryDraft()
    @State private var saving = false
    @State private var showMore = false
    @State private var pickDay = false
    @State private var pickedDay: Date?
    @State private var confirmDiscard = false
    @State private var confirmSwitch = false

    private var settings: CycleSettings { store.settings }
    private var today: Date { store.today }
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
            .safeAreaInset(edge: .top, spacing: 0) { topBar }
            .background(Palette.surface.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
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
        }
        .interactiveDismissDisabled(hasChanges)
        .limitsLargestType()
        .onAppear {
            if draft.day == nil { load(CycleMath.day(day)) }
        }
    }

    // MARK: Kopfleiste

    /// „Abbrechen“ links, „Speichern“ rechts. Eine Zeile darunter sagt, warum Speichern noch nicht geht.
    private var topBar: some View {
        VStack(alignment: .center, spacing: 6) {
            topButtons
            if let hint = saveHint {
                Text(hint)
                    .font(Typo.note)
                    .foregroundStyle(Palette.mute)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 4)
        .background(Palette.surface)
    }

    private var saveHint: String? {
        if draft.hasInvalidTemperature { return T("entry.temp.invalid") }
        return draft.count == 0 && !hasChanges ? T("entry.save.empty") : nil
    }

    private var topButtons: some View {
        HStack(spacing: 12) {
            Button { cancelTapped() } label: {
                Text(T("common.cancel"))
                    .font(Typo.body)
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 40)
                    .background(Palette.surface, in: Capsule())
                    .overlay(Capsule().strokeBorder(Palette.line, lineWidth: 1))
                    .frame(minHeight: 44)
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            Spacer(minLength: 8)
            saveButton
        }
        // Zwei Knöpfe nebeneinander: größer passen die Wörter nicht mehr in eine Zeile.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    // MARK: Kopf: eine Datumszeile

    private var dayHeader: some View {
        Button {
            pickedDay = nil
            pickDay = true
        } label: {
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
    /// Umriss, gleiche Strichstärke und Größe (`LineIcon`), alle in Nebentext-Grau wie unter „Ich“ (Blindtest v22);
    /// Farbe tragen nur die gewählten Felder.
    /// `count` > 0: kleine Zahl der gewählten Angaben hinter der Überschrift, getönt wie die gewählten Felder (Blindtest
    /// v14: gleichförmige Liste ohne Gewichtung; so sieht man beim Scrollen, wo schon etwas gewählt ist). Für VoiceOver
    /// verborgen, die Gruppe nennt ihre Antwort schon als Wert.
    private func section<Content: View>(_ title: String, systemImage: String? = nil, count: Int = 0,
                                        tone: GroupTone = .coral,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                if let systemImage { LineIcon(systemImage: systemImage) }
                Text(title)
                    .font(Typo.sheetTitle)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if count > 0 {
                    Text(verbatim: "\(count)")
                        .font(Typo.kicker)
                        .monospacedDigit()
                        .foregroundStyle(tone.text)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(tone.tint, in: Capsule())
                        .accessibilityHidden(true)
                }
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

    /// Ton der gewählten Felder je Gruppe: Himmelblau für Ausfluss und Kinderwunsch, sonst Koralle (Blutung,
    /// Körper, Sex, Stimmung, Schlaf, Verdauung, Pille).
    private func tone(_ g: SymptomGroup) -> GroupTone {
        switch g {
        case .body, .sex: return .coral
        case .discharge, .fertility: return .teal
        case .mood, .sleep, .digestion, .pill: return .neutral
        }
    }

    /// Blutungsstärke als Stufen: Schmierblutung 1 Tropfen bis stark 4 Tropfen, in einer Reihe, Wort darunter
    /// (Blindtest v10: vorher fünf gleiche Text-Felder). Passt die Reihe nicht (lange Wörter, große Schrift), stehen die
    /// Stufen als Felder mit Tropfen nebeneinander und brechen um. „keine Blutung“ als zurückhaltende Kapsel darunter am
    /// Gruppenende (Blindtest v12, `NoneChip`).
    private var flowRow: some View {
        section(T("group.flow"), systemImage: "drop") {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: 0) {
                    ForEach(Array(Flow.allCases.enumerated()), id: \.element) { index, f in
                        if index > 0 { Spacer(minLength: 6) }
                        flowLevel(f, stacked: true)
                    }
                }
                FlowRows(spacing: 10) {
                    ForEach(Flow.allCases) { f in flowLevel(f, stacked: false) }
                }
            }
            noButton(.flow, title: T("entry.no.flow"), tone: .coral)
            if draft.flow == .spotting {
                Text(T("entry.spotting.note"))
                    .font(Typo.note)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityValue(answerText(draft.answer(.flow)))
        .accessibilityHint(T("entry.tristate.hint"))
    }

    /// Eine Stufe: Tropfen (Anzahl = Stärke) und Wort, gewählt in Koralle-Tönung (ohne Rand, Blindtest v22).
    private func flowLevel(_ f: Flow, stacked: Bool) -> some View {
        let isOn = draft.flow == f
        let drops = HStack(spacing: 1) {
            ForEach(0..<f.level, id: \.self) { _ in
                Image(systemName: "drop.fill")
                    .font(.system(size: 13, weight: .regular))
            }
        }
        .foregroundStyle(Palette.coral)
        .accessibilityHidden(true)
        // In der Reihe etwas kleinere Schrift (Beschriftung statt Fließtext), damit „Schmierblutung“ und drei kurze Wörter
        // auf 353 pt passen (ca. 330 pt); sonst greift die umbrechende Darstellung.
        let font: Font = stacked
            ? (isOn ? Font.system(.subheadline, design: .default, weight: .semibold) : Typo.label)
            : (isOn ? Typo.bodyStrong : Typo.body)
        let selTone = GroupTone.coral
        let title = Text(f.title)
            .font(font)
            .foregroundStyle(isOn ? selTone.text : Palette.ink)
            .lineLimit(1)
            .fixedSize()
        return Button {
            draft.toggle(f)
            Haptics.tick()
        } label: {
            Group {
                if stacked {
                    VStack(spacing: 6) {
                        drops.frame(height: 18)
                        title
                    }
                    .padding(.vertical, 10)
                } else {
                    HStack(spacing: 8) {
                        drops
                        title
                    }
                    .padding(.vertical, 8)
                }
            }
            .padding(.horizontal, stacked ? 10 : 14)
            .frame(minWidth: 44, minHeight: 46)
            // Ohne Rand wie die Auswahlfelder (Blindtest v22, Maßnahme 2): ruhige Fläche, gewählt Koralle-Tönung.
            .background(isOn ? selTone.tint : Palette.chipFill,
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(f.title)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
    }

    private func groupRow(_ g: SymptomGroup) -> some View {
        let chosen = draft.symptoms.filter { $0.group == g && $0 != g.noneSymptom }.count
        return section(g.title, systemImage: symbol(g), count: chosen, tone: tone(g)) {
            if g == .fertility {
                Text(T("entry.lh.note"))
                    .font(Typo.note)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // „nein“ als letzte, zurückhaltende Kapsel in derselben Reihe (Blindtest v12: gleiche Form wie die Felder,
            // gestrichelter Rand, Nebentext-Grau); eigenes „nein“-Merkmal (z. B. „kein Ausfluss“) ebenso.
            FlowRows(spacing: 10) {
                ForEach(g.symptoms.filter { $0 != g.noneSymptom }) { s in
                    chip(s, tone: tone(g))
                }
                if let none = g.noneSymptom {
                    NoneChip(title: none.title, isOn: draft.symptoms.contains(none), tone: tone(g)) {
                        draft.toggle(none)
                        Haptics.tick()
                    }
                } else {
                    noButton(.group(g), title: T("entry.no.group"), tone: tone(g))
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
        // Alle Merkmale als reine Wort-Kapseln (Blindtest v13: Wetter-Bildchen nur bei Stimmungen, Beschwerden ohne –
        // uneinheitlich; für Krämpfe, Brust, Pickel, Blähbauch gibt es keine eindeutigen SF-Symbole).
        // In der hellen Kinderwunsch-Karte (#F6F7F9) weiße Felder, sonst die ruhige Fläche auf dem weißen Blatt.
        ChoiceChip(title: s.title, isOn: draft.symptoms.contains(s), tone: tone,
                   fill: s.group == .fertility ? Palette.surface : Palette.chipFill) {
            draft.toggle(s)
            Haptics.tick()
        }
    }

    /// „nein“ einer Frage („keine Blutung“, „nichts davon“) als zurückhaltende Kapsel am Ende der Gruppe.
    private func noButton(_ q: EntryQuestion, title: String, tone: GroupTone) -> some View {
        NoneChip(title: title, isOn: draft.declined.contains(q), tone: tone) {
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
            if draft.hasInvalidTemperature {
                Text(T("entry.temp.invalid")).font(Typo.note).foregroundStyle(Palette.coralText)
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

    /// „Speichern“ oben rechts: gefüllt, sobald es etwas zu speichern gibt, sonst grau und gut lesbar.
    private var saveButton: some View {
        let active = canSave
        return Button { save() } label: {
            Text(active && draft.count > 0 ? T("entry.save.count", draft.count) : T("entry.save"))
                .font(Typo.bodyStrong)
                .foregroundStyle(active ? Palette.onAction : Palette.mute)
                .lineLimit(1)
                .padding(.horizontal, 16)
                .frame(minHeight: 40)
                .background(active ? Palette.action : Palette.surface, in: Capsule())
                .overlay(Capsule().strokeBorder(active ? Color.clear : Palette.line, lineWidth: 1))
                .frame(minHeight: 44)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        // Nicht gesperrt: Das System blasst gesperrte Knöpfe so weit aus, dass man sie kaum lesen kann. `save()` prüft selbst.
        .disabled(saving)
        .accessibilityHint(saveHint ?? "")
    }

    private var dayPicker: some View {
        NavigationStack {
            ScrollView {
                DatePicker(T("entry.changeDay"),
                           selection: Binding(get: { pickedDay ?? selectedDay }, set: { pickedDay = CycleMath.day($0) }),
                           in: CycleMath.add(-3650, to: today)...Date.now, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .tint(Palette.coralText)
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
        if saving { write() }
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
        pickedDay = nil
    }

    /// Entwurf in das Tagebuch schreiben. Ein neuer positiver Schwangerschaftstest hält die Vorausschau an.
    private func write() {
        if Diary.save(draft, on: selectedDay, today: today, in: context) { store.settings.paused = true }
        Haptics.success()
        Achievements.evaluate(periods: Diary.periodSpans(Diary.all(context)), hasEntries: !Diary.all(context).isEmpty, badges: badges)
    }

    private func save() {
        guard !saving, canSave else { return }
        saving = true
        write()
        core.notePositiveMoment()
        onDone()
    }
}
