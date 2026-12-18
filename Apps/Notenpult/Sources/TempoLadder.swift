import Foundation

/// Tempo-Leiter eines Abschnitts (reine Rechnung, ohne Ansicht).
/// Regeln: Start beim Starttempo; nach einem sauberen Durchgang +4 Schläge pro Minute bis zum Zieltempo;
/// nach zweimal „nochmal“ in Folge −4 (nie unter das Starttempo). Sauber gilt der Abschnitt erst,
/// wenn er im Zieltempo sauber gespielt wurde.
struct TempoLadder: Equatable {
    static let step = 4
    static let bpmRange = 30...240
    /// So oft „nochmal“ in Folge, bevor das Tempo sinkt.
    static let againLimit = 2

    let startBpm: Int
    let targetBpm: Int

    init(start: Int, target: Int) {
        let start = Self.clamp(start)
        startBpm = start
        targetBpm = max(start, Self.clamp(target))
    }

    static func clamp(_ bpm: Int) -> Int {
        min(max(bpm, bpmRange.lowerBound), bpmRange.upperBound)
    }

    /// Stufen der Treppe vom Start- bis zum Zieltempo (Abstand 4, das Zieltempo ist immer die letzte Stufe).
    var steps: [Int] {
        var result = Array(stride(from: startBpm, to: targetBpm, by: Self.step))
        result.append(targetBpm)
        return result
    }

    /// Stufe, auf der ein Tempo liegt (größte Stufe, die nicht schneller ist).
    func stepIndex(_ bpm: Int) -> Int {
        steps.lastIndex { $0 <= bpm } ?? 0
    }

    func initialState() -> SectionState { SectionState(currentBpm: startBpm) }

    /// Tempo in die Leiter zurückholen (z. B. nach geändertem Zieltempo).
    func clamped(_ state: SectionState) -> SectionState {
        var next = state
        next.currentBpm = min(max(state.currentBpm, startBpm), targetBpm)
        return next
    }

    /// Sauberer Durchgang: eine Stufe hinauf; im Zieltempo gilt der Abschnitt als sauber.
    func clean(_ state: SectionState, on date: Date = Date()) -> SectionState {
        var next = clamped(state)
        next.againInRow = 0
        next.cleanPasses += 1
        next.lastPracticed = date
        if next.currentBpm >= targetBpm {
            next.currentBpm = targetBpm
            next.status = .clean
        } else {
            next.currentBpm = min(next.currentBpm + Self.step, targetBpm)
            next.status = .shaky
        }
        return next
    }

    /// „Nochmal“: beim zweiten Mal in Folge eine Stufe hinunter, nie unter das Starttempo.
    func again(_ state: SectionState, on date: Date = Date()) -> SectionState {
        var next = clamped(state)
        next.lastPracticed = date
        next.status = .shaky
        next.againInRow += 1
        if next.againInRow >= Self.againLimit {
            next.currentBpm = max(next.currentBpm - Self.step, startBpm)
            next.againInRow = 0
        }
        return next
    }

    /// Fortschritt 0 bis 1: erreichte Stufen; die letzte zählt erst mit „sauber im Zieltempo“.
    func progress(_ state: SectionState) -> Double {
        let total = steps.count
        guard total > 0 else { return 0 }
        if state.status == .clean { return 1 }
        return Double(min(stepIndex(state.currentBpm), total - 1)) / Double(total)
    }
}

// MARK: - Fahrplan bis zum Auftritt

/// Ein Tag im Fahrplan.
struct PlanDay: Equatable {
    var date: Date
    var sectionIDs: [UUID]
    /// Tag vor dem Auftritt: das ganze Stück durchspielen.
    var isRunThrough: Bool
}

enum PracticePlan {
    /// Tage bis zum Auftritt (heute = 0, morgen = 1). Vergangene Tage zählen als 0.
    static func daysLeft(until date: Date, from now: Date, calendar: Calendar = .current) -> Int {
        let start = calendar.startOfDay(for: now)
        let end = calendar.startOfDay(for: date)
        return max(0, calendar.dateComponents([.day], from: start, to: end).day ?? 0)
    }

    /// Abschnitte pro Übetag, aufgerundet.
    static func sectionsPerDay(pending: Int, practiceDays: Int) -> Int {
        guard pending > 0 else { return 0 }
        guard practiceDays > 0 else { return pending }
        return Int((Double(pending) / Double(practiceDays)).rounded(.up))
    }

    /// Abschnitte, die noch Arbeit brauchen: wackelige vor offenen, schwierige zuerst, sonst nach Takten.
    static func pendingSections(_ piece: Piece) -> [PieceSection] {
        piece.sections.filter { $0.state.status != .clean }.sorted { a, b in
            let rankA = a.state.status == .shaky ? 0 : 1
            let rankB = b.state.status == .shaky ? 0 : 1
            if rankA != rankB { return rankA < rankB }
            if a.difficulty != b.difficulty { return a.difficulty > b.difficulty }
            return a.fromBar < b.fromBar
        }
    }

    /// Fahrplan von heute bis zum Tag vor dem Auftritt. Ab zwei Tagen ist der letzte Tag zum Durchspielen.
    /// Sind alle Abschnitte verteilt, beginnt die Runde von vorn (Wiederholen festigt).
    static func schedule(_ piece: Piece, from now: Date, calendar: Calendar = .current) -> [PlanDay] {
        guard let performance = piece.performanceDate else { return [] }
        let today = calendar.startOfDay(for: now)
        let days = daysLeft(until: performance, from: now, calendar: calendar)
        guard days > 0 else { return [PlanDay(date: today, sectionIDs: [], isRunThrough: true)] }
        let runThrough = days >= 2 ? 1 : 0
        let practiceDays = days - runThrough
        let pending = pendingSections(piece).map(\.id)
        let perDay = sectionsPerDay(pending: pending.count, practiceDays: practiceDays)
        var result: [PlanDay] = []
        for day in 0..<days {
            let date = calendar.date(byAdding: .day, value: day, to: today) ?? today
            if day >= practiceDays || pending.isEmpty {
                result.append(PlanDay(date: date, sectionIDs: [], isRunThrough: true))
                continue
            }
            let first = day * perDay
            let ids = (0..<min(perDay, pending.count)).map { pending[(first + $0) % pending.count] }
            result.append(PlanDay(date: date, sectionIDs: ids, isRunThrough: false))
        }
        return result
    }

    /// Heutiges Stück: das gewählte, sonst das mit dem nächsten Auftritt, sonst das zuletzt geübte oder neueste.
    static func todayPiece(_ pieces: [Piece], selected: UUID?, sessions: [PracticeSession], now: Date,
                           calendar: Calendar = .current) -> Piece? {
        if let selected, let piece = pieces.first(where: { $0.id == selected }) { return piece }
        let today = calendar.startOfDay(for: now)
        let upcoming = pieces.filter { ($0.performanceDate.map { calendar.startOfDay(for: $0) >= today }) ?? false }
            .sorted { ($0.performanceDate ?? .distantFuture) < ($1.performanceDate ?? .distantFuture) }
        if let next = upcoming.first { return next }
        let lastPracticed = sessions.filter { !$0.isTeacherNote }.sorted { $0.date > $1.date }
            .compactMap { session in pieces.first { $0.id == session.pieceID } }.first
        if let lastPracticed { return lastPracticed }
        return pieces.filter { !$0.isExample }.max { $0.createdAt < $1.createdAt } ?? pieces.first
    }
}

// MARK: - Tap-Tempo

/// Tempo aus Fingertipps: Abstand der letzten (bis zu fünf) Tipps; nach zwei Sekunden Pause beginnt die Messung neu.
struct TapTempo {
    static let resetGap: TimeInterval = 2.0
    private(set) var taps: [TimeInterval] = []

    mutating func tap(at time: TimeInterval) -> Int? {
        if let last = taps.last, time - last > Self.resetGap || time <= last { taps = [] }
        taps.append(time)
        if taps.count > 5 { taps.removeFirst(taps.count - 5) }
        guard taps.count >= 2, let first = taps.first, let last = taps.last else { return nil }
        let interval = (last - first) / Double(taps.count - 1)
        guard interval > 0 else { return nil }
        return TempoLadder.clamp(Int((60 / interval).rounded()))
    }

    mutating func reset() { taps = [] }
}

// MARK: - Wochen-Fahrplan (Bildschirm 6, Platz 1 v2: Fahrplan-Zeitachse)

/// Eine Woche im Fahrplan: Ziel-Tempo je noch nicht sauberem Abschnitt, oder Puffer (letzte Woche vor dem Auftritt).
struct PlanWeek: Equatable {
    struct Goal: Equatable {
        var sectionID: UUID
        var bpm: Int
    }
    var start: Date
    /// Letzter Tag der Woche (höchstens der Tag vor dem Auftritt).
    var end: Date
    var goals: [Goal]
    /// Puffer: ganz durchspielen, einmal vor Publikum.
    var isBuffer: Bool
    /// Die laufende Woche.
    var isCurrent: Bool
}

enum WeekPlan {
    /// Ab so vielen Tagen bis zum Auftritt plant NotaVolta in Wochen, darunter Tag für Tag (`PracticePlan.schedule`).
    static let minimumDays = 14

    /// Wochen von heute bis zum Tag vor dem Auftritt. Die letzte Woche ist Puffer; davor steigt das Ziel-Tempo jedes
    /// offenen oder wackeligen Abschnitts gleichmäßig vom heutigen Stand bis zum Zieltempo (auf Stufen der Tempo-Leiter
    /// abgerundet, die vorletzte Woche erreicht das Zieltempo). Ehrlich: Ziele, keine Vorhersage.
    static func weeks(_ piece: Piece, from now: Date, calendar: Calendar = .current) -> [PlanWeek] {
        guard let performance = piece.performanceDate else { return [] }
        let days = PracticePlan.daysLeft(until: performance, from: now, calendar: calendar)
        guard days >= minimumDays else { return [] }
        let today = calendar.startOfDay(for: now)
        let count = Int((Double(days) / 7).rounded(.up))
        let practiceWeeks = max(1, count - 1)
        let pending = PracticePlan.pendingSections(piece).sorted { $0.fromBar < $1.fromBar }
        var result: [PlanWeek] = []
        for index in 0..<count {
            let start = calendar.date(byAdding: .day, value: index * 7, to: today) ?? today
            let lastDay = min(index * 7 + 6, days - 1)
            let end = calendar.date(byAdding: .day, value: lastDay, to: today) ?? start
            let isBuffer = index == count - 1 && count > 1
            var goals: [PlanWeek.Goal] = []
            if !isBuffer {
                goals = pending.map { section in
                    let ladder = piece.ladder(for: section)
                    let now = min(max(section.state.currentBpm, ladder.startBpm), ladder.targetBpm)
                    let share = Double(index + 1) / Double(practiceWeeks)
                    let raw = Double(now) + Double(ladder.targetBpm - now) * min(share, 1)
                    let bpm = index + 1 >= practiceWeeks ? ladder.targetBpm : ladder.steps.last { Double($0) <= raw } ?? now
                    return PlanWeek.Goal(sectionID: section.id, bpm: max(bpm, now))
                }
            }
            result.append(PlanWeek(start: start, end: end, goals: goals, isBuffer: isBuffer, isCurrent: index == 0))
        }
        return result
    }
}

extension PlanWeek {
    /// Ziele als kurzer Text: erster Abschnitt mit „Takte“, die weiteren nur „16–23“ (wie Entwurf 6-3).
    func goalsText(_ piece: Piece) -> String {
        goals.enumerated().compactMap { index, goal -> String? in
            guard let section = piece.section(goal.sectionID) else { return nil }
            let label = index == 0 || section.fromBar == section.toBar ? section.barsText : "\(section.fromBar)–\(section.toBar)"
            return T("plan.goal", label, goal.bpm)
        }.joined(separator: " · ")
    }
}

