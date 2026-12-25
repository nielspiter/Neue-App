import SwiftUI
import UIKit
import PhotoCore

/// Gezeichneter Ort. Jedes Ding gibt es zweimal, eins gefüllt, eins nur als Linie: dieselbe Regel wie bei den zwei Kreisen.
/// Das Bild füllt seinen Rahmen; welcher Ausschnitt bleibt, bestimmt der Ort (`PlaceMotif.focusY`).
struct PlaceScene: View {
    @Environment(\.colorScheme) private var scheme
    let motif: PlaceMotif
    let light: DayLight
    /// Waagrechter Ausschnitt (0 = links, 1 = rechts). Im kleinen Bild etwas weiter rechts, dort stehen die Dinge.
    var focusX: CGFloat = 0.5

    /// Maße der Zeichnung.
    static let size = CGSize(width: 1_200, height: 660)

    var body: some View {
        GeometryReader { geo in
            let scale = max(geo.size.width / Self.size.width, geo.size.height / Self.size.height)
            let width = Self.size.width * scale, height = Self.size.height * scale
            Image(motif.imageName(light.shown(inDark: scheme == .dark)))
                .resizable()
                .frame(width: width, height: height)
                .offset(x: (geo.size.width - width) * focusX, y: (geo.size.height - height) * motif.focusY)
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

/// Ortsbild ohne Kreise (Plus), über die volle Seitenbreite. `height(share:)` zeigt so viel der Zeichnung, dass nichts Wichtiges
/// (Fenster, Mond, Teller) angeschnitten ist.
struct MoodPicture: View {
    let motif: PlaceMotif
    let light: DayLight
    let height: CGFloat

    /// Höhe, bei der dieser Anteil der Zeichnung zu sehen ist.
    @MainActor static func height(share: CGFloat) -> CGFloat {
        (Typo.screenWidth - 2 * Palette.margin) * PlaceScene.size.height / PlaceScene.size.width * share
    }

    var body: some View {
        PlaceScene(motif: motif, light: light)
            .frame(height: height)
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: Palette.pictureRadius, style: .continuous))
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
    var height: CGFloat = 104
    var circle: CGFloat = 88
    var spoken = true
    /// „heute“ und „19:30“
    var when: (day: String, time: String)?
    /// Wie weit der eigene Satz schon ist (`DuoCircles.draft`).
    var draft: CGFloat = 0

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 14) {
                DuoCircles(left: left, right: right, state: state, size: 128, draft: draft, spoken: spoken)
                if let when {
                    VStack(alignment: .leading, spacing: 0) {
                        Txt(when.time, .time)
                        Txt(when.day, .note, Palette.sub)
                    }
                }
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
            PlaceScene(motif: motif, light: light)
                .frame(height: height)
                .clipShape(RoundedRectangle(cornerRadius: Palette.pictureRadius, style: .continuous))
            DuoCircles(left: left, right: right, state: state, size: circle, draft: draft, spoken: spoken)
                .padding(.leading, 14)
                // 58 % über, 42 % unter der Bildunterkante.
                .padding(.top, height - circle * 0.58)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .overlay(alignment: .bottomTrailing) {
            if let when {
                HStack(alignment: .firstTextBaseline, spacing: 7) {
                    Txt(when.day, .note, Palette.sub).lineLimit(1)
                    Text(when.time).font(Typo.inter(32, .light).monospacedDigit()).tracking(-1.1)
                        .foregroundStyle(Palette.ink)
                        .fixedSize()
                }
                .frame(height: circle * 0.42, alignment: .bottom)
                .padding(.leading, 14 + DuoCircles.width(circle, state: state) + 8)
            }
        }
    }
}

extension DuoPicture {
    /// Das Bild eines Plans.
    init(plan: DatePlan, seats: (left: Seat, right: Seat), state: PlanState, height: CGFloat = 104, circle: CGFloat = 88,
         spoken: Bool = true, when: (day: String, time: String)? = nil, draft: CGFloat = 0) {
        self.init(motif: .of(plan.what), light: .of(plan.start), left: seats.left, right: seats.right, state: state,
                  height: height, circle: circle, spoken: spoken, when: when, draft: draft)
    }
}

/// Zeile eines Plans mit den kleinen Kreisen: Zeit und Stand, Titel, eine graue Zeile. Die Kreise stehen in einer festen Spalte,
/// damit alle Texte an derselben Kante beginnen.
struct DuoRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let left: Seat
    let right: Seat
    let state: PlanState
    let when: String
    /// Steht in Jade hinter der Zeit („angefragt“).
    var status: String?
    let title: String
    let line: String

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 14))
        layout {
            DuoCircles(left: left, right: right, state: state, size: typeSize.isAccessibilitySize ? 88 : 64, spoken: false)
                .frame(width: typeSize.isAccessibilitySize ? nil : 121, alignment: .leading)
            VStack(alignment: .leading, spacing: 1) {
                timeLine
                Txt(title, .body, weight: .semibold, inset: typeSize.isAccessibilitySize ? 40 : 175)
                Txt(line, .note, Palette.sub, inset: typeSize.isAccessibilitySize ? 40 : 175)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 11)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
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

/// Begrüßung: ein Treffen in zwei Kreisen, darunter in drei Zeilen, wie es dazu kommt.
struct WelcomeHero: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            DuoPicture(motif: .cafe, light: .day, left: SampleContent.people.first.map(Seat.person) ?? .nobody, right: .me, state: .free,
                       height: 150, circle: 88, spoken: false)
                .accessibilityHidden(true)
                .padding(.bottom, 12)
            ForEach(1...3, id: \.self) { n in
                VStack(alignment: .leading, spacing: 2) {
                    Txt(T("q.welcome.l\(n)"), .body, weight: .semibold)
                    Txt(T("q.welcome.l\(n).d"), .note, Palette.sub)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 11)
                .accessibilityElement(children: .combine)
                Hair()
            }
            FootLine(text: T("q.welcome.foot")).padding(.top, 12)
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
