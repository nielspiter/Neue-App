import SwiftUI
import PhotoCore

/// Begrüßung und Fragen zeigt die App selbst; danach übernimmt der Ablauf des Kerns mit dem Anlegen des Tiers.
struct WelcomeGate<Content: View>: View {
    /// Gleicher Schlüssel wie im Kern: 0 = noch im Fragebogen, 1 = Tier anlegen.
    @AppStorage("core.stage") private var stage = 0
    @State private var passed = UserDefaults.standard.object(forKey: "shotQuestion") != nil
    @ViewBuilder let content: () -> Content

    var body: some View {
        Group {
            if stage == 0, !passed {
                WelcomeView { show(true) }
            } else if stage == 0 {
                PetQuestions(onBack: { show(false) }, onFinish: { withAnimation(.easeOut(duration: 0.2)) { stage = 1 } })
            } else {
                content()
            }
        }
        // „Begrüßung noch einmal ansehen“ und „Alle Daten löschen“ beginnen wieder hier.
        .onChange(of: stage) { _, new in if new == 0 { passed = false } }
    }

    private func show(_ questions: Bool) {
        withAnimation(.easeOut(duration: 0.2)) { passed = questions }
    }
}

/// Begrüßung: ein Hund, eine Stelle, und wie dringend sie ist. Zeigt, was die App tut, ohne es zu erklären.
struct WelcomeView: View {
    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var look = DemoPet.dogLook()
    @State private var spot = DemoPet.image("demo-pfote")

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    WelcomePicture(look: look, spot: spot, showsLabel: !isLarge)
                        .frame(minHeight: isLarge ? 300 : 320, maxHeight: isLarge ? 300 : .infinity)
                    VStack(alignment: .leading, spacing: 12) {
                        if isLarge {
                            VStack(alignment: .leading, spacing: 2) {
                                DotLine(level: .soon, text: Urgency.soon.title)
                                Text(T("welcome.example")).font(AppFont.small).foregroundStyle(Palette.muted)
                            }
                        }
                        Text(T("q.welcome.title")).font(AppFont.text(.largeTitle, .semibold)).foregroundStyle(Palette.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(T("q.welcome.sub").keepingVetWhole).font(AppFont.body).foregroundStyle(Palette.ink)
                        if isLarge { note }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                }
                .frame(minHeight: geo.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .paper()
        .bottomAction {
            Button(T("setup.next"), action: onContinue).buttonStyle(.primary)
                .accessibilityIdentifier("welcome.next")
            if !isLarge { note.multilineTextAlignment(.center).padding(.top, 6) }
        }
    }

    private var note: some View {
        Text(T("welcome.note")).font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Beispiel, wie ein Check aussieht: auf der Begrüßung und in der leeren Akte.
struct WelcomePicture: View {
    let look: PetLook?
    let spot: UIImage?
    let showsLabel: Bool

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            if let look {
                let stage = PhotoStage.whole(look.anchors, isCutout: look.isCutout,
                                             in: CGRect(x: 22, y: 26, width: size.width * 0.72, height: size.height - 40), alignment: .leading)
                let ring = stage.place(look.anchors.points["paw.left"] ?? PhotoPoint(x: 0.5, y: 0.8))
                let radius: CGFloat = min(80, size.height * 0.17)
                // Die Pfote ist unten, die Lupe steht darüber neben dem Hals; ihr Schild darüber, damit keine Linie durch die Schrift läuft.
                let label: CGFloat = showsLabel ? 80 : 0
                let center = CGPoint(x: size.width - radius - 17, y: radius + label + 14)
                ZStack(alignment: .topLeading) {
                    PetPhoto(look: look, stage: stage)
                    Tangents(small: ring, smallRadius: 17, large: center, largeRadius: radius)
                        .stroke(Urgency.soon.color, lineWidth: 2)
                    SpotRing(color: Urgency.soon.color, diameter: 32, width: 4).position(ring)
                    SpotPhoto(image: spot, color: Urgency.soon.color, diameter: radius * 2, width: 6).position(center)
                    if showsLabel {
                        VStack(spacing: 5) {
                            Text(Urgency.soon.title).font(AppFont.text(.subheadline, .semibold)).foregroundStyle(Palette.ink)
                                .lineLimit(3)
                                .minimumScaleFactor(0.8)
                            Text(T("welcome.example")).font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
                        }
                        .multilineTextAlignment(.center)
                        .frame(width: radius * 2 + 10, height: label, alignment: .bottom)
                        .offset(x: center.x - radius - 5, y: 2)
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(T("welcome.example")): \(Spots.areaName(.paw, .dog)), \(Urgency.soon.title)")
    }
}

/// Zwei Linien, die den kleinen Ring außen mit dem großen Kreis verbinden, wie bei einer Lupe.
struct Tangents: Shape {
    let small: CGPoint
    let smallRadius: CGFloat
    let large: CGPoint
    let largeRadius: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let dx = large.x - small.x, dy = large.y - small.y
        let length = hypot(dx, dy)
        guard length > largeRadius - smallRadius, length > 1 else { return path }
        let angle = atan2(dy, dx)
        // Winkel zwischen Mittellinie und Berührpunkt bei äußeren Tangenten.
        let lean = acos(max(-1, min(1, (smallRadius - largeRadius) / length)))
        for sign in [CGFloat(1), CGFloat(-1)] {
            let turn = angle + sign * lean
            path.move(to: CGPoint(x: small.x + smallRadius * cos(turn), y: small.y + smallRadius * sin(turn)))
            path.addLine(to: CGPoint(x: large.x + largeRadius * cos(turn), y: large.y + largeRadius * sin(turn)))
        }
        return path
    }
}
