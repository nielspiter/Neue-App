import Foundation

/// Welche Zeile steht oben, und wohin muss die Seite rücken? Reine Rechnung ohne Ansicht: `ReadingDesk` meldet jede neue Lage und führt
/// aus, was hier herauskommt.
///
/// Drei Abschnitte: Eine gemerkte Zeile wird oben gehalten, solange die Zeilen noch wachsen. Rollt der Nutzer vorher selbst, gilt ab da
/// seine Stelle. Steht die Seite, zählt jedes Rollen als Lesen.
struct ReadingFollow {
    private(set) var tracker = ReadingTracker()
    private(set) var snapshot = ScrollSnapshot()
    /// Diese Zeile bleibt oben, solange die Zeilen noch wachsen und der Nutzer nicht selbst rollt.
    private(set) var held: String?
    /// Der Nutzer bestimmt, wo die Seite steht: Er hat gerollt, oder es gab nichts zu halten.
    private(set) var isFree = false
    /// Alle Zeilen sind fertig.
    private(set) var isComplete = false
    /// Um so viel ist der Inhalt über der Leseposition gewachsen, seit zuletzt nachgerückt wurde.
    private(set) var pendingGrowth: CGFloat = 0

    struct Outcome: Equatable {
        /// Diese Zeile steht oben, weil der Nutzer gerollt hat; `nil`: Lesestand nicht ändern.
        var line: String?
        /// Die Seite muss nachrücken (`delta`).
        var needsMove = false
    }

    /// Lage der gehaltenen Zeile, gemessen vom oberen Rand.
    var heldTop: CGFloat? { held.flatMap { id in snapshot.frames.first { $0.id == id }?.top } }

    /// Um so viel muss die Seite jetzt rücken.
    var delta: CGFloat { held != nil ? heldTop ?? 0 : pendingGrowth }

    /// Neue Lage der Zeilen. Wächst über der Leseposition etwas, rückt die Seite mit: Die Zeile unter dem Auge bleibt, wo sie ist.
    mutating func update(_ new: ScrollSnapshot, isTouched: Bool = false) -> Outcome {
        let old = snapshot
        let growth = ScrollAnchor.growth(from: old, to: new)
        snapshot = new
        if isTouched, !isComplete, !isFree { free(at: old.offset) }
        if held != nil { return Outcome(needsMove: abs(heldTop ?? 0) > 1) }
        pendingGrowth += growth
        guard pendingGrowth == 0 else { return Outcome(needsMove: true) }
        guard isComplete || isFree else { return Outcome() }
        return Outcome(line: tracker.line(offset: new.offset, frames: new.frames))
    }

    /// Diese Zeile oben halten, bis die Seite steht.
    mutating func hold(_ id: String) {
        guard !isFree, !isComplete else { return }
        held = id
    }

    /// Ab dieser Stelle zählt Rollen als Lesen, auch wenn unten noch Zeilen wachsen.
    mutating func free(at offset: CGFloat) {
        guard !isFree, !isComplete else { return }
        isFree = true
        held = nil
        tracker.settle(at: offset)
    }

    /// Die Seite ist um so viel gerückt. Nachrücken ist kein Lesen: Der Messpunkt wandert mit.
    mutating func moved(by distance: CGFloat) {
        if held == nil { tracker.shift(by: distance) }
        pendingGrowth = 0
    }

    /// Alle Zeilen sind fertig: Ab jetzt zählt Rollen als Lesen.
    mutating func complete() {
        held = nil
        if !isFree { tracker.settle(at: snapshot.offset) }
        isComplete = true
    }

    /// Rollstand nach dem Nachrücken, innerhalb der Seite. `visible`: Höhe des sichtbaren Teils, `end`: letzter Rollstand laut Rollfläche.
    func target(from offset: CGFloat, top: CGFloat, visible: CGFloat, end: CGFloat) -> CGFloat {
        // Solange die Zeilen wachsen, hinkt die Rollfläche hinterher; dann zählt, wie weit die Zeilen wirklich reichen.
        let linesEnd = offset + (snapshot.frames.map(\.bottom).max() ?? 0) - visible
        return max(top, min(max(top, end, linesEnd), offset + delta))
    }
}
