import Foundation
import SwiftData
import PhotoCore

// Startseite als Mäher-Bahn (`LookVariant.bold`): was wo steht und wann eine Fahrt zählt. Ohne Oberfläche, in den Tests geprüft.

/// Ein Bild der Startseite: oben eine Arbeit, darunter die übrigen, zuletzt das Gemachte.
struct MowPage: Equatable {
    /// Warum der Mäher gerade nicht fahren darf.
    enum Hold: Equatable {
        /// Erst die Frage zur Packung.
        case pack(FeedSlot)
        /// Der Satz sagt, warum nicht; `asksAmount`: Menge früherer Düngungen fehlt, sie lässt sich gleich eintragen.
        case blocked(String, asksAmount: Bool)
    }

    struct Row: Equatable, Identifiable {
        let id: String
        let taskID: String
        let title: String
        /// „200 g auf 10 m²“, „geht bis Oktober“.
        var line: String?
        /// Bedingung vom Befund oder aus der Anleitung.
        var hint: String?
        var notes: [String] = []
        /// Nennt eine giftige oder unsichere Pflanze: der eine fett gesetzte Hinweis im Bild.
        var isAlarm = false
    }

    /// Die jetzige Arbeit.
    let step: WorkStep?
    let current: Row?
    let hold: Hold?
    /// Offene Arbeiten danach.
    let open: [Row]
    let done: [Row]
    /// Der Befund auf dem Foto gehört zu dieser Arbeit; sonst bleibt das Foto weg.
    let showsPhoto: Bool

    /// Alle Arbeiten des Monats, gezählt wie im Kalender.
    let total: Int
    /// Was in einem späteren Monat neu dazukommt; nur, wenn diesen Monat nach der jetzigen Arbeit nichts mehr offen ist.
    var next: NextMonth?

    struct NextMonth: Equatable {
        let month: Int
        let year: Int
        let rows: [Row]
    }

    /// Fahren und „Erledigt“ gibt es nur ohne offene Frage und ohne Sperre.
    var canFinish: Bool { current != nil && hold == nil }

    static func make(_ book: LawnBook, wholeLawn: Bool) -> MowPage {
        var page = thisMonth(book, wholeLawn: wholeLawn)
        if page.open.isEmpty { page.next = nextMonth(book) }
        return page
    }

    /// Der nächste Monat mit neuen Arbeiten, aus demselben Kalender. Was schon diesen Monat läuft, steht dort nicht noch einmal.
    private static func nextMonth(_ book: LawnBook) -> NextMonth? {
        let now = CareCalendar.tasks(in: book.month, of: book.tasks)
        let known = Set(now.map { CareCalendar.markKey($0, year: book.year, month: book.month) })
        for line in book.upcoming(limit: 4) where line.month != book.month {
            let fresh = line.tasks.filter { !known.contains(CareCalendar.markKey($0, year: line.year, month: line.month)) }
            guard !fresh.isEmpty else { continue }
            return NextMonth(month: line.month, year: line.year, rows: fresh.prefix(3).map { nextRow($0, line.month, book) })
        }
        return nil
    }

    /// Ohne Menge: Sie wird erst gerechnet, wenn die Arbeit dran ist. Der Schutzhinweis steht schon da.
    private static func nextRow(_ task: CareTask, _ month: Int, _ book: LawnBook) -> Row {
        var row = Row(id: "next-" + task.id, taskID: task.id, title: T(task.titleKey))
        if let block = book.block(task) {
            row.line = block.text
            return row
        }
        if let end = CareCalendar.windowEnd(task, month: month), end != month { row.line = T("home.until", MonthName.long(end)) }
        row.notes = book.notes(task, showsAmount: false)
        return row
    }

    private static func thisMonth(_ book: LawnBook, wholeLawn: Bool) -> MowPage {
        let agenda = book.agenda
        let all = book.monthSteps(book.month, year: book.year, wholeLawn: wholeLawn)
        let done = all.filter(\.isDone).map { Row(id: "done-" + $0.id, taskID: $0.task.id, title: T($0.titleKey)) }
        var later = agenda.later.map { laterRow($0, book, wholeLawn: wholeLawn) }
        guard let task = agenda.now else {
            return MowPage(step: nil, current: nil, hold: nil, open: later, done: done, showsPhoto: true, total: all.count)
        }
        let undone = book.steps(task, month: book.month, year: book.year, wholeLawn: wholeLawn).filter { !$0.isDone }
        guard let step = undone.first else {
            return MowPage(step: nil, current: nil, hold: nil, open: later, done: done, showsPhoto: true, total: all.count)
        }
        let hold = self.hold(step, book)
        let current = row(step, book, wholeLawn: wholeLawn, isCurrent: true, hold: hold)
        var rest = undone.dropFirst().map { row($0, book, wholeLawn: wholeLawn, isCurrent: false, hold: nil) }
        // Fett steht der Hinweis im Bild nur einmal, bei der ersten Arbeit mit einer giftigen oder unsicheren Pflanze.
        var isTaken = current.isAlarm
        for index in rest.indices {
            rest[index].isAlarm = rest[index].isAlarm && !isTaken
            isTaken = isTaken || rest[index].isAlarm
        }
        for index in later.indices {
            later[index].isAlarm = later[index].isAlarm && !isTaken
            isTaken = isTaken || later[index].isAlarm
        }
        return MowPage(step: step, current: current, hold: hold, open: rest + later, done: done, showsPhoto: photoFits(task, book),
                       total: all.count)
    }

    /// Das gezeigte Foto ist das jüngste; es passt, wenn sein eigener Befund zu dieser Arbeit rät.
    private static func photoFits(_ task: CareTask, _ book: LawnBook) -> Bool {
        guard let latest = book.latest, let finding = book.findings.first(where: { $0.check.id == latest.id }) else { return false }
        return finding.step?.monthsAway == 0 && finding.step?.task.id == task.id
    }

    private static func hold(_ step: WorkStep, _ book: LawnBook) -> Hold? {
        // Eine Vorarbeit ohne Menge geht immer.
        guard step.prep == nil else { return nil }
        if let block = book.block(step.task) {
            if case .estimated = block { return .blocked(block.text, asksAmount: true) }
            return .blocked(block.text, asksAmount: false)
        }
        return book.asksPack(step.task).map { .pack($0) }
    }

    private static func row(_ step: WorkStep, _ book: LawnBook, wholeLawn: Bool, isCurrent: Bool, hold: Hold?) -> Row {
        let isPlain = step.prep == nil && step.titleKey == step.task.titleKey
        var isBlocked = false
        if case .blocked? = hold { isBlocked = true }
        let key = isCurrent && isPlain && !isBlocked ? step.task.nowKey : step.titleKey
        var row = Row(id: step.id, taskID: step.task.id, title: T(key))
        guard step.prep == nil, !isBlocked else { return row }
        let facts = book.line(step, wholeLawn: wholeLawn)
        row.notes = facts.notes
        row.isAlarm = isAlarm(step.task, book)
        if let plan = facts.plan {
            row.line = amount(plan)
            if step.titleKey == "advice.overseed.shade" { row.hint = T("advice.sun.if") }
            if plan.material.isWater { row.hint = T("water.ban.short") }
        } else if isCurrent, isPlain, !facts.asks {
            row.hint = Sentences.split(T(step.task.detailKey)).first
        }
        return row
    }

    private static func laterRow(_ task: CareTask, _ book: LawnBook, wholeLawn: Bool) -> Row {
        var row = Row(id: "later-" + task.id, taskID: task.id, title: T("home.later", T(task.titleKey)))
        row.line = book.laterLine(task, wholeLawn: wholeLawn)
        guard book.block(task) == nil else { return row }
        row.notes = book.notes(task, showsAmount: book.asksPack(task) == nil)
        row.isAlarm = isAlarm(task, book)
        return row
    }

    private static func isAlarm(_ task: CareTask, _ book: LawnBook) -> Bool {
        CareTask.textID(task.id) == "weeds_dig" && !book.plants.isEmpty
    }

    /// „200 g auf 10 m²“ in einer Zeile; Zahl und Einheit bleiben zusammen.
    static func amount(_ plan: StepPlan) -> String {
        let area = Int(plan.area)
        let text = plan.material.isWater ? T("amount.week", plan.text, area) : "\(plan.text) \(T("home.onArea", area))"
        return text.replacingOccurrences(of: " g ", with: "\u{00A0}g ").replacingOccurrences(of: " m²", with: "\u{00A0}m²")
    }
}

extension LawnBook {
    /// Bei einer späteren Arbeit: warum sie warten muss, wie lange noch Zeit ist, sonst die Menge.
    func laterLine(_ task: CareTask, wholeLawn: Bool) -> String? {
        if let block = self.block(task) { return block.text }
        if let end = CareCalendar.windowEnd(task, month: month), end != month { return T("home.until", MonthName.long(end)) }
        guard asksPack(task) == nil, let plan = self.plan(task, wholeLawn: wholeLawn) else { return nil }
        return T(plan.material.isWater ? "amount.week" : "home.amountFor", plan.text, Int(plan.area))
    }
}

/// Maße und Regeln der Fahrt. Alles in Punkten, `width` = Breite der Seite.
struct MowRide: Equatable {
    let width: CGFloat
    let height: CGFloat
    let margin: CGFloat

    /// Erst ab hier zählt die Fahrt; vorher rollt der Mäher zurück.
    static let enough: CGFloat = 0.8

    /// Breite des Mähwerks (`MowerImage.deck`).
    var deck: CGFloat { height * 0.89 }
    /// Durchmesser des weißen Kreises mit dem Haken.
    var circle: CGFloat { height > 90 ? 58 : 44 }
    /// Mitte des Mähers am Anfang: Der Griff liegt noch im Bild.
    var start: CGFloat { deck * 1.6 }
    /// Mitte des Kreises, dort endet die Fahrt.
    var end: CGFloat { max(width - margin - circle / 2, start + 1) }

    func position(_ pull: CGFloat) -> CGFloat { min(max(start + pull, start), end) }
    func share(_ pull: CGFloat) -> CGFloat { (position(pull) - start) / (end - start) }
    func isEnough(_ pull: CGFloat) -> Bool { share(pull) >= Self.enough }
    /// Die Pfeile stehen vor dem Kreis und verschwinden, sobald der Mäher losfährt.
    func arrowOpacity(_ pull: CGFloat) -> CGFloat { max(0, 1 - share(pull) * 4) }
}

/// Abhaken auf der Mäher-Bahn, mit dem Weg zurück.
@MainActor
enum MowFinish {
    static func key(_ step: WorkStep, month: Int, year: Int) -> String {
        guard let prep = step.prep else { return CareCalendar.markKey(step.task, year: year, month: month) }
        return PrepWork.markKey(prep, for: step.task, year: year, month: month)
    }

    /// „Moos ausrechen: Erledigt“.
    static func message(_ step: WorkStep) -> String { "\(T(step.titleKey)): \(T("home.markDone"))" }

    @discardableResult
    static func finish(_ step: WorkStep, book: LawnBook, context: ModelContext, badges: BadgeStore) -> Bool {
        let key = Self.key(step, month: book.month, year: book.year)
        let before = book.marks.filter { $0.key == key }.map { Backup.Mark($0) }
        guard CareMarks.set(step, done: true, month: book.month, year: book.year, book: book, context: context, badges: badges) else { return false }
        UndoCenter.shared.propose(message(step)) { try takeBack(key, before: before, context: context) }
        return true
    }

    /// Nimmt den neuen Haken weg; ein älterer von vor dem letzten Foto kommt wieder.
    static func takeBack(_ key: String, before: [Backup.Mark], context: ModelContext) throws {
        do {
            for mark in try context.fetch(FetchDescriptor<CareMark>()) where mark.key == key { context.delete(mark) }
            for item in before { context.insert(CareMark(key: item.key, date: item.date, nitrogen: item.nitrogen ?? 0)) }
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
