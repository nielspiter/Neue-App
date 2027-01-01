import Foundation
import PhotoCore

/// Ein gültiger Befund: das jüngste Foto einer Stelle, mit Diagnose und Schritt.
struct SpotFinding {
    let check: LawnCheck
    let analysis: LawnAnalysis
    let diagnosis: Diagnosis
    let step: MainStep?
    let isFresh: Bool

    /// Bei diesen Problemen gehört Nachsäen dazu.
    static let seedKinds: Set<String> = ["bare_patches", "moss", "thatch", "dog_urine", "too_much_shade"]

    var kinds: [String] { isFresh ? diagnosis.kinds : diagnosis.kinds.filter { !Diagnosis.shortLived.contains($0) } }
    var needsSeed: Bool { diagnosis.kinds.contains(where: Self.seedKinds.contains) }
}

/// Alles, was mehrere Seiten aus Befunden, Haken, Tagebuch und Angaben ableiten.
struct LawnBook {
    let checks: [LawnCheck]
    let marks: [CareMark]
    let now: Date
    let month: Int
    let year: Int
    let southern: Bool
    let profile: LawnProfile
    let tasks: [CareTask]
    /// Haken und Einträge aus dem Tagebuch, die einen Schritt erledigen.
    let markKeys: Set<String>
    /// Nur durch das Tagebuch erledigt.
    let diaryKeys: Set<String>
    /// Das jüngste Foto jeder Stelle, neueste zuerst.
    let findings: [SpotFinding]
    /// Schritt aus den Befunden, der jetzt zuerst dran ist.
    let step: MainStep?
    /// Letztes Rasenfoto (kein Unkraut).
    let latest: LawnCheck?
    let feed: FeedYear
    /// Dasselbe ohne die Düngungen, deren Menge nur geschätzt ist.
    private let feedKnown: FeedYear
    /// Düngungen der letzten zwölf Monate ohne Mengenangabe, neueste zuerst.
    let estimates: [FeedEstimate]
    /// Was laut Haken und Tagebuch wann gemacht wurde.
    let work: [(kind: DiaryKind, date: Date)]
    /// Tage aller Düngungen, auch der gemeldeten.
    let feedDates: [Date]
    /// Letzte Düngung, die noch wirkt.
    let recentFeed: FeedBlock?
    /// Gefundene Pflanzen, die giftig, vielleicht giftig oder nicht sicher bestimmt sind.
    let plants: [Weed]

    /// So lange zählt ein Befund für den Plan.
    static let findingDays = 365

    /// - Parameter stand: nur damit die Ansicht nach Änderungen an Mengen und Angaben neu rechnet.
    init(checks: [LawnCheck], marks: [CareMark], entries: [DiaryEntry], stand: Int = 0,
         profile given: LawnProfile? = nil, now: Date = Heute.now, southern: Bool = Hemisphere.isSouthern(), calendar: Calendar = TextLanguage.calendar) {
        self.checks = checks
        self.marks = marks
        self.now = now
        self.southern = southern
        let profile = given ?? LawnProfile(answers: OnboardingStore.load())
        self.profile = profile
        let month = calendar.component(.month, from: now), year = calendar.component(.year, from: now)
        self.month = month
        self.year = year

        let lawn = checks.filter(\.countsForTraits).sorted { $0.date > $1.date }
        latest = lawn.first
        var seen = Set<String>()
        let current = lawn.filter { now.timeIntervalSince($0.date) < Double(Self.findingDays) * 86_400 && seen.insert($0.spot.lowercased()).inserted }

        // Düngungen: Haken, Tagebuch und die Antwort „frisch gedüngt“, auch auf älteren Fotos derselben Stelle.
        let plain = CareCalendar.tasks(profile: profile, problems: [], southern: southern)
        let marked = marks.compactMap { mark in FeedLog.date(of: mark, tasks: plain, calendar: calendar) }
        let logged = entries.filter { $0.kind == .feed }.map { FeedEvent(date: $0.date, nitrogen: $0.nitrogen, isOwn: true, entryID: $0.id) }
        let said = lawn.filter { $0.answer == .fed }.map { FeedReport(date: $0.date, isAgain: $0.fedAgain) }
        feedDates = marked + logged.map(\.date) + said.map(\.date)
        let kinds: [String: DiaryKind] = ["overseed": .seed, "first_mow": .mow, "last_mow": .mow, "water": .water]
        work = marked.map { (kind: .feed, date: $0) } + marks.compactMap { mark in kinds[CareMark.taskID(of: mark.key)].map { (kind: $0, date: mark.date) } }
            + entries.map { (kind: $0.kind, date: $0.date) }
        let recent = FeedBlock.recent(feedDates, now: now, calendar: calendar)
        recentFeed = recent

        // Der Befund wird mit dem Tagebuch gelesen: Nach einer frischen Düngung heißt gelb nicht „düngen“.
        let read = current.compactMap { check -> SpotFinding? in
            guard let analysis = check.analysis else { return nil }
            let fresh = Self.isFresh(check, now: now)
            return SpotFinding(check: check, analysis: analysis,
                               diagnosis: Diagnosis.make(analysis, answer: check.answer, recentlyFed: recent != nil),
                               step: MainStep.make(analysis: analysis, profile: profile, month: month, southern: southern, answer: check.answer,
                                                   recentlyFed: recent != nil, isFresh: fresh),
                               isFresh: fresh)
        }
        findings = read

        var tasks = CareCalendar.tasks(profile: profile, problems: Set(read.flatMap(\.kinds)), southern: southern)
        for extra in read.compactMap(\.step?.task) where !tasks.contains(where: { $0.id == extra.id }) { tasks.append(extra) }
        self.tasks = tasks

        let own = Set(marks.map(\.key))
        let diary = Set(entries.compactMap { DiaryWork.markKey($0.kind, date: $0.date, tasks: tasks, calendar: calendar) })
        diaryKeys = diary.subtracting(own)
        let keys = own.union(diary)
        markKeys = keys

        let steps = read.compactMap(\.step)
        step = steps.first { $0.monthsAway == 0 && !CareCalendar.isDone($0.task, marks: keys, year: year, month: month) } ?? steps.first

        // Stickstoff: alles, was in den zwölf Monaten vor einer Gabe gedüngt wurde oder geplant ist.
        let slots = tasks.filter { $0.feedSlot != nil }
        let events = FeedLog.events(marks: marks, logged: logged, said: said, tasks: slots, now: now, southern: southern, calendar: calendar)
        var due: [FeedSlot: Date] = [:]
        for task in slots {
            guard let slot = task.feedSlot else { continue }
            if task.months.contains(month) {
                due[slot] = now
            } else if let start = calendar.date(from: DateComponents(year: year, month: month, day: 1, hour: 12)),
                      let next = calendar.date(byAdding: .month, value: CareCalendar.monthsUntil(task, from: month), to: start),
                      FeedLog.season(next, southern: southern, calendar: calendar) == FeedLog.season(now, southern: southern, calendar: calendar) {
                due[slot] = next
            }
        }
        let limit = Nitrogen.perYear(profile.use, sun: profile.sun), packs = FeedPacks.packs
        feed = FeedYear.make(limit: limit, packs: packs, events: events, due: due, now: now)
        feedKnown = FeedYear.make(limit: limit, packs: packs, events: events, due: due, now: now, countsEstimates: false)
        estimates = events.filter { $0.isEstimated && $0.date > now - FeedYear.window }.sorted { $0.date > $1.date }
            .map { FeedEstimate(date: $0.date, entryID: $0.entryID) }
        // Giftige und unsichere Pflanzen aus allen Befunden des letzten Jahres, auch aus Fotos eines einzelnen Unkrauts.
        plants = checks.filter { now.timeIntervalSince($0.date) < Double(Self.findingDays) * 86_400 }.sorted { $0.date > $1.date }
            .flatMap { $0.analysis?.weeds ?? [] }.filter(\.needsCare)
    }

    /// Höchstens sechs Wochen alt: Trockenheit und Schnitt gelten noch.
    static func isFresh(_ check: LawnCheck, now: Date) -> Bool { now.timeIntervalSince(check.date) < Double(Nitrogen.pauseDays) * 86_400 }
    func isFresh(_ check: LawnCheck) -> Bool { Self.isFresh(check, now: now) }

    var agenda: MonthAgenda { agenda(month) }

    func agenda(_ wanted: Int) -> MonthAgenda {
        MonthAgenda.make(month: wanted, year: year, tasks: tasks, marks: markKeys, preferred: wanted == month ? step?.task.id : nil,
                         blocked: wanted == month ? Set(tasks.filter { isBlocked($0) }.map(\.id)) : [])
    }

    /// Fehlt nur eine Menge, bleibt das Düngen dran: Die App fragt danach.
    private func isBlocked(_ task: CareTask) -> Bool {
        guard let block = block(task) else { return false }
        if case .estimated = block { return false }
        return true
    }

    /// Gemähter Anteil je Monatsbahn dieses Jahres.
    var shares: [CGFloat] { YearShares.make(tasks: tasks, marks: markKeys, year: year, first: firstMonth) }

    /// Dasselbe für die neue Gestaltung (`ticksRest` = false): Winterruhe wird dort nicht abgehakt.
    func shares(ticksRest: Bool) -> [CGFloat] {
        ticksRest ? shares : YearShares.resting(shares, tasks: tasks, until: month, first: firstMonth)
    }

    /// Jetzige Bahn im Rasenjahr; im Ruhemonat ist ohne Abhaken nichts offen.
    func progress(ticksRest: Bool) -> Double { !ticksRest && agenda.now?.isRest == true ? 1 : agenda.progress }

    /// Erster Monat dieses Jahres mit der App; Fotos und Haken von früher zählen mit.
    var firstMonth: Int {
        let dates = checks.map(\.date) + marks.map(\.date) + [FirstUse.date]
        return YearShares.firstMonth(start: dates.min() ?? FirstUse.date, year: year, current: month)
    }

    // MARK: Arbeiten

    /// Arbeiten eines Schritts. Nur im laufenden Monat und nur, wenn ein Befund dazu gehört, sind es mehrere.
    func steps(_ task: CareTask, month wanted: Int, year wantedYear: Int, wholeLawn: Bool) -> [WorkStep] {
        let isDone = CareCalendar.isDone(task, marks: markKeys, year: wantedYear, month: wanted)
        let isNow = wanted == month && wantedYear == year
        return WorkStep.make(task, advice: isNow ? advice(for: task, wholeLawn: wholeLawn) : nil, isDone: isDone, donePreps: donePreps(task),
                             byDiary: isByDiary(task, month: wanted, year: wantedYear))
    }

    func isByDiary(_ task: CareTask, month wanted: Int, year wantedYear: Int) -> Bool {
        diaryKeys.contains(CareCalendar.markKey(task, year: wantedYear, month: wanted))
    }

    /// Alle Arbeiten eines Monats, gemacht und offen.
    func monthSteps(_ wanted: Int, year wantedYear: Int, wholeLawn: Bool) -> [WorkStep] {
        CareCalendar.tasks(in: wanted, of: tasks).flatMap { steps($0, month: wanted, year: wantedYear, wholeLawn: wholeLawn) }
    }

    /// Dieselben Namen wie auf der Startseite.
    func titles(_ tasks: [CareTask], month: Int, year: Int, wholeLawn: Bool, openOnly: Bool) -> [String] {
        tasks.flatMap { steps($0, month: month, year: year, wholeLawn: wholeLawn) }
            .filter { !openOnly || !$0.isDone }
            .map { T($0.titleKey) }
    }

    /// Der Befund, dessen Rat jetzt zu diesem Schritt gehört.
    private func source(_ task: CareTask) -> SpotFinding? {
        findings.first { $0.step?.monthsAway == 0 && $0.step?.task.id == task.id }
    }

    /// Abgehakte Vorarbeiten; ein neueres Foto mit demselben Befund macht sie wieder offen.
    private func donePreps(_ task: CareTask) -> Set<String> {
        let since = (source(task)?.check ?? latest)?.date ?? .distantPast
        return Set(PrepWork.names.keys.filter { prep in
            let key = PrepWork.markKey(prep, for: task, year: year, month: month)
            return marks.contains { $0.key == key && $0.date >= since }
        })
    }

    /// Rat aus einem Befund, wenn er jetzt gilt und zu diesem Schritt gehört.
    /// Gilt die Menge für den ganzen Rasen, passt der Rat zur geprüften Stelle nicht.
    func advice(for task: CareTask, wholeLawn: Bool) -> Advice? {
        guard let source = source(task), let step = source.step else { return nil }
        guard !wholeLawn || source.check.spot.isEmpty || !StepPlan.allowsSpot(task) else { return nil }
        return Advice.make(source.analysis, step: step, profile: profile)
    }

    /// Ob beim Nachsäen Schattenrasen und die Sonnenstunden genannt werden.
    var seedsInShade: Bool {
        guard let first = findings.first(where: \.needsSeed) else { return false }
        return Advice.isShade(first.analysis, profile: profile)
    }

    // MARK: Mengen

    /// Betroffene Stellen: nur sie werden nachgesät. Ohne Befund 10 m² als Annahme, einstellbar.
    var seedParts: [SpotPart] {
        let affected = findings.filter(\.needsSeed)
        guard !affected.isEmpty else { return [SpotPart(name: "", area: SpotArea.affected(share: nil, lawn: profile.area))] }
        return affected.map { Self.seedPart($0.check.spot, share: $0.analysis.shareAffected, lawn: profile.area) }
    }

    static func seedPart(_ spot: String, share: String, lawn: Double) -> SpotPart {
        SpotPart(name: spot, area: spot.isEmpty ? SpotArea.affected(share: share, lawn: lawn) : SpotArea.value(spot, lawn: lawn))
    }

    /// Warum dieser Schritt gerade nicht dran ist.
    func block(_ task: CareTask) -> FeedBlock? {
        guard let slot = task.feedSlot, !CareCalendar.isDone(task, marks: markKeys, year: year, month: month) else { return nil }
        if task.months.contains(month) {
            if findings.contains(where: { $0.isFresh && $0.diagnosis.kinds.contains("drought") }) { return .dry }
            if let recentFeed { return recentFeed }
        }
        return limit(slot)
    }

    /// Reicht das Jahr für diese Gabe noch? Eine geschätzte Menge allein sperrt nicht, sie fragt nach.
    func limit(_ slot: FeedSlot) -> FeedBlock? {
        if (feed.dose(slot)?.grams ?? 0) > 0 { return nil }
        return !estimates.isEmpty && (feedKnown.dose(slot)?.grams ?? 0) > 0 ? .estimated(estimates.count) : .yearLimit
    }

    func plan(_ task: CareTask, wholeLawn: Bool) -> StepPlan? {
        if let slot = task.feedSlot {
            guard block(task) == nil else { return nil }
            return feedPlan(slot)
        }
        if StepPlan.allowsSpot(task), !wholeLawn { return StepPlan.seeding(task, lawnArea: profile.area, parts: seedParts) }
        return StepPlan.make(task, lawnArea: profile.area, spot: "", wholeLawn: true)
    }

    func feedPlan(_ slot: FeedSlot) -> StepPlan? {
        guard let dose = feed.dose(slot), dose.grams > 0 else { return nil }
        return StepPlan(material: .fertilizer, spot: nil, area: profile.area, perSquareMeter: dose.grams, dose: dose)
    }

    /// Vor der Menge fragt die App nach dem Gehalt der Packung, solange er nur angenommen ist.
    func asksPack(_ task: CareTask) -> FeedSlot? {
        guard let slot = task.feedSlot, block(task) == nil, feedPlan(slot)?.dose?.isAssumed == true else { return nil }
        return slot
    }

    /// Was unter einer Arbeit steht. Solange nach der Packung gefragt wird, keine Menge, und der Ring führt zur Frage statt abzuhaken.
    func line(_ step: WorkStep, wholeLawn: Bool) -> (asks: Bool, plan: StepPlan?, notes: [String]) {
        guard step.prep == nil else { return (false, nil, []) }
        // Fehlt die Menge früherer Düngungen, steht statt der Gabe die Nachfrage da; eintragen lässt sie sich auf der Seite des Schritts.
        if !step.isDone, let block = block(step.task), case .estimated = block { return (true, nil, [block.text]) }
        let asks = !step.isDone && asksPack(step.task) != nil
        return (asks, asks ? nil : plan(step.task, wholeLawn: wholeLawn), step.isDone ? [] : notes(step.task, showsAmount: !asks))
    }

    /// Beim Abhaken gemerkt: der Stickstoff, den die App gerade rät.
    func nitrogen(_ task: CareTask) -> Double { task.feedSlot.flatMap { feed.dose($0) }?.nitrogen ?? 0 }

    /// Die letzte bekannte Düngung in den sechs Wochen vor diesem Tag. Dann fragt die App, ob noch einmal gedüngt wurde.
    func feedingBefore(_ date: Date) -> Date? {
        feedDates.filter { $0 < date - 43_200 && $0 > date - Double(Nitrogen.pauseDays) * 86_400 }.max()
    }

    /// Jahreszeit und Tagebuch zu einem Befund, als feste Sätze der App.
    func context(_ analysis: LawnAnalysis, date: Date, calendar: Calendar = TextLanguage.calendar) -> [String] {
        FindingContext.lines(analysis, date: date, southern: southern, work: work, calendar: calendar)
    }

    // MARK: Hinweise am Schritt

    /// Steht überall dort, wo die App diesen Schritt rät: Anleitung, Startseite, Monatsliste, „Ich“, Mitteilung, geteilter Plan.
    func notes(_ task: CareTask, plants extra: [Weed] = [], showsAmount: Bool = true) -> [String] {
        if CareTask.textID(task.id) == "weeds_dig" { return [StepNotes.plants(extra + plants, digs: true)].compactMap { $0 } }
        return task.feedSlot.map { StepNotes.feed(feed.dose($0), showsAmount: showsAmount) } ?? []
    }

    /// Im Ergebnis: zum Schritt und zu jeder heiklen Pflanze auf dem Foto, auch wenn der Rat ein anderer ist oder fehlt.
    func resultNotes(_ analysis: LawnAnalysis, task: CareTask?, showsAmount: Bool = true) -> [String] {
        let step = task.map { notes($0, plants: analysis.weeds, showsAmount: showsAmount) } ?? []
        let digs = task.map { CareTask.textID($0.id) == "weeds_dig" } ?? false
        let found = digs ? nil : StepNotes.plants(analysis.weeds, digs: false)
        return [found].compactMap { $0 } + step + (analysis.mayBePoisonous == true ? [T("safety.possible")] : [])
    }

    /// Der Jahresplan zum Teilen, mit denselben Hinweisen.
    func sharedPlan(wholeLawn: Bool) -> String {
        PlanText.make(tasks: tasks, profile: profile, year: year, notes: { task in
            guard let slot = task.feedSlot, let limit = limit(slot) else { return notes(task) }
            return [limit.text]
        }, plan: { task in task.feedSlot.map { feedPlan($0) } ?? plan(task, wholeLawn: wholeLawn) })
    }

    /// Mitteilungen; ans Düngen erinnert die App nicht, solange die Grenze erreicht ist. Ist die Menge nur geschätzt, sagt die Mitteilung das.
    func reminders(calendar: Calendar = TextLanguage.calendar) -> [CareReminders.Planned] {
        CareReminders.plan(tasks.filter { task in task.feedSlot.map { limit($0) != .yearLimit } ?? true }, done: markKeys, after: now, calendar: calendar,
                           notes: { task in
            guard let slot = task.feedSlot, let limit = limit(slot) else { return notes(task, showsAmount: false) }
            return [limit.text]
        })
    }

    /// Die Gabe, die jetzt oder als Nächstes dran ist.
    var nextFeed: FeedSlot {
        let slots = tasks.filter { $0.feedSlot != nil }
        let open = slots.filter { !CareCalendar.isDone($0, marks: markKeys, year: year, month: month) }
        let next = (open.isEmpty ? slots : open).min { CareCalendar.monthsUntil($0, from: month) < CareCalendar.monthsUntil($1, from: month) }
        return next?.feedSlot ?? .spring
    }

    func upcoming(limit: Int) -> [MonthLine] {
        MonthLine.upcoming(from: month, year: year, tasks: tasks, marks: markKeys, limit: limit)
    }

    func doneCount(ticksRest: Bool) -> Int {
        tasks.filter { (ticksRest || !$0.isRest) && CareCalendar.isDone($0, marks: markKeys, year: year, month: month) }.count
    }
}

/// Einträge im Tagebuch, die einen Kalender-Schritt erledigen: gedüngt, nachgesät, zum ersten Mal gemäht.
enum DiaryWork {
    static func markKey(_ kind: DiaryKind, date: Date, tasks: [CareTask], calendar: Calendar = TextLanguage.calendar) -> String? {
        let ids: Set<String>
        switch kind {
        case .feed: ids = Set(FeedSlot.allCases.map(\.rawValue))
        case .seed: ids = ["overseed"]
        case .mow: ids = ["first_mow"]
        case .water, .other: return nil
        }
        let month = calendar.component(.month, from: date), year = calendar.component(.year, from: date)
        return tasks.first { ids.contains($0.id) && $0.months.contains(month) }.map { CareCalendar.markKey($0, year: year, month: month) }
    }
}

/// Die Antwort „in den letzten sechs Wochen gedüngt“ zu einem Foto.
struct FeedReport: Equatable {
    let date: Date
    /// Vom Nutzer bestätigt: noch einmal gedüngt seit der vorigen Düngung.
    var isAgain = false
}

/// Wann gedüngt wurde und was davon in dieses Rasenjahr fällt.
enum FeedLog {
    /// Tag eines Düngehakens. Wer im September den April nachträgt, hat nicht im September gedüngt.
    static func date(of mark: CareMark, tasks: [CareTask], calendar: Calendar) -> Date? {
        guard let slot = FeedSlot(rawValue: CareMark.taskID(of: mark.key)), let task = tasks.first(where: { $0.id == slot.rawValue }) else { return nil }
        let day = calendar.dateComponents([.year, .month], from: mark.date)
        guard let month = day.month, let year = day.year else { return nil }
        let markYear = mark.key.split(separator: "-").last.flatMap { Int($0) } ?? year
        if task.months.contains(month), year == markYear { return mark.date }
        let last = calendar.date(from: DateComponents(year: markYear, month: task.months.last ?? month, day: 15, hour: 12)) ?? mark.date
        return min(last, mark.date)
    }

    /// Jahr, in dem das Rasenjahr beginnt: im Norden im Januar, im Süden im Juli.
    static func season(_ date: Date, southern: Bool, calendar: Calendar) -> Int {
        let day = calendar.dateComponents([.year, .month], from: date)
        let year = day.year ?? 0
        return southern && (day.month ?? 1) < 7 ? year - 1 : year
    }

    /// Haken-Schlüssel dieser Gabe im laufenden Rasenjahr.
    static func seasonKey(_ task: CareTask, now: Date, southern: Bool, calendar: Calendar) -> String {
        let start = season(now, southern: southern, calendar: calendar), month = task.months.first ?? 1
        return CareCalendar.markKey(task, year: southern && month < 7 ? start + 1 : start, month: month)
    }

    /// Alle Düngungen. Ein Eintrag bis drei Tage neben einem Haken ist dieselbe; „in den letzten sechs Wochen gedüngt“ zählt nur,
    /// wenn für diese Zeit sonst nichts notiert ist oder der Nutzer eine weitere Düngung bestätigt hat.
    static func events(marks: [CareMark], logged: [FeedEvent], said: [FeedReport], tasks: [CareTask], now: Date, southern: Bool, calendar: Calendar) -> [FeedEvent] {
        let season = Dictionary(tasks.compactMap { task in
            task.feedSlot.map { (seasonKey(task, now: now, southern: southern, calendar: calendar), $0) }
        }, uniquingKeysWith: { first, _ in first })
        var result = marks.compactMap { mark -> FeedEvent? in
            guard FeedSlot(rawValue: CareMark.taskID(of: mark.key)) != nil else { return nil }
            // Eine Gabe, die nach geänderten Angaben nicht mehr im Plan steht, ist trotzdem gedüngt.
            return FeedEvent(date: date(of: mark, tasks: tasks, calendar: calendar) ?? mark.date, nitrogen: mark.nitrogen, slot: season[mark.key])
        }
        let marked = result.map(\.date)
        var used = Set(marks.map(\.key))
        for entry in logged.sorted(by: { $0.date < $1.date }) {
            if let index = marked.firstIndex(where: { abs($0.timeIntervalSince(entry.date)) < 3 * 86_400 }) {
                // Dieselbe Düngung: Die größere Menge gilt.
                result[index].nitrogen = max(result[index].nitrogen, entry.nitrogen)
                continue
            }
            let key = DiaryWork.markKey(.feed, date: entry.date, tasks: tasks, calendar: calendar)
            let isNew = key.map { used.insert($0).inserted } ?? false
            result.append(FeedEvent(date: entry.date, nitrogen: entry.nitrogen, isOwn: true, slot: isNew ? key.flatMap { season[$0] } : nil, entryID: entry.entryID))
        }
        let before = Double(Nitrogen.pauseDays) * 86_400
        for report in said.sorted(by: { $0.date < $1.date }) {
            let start = report.isAgain ? 3 * 86_400 : before
            guard !result.contains(where: { $0.date > report.date - start && $0.date < report.date + 3 * 86_400 }) else { continue }
            result.append(FeedEvent(date: report.date, isOwn: true))
        }
        return result
    }
}
