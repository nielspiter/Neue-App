import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Heute“ (Design v3.1, Blindtest 15.12.2026, v6 18.12., v21 19.12.): Datum, Titel und Zyklustag, eine Karte mit dem
/// Zyklus-Bogen (Tag 24 von ca. 29, Periode/fruchtbar/Eisprung direkt beschriftet) und darunter eine Zeile
/// („Periode in 6 Tagen · ca. 24. Dez.“) plus knapp Spanne und Dauer. Worauf die Schätzung beruht, steht hinter „Wie berechnet?“. Eintragen
/// geht über genau einen Knopf „Eintragen“ unten in der Bogen-Karte (Blindtest v10: die Menüleiste hat keinen
/// Mittelknopf mehr; v21: der Knopf steht in der Karte, nicht mehr zwischen zwei Karten).
/// Vor dem Datum steht klein die Ringelblume (Markenzeichen, Blindtest v11). „Periode hat begonnen“ ist nur um den
/// erwarteten Beginn (±3 Tage) hervorgehoben, sonst eine ruhige Zeile. Alles geschätzt, nicht zur Verhütung.
struct TodayView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var settings = CycleSettings.load()
    @State private var pickFirst = false
    @State private var endedTick = 0
    @State private var updatedNote = false
    @State private var showReason = false
    /// Letzter Tipp auf „Periode hat heute begonnen“, solange „Rückgängig“ angeboten wird.
    @State private var startUndo: Diary.StartUndo?
    let onAdd: () -> Void

    private var today: Date { CycleMath.day(.now) }
    private var spans: [PeriodSpan] { Diary.periodSpans(logs) }
    private var forecast: Forecast {
        CycleMath.forecast(periods: spans, today: today, usualCycle: settings.usualCycle, usualPeriod: settings.usualPeriod)
    }
    private var showFertile: Bool { settings.showFertile && FertileWindow.enabled }
    private var startEmphasized: Bool { PeriodStartEmphasis.isEmphasized(forecast, today: today) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                        .padding(.horizontal, 4)
                        .padding(.bottom, 8)
                    if settings.paused {
                        pausedBlock
                    } else if spans.isEmpty {
                        firstPeriodBlock
                    } else {
                        forecastCard
                        if updatedNote {
                            Text(T("today.updated"))
                                .font(Typo.label)
                                .foregroundStyle(Palette.coralText)
                                .padding(.horizontal, 4)
                                .transition(.opacity)
                        }
                        if startEmphasized {
                            Button { startPeriodTapped() } label: { dropLabel(T("today.start")) }
                                .buttonStyle(PillButtonStyle(kind: .quiet))
                        }
                    }
                    if startUndo != nil { undoRow }
                    // Blindtest v21 (Maßnahme 2): Mit Vorausschau steht „+ Eintragen“ unten in der Bogen-Karte, nicht
                    // mehr als einzelne Pille zwischen zwei Karten. Vor der ersten Periode und in der Pause bleibt er hier.
                    if settings.paused || spans.isEmpty { addButton }
                    entriesBlock
                    notesBlock
                    if !settings.paused, !spans.isEmpty, !startEmphasized { quietPeriodRow }
                    EstimateNote()
                        .padding(.horizontal, 4)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, Leicht.pageBottom)
            }
            .appBackground()
            .toolbar(.hidden, for: .navigationBar)
        }
        // Blindtest v21 (F2): Grund-Streifen über der Leiste außen am NavigationStack, nicht am ScrollView.
        .fadesAboveTabBar()
        .onAppear {
            settings = CycleSettings.load()
            Diary.continueOpenPeriod(today: today, usualPeriod: settings.usualPeriod, in: context)
        }
        .sheet(isPresented: $pickFirst) { FirstPeriodPicker(usualPeriod: settings.usualPeriod) }
    }

    // MARK: Kopf

    /// Datum und Titel. Der Zyklustag steht nur noch einmal, groß im Bogen mit „Zyklustag“ darüber (Blindtest v7: vorher
    /// zusätzlich als Abzeichen oben rechts, im Dunkeln mit knappem Kontrast).
    /// Ringelblume als reines Markenzeichen, klein (16 pt) vor dem Datum statt 30 pt oben rechts (Blindtest v11: oben
    /// rechts ist auf dem iPhone der Platz für Knöpfe, die Blüte las sich als Knopf ohne Funktion). Bewusst ohne Funktion:
    /// „Über“ steht unter „Ich“, ein zweiter Weg dorthin brächte nichts Neues.
    private var header: some View {
        titleBlock
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, PremiumMetrics.tight)
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 6) {
                CalendulaMark(size: 16)
                Text(today.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguageChoice.locale)))
                    .font(Typo.body)
                    .foregroundStyle(Palette.mute)
            }
            Text(T("today.title"))
                .font(Typo.title)
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Zyklus-Bogen und Vorausschau (eine Quelle: `NextPeriod`)

    /// Bogen mit einer Hauptzahl und einer Zeile („24“ · „von ca. 29“), darunter genau eine Hauptzeile
    /// („Periode in 6 Tagen · ca. 24. Dez.“), höchstens eine graue Zeile und „Wie berechnet?“ klein darunter
    /// (Blindtest v6: vorher 7 Zeilen um den Bogen; v22: frühester Beginn und Dauer in den Ausklapper).
    private var forecastCard: some View {
        let f = forecast
        let text = ForecastText(f, today: today, showFertile: showFertile, conceive: settings.goal == .conceive)
        return Card(spacing: 0) {
            arcBlock(f)
                .padding(.bottom, 8)
            VStack(spacing: 4) {
                mainLine(text.main)
                // Höchstens eine graue Zeile (Blindtest v22, Maßnahme 3): während der Periode oder bei Verspätung
                // `detail`, im Kinderwunsch oder im fruchtbaren Fenster das Fenster; „Frühestens“ und „Dauer“ stehen im
                // Ausklapper.
                ForEach([text.detail, text.fertile].compactMap { $0 }.prefix(1), id: \.self) { line in
                    Text(line)
                        .font(Typo.label)
                        .foregroundStyle(Palette.mute)
                }
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            reasonToggle(f, more: text.more)
                .padding(.top, 2)
            // „+ Eintragen“ als letzte Zeile der Karte (Blindtest v21, Maßnahme 2: vorher „Karte – Knopf – Liste“).
            addButton
                .padding(.top, 8)
        }
    }

    /// Hauptzeile „Periode in 6 Tagen · ca. 25. Dez.“: passt sie in eine Zeile, mit Trennpunkt; sonst die Teile
    /// untereinander ohne Punkt (Blindtest v22, F2, NL: „Menstruatie over 6 dagen ·“ / „ca. 25 dec“ – der geschützte
    /// Punkt hing am Ende der ersten Zeile). `ViewThatFits` misst nur die Breite, ohne Verkleinern der Schrift.
    @ViewBuilder private func mainLine(_ main: String) -> some View {
        let parts = NoBreak.parts(main)
        if parts.count > 1 {
            ViewThatFits(in: .horizontal) {
                Text(main)
                    .lineLimit(1)
                VStack(spacing: 2) {
                    ForEach(Array(parts.enumerated()), id: \.offset) { _, part in
                        Text(part)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .font(Typo.emphasis)
            .foregroundStyle(Palette.ink)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(main)
        } else {
            Text(main)
                .font(Typo.emphasis)
                .foregroundStyle(Palette.ink)
        }
    }

    /// Zyklus-Bogen des laufenden Zyklus (eine Datenquelle mit Kalender und Vorausschau: `Forecast`). Der Bogen ist
    /// genau ein Zyklus (Tag 1 bis Ø-Länge, bei Verspätung bis heute): „heute“ steht bei Tag/Länge, wie die Mitte sagt
    /// („24 von ca. 29“, Blindtest v7). Wo die nächste Periode beginnt, zeigt das hohle runde Ende rechts.
    /// Blindtest v22 (Maßnahme 3): drei statt vier Beschriftungen. Das Wort „heute“ am Punkt entfällt: Die große Zahl in
    /// der Mitte („Zyklustag 24“) sagt schon, wo heute ist, und der Punkt ist überall in der App der Heute-Kreis
    /// (Kalender, Zeitleiste, Menüleisten-Zeichen). „nächste Periode“ bleibt: Nur dieses Wort erklärt den hohlen Ring;
    /// die Zeile darunter nennt zwar das Datum, aber nicht, wo es auf dem Bogen liegt. Nebenbei entfällt die
    /// Platzsuche für lange Wörter wie „aujourd’hui“ (v19–v21). VoiceOver liest weiter „Tag 24 von etwa 29“.
    @ViewBuilder private func arcBlock(_ f: Forecast) -> some View {
        if let model = RulerModel.current(spans: spans, forecast: f, showFertile: showFertile) {
            let arc = ArcDays.make(model: model, forecast: f)
            CycleArc(days: arc.days, periodDays: arc.periodDays, today: arc.today, fertile: arc.fertile,
                     ovulation: arc.ovulation, nextPeriod: nil,
                     periodLabel: T("legend.period"),
                     fertileLabel: arc.fertile == nil ? nil : T("arc.fertile"),
                     ovulationLabel: arc.ovulation == nil ? nil : T("arc.ovulation"),
                     nextLabel: arc.endCap ? T("arc.next") : nil,
                     centerTop: T("arc.cycleDay"),
                     centerNumber: "\(arc.today)", centerBottom: T("arc.of", f.cycleLength),
                     endCap: arc.endCap)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(arcAccessibility(arc, f))
        }
    }

    /// „Zyklusbogen: Tag 24 von etwa 29“. Die Spanne steht in der Zeile darunter (eigenes VoiceOver-Element).
    private func arcAccessibility(_ arc: ArcDays, _ f: Forecast) -> String {
        T("arc.a11y", arc.today, f.cycleLength)
    }

    /// Kleine Zeile „Wie berechnet?“: klappt den Satz auf, worauf die Schätzung beruht, darunter je eine Zeile
    /// „Frühestens …“ und „Dauer Ø …“ (`more`, Blindtest v22: vorher als „·“-Kette unter der Hauptzeile).
    private func reasonToggle(_ f: Forecast, more: [String]) -> some View {
        VStack(spacing: 4) {
            Button {
                withAnimation(Motion.selectAnimation) { showReason.toggle() }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 14, weight: .regular))
                        .accessibilityHidden(true)
                    Text(T("today.how"))
                        .font(Typo.label)
                    Image(systemName: showReason ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .regular))
                        .accessibilityHidden(true)
                }
                .foregroundStyle(Palette.mute)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(showReason ? T("hist.tally.open") : T("hist.tally.closed"))
            if showReason {
                VStack(spacing: 4) {
                    ForEach(more, id: \.self) { line in
                        Text(line)
                    }
                    Text(reasonLine(f))
                        .padding(.top, more.isEmpty ? 0 : 4)
                }
                .font(Typo.label)
                .foregroundStyle(Palette.mute)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity)
    }

    /// Worauf die Schätzung beruht, ehrlich für 0, 1 und wenige Zyklen und bei großen Schwankungen.
    private func reasonLine(_ f: Forecast) -> String {
        let lengths = Array(CycleMath.cycleLengths(spans).suffix(CycleMath.maxCyclesForAverage))
        guard let lo = lengths.min(), let hi = lengths.max() else {
            return T("today.reason.usual", f.cycleLength) + " " + T("today.reason.none")
        }
        if lengths.count == 1 { return T("today.reason.single", lo) + " " + T("today.reason.few") }
        var reason = T("today.reason.range", lengths.count, lo, hi)
        if lengths.count < 3 { reason += " " + T("today.reason.few") }
        if hi - lo > 7 { reason += " " + T("today.reason.irregular") }
        return reason
    }

    /// Ruhige Zeile: „Periode hat heute begonnen“ außerhalb von ±3 Tagen, „Periode ist vorbei“ während der Periode.
    @ViewBuilder private var quietPeriodRow: some View {
        if let last = spans.last, forecast.periodDay != nil {
            if endedTick >= 0, Diary.endedFlag(last.start) {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark").font(.system(size: 15, weight: .regular)).accessibilityHidden(true)
                    Text(T("today.end"))
                }
                .font(Typo.body)
                .foregroundStyle(Palette.mute)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .padding(.horizontal, 4)
            } else {
                Button { Diary.endPeriod(startedOn: last.start); endedTick += 1; Haptics.tap() } label: {
                    quietRowLabel(T("today.end"))
                }
                .buttonStyle(.plain)
            }
        } else {
            Button { startPeriodTapped() } label: { quietRowLabel(T("today.start")) }
                .buttonStyle(.plain)
        }
    }

    private func quietRowLabel(_ title: String) -> some View {
        HStack(spacing: 12) {
            LineIcon(systemImage: "drop", color: Palette.coralText)
            Text(title)
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            Chevron()
        }
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
        .contentShape(Rectangle())
    }

    /// Knopftext mit feinem Tropfen davor.
    private func dropLabel(_ title: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "drop")
                .font(.system(size: 17, weight: .light))
                .foregroundStyle(Palette.coralText)
                .accessibilityHidden(true)
            Text(title)
        }
    }

    private func startPeriodTapped() {
        startPeriodToday()
        core.notePositiveMoment()
        Achievements.evaluate(periods: Diary.periodSpans(Diary.all(context)), hasEntries: true, badges: badges)
    }

    // MARK: Eintragen

    /// Der eine Weg zum Eintragen auf Heute: schlanke, gefüllte Pille in Koralle, mittig (ein Tipp; Prüfung Zugang 2,
    /// 19.12.: vorher über die ganze Breite getönt mit Rand, zwei gleich starke Blöcke neben dem Bogen). Vor der ersten
    /// Periode ruhig, weil dort „Erste Periode eintragen“ der Hauptknopf ist. Seit Blindtest v21 unten in der
    /// Bogen-Karte (unter „Wie berechnet?“), nur ohne Vorausschau (Pause, keine Periode) einzeln unter der Karte.
    private var addButton: some View {
        Button(action: onAdd) {
            HStack(spacing: 8) {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .semibold))
                    .accessibilityHidden(true)
                Text(T("entry.add"))
            }
        }
        .buttonStyle(PillButtonStyle(kind: spans.isEmpty && !settings.paused ? .quiet : .slim))
    }

    // MARK: Letzte Einträge

    /// Nur Anzeige (eintragen über `addButton`). Intimes steht nicht offen auf der Startseite (Blindtest v10: „Ausfluss: wie
    /// Eiweiß · viel Lust“ sah jede, der man das Handy zeigt): offen nur Blutung, Stimmung und Körper, der Rest als Zahl
    /// („+2 weitere Angaben“), Einzelheiten im Kalender.
    private var entriesBlock: some View {
        let todayLog = logs.first { $0.day == today }
        let earlier = Array(logs.filter { $0.day < today && !$0.isEmpty }.suffix(2).reversed())
        return Card {
            CardHeader(T("today.entries"))
                .padding(.bottom, 10)
            Hairline()
            if let text = summary(todayLog) {
                entryRow(T("today.title"), text: text, muted: false)
            } else {
                // Blindtest v15: „Noch nichts eingetragen“ allein las sich wie ein leerer Zustand über den Einträgen
                // darunter. Jetzt wie jede Zeile: Tag oben („Heute“), darunter grau „Noch nichts für heute eingetragen“.
                entryRow(T("today.title"), text: T("today.entries.none"), muted: true)
            }
            ForEach(earlier, id: \.day) { log in
                Hairline()
                entryRow(log.day.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(AppLanguageChoice.locale)),
                         text: summary(log) ?? "", muted: true)
            }
        }
    }

    /// Zeile „Heute“ mit den Stichworten darunter („Kopfschmerz · gereizt“) und Pfeil rechts. Immer zweizeilig (Datum
    /// oben, Stichworte darunter, beliebig viele Zeilen): Blindtest v9 – „Ausfluss: wie Eiweiß · viel Lust“ stand
    /// rechts bündig am Kartenrand und wäre bei großer Schrift abgeschnitten worden.
    private func entryRow(_ label: String, text: String, muted: Bool) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(Typo.body)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if !text.isEmpty {
                    Text(text)
                        .font(Typo.label)
                        .foregroundStyle(muted ? Palette.mute : Palette.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// „mittel · Krämpfe · gereizt · +2 weitere“ bzw. „3 Angaben“ (`EntrySummary`).
    private func summary(_ log: DayLog?) -> String? {
        guard let log, !log.isEmpty else { return nil }
        let s = EntrySummary.make(flow: log.flow, isPeriod: log.isPeriod, symptoms: log.symptoms,
                                  temperature: log.temperature, note: log.note, declined: log.declined.count)
        return s.text
    }

    // MARK: Phase und Erinnerung (ohne eigene Karte: kein zusammengehöriger Bereich)

    private var notesBlock: some View {
        let f = forecast
        let plan = ReminderPlan.load()
        let next = plan.dates(for: f, settings: settings)
        let reminderText: String = {
            if let p = next.period { return T("tile.reminder.period", p.shortDay) }
            if plan.pill { return T("tile.reminder.pill", String(format: "%02d:%02d", plan.pillHour, plan.pillMinute)) }
            return T("tile.reminder.none")
        }()
        let phaseText: String = (settings.paused ? nil : f.phase).map { phase in
            phase == .fertile && !showFertile ? CyclePhase.follicular.detail : phase.detail
        } ?? T("tile.phase.none")
        return VStack(alignment: .leading, spacing: 0) {
            RuledRow(T("tile.phase")) {
                Text(phaseText).font(Typo.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            }
            RuledRow(T("tile.reminder"), showsLine: false) {
                Text(reminderText).font(Typo.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 4)
    }

    /// „Periode hat heute begonnen“: eintragen und „Rückgängig“ für eine Weile anbieten.
    private func startPeriodToday() {
        let undo = Diary.startPeriod(on: today, in: context)
        Haptics.success()
        showUpdated()
        withAnimation(Motion.selectAnimation) { startUndo = undo }
        Task {
            try? await Task.sleep(nanoseconds: 12_000_000_000)
            if startUndo == undo { withAnimation(Motion.selectAnimation) { startUndo = nil } }
        }
    }

    private var undoRow: some View {
        HStack(spacing: 12) {
            Text(T("today.start.done"))
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                if let undo = startUndo { Diary.undoStart(undo, in: context) }
                withAnimation(Motion.selectAnimation) { startUndo = nil; updatedNote = false }
                Haptics.tap()
            } label: {
                Text(T("today.undo"))
                    .font(Typo.bodyStrong)
                    .foregroundStyle(Palette.coralText)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .cardStyle(padding: 16)
        .transition(.opacity)
    }

    /// Kurze Rückmeldung „Vorausschau aktualisiert“ nach dem Eintragen (Leitbild: „Predictions updated“).
    private func showUpdated() {
        withAnimation(Motion.selectAnimation) { updatedNote = true }
        Task {
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            withAnimation(Motion.selectAnimation) { updatedNote = false }
        }
    }

    // MARK: Erste Periode, Pause

    private var firstPeriodBlock: some View {
        Card(spacing: PremiumMetrics.row) {
            Text(T("today.first.title"))
                .font(Typo.sheetTitle)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("today.first.body"))
                .font(Typo.body)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
            CycleArc(days: settings.usualCycle, periodDays: 0, today: nil, fertile: nil, ovulation: nil, nextPeriod: nil)
            Button { pickFirst = true } label: { Text(T("today.first.button")) }
                .buttonStyle(PillButtonStyle())
            Button { startPeriodToday() } label: { dropLabel(T("today.start")) }
                .buttonStyle(PillButtonStyle(kind: .quiet))
        }
    }

    private var pausedBlock: some View {
        Card(spacing: PremiumMetrics.row) {
            Text(T("paused.title"))
                .font(Typo.sheetTitle)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("paused.body"))
                .font(Typo.body)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                settings.paused = false
                settings.save()
            } label: { Text(T("paused.resume")) }
                .buttonStyle(PillButtonStyle(kind: .quiet))
        }
    }
}

/// Erste Periode nachtragen: Beginn wählen, die üblichen Tage werden als Periode eingetragen.
struct FirstPeriodPicker: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let usualPeriod: Int
    @State private var start = CycleMath.add(-14, to: .now)

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker(T("first.start"), selection: $start, in: CycleMath.add(-90, to: .now)...Date.now, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .tint(Palette.coralText)
                } footer: { Text(T("first.footer", usualPeriod)).font(Typo.note) }
            }
            .scrollContentBackground(.hidden)
            .appBackground()
            .navigationTitle(T("today.first.button"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) { SheetTitle(text: T("today.first.button")) }
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        let days = (0..<usualPeriod).map { CycleMath.add($0, to: start) }.filter { $0 <= CycleMath.day(.now) }
                        for d in days { Diary.ensureLog(for: d, in: context).isPeriod = true }
                        if let s = days.first { Diary.endPeriod(startedOn: s) }
                        try? context.save()
                        Haptics.success()
                        dismiss()
                    }
                }
            }
        }
    }
}
