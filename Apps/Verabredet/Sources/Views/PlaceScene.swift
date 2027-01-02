import SwiftUI
import UIKit
import PhotoCore

/// Gezeichneter Ort. Jedes Ding gibt es zweimal, eins gefüllt, eins nur als Linie: dieselbe Regel wie bei den zwei Kreisen. Ist
/// zugesagt (`full`), sind beide gefüllt. Das Bild füllt seinen Rahmen; welcher Ausschnitt bleibt, bestimmt `PlaceCrop`.
struct PlaceScene: View {
    @Environment(\.colorScheme) private var scheme
    let motif: PlaceMotif
    let light: DayLight
    var crop: PlaceCrop = .wide
    var full = false

    var body: some View {
        GeometryReader { geo in
            let place = crop.placed(motif, in: geo.size)
            Image(motif.imageName(light.scene(inDark: scheme == .dark), full: full))
                .resizable()
                .frame(width: place.width, height: place.height)
                .offset(x: place.minX, y: place.minY)
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

/// Ortsbild über die ganze Bildschirmbreite, bis hinter Uhr und Batterie, mit den zwei Kreisen auf der Unterkante.
struct BleedPicture: View {
    let motif: PlaceMotif
    let light: DayLight
    let left: Seat
    let right: Seat
    let state: PlanState
    let crop: PlaceCrop
    let height: CGFloat
    let circle: CGFloat
    /// Beide Dinge gefüllt. Eigener Wert, damit das Bild bei der Zusage weich wechseln kann.
    var full = false
    var spoken = true
    /// Anteil der Kreise über der Bildunterkante.
    var over: CGFloat = 0.58

    var body: some View {
        ZStack(alignment: .topLeading) {
            ZStack {
                PlaceScene(motif: motif, light: light, crop: crop)
                PlaceScene(motif: motif, light: light, crop: crop, full: true).opacity(full ? 1 : 0)
            }
            .frame(height: height)
            DuoCircles(left: left, right: right, state: state, size: circle, spoken: spoken)
                .padding(.leading, Palette.margin)
                .padding(.top, height - circle * over)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }
}

/// Kopf der Plan-Seite und des Gesprächs: Ortsbild mit freier Fläche oben für die runden Knöpfe. Meldet, wann es unter ihnen
/// weggerollt ist. Die Bildlaufansicht darum trägt den Koordinatenraum `HeadPicture.space`.
struct HeadPicture: View {
    static let space = "headPicture"
    let motif: PlaceMotif
    let light: DayLight
    let left: Seat
    let right: Seat
    let state: PlanState
    @Binding var covered: Bool

    var body: some View {
        let height = min(300, Typo.screenWidth * 0.7)
        BleedPicture(motif: motif, light: light, left: left, right: right, state: state, crop: .head, height: height, circle: 96,
                     full: state == .agreed)
            .background {
                GeometryReader { geo in
                    let gone = geo.frame(in: .named(Self.space)).minY < 124 - height
                    Color.clear.onChange(of: gone, initial: true) { _, new in covered = new }
                }
            }
    }
}

/// Bühne der Woche (neue Fassung): das Ortsbild groß, die zwei Kreise an ihrem Platz im Bild. `head` ist die Unterkante der Überschrift,
/// die im Himmel darüber steht; dort ist das Bild ausgeblendet, damit nie ein Scheinwerfer oder Vogel hinter den Wörtern liegt.
struct StagePicture: View {
    @Environment(\.colorScheme) private var scheme
    let motif: PlaceMotif
    let light: DayLight
    let left: Seat
    let right: Seat
    let state: PlanState
    let size: CGSize
    let head: CGFloat

    var body: some View {
        let scene = light.scene(inDark: scheme == .dark)
        let place = PlaceStage.placed(motif, in: size, head: head)
        let seats = PlaceStage.seats(motif, placed: place)
        ZStack(alignment: .topLeading) {
            scene.sky
            Image(motif.imageName(scene, full: state == .agreed))
                .resizable()
                .frame(width: place.width, height: place.height)
                .offset(x: place.minX, y: place.minY)
            VStack(spacing: 0) {
                scene.sky.frame(height: max(0, head))
                LinearGradient(colors: [scene.sky, scene.sky.opacity(0)], startPoint: .top, endPoint: .bottom).frame(height: 14)
            }
            ringed(seats.circle) { front(seats.circle) }.position(seats.left)
            if state.hasSeat {
                ringed(seats.circle) { SeatCircle(seat: right, state: state, size: seats.circle, alone: true, isTagged: true) }.position(seats.right)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .clipped()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }

    /// „Jonas, Platz frei“
    private var label: String {
        if case .person(let person) = left { return person.firstName + ", " + T(state.a11yKey) }
        return T(state.a11yKey)
    }

    private func ringed<Content: View>(_ circle: CGFloat, @ViewBuilder _ content: () -> Content) -> some View {
        content()
            .frame(width: circle, height: circle)
            .background { Circle().fill(Palette.paper).padding(-4) }
    }

    @ViewBuilder
    private func front(_ circle: CGFloat) -> some View {
        switch left {
        case .person(let person): Portrait(person: person, size: circle)
        case .me: SeatCircle(seat: .me, state: .agreed, size: circle, alone: true, isTagged: true)
        case .nobody: SeatCircle(seat: .nobody, state: .free, size: circle, alone: true)
        }
    }
}

extension DayLight {
    /// Himmel der Zeichnungen: In allen zehn Orten ist er oben einfarbig und genau so.
    var sky: Color {
        switch self {
        case .day: return Color(red: 220 / 255, green: 232 / 255, blue: 246 / 255)
        case .dusk: return Color(red: 211 / 255, green: 205 / 255, blue: 244 / 255)
        case .night: return Color(red: 18 / 255, green: 53 / 255, blue: 58 / 255)
        }
    }
}

/// Das Bild steht scharf bis zum Rand: iOS 26 legt sonst einen Schleier unter die Uhr.
struct ClearPictureTop: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) { content.scrollEdgeEffectHidden(true, for: .top) } else { content }
    }
}

/// Ortsbild, darunter die zwei Kreise: Im Bild bleiben beide Dinge ganz zu sehen.
/// Mit `onPicture` (Woche, Treffen) sitzen die Kreise größer auf der Unterkante des Bilds, links neben den zwei Dingen, nicht davor.
/// Bei sehr großer Schrift nur die Kreise, groß.
struct DuoPicture: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let motif: PlaceMotif
    let light: DayLight
    let left: Seat
    let right: Seat
    let state: PlanState
    var height: CGFloat = 168
    var circle: CGFloat = 72
    var spoken = true
    var onPicture = false

    /// So groß, dass beide Kreise auf dem schmalsten Bild links neben Stuhl, Schlittschuh und Tisch enden.
    static let largeCircle: CGFloat = 84

    var body: some View {
        if typeSize.isAccessibilitySize {
            DuoCircles(left: left, right: right, state: state, size: 128, spoken: spoken)
                // Linke Kante wie Titel und Text.
                .padding(.top, 6)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else if onPicture {
            joined
        } else {
            picture
        }
    }

    /// Die Kreise liegen zur Hälfte im Bild. Tag und Uhrzeit stehen im Text, nicht lose daneben.
    private var joined: some View {
        let size = Self.largeCircle
        return ZStack(alignment: .topLeading) {
            scene
            DuoCircles(left: left, right: right, state: state, size: size, spoken: spoken)
                .padding(.leading, 6)
                .padding(.top, height - size / 2)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    private var picture: some View {
        VStack(alignment: .leading, spacing: 11) {
            scene
            HStack(alignment: .center, spacing: 12) {
                DuoCircles(left: left, right: right, state: state, size: circle, spoken: spoken).padding(.leading, 3)
                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var scene: some View {
        PlaceScene(motif: motif, light: light, full: state == .agreed)
            .frame(height: height)
            .clipShape(RoundedRectangle(cornerRadius: Palette.pictureRadius, style: .continuous))
    }
}

/// Wer in einer Zeile neben der vorderen Person steht: der Platz im Stand des Plans, eine zweite Person (zwei Anfragen an mich) oder
/// niemand.
enum RowSecond: Equatable {
    case seat(PlanState)
    case person(Person)
    case none
}

/// Die Kreise einer Zeile: vorn immer das Gesicht der anderen Person, dahinter klein der Platz.
struct RowFaces: View {
    let front: Seat
    let second: RowSecond
    var size: CGFloat = 44

    var body: some View {
        HStack(alignment: .bottom, spacing: -size * 0.2) {
            ringed { face }.zIndex(1)
            switch second {
            case .seat(.closed), .seat(.withdrawn), .none: EmptyView()
            case .seat(let state): ringed { SeatCircle(seat: .me, state: state, size: size * 0.64, wordy: false) }
            case .person(let person): ringed { Portrait(person: person, size: size) }
            }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var face: some View {
        switch front {
        case .person(let person): Portrait(person: person, size: size)
        case .me: SeatCircle(seat: .me, state: .agreed, size: size, wordy: false)
        case .nobody: SeatCircle(seat: .nobody, state: .free, size: size)
        }
    }

    private func ringed<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content().background { Circle().fill(Palette.paper).padding(-3) }
    }
}

/// Zeile eines Plans: links klein der Ort, rechts Zeit und Stand, Titel und wer dabei ist, das Gesicht gleich neben dem Namen. Bei sehr
/// großer Schrift stehen die Gesichter ohne Bild über dem Text.
struct DuoRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let motif: PlaceMotif
    let light: DayLight
    let front: Seat
    let second: RowSecond
    let when: String
    /// Steht in Jade hinter der Zeit („angefragt“).
    var status: String?
    let title: String
    let line: String
    /// Antwort der Person aus ihrem Steckbrief, als Gesprächsanlass.
    var answer: String? = nil

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 14)) : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
        layout {
            if big { RowFaces(front: front, second: second, size: 80).padding(.leading, 3) } else { picture }
            VStack(alignment: .leading, spacing: 1) {
                timeLine
                Txt(title, .body, weight: .semibold, inset: big ? 40 : 168)
                if big {
                    Txt(line, .note, Palette.sub)
                } else {
                    HStack(alignment: .center, spacing: 9) {
                        RowFaces(front: front, second: second, size: 32)
                        Txt(line, .note, Palette.sub, inset: 236)
                    }
                    .padding(.leading, 2)
                    .padding(.top, 5)
                }
                if let answer { Txt(answer, .note, inset: big ? 40 : 168).padding(.top, 4) }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, big ? 0 : 3)
        }
        .padding(.vertical, big ? 16 : 7)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var picture: some View {
        PlaceScene(motif: motif, light: light, crop: .small, full: second == .seat(.agreed))
            .frame(width: 112, height: 72)
            .clipShape(RoundedRectangle(cornerRadius: Palette.smallPictureRadius, style: .continuous))
    }

    @ViewBuilder
    private var timeLine: some View {
        if let status {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    Txt(when + " · ", .note, Palette.sub).fixedSize()
                    Txt(status, .note, Palette.accent, weight: .semibold).fixedSize()
                }
                VStack(alignment: .leading, spacing: 1) {
                    Txt(when, .note, Palette.sub)
                    Txt(status, .note, Palette.accent, weight: .semibold)
                }
            }
        } else {
            Txt(when, .note, Palette.sub)
        }
    }
}

extension DuoRow {
    /// Zeile zu einem Plan.
    init(plan: DatePlan, front: Seat, second: RowSecond, when: String, status: String? = nil, line: String, answer: String? = nil) {
        self.init(motif: .of(plan.what), light: .of(plan.start, calendar: plan.calendar), front: front, second: second, when: when, status: status,
                  title: PlanText.title(plan.what), line: line, answer: answer)
    }
}

/// Zeichen eines Plans, der mich betrifft (`PlanMark`): voller Punkt, Ring oder kleine Person.
struct MarkSign: View {
    let mark: PlanMark

    var body: some View {
        Group {
            switch mark {
            case .agreed: Circle().fill(Palette.accent).frame(width: 8, height: 8)
            case .applied: Circle().strokeBorder(Palette.accent, lineWidth: 1.8).frame(width: 9, height: 9)
            case .mine: Image(systemName: "person.fill").font(.system(size: 12, weight: .semibold)).foregroundStyle(Palette.accent)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Zeile eines Plans in der neuen Gestaltung: Ort, Zeit, Titel, mit wem. Nur die Zeit ist grau. Das Gesicht steht allein, ob noch frei ist,
/// zeigt kein halber Kreis, sondern das Wort mit seinem Zeichen. Der Satz der Person steht auf der Seite des Plans.
struct PlanLine: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let plan: DatePlan
    /// Wer dabei ist oder mitkommen möchte, höchstens zwei.
    let faces: [Person]
    let when: String
    let line: String
    let mark: PlanMark?
    let status: String?

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 14)) : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
        layout {
            if big { people(80) } else { picture }
            VStack(alignment: .leading, spacing: 1) {
                Txt(when, .note, Palette.sub, inset: big ? 40 : 168)
                Txt(PlanText.title(plan.what), .body, weight: .semibold, inset: big ? 40 : 168)
                HStack(alignment: .center, spacing: 8) {
                    if !big { people(28) }
                    if !line.isEmpty { Txt(line, .note, inset: big ? 40 : 204) }
                }
                .padding(.top, 5)
                if let status { standing(status).padding(.top, 4) }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, big ? 16 : 10)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var picture: some View {
        PlaceScene(motif: .of(plan.what), light: .of(plan.start, calendar: plan.calendar), crop: .small, full: mark == .agreed)
            .frame(width: 112, height: 72)
            .clipShape(RoundedRectangle(cornerRadius: Palette.smallPictureRadius, style: .continuous))
    }

    @ViewBuilder
    private func people(_ size: CGFloat) -> some View {
        if !faces.isEmpty {
            HStack(spacing: 4) {
                ForEach(faces) { Portrait(person: $0, size: size) }
            }
        }
    }

    private func standing(_ status: String) -> some View {
        HStack(alignment: .center, spacing: 6) {
            if let mark { MarkSign(mark: mark) }
            Txt(status, .note, Palette.accent, weight: .semibold, inset: big ? 60 : 186)
        }
    }
}

/// Rückfrage „Anfrage zurückziehen?“ (Anfragen und Plan-Seite).
struct WithdrawDialog: ViewModifier {
    @Environment(ActiveDatingService.self) private var dating
    @Binding var application: PlanApplication?

    func body(content: Content) -> some View {
        content.confirmationDialog(T("apply.withdraw.title"),
                                   isPresented: Binding(get: { application != nil }, set: { if !$0 { application = nil } }),
                                   titleVisibility: .visible) {
            Button(T("apply.withdraw"), role: .destructive) {
                if let application { dating.withdrawApplication(application.id) }
                application = nil
                Haptics.success()
            }
            Button(T("common.cancel"), role: .cancel) { application = nil }
        } message: {
            Text(T("apply.withdraw.message"))
        }
    }
}

extension View {
    func withdrawDialog(_ application: Binding<PlanApplication?>) -> some View {
        modifier(WithdrawDialog(application: application))
    }
}
