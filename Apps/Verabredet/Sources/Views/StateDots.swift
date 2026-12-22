import SwiftUI
import PhotoCore

/// Stand eines Plans in der Sprache der App: zwei Kreise. Links die Person, die einlädt, rechts der Platz daneben.
enum PlanState: Equatable {
    /// Platz frei: rechts leer.
    case free
    /// Beworben (oder eine Bewerbung wartet): rechts halb gefüllt.
    case applied
    /// Zugesagt: beide voll, sie berühren sich.
    case agreed
    /// Abgelehnt, zurückgezogen oder abgesagt: beide grau.
    case closed

    var a11yKey: String {
        switch self {
        case .free: return "state.free"
        case .applied: return "state.applied"
        case .agreed: return "state.agreed"
        case .closed: return "state.closed"
        }
    }

    /// Stand eines fremden Plans aus Sicht der eigenen Bewerbung und des Treffens.
    static func of(application: PlanApplication?, meeting: Meeting?) -> PlanState {
        if let meeting { return meeting.status == .agreed ? .agreed : .closed }
        switch application?.status {
        case .none: return .free
        case .pending: return .applied
        case .accepted: return .agreed
        case .declined, .withdrawn: return .closed
        }
    }
}

/// Zwei Kreise (Markenzeichen). Bei einer Zusage gleiten sie in einer halben Sekunde zusammen.
struct StateDots: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let state: PlanState
    var size: CGFloat = 22

    private var gap: CGFloat { state == .agreed ? 0 : size * 0.36 }
    private var color: Color { state == .closed ? Palette.sub.opacity(0.45) : Palette.accent }
    private var line: CGFloat { max(1.5, size * 0.08) }

    var body: some View {
        HStack(spacing: gap) {
            Circle().fill(color).frame(width: size, height: size)
            ZStack {
                Circle().strokeBorder(color, lineWidth: line)
                Circle().fill(color)
                    .mask(alignment: .leading) {
                        Rectangle().frame(width: fill * size)
                    }
            }
            .frame(width: size, height: size)
        }
        // Feste Gesamtbreite: Nur die Kreise bewegen sich, der Text daneben bleibt stehen.
        .frame(width: size * 2.36, alignment: .center)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.5), value: state)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T(state.a11yKey))
    }

    private var fill: CGFloat {
        switch state {
        case .free: return 0
        case .applied: return 0.5
        case .agreed, .closed: return 1
        }
    }
}

/// Eine leise Zeile, die die drei Stände einmal erklärt.
struct StateLegend: View {
    var body: some View {
        FlowLayout(spacing: 14) {
            entry(.free)
            entry(.applied)
            entry(.agreed)
        }
        .accessibilityHidden(true)
    }

    private func entry(_ state: PlanState) -> some View {
        HStack(spacing: 6) {
            StateDots(state: state, size: 10)
            Text(T(state.a11yKey)).font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.sub)
        }
    }
}
