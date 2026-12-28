import Foundation

/// Welcher Sender läuft? Die Regel für alle Sendernamen, ohne Netz und ohne Uhr: Sie bekommt gesagt, wann gedrückt und was gehört wurde.
///
/// Der Fernseher nennt den neuen Sender verspätet, und niemand weiß, wie sehr. Sicher ist nur: Mehrere Umschaltungen kommen im selben
/// Abstand an, in dem gedrückt wurde. Hat der Name seit dem letzten bestätigten Sender gewechselt und steht er danach länger still, als
/// das Drücken gedauert hat, ist alles angekommen. Dann ist er bestätigt, vorher wird er weder gezeigt noch gemerkt.
struct StationTrail {
    /// Eine Antwort des Fernsehers: was er nannte, wann gefragt wurde und wann sie da war.
    struct Answer {
        let name: String, asked: Date, came: Date
    }

    /// Der bestätigte Sender. nil: unbekannt, oder es ist noch nicht alles angekommen.
    private(set) var named: (name: String, at: Date)?
    /// Der bestätigte Sender vor dem ersten offenen Druck.
    private var start: String?
    /// Unmittelbar vor dem Druck genannt, nicht nur gemerkt.
    private var isFresh = false
    /// Erste und letzte Taste, von der noch nicht feststeht, ob sie angekommen ist.
    private var open: (first: Date, last: Date)?
    /// Was er zuletzt nannte, seit wann, und ob er davor einen anderen nannte.
    private var run: (name: String, since: Date, changed: Bool)?
    /// Bestätigt, aber erst einmal gehört.
    private var once: Answer?
    /// Was er seit dem letzten Druck nannte.
    private var round: [String] = []
    private var isQuick = false
    /// Nur der letzte Druck ist offen gewesen: Der Name davor war wirklich der Sender davor.
    private var isSingle = true
    /// Der Sender vor dem bestätigten.
    private var before: String?

    /// Beim Öffnen genannt. Solange ein Druck offen ist, kann es ein Sender dazwischen sein.
    mutating func opened(_ name: String?, at: Date, rest: Double) {
        if let last = open?.last, at.timeIntervalSince(last) < rest { return }
        open = nil; once = nil
        named = name.map { ($0, at) }
    }

    /// Eine andere Taste, die den Sender vielleicht wechselt (Ziffern, OK, eine App). Was noch unterwegs ist, bleibt offen: Vergäße die
    /// Regel es, gälte der Sender dazwischen als der laufende. Liegt die letzte Taste länger als `rest` zurück, ist aber alles angekommen:
    /// Sonst wüchse der Zeitraum mit jeder Taste weiter, und beim Umschalten danach stünden keine Namen mehr da.
    mutating func disturbed(at: Date, rest: Double, life: Double) {
        if let last = open?.last, at.timeIntervalSince(last) >= rest { open = nil; named = nil }
        if let first = open?.first { open = (first, at) } else { begin(remembered(at, life), isFresh: false, at: at) }
        clear()
    }

    /// Ein Pfeil: Er bewegt eine Auswahl, umgeschaltet wird erst mit OK. Der gemerkte Name gilt vorsichtshalber nicht mehr, aber es ist
    /// nichts unterwegs, worauf zu warten wäre; was es schon war, bleibt es.
    mutating func moved() { clear() }

    /// Zapuno lag im Hintergrund: Der gemerkte Name gilt nicht mehr, ein offener Druck bleibt offen.
    mutating func paused() { named = nil; once = nil }

    private func remembered(_ now: Date, _ life: Double) -> String? {
        named.flatMap { now.timeIntervalSince($0.at) < life ? $0.name : nil }
    }

    private mutating func begin(_ name: String?, isFresh: Bool, at: Date) {
        start = name
        self.isFresh = isFresh
        open = (at, at)
        run = nil
    }

    private mutating func clear() { named = nil; once = nil; round = []; before = nil }

    /// Umgeschaltet. `answer`: was er unmittelbar davor nannte. `rest`: So lange nach dem letzten Druck ist auch ein sehr langsamer
    /// Fernseher fertig. `life`: So lange gilt ein gemerkter Name.
    mutating func pressed(at: Date, isQuick: Bool, answer: Answer?, rest: Double, life: Double) {
        if let once, open != nil { confirm(once) }
        if let last = open?.last {
            let isDone = at.timeIntervalSince(last) >= rest
            if let answer, hears(answer) || isDone { confirm(answer) } else if isDone { open = nil }
        }
        if let first = open?.first { open = (first, at) } else { begin(answer?.name ?? remembered(at, life), isFresh: answer != nil, at: at) }
        clear()
        self.isQuick = isQuick
        isSingle = open?.first == at
    }

    /// Eine Antwort nach dem Umschalten. Liefert das Paar, das jetzt gezeigt werden darf: erst, wenn er den Namen zweimal hintereinander
    /// nennt, und nie beim schnellen Durchschalten. `isLast`: die letzte dieser Nachfragen.
    mutating func heard(_ a: Answer, isLast: Bool) -> (from: String, to: String)? {
        let previous = round.last
        round.append(a.name)
        guard open != nil else {
            // Schon bestätigt. Kommt danach noch ein anderer, wird es berichtigt.
            if let previous, previous != a.name { before = previous; named = nil }
            guard previous == a.name, named == nil else { return nil }
            named = (a.name, a.came)
            return pair(to: a.name)
        }
        let isSure = hears(a), other = round.last { $0 != a.name }
        // Der alte ist nur gemerkt: Ein einziger neuer Name zählt erst nach der letzten Nachfrage. Beim schnellen Durchschalten zählt in
        // der Runde nur ein gehörter Wechsel; alles andere klärt die nächste Frage.
        guard isSure, other != nil || (!isQuick && (isFresh || isLast)) else { once = nil; return nil }
        once = a
        guard previous == a.name else { return nil }
        before = other ?? start
        confirm(a)
        return pair(to: a.name)
    }

    /// In Ruhe nachgesehen: Das gilt.
    mutating func rested(_ a: Answer) { confirm(a) }

    private func pair(to name: String) -> (from: String, to: String)? {
        guard !isQuick, isSingle, let before, before != name else { return nil }
        return (before, name)
    }

    private mutating func confirm(_ a: Answer) {
        named = (a.name, a.came)
        open = nil; once = nil
    }

    /// Ist mit dieser Antwort alles angekommen?
    private mutating func hears(_ a: Answer) -> Bool {
        if run?.name != a.name { run = (a.name, a.came, run != nil || (start != nil && start != a.name)) }
        guard let run, let open, run.changed else { return false }
        return max(0, a.asked.timeIntervalSince(run.since)) >= open.last.timeIntervalSince(open.first)
    }
}
