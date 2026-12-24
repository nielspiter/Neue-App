import SwiftUI
import PhotoCore

extension AngleStatus {
    var color: Color {
        switch self {
        case .ok: return .gray
        case .watch: return .orange
        case .fix: return .red
        }
    }
}

/// Eigenes Foto mit erkanntem Skelett und Winkel-Beschriftungen an den Gelenken.
/// `showsPhoto = false`: nur die Figur auf ruhigem Grund (gleiche Größe, damit nichts springt).
struct PoseOverlayImage: View {
    @Environment(\.theme) private var theme
    let image: UIImage
    let pose: BodyPose?
    let results: [AngleResult]
    var showsPhoto = true
    /// Weg der Hüfte über das ganze Video (Bildkoordinaten 0–1), im Akzent gezeichnet; das Strichbild tritt dann zurück.
    var hipPath: [PosePoint] = []

    var body: some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFit()
            .opacity(showsPhoto ? 1 : 0)
            .background(Color(white: 0.12))
            .overlay {
                GeometryReader { geo in
                    if let pose {
                        let size = geo.size
                        Path { path in
                            for (a, b) in pose.bones {
                                path.move(to: CGPoint(x: a.x * size.width, y: a.y * size.height))
                                path.addLine(to: CGPoint(x: b.x * size.width, y: b.y * size.height))
                            }
                        }
                        .stroke(hipPath.count > 1 ? Color.white : theme.accent,
                                style: StrokeStyle(lineWidth: hipPath.count > 1 ? 2.5 : 4, lineCap: .round))
                        .shadow(color: .black.opacity(0.4), radius: 2)
                        if hipPath.count > 1 {
                            Path { path in
                                path.addLines(hipPath.map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) })
                            }
                            .stroke(theme.accent, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
                        }
                        let marks: [(result: AngleResult, spot: CGPoint)] = results.compactMap { (result: AngleResult) -> (result: AngleResult, spot: CGPoint)? in
                            guard let anchor = pose.anchor(for: result.joint) else { return nil }
                            return (result: result, spot: CGPoint(x: CGFloat(anchor.x) * size.width + 34, y: CGFloat(anchor.y) * size.height - 18))
                        }
                        // Marken nahe beieinander liegender Gelenke (z. B. Hüfte und Knie) nicht übereinander (Foto `7d`).
                        let spots = AngleLabelLayout.spread(marks.map { $0.spot }, bounds: size)
                        ForEach(Array(marks.enumerated()), id: \.offset) { index, mark in
                            label(mark.result)
                                .position(spots[index])
                        }
                        ForEach(Array([pose.shoulder, pose.elbow, pose.wrist, pose.hip, pose.knee, pose.ankle].compactMap { $0 }.enumerated()), id: \.offset) { _, point in
                            Circle()
                                .fill(.white)
                                .overlay(Circle().stroke(theme.accent, lineWidth: 3))
                                .frame(width: 12, height: 12)
                                .position(x: point.x * size.width, y: point.y * size.height)
                        }
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("result.photo.a11y"))
    }

    private func label(_ result: AngleResult) -> some View {
        HStack(spacing: 3) {
            if let status = result.status {
                Image(systemName: status.symbol).foregroundStyle(.white, status.color)
            }
            Text(result.rangeText)
        }
        .font(.caption.weight(.bold).monospacedDigit())
        // Beschriftungen im Bild wachsen nur begrenzt mit, sonst überdecken sie sich und die Figur.
        .dynamicTypeSize(...DynamicTypeSize.large)
        .foregroundStyle(.white)
        .padding(.horizontal, 7)
        .padding(.vertical, 4)
        .background(.black.opacity(0.62), in: Capsule())
    }
}

/// Verteilt Winkel-Marken im Bild so, dass sie sich nicht überdecken: Eine Marke, die einer schon gesetzten zu nahe
/// kommt, rutscht um eine Zeile nach unten (bzw. nach oben, wenn unten kein Platz ist). Reine Rechnung, testbar.
enum AngleLabelLayout {
    static func spread(_ points: [CGPoint], bounds: CGSize, labelWidth: CGFloat = 72, lineHeight: CGFloat = 26) -> [CGPoint] {
        var placed: [CGPoint] = []
        for point in points {
            var spot = point
            var step: CGFloat = lineHeight
            var tries = 0
            while tries < 8, placed.contains(where: { abs($0.x - spot.x) < labelWidth && abs($0.y - spot.y) < lineHeight }) {
                if spot.y + step > bounds.height - lineHeight / 2 { step = -lineHeight }
                spot.y += step
                tries += 1
            }
            placed.append(spot)
        }
        return placed
    }
}

/// Ein Winkel mit Zielbereich auf einer Skala von 0 bis 180 Grad.
struct AngleRow: View {
    @Environment(\.theme) private var theme
    let result: AngleResult

    private let maxValue: Double = 190

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(result.joint.title).font(Brand.font(.subheadline, weight: .semibold))
                    Text(result.measured ? T("angle.measured") : T("angle.estimated"))
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(result.measured ? Brand.accentText : .secondary)
                }
                Spacer()
                Text(T("angle.about", result.rangeText)).font(Brand.heading(.title3).monospacedDigit())
                if let status = result.status {
                    Image(systemName: status.symbol).foregroundStyle(status.color).font(.title3)
                }
            }
            if let check = result.check {
                GeometryReader { geo in
                    let width = geo.size.width
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.secondary.opacity(0.15))
                        Capsule()
                            .fill(Color.secondary.opacity(0.3))
                            .frame(width: max((position(check.target.upperBound) - position(check.target.lowerBound)) * width, 8))
                            .offset(x: position(check.target.lowerBound) * width)
                        Circle()
                            .fill(result.status?.color ?? theme.accent)
                            .overlay(Circle().stroke(.white, lineWidth: 2))
                            .frame(width: 16, height: 16)
                            .offset(x: position(result.degrees) * width - 8)
                    }
                }
                .frame(height: 16)
                Text(T("angle.target", Int(check.target.lowerBound), Int(min(check.target.upperBound, 180))))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if !result.comment.isEmpty {
                Text(result.comment).font(Brand.font(.footnote)).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func position(_ value: Double) -> Double {
        min(max(value / maxValue, 0), 1)
    }
}

/// Ein Technik-Fehler mit Grund, Merksatz und Übung zum Korrigieren.
struct FaultCard: View {
    @Environment(\.theme) private var theme
    let fault: TechniqueFault
    var index: Int?
    /// Aus dem Video geschätzt: nie „Sicher gesehen“ (Freigabe-Befund A12).
    var estimated = false
    var drilledToday = false
    var onDrill: (() -> Void)?

    private var certainty: VideoHonesty.Certainty {
        VideoHonesty.certainty(confidence: fault.confidence, fromVideo: estimated)
    }

    private var certaintyText: String {
        switch certainty {
        case .sure: return T("fault.conf.high")
        case .check: return T("fault.conf.check")
        case .estimate: return T("fault.conf.estimate")
        }
    }

    private var certaintySymbol: String {
        switch certainty {
        case .sure: return "eye.fill"
        case .check: return "arrow.clockwise"
        case .estimate: return "ruler"
        }
    }

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                if index == 1 {
                    Label(T("result.first"), systemImage: "1.circle.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Brand.accentText)
                }
                HStack(alignment: .top, spacing: 10) {
                    if let index {
                        Text("\(index)")
                            .font(.subheadline.weight(.heavy))
                            .foregroundStyle(theme.onAccent)
                            .frame(width: 28, height: 28)
                            .background(theme.accent, in: Circle())
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(fault.title).font(Brand.heading(.headline))
                        if !fault.why.isEmpty {
                            Text(fault.why).font(Brand.font(.subheadline)).foregroundStyle(.secondary)
                        }
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 4) {
                        SeverityTag(severity: fault.severity)
                        Label(certaintyText, systemImage: certaintySymbol)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(certainty == .check ? Color.orange : Color.secondary)
                    }
                }
                if !fault.cue.isEmpty {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "quote.opening").foregroundStyle(Brand.accentText)
                        Text(fault.cue).font(Brand.font(.subheadline, weight: .semibold))
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(theme.accent.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                if !fault.drill.isEmpty {
                    Label {
                        Text(fault.drill).font(Brand.font(.footnote))
                    } icon: {
                        Image(systemName: "figure.cooldown").foregroundStyle(theme.accentSecondary)
                    }
                }
                if let onDrill {
                    Button {
                        Haptics.success()
                        onDrill()
                    } label: {
                        Label(drilledToday ? T("faults.drilled") : T("faults.drill"),
                              systemImage: drilledToday ? "checkmark.circle.fill" : "plus.circle")
                    }
                    .buttonStyle(.secondary)
                    .disabled(drilledToday)
                }
            }
        }
    }

}

struct SeverityTag: View {
    let severity: String

    var body: some View {
        Text(title)
            .font(.caption2.weight(.bold))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.14), in: Capsule())
    }

    private var title: String {
        switch severity {
        case "high": return T("severity.high")
        case "medium": return T("severity.medium")
        default: return T("severity.low")
        }
    }

    private var color: Color {
        switch severity {
        case "high": return .red
        case "medium": return .orange
        default: return .blue
        }
    }
}

/// Zahl der Fehlerbilder einer Aufnahme (weniger ist besser). Bewusst keine Note für die Person.
struct FaultCountBadge: View {
    @Environment(\.theme) private var theme
    let count: Int
    var size: CGFloat = 54

    var body: some View {
        ZStack {
            // Null Fehlerbilder ist kein grünes „alles gut“: nur „nichts Auffälliges gesehen“ (neutral).
            Circle().fill((count == 0 ? Color.secondary : theme.accent).opacity(0.14))
            if count == 0 {
                Image(systemName: "eye").font(.system(size: size * 0.36, weight: .semibold)).foregroundStyle(.secondary)
            } else {
                Text("\(count)").font(.system(size: size * 0.4, weight: .bold, design: theme.fontDesign).monospacedDigit())
                    .foregroundStyle(Brand.accentText)
            }
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("faultcount.a11y", count))
    }
}

/// Deutlicher Hinweis bei Schmerzen: abbrechen und abklären lassen.
struct PainCard: View {
    @Environment(\.theme) private var theme
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "hand.raised.fill")
                .font(.title2)
                .foregroundStyle(.red)
            VStack(alignment: .leading, spacing: 4) {
                Text(T("pain.title")).font(Brand.heading(.headline))
                Text(text).font(Brand.font(.subheadline))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// Kurzer, immer sichtbarer Hinweis bei Schmerzen.
struct PainLine: View {
    @Environment(\.theme) private var theme

    var body: some View {
        Label(T("pain.line"), systemImage: "hand.raised.fill")
            .font(Brand.font(.footnote, weight: .semibold))
            .foregroundStyle(.red)
    }
}

/// Kurze Anleitung, wie das Handy aufgestellt wird: seitlich, auf Hüfthöhe, ganzer Körper im Bild.
struct SetupGuide: View {
    @Environment(\.theme) private var theme
    let exercise: Exercise?
    /// Video statt Foto (Version 1.0 ohne KI-Foto-Prüfung, `Features`): Schritte fürs Filmen.
    var videoMode = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 14) {
                Image(systemName: "iphone")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(Brand.accentText)
                Image(systemName: "arrow.right")
                    .foregroundStyle(.secondary)
                Text(T("setup.distance")).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                Image(systemName: "arrow.left")
                    .foregroundStyle(.secondary)
                PoseSketch(pose: DemoArt.pose(for: exercise ?? .squat))
                    .frame(width: 84, height: 112)
            }
            .frame(maxWidth: .infinity)
            step("1.circle.fill", T("setup.1"))
            step("2.circle.fill", T("setup.2"))
            if videoMode {
                step("3.circle.fill", T("setup.3.video"))
                step("timer", T("setup.timer.video"))
            } else {
                step("3.circle.fill", exercise?.checkpoint ?? T("setup.3"))
                step("timer", T("setup.timer"))
            }
        }
    }

    private func step(_ icon: String, _ text: String) -> some View {
        Label {
            Text(text).font(Brand.font(.subheadline))
        } icon: {
            Image(systemName: icon).foregroundStyle(Brand.accentText)
        }
    }
}

/// Kleine Linien-Skizze der Position, die fotografiert wird (Aufbau-Hilfe je Übung).
struct PoseSketch: View {
    @Environment(\.theme) private var theme
    let pose: BodyPose

    var body: some View {
        Canvas { context, size in
            func point(_ p: PosePoint) -> CGPoint { CGPoint(x: p.x * size.width, y: p.y * size.height) }
            var limbs = Path()
            for (a, b) in pose.bones where a != pose.head {
                limbs.move(to: point(a))
                limbs.addLine(to: point(b))
            }
            context.stroke(limbs, with: .color(theme.accentSecondary), style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
            if let head = pose.head {
                let c = point(head)
                context.fill(Path(ellipseIn: CGRect(x: c.x - 7, y: c.y - 7, width: 14, height: 14)), with: .color(theme.accentSecondary))
            }
            let floorY = (max(pose.ankle?.y ?? 0.86, pose.wrist?.y ?? 0) * size.height) + 4
            context.fill(Path(CGRect(x: 0, y: floorY, width: size.width, height: 2)), with: .color(.secondary.opacity(0.4)))
        }
        .accessibilityHidden(true)
    }
}

/// Bild über die ganze Breite, ohne Ecken und Rahmen.
struct PhotoBand<Content: View>: View {
    let image: UIImage
    var maxHeight: CGFloat = 440
    @ViewBuilder let content: () -> Content

    /// Hochkant bis 3:4 füllt die Breite (oben und unten etwas beschnitten), schmalere Bilder bleiben ganz zu sehen.
    private var fills: Bool { image.size.height > 0 && image.size.width / image.size.height >= 0.7 }

    var body: some View {
        Group {
            if fills {
                content()
                    .frame(maxWidth: .infinity)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxHeight: maxHeight)
            } else {
                content()
                    .frame(maxWidth: .infinity, maxHeight: maxHeight)
            }
        }
        .frame(maxWidth: .infinity)
        .background(Brand.surface2)
        .clipped()
    }
}

/// Nebeneinander bei normaler Schrift, untereinander bei sehr großer Schrift (nichts bricht mitten im Wort um).
struct AdaptiveStack<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var spacing: CGFloat = 10
    var vertical: VerticalAlignment = .center
    @ViewBuilder let content: () -> Content

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: spacing, content: content)
        } else {
            HStack(alignment: vertical, spacing: spacing, content: content)
        }
    }
}
