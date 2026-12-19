import SwiftUI
import SwiftData
import PhotoCore

/// Kalender (Entwürfe v3, Kalender-a): Monatskopf mit zwei runden Pfeilen und Wischen (Abstimmung Einbau Nr. 3), ein
/// ruhiges Monatsraster ohne Linien, darunter durchgehende Bänder (gefüllt = eingetragen, gestreift = erwartet ab dem
/// erwarteten Beginn für die Ø-Dauer, wie auf „Heute“; Punktlinie = möglicher früherer Beginn davor, mündet in den Balken),
/// fruchtbare Tage als schmales himmelblaues Band, Eisprung als dunkelblaue Raute; Legende, Karte für den gewählten Tag mit dem Zykluslineal seines
/// Zyklus (Design v3.1) und „Was kommt“ (eine Datenquelle mit „Heute“). Alles Geschätzte ist als „geschätzt“ beschriftet.
struct CalendarView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var month = CycleMath.calendar.date(from: CycleMath.calendar.dateComponents([.year, .month], from: .now)) ?? .now
    @State private var editing = false
    @State private var editDays: Set<Date> = []
    @State private var selected: Date? = CycleMath.day(.now)
    /// Zeilenhöhe des Rasters (Blindtest v7: kompakter, damit die Tageskarte früher sichtbar ist). 62 pt: Ziffernkreis 38
    /// (Eintrags-Punkt darin), 2 pt, Bänder-Zeile 10, dann 12 pt Luft plus 4 pt Zeilenabstand bis zur nächsten Woche
    /// (Blindtest v15: Bänder gehören sichtbar zur Zeile darüber; vom Band zur eigenen Ziffer ≈ 14 pt, zur nächsten ≈ 28 pt).
    @ScaledMetric(relativeTo: .title3) private var rowHeight: CGFloat = 62
    let onAdd: (Date) -> Void

    private var settings: CycleSettings { CycleSettings.load() }
    private var today: Date { CycleMath.day(.now) }

    typealias Marks = (period: Set<Date>, possible: Set<Date>, forecast: Set<Date>, fertile: Set<Date>, ovulation: Set<Date>,
                       entries: Set<Date>)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    monthHeader
                    // Legende direkt am Raster, der Knopf danach (Blindtest v12: der Knopf trennte das Raster von
                    // seiner Legende). Abstand Raster–Legende 12 statt 20 pt, damit beide als eins gelesen werden.
                    VStack(alignment: .leading, spacing: 12) {
                        weekGrid
                            .simultaneousGesture(swipe)
                        if !editing {
                            legend
                        }
                    }
                    if editing {
                        editBar
                    } else {
                        addButton
                        if let selected { dayBlock(selected) }
                        upcoming
                        EstimateNote()
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, Leicht.pageBottom)
            }
            .appBackground()
            .toolbar(.hidden, for: .navigationBar)
        }
        // Blindtest v21 (F2): Grund-Streifen über der Leiste außen am NavigationStack, nicht am ScrollView.
        .fadesAboveTabBar()
    }

    // MARK: Kopf

    /// Monatskopf: „Dezember 2026“ mit zwei runden Pfeilen (je 44 pt), darunter „Zurück zu heute“ und
    /// „Periodentage bearbeiten“.
    private var monthHeader: some View {
        let cal = CycleMath.calendar
        return VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center, spacing: 12) {
                (Text(month.formatted(.dateTime.month(.wide).locale(AppLanguageChoice.locale)))
                    .foregroundColor(Palette.ink)
                 + Text(verbatim: " \(cal.component(.year, from: month))")
                    .foregroundColor(Palette.mute))
                    .font(Typo.title)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityLabel(month.monthYear)
                    .accessibilityAddTraits(.isHeader)
                RoundIconButton(systemImage: "chevron.left", label: T("cal.prev")) { shift(-1) }
                RoundIconButton(systemImage: "chevron.right", label: T("cal.next")) { shift(1) }
            }
            .padding(.horizontal, 4)
            HStack(alignment: .center, spacing: 12) {
                if !cal.isDate(month, equalTo: today, toGranularity: .month) {
                    Button {
                        withAnimation(Motion.selectAnimation) {
                            month = cal.date(from: cal.dateComponents([.year, .month], from: today)) ?? today
                            selected = today
                        }
                    } label: {
                        Text(T("cal.backToday"))
                            .font(Typo.bodyStrong)
                            .foregroundStyle(Palette.coralText)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                Spacer(minLength: 8)
                if !editing {
                    Button { startEdit() } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "pencil")
                                .font(.system(size: 13, weight: .regular))
                                .accessibilityHidden(true)
                            Text(T("cal.edit"))
                                .font(Typo.label)
                                .multilineTextAlignment(.center)
                        }
                        .foregroundStyle(Palette.ink)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Palette.surface, in: Capsule())
                        .overlay(Capsule().strokeBorder(Palette.line, lineWidth: 1))
                        .frame(minHeight: 44)
                        .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 4)
        }
        .padding(.top, PremiumMetrics.tight)
    }

    /// Waagrecht wischen: nach links = nächster Monat, nach rechts = voriger. Senkrechtes Scrollen bleibt frei.
    private var swipe: some Gesture {
        DragGesture(minimumDistance: 24)
            .onEnded { value in
                let dx = value.translation.width
                let dy = value.translation.height
                guard abs(dx) > 60, abs(dx) > abs(dy) * 1.5 else { return }
                shift(dx < 0 ? 1 : -1)
                Haptics.tick()
            }
    }

    private func shift(_ by: Int) {
        if let m = CycleMath.calendar.date(byAdding: .month, value: by, to: month) { withAnimation(Motion.selectAnimation) { month = m } }
    }

    // MARK: Wochenraster

    /// Montage der Wochen, die den Monat berühren.
    private var weekStarts: [Date] {
        let cal = CycleMath.calendar
        let count = cal.range(of: .day, in: .month, for: month)?.count ?? 30
        let lead = (cal.component(.weekday, from: month) + 5) % 7
        let first = CycleMath.add(-lead, to: month)
        let weeks = (lead + count + 6) / 7
        return (0..<weeks).map { CycleMath.add($0 * 7, to: first) }
    }

    private var marks: Marks {
        let s = settings
        let spans = Diary.periodSpans(logs)
        let period = Set(logs.filter(\.isPeriod).map(\.day))
        let entries = Set(logs.filter { log in
            !log.symptomsRaw.isEmpty || !log.note.isEmpty || log.temperature != nil || !(log.declinedRaw ?? "").isEmpty
        }.map(\.day))
        guard !spans.isEmpty, !s.paused else { return (period, [], [], [], [], entries) }
        let p = CycleMath.projected(periods: spans, today: today, usualCycle: s.usualCycle, usualPeriod: s.usualPeriod, cycles: 3)
        let showFertile = s.showFertile && FertileWindow.enabled
        // Erwartete Periode genau wie auf „Heute“: ab dem erwarteten Beginn, so viele Tage wie die Ø-Dauer
        // (`NextPeriod`, Blindtest v6: vorher ab dem frühesten Beginn der Spanne, dadurch ein Tag zu lang).
        let forecast = p.period
        // Möglicher früherer Beginn: nur die Tage der Spanne vor dem erwarteten Tag (der 23. bei „Spanne 23.–25.“,
        // erwartet 24.), als Punktlinie auf der Höhe der Bänder, die am gestreiften Balken endet. Blindtest v13: Die
        // Punktlinie über die ganze Spanne in eigener Zeile lag unter den Streifen 24./25. – zwei Zeichen übereinander.
        let f = CycleMath.forecast(periods: spans, today: today, usualCycle: s.usualCycle, usualPeriod: s.usualPeriod)
        let possible = NextPeriod.possibleEarly(f, today: today).subtracting(period).subtracting(forecast)
        return (period, possible, forecast.subtracting(period), showFertile ? p.fertile : [], showFertile ? p.ovulation : [],
                entries)
    }

    private var weekGrid: some View {
        let m = marks
        let symbols = weekdaySymbols
        let starts = weekStarts
        return VStack(spacing: 4) {
            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { i in
                    Text(symbols[i])
                        .font(Typo.label)
                        .foregroundStyle(Palette.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 4)
            .accessibilityHidden(true)
            ForEach(starts, id: \.self) { monday in
                weekRow(monday, m)
            }
        }
    }

    private func weekRow(_ monday: Date, _ m: Marks) -> some View {
        HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { i in
                dayCell(CycleMath.add(i, to: monday), m, column: i)
            }
        }
        .frame(height: rowHeight)
    }

    private var weekdaySymbols: [String] {
        var cal = CycleMath.calendar
        cal.locale = AppLanguageChoice.locale
        let s = cal.shortStandaloneWeekdaySymbols
        return Array(s[1...]) + [s[0]]
    }

    private func dayCell(_ d: Date, _ m: Marks, column: Int) -> some View {
        let isPeriod = editing ? editDays.contains(d) : m.period.contains(d)
        let prev = CycleMath.add(-1, to: d), next = CycleMath.add(1, to: d)
        // Bänder enden an jedem Wochenrand mit runder Kappe (Blindtest v15): Jede Zeile trägt nur ihre eigenen Tage, eine
        // Zeile beginnt nie am linken Rand vor der ersten Tageszelle (`CalendarBands.joinsBefore/After`). Vorher (v13)
        // liefen sie bis an den Rand und blendeten weich aus – das las sich wie eine Linie ab dem Bildschirmrand.
        let periodBefore = editing ? editDays.contains(prev) : m.period.contains(prev)
        let periodAfter = editing ? editDays.contains(next) : m.period.contains(next)
        let isFuture = d > today
        let inMonth = isInMonth(d)
        // Regel Nachbarmonat (Blindtest v15, `CalendarBands.visible`): Eingetragenes (Periode, Eintrags-Punkt) steht auch
        // an Tagen des Nachbarmonats, das Band in voller Farbe, nur die Ziffer gedimmt (Blindtest v19); Vorausberechnetes (Periode, früher möglich, fruchtbar,
        // Eisprung) nur im gezeigten Monat (Blindtest v7: sonst stand am 3. Jan. ein einzelnes Blau).
        let showsLogged = CalendarBands.visible(.logged, inMonth: inMonth, editing: editing)
        let showsEstimate = !editing && CalendarBands.visible(.estimate, inMonth: inMonth, editing: editing)
        let prevEstimate = !editing && CalendarBands.visible(.estimate, inMonth: isInMonth(prev), editing: editing)
        let nextEstimate = !editing && CalendarBands.visible(.estimate, inMonth: isInMonth(next), editing: editing)
        let forecastBefore = prevEstimate && m.forecast.contains(prev)
        let forecastAfter = nextEstimate && m.forecast.contains(next)
        let isPossible = !isPeriod && m.possible.contains(d)
        // Die Punktlinie mündet in den gestreiften Balken: am letzten möglichen Tag vor dem erwarteten Tag läuft sie bis
        // an den Zellrand (der Balken beginnt 4 pt dahinter), sonst endet sie mit Luft.
        let possibleBefore = prevEstimate && m.possible.contains(prev)
        let possibleAfter = nextEstimate && (m.possible.contains(next) || m.forecast.contains(next))
        let fertileBefore = prevEstimate && m.fertile.contains(prev)
        let fertileAfter = nextEstimate && m.fertile.contains(next)
        return Button {
            if editing {
                guard !isFuture else { return }
                if editDays.contains(d) { editDays.remove(d) } else { editDays.insert(d) }
                Haptics.tick()
            } else {
                selected = d
            }
        } label: {
            DayCell(day: CycleMath.calendar.component(.day, from: d),
                    isPeriod: showsLogged && isPeriod,
                    isForecast: showsEstimate && !isPeriod && m.forecast.contains(d),
                    isPossible: showsEstimate && isPossible,
                    isFertile: showsEstimate && m.fertile.contains(d),
                    joinsBefore: CalendarBands.joinsBefore(column: column, previousMarked: isPeriod ? periodBefore : forecastBefore),
                    joinsAfter: CalendarBands.joinsAfter(column: column, nextMarked: isPeriod ? periodAfter : forecastAfter),
                    fertileJoinsBefore: CalendarBands.joinsBefore(column: column, previousMarked: fertileBefore),
                    fertileJoinsAfter: CalendarBands.joinsAfter(column: column, nextMarked: fertileAfter),
                    possibleJoinsBefore: CalendarBands.joinsBefore(column: column, previousMarked: possibleBefore),
                    possibleJoinsAfter: CalendarBands.joinsAfter(column: column, nextMarked: possibleAfter),
                    isOvulation: showsEstimate && m.ovulation.contains(d),
                    hasEntry: showsLogged && !editing && m.entries.contains(d),
                    isToday: d == today,
                    isSelected: !editing && selected == d,
                    dimmed: !inMonth || (editing && isFuture))
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, minHeight: 44)
        .accessibilityLabel(accessibility(d, m, isPeriod: isPeriod))
        .accessibilityAddTraits(selected == d ? [.isSelected] : [])
    }

    private func isInMonth(_ d: Date) -> Bool {
        CycleMath.calendar.isDate(d, equalTo: month, toGranularity: .month)
    }

    private func accessibility(_ d: Date, _ m: Marks, isPeriod: Bool) -> String {
        var parts = [d.longDay]
        // Nachbarmonat: nur Eingetragenes, wie im Raster (`CalendarBands.visible`).
        guard editing || isInMonth(d) else {
            if isPeriod { parts.append(T("legend.measured")) }
            if m.entries.contains(d) { parts.append(T("legend.entry")) }
            return parts.joined(separator: ", ")
        }
        if isPeriod { parts.append(T("legend.measured")) }
        if m.possible.contains(d) { parts.append(T("legend.possible")) }
        if m.forecast.contains(d) { parts.append(T("legend.forecast")) }
        if m.ovulation.contains(d) { parts.append(T("legend.ovulation")) } else if m.fertile.contains(d) { parts.append(T("legend.fertile")) }
        if m.entries.contains(d) { parts.append(T("legend.entry")) }
        return parts.joined(separator: ", ")
    }

    /// Legende nur mit dem, was im Raster zu sehen ist (Blindtest v7 und v10: „Periode (eingetragen)“ stand da, obwohl im
    /// Monat keine eingetragene Periode lag; die Zeitleiste der Tageskarte zählt nicht mit). Eingetragenes zählt auch an
    /// den sichtbaren Tagen des Nachbarmonats (30. Nov.), Vorausberechnetes nur im Monat – dieselbe Regel wie im Raster.
    /// Höchstens vier Einträge (Blindtest v15): „früher möglich“ steckt im Zeichen der Vorausberechnung (Punkte vor den
    /// Streifen), der Eisprung im Zeichen der fruchtbaren Tage (Raute auf dem Band). Ohne Markierung entfällt sie.
    /// Blindtest v19 (vier Zeilen waren schwer): knappe Wörter neben den Zeichen („Periode“, „erwartet“, „fruchtbar ·
    /// Eisprung“, „Eintrag“ nur mit Eintrag im Raster); der Hinweis „Geschätzt · nicht zur Verhütung“ steht seit
    /// Blindtest v21 immer in eigener Zeile darunter. Seit Blindtest v22 stehen die Einträge fest in zwei Spalten
    /// (vorher freier Fluss, der je Sprache anders umbrach). Den Hinweis gibt es auch ohne
    /// Zeichen (Prüfung Zugang 2: „geschätzt“ gehört an die Legende, nicht erst ganz unten).
    @ViewBuilder private var legend: some View {
        let m = marks
        let starts = weekStarts
        let gridStart = starts.first ?? month
        let gridEnd = CycleMath.add(starts.count * 7 - 1, to: gridStart)
        let kinds = CalendarLegend.kinds(period: m.period, possible: m.possible, forecast: m.forecast, fertile: m.fertile,
                                         ovulation: m.ovulation, entries: m.entries, inMonth: isInMonth,
                                         inGrid: { $0 >= gridStart && $0 <= gridEnd })
        // Blindtest v21 (F1): Der Hinweis stand im Fluss direkt hinter „Eintrag“ und las sich wie „Eintrag geschätzt“
        // (DE, PT), in IT dagegen in eigener Zeile. Jetzt in allen Sprachen immer eigene Zeile unter den Einträgen.
        VStack(alignment: .leading, spacing: 8) {
            // Blindtest v22 (F5): Der freie Fluss brach ungleich um (DE/PT: dritte Zeile nur „Eintrag“, IT anders).
            // Jetzt fest zwei Spalten in allen Sprachen, Zeile für Zeile ausgerichtet (`Grid`); ein langes Wort bricht
            // innerhalb seiner Spalte um, die Ordnung bleibt.
            if !kinds.isEmpty {
                Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 8) {
                    ForEach(Array(stride(from: 0, to: kinds.count, by: 2)), id: \.self) { i in
                        GridRow {
                            legendCell(kinds[i])
                            if i + 1 < kinds.count {
                                legendCell(kinds[i + 1])
                            } else {
                                Color.clear
                                    .gridCellUnsizedAxes([.horizontal, .vertical])
                            }
                        }
                    }
                }
            }
            Text(T("cal.legend.note"))
                .font(Typo.note)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 4)
    }

    /// Eine Zelle der zweispaltigen Legende: so breit wie die halbe Zeile, oben bündig.
    private func legendCell(_ kind: LegendItem.Kind) -> some View {
        LegendItem(kind: kind, title: legendTitle(kind))
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Knappe Wörter (Blindtest v19): Das Zeichen sagt gefüllt = eingetragen, gestreift = erwartet, Punkte = früher
    /// möglich; „geschätzt“ steht einmal im Hinweis am Ende der Legende, nicht an jedem Eintrag (Blindtest v4).
    private func legendTitle(_ kind: LegendItem.Kind) -> String {
        switch kind {
        case .period: return T("cal.legend.period")
        case .possible: return T("legend.possible")
        case .forecast, .forecastEarly: return T("cal.legend.forecast")
        case .fertile: return T("cal.legend.fertile")
        case .fertileOvulation: return T("cal.legend.fertileOvulation")
        case .ovulation: return T("legend.ovulation.plain")
        case .entry: return T("legend.entry")
        }
    }

    // MARK: Bearbeiten

    private var editBar: some View {
        Card(spacing: PremiumMetrics.row) {
            Text(T("cal.edit.hint"))
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: PremiumMetrics.row) {
                Button { editing = false } label: { Text(T("common.cancel")) }
                    .buttonStyle(PillButtonStyle(kind: .quiet))
                Button { saveEdit() } label: { Text(T("common.save")) }
                    .buttonStyle(PillButtonStyle())
            }
        }
    }

    // MARK: Gewählter Tag

    /// Zyklustag eines Tages (1 = erster Periodentag), nil ohne Periode davor oder nach mehr als 60 Tagen.
    private func cycleDay(_ d: Date) -> Int? {
        guard let start = Diary.periodSpans(logs).last(where: { $0.start <= d })?.start else { return nil }
        let n = CycleMath.days(from: start, to: d) + 1
        return n <= 60 ? n : nil
    }

    /// Tagesbereich unter dem Kalender: Datum, Zyklustag, Zeitleiste, Schätzung, Angaben (eintragen über `addButton`).
    private func dayBlock(_ d: Date) -> some View {
        let log = logs.first { $0.day == d }
        let hasLog = log.map { !$0.isEmpty } ?? false
        return Card {
            dayHeader(d)
                .padding(.bottom, 6)
            dayRuler(d)
            estimateRow(d)
            if let log, hasLog {
                loggedRows(log)
            } else {
                Text(T("cal.day.empty"))
                    .font(Typo.body)
                    .foregroundStyle(Palette.mute)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
        }
    }

    /// Kopf der Tageskarte: Datum und „Zyklustag 24“ in einer Zeile, wenn beides ungekürzt passt, sonst der Zyklustag
    /// unter dem Datum (Blindtest v19, Portugiesisch: „sábado, 19 de / dezembro“ brach neben „Dia do ciclo 24“ um).
    /// Ohne Verkleinern der Schrift: In `ViewThatFits` kein `minimumScaleFactor` (Fotolauf 26: leere Seiten).
    @ViewBuilder private func dayHeader(_ d: Date) -> some View {
        if let cd = cycleDay(d) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(d.longDay)
                        .font(Typo.sheetTitle)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 0)
                    Text(T("today.cycleDay", cd))
                        .font(Typo.label)
                        .foregroundStyle(Palette.mute)
                        .lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(d.longDay)
                        .font(Typo.sheetTitle)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("today.cycleDay", cd))
                        .font(Typo.label)
                        .foregroundStyle(Palette.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        } else {
            CardHeader(d.longDay)
        }
    }

    // MARK: Eintragen

    /// Der eine Weg zum Eintragen im Kalender: schlanke, gefüllte Pille in Koralle unter Raster und Legende (ein Tipp;
    /// Prüfung Zugang 2, 19.12.: nicht mehr vollbreit getönt), für den gewählten
    /// Tag („Eintragen · 17. Dez.“), bei einem Tag in der Zukunft für heute. Mit Eintrag „Bearbeiten · 17. Dez.“.
    /// Ersetzt die Textzeile unten in der Tageskarte (lag unter dem sichtbaren Bereich).
    private var addButton: some View {
        let target = selected.map { $0 <= today ? $0 : today } ?? today
        let hasLog = logs.first { $0.day == target }.map { !$0.isEmpty } ?? false
        let title: String = {
            if target == today { return hasLog ? T("cal.add.editToday") : T("entry.add") }
            return hasLog ? T("cal.add.edit", target.dayMonth) : T("cal.add.new", target.dayMonth)
        }()
        return Button { onAdd(target) } label: {
            HStack(spacing: 8) {
                Image(systemName: hasLog ? "pencil" : "plus")
                    .font(.system(size: 16, weight: .semibold))
                    .accessibilityHidden(true)
                Text(title)
            }
        }
        .buttonStyle(PillButtonStyle(kind: .slim))
    }

    /// Zykluslineal des Zyklus, in dem der gewählte Tag liegt (Markenzeichen wie auf „Heute“): Kreis = gewählter Tag,
    /// gefüllt in Tinte, wenn es heute ist, sonst getönt mit Koralle-Rand wie im Raster.
    @ViewBuilder private func dayRuler(_ d: Date) -> some View {
        let s = settings
        let spans = Diary.periodSpans(logs)
        let showFertile = s.showFertile && FertileWindow.enabled && !s.paused
        let f = CycleMath.forecast(periods: spans, today: today, usualCycle: s.usualCycle, usualPeriod: s.usualPeriod)
        if let model = RulerModel.containing(d, spans: spans, forecast: f, showFertile: showFertile) {
            let showsForecast = !model.isCompleted && !s.paused
            let endLabel = rulerEndLabel(model, showsForecast: showsForecast)
            let markerLabel = d == today ? T("arc.today") : d.dayMonth
            CycleRibbon(days: model.days, periodDays: model.periodDays, today: model.marker,
                        fertile: showsForecast ? model.fertile : nil, ovulation: showsForecast ? model.ovulation : nil,
                        nextPeriod: showsForecast ? model.next : nil, possible: showsForecast ? model.possible : nil,
                        startLabel: model.start.dayMonth,
                        ovulationLabel: nil, endLabel: endLabel,
                        todayLabel: markerLabel, markerIsToday: d == today)
                .accessibilityRepresentation {
                    Text(model.isCompleted ? T("ruler.a11y.completed", model.marker ?? 1, model.days)
                                           : T("ruler.a11y.current", model.marker ?? 1, model.days))
                }
                .padding(.vertical, 6)
        }
    }

    /// Beschriftung am Ende des Lineals: letzter Tag (abgeschlossen) bzw. „ca. 18. Dez.“ (laufend, mit Vorausschau).
    private func rulerEndLabel(_ model: RulerModel, showsForecast: Bool) -> String? {
        if model.isCompleted { return CycleMath.add(model.days - 1, to: model.start).dayMonth }
        guard showsForecast, model.next != nil, let next = model.nextStart else { return nil }
        return NoBreak.all(T("today.ribbon.next", next.dayMonth))
    }

    private func valueText(_ s: String) -> some View {
        Text(s).font(Typo.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
    }

    /// Was für diesen Tag nur geschätzt ist (vorausberechnete Periode, fruchtbar, Eisprung).
    @ViewBuilder private func estimateRow(_ d: Date) -> some View {
        let parts = estimateParts(d)
        if !parts.isEmpty {
            RuledRow(T("cal.day.estimate")) { valueText(parts.joined(separator: NoBreak.dot)) }
        }
    }

    private func estimateParts(_ d: Date) -> [String] {
        let m = marks
        var parts: [String] = []
        // Die Zeile heißt schon „Geschätzt“: die Werte ohne zweiten Zusatz.
        if m.possible.contains(d) { parts.append(T("legend.possible")) }
        if m.forecast.contains(d) { parts.append(T("legend.period")) }
        if m.ovulation.contains(d) {
            parts.append(T("legend.ovulation.plain"))
        } else if m.fertile.contains(d) {
            parts.append(T("legend.fertile.plain"))
        }
        return parts
    }

    /// Eingetragene Angaben: Blutung, Merkmale, ausdrücklich „nein“, Temperatur, Notiz.
    @ViewBuilder private func loggedRows(_ log: DayLog) -> some View {
        if let f = log.flow {
            RuledRow(T("group.flow")) { valueText(f.title) }
        } else if log.isPeriod {
            RuledRow(T("group.flow")) { valueText(T("legend.measured")) }
        }
        let symptoms = Symptom.allCases.filter(log.symptoms.contains)
        if !symptoms.isEmpty {
            RuledRow(T("csv.symptoms")) { valueText(symptoms.map(\.standaloneTitle).joined(separator: NoBreak.dot)) }
        }
        let declined = declinedTitles(log.declined)
        if !declined.isEmpty {
            RuledRow(T("cal.day.no")) { valueText(declined.joined(separator: NoBreak.dot)) }
        }
        if let t = log.temperature {
            RuledRow(T("report.col.temp")) { valueText(t.twoDecimals + " °C") }
        }
        if !log.note.isEmpty {
            RuledRow(T("entry.note")) { valueText(log.note) }
        }
    }

    private func declinedTitles(_ set: Set<EntryQuestion>) -> [String] {
        var result: [String] = []
        if set.contains(.flow) { result.append(T("group.flow")) }
        for g in SymptomGroup.allCases where set.contains(.group(g)) { result.append(g.title) }
        return result
    }

    // MARK: Was kommt (geschätzt)

    private struct Upcoming: Identifiable {
        let id: String
        let kind: LegendItem.Kind
        let title: String
        let when: String
        let date: Date
    }

    private var upcomingItems: [Upcoming] {
        let s = settings
        let spans = Diary.periodSpans(logs)
        guard !spans.isEmpty, !s.paused else { return [] }
        let f = CycleMath.forecast(periods: spans, today: today, usualCycle: s.usualCycle, usualPeriod: s.usualPeriod)
        guard let next = f.nextStart else { return [] }
        var items: [Upcoming] = []
        // Derselbe Tag wie auf „Heute“ und am Ende der Zeitleiste (ein Datum statt der Spanne).
        items.append(Upcoming(id: "period", kind: .forecast, title: T("cal.upcoming.start"),
                              when: next.dayMonth, date: next))
        if s.showFertile && FertileWindow.enabled, let upcoming = CycleMath.upcomingFertile(f, today: today) {
            items.append(Upcoming(id: "fertile", kind: .fertile, title: T("cal.upcoming.fertile"),
                                  when: DayRange.text(upcoming.window), date: upcoming.window.lowerBound))
            // Kopfzeile „Was kommt · geschätzt“ deckt alle Zeilen ab: kein „ca.“/„(geschätzt)“ je Zeile.
            items.append(Upcoming(id: "ovulation", kind: .ovulation, title: T("legend.ovulation.plain"),
                                  when: upcoming.ovulation.dayMonth, date: upcoming.ovulation))
        }
        return items.sorted { $0.date < $1.date }
    }

    private var upcoming: some View {
        let items = upcomingItems
        return VStack(alignment: .leading, spacing: 0) {
            CardHeader(T("cal.upcoming"))
                .padding(.horizontal, 4)
                .padding(.bottom, 8)
            Hairline()
            if items.isEmpty {
                Text(T("cal.upcoming.none"))
                    .font(Typo.body)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 10)
            }
            ForEach(items) { item in
                HStack(alignment: .center, spacing: 12) {
                    LegendSwatch(kind: item.kind)
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(item.title).font(Typo.body).foregroundStyle(Palette.ink)
                            Spacer(minLength: 8)
                            Text(item.when).font(Typo.body).foregroundStyle(Palette.ink).monospacedDigit()
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title).font(Typo.body).foregroundStyle(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(item.when).font(Typo.body).foregroundStyle(Palette.ink).monospacedDigit()
                        }
                    }
                }
                .padding(.horizontal, 4)
                .padding(.vertical, 10)
                .frame(minHeight: 48)
                .overlay(alignment: .bottom) { Hairline() }
                .accessibilityElement(children: .combine)
            }
        }
    }

    // MARK: Bearbeiten speichern

    private func startEdit() {
        editDays = Set(logs.filter(\.isPeriod).map(\.day))
        editing = true
    }

    private func saveEdit() {
        let range = CycleMath.add(-400, to: today)...today
        Diary.setPeriodDays(editDays, inMonthsOf: range, in: context)
        // Nachgetragene Perioden gelten als beendet (keine automatische Fortführung).
        for s in CycleMath.spans(fromDays: editDays) where s.end < today { Diary.endPeriod(startedOn: s.start) }
        editing = false
        Haptics.success()
    }
}

/// Ein Tag im Monatsraster: Ziffer mittig (heute schwarzer Kreis, gewählt helle Tönung), Eintrag als Punkt, alle
/// Zeiträume als Bänder unten (Blindtest v7: vorher fruchtbare Tage als Fläche hinter der Ziffer und Perioden als Band,
/// zwei Formsprachen für dasselbe). Gefüllt = Periode, gestreift mit Rand = erwartete Periode, schmal himmelblau =
/// fruchtbar, Raute = Eisprung. Durchgehend, weil die Zellen ohne Abstand stehen; abgerundet am Anfang und Ende.
/// Punktlinie = möglicher früherer Beginn (Blindtest v10) auf der Höhe der Bänder, nur an den Tagen vor dem erwarteten
/// Tag (23.), und mündet in den gestreiften Balken (Blindtest v13: in eigener Zeile unter den Streifen lagen zwei
/// Zeichen übereinander). Der Eintrags-Punkt steht im Ziffernkreis unter der Ziffer. Jede Woche trägt nur ihre Tage:
/// Am Wochenrand enden die Bänder rund (Blindtest v15, statt weicher Ausblendung bis an den Rand wie in v13).
struct DayCell: View {
    let day: Int
    let isPeriod: Bool
    let isForecast: Bool
    /// Möglicher früherer Beginn (Tage vor dem erwarteten Tag): Punktlinie auf der Höhe der Bänder.
    var isPossible: Bool = false
    let isFertile: Bool
    var joinsBefore: Bool = false
    var joinsAfter: Bool = false
    var fertileJoinsBefore: Bool = false
    var fertileJoinsAfter: Bool = false
    var possibleJoinsBefore: Bool = false
    var possibleJoinsAfter: Bool = false
    let isOvulation: Bool
    let hasEntry: Bool
    let isToday: Bool
    let isSelected: Bool
    let dimmed: Bool
    private static let circle: CGFloat = 38

    var body: some View {
        // Bänder direkt unter der Ziffer (2 pt unter dem Kreis), Luft darunter zur nächsten Woche (Blindtest v15: die
        // Linien hingen mittig zwischen zwei Zeilen). Der Eintrags-Punkt sitzt im Ziffernkreis unter der Ziffer.
        VStack(spacing: 0) {
            dayNumber
                .frame(maxWidth: .infinity)
            // Bänder immer in voller Farbe, auch im Nachbarmonat (Blindtest v19: der 30. Nov. stand blassrosa da, die Legende
            // zeigt kräftiges Koralle). Gedimmt ist nur die Ziffer: Sie sagt „anderer Monat“, das Band „Periode“ – wie im
            // Kalender des iPhones, wo Termine im Nachbarmonat ihre Farbe behalten. Im Nachbarmonat stehen nur eingetragene
            // Bänder (`CalendarBands.visible`), keine Vorausberechnung; beim Bearbeiten sind künftige Tage leer.
            bands
                .frame(height: 10)
                .padding(.top, 2)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .contentShape(Rectangle())
    }

    private var dayNumber: some View {
        Text("\(day)")
            .font(Typo.calendarDay)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .foregroundStyle(isToday ? Palette.onInk : Palette.ink)
            // Nur die Ziffer gedimmt (Blindtest v19), nicht Eintrags-Punkt und Auswahlkreis.
            .opacity(dimmed ? 0.4 : 1)
            .frame(width: Self.circle, height: Self.circle)
            .background {
                if isToday {
                    Circle().fill(Palette.ink)
                } else if isSelected {
                    Circle().fill(Palette.coralTint)
                }
            }
            .overlay {
                if isSelected, !isToday { Circle().strokeBorder(Palette.coral, lineWidth: 1.5) }
            }
            .overlay(alignment: .bottom) {
                // Eintrag: Punkt unter der Ziffer im Kreis (wie im Kalender des iPhones), am heutigen Tag hell.
                if hasEntry {
                    Circle()
                        .fill(isToday ? Palette.onInk : Palette.mute)
                        .frame(width: 5, height: 5)
                        .padding(.bottom, 4)
                        .accessibilityHidden(true)
                }
            }
    }

    private var shape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(topLeadingRadius: joinsBefore ? 0 : 5, bottomLeadingRadius: joinsBefore ? 0 : 5,
                               bottomTrailingRadius: joinsAfter ? 0 : 5, topTrailingRadius: joinsAfter ? 0 : 5,
                               style: .continuous)
    }

    private var fertileShape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(topLeadingRadius: fertileJoinsBefore ? 0 : 3, bottomLeadingRadius: fertileJoinsBefore ? 0 : 3,
                               bottomTrailingRadius: fertileJoinsAfter ? 0 : 3, topTrailingRadius: fertileJoinsAfter ? 0 : 3,
                               style: .continuous)
    }

    @ViewBuilder private var bands: some View {
        ZStack {
            if isPossible, !isForecast {
                // Möglicher früherer Beginn: Punktlinie auf der Höhe der Bänder, endet am Zellrand vor dem Balken.
                DotLine()
                    .stroke(Palette.coral, style: DotLine.style)
                    .frame(height: 4)
                    .padding(.leading, possibleJoinsBefore ? -2 : 3)
                    .padding(.trailing, possibleJoinsAfter ? 0 : 3)
            }
            if isFertile, !isPeriod, !isForecast {
                fertileShape.fill(Palette.fertile)
                    .frame(height: 5)
                    .padding(.leading, fertileJoinsBefore ? 0 : 4)
                    .padding(.trailing, fertileJoinsAfter ? 0 : 4)
            }
            if isPeriod {
                shape.fill(Palette.coral)
                    .frame(height: 8)
                    .padding(.leading, joinsBefore ? 0 : 4)
                    .padding(.trailing, joinsAfter ? 0 : 4)
            } else if isForecast {
                Stripes(color: Palette.coral, spacing: 4, lineWidth: 1.2)
                    .clipShape(shape)
                    .overlay(alignment: .top) { Rectangle().fill(Palette.coral).frame(height: 1.2) }
                    .overlay(alignment: .bottom) { Rectangle().fill(Palette.coral).frame(height: 1.2) }
                    .overlay(alignment: .leading) {
                        if !joinsBefore { Rectangle().fill(Palette.coral).frame(width: 1.2) }
                    }
                    .overlay(alignment: .trailing) {
                        if !joinsAfter { Rectangle().fill(Palette.coral).frame(width: 1.2) }
                    }
                    .clipShape(shape)
                    .frame(height: 9)
                    .padding(.leading, joinsBefore ? 0 : 4)
                    .padding(.trailing, joinsAfter ? 0 : 4)
            }
            if isOvulation {
                Diamond()
                    .fill(Palette.ovulation)
                    .overlay(Diamond().stroke(Palette.bg, lineWidth: 1))
                    .frame(width: 10, height: 10)
            }
        }
        .frame(maxWidth: .infinity)
    }

}
