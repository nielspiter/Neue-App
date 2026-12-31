import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung von „Start“ (`LookVariant.bold`): Alle Schritte stehen mit ihrem Preis im Foto, der gewählte groß, Erledigtes nur als Haken.

/// Steht der gewählte Schritt mit seinem Preis im Foto? Dann fehlt der Preis unter dem Titel. `nil`: Es gibt keine Preisschilder.
struct PreisImFoto: PreferenceKey {
    static let defaultValue: Bool? = nil
    static func reduce(value: inout Bool?, nextValue: () -> Bool?) { value = value ?? nextValue() }
}

/// Schilder auf dem Foto, jedes mit einem Strich zu seiner Stelle. Ist es zu eng, stehen dort die gewohnten Nummern.
struct PreisMarken: View {
    let changes: [InteriorProposal.Change]
    var done: Set<Int> = []
    var selected: Int?
    let image: CGSize
    let frame: CGSize
    var anchor = SpotMap.center
    var blocked: [CGRect] = []
    /// Bekannte Möbel im Rahmen (Beispielzimmer); leer: Es gilt `PreisAnordnung.likelyFurniture`.
    var furniture: [CGRect] = []
    var onSelect: ((Int) -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Durchmesser einer bloßen Nummer.
    private var disc: CGFloat { isLarge ? 36 : 26 }

    var body: some View {
        if let places = PreisAnordnung.places(wishes, frame: frame, blocked: blocked) {
            ZStack {
                ForEach(places, id: \.index) { place in
                    StellenStrich(from: place.point, to: place.end)
                    StellenPunkt().position(place.point)
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
                ForEach(places, id: \.index) { place in
                    button(place).position(x: place.rect.midX, y: place.rect.midY)
                }
            }
            .frame(width: frame.width, height: frame.height)
            .preference(key: PreisImFoto.self, value: showsPrice(places))
        } else {
            FotoMarken(changes: changes, done: done, selected: selected, hidden: hidden, image: image, frame: frame, anchor: anchor,
                       blocked: blocked, onSelect: onSelect)
                .preference(key: PreisImFoto.self, value: false)
        }
    }

    /// Ein Haken gehört zu einem Gegenstand. Eine fertig gestrichene Wand ist keiner: Der Haken zeigte auf eine leere Fläche. Er steht dann nur
    /// in der Strecke, außer der Schritt ist gerade gewählt.
    static func hidden(_ changes: [InteriorProposal.Change], done: Set<Int>, selected: Int?) -> Set<Int> {
        Set(changes.indices.filter { done.contains($0) && $0 != selected && changes[$0].kind == "paint" })
    }

    private var hidden: Set<Int> { Self.hidden(changes, done: done, selected: selected) }

    private func showsPrice(_ places: [PreisAnordnung.Platz]) -> Bool {
        guard let selected, let place = places.first(where: { $0.index == selected }) else { return false }
        let styles: [Style] = self.styles(selected)
        return styles.indices.contains(place.variant) && styles[place.variant] != .number
    }

    // MARK: Wünsche

    /// Der gewählte Schritt sucht sich zuerst seinen Platz, dann die offenen, zuletzt die erledigten. Stellen außerhalb des Ausschnitts
    /// fehlen; ihr Preis steht unter dem Titel.
    private var wishes: [PreisAnordnung.Wunsch] {
        let field = CGRect(origin: .zero, size: frame)
        var points: [Int: CGPoint] = [:]
        let hidden: Set<Int> = self.hidden
        for index in changes.indices where !hidden.contains(index) {
            guard let spot = changes[index].spot, spot.isVisible else { continue }
            let point: CGPoint = SpotMap.position(spot, image: image, frame: frame, anchor: anchor)
            if field.contains(point) { points[index] = point }
        }
        let rest: [Int] = points.keys.filter { $0 != selected }.sorted()
        let first: [Int] = selected.map { points[$0] == nil ? [] : [$0] } ?? []
        let order: [Int] = first + rest.filter { !done.contains($0) } + rest.filter { done.contains($0) }
        let area: CGRect = SpotMap.fill(image, frame, anchor)
        return order.map { index in
            let point: CGPoint = points[index] ?? .zero
            let guess: [CGRect] = PreisAnordnung.likelyFurniture(area, around: index == selected ? point : nil)
            return PreisAnordnung.Wunsch(index: index, point: point, sizes: styles(index).map { size($0, index) },
                                         avoid: furniture.isEmpty ? guess : furniture)
        }
    }

    enum Style { case big, medium, small, number }

    /// Mögliche Formen eines Schritts, die liebste zuerst.
    private func styles(_ index: Int) -> [Style] {
        if index == selected { return frame.height < 300 ? [.medium, .number] : [.big, .medium, .number] }
        return done.contains(index) || isLarge ? [.number] : [.small, .number]
    }

    private func price(_ index: Int) -> String {
        let change = changes[index]
        if index == selected { return change.paid.map(\.euro) ?? change.priceText }
        return change.high > change.low ? T("money.upTo", change.high.euro) : change.priceText
    }

    // MARK: Maße

    private struct Metrics {
        let height: CGFloat
        let font: CGFloat
        let circle: CGFloat
        let gap: CGFloat
        let leading: CGFloat
        let trailing: CGFloat
    }

    private static func metrics(_ style: Style) -> Metrics {
        switch style {
        case .big: return Metrics(height: 50, font: 26, circle: 28, gap: 10, leading: 11, trailing: 18)
        case .medium: return Metrics(height: 38, font: 19, circle: 22, gap: 8, leading: 8, trailing: 13)
        case .small, .number: return Metrics(height: 30, font: 15, circle: 20, gap: 5, leading: 6, trailing: 11)
        }
    }

    private func size(_ style: Style, _ index: Int) -> CGSize {
        if style == .number {
            let side: CGFloat = index == selected ? disc + 4 : disc
            return CGSize(width: side, height: side)
        }
        let metrics: Metrics = Self.metrics(style)
        let font: UIFont = UIFont(name: Grundriss.strongFont, size: metrics.font) ?? .systemFont(ofSize: metrics.font, weight: .semibold)
        let text: CGFloat = (price(index) as NSString).size(withAttributes: [.font: font]).width
        let width: CGFloat = metrics.leading + metrics.circle + metrics.gap + text.rounded(.up) + metrics.trailing
        return CGSize(width: width, height: metrics.height)
    }

    // MARK: Schilder

    @ViewBuilder
    private func button(_ place: PreisAnordnung.Platz) -> some View {
        if let onSelect {
            Button { onSelect(place.index) } label: {
                face(place)
                    .frame(minWidth: PremiumMetrics.tapTarget, minHeight: PremiumMetrics.tapTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(place.index + 1), \(changes[place.index].title)")
            .accessibilityValue(price(place.index))
            .accessibilityAddTraits(selected == place.index ? .isSelected : [])
        } else {
            face(place).accessibilityHidden(true)
        }
    }

    @ViewBuilder
    private func face(_ place: PreisAnordnung.Platz) -> some View {
        let styles: [Style] = self.styles(place.index)
        let style: Style = styles.indices.contains(place.variant) ? styles[place.variant] : .number
        if style == .number {
            SchrittMarke(number: place.index + 1, isDone: done.contains(place.index), isNow: selected == place.index, size: place.rect.width)
        } else {
            label(place, Self.metrics(style))
        }
    }

    /// Farben wie in der Strecke: schwarz „jetzt dran“, blau „erledigt“, weiß „kommt noch“.
    private func label(_ place: PreisAnordnung.Platz, _ metrics: Metrics) -> some View {
        let isDone: Bool = done.contains(place.index)
        let isNow: Bool = selected == place.index
        let fill: Color = isDone ? Grundriss.done : (isNow ? Grundriss.ink : Grundriss.mark)
        let text: Color = isDone ? Grundriss.onDone : (isNow ? Grundriss.onInk : Grundriss.ink)
        return HStack(spacing: metrics.gap) {
            sign(place.index, isDone: isDone, isNow: isNow, side: metrics.circle)
            Text(price(place.index)).font(.custom(Grundriss.strongFont, fixedSize: metrics.font)).foregroundStyle(text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(.leading, metrics.leading)
        .padding(.trailing, metrics.trailing)
        .frame(width: place.rect.width, height: place.rect.height, alignment: .leading)
        .background(Capsule().fill(fill).shadow(color: .black.opacity(0.2), radius: 4, y: 1))
    }

    @ViewBuilder
    private func sign(_ index: Int, isDone: Bool, isNow: Bool, side: CGFloat) -> some View {
        if isDone {
            Image(systemName: "checkmark").font(.system(size: side * 0.6, weight: .bold)).foregroundStyle(Grundriss.onDone)
                .frame(width: side, height: side)
        } else {
            Text("\(index + 1)").font(.custom(Grundriss.strongFont, fixedSize: side * 0.6))
                .foregroundStyle(Grundriss.ink)
                .frame(width: side, height: side)
                .background(Circle().fill(isNow ? Grundriss.onInk : Grundriss.later))
        }
    }
}
