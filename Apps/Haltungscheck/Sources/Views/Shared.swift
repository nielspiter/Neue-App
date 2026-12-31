import SwiftUI
import PhotoCore

/// Eigenes Foto mit erkanntem Skelett und Winkel-Beschriftungen an den Gelenken.
/// `showsPhoto = false`: nur die Figur auf ruhigem Grund (gleiche Größe, damit nichts springt).
struct PoseOverlayImage: View {
    let image: UIImage
    let pose: BodyPose?
    let results: [AngleResult]
    var showsPhoto = true

    var body: some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFit()
            .opacity(showsPhoto ? 1 : 0)
            .background(Brand.calm)
            .overlay {
                GeometryReader { geo in
                    if let pose {
                        let size = geo.size
                        Skeleton(lines: pose.bones.map { [$0.0, $0.1] }, joints: pose.joints)
                        let marks: [(result: AngleResult, spot: CGPoint)] = results.compactMap { (result: AngleResult) -> (result: AngleResult, spot: CGPoint)? in
                            guard let anchor = pose.anchor(for: result.joint) else { return nil }
                            return (result: result, spot: CGPoint(x: CGFloat(anchor.x) * size.width + 44, y: CGFloat(anchor.y) * size.height - 18))
                        }
                        // Marken nahe beieinander liegender Gelenke (z. B. Hüfte und Knie) nicht übereinander (Foto `7d`).
                        let spots = AngleLabelLayout.spread(marks.map { $0.spot }, bounds: size)
                        ForEach(Array(marks.enumerated()), id: \.offset) { index, mark in
                            label(mark.result)
                                .position(spots[index])
                        }
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("result.photo.a11y"))
    }

    private func label(_ result: AngleResult) -> some View {
        Text(T("angle.short", AngleText.shown(result)))
            .font(Brand.fixed(14, medium: true))
            .foregroundStyle((result.status ?? .ok) == .ok ? Brand.ink : Brand.miss)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Brand.page.opacity(0.9), in: Capsule())
            .fixedSize()
    }
}

extension BodyPose {
    /// Gelenke, die als Punkt gezeichnet werden (der Kopf nicht).
    var joints: [PosePoint] { [shoulder, elbow, wrist, hip, knee, ankle].compactMap { $0 } }
}

/// Gelenklinien über einem Bild: dunkel mit hellem Saum, damit sie auf jedem Foto zu sehen sind.
struct Skeleton: View {
    /// Streckenzüge in Bildkoordinaten 0 bis 1.
    let lines: [[PosePoint]]
    let joints: [PosePoint]
    var weight: CGFloat = 3
    /// Das Glied, das vom Ziel abweicht: rot und etwas kräftiger, unter den Gelenkpunkten.
    var miss: [PosePoint] = []

    var body: some View {
        Canvas { context, size in
            func point(_ p: PosePoint) -> CGPoint { CGPoint(x: p.x * size.width, y: p.y * size.height) }
            var path = Path()
            for line in lines where line.count > 1 { path.addLines(line.map(point)) }
            context.stroke(path, with: .color(Brand.page.opacity(0.85)), style: StrokeStyle(lineWidth: weight + 4, lineCap: .round, lineJoin: .round))
            context.stroke(path, with: .color(Brand.ink), style: StrokeStyle(lineWidth: weight, lineCap: .round, lineJoin: .round))
            if miss.count > 1 {
                var off = Path()
                off.addLines(miss.map(point))
                context.stroke(off, with: .color(Brand.miss), style: StrokeStyle(lineWidth: weight + 2, lineCap: .round, lineJoin: .round))
            }
            for joint in joints {
                let c = point(joint)
                let dot = Path(ellipseIn: CGRect(x: c.x - 5, y: c.y - 5, width: 10, height: 10))
                context.fill(dot, with: .color(Brand.page))
                context.stroke(dot, with: .color(Brand.ink), lineWidth: 2.5)
            }
        }
        .accessibilityHidden(true)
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

/// Ein Technik-Fehler mit Grund, Merksatz und Übung zum Korrigieren.
struct FaultCard: View {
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

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                if index == 1 {
                    Text(T("result.first"))
                        .font(Brand.font(.footnote, weight: .medium))
                        .foregroundStyle(Brand.ink)
                }
                HStack(alignment: .top, spacing: 10) {
                    if let index {
                        Text("\(index)")
                            .font(Brand.number(.title3))
                            .foregroundStyle(Brand.muted)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(fault.title).font(Brand.heading(.headline))
                        if !fault.why.isEmpty {
                            Text(fault.why).font(Brand.font(.subheadline)).foregroundStyle(Brand.muted)
                        }
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 4) {
                        SeverityTag(severity: fault.severity)
                        Text(certaintyText)
                            .font(Brand.font(.caption))
                            .foregroundStyle(certainty == .check ? Brand.ink : Brand.muted)
                    }
                }
                if !fault.cue.isEmpty {
                    Text(fault.cue)
                        .font(Brand.heading(.headline))
                        .foregroundStyle(Brand.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !fault.drill.isEmpty {
                    Text(fault.drill)
                        .font(Brand.font(.subheadline))
                        .foregroundStyle(Brand.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let onDrill {
                    Button {
                        Haptics.success()
                        onDrill()
                    } label: {
                        Text(drilledToday ? T("faults.drilled") : T("faults.drill"))
                    }
                    .buttonStyle(SoftButtonStyle())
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
            .font(Brand.font(.footnote, weight: .medium))
            .foregroundStyle(severity == "high" ? Brand.ink : Brand.muted)
    }

    private var title: String {
        switch severity {
        case "high": return T("severity.high")
        case "medium": return T("severity.medium")
        default: return T("severity.low")
        }
    }
}

/// Zahl der Fehlerbilder einer Aufnahme (weniger ist besser). Bewusst keine Note für die Person.
struct FaultCountBadge: View {
    let count: Int
    var size: CGFloat = 54

    var body: some View {
        Text("\(count)")
            .font(size >= 44 ? Brand.number(.title) : Brand.number(.title2))
            // Null Fehlerbilder ist kein grünes „alles gut“: nur eine ruhige Null.
            .foregroundStyle(count == 0 ? Brand.muted : Brand.ink)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("faultcount.a11y", count))
    }
}

/// Deutlicher Hinweis bei Schmerzen: abbrechen und abklären lassen.
struct PainCard: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "hand.raised.fill")
                .font(Brand.font(.title2))
                .foregroundStyle(.red)
            VStack(alignment: .leading, spacing: 4) {
                Text(T("pain.title")).font(Brand.heading(.headline))
                Text(text).font(Brand.font(.subheadline))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: Brand.corner, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// Kurzer, immer sichtbarer Hinweis bei Schmerzen.
struct PainLine: View {

    var body: some View {
        Label(T("pain.line"), systemImage: "hand.raised.fill")
            .font(Brand.font(.footnote, weight: .medium))
            .foregroundStyle(.red)
    }
}

/// Kurze Anleitung, wie das Handy aufgestellt wird: seitlich, auf Hüfthöhe, ganzer Körper im Bild.
struct SetupGuide: View {
    let exercise: Exercise?
    /// Video statt Foto (Version 1.0 ohne KI-Foto-Prüfung, `Features`): Schritte fürs Filmen.
    var videoMode = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .bottom, spacing: 12) {
                // Das Handy steht seitlich auf Hüfthöhe: Umriss links, Abstand als Maßlinie, Haltung rechts.
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .strokeBorder(Brand.ink, lineWidth: 2)
                    .frame(width: 22, height: 42)
                    .padding(.bottom, 34)
                VStack(spacing: 6) {
                    Text(T("setup.distance")).font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
                    Rectangle().fill(Brand.oldArc).frame(height: 1.5)
                }
                .padding(.bottom, 54)
                BodyFigureView(figure: .standard(exercise ?? .squat), showsFloor: false)
                    .frame(width: 130, height: 150)
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            step(1, T("setup.1"))
            step(2, T("setup.2"))
            step(3, videoMode ? T("setup.3.video") : exercise?.checkpoint ?? T("setup.3"))
            step(4, videoMode ? T("setup.timer.video") : T("setup.timer"))
        }
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text("\(number)")
                .font(Brand.number(.title3))
                .foregroundStyle(Brand.muted)
                .frame(minWidth: 18, alignment: .leading)
            Text(text)
                .font(Brand.font(.body))
                .foregroundStyle(Brand.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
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

// MARK: Seiten auf kleinen iPhones

/// Stapelt Blöcke untereinander. Was im ersten Ausschnitt nicht mehr ganz Platz hat, beginnt erst darunter: Keine Zeile steht halb
/// abgeschnitten über einem festen Knopf. Passt alles, ist es ein gewöhnlicher Stapel.
struct WholeBlocks: Layout {
    /// Höhe des sichtbaren Ausschnitts.
    let viewport: CGFloat

    /// Obere Kanten der Blöcke und die ganze Höhe.
    static func tops(_ heights: [CGFloat], viewport: CGFloat) -> (tops: [CGFloat], total: CGFloat) {
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for height in heights {
            // Ein Block, der höher ist als der ganze Ausschnitt, ließe sich nirgends ganz zeigen.
            let isCut = y > 0 && y < viewport && y + height > viewport + 0.5
            if isCut && height <= viewport { y = viewport }
            tops.append(y)
            y += height
        }
        return (tops, y)
    }

    private func heights(_ subviews: Subviews, width: CGFloat?) -> [CGFloat] {
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let width: CGFloat = proposal.width ?? ideal
        return CGSize(width: width, height: Self.tops(heights(subviews, width: width), viewport: viewport).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let tops = Self.tops(heights(subviews, width: bounds.width), viewport: viewport).tops
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + tops[index]), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: nil))
        }
    }
}

/// Rollt nur, wenn nicht alles passt, und zeigt im ersten Ausschnitt nur ganze Blöcke.
struct WholeBlocksScroll<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                WholeBlocks(viewport: geo.size.height) { content }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicatorsFlash(onAppear: true)
        }
    }
}
