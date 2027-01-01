import Foundation
import SwiftData

/// Lesen und Schreiben des Tagebuchs (SwiftData, nur auf dem Gerät).
@MainActor
enum Diary {
    static func all(_ context: ModelContext) -> [DayLog] {
        (try? context.fetch(FetchDescriptor<DayLog>(sortBy: [SortDescriptor(\.day)]))) ?? []
    }

    static func log(for day: Date, in context: ModelContext) -> DayLog? {
        let d = CycleMath.day(day)
        let next = CycleMath.add(1, to: d)
        var fd = FetchDescriptor<DayLog>(predicate: #Predicate { $0.day >= d && $0.day < next })
        fd.fetchLimit = 1
        return (try? context.fetch(fd))?.first
    }

    /// Eintrag des Tages holen oder anlegen (ein Eintrag je Tag, auch bei Doppeltipp).
    static func ensureLog(for day: Date, in context: ModelContext) -> DayLog {
        if let existing = log(for: day, in: context) { return existing }
        let new = DayLog(day: day)
        context.insert(new)
        return new
    }

    /// Perioden mit den Angaben der Person dazu; ohne `facts` nur mit den Ende-Vermerken (für Rechnungen: `CycleStore.spans`).
    static func periodSpans(_ logs: [DayLog], facts: CycleFacts? = nil) -> [PeriodSpan] {
        CycleMath.spans(periodDays: Set(logs.filter(\.isPeriod).map(\.day)), noBleeding: noBleeding(logs),
                        positiveTests: logs.filter { $0.symptoms.contains(.testPositive) }.map(\.day),
                        facts: facts ?? endFacts)
    }

    // MARK: Speichern

    /// Schreibt auf das iPhone. Austauschbar, damit sich ein voller Speicher prüfen lässt.
    static var saver: (ModelContext) throws -> Void = { try $0.save() }
    /// Das letzte Speichern ist fehlgeschlagen; die Einträge stehen wieder wie davor.
    private(set) static var didFail = false

    /// Speichern. Schlägt es fehl, ist nichts geändert: So zeigt die App nie etwas als eingetragen, das beim nächsten
    /// Öffnen fehlt.
    @discardableResult
    private static func commit(_ context: ModelContext) -> Bool {
        do {
            try saver(context)
            didFail = false
        } catch {
            context.rollback()
            didFail = true
        }
        return !didFail
    }

    /// Einträge nach einem Wechsel der Zeitzone wieder auf Mitternacht ihres Kalendertags stellen (und alten Einträgen
    /// die feste Tageszahl geben). Sonst rutschten sie auf den Vortag.
    static func realign(in context: ModelContext) {
        var changed = false
        for log in all(context) {
            if log.dayKey == 0 {
                log.dayKey = CycleMath.key(log.day)
                changed = true
            }
            if let day = CycleMath.date(key: log.dayKey), day != log.day {
                log.day = day
                changed = true
            }
        }
        if changed { commit(context) }
    }

    /// Letzter Tag mit „Pille genommen“ oder „Pille vergessen“.
    static func lastPill(_ logs: [DayLog]) -> Date? {
        logs.filter { $0.symptoms.contains(.pillTaken) || $0.symptoms.contains(.pillMissed) }.map(\.day).max()
    }

    /// „Periode hat begonnen“ bzw. „dauert noch an“: nur den Tag als Periodentag eintragen. Die Stärke bleibt offen,
    /// bis die Nutzerin sie selbst wählt.
    @discardableResult
    static func startPeriod(on day: Date, in context: ModelContext) -> StartUndo {
        let existing = log(for: day, in: context)
        var undo = StartUndo(day: CycleMath.day(day), existed: existing != nil, wasPeriod: existing?.isPeriod ?? false,
                             flowRaw: existing?.flowRaw ?? "", declinedRaw: existing?.declinedRaw)
        let entry = existing ?? ensureLog(for: day, in: context)
        entry.isPeriod = true
        if entry.flow == .spotting { entry.flow = nil }
        var declined = entry.declined
        declined.remove(.flow)
        entry.declined = declined
        guard commit(context) else { return undo }
        // Schließt der Tag an eine beendete Periode an, läuft sie wieder.
        if let span = periodSpans(all(context)).last(where: { $0.contains(day) }), endedFlag(span.start) {
            undo.reopened = span.start
            undo.reopenedEnd = end(of: span.start)
            reopenPeriod(startedOn: span.start)
        }
        return undo
    }

    /// Zustand des Tages vor „Periode hat heute begonnen“ (für „Rückgängig“, das den ganzen Tag bleibt).
    struct StartUndo: Equatable, Codable {
        var day: Date
        var existed: Bool
        var wasPeriod: Bool
        var flowRaw: String
        var declinedRaw: String?
        /// Beginn einer beendeten Periode, die durch den Tipp wieder läuft.
        var reopened: Date?
        /// Was über ihr Ende bekannt war.
        var reopenedEnd: PeriodEnd?
    }

    /// Rücknahme des Tipps von heute merken, auch über einen Neustart der App.
    static func remember(_ undo: StartUndo?) {
        if let undo, let data = try? JSONEncoder().encode(undo) {
            UserDefaults.standard.set(data, forKey: undoKey)
        } else {
            UserDefaults.standard.removeObject(forKey: undoKey)
        }
    }

    /// Gemerkte Rücknahme, nur am selben Tag und solange er noch als Periodentag eingetragen ist.
    static func rememberedUndo(today: Date, logs: [DayLog]) -> StartUndo? {
        guard let data = UserDefaults.standard.data(forKey: undoKey),
              let undo = try? JSONDecoder().decode(StartUndo.self, from: data), undo.day == CycleMath.day(today),
              logs.contains(where: { $0.day == undo.day && $0.isPeriod }) else { return nil }
        return undo
    }

    /// „Rückgängig“: Periode und Blutung des Tages wie vor dem Tipp. Was danach dazugekommen ist (Beschwerden, Notiz),
    /// bleibt stehen.
    static func undoStart(_ undo: StartUndo, in context: ModelContext) {
        guard let entry = log(for: undo.day, in: context) else { return remember(nil) }
        entry.isPeriod = undo.wasPeriod
        entry.flowRaw = undo.flowRaw
        if EntryQuestion.decode(undo.declinedRaw ?? "").contains(.flow) { entry.declined.insert(.flow) }
        if entry.isEmpty { context.delete(entry) }
        // Erst nach dem Speichern vergessen: Sonst wäre der falsche Tipp bei vollem Speicher nicht mehr zurückzunehmen.
        guard commit(context) else { return }
        remember(nil)
        if let start = undo.reopened { setEnd(undo.reopenedEnd ?? .old, startedOn: start) }
    }

    /// Stärke eines laufenden Periodentags setzen („Wie stark ist sie heute?“); derselbe Tipp noch einmal nimmt sie weg.
    static func setFlow(_ flow: Flow, on day: Date, in context: ModelContext) {
        guard flow.countsAsPeriod, let entry = log(for: day, in: context), entry.isPeriod else { return }
        entry.flow = entry.flow == flow ? nil : flow
        commit(context)
    }

    /// Tage, die eine offene Periode bis heute ergänzt: ab dem Tag nach dem letzten eingetragenen bis zur üblichen
    /// Dauer. Ein Tag mit „keine Blutung“ oder Schmierblutung beendet die Reihe.
    static func openDays(last: PeriodSpan, today: Date, usualPeriod: Int, stops: Set<Date>) -> [Date] {
        let end = min(CycleMath.day(today), CycleMath.add(max(1, usualPeriod) - 1, to: last.start))
        var result: [Date] = []
        var d = CycleMath.add(1, to: last.end)
        while d <= end, !stops.contains(d) {
            result.append(d)
            d = CycleMath.add(1, to: d)
        }
        return result
    }

    /// Tage, an denen die letzte Periode noch angedauert haben könnte. Nur ein Vorschlag auf „Heute“: Eingetragen wird erst,
    /// was die Person bestätigt (`continueOpenPeriod`). Leer, wenn ihr Ende genannt ist.
    static func suggestedDays(_ logs: [DayLog], today: Date, usualPeriod: Int) -> [Date] {
        let spans = periodSpans(logs)
        guard let last = spans.last, last.start <= CycleMath.day(today),
              !endedFlag(last.start) || asksEnd(last, today: today) else { return [] }
        // Sobald es eigene Perioden gibt, zählt ihre Dauer statt der Angabe aus dem Fragebogen.
        let own = spans.dropLast().filter { !$0.isLengthUnknown }.suffix(CycleMath.maxCyclesForAverage).map(\.length)
        let usual = own.isEmpty ? usualPeriod : Int((Double(own.reduce(0, +)) / Double(own.count)).rounded())
        let stops = noBleeding(logs)
        let days = openDays(last: last, today: today, usualPeriod: usual, stops: stops)
        // Die übliche Dauer ist erreicht: einen Tag weiter fragen. Sonst erführe die App das Ende nie.
        let next = CycleMath.add(1, to: last.end)
        return days.isEmpty && next <= CycleMath.day(today) && !stops.contains(next) ? [next] : days
    }

    /// Tage mit „keine Blutung“ oder Schmierblutung.
    private static func noBleeding(_ logs: [DayLog]) -> Set<Date> {
        Set(logs.map(\.value).filter(\.isNoBleeding).map(\.day))
    }

    /// Den Vorschlag eintragen. Nur aufrufen, wenn die Person ihn bestätigt hat.
    static func confirm(_ days: [Date], in context: ModelContext) {
        guard !days.isEmpty else { return }
        for d in days { ensureLog(for: d, in: context).isPeriod = true }
        guard commit(context) else { return }
        // Nach dem Ende wurde noch gefragt: Mit dem „Ja“ ist es wieder offen.
        if let span = periodSpans(all(context)).last, asksEndMark(span.start) { reopenPeriod(startedOn: span.start) }
    }

    /// „Nein, sie war vorbei“: die Tage, die als letzter in Frage kommen, vom letzten eingetragenen bis zum vorletzten der Frage.
    static func lastDayChoices(_ span: PeriodSpan, asked days: [Date]) -> [Date] { [span.end] + days.dropLast() }

    /// Die offene Periode ist vorbei. `lastDay` = ihr letzter Tag, die gefragten Tage bis dahin kommen dazu. nil = die Person
    /// weiß ihn nicht: Dann ist die Dauer nicht bekannt, egal wie viele Tage eingetragen sind.
    static func closeOpenPeriod(_ span: PeriodSpan, asked days: [Date], lastDay: Date?, in context: ModelContext) {
        let more = lastDay.map { last in days.filter { $0 <= last } } ?? []
        confirm(more, in: context)
        guard more.isEmpty || !didFail else { return }
        endPeriod(startedOn: span.start, isLengthKnown: lastDay != nil)
    }

    /// Offene Periode bis zur üblichen Dauer eintragen, höchstens bis heute. Nie von selbst.
    static func continueOpenPeriod(today: Date, usualPeriod: Int, in context: ModelContext) {
        let logs = all(context)
        guard let last = periodSpans(logs).last, last.start <= CycleMath.day(today), !endedFlag(last.start) else { return }
        confirm(openDays(last: last, today: today, usualPeriod: usualPeriod, stops: noBleeding(logs)), in: context)
    }

    /// Letzte Periode nachtragen: Beginn und die üblichen Folgetage bis heute. Beendet ist sie nur, wenn die üblichen
    /// Tage schon vorbei sind. Ihr letzter Tag ist nur angenommen, die Dauer gilt deshalb nicht als bekannt.
    static func logFirstPeriod(start: Date, usualPeriod: Int, today: Date, in context: ModelContext) {
        let last = CycleMath.add(max(1, usualPeriod) - 1, to: start)
        var d = CycleMath.day(start)
        while d <= min(last, CycleMath.day(today)) {
            ensureLog(for: d, in: context).isPeriod = true
            d = CycleMath.add(1, to: d)
        }
        guard commit(context) else { return }
        if last < CycleMath.day(today), let span = periodSpans(all(context)).last(where: { $0.contains(start) }) {
            endPeriod(startedOn: span.start, isLengthKnown: false)
        }
    }

    /// Periode beenden. `lastDay` ist der letzte Tag mit Blutung (heute oder gestern); spätere Tage zählen nicht mehr.
    @discardableResult
    static func finishPeriod(_ span: PeriodSpan, lastDay: Date, in context: ModelContext) -> EndUndo {
        var undo = EndUndo(start: span.start, removed: [:])
        for log in all(context) where log.day > CycleMath.day(lastDay) && log.day <= span.end && log.isPeriod {
            undo.removed[log.day] = log.flowRaw
            log.isPeriod = false
            if log.flow?.countsAsPeriod == true { log.flow = nil }
            if log.isEmpty { context.delete(log) }
        }
        if commit(context) { endPeriod(startedOn: span.start) }
        return undo
    }

    /// Was „Periode beendet“ weggenommen hat: Tage und ihre Stärke.
    struct EndUndo: Equatable, Codable {
        var start: Date
        var removed: [Date: String]
    }

    /// „Rückgängig“ nach „Periode beendet“: genau die weggenommenen Tage, keine weiteren.
    static func undoFinish(_ undo: EndUndo, in context: ModelContext) {
        for (day, flowRaw) in undo.removed {
            let log = ensureLog(for: day, in: context)
            log.isPeriod = true
            log.flowRaw = flowRaw
            // Seit dem Ende „keine Blutung“ eingetragen: Ein Periodentag kann nicht beides sein (wie in `startPeriod`).
            var declined = log.declined
            declined.remove(.flow)
            log.declined = declined
        }
        if commit(context) { reopenPeriod(startedOn: undo.start) }
    }

    private struct StoredEnd: Codable {
        var day: Date
        var undo: EndUndo
    }

    /// „Rückgängig“ nach „Periode beendet“ bleibt wie beim Beginn den ganzen Tag, auch über einen Neustart der App.
    static func rememberEnd(_ undo: EndUndo?, today: Date) {
        if let undo, let data = try? JSONEncoder().encode(StoredEnd(day: CycleMath.day(today), undo: undo)) {
            UserDefaults.standard.set(data, forKey: endUndoKey)
        } else {
            UserDefaults.standard.removeObject(forKey: endUndoKey)
        }
    }

    /// Nur am selben Tag und solange die Periode noch als beendet gilt.
    static func rememberedEnd(today: Date) -> EndUndo? {
        guard let data = UserDefaults.standard.data(forKey: endUndoKey),
              let stored = try? JSONDecoder().decode(StoredEnd.self, from: data), stored.day == CycleMath.day(today),
              endedFlag(stored.undo.start) else { return nil }
        return stored.undo
    }

    /// Die Periode ist vorbei. `isLengthKnown`: Die Person hat ihren letzten Tag genannt.
    static func endPeriod(startedOn start: Date, isLengthKnown: Bool = true) {
        setEnd(isLengthKnown ? .known : .unknown, startedOn: start)
    }

    static func reopenPeriod(startedOn start: Date) { setEnd(nil, startedOn: start) }

    /// Ende einer Periode, nil solange sie offen ist. Ihre Tage ändern sich nicht.
    static func setEnd(_ end: PeriodEnd?, startedOn start: Date) {
        for (name, isIn) in [(endedKey, end != nil), (sureKey, end == .known), (unknownKey, end == .unknown), (askKey, false)] {
            change(name) { if isIn { $0.insert(key(start)) } else { $0.remove(key(start)) } }
        }
    }

    static func end(of start: Date) -> PeriodEnd? {
        let id = CycleMath.key(start), facts = endFacts
        guard facts.ended.contains(id) else { return nil }
        return facts.unknownLength.contains(id) ? .unknown : facts.oldEnds.contains(id) ? .old : .known
    }

    /// Alle Vermerke über das Ende. Einer ohne Zusatz stammt aus einer älteren Fassung.
    static var endFacts: CycleFacts {
        let ended = starts(endedKey), unknown = starts(unknownKey)
        return CycleFacts(ended: ended, unknownLength: unknown, oldEnds: ended.subtracting(unknown).subtracting(starts(sureKey)))
    }

    private static func change(_ name: String, _ edit: (inout Set<String>) -> Void) {
        let old = Set(UserDefaults.standard.stringArray(forKey: name) ?? [])
        var new = old
        edit(&new)
        if new != old { UserDefaults.standard.set(new.sorted(), forKey: name) }
    }

    /// Erste Tage aller Perioden mit Ende-Vermerk (`CycleMath.key`).
    static var endedStarts: Set<Int> { starts(endedKey) }

    private static func starts(_ name: String) -> Set<Int> {
        Set((UserDefaults.standard.stringArray(forKey: name) ?? []).compactMap { text in
            let parts = text.split(separator: "-").compactMap { Int($0) }
            return parts.count == 3 ? parts[0] * 10_000 + parts[1] * 100 + parts[2] : nil
        })
    }

    private static let endedKey = "endedPeriods"
    private static let unknownKey = "unknownLengthPeriods"
    private static let sureKey = "knownEndPeriods"
    private static let askKey = "askEndPeriods"
    private static let undoKey = "startUndo"
    private static let endUndoKey = "endUndo"

    /// Ist ein Tag nach dem Speichern ein Periodentag? Blutung (außer Schmierblutung) ja; „keine Blutung“,
    /// Schmierblutung oder eine wieder abgewählte Stärke nein; ohne Angabe bleibt es, wie es war.
    static func isPeriodDay(flow: Flow?, declined: Set<EntryQuestion>, was: Bool, hadFlow: Flow?) -> Bool {
        if let flow { return flow.countsAsPeriod }
        if declined.contains(.flow) || hadFlow?.countsAsPeriod == true { return false }
        return was
    }

    /// Ein neu eingetragener positiver Test aus den letzten 30 Tagen hält die Vorausschau an, außer es kam danach schon
    /// eine Periode.
    static func pausesForecast(added: Bool, day: Date, today: Date, lastPeriodStart: Date?) -> Bool {
        guard added, CycleMath.days(from: day, to: today) <= 30 else { return false }
        guard let lastPeriodStart else { return true }
        return lastPeriodStart <= CycleMath.day(day)
    }

    /// Eintrag eines Tages speichern. Leere Einträge werden gelöscht. Rückgabe: soll die Vorausschau pausieren?
    @discardableResult
    static func save(_ draft: EntryDraft, on day: Date, today: Date, in context: ModelContext) -> Bool {
        write(draft, on: day, today: today, in: context) == .pauses
    }

    enum Outcome: Equatable {
        case saved
        /// Neuer positiver Test: Die Vorausschau pausiert.
        case pauses
        /// Der einzige positive Test seit der letzten Periode ist gelöscht: Der Grund für die Pause ist weg.
        case resumes
        /// Nicht gespeichert, alles steht wie davor.
        case failed
    }

    static func write(_ draft: EntryDraft, on day: Date, today: Date, in context: ModelContext) -> Outcome {
        let before = periodSpans(all(context))
        let log = ensureLog(for: day, in: context)
        let wasPeriod = log.isPeriod
        let hadTest = log.symptoms.contains(.testPositive)
        log.isPeriod = isPeriodDay(flow: draft.flow, declined: draft.declined, was: wasPeriod, hadFlow: log.flow)
        log.flow = draft.flow
        log.symptoms = draft.symptoms
        log.temperature = draft.temperatureValue
        log.note = draft.note.trimmingCharacters(in: .whitespacesAndNewlines)
        log.declined = draft.declined
        let isPeriod = log.isPeriod
        if log.isEmpty { context.delete(log) }
        guard commit(context) else { return .failed }
        let logs = all(context)
        let after = periodSpans(logs)
        if wasPeriod != isPeriod { moveEnds(from: before, to: after, today: today, isSingleDay: true) }
        let hasTest = draft.symptoms.contains(.testPositive)
        if pausesForecast(added: hasTest && !hadTest, day: day, today: today, lastPeriodStart: after.last?.start) { return .pauses }
        let stillTested = after.last?.hasPositiveTest ?? logs.contains { $0.symptoms.contains(.testPositive) }
        if hadTest, !hasTest, !stillTested { return .resumes }
        return .saved
    }

    /// Ende-Vermerke nach geänderten Periodentagen (Eintrag, Kalender, Einlesen). Der Vermerk hängt am ersten Tag; verschiebt
    /// der sich, zieht er mit. Perioden, an denen sich nichts geändert hat, bleiben unberührt. Eine nachgetragene, die nicht
    /// bis gestern reicht, ist vorbei. Bekannt ist ein neues Ende nur, wenn die Person es genannt hat (`isEndStated`).
    /// `isSingleDay`: Ein Tag kam im Eintrag dazu. Nach dem Ende der jüngsten Periode fragt dann „Heute“.
    private static func moveEnds(from before: [PeriodSpan], to after: [PeriodSpan], today: Date, isEndStated: Bool = false,
                                 isSingleDay: Bool = false) {
        let today = CycleMath.day(today), yesterday = CycleMath.add(-1, to: today)
        let ends = Dictionary(before.map { ($0.start, end(of: $0.start)) }, uniquingKeysWith: { a, _ in a })
        for span in before where !after.contains(where: { $0.start == span.start }) { reopenPeriod(startedOn: span.start) }
        for span in after {
            let old = before.filter { overlaps($0, span) }
            guard old.count != 1 || old[0].start != span.start || old[0].length != span.length else { continue }
            let last = old.last
            let state = last.flatMap { ends[$0.start] ?? nil }
            if last?.end == span.end {
                setEnd(state, startedOn: span.start)
            } else if span.end >= today {
                // Heute kam dazu: Sie läuft (wieder).
                reopenPeriod(startedOn: span.start)
            } else {
                // Ab einem abgewählten Tag war keine Blutung mehr.
                let isShorter = last.map { $0.end > span.end } ?? false
                let isOver = isEndStated || state != nil || isShorter || (old.isEmpty && span.end < yesterday)
                setEnd(isOver ? (isEndStated ? .known : .unknown) : nil, startedOn: span.start)
                if isSingleDay, isOver, !isShorter, span.start == after.last?.start { change(askKey) { $0.insert(key(span.start)) } }
            }
        }
    }

    /// So viele Tage nach dem letzten fragt „Heute“ nach dem Ende einer einzeln nachgetragenen Periode.
    static let askedDays = 7

    /// Einzeln nachgetragen: Eingetragen wird nichts weiter, aber „Heute“ fragt noch nach dem Ende. Jede Antwort löscht den Vermerk.
    private static func asksEnd(_ span: PeriodSpan, today: Date) -> Bool {
        asksEndMark(span.start) && CycleMath.days(from: span.end, to: today) <= askedDays
    }

    private static func asksEndMark(_ start: Date) -> Bool {
        (UserDefaults.standard.stringArray(forKey: askKey) ?? []).contains(key(start))
    }

    static func endedFlag(_ start: Date) -> Bool {
        (UserDefaults.standard.stringArray(forKey: endedKey) ?? []).contains(key(start))
    }

    private static func key(_ d: Date) -> String {
        let c = CycleMath.calendar.dateComponents([.year, .month, .day], from: d)
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }

    /// Bekommt durch „Periodentage ändern“ eine Periode ein neues Ende? Dann fragt der Kalender, ob alle Tage eingetragen
    /// sind. Nicht, wenn sie bis heute reicht.
    static func needsEnd(_ days: Set<Date>, today: Date, in context: ModelContext) -> Bool {
        let before = periodSpans(all(context))
        return CycleMath.spans(fromDays: days).contains { span in
            span.end < CycleMath.day(today) && before.last { overlaps($0, span) }?.end != span.end
        }
    }

    private static func overlaps(_ a: PeriodSpan, _ b: PeriodSpan) -> Bool { a.start <= b.end && a.end >= b.start }

    /// Die Auswahl beim Bearbeiten, nachdem sich die eingetragenen Tage von `old` zu `new` geändert haben: Neues kommt dazu,
    /// Weggenommenes geht, die eigene Auswahl bleibt.
    static func rebased(_ edit: Set<Date>, from old: Set<Date>, to new: Set<Date>) -> Set<Date> {
        edit.union(new.subtracting(old)).subtracting(old.subtracting(new))
    }

    /// „Periodentage ändern“ speichern. Beendet werden nur Perioden, die dabei geändert wurden. `areAllDays`: Die Person hat
    /// bestätigt, dass alle Tage eingetragen sind; erst dann ist das Ende bekannt.
    static func saveCalendar(_ days: Set<Date>, areAllDays: Bool, today: Date, in context: ModelContext) {
        let before = periodSpans(all(context))
        setPeriodDays(days, inMonthsOf: Date.distantPast...CycleMath.day(today), in: context)
        guard !didFail else { return }
        moveEnds(from: before, to: periodSpans(all(context)), today: today, isEndStated: areAllDays)
    }

    /// Periodentage aus dem Kalender übernehmen (Tage antippen, Speichern).
    static func setPeriodDays(_ days: Set<Date>, inMonthsOf range: ClosedRange<Date>, in context: ModelContext) {
        let wanted = Set(days.map(CycleMath.day))
        for log in all(context) where range.contains(log.day) {
            log.isPeriod = wanted.contains(log.day)
            if log.isPeriod, log.flow == .spotting { log.flow = nil }
            if !log.isPeriod, log.flow?.countsAsPeriod == true { log.flow = nil }
            if log.isPeriod, log.declined.contains(.flow) {
                var declined = log.declined
                declined.remove(.flow)
                log.declined = declined
            }
            if log.isEmpty { context.delete(log) }
        }
        for d in wanted where log(for: d, in: context) == nil {
            context.insert(DayLog(day: d, isPeriod: true))
        }
        commit(context)
    }

    /// Eingelesene Tage übernehmen. Tage, die es hier schon gibt, bleiben unverändert. Rückgabe: Zahl der neuen Tage.
    @discardableResult
    static func importDays(_ values: [DayValue], today: Date, in context: ModelContext) -> Int {
        let before = periodSpans(all(context))
        var known = Set(all(context).map(\.day))
        var added = 0
        for v in values where !known.contains(v.day) {
            let log = DayLog(day: v.day, isPeriod: v.isPeriod, flow: v.flow, symptoms: v.symptoms, temperature: v.temperature,
                             note: v.note, declined: v.declined)
            guard !log.isEmpty else { continue }
            context.insert(log)
            known.insert(v.day)
            added += 1
        }
        guard commit(context) else { return 0 }
        let after = periodSpans(all(context))
        moveEnds(from: before, to: after, today: today)
        // Das Ende steht in der Sicherung nur, wenn es dort bekannt war.
        for v in values where v.end != nil {
            if let span = after.last(where: { $0.end == v.day }), !before.contains(where: { overlaps($0, span) }) {
                setEnd(v.end, startedOn: span.start)
            }
        }
        return added
    }

    /// Periodentage aus Apple Health übernehmen. `HealthMerge.fresh` entscheidet, was neu ist; Beschwerden, Notizen und eigene Angaben zur
    /// Blutung bleiben unberührt. Rückgabe: Zahl der neuen Periodentage.
    @discardableResult
    static func importHealth(_ values: [DayValue], today: Date, in context: ModelContext) -> Int {
        let logs = all(context), before = periodSpans(logs)
        let fresh = HealthMerge.fresh(values, own: logs.map(\.value), facts: endFacts)
        let known = Dictionary(logs.map { ($0.day, $0) }, uniquingKeysWith: { a, _ in a })
        for v in fresh {
            if let log = known[v.day] {
                log.isPeriod = true
                log.flow = v.flow
            } else {
                context.insert(DayLog(day: v.day, isPeriod: true, flow: v.flow))
            }
        }
        guard commit(context) else { return 0 }
        let after = periodSpans(all(context))
        moveEnds(from: before, to: after, today: today)
        for v in fresh where v.end != nil {
            if let span = after.last(where: { $0.end == v.day }) { setEnd(v.end, startedOn: span.start) }
        }
        return fresh.count
    }

    static func deleteAll(in context: ModelContext) {
        // Lassen sich die Einträge nicht lesen, wären sie noch da, obwohl „gelöscht“ dasteht.
        guard let logs = try? context.fetch(FetchDescriptor<DayLog>()) else {
            didFail = true
            return
        }
        for log in logs { context.delete(log) }
        guard commit(context) else { return }
        for name in [endedKey, unknownKey, sureKey, askKey] { UserDefaults.standard.removeObject(forKey: name) }
        remember(nil)
        UserDefaults.standard.removeObject(forKey: endUndoKey)
    }
}

/// Nur für automatische Bildschirmfotos (`-seedDemo YES`): erfundene Einträge. Sie ERSETZEN alles, was schon da ist, damit
/// jedes Foto denselben Stand zeigt. `-seedCase` wählt den Fall. In der veröffentlichten Fassung ohne Wirkung.
@MainActor
enum DemoData {
    enum Case: String, CaseIterable {
        /// Tag 24 von etwa 29, vier Tage nach dem Fenster, Eintrag von gestern.
        case usual
        /// Noch nichts eingetragen.
        case empty
        /// Die Periode begann heute.
        case start
        /// Dritter Tag der Periode.
        case period
        /// Drei Tage später als geschätzt.
        case late
        /// Kinderwunsch, zwei Tage vor den fruchtbaren Tagen.
        case conceive
        /// Vor drei Tagen begonnen, seit zwei Tagen nichts eingetragen: Die App fragt.
        case open
        /// Kinderwunsch mit stark schwankenden Zyklen: breite fruchtbare Tage.
        case wide
        /// Ein Abstand von 57 Tagen, in dem vermutlich eine Periode fehlt.
        case gap
        /// Für Bericht und Muster: zwei lange Abstände, die unbestätigt mitzählen, Wohlbefinden und eine Periode ohne
        /// bekanntes Ende.
        case mixed
        /// Positiver Test vor langer Zeit, seither keine Periode.
        case pregnancy
        /// Seit 54 Tagen keine neue Periode: Vielleicht fehlt ein Eintrag.
        case missed
        /// Seit über 90 Tagen keine neue Periode.
        case ceased
        /// Positiver Test vor zwei Tagen, die Vorausschau ist pausiert.
        case paused

        /// So viele Tage ist der Beginn der letzten Periode her.
        var daysAgo: Int {
            switch self {
            case .usual, .empty, .gap, .mixed: return 23
            case .start: return 0
            case .period: return 2
            case .late: return 33
            case .conceive, .wide: return 8
            case .open: return 3
            case .pregnancy: return 310
            case .missed: return 53
            case .ceased: return 100
            case .paused: return 36
            }
        }

        /// Längen der abgeschlossenen Zyklen, neueste zuerst.
        var lengths: [Int] {
            switch self {
            case .wide: return [31, 26, 40, 28, 35, 24]
            case .gap: return [57, 29, 28, 30, 29]
            case .mixed: return [56, 56, 28, 30, 29]
            default: return [29, 29, 28, 30, 29]
            }
        }

        /// So viele Tage der letzten Periode sind eingetragen.
        var loggedDays: Int { self == .open ? 2 : daysAgo + 1 }
    }

    static var isRequested: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "seedDemo")
        #else
        return false
        #endif
    }

    static func seedIfRequested(context: ModelContext, store: CycleStore) {
        guard isRequested else { return }
        seed(Case(rawValue: UserDefaults.standard.string(forKey: "seedCase") ?? "") ?? .usual, context: context, store: store)
    }

    static func seed(_ example: Case, context: ModelContext, store: CycleStore) {
        Diary.deleteAll(in: context)
        var settings = CycleSettings()
        settings.goal = example == .conceive || example == .wide ? .conceive : .track
        settings.paused = example == .paused
        store.settings = settings
        store.plan = ReminderPlan(periodSoon: example != .empty)
        guard example != .empty else { return }
        for log in samples(example) where example != .start || log.day < CycleMath.day(.now) { context.insert(log) }
        try? context.save()
        for span in Diary.periodSpans(Diary.all(context)) where span.end < CycleMath.add(-3, to: .now) {
            Diary.endPeriod(startedOn: span.start)
        }
        if example == .mixed, let span = Diary.periodSpans(Diary.all(context)).dropLast(2).last {
            Diary.setEnd(.unknown, startedOn: span.start)
        }
        if example == .start { Diary.remember(Diary.startPeriod(on: .now, in: context)) }
    }

    private static let flows: [Flow] = [.medium, .heavy, .heavy, .light, .light]
    /// Beschwerden vor der Periode, je Zyklus (neueste zuerst): Tage vorher.
    private static let before: [[Int: Set<Symptom>]] = [
        [3: [.cravings, .tired], 1: [.irritable]], [4: [.cravings], 2: [.headache]], [:],
        [2: [.cravings, .tired], 1: [.irritable]], [3: [.cravings], 1: [.tired]]
    ]

    static func samples(_ example: Case = .usual, today: Date = .now) -> [DayLog] {
        var start = CycleMath.add(-example.daysAgo, to: today)
        var starts = [start]
        for l in example.lengths { start = CycleMath.add(-l, to: start); starts.append(start) }
        var result: [DayLog] = []
        for (i, s) in starts.enumerated() {
            for (k, flow) in flows.enumerated() where i > 0 || k < example.loggedDays {
                let symptoms: Set<Symptom> = k == 0 ? [.cramps, .tired] : k == 1 ? [.cramps] : []
                result.append(DayLog(day: CycleMath.add(k, to: s), isPeriod: true, flow: flow, symptoms: symptoms))
            }
            if example == .mixed {
                result.append(DayLog(day: CycleMath.add(8, to: s), symptoms: [.calm, .happy]))
                result.append(DayLog(day: CycleMath.add(-5, to: s), symptoms: i % 2 == 0 ? [.calm] : [.energetic]))
            }
            guard i < before.count else { continue }
            for (days, symptoms) in before[i] {
                result.append(DayLog(day: CycleMath.add(-days, to: s), symptoms: symptoms))
            }
        }
        if example == .pregnancy {
            result.append(DayLog(day: CycleMath.add(34 - example.daysAgo, to: today), symptoms: [.testPositive]))
        } else if example == .paused {
            result.append(DayLog(day: CycleMath.add(-2, to: today), symptoms: [.testPositive]))
        } else if example.daysAgo >= 23 {
            result.append(DayLog(day: CycleMath.add(-9, to: today), symptoms: [.eggWhite, .libidoHigh]))
            result.append(DayLog(day: CycleMath.add(-1, to: today), symptoms: [.irritable, .cravings, .tired]))
        }
        return result
    }
}
