import CoreGraphics

/// Rechnet nach, bis ein angesprungener Absatz wirklich unter dem festen Kopf steht (reine Rechnung, ohne Ansicht).
/// Weit entfernte Absätze sind beim Anfahren noch nicht gezeichnet, und ein beschäftigtes iPhone setzt einen Sprung verspätet um.
/// Deshalb zählt nur eine Lage, die sich zwischen zwei Blicken nicht mehr bewegt. Hat ein Befehl noch nichts bewirkt, wird derselbe
/// wiederholt, statt den alten Abstand ein zweites Mal aufzuschlagen: Genau das führte über das Ziel hinaus bis ans Textende.
struct JumpAim {
    /// Wo der Absatz gerade steht.
    struct Look: Equatable {
        var top: CGFloat
        var height: CGFloat
    }

    enum Step: Equatable {
        case wait
        /// Anteil der Höhe, mit dem angefahren wird. `toTop`: Der Absatz ist höher als der freie Platz, gezielt wird auf seine Oberkante.
        case scroll(CGFloat, toTop: Bool)
        case done
    }

    /// Geschätzte Höhe des Absatzes, solange er nicht gezeichnet ist.
    let guess: CGFloat
    private(set) var share: CGFloat
    private(set) var isPinned = false
    /// Lage beim letzten Befehl und beim letzten Blick.
    private var before: CGFloat?
    private var last: Look?
    /// So oft stand der Absatz seit dem letzten Befehl oder der letzten Bewegung still.
    private var still = 0
    /// So oft hat ein Befehl nacheinander nichts bewirkt.
    private var idle = 0
    private var looks = 0

    /// Blicke, nach denen spätestens Schluss ist.
    static let limit = 60

    init(goal: CGFloat, view: CGFloat, guess: CGFloat, now: Look?) {
        self.guess = guess
        share = Self.share(goal, view, guess)
        before = now?.top
    }

    private static func share(_ goal: CGFloat, _ view: CGFloat, _ height: CGFloat) -> CGFloat { goal / max(200, view - height) }

    /// `goal`: Unterkante des Kopfes, `view`: Höhe des Ausschnitts.
    mutating func next(_ look: Look?, goal: CGFloat, view: CGFloat) -> Step {
        defer { self.last = look }
        looks += 1
        guard looks < Self.limit else { return .done }
        guard let look else {
            // Noch nicht gezeichnet: dasselbe Ziel noch einmal, mit den jetzt bekannten Maßen.
            still = self.last == nil ? still + 1 : 1
            guard still >= 3 else { return .wait }
            isPinned = false
            share = Self.share(goal, view, guess)
            return command(nil)
        }
        guard let last = self.last, abs(last.top - look.top) <= 0.5, abs(last.height - look.height) <= 0.5 else { still = 0; return .wait }
        still += 1
        // Zweimal am Ziel und ruhig: Es rückt nichts mehr nach.
        if abs(goal - look.top) <= 1.5 { return still >= 2 ? .done : .wait }
        let hasMoved = before.map { abs($0 - look.top) > 0.5 } ?? true
        if hasMoved {
            idle = 0
            correct(look, goal: goal, view: view)
            return command(look.top)
        }
        guard still >= 4 else { return .wait }
        idle += 1
        // Weiter geht es nicht, etwa am Ende des Textes.
        if idle > 3 { return .done }
        if idle == 2 { correct(look, goal: goal, view: view) }
        return command(look.top)
    }

    private mutating func correct(_ look: Look, goal: CGFloat, view: CGFloat) {
        if !isPinned, view - look.height < 200 {
            isPinned = true
            share = Self.share(goal, view, 1)
        } else {
            share += (goal - look.top) / max(200, view - (isPinned ? 1 : look.height))
        }
    }

    private mutating func command(_ top: CGFloat?) -> Step {
        before = top
        still = 0
        return .scroll(share, toTop: isPinned)
    }
}
