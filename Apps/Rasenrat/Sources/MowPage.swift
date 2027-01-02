import Foundation
import SwiftData
import PhotoCore

// Neue Startseite (`LookVariant.bold`): was wo steht und wo die Schilder im Foto liegen. Ohne Oberfläche, in den Tests geprüft.

/// Ein Bild der Startseite: eine Arbeit, dahinter eine danach; alle übrigen und das Gemachte stehen auf der Seite des Monats.
struct MowPage: Equatable {
    /// Warum es gerade kein „Erledigt“ gibt.
    enum Hold: Equatable {
        /// Erst die Frage zur Packung.
        case pack(FeedSlot)
        /// Der Satz sagt, warum nicht; `asksAmount`: Menge früherer Düngungen fehlt, sie lässt sich gleich eintragen.
        case blocked(String, asksAmount: Bool)
    }

    struct Row: Equatable, Identifiable {
        let id: String
        let taskID: String
        var title: String
        /// „200 g auf 10 m²“, „geht bis Oktober“.
        var line: String?
        /// Bedingung vom Befund oder aus der Anleitung.
        var hint: String?
        var notes: [String] = []
        /// Nennt eine giftige oder unsichere Pflanze: der eine fett gesetzte Hinweis im Bild.
        var isAlarm = false
        /// Kommt die Arbeit erst noch, darf ihr Hinweis ruhig stehen. Nie bei Pflanzen: Sie stehen jetzt schon im Rasen.
        var isCalm: Bool { !isAlarm && CareTask.textID(taskID) != "weeds_dig" }
    }

    /// Die jetzige Arbeit.
    let step: WorkStep?
    let current: Row?
    let hold: Hold?
    /// Offene Arbeiten danach.
    let open: [Row]
    let done: [Row]
    /// Der Befund auf dem Foto gehört zur jetzigen Arbeit; gehört es zu einer anderen, steht dort ein Beispielfoto oder der Mäher.
    let showsPhoto: Bool

    /// Alle Arbeiten des Monats, gezählt wie im Kalender.
    let total: Int
    /// Was in einem späteren Monat neu dazukommt; nur, wenn diesen Monat nach der jetzigen Arbeit nichts mehr offen ist.
    var next: NextMonth?
    /// Winterruhe: ein Zustand ohne Abhaken. `current` nennt dann, warum der Rasen in Ruhe bleibt.
    var isResting = false

    struct NextMonth: Equatable {
        let month: Int
        let year: Int
        let rows: [Row]
    }

    /// „Erledigt“ gibt es nur ohne offene Frage und ohne Sperre.
    var canFinish: Bool { step != nil && hold == nil }

    /// Nichts zu tun: alles gemacht, Pause oder Winterruhe.
    var isQuiet: Bool { step == nil }

    /// Die eine Arbeit, die nach der jetzigen genannt wird; alle übrigen stehen auf der Seite des Monats.
    /// Die Warnung vor einer giftigen Pflanze geht vor, damit sie nie erst auf der nächsten Seite steht.
    var follow: Row? { open.first(where: \.isAlarm) ?? open.first }

    /// Die Arbeit danach steht im selben Absatz wie der Ort. Bei einem Schutzhinweis oder einer Frage zur jetzigen Arbeit steht sie erst dahinter.
    var joinsFollow: Bool {
        guard let current, hold == nil else { return false }
        return current.notes.isEmpty
    }

    /// Der kurze Text unter der Überschrift: „Am Zaun. Danach Schattenrasen nachsäen, 200 g auf 10 m². Nur ab vier Sonnenstunden am Tag.“
    func lead(place: String?) -> String {
        MowText.sentences([place, current?.hint, joinsFollow ? follow.map { MowText.follow($0) } : nil])
    }

    /// Der Befund, wenn er nicht auf dem Foto steht, „Moos, kahle Stellen“. Ausgerechtes Moos steht dort nicht mehr, sonst sähe die Arbeit ungetan aus.
    func verdict(_ analysis: LawnAnalysis) -> String? {
        let isRaked = done.contains { $0.id.hasSuffix("advice.rake") }
        let left = analysis.problems.filter { !(isRaked && $0.kind == "moss") }
        return left.isEmpty ? nil : LawnProblem.list(Array(left.prefix(2)))
    }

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
        let all = book.monthSteps(book.month, year: book.year, wholeLawn: wholeLawn).filter { !$0.task.isRest }
        let done = all.filter(\.isDone).map { Row(id: "done-" + $0.id, taskID: $0.task.id, title: T($0.titleKey)) }
        let isAlone = agenda.now.map { openSteps($0, book, wholeLawn: wholeLawn).count < 2 } ?? true
        var later = agenda.later.filter { !$0.isRest }.enumerated().map { index, task in
            laterRow(task, book, wholeLawn: wholeLawn, isNext: isAlone && index == 0)
        }
        // Auch eine früher abgehakte Winterruhe bleibt ein Ruhemonat.
        let pause = CareCalendar.tasks(in: book.month, of: book.tasks).first(where: \.isRest)
        if let pause, agenda.now?.isRest ?? true {
            let row = Row(id: pause.id, taskID: pause.id, title: T(pause.nowKey), hint: T(pause.detailKey))
            return MowPage(step: nil, current: row, hold: nil, open: later, done: done, showsPhoto: false, total: all.count, isResting: true)
        }
        guard let task = agenda.now else {
            return MowPage(step: nil, current: nil, hold: nil, open: later, done: done, showsPhoto: false, total: all.count)
        }
        let undone = openSteps(task, book, wholeLawn: wholeLawn)
        guard let step = undone.first else {
            return MowPage(step: nil, current: nil, hold: nil, open: later, done: done, showsPhoto: false, total: all.count)
        }
        let hold = self.hold(step, book)
        let current = row(step, book, wholeLawn: wholeLawn, isCurrent: true, hold: hold)
        var rest = undone.dropFirst().map { row($0, book, wholeLawn: wholeLawn, isCurrent: false, hold: nil) }
        // Nur die nächste Arbeit heißt „Danach …“.
        if let first = rest.first { rest[0].title = T("home.later", first.title) }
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

    private static func openSteps(_ task: CareTask, _ book: LawnBook, wholeLawn: Bool) -> [WorkStep] {
        book.steps(task, month: book.month, year: book.year, wholeLawn: wholeLawn).filter { !$0.isDone }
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
        var key = step.titleKey
        // „Jetzt Moos ausrechen“: Auch Vorarbeiten und der Schattenrasen haben ihren eigenen Satz.
        if isCurrent, !isBlocked { key = isPlain ? step.task.nowKey : step.titleKey + ".now" }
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

    /// Die nächste Arbeit heißt „Danach Herbstdünger“, mit der Frist darunter; jede weitere „Herbstdünger bis Oktober“ in einer Zeile.
    private static func laterRow(_ task: CareTask, _ book: LawnBook, wholeLawn: Bool, isNext: Bool) -> Row {
        let name = T(task.titleKey)
        var row = Row(id: "later-" + task.id, taskID: task.id, title: isNext ? T("home.later", name) : name)
        let end = CareCalendar.windowEnd(task, month: book.month)
        if !isNext, book.block(task) == nil, let end, end != book.month {
            row.title = T("home.titleUntil", name, MonthName.inText(end))
        } else {
            row.line = book.laterLine(task, wholeLawn: wholeLawn)
        }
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
        return MowText.glued(text)
    }
}

/// Der kurze Text der neuen Startseite aus einzelnen Angaben.
enum MowText {
    /// Hängt Angaben als Sätze aneinander; ein Punkt kommt nur dazu, wo keiner steht.
    static func sentences(_ parts: [String?]) -> String {
        parts.compactMap { $0 }.filter { !$0.isEmpty }.map { isSentence($0) ? $0 : $0 + "." }.joined(separator: " ")
    }

    /// „Danach Schattenrasen nachsäen, 200 g auf 10 m². Nur ab vier Sonnenstunden am Tag.“ Eine Sperre bleibt ein eigener Satz.
    static func follow(_ row: MowPage.Row) -> String {
        guard let line = row.line else { return sentences([row.title, row.hint]) }
        if isSentence(line) { return sentences([row.title, line, row.hint]) }
        return sentences(["\(row.title), \(glued(line))", row.hint])
    }

    /// Zahl und Einheit bleiben in einer Zeile.
    static func glued(_ text: String) -> String {
        text.replacingOccurrences(of: " g ", with: "\u{00A0}g ").replacingOccurrences(of: " m²", with: "\u{00A0}m²")
    }

    private static func isSentence(_ text: String) -> Bool {
        guard let last = text.last else { return false }
        return ".!?…".contains(last)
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

    /// Die Pflanze, die der Schutzhinweis zuerst nennt (`StepNotes.plants`): giftig vor vielleicht giftig vor unsicher.
    var warnedPlant: Weed? {
        plants.first { $0.warning == .toxic } ?? plants.first { [.possible, .fungus].contains($0.warning) } ?? plants.first
    }

    /// Das jüngste eigene Foto, auf dem genau diese Pflanze gefunden wurde.
    var warnedPlantCheck: LawnCheck? {
        guard let plant = warnedPlant else { return nil }
        let recent = checks.filter { now.timeIntervalSince($0.date) < Double(Self.findingDays) * 86_400 && $0.photo != nil }
        return recent.sorted { $0.date > $1.date }.first { check in
            (check.analysis?.weeds ?? []).contains { $0.needsCare && $0.name == plant.name }
        }
    }
}

/// Mitgeliefertes Foto, das zur Arbeit passt, wenn es kein eigenes dazu gibt. In der App immer mit „Beispiel“.
enum MowExample {
    /// `nil`: Zur Arbeit passt keines (Mähen, Laub, Winterruhe).
    static func photo(_ page: MowPage, plant: Weed? = nil) -> String? {
        if page.isResting { return nil }
        guard let step = page.step else { return "demo-verlauf-3" }
        return photo(task: step.task.id, plant: plant)
    }

    /// - Parameter plant: die Pflanze, vor der daneben gewarnt wird. Ein Foto einer anderen Pflanze steht nie neben ihrem Namen.
    static func photo(task id: String, plant: Weed? = nil) -> String? {
        switch CareTask.textID(id) {
        // Lückiger, müder Rasen.
        case "overseed", "scarify", "aerate", "soil_test", "feed_spring", "feed_summer", "feed_autumn", "water", "rinse", "nematodes":
            return "demo-verlauf-1"
        case "weeds_dig":
            guard let plant else { return "demo-loewenzahn" }
            switch plant.guide?.id {
            case "buttercup": return "demo-hahnenfuss"
            case "dandelion": return "demo-loewenzahn"
            default: return nil
            }
        default: return nil
        }
    }
}

/// „Foto vom 9. September“; aus einem anderen Jahr mit der Jahreszahl.
enum MowPhotoDay {
    static func title(_ date: Date, year: Int, calendar: Calendar = TextLanguage.calendar) -> String {
        let day = Date.FormatStyle.appDateTime.day().month(.wide).locale(AppLocale.current)
        let isThisYear = calendar.component(.year, from: date) == year
        return T("home.photo.day", date.formatted(isThisYear ? day : day.year()))
    }
}

/// Die Schilder im Foto: ein Ring genau um die Fundstelle, das Wort daneben. Nichts verdeckt die Stelle.
enum MowMarks {
    struct Placed: Equatable {
        let mark: PhotoMark
        /// Das Schild mit dem Wort.
        let frame: CGRect
        /// Die Fundstelle: Mitte des Rings.
        let spot: CGPoint
    }

    /// Abstand zwischen Ring und Schild.
    static let lead: CGFloat = 8
    /// Abstand der Schilder zum Rand des Fotos.
    static let inset: CGFloat = 8
    /// Ring um die Fundstelle.
    static func ring(pill: CGFloat) -> CGFloat { pill * 2.1 }
    /// Abstand von „Beispiel“ und Mäher zum Rand.
    static let edge: CGFloat = 16
    /// „Beispiel“ steht so weit unter der Uhr.
    static let tagTop: CGFloat = 4

    /// Nur Stellen aus dem Befund. „Schatten“ ist hier nur dann eine Fundstelle, wenn er selbst das Problem ist.
    static func shown(_ analysis: LawnAnalysis) -> [PhotoMark] {
        let isShadeTheProblem = analysis.problems.contains { $0.kind == "too_much_shade" }
        return (analysis.marks ?? []).filter { mark in
            guard let kind = mark.known else { return false }
            return kind != .shade || isShadeTheProblem
        }
    }

    /// Lage des ganzen Fotos, wenn es den Rahmen füllt. Der Ausschnitt rückt so, dass die Fundstellen in der Mitte liegen.
    /// `top`, `bottom`: dort liegen die Uhr und die weiße Fläche über dem Foto.
    static func imageRect(_ image: CGSize, in frame: CGSize, marks: [PhotoMark], pill: CGFloat, top: CGFloat = 0, bottom: CGFloat = 0) -> CGRect {
        guard image.width > 0, image.height > 0 else { return CGRect(origin: .zero, size: frame) }
        let scale: CGFloat = max(frame.width / image.width, frame.height / image.height)
        let width: CGFloat = image.width * scale
        let height: CGFloat = image.height * scale
        let xs = marks.map { CGFloat($0.x) * width }
        let ys = marks.map { CGFloat($0.y) * height }
        let edge: CGFloat = inset + pill / 2
        let x = offset(xs, length: width, room: frame.width, lower: edge, upper: frame.width - edge)
        let y = offset(ys, length: height, room: frame.height, lower: top + edge, upper: frame.height - bottom - edge)
        return CGRect(x: x, y: y, width: width, height: height)
    }

    /// Verschiebung auf einer Achse: Fundstellen in die Mitte, keine am Rand abgeschnitten, das Foto füllt den Rahmen immer ganz.
    private static func offset(_ points: [CGFloat], length: CGFloat, room: CGFloat, lower: CGFloat, upper: CGFloat) -> CGFloat {
        var result: CGFloat = (room - length) / 2
        if let first = points.min(), let last = points.max() {
            result = (lower + upper) / 2 - (first + last) / 2
            result = max(result, lower - first)
            result = min(result, upper - last)
        }
        return min(0, max(room - length, result))
    }

    /// Schild rechts vom Ring, sonst links, darunter oder darüber; nie auf einem Ring, einem anderen Schild oder „Beispiel“. Was außerhalb liegt
    /// oder keinen Platz hat, fehlt; auf der Seite zum Befund steht es weiter.
    static func place(_ marks: [PhotoMark], image: CGRect, in frame: CGSize, pill: CGFloat, blocked: [CGRect],
                      top: CGFloat = 0, bottom: CGFloat = 0, width: (PhotoMark) -> CGFloat) -> [Placed] {
        let whole = CGRect(x: 0, y: top, width: frame.width, height: max(frame.height - top - bottom, 0))
        let free: CGRect = whole.insetBy(dx: inset - 0.5, dy: inset - 0.5)
        let radius: CGFloat = ring(pill: pill) / 2
        let spots: [CGPoint] = marks.map { CGPoint(x: image.minX + CGFloat($0.x) * image.width, y: image.minY + CGFloat($0.y) * image.height) }
        let rings: [CGRect] = spots.filter { whole.contains($0) }
            .map { CGRect(x: $0.x - radius, y: $0.y - radius, width: 2 * radius, height: 2 * radius) }
        var taken = blocked
        var result: [Placed] = []
        for (mark, spot) in zip(marks, spots) where whole.contains(spot) {
            let size = CGSize(width: width(mark), height: pill)
            let fitting = options(spot, size: size, radius: radius, free: free, mark: mark).first { item in
                free.contains(item.frame) && !(taken + rings).contains { $0.intersects(item.frame) }
            }
            guard let fitting else { continue }
            taken.append(fitting.frame)
            result.append(fitting)
        }
        return result
    }

    private static func options(_ spot: CGPoint, size: CGSize, radius: CGFloat, free: CGRect, mark: PhotoMark) -> [Placed] {
        let away: CGFloat = radius + lead
        let top: CGFloat = spot.y - size.height / 2
        // Über und unter dem Ring rückt das Schild zur Seite, bis es ganz im Bild liegt.
        let middle: CGFloat = min(max(spot.x - size.width / 2, free.minX + 0.5), max(free.maxX - size.width - 0.5, free.minX + 0.5))
        func placed(_ x: CGFloat, _ y: CGFloat) -> Placed {
            Placed(mark: mark, frame: CGRect(origin: CGPoint(x: x, y: y), size: size), spot: spot)
        }
        return [placed(spot.x + away, top), placed(spot.x - away - size.width, top),
                placed(middle, spot.y + away), placed(middle, spot.y - away - size.height)]
    }
}

/// Höhe des Fotos: so groß wie vorgesehen, aber nur so groß, dass die offenen Arbeiten mit ihren Schutzhinweisen darunter noch zu sehen sind.
enum MowPhotoHeight {
    static func fit(viewport: CGFloat, needed: CGFloat, least: CGFloat, most: CGFloat) -> CGFloat {
        min(max(viewport - needed, least), max(most, least))
    }
}

/// Abhaken auf der neuen Startseite, mit dem Weg zurück.
@MainActor
enum MowFinish {
    static func key(_ step: WorkStep, month: Int, year: Int) -> String {
        guard let prep = step.prep else { return CareCalendar.markKey(step.task, year: year, month: month) }
        return PrepWork.markKey(prep, for: step.task, year: year, month: month)
    }

    /// „Moos ausrechen: erledigt“, für VoiceOver auf dem Knopf und in der Zeile „Rückgängig machen“.
    static func message(_ step: WorkStep) -> String { T("home.finish", T(step.titleKey)) }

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
