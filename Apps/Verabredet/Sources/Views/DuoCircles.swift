import SwiftUI
import UIKit
import PhotoCore

/// Stand eines Plans in der Sprache der App: zwei Kreise. Links, wer etwas vorhat, rechts der Platz daneben.
enum PlanState: Equatable {
    /// Platz frei: rechts gestrichelt.
    case free
    /// Angefragt (oder eine Anfrage wartet auf mich): rechts halb gefüllt.
    case applied
    /// Zugesagt: rechts voll, die Kreise rücken zusammen.
    case agreed
    /// Vergeben, zurückgezogen, abgesagt oder vorbei: rechts grau.
    case closed

    var a11yKey: String {
        switch self {
        case .free: return "state.free"
        case .applied: return "state.applied"
        case .agreed: return "state.agreed"
        case .closed: return "state.closed"
        }
    }

    /// Stand eines fremden Plans aus Sicht der eigenen Anfrage und des Treffens.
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

/// Wer in einem der zwei Kreise sitzt.
enum Seat: Equatable {
    case person(Person)
    case me
    /// Noch niemand: „?“
    case nobody
}

extension DatingService {
    /// Die zwei Plätze eines Plans. Beim eigenen Plan sitze ich links, rechts wartet der Platz auf die Person, der ich zusage.
    func seats(for plan: DatePlan) -> (left: Seat, right: Seat) {
        guard isMine(plan) else { return (person(plan.ownerID).map(Seat.person) ?? .nobody, .me) }
        return (.me, meeting(for: plan.id).flatMap { person($0.partnerID) }.map(Seat.person) ?? .nobody)
    }
}

/// Porträt einer Person, rund: die Zeichnung einer Beispiel-Person, sonst der Anfangsbuchstabe.
struct Portrait: View {
    let person: Person
    var size: CGFloat = 72

    var body: some View {
        Group {
            if let name = person.portrait, let image = UIImage(named: name) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Text(person.firstName.prefix(1).uppercased())
                    .font(Typo.inter(size * 0.4, .semibold))
                    .foregroundStyle(Palette.ink2)
                    .frame(width: size, height: size)
                    .background(Palette.card)
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .accessibilityHidden(true)
    }
}

/// Zwei Kreise: das Bild eines Plans, in jeder Größe gleich. Frei gestrichelt mit „Sie?“, angefragt bis zur Hälfte gefüllt mit „Sie“,
/// zugesagt voll und näher zusammen.
struct DuoCircles: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Fehlt der Dienst in der Umgebung (Begrüßung), steht statt des eigenen Fotos „Sie“.
    @Environment(ActiveDatingService.self) private var dating: ActiveDatingService?
    let left: Seat
    let right: Seat
    let state: PlanState
    var size: CGFloat = 88
    /// Solange der Platz frei ist: wie weit der eigene Satz schon ist (0 bis 1). Der Kreis füllt sich dabei bis zur Hälfte, bleibt aber
    /// gestrichelt, denn angefragt ist erst nach dem Senden.
    var draft: CGFloat = 0
    /// Wird vorgelesen, wenn der Stand nicht daneben als Text steht.
    var spoken = true

    static func overlap(_ state: PlanState) -> CGFloat { state == .agreed ? 0.20 : 0.14 }

    /// Breite beider Kreise zusammen.
    static func width(_ size: CGFloat, state: PlanState) -> CGFloat { size * (2 - overlap(state)) }

    var body: some View {
        HStack(spacing: -size * Self.overlap(state)) {
            ringed { filled(left) }.zIndex(state == .agreed ? 0 : 1)
            ringed { place }.zIndex(state == .agreed ? 1 : 0)
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.5), value: state)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: draft)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityHidden(!spoken)
    }

    /// „Lukas, Platz frei“
    private var label: String {
        var parts: [String] = []
        for seat in [left, right] {
            if case .person(let person) = seat { parts.append(person.firstName) }
        }
        return (parts + [T(state.a11yKey)]).joined(separator: ", ")
    }

    /// Ring in der Farbe des Grunds, damit sich die Kreise voneinander und vom Bild lösen.
    private func ringed<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        let ring = max(2, size * 0.045)
        return content()
            .frame(width: size, height: size)
            .background { Circle().fill(Palette.paper).padding(-ring) }
    }

    /// Ein besetzter Platz.
    @ViewBuilder
    private func filled(_ seat: Seat) -> some View {
        switch seat {
        case .person(let person):
            Portrait(person: person, size: size)
        case .me:
            if let photo = myPhoto {
                Image(uiImage: photo).resizable().scaledToFill().frame(width: size, height: size).clipShape(Circle())
            } else {
                ZStack {
                    Circle().fill(Palette.accent)
                    word(T("circle.you"), Palette.onAccent)
                }
            }
        case .nobody:
            ZStack {
                Circle().fill(Palette.paper)
                Circle().strokeBorder(Palette.accent, style: dashes)
                word("?", Palette.accent)
            }
        }
    }

    /// Der rechte Kreis: der Platz, um den es geht.
    @ViewBuilder
    private var place: some View {
        switch state {
        case .applied, .agreed:
            // Ein Zweig für beide Stände: Nur so ist es für SwiftUI derselbe Kreis, der sich bei der Zusage von unten füllt.
            pending(fill: state == .agreed ? 1 : 0.5)
        case .free:
            ZStack {
                Circle().fill(Palette.paper)
                if draft > 0 { level(0.5 * min(1, draft)) }
                Circle().strokeBorder(Palette.accent, style: dashes)
                word(right == .me ? T("circle.you.ask") : "?", Palette.accent)
            }
        case .closed:
            ZStack {
                Circle().fill(Palette.card)
                Circle().strokeBorder(Palette.hair, lineWidth: 2)
            }
        }
    }

    private func pending(fill: CGFloat) -> some View {
        ZStack {
            Circle().fill(Palette.paper)
            level(fill)
            Circle().strokeBorder(Palette.accent, lineWidth: 2)
            if fill < 1 {
                word(right == .me ? T("circle.you") : "?", Palette.accent)
            } else if right == .me, myPhoto == nil {
                word(T("circle.you"), Palette.onAccent)
            } else {
                filled(right)
            }
        }
    }

    /// Füllung von unten, wie in der Tagesleiste.
    private func level(_ fill: CGFloat) -> some View {
        Rectangle()
            .fill(Palette.accent.opacity(fill < 1 ? 0.26 : 1))
            .frame(height: size * fill)
            .frame(height: size, alignment: .bottom)
            .clipShape(Circle())
    }

    private var dashes: StrokeStyle { StrokeStyle(lineWidth: 2, lineCap: .round, dash: [5.6, 5.2]) }

    private var myPhoto: UIImage? { dating?.myPhoto.flatMap(PhotoStore.load) }

    private func word(_ text: String, _ color: Color) -> some View {
        Text(text).font(Typo.inter(size * 0.2, .semibold)).tracking(-0.2)
            .foregroundStyle(color)
            .lineLimit(1).minimumScaleFactor(0.5)
            .padding(.horizontal, size * 0.1)
            .frame(width: size, height: size)
    }
}

/// Der Stand klein in der Tagesleiste: dunkel die andere Person, in Jade mein Platz. Füllt sich wie die großen Kreise von unten.
struct StateDots: View {
    let state: PlanState
    var height: CGFloat = 13

    var body: some View {
        HStack(spacing: state == .agreed ? -height * 0.35 : height * 0.12) {
            Circle().fill(Palette.ink2).frame(width: height, height: height)
            ZStack {
                if state == .agreed || state == .closed {
                    Circle().fill(state == .closed ? Palette.sub.opacity(0.4) : Palette.accent)
                } else {
                    if state == .applied {
                        Circle().fill(Palette.accent)
                            .mask(alignment: .bottom) { Rectangle().frame(height: height / 2) }
                    }
                    Circle().strokeBorder(Palette.accent, lineWidth: 1.5)
                }
            }
            .frame(width: height, height: height)
        }
        .frame(width: height * 2.12, height: height)
        .accessibilityHidden(true)
    }
}

/// Zwei leere Kreise nebeneinander als Zeichen des Reiters „Treffen“.
struct DuoIcon: View {
    var weight: CGFloat = 1.7

    var body: some View {
        HStack(spacing: -5) {
            Circle().strokeBorder(lineWidth: weight).frame(width: 13, height: 13)
            Circle().strokeBorder(lineWidth: weight).frame(width: 13, height: 13)
        }
        .frame(width: 25, height: 25)
        .accessibilityHidden(true)
    }
}
