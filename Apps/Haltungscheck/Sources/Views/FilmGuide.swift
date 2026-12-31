import SwiftUI
import PhotoCore

/// Lage der Aufnahme-Hilfe (neue Gestaltung): Mensch, Bildausschnitt, Hüfthöhe und Abstand, jeweils mit seiner Nummer. Reine Rechnung, testbar.
/// Die Maße gelten für eine 400 Punkt hohe Fläche und wachsen mit ihr.
struct FilmGuidePlan: Equatable {
    /// Oberkante des Bodens.
    let floor: CGFloat
    /// Wo das fertige Bild der Haltung liegt.
    let art: CGRect
    /// Der Bildausschnitt, in den der ganze Körper gehört.
    let frame: CGRect
    /// Höhe der Hüfte und Anfang und Ende ihrer Linie.
    let hip: CGFloat
    let hipFrom: CGFloat
    let hipTo: CGFloat
    /// Der Abstand zum iPhone als senkrechter Strich vor den Füßen.
    let wayTop: CGFloat
    let wayBottom: CGFloat
    let radius: CGFloat
    let scale: CGFloat
    /// Mitten der Nummern 1 bis 3.
    let marks: [CGPoint]

    static func make(_ figure: BodyFigure, size: CGSize) -> FilmGuidePlan {
        let s: CGFloat = max(size.height, 1) / 400
        let radius: CGFloat = max(13 * s, 11)
        let area = CGRect(x: 84, y: 57 * s, width: max(size.width - 168, 60), height: 261 * s)
        let art: CGRect = figure.artRect(figure.frame(in: area))
        let share: Double = figure.pose(in: area, of: size).hip?.y ?? 0.45
        let hip: CGFloat = CGFloat(share) * size.height
        let half: CGFloat = min(max(104 * s, art.width / 2 + 6), size.width / 2 - 40)
        let top: CGFloat = max(26 * s, art.minY - 22 * s)
        let bottom: CGFloat = 340 * s
        let frame = CGRect(x: size.width / 2 - half, y: top, width: 2 * half, height: bottom - top)
        let first: CGFloat = max(radius + 14, frame.minX - 60 * s)
        let last: CGFloat = min(size.width - 16, frame.maxX + 60 * s)
        // Die 3 steht in der Lücke der rechten Kante, frei von der Ecke darüber und der Hüftlinie darunter.
        let third: CGFloat = max(top + 24 * s + radius + 2, min(top + 70 * s, hip - 2 * radius - 4))
        let wayTop: CGFloat = 334 * s
        let wayBottom: CGFloat = 392 * s
        let marks: [CGPoint] = [CGPoint(x: first, y: hip), CGPoint(x: size.width / 2, y: (wayTop + wayBottom) / 2), CGPoint(x: frame.maxX, y: third)]
        return FilmGuidePlan(floor: 318 * s, art: art, frame: frame, hip: hip, hipFrom: first, hipTo: last, wayTop: wayTop, wayBottom: wayBottom,
                             radius: radius, scale: s, marks: marks)
    }

    /// Höhe des Bildes auf der Seite; der Rest gehört dem Text.
    static func height(page: CGFloat) -> CGFloat { min(max(page - 263, 200), 400) }
}

/// Nummer im Bild und davor in der Liste.
struct GuideNumber: View {
    let number: Int
    var side: CGFloat = 24

    var body: some View {
        Text("\(number)")
            .font(Brand.plateNumber(side * 0.58))
            .foregroundStyle(Brand.onInk)
            .frame(width: side, height: side)
            .background(Brand.ink, in: Circle())
    }
}

/// So steht das iPhone richtig: Hüfthöhe (1), Abstand (2) und der ganze Körper im Bild (3).
struct FilmGuide: View {
    let exercise: Exercise

    /// Die Kniebeuge im Stand; sonst die Haltung, die geprüft wird.
    static func figure(_ exercise: Exercise) -> BodyFigure {
        exercise == .squat ? .example(start: true) : .standard(exercise)
    }

    var body: some View {
        let figure = Self.figure(exercise)
        GeometryReader { geo in
            let plan = FilmGuidePlan.make(figure, size: geo.size)
            ZStack(alignment: .topLeading) {
                LinearGradient(colors: [Brand.roomTop, Brand.roomBottom], startPoint: .top, endPoint: .bottom)
                Rectangle().fill(Brand.roomFloor)
                    .frame(width: geo.size.width, height: max(geo.size.height - plan.floor, 0))
                    .offset(y: plan.floor)
                lines(plan, width: geo.size.width / 2)
                if let art = figure.art {
                    Image(art)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: plan.art.width, height: plan.art.height)
                        .offset(x: plan.art.minX, y: plan.art.minY)
                }
                corners(plan)
                ForEach(plan.marks.indices, id: \.self) { index in
                    GuideNumber(number: index + 1, side: 2 * plan.radius)
                        .offset(x: plan.marks[index].x - plan.radius, y: plan.marks[index].y - plan.radius)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .clipped()
        }
        // Alles, was das Bild zeigt, steht in Worten darunter.
        .accessibilityHidden(true)
    }

    /// Hüfthöhe (läuft hinter dem Körper durch) und Abstand.
    private func lines(_ plan: FilmGuidePlan, width middle: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            Path { path in
                path.move(to: CGPoint(x: plan.hipFrom, y: plan.hip))
                path.addLine(to: CGPoint(x: plan.hipTo, y: plan.hip))
            }
            .stroke(Brand.ink, style: StrokeStyle(lineWidth: 1.5, dash: [5, 5]))
            Path { path in
                path.move(to: CGPoint(x: middle, y: plan.wayTop))
                path.addLine(to: CGPoint(x: middle, y: plan.wayBottom))
                for y in [plan.wayTop, plan.wayBottom] {
                    path.move(to: CGPoint(x: middle - 7, y: y))
                    path.addLine(to: CGPoint(x: middle + 7, y: y))
                }
            }
            .stroke(Brand.ink, lineWidth: 1.5)
        }
    }

    /// Die vier Ecken des Bildausschnitts.
    private func corners(_ plan: FilmGuidePlan) -> some View {
        let arm: CGFloat = 24 * plan.scale
        let box: CGRect = plan.frame
        return Path { path in
            for x in [box.minX, box.maxX] {
                for y in [box.minY, box.maxY] {
                    let inX: CGFloat = x == box.minX ? arm : -arm
                    let inY: CGFloat = y == box.minY ? arm : -arm
                    path.move(to: CGPoint(x: x, y: y + inY))
                    path.addLine(to: CGPoint(x: x, y: y))
                    path.addLine(to: CGPoint(x: x + inX, y: y))
                }
            }
        }
        .stroke(Brand.ink, style: StrokeStyle(lineWidth: max(4 * plan.scale, 2.6), lineCap: .round, lineJoin: .round))
    }
}

/// Neue Gestaltung nach einem Video, das sich nicht beurteilen ließ: was nicht ging und wie es beim nächsten Mal klappt.
struct FilmGuidePage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let exercise: Exercise
    let title: String
    /// Warum es nicht ging, wenn der Titel das nicht schon sagt.
    let reason: String?
    /// Nur mit KI-Foto-Prüfung.
    let onPhoto: (() -> Void)?
    /// Ohne neue Aufnahme steht unten „Schließen“.
    let onRetake: (() -> Void)?
    let onClose: () -> Void

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        GeometryReader { geo in
            let isSmall: Bool = geo.size.height < 600
            let most: CGFloat = isLarge ? 220 : FilmGuidePlan.height(page: geo.size.height)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Bei sehr großer Schrift steht zuerst da, was los ist.
                    if isLarge { head(isSmall: isSmall).padding(.bottom, 18) }
                    FilmGuide(exercise: exercise)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: isLarge ? 220 : 200, maxHeight: most)
                    if !isLarge { head(isSmall: isSmall).padding(.top, 18) }
                    steps(isSmall: isSmall)
                        .padding(.horizontal, 20)
                        .padding(.top, isLarge ? 18 : isSmall ? 6 : 4)
                    if let onPhoto {
                        Button(T("video.photoInstead"), action: onPhoto)
                            .buttonStyle(SoftButtonStyle())
                            .padding(.horizontal, 20)
                            .padding(.top, 12)
                    }
                }
                .padding(.bottom, 12)
                .frame(minHeight: isLarge ? nil : geo.size.height, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Group {
                if let onRetake {
                    Button(T("video.retake"), action: onRetake)
                } else {
                    Button(T("common.close"), action: onClose)
                }
            }
            .buttonStyle(MainButtonStyle())
            .thumbPanel(hasLine: isLarge)
        }
    }

    private func head(isSmall: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(Brand.headingBig(isSmall ? 26 : 32))
                .kerning(-0.6)
                .foregroundStyle(Brand.ink)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                .accessibilityAddTraits(.isHeader)
            if let reason { note(reason) }
            if reason != nil || !isSmall { note(T("video.film.next")) }
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(Brand.font(.body))
            .foregroundStyle(Brand.muted)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func steps(isSmall: Bool) -> some View {
        let texts: [String] = [T("video.film.height"), T("video.film.distance"), T("video.film.body")]
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(texts.indices, id: \.self) { index in
                HStack(alignment: .top, spacing: 12) {
                    GuideNumber(number: index + 1)
                    Text(texts[index])
                        .font(Brand.font(.body))
                        .foregroundStyle(Brand.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, isSmall ? 4 : 9)
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
