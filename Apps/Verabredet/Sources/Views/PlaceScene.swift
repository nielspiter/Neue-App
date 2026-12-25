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
            Image(motif.imageName(light.shown(inDark: scheme == .dark), full: full))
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

    var body: some View {
        ZStack(alignment: .topLeading) {
            ZStack {
                PlaceScene(motif: motif, light: light, crop: crop)
                PlaceScene(motif: motif, light: light, crop: crop, full: true).opacity(full ? 1 : 0)
            }
            .frame(height: height)
            DuoCircles(left: left, right: right, state: state, size: circle, spoken: spoken)
                .padding(.leading, Palette.margin)
                // 58 % über, 42 % unter der Bildunterkante.
                .padding(.top, height - circle * 0.58)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }
}

/// Nachts ist der Himmel dunkel: Im hellen Aussehen wären Uhr und Batterie darauf nicht zu lesen. Dann beginnt das Bild erst darunter.
struct ReadableStatusBar: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    let light: DayLight

    func body(content: Content) -> some View {
        content.overlay(alignment: .top) {
            if light == .night, scheme == .light {
                Color.clear.frame(height: 1).background(Palette.paper, ignoresSafeAreaEdges: .top)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }
}

/// Ortsbild mit den zwei Kreisen auf der Unterkante, rechts daneben die Uhrzeit. Bei sehr großer Schrift nur die Kreise, groß.
struct DuoPicture: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let motif: PlaceMotif
    let light: DayLight
    let left: Seat
    let right: Seat
    let state: PlanState
    var height: CGFloat = 186
    var circle: CGFloat = 96
    var spoken = true
    /// „19:30“
    var time: String?

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 14) {
                DuoCircles(left: left, right: right, state: state, size: 128, spoken: spoken)
                if let time { Txt(time, .time) }
            }
            // Linke Kante wie Titel und Text.
            .padding(.top, 6)
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            picture
        }
    }

    private var picture: some View {
        ZStack(alignment: .topLeading) {
            PlaceScene(motif: motif, light: light, full: state == .agreed)
                .frame(height: height)
                .clipShape(RoundedRectangle(cornerRadius: Palette.pictureRadius, style: .continuous))
            DuoCircles(left: left, right: right, state: state, size: circle, spoken: spoken)
                .padding(.leading, 14)
                .padding(.top, height - circle * 0.58)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .overlay(alignment: .bottomTrailing) {
            if let time {
                Text(time).font(Typo.inter(40, .light).monospacedDigit()).tracking(-1.4)
                    .foregroundStyle(Palette.ink)
                    .fixedSize()
                    // Die Ziffern stehen auf Höhe der Unterkante der Kreise.
                    .frame(height: circle * 0.42 - 2, alignment: .top)
                    .offset(y: 4)
            }
        }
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
            case .seat(.closed), .none: EmptyView()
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

/// Zeile eines Plans: links klein der Ort mit dem Gesicht der anderen Person, rechts Zeit und Stand, Titel und wer dabei ist. Bei sehr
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

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 14)) : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
        layout {
            if big { RowFaces(front: front, second: second, size: 80).padding(.leading, 3) } else { picture }
            VStack(alignment: .leading, spacing: 1) {
                timeLine
                Txt(title, .body, weight: .semibold, inset: big ? 40 : 168)
                Txt(line, .note, Palette.sub, inset: big ? 40 : 168)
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
            // Das Gesicht ragt 5 unter das Bild.
            .padding(.bottom, 5)
            .overlay(alignment: .bottomLeading) { RowFaces(front: front, second: second).padding(.leading, 5) }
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
    init(plan: DatePlan, front: Seat, second: RowSecond, when: String, status: String? = nil, line: String) {
        self.init(motif: .of(plan.what), light: .of(plan.start), front: front, second: second, when: when, status: status,
                  title: PlanText.title(plan.what), line: line)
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
