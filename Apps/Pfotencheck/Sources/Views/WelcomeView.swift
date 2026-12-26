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

/// Begrüßung: ein Hund auf dem Sofa, eine Stelle, und wie dringend sie ist. Zeigt, was die App tut, ohne es zu erklären.
struct WelcomeView: View {
    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var look = DemoPet.sofaLook()
    @State private var spot = DemoPet.image("demo-pfote")

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    WelcomePicture(look: look, spot: spot)
                        .frame(minHeight: isLarge ? 300 : 320, maxHeight: isLarge ? 300 : .infinity)
                    VStack(alignment: .leading, spacing: 12) {
                        WelcomeCaption()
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

/// Beispiel, wie ein Check aussieht: auf der Begrüßung und in der leeren Akte. Das Wort dazu steht darunter (`WelcomeCaption`).
struct WelcomePicture: View {
    let look: PetLook?
    let spot: UIImage?

    /// Der Teil des Sofafotos, der immer zu sehen ist: Kopf und Vorderpfoten.
    private static let focus = PhotoBox(x: 0.17, y: 0.03, width: 0.52, height: 0.95)

    var body: some View {
        GeometryReader { geo in
            if let look { example(look, size: geo.size) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(T("welcome.example.paw")), \(Urgency.soon.title)")
    }

    private func example(_ look: PetLook, size: CGSize) -> some View {
        let clip = CGRect(x: 24, y: 8, width: max(size.width - 48, 1), height: max(size.height - 16, 1))
        let stage = PhotoStage.cover(clip, box: Self.focus, aspect: look.anchors.aspect)
        let ring: CGPoint = stage.place(look.anchors.points["paw.left"] ?? PhotoPoint(x: 0.33, y: 0.91))
        let radius: CGFloat = min(74, clip.height * 0.17)
        // Die Lupe liegt unten rechts auf Flanke und Decke: Gesicht und Pfoten bleiben frei.
        let center = CGPoint(x: clip.maxX - radius - 14, y: clip.maxY - radius - 14)
        let color: Color = Urgency.soon.color
        return ZStack(alignment: .topLeading) {
            PetPhoto(look: look, stage: stage)
            Tangents(small: ring, smallRadius: 17, large: center, largeRadius: radius).stroke(color, lineWidth: 2)
            SpotRing(color: color, diameter: 32, width: 4).position(ring)
            SpotPhoto(image: spot, color: color, diameter: radius * 2, width: 6).position(center)
        }
    }
}

/// Unter dem Beispielbild: wie dringend es ist, und dass es ein Beispiel ist. Der Ring sitzt oben auf der Pfote, das Foto zeigt sie von unten.
struct WelcomeCaption: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            DotLine(level: .soon, text: Urgency.soon.title)
            Text(T("welcome.example.paw")).font(AppFont.small).foregroundStyle(Palette.muted)
        }
        // Das Bild darüber sagt dasselbe schon an.
        .accessibilityHidden(true)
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
