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

/// Zwei Kreise in den Farben der zwei Figuren. Bei einer Zusage gleiten sie zusammen.
struct StateDots: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let state: PlanState
    var colors = DuoColors(host: Palette.you)
    var size: CGFloat = 12

    var body: some View {
        HStack(spacing: state == .agreed ? -size * 0.25 : size * 0.25) {
            Circle().fill(state == .closed ? Palette.faint : colors.host).frame(width: size, height: size)
            ZStack {
                Circle().strokeBorder(guest, lineWidth: max(1.5, size * 0.14))
                Circle().fill(guest)
                    .mask(alignment: .leading) {
                        Rectangle().frame(width: fill * size)
                    }
            }
            .frame(width: size, height: size)
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.5), value: state)
        .accessibilityHidden(true)
    }

    private var guest: Color { state == .closed ? Palette.faint : colors.guest }

    private var fill: CGFloat {
        switch state {
        case .free: return 0
        case .applied: return 0.5
        case .agreed, .closed: return 1
        }
    }
}

/// Stand mit Wort: Die Kreise stehen nie ohne Erklärung da.
struct StateLabel: View {
    let state: PlanState
    var colors = DuoColors(host: Palette.you)
    /// Eigener Wortlaut, z. B. „Bewerbungen: 2“ oder „vorbei“.
    var text: String?

    var body: some View {
        HStack(spacing: 7) {
            StateDots(state: state, colors: colors)
            Text(text ?? T(state.a11yKey)).font(Typo.text(14, .semibold, .footnote))
                .foregroundStyle(state == .closed ? Palette.sub : Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Datum links, Stand rechts; passt beides nicht nebeneinander, steht der Stand darunter.
struct DateStateLine: View {
    let date: String
    let state: PlanState
    let colors: DuoColors
    var text: String?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 12) {
                day.fixedSize()
                Spacer(minLength: 0)
                StateLabel(state: state, colors: colors, text: text).fixedSize()
            }
            VStack(alignment: .leading, spacing: 6) {
                day.fixedSize(horizontal: false, vertical: true)
                StateLabel(state: state, colors: colors, text: text)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var day: some View {
        Text(date).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
    }
}
