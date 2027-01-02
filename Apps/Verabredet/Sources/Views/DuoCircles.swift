import SwiftUI
import UIKit
import PhotoCore

/// Stand eines Plans in der Sprache der App: zwei Kreise. Vorn die andere Person, dahinter der Platz neben ihr. Der Platz sieht nur auf
/// drei Arten aus: gestrichelt, zum Teil gefüllt, voll.
enum PlanState: Equatable {
    /// Platz frei: rechts gestrichelt.
    case free
    /// Angefragt (oder eine Anfrage wartet auf mich): rechts ein Ring, zum Teil gefüllt.
    case applied
    /// Zugesagt: rechts voll, die Kreise rücken zusammen.
    case agreed
    /// Vergeben, zurückgezogen, abgesagt oder vorbei: Es gibt keinen zweiten Platz mehr, nur die andere Person steht da.
    case closed
    /// Eigene Anfrage zurückgezogen: gezeichnet wie `closed`, aber der Plan ist damit nicht vergeben.
    case withdrawn

    /// Gibt es neben der anderen Person noch einen Platz?
    var hasSeat: Bool { self != .closed && self != .withdrawn }

    var a11yKey: String {
        switch self {
        case .free: return "state.free"
        case .applied: return "state.applied"
        case .agreed: return "state.agreed"
        case .closed: return "state.closed"
        case .withdrawn: return "state.withdrawn"
        }
    }

    /// Stand eines fremden Plans aus Sicht der eigenen Anfrage und des Treffens.
    static func of(application: PlanApplication?, meeting: Meeting?) -> PlanState {
        if let meeting { return meeting.status == .agreed ? .agreed : .closed }
        switch application?.status {
        case .none: return .free
        case .pending: return .applied
        case .accepted: return .agreed
        case .declined: return .closed
        case .withdrawn: return .withdrawn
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
    /// Die zwei Plätze eines Plans. Vorn sitzt immer die andere Person, auch beim eigenen Plan, sobald ich zugesagt habe. Vorher sitze
    /// ich vorn und der Platz neben mir wartet.
    func seats(for plan: DatePlan) -> (left: Seat, right: Seat) {
        guard isMine(plan) else { return (person(plan.ownerID).map(Seat.person) ?? .nobody, .me) }
        guard let partner = meeting(for: plan.id).flatMap({ person($0.partnerID) }) else { return (.me, .nobody) }
        return (.person(partner), .me)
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

/// Der Platz neben der anderen Person, in jeder Größe gleich gezeichnet: frei gestrichelt, angefragt ein Ring mit etwas Füllung,
/// zugesagt voll. Das sind alle Arten, die es in der App gibt.
struct SeatCircle: View {
    /// Fehlt der Dienst in der Umgebung (Einstieg), steht statt des eigenen Fotos „Sie“.
    @Environment(ActiveDatingService.self) private var dating: ActiveDatingService?
    /// Für wen der Platz ist: ich oder, beim eigenen Plan, noch niemand.
    let seat: Seat
    let state: PlanState
    let size: CGFloat
    /// Unter 60 Punkt wäre das Wort zu klein zum Lesen.
    var wordy = true
    /// Der Kreis steht frei, nichts verdeckt ihn: Das Wort sitzt genau in der Mitte.
    var alone = false
    /// Neue Gestaltung: Am eigenen Foto steht klein „Sie“, sonst liest man dort eine dritte Person.
    var isTagged = false

    /// So hoch ist der Platz gefüllt, wenn angefragt ist: gut zu sehen, und das „Sie“ steht frei darüber.
    static let appliedFill: CGFloat = 0.35

    var body: some View {
        ZStack {
            Circle().fill(Palette.paper).scaleEffect(underPhoto)
            // Ein Zweig für alle Stände: Nur so ist es für SwiftUI derselbe Kreis, der sich bei der Zusage von unten füllt.
            Rectangle()
                .fill(Palette.accent.opacity(state == .applied ? 0.26 : 1))
                .frame(height: size * fill)
                .frame(height: size, alignment: .bottom)
                .clipShape(Circle())
                .scaleEffect(underPhoto)
            Circle().strokeBorder(Palette.accent, style: stroke).scaleEffect(underPhoto)
            content
        }
        .frame(width: size, height: size)
    }

    /// Unter einem Porträt etwas kleiner: Sonst schaut am Rand eine feine dunkle Linie hervor.
    private var underPhoto: CGFloat {
        guard state == .agreed else { return 1 }
        switch seat {
        case .person: return 0.96
        case .me: return dating?.myPhoto.flatMap(PhotoStore.load) == nil ? 1 : 0.96
        case .nobody: return 1
        }
    }

    private var fill: CGFloat {
        switch state {
        case .free, .closed, .withdrawn: return 0
        case .applied: return Self.appliedFill
        case .agreed: return 1
        }
    }

    private var line: CGFloat { size < 30 ? 1.6 : 2 }

    private var stroke: StrokeStyle {
        guard state == .free else { return StrokeStyle(lineWidth: line) }
        return StrokeStyle(lineWidth: line, lineCap: .round, dash: size < 30 ? [2.6, 3] : size < 60 ? [4, 4.3] : [5.6, 5.2])
    }

    @ViewBuilder
    private var content: some View {
        if state == .agreed {
            occupied
        } else if wordy, state == .applied {
            word(seat == .me ? T("circle.you") : "?", 0.2).offset(y: -size * 0.06)
        } else if wordy {
            // Der vordere Kreis verdeckt links ein Stück: Das Wort steht in der Mitte dessen, was frei ist.
            word(seat == .me ? T("circle.you.ask") : "?", seat == .me ? 0.165 : 0.24).offset(x: alone ? 0 : size * 0.05)
        }
    }

    @ViewBuilder
    private var occupied: some View {
        switch seat {
        case .person(let person):
            Portrait(person: person, size: size)
        case .me:
            if let photo = dating?.myPhoto.flatMap(PhotoStore.load) {
                Image(uiImage: photo).resizable().scaledToFill().frame(width: size, height: size).clipShape(Circle())
                    .overlay(alignment: .bottom) { if isTagged { tag.offset(y: 7) } }
            } else if wordy {
                word(T("circle.you"), 0.2, Palette.onAccent)
            } else {
                Image(systemName: "person.fill").font(.system(size: size * 0.46)).foregroundStyle(Palette.onAccent)
            }
        case .nobody:
            EmptyView()
        }
    }

    /// Namensschild auf der Unterkante des eigenen Fotos.
    private var tag: some View {
        Text(T("circle.you")).font(Typo.inter(13, .semibold)).foregroundStyle(Palette.ink)
            .lineLimit(1).fixedSize()
            .padding(.horizontal, 9).padding(.vertical, 2)
            .background(Palette.paper, in: Capsule())
    }

    private func word(_ text: String, _ share: CGFloat, _ color: Color = Palette.accent) -> some View {
        Text(text).font(Typo.inter(max(13, size * share), .semibold)).tracking(-0.2)
            .foregroundStyle(color)
            .lineLimit(1).minimumScaleFactor(0.5)
            .frame(width: size * 0.76, height: size)
    }
}

/// Zwei Kreise: das Bild eines Plans. Vorn immer die andere Person (beim eigenen Plan ohne Zusage ich), dahinter der Platz daneben.
struct DuoCircles: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let left: Seat
    let right: Seat
    let state: PlanState
    var size: CGFloat = 96
    /// Wird vorgelesen, wenn der Stand nicht daneben als Text steht.
    var spoken = true
    /// Das eigene Foto trägt „Sie“ (`SeatCircle.isTagged`).
    var isTagged = false

    static func overlap(_ state: PlanState) -> CGFloat { state == .agreed ? 0.20 : 0.14 }

    /// Breite beider Kreise zusammen. Ist der Plan vergeben, steht nur noch einer da.
    static func width(_ size: CGFloat, state: PlanState) -> CGFloat { state.hasSeat ? size * (2 - overlap(state)) : size }

    var body: some View {
        HStack(spacing: -size * Self.overlap(state)) {
            ringed { front }.zIndex(1)
            if state.hasSeat { ringed { SeatCircle(seat: right, state: state, size: size, isTagged: isTagged) } }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.5), value: state)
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
        content()
            .frame(width: size, height: size)
            .background { Circle().fill(Palette.paper).padding(-max(2, size * 0.045)) }
    }

    @ViewBuilder
    private var front: some View {
        switch left {
        case .person(let person): Portrait(person: person, size: size)
        case .me: SeatCircle(seat: .me, state: .agreed, size: size, isTagged: isTagged)
        case .nobody: SeatCircle(seat: .nobody, state: .free, size: size)
        }
    }
}

/// Der Platz klein in der Tagesleiste, gezeichnet wie neben der anderen Person. Ist zugesagt, steht dort ihr Gesicht (`DayBar`).
struct StateMark: View {
    let state: PlanState
    /// Drei nebeneinander passen auch auf dem schmalsten iPhone noch in einen Tag.
    var size: CGFloat = 14

    var body: some View {
        SeatCircle(seat: .nobody, state: state, size: size, wordy: false).accessibilityHidden(true)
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
