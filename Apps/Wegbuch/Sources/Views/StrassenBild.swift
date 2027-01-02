import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung des Eingangs (`LookVariant.bold`): die letzten Fahrten als Straße mit Auto, Kilometern und Tachoständen.
// Anordnung und Regeln: `Strasse.swift`.

/// Farben der Straße: Belag, Kante und Schrift.
struct StrassenFarbe {
    let top: Color
    let side: Color
    let ink: Color

    /// Alle offenen Fahrten sind gelb, die gewählte am kräftigsten. Auch im Dunkeln leuchten sie: Braun sah erledigt aus.
    init(_ kind: RoadKind, isSelected: Bool) {
        switch kind {
        case .open where !isSelected:
            top = WegHex(0xFFDE85, 0xD9A21B).color
            side = WegHex(0xDDB240, 0x94690A).color
            ink = kind.ink
        case .open:
            top = kind.fill
            side = WegHex(0xD99A00, 0xB98200).color
            ink = kind.ink
        case .booked(.business):
            top = kind.fill
            side = WegHex(0x1639A0, 0x3256C4).color
            ink = kind.ink
        case .booked(.commute):
            top = kind.fill
            side = WegHex(0x5F82D6, 0x6C87D0).color
            ink = kind.ink
        case .booked(.privat):
            top = kind.fill
            side = WegHex(0x858D9C, 0x555D6C).color
            ink = kind.ink
        case .running:
            top = kind.fill
            side = WegHex(0x9DB5F0, 0x3256C4).color
            ink = kind.ink
        case .hole, .ahead:
            top = kind.fill
            side = WegHex(0xC9CEDA, 0x171A23).color
            ink = kind.ink
        }
    }
}

/// Ein Stück Straße mit höchstens sieben Abschnitten. Antippen eines Abschnitts meldet seine Fahrt oder Lücke; für VoiceOver ist jeder ein
/// eigener Knopf mit Strecke, Kilometern und Bedeutung.
struct StrassenBild: View {
    let steps: [RoadStep]
    /// Stelle in `steps`, um die es geht; sie bekommt den übrigen Platz.
    let anchor: Int
    /// Gewählte Fahrt oder Lücke: kräftig, mit Schildern an beiden Enden.
    var selected: Int?
    /// Das Buch beginnt mit dem ersten Stück.
    var startsBook = false
    /// Nach dem letzten Stück ist die Straße frei; dort steht das Auto.
    var hasCar = true
    /// Fahrtart, in deren Farbe die gewählte Fahrt schon liegt.
    var target: Purpose?
    /// Der gewählten Fahrt fehlt noch etwas (Fragezeichen).
    var asks = false
    /// Orte an beiden Enden der gewählten Stelle.
    var start: StrassenOrt?
    var end: StrassenOrt?
    /// Es wird gerade gefahren: der Startort. Das Auto steht dann auf dem Stück, das hier beginnt.
    var running: StrassenOrt?
    /// Hinweis für VoiceOver bei offenen Fahrten, die nicht gewählt sind.
    var hint: String = ""
    /// Die Lücke erklärt sich beim Antippen: Ihre Beschriftung trägt einen Pfeil, VoiceOver liest diesen Hinweis.
    var holeHint: String = ""
    /// Offene Fahrten: mehr Platz für die gefragte.
    var isRoomy = false
    var height: CGFloat = StrassenBild.height
    let tap: (RoadStep) -> Void

    static var height: CGFloat { Strasse.height(screen: UIScreen.main.bounds.height) }

    /// Verschiebung, weil vor der ersten Fahrt des Buchs nichts ist.
    private var lead: Int { startsBook ? 1 : 0 }

    private var parts: [StrassenTeil] {
        var result: [StrassenTeil] = startsBook ? [StrassenTeil(kind: nil)] : []
        for (index, step) in steps.enumerated() {
            let isSelected: Bool = index == selected
            let kind: RoadKind = isSelected ? target.map { RoadKind.booked($0) } ?? step.kind : step.kind
            result.append(StrassenTeil(kind: kind, km: step.km, label: label(step, isSelected: isSelected),
                                       isAnchor: index == anchor, isSelected: isSelected, least: isRoomy ? least(index) : 0))
        }
        if running != nil {
            result.append(StrassenTeil(kind: .running, isSelected: true))
        } else if hasCar {
            result.append(StrassenTeil(kind: .ahead))
        }
        return result
    }

    /// Die gefragte Fahrt bekommt mehr Platz, und „13 km fehlen“ passt auch in längeren Sprachen.
    private func least(_ index: Int) -> Double {
        if index == anchor { return 30 }
        return steps[index].kind == .hole ? 24 : 0
    }

    /// Liegen offene und eingetragene Fahrten nebeneinander, tragen die eingetragenen einen Haken.
    private var isMixed: Bool { steps.contains { $0.kind == .open } }

    private func label(_ step: RoadStep, isSelected: Bool) -> String {
        switch step {
        case .gap(let gap):
            // Kann es ein Messfehler sein, fehlt vielleicht gar nichts.
            let words: String = gap.mayBeMeasuring ? TripText.km(gap.km) : T("gap.missing", gap.km.kmShort)
            return holeHint.isEmpty ? words : words + " ›"
        case .trip(let trip):
            guard trip.distance > 0 else { return "" }
            return Self.label(TripText.km(trip), isOpen: isSelected ? asks : step.kind == .open, isMixed: isMixed)
        }
    }

    /// Farbe allein erklärt sich nicht: Ein Fragezeichen heißt offen, ein Haken eingetragen.
    nonisolated static func label(_ km: String, isOpen: Bool, isMixed: Bool) -> String {
        if isOpen { return km + " ?" }
        return isMixed ? "✓ " + km : km
    }

    private func plan(_ parts: [StrassenTeil], size: CGSize) -> StrassenPlan {
        // Das Ende einer laufenden Fahrt ist noch offen.
        let goal: StrassenOrt? = running == nil ? end : StrassenOrt(name: "")
        return StrassenPlan(parts, from: running ?? start, to: goal, size: size, hasCar: hasCar, measure: Self.width)
    }

    var body: some View {
        GeometryReader { geo in
            let parts: [StrassenTeil] = self.parts
            let plan: StrassenPlan = self.plan(parts, size: geo.size)
            ZStack(alignment: .topLeading) {
                Canvas { context, _ in
                    var soft = context
                    if parts.allSatisfy({ $0.kind == .ahead }) {
                        soft.clipToLayer { mask in
                            mask.fill(Path(CGRect(origin: .zero, size: geo.size)), with: Self.fading)
                        }
                    }
                    drawRoad(soft, parts, plan)
                    drawCar(context, plan)
                    drawTexts(context, parts, plan)
                    for sign in plan.signs { drawSign(context, sign) }
                }
                .accessibilityHidden(true)
                ForEach(steps.indices, id: \.self) { index in
                    touch(index, plan: plan, size: geo.size)
                }
            }
        }
        .frame(height: height)
        .clipped()
        .accessibilityElement(children: .contain)
    }

    // MARK: Zeichnen

    private func path(_ points: [CGPoint], down: CGFloat = 0) -> Path {
        var path = Path()
        path.addLines(points.map { CGPoint(x: $0.x, y: $0.y + down) })
        path.closeSubpath()
        return path
    }

    /// Vor der ersten Fahrt: Das freie Ende links läuft weich aus, dort geht es weiter.
    private static var fading: GraphicsContext.Shading {
        .linearGradient(Gradient(colors: [Color.black.opacity(0), Color.black]), startPoint: CGPoint(x: Strasse.freshFade.lowerBound, y: 0),
                        endPoint: CGPoint(x: Strasse.freshFade.upperBound, y: 0))
    }

    private func drawRoad(_ context: GraphicsContext, _ parts: [StrassenTeil], _ plan: StrassenPlan) {
        let road: Strasse = plan.road
        var shade = context
        shade.opacity = 0.16
        shade.addFilter(.blur(radius: 6))
        for (index, part) in parts.enumerated() {
            guard let kind = part.kind, kind != .hole else { continue }
            let range = plan.ranges[index]
            let points: [CGPoint] = road.outline(from: range.lowerBound + 3, to: range.upperBound - 3, half: road.half)
            shade.fill(path(points, down: 11), with: .color(Color(hex: 0x14204A)))
        }
        // Alle Kanten zuerst, damit keine auf dem Belag des Nachbarn liegt.
        for (index, part) in parts.enumerated() {
            guard let kind = part.kind, kind != .hole else { continue }
            let range = plan.ranges[index]
            let color: Color = StrassenFarbe(kind, isSelected: part.isSelected).side
            let points: [CGPoint] = road.outline(from: range.lowerBound + 2, to: range.upperBound - 2, half: road.half)
            for down in stride(from: Strasse.depth, through: 1, by: -1) {
                context.fill(path(points, down: down), with: .color(color))
            }
        }
        for (index, part) in parts.enumerated() {
            guard let kind = part.kind else { continue }
            let range = plan.ranges[index]
            if kind == .hole {
                // Leise: schmaler als die Straße, blasse Fläche, dünner Rand.
                let points: [CGPoint] = road.outline(from: range.lowerBound + 4, to: range.upperBound - 4, half: road.half - 6)
                let edge: Path = path(points, down: 4)
                context.fill(edge, with: .color(W.soft))
                context.stroke(edge, with: .color(W.hole), style: StrokeStyle(lineWidth: 1.2, dash: [5, 4]))
                continue
            }
            let colors = StrassenFarbe(kind, isSelected: part.isSelected)
            let outer: [CGPoint] = road.outline(from: range.lowerBound + 2, to: range.upperBound - 2, half: road.half)
            let inner: [CGPoint] = road.outline(from: range.lowerBound + 2, to: range.upperBound - 2, half: road.half - 4)
            context.fill(path(outer), with: .color(colors.top))
            context.stroke(path(inner), with: .color(Color.white.opacity(kind == .ahead ? 0.35 : 0.7)), lineWidth: 1.2)
        }
    }

    private func drawCar(_ context: GraphicsContext, _ plan: StrassenPlan) {
        guard let at = plan.carAt else { return }
        let spot: CGPoint = plan.road.point(at)
        let scale: CGFloat = plan.road.carSize / 128
        var shade = context
        shade.opacity = 0.34
        shade.addFilter(.blur(radius: 4))
        shade.translateBy(x: spot.x + 2, y: spot.y + 3)
        shade.rotate(by: .degrees(20))
        let oval = CGRect(x: -36 * scale, y: -13 * scale, width: 72 * scale, height: 26 * scale)
        shade.fill(Path(ellipseIn: oval), with: .color(Color(hex: 0x0B1530)))
        context.draw(Image("Strassenauto"), in: plan.road.carFrame(at: at))
    }

    private func drawTexts(_ context: GraphicsContext, _ parts: [StrassenTeil], _ plan: StrassenPlan) {
        for (index, part) in parts.enumerated() {
            guard let kind = part.kind, let place = plan.texts[index] else { continue }
            let isStrong: Bool = !part.isSelected && kind != .hole
            let ink: Color = kind == .hole && !part.isSelected ? W.mute : StrassenFarbe(kind, isSelected: part.isSelected).ink
            var layer = context
            layer.translateBy(x: place.center.x, y: place.center.y + (kind == .hole ? 4 : 0))
            layer.rotate(by: .radians(Double(place.angle)))
            let words = Text(part.label)
                .font(.custom(Self.fontName(isStrong: isStrong), fixedSize: place.size))
                .foregroundStyle(ink)
            layer.draw(words, at: .zero, anchor: .center)
        }
    }

    private func drawSign(_ context: GraphicsContext, _ sign: StrassenSchild) {
        var post = Path()
        post.move(to: sign.point)
        post.addLine(to: sign.foot)
        context.stroke(post, with: .color(W.fg), lineWidth: 2)
        let dot = CGRect(x: sign.point.x - 5.5, y: sign.point.y - 5.5, width: 11, height: 11)
        context.fill(Path(ellipseIn: dot), with: .color(W.bg))
        context.fill(Path(ellipseIn: dot.insetBy(dx: 2, dy: 2)), with: .color(W.fg))
        var lifted = context
        lifted.addFilter(.shadow(color: Color(hex: 0x14204A).opacity(0.16), radius: 5, x: 0, y: 3))
        let plate = Path(roundedRect: sign.box, cornerRadius: 10, style: .continuous)
        lifted.fill(plate, with: .color(WegHex(0xFFFFFF, 0x272B36).color))
        let name = Text(sign.place.name)
            .font(.custom(Self.fontName(isStrong: true), fixedSize: 14))
            .foregroundStyle(W.fg)
        context.draw(name, at: CGPoint(x: sign.box.midX, y: sign.box.midY), anchor: .center)
    }

    nonisolated private static func fontName(isStrong: Bool) -> String { isStrong ? "SofiaSans-SemiBold" : "SofiaSans-Regular" }

    nonisolated static func width(_ text: String, _ size: CGFloat, _ isStrong: Bool) -> CGFloat {
        let font: UIFont = UIFont(name: fontName(isStrong: isStrong), size: size) ?? .systemFont(ofSize: size, weight: isStrong ? .semibold : .regular)
        let box: CGSize = (text as NSString).size(withAttributes: [.font: font])
        return box.width
    }

    // MARK: Antippen und Vorlesen

    /// Unsichtbarer Knopf genau über dem sichtbaren Teil eines Abschnitts.
    @ViewBuilder
    private func touch(_ index: Int, plan: StrassenPlan, size: CGSize) -> some View {
        let range = plan.ranges[index + lead]
        let road: Strasse = plan.road
        let points: [CGPoint] = road.outline(from: range.lowerBound, to: range.upperBound, half: road.half + 2)
        let below: [CGPoint] = points.map { CGPoint(x: $0.x, y: $0.y + Strasse.depth) }
        let frame: CGRect = StrassenPlan.hull(points + below).intersection(CGRect(origin: .zero, size: size))
        if !frame.isNull && frame.width >= 24 {
            let step: RoadStep = steps[index]
            let isSelected: Bool = index == selected
            let area: Path = touchArea(points, in: frame)
            Button { tap(step) } label: {
                Color.clear.contentShape(area)
            }
            .buttonStyle(.plain)
            .frame(width: frame.width, height: frame.height)
            .accessibilityLabel(spokenName(step))
            .accessibilityValue(spokenValue(step, isSelected: isSelected))
            .accessibilityHint(step.kind == .hole ? holeHint : (step.kind == .open && !isSelected ? hint : ""))
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            .accessibilitySortPriority(Double(steps.count - index))
            .offset(x: frame.minX, y: frame.minY)
        }
    }

    /// Belag und Kante, vom Rand des Knopfs aus gemessen.
    private func touchArea(_ points: [CGPoint], in frame: CGRect) -> Path {
        let local: [CGPoint] = points.map { CGPoint(x: $0.x - frame.minX, y: $0.y - frame.minY) }
        var area: Path = path(local)
        area.addPath(path(local, down: Strasse.depth))
        return area
    }

    private func spokenName(_ step: RoadStep) -> String {
        switch step {
        case .trip(let trip): return TripText.route(trip)
        case .gap(let gap): return T("range", gap.fromKm.odo, gap.toKm.odo)
        }
    }

    private func spokenValue(_ step: RoadStep, isSelected: Bool) -> String {
        switch step {
        case .trip(let trip):
            let chosen: RoadKind = isSelected ? target.map { RoadKind.booked($0) } ?? step.kind : step.kind
            var words: [String] = [TripText.km(trip), chosen.spoken, TripText.when(trip)]
            if let a = trip.odoStart, let b = trip.odoEnd { words.append(T("range", a.odo, b.odo)) }
            return words.joined(separator: ", ")
        case .gap(let gap):
            return TripText.km(gap.km) + ", " + step.kind.spoken
        }
    }
}

extension StrassenOrt {
    /// Name gekürzt; ohne Ort steht nur der Stand da.
    init(place: String, stand: Double?) {
        let name: String = Strasse.short(place.trimmed)
        let number: String = stand?.odo ?? ""
        self.init(name: name.isEmpty ? number : name)
    }
}

/// Was die Farben der Straße bedeuten, mit den Kilometern des Monats je Fahrtart; nur die, die vorkommen.
struct StrassenLegende: View {
    let kinds: [RoadKind]
    let km: [Purpose: Double]

    private var shown: [Purpose] { Purpose.allCases.filter { kinds.contains(.booked($0)) } }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            ForEach(shown) { purpose in
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 7) {
                        RoadMark(kind: .booked(purpose))
                        Text(TripText.km(km[purpose] ?? 0)).weg(.noteStrong).foregroundStyle(W.fg)
                    }
                    Text(T(purpose.titleKey)).weg(.note).foregroundStyle(W.mute)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.65)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
