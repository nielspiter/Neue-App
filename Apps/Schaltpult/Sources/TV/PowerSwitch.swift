import Foundation

/// Ein/Aus als ein einziger Zustand je Fernseher. Alles hängt daran: ob ein Druck sendet, was auf der Taste steht und ob das
/// Pult grau ist. Drei Regeln gelten immer:
/// 1. Ist er aus, sendet kein Druck „Aus“; „Ein“ steht nur da, wo Zapuno ihn wirklich einschalten kann. 2. Solange ein Druck unterwegs ist, geht kein zweiter hinaus.
/// 3. Jeder Zustand endet von selbst: Keine Taste bleibt wirkungslos.
struct PowerSwitch: Equatable {
    enum Kind {
        /// LG, Philips: Zapuno kann nur ausschalten.
        case offOnly
        /// Samsung, Sony, Roku, Google TV: ein Befehl, der umschaltet. Ob er an ist, weiß Zapuno nicht.
        case toggles
        /// Beispiel-Fernseher: geht an und aus.
        case both
    }

    enum Phase: Equatable {
        /// An oder unbekannt.
        case ready
        /// Ein Druck wartet oder ist unterwegs.
        case sending(on: Bool)
        /// Umschalter: eben gesendet, er wird noch dunkel (oder hell).
        case settling(since: Date)
        /// Aus. `told`: Der Fernseher hat es selbst gesagt; sonst hat er nur den Befehl angenommen.
        case off(told: Bool)
    }

    enum Answer: Equatable {
        case send
        /// Er ist aus, und Einschalten geht nur am Fernseher: nichts senden.
        case explain
        /// Der vorige Druck ist noch unterwegs bzw. wirkt gerade.
        case busy, settling
    }

    enum Ending {
        case accepted, failed
        /// Nie hinausgegangen: Die Taste davor scheiterte, oder die App lag im Hintergrund.
        case dropped
        /// Mitten im Senden abgebrochen: Vielleicht kam es an.
        case unclear
        /// Vorher gefragt: Er war schon aus. Es wurde nichts gesendet.
        case alreadyOff
    }

    /// So lange nach dem Senden schaltete ein Umschalter ihn versehentlich wieder ein.
    static let pause: TimeInterval = 3

    let kind: Kind
    private(set) var phase: Phase = .ready
    /// Zählt die Wechsel: Eine Auskunft von vor dem letzten Wechsel gilt nicht mehr.
    private(set) var version = 0

    init(kind: Kind) { self.kind = kind }

    private mutating func go(_ new: Phase) {
        guard new != phase else { return }
        phase = new
        version += 1
    }

    mutating func press(at now: Date) -> Answer {
        switch phase {
        case .sending:
            return .busy
        case .settling(let since) where (0..<Self.pause).contains(now.timeIntervalSince(since)):
            return .settling
        case .off where kind != .both:
            // Zurück führt immer eine Auskunft oder ihr Ausbleiben (`heard`): alle 10 s, bei jeder anderen Taste, bei der Rückkehr.
            return .explain
        case .off:
            go(.sending(on: true))
        case .ready, .settling:
            go(.sending(on: false))
        }
        return .send
    }

    /// Der Druck ist zu Ende, wie auch immer.
    mutating func ended(_ how: Ending, at now: Date) {
        guard case .sending(let on) = phase else { return }
        switch (how, kind) {
        case (.accepted, .toggles), (.unclear, .toggles): go(.settling(since: now))
        case (.accepted, _): go(on ? .ready : .off(told: false))
        case (.alreadyOff, _): go(.off(told: true))
        default: go(on ? .off(told: true) : .ready)
        }
    }

    /// Auskunft des Fernsehers; nil: Er sagt es nicht oder antwortet nicht. `true` = eben noch aus, jetzt an.
    @discardableResult
    mutating func heard(isOn: Bool?, version asked: Int) -> Bool {
        guard kind != .toggles, asked == version else { return false }
        if case .sending = phase { return false }
        let wasOff = isOff
        go(isOn == false ? .off(told: true) : .ready)
        return wasOff && isOn == true
    }

    var isOff: Bool { if case .off = phase { true } else { false } }
    /// Aus oder auf dem Weg dorthin: Was er jetzt noch an Lautstärke meldet, gilt gleich nicht mehr.
    var isLeaving: Bool { kind != .toggles && (isOff || phase == .sending(on: false)) }
    /// Aus, oder das Einschalten ist noch unterwegs: Das Pult ist grau.
    var looksOff: Bool { isOff || phase == .sending(on: true) }

    /// Was an der Stelle der Ein/Aus-Taste steht.
    enum Face: Equatable {
        case off, on
        /// „Ein / Aus“: Der Befehl schaltet um, der Zustand ist nicht bekannt.
        case toggle
        /// Keine Taste, sondern „Am Fernseher einschalten“.
        case atTV
    }

    var face: Face {
        switch kind {
        case .toggles: .toggle
        case .both: looksOff ? .on : .off
        case .offOnly: isOff ? .atTV : .off
        }
    }
}

extension TVBrand {
    var powerKind: PowerSwitch.Kind {
        switch self {
        case .lg, .philips: .offOnly
        case .samsung, .sony, .roku, .androidTV: .toggles
        case .demo: .both
        }
    }
}
