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
    /// Erster und letzter Druck, von dem noch nicht feststeht, ob er angekommen ist.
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
    mutating func opened(_ name: String?, at: Date) {
        if open == nil { named = name.map { ($0, at) } }
    }

    /// Umgeschaltet. `answer`: was er unmittelbar davor nannte. `rest`: So lange nach dem letzten Druck ist auch ein sehr langsamer
    /// Fernseher fertig. `life`: So lange gilt ein gemerkter Name.
    mutating func pressed(at: Date, isQuick: Bool, answer: Answer?, rest: Double, life: Double) {
        if let once, open != nil { confirm(once) }
        if let answer, let last = open?.last, hears(answer) || at.timeIntervalSince(last) >= rest { confirm(answer) }
        if let first = open?.first { open = (first, at) } else {
            start = answer?.name ?? named.flatMap { at.timeIntervalSince($0.at) < life ? $0.name : nil }
            isFresh = answer != nil
            open = (at, at)
            run = nil
        }
        named = nil; once = nil; round = []; before = nil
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
