import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`) des Ergebnisses: Foto bis unter die Uhr, darüber ein helles Blatt mit der Skala der Dringlichkeit.

/// Maße des Blattes.
enum ResultSheet {
    static let corner: CGFloat = 28
    static let side: CGFloat = 20
    /// Name des Koordinatenraums der Rollfläche.
    static let space = "resultPage"

    /// Was vom Foto noch zu sehen ist, wenn das Blatt nach oben rollt.
    struct Reach: Equatable, Sendable {
        /// Liegt die Uhr noch auf dem Foto?
        var clock = true
        /// Liegt der Schließen-Knopf noch auf dem Foto?
        var close = true
    }

    /// `top`: Oberkante des Blattes, gemessen vom oberen Bildschirmrand; `clock`: Höhe der Statusleiste.
    static func reach(top: CGFloat, clock: CGFloat) -> Reach { Reach(clock: top > clock, close: top > clock + 30) }

    /// Kleinstes Foto: Der Schließen-Knopf liegt immer ganz darauf.
    static func least(clock: CGFloat) -> CGFloat { clock + 76 }

    /// Rollt eine 1 Punkt hohe Marke genau unter die Uhr statt dahinter.
    static func anchor(clock: CGFloat, height: CGFloat) -> UnitPoint {
        height > clock + 1 ? UnitPoint(x: 0.5, y: clock / (height - 1)) : .top
    }
}

/// Die vier Stufen der Leiste. „Notiz offen“ und „Unklar“ sind keine Stufen der Skala, dort bleibt die Leiste ungeteilt.
enum UrgencyScale {
    static let levels: [Urgency] = [.watch, .soon, .today, .emergency]
    static let gap: CGFloat = 6
    static func index(_ level: Urgency) -> Int? { levels.firstIndex(of: level) }

    struct Label: Identifiable, Equatable {
        let id: Int
        let isCurrent: Bool
        let frame: CGRect
    }

    /// Mitte eines der vier gleich breiten Abschnitte.
    static func middle(_ index: Int, width: CGFloat) -> CGFloat {
        let part: CGFloat = max(0, (width - gap * 3) / 4)
        return CGFloat(index) * (part + gap) + part / 2
    }

    /// Lage der Wörter unter ihrem Abschnitt. Hätten nicht alle vier Platz (große Schrift, lange Wörter), steht nur die gültige Stufe da.
    static func labels(width: CGFloat, current: Int, sizes: [CGSize]) -> [Label] {
        let line: CGFloat = height(sizes)
        let all: [Label] = sizes.indices.map { index in
            let size: CGSize = sizes[index]
            let furthest: CGFloat = max(0, width - size.width)
            let left: CGFloat = min(max(middle(index, width: width) - size.width / 2, 0), furthest)
            let origin = CGPoint(x: left, y: (line - size.height) / 2)
            return Label(id: index, isCurrent: index == current, frame: CGRect(origin: origin, size: size))
        }
        for left in all {
            for right in all where right.id > left.id {
                if left.frame.insetBy(dx: -4, dy: 0).intersects(right.frame) { return all.filter(\.isCurrent) }
            }
        }
        return all
    }

    static func height(_ sizes: [CGSize]) -> CGFloat { sizes.map(\.height).max() ?? 0 }
}

/// Die Leiste mit ihren Wörtern: Die gültige Stufe ist dicker, farbig und fett beschriftet. Vorgelesen wird die Überschrift darunter, sie sagt
/// dasselbe als Satz.
struct ScaleBar: View {
    let level: Urgency
    let width: CGFloat
    @ScaledMetric(relativeTo: .body) private var unit: CGFloat = 1

    static let quiet = Palette.dynamic(0xCBD5E1, 0x4A5766)

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let current = UrgencyScale.index(level) {
                bars(current)
                words(current)
            } else {
                Capsule().fill(level.color).frame(height: 10)
                Text(level.short).font(.system(size: 16 * unit, weight: .bold)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(width: max(0, width), alignment: .leading)
        .accessibilityHidden(true)
    }

    private func bars(_ current: Int) -> some View {
        HStack(alignment: .center, spacing: UrgencyScale.gap) {
            ForEach(UrgencyScale.levels.indices, id: \.self) { index in
                Capsule()
                    .fill(index == current ? level.color : Self.quiet)
                    .frame(height: index == current ? 10 : 6)
            }
        }
        .frame(height: 10)
    }

    private func words(_ current: Int) -> some View {
        let fit = Self.fit(UrgencyScale.levels.map(\.short), current: current, width: width, unit: unit)
        return ZStack(alignment: .topLeading) {
            Color.clear
            ForEach(fit.labels) { label in
                Text(UrgencyScale.levels[label.id].short)
                    .font(.system(size: label.isCurrent ? fit.large : fit.small, weight: label.isCurrent ? .bold : .regular))
                    .foregroundStyle(label.isCurrent ? Palette.ink : Palette.muted)
                    .lineLimit(1)
                    .fixedSize()
                    .position(x: label.frame.midX, y: label.frame.midY)
            }
        }
        .frame(height: UrgencyScale.height(fit.labels.map(\.frame.size)))
    }

    /// Wörter so groß, dass alle vier Platz haben: 15 und 16 Punkt, in einer engen Sprache 14 und 15 oder beide 14.
    static func fit(_ words: [String], current: Int, width: CGFloat, unit: CGFloat = 1) -> (labels: [UrgencyScale.Label], small: CGFloat, large: CGFloat) {
        func labels(_ small: CGFloat, _ large: CGFloat) -> [UrgencyScale.Label] {
            let sizes: [CGSize] = words.indices.map { size(words[$0], points: $0 == current ? large : small, isCurrent: $0 == current) }
            return UrgencyScale.labels(width: width, current: current, sizes: sizes)
        }
        let wide: [UrgencyScale.Label] = labels(15 * unit, 16 * unit)
        if wide.count == words.count { return (wide, 15 * unit, 16 * unit) }
        let narrow: [UrgencyScale.Label] = labels(14 * unit, 15 * unit)
        if narrow.count == words.count { return (narrow, 14 * unit, 15 * unit) }
        return (labels(14 * unit, 14 * unit), 14 * unit, 14 * unit)
    }

    /// Gemessen mit 2 % Luft.
    static func size(_ text: String, points: CGFloat, isCurrent: Bool) -> CGSize {
        let font = UIFont.systemFont(ofSize: points, weight: isCurrent ? .bold : .regular)
        let measured: CGSize = (text as NSString).size(withAttributes: [.font: font])
        return CGSize(width: (measured.width * 1.02).rounded(.up), height: font.lineHeight.rounded(.up))
    }
}

/// Das Foto randlos bis unter die Uhr. Der dunkle Verlauf oben bleibt beim Rollen unter der Uhr stehen; beim Ziehen nach unten wächst das Foto mit.
struct ResultPhoto: View {
    let image: UIImage
    let clock: CGFloat
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            GeometryReader { geo in
                picture(size: geo.size, top: geo.frame(in: .named(ResultSheet.space)).minY)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("result.photo"))
    }

    private func picture(size: CGSize, top: CGFloat) -> some View {
        let pull: CGFloat = max(0, top)
        let slide: CGFloat = max(0, -top)
        return Color.clear
            .frame(width: size.width, height: size.height + pull)
            .overlay { Image(uiImage: image).resizable().scaledToFill() }
            .overlay(alignment: .top) {
                LinearGradient(colors: [Color.black.opacity(0.5), Color.black.opacity(0)], startPoint: .top, endPoint: .bottom)
                    .frame(height: clock + 44)
                    .offset(y: slide)
            }
            .clipped()
            .offset(y: -pull)
    }
}

/// Weißer Kreis auf dem Foto, hell und dunkel gleich.
struct PhotoCloseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color(hex: 0x10233A))
                .frame(width: 44, height: 44)
                .background(Color.white, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
    }
}

/// Ein Stück des hellroten Kastens. Die Stücke stoßen aneinander; reicht der Platz nicht, endet der Kasten an einem ganzen Satz.
struct AlarmPiece<Content: View>: View {
    let isFirst: Bool
    let isLast: Bool
    var isCalm = false
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.top, isFirst ? 12 : 2)
            .padding(.bottom, isLast ? 12 : 2)
            .background {
                // 1 Punkt nach oben, damit zwischen zwei Stücken keine Haarlinie bleibt.
                shape.fill(isCalm ? Palette.field : Palette.dynamic(0xFDEBE9, 0x3B1B1D)).padding(.top, isFirst ? 0 : -1)
            }
    }

    private var shape: UnevenRoundedRectangle {
        let top: CGFloat = isFirst ? 16 : 0
        let bottom: CGFloat = isLast ? 16 : 0
        return UnevenRoundedRectangle(topLeadingRadius: top, bottomLeadingRadius: bottom, bottomTrailingRadius: bottom, topTrailingRadius: top,
                                      style: .continuous)
    }
}

/// Ein oder zwei Zweitaktionen unter dem Hauptknopf, gleich hoch. Zwei lange Texte brechen um, statt kleiner zu werden.
struct ResultLinks: View {
    struct Item {
        let title: String
        let action: () -> Void
    }

    let first: Item
    var second: Item?

    var body: some View {
        if let second {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    button(first) { Text($0).lineLimit(1) }
                    Spacer(minLength: 20)
                    button(second) { Text($0).lineLimit(1) }
                }
                .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 20) {
                    button(first) { Text($0).multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading) }
                    button(second) { Text($0).multilineTextAlignment(.trailing).frame(maxWidth: .infinity, alignment: .trailing) }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        } else {
            button(first) { Text($0).frame(maxWidth: .infinity) }
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func button<Words: View>(_ item: Item, @ViewBuilder words: (String) -> Words) -> some View {
        let label = words(item.title)
        return Button(action: item.action) { label.frame(maxHeight: .infinity) }
            .buttonStyle(LinkStyle())
    }

    private struct LinkStyle: ButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .font(AppFont.text(.callout, .semibold))
                .foregroundStyle(Palette.action)
                .frame(minHeight: 48)
                .contentShape(Rectangle())
                .opacity(configuration.isPressed ? 0.6 : 1)
        }
    }
}

/// Erste Seite des Ergebnisses: Das Foto (erste Teilansicht) bekommt den Platz, den die Blöcke darunter lassen; das Blatt (zweite Teilansicht)
/// liegt hinter den Blöcken und überlappt das Foto mit seinen runden Ecken. Was auch neben dem kleinsten Foto nicht mehr ganz passt, beginnt
/// unter dem Ausschnitt, keine Zeile steht halb über den Knöpfen.
struct PictureFirst: Layout {
    let viewport: CGFloat
    let least: CGFloat
    let most: CGFloat
    /// Bei sehr großer Schrift aus: kleinstes Bild, alles direkt untereinander.
    let fills: Bool
    /// Unten läuft der Inhalt weich aus, dort steht nichts.
    static let edge: CGFloat = 20

    struct Plan: Equatable {
        /// Oberkante des Blattes.
        let picture: CGFloat
        let tops: [CGFloat]
        let total: CGFloat
    }

    static func plan(_ heights: [CGFloat], viewport: CGFloat, least: CGFloat, most: CGFloat, fills: Bool) -> Plan {
        let room: CGFloat = viewport - edge
        var used: CGFloat = 0
        var fitting = 0
        for height in heights {
            guard least + used + height <= room else { break }
            used += height
            fitting += 1
        }
        let isFitted: Bool = fills && fitting > 0
        let picture: CGFloat = isFitted ? min(max(most, least), room - used) : least
        var tops: [CGFloat] = []
        var y: CGFloat = picture
        for (index, height) in heights.enumerated() {
            if isFitted, index == fitting { y = max(y, viewport) }
            tops.append(y)
            y += height
        }
        return Plan(picture: picture, tops: tops, total: isFitted ? max(y, viewport) : y)
    }

    private func plan(_ subviews: Subviews, width: CGFloat) -> Plan {
        let heights: [CGFloat] = subviews.dropFirst(2).map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
        return Self.plan(heights, viewport: viewport, least: least, most: most, fills: fills)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width: CGFloat = proposal.width ?? 0
        return CGSize(width: width, height: plan(subviews, width: width).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count > 1 else { return }
        let result: Plan = plan(subviews, width: bounds.width)
        let sheet: CGFloat = max(0, result.total - result.picture)
        subviews[0].place(at: bounds.origin, proposal: ProposedViewSize(width: bounds.width, height: result.picture + ResultSheet.corner))
        subviews[1].place(at: CGPoint(x: bounds.minX, y: bounds.minY + result.picture), proposal: ProposedViewSize(width: bounds.width, height: sheet))
        for (view, top) in zip(subviews.dropFirst(2), result.tops) {
            view.place(at: CGPoint(x: bounds.minX, y: bounds.minY + top), proposal: ProposedViewSize(width: bounds.width, height: nil))
        }
    }
}

extension View {
    /// Ein Block auf der ersten Seite.
    func resultBlock(top: CGFloat) -> some View {
        fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, ResultSheet.side)
            .padding(.top, top)
    }

    /// Fester Fuß des Ergebnisses, ohne Linie auf der Fläche des Blattes.
    func resultBar<Actions: View>(@ViewBuilder _ actions: () -> Actions) -> some View {
        let bar = VStack(spacing: 4) { actions() }
            .padding(.horizontal, ResultSheet.side)
            .padding(.top, 4)
            .padding(.bottom, 10)
            .frame(maxWidth: .infinity)
            .multilineTextAlignment(.center)
            .background(Palette.page, ignoresSafeAreaEdges: .bottom)
            .softEdge()
        return safeAreaInset(edge: .bottom, spacing: 0) { bar }
    }
}
