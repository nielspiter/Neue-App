import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): ein großes Foto, darunter alle Fotos der Reihe als Kacheln mit Zähnen und Blatt.
// Titel, Knopf und Zeilen kommen aus `TodayView`.

/// Welche Kacheln in die Reihe passen (getestet): höchstens vier, damit Bild und Schrift groß bleiben, die nächste ist immer dabei.
struct TileRow: Equatable {
    static let most = 4

    /// So viele der neuesten Fotos.
    let photos: Int
    /// Nummer des nächsten Fotos, das zählt.
    let next: Int
    /// Nummern der Plätze danach, bis ein Vergleich möglich ist.
    let later: [Int]

    init(photos count: Int, counting: Int) {
        next = counting + 1
        let shown: Int = min(max(count, 0), Self.most - 1)
        let missing: Int = max(0, ShadeTrend.photosForMeans - next)
        photos = shown
        let free: Int = min(missing, Self.most - 1 - shown)
        later = (0..<free).map { counting + 2 + $0 }
    }

    /// Höhe des großen Fotos: was neben Titel, Kacheln und Zeilen übrig bleibt.
    static func photoHeight(screen: CGFloat, isSmall: Bool) -> CGFloat {
        min(max(screen - (isSmall ? 324 : 418), 150), 240)
    }
}

/// Schrift in den schmalen Kacheln: so groß wie möglich, nie unter 11 Punkt, und kein Wort wird getrennt (getestet).
enum TileFont {
    static let least: CGFloat = 11
    /// Abstand der Texte zum Rand der Kachel.
    static let side: CGFloat = 5
    static let gap: CGFloat = 2

    static func room(row: CGFloat, tiles: Int) -> CGFloat {
        let count = CGFloat(max(tiles, 1))
        return (row - gap * (count - 1)) / count - 2 * side
    }

    static func width(_ text: String, _ size: CGFloat, _ weight: UIFont.Weight) -> CGFloat {
        let font = UIFont.systemFont(ofSize: size, weight: weight)
        return ceil((text as NSString).size(withAttributes: [.font: font]).width)
    }

    /// - Parameter isOneLine: Der ganze Text bleibt in einer Zeile, sonst nur jedes Wort.
    static func size(_ text: String, from largest: CGFloat, weight: UIFont.Weight, room: CGFloat, isOneLine: Bool = false) -> CGFloat {
        let parts: [String] = isOneLine ? [text] : text.split(separator: " ").map(String.init)
        var size: CGFloat = max(largest, least)
        while size > least {
            let longest: CGFloat = parts.map { TileFont.width($0, size, weight) }.max() ?? 0
            if longest <= room { return size }
            size -= 0.5
        }
        return least
    }

    /// Wächst ein wenig mit der Systemschrift; mehr Platz hat die Kachel nicht.
    static func label() -> CGFloat { min(UIFontMetrics(forTextStyle: .footnote).scaledValue(for: 15), 17) }
    static func status(isSmall: Bool) -> CGFloat { min(UIFontMetrics(forTextStyle: .caption1).scaledValue(for: 13), isSmall ? 13 : 15) }
}

/// Tag oder Name oben in jeder Kachel.
private struct TileLabel: View {
    let text: String
    let room: CGFloat

    var body: some View {
        Text(text)
            .font(.system(size: TileFont.size(text, from: TileFont.label(), weight: .semibold, room: room, isOneLine: true), weight: .semibold))
            .lineLimit(1)
            .allowsTightening(true)
    }
}

extension SmileStory {
    /// Titel und Zeile, wenn das neueste Foto nicht zählt; `nil`, wenn es zählt.
    static func newestPoor(_ newest: SmileCheck?) -> SmileStory? {
        guard let newest, !newest.countsInTrend else { return nil }
        guard let conditions = newest.analysis?.conditions else {
            return SmileStory(title: T("trend.notComparable"), detail: T("reason.unclear"))
        }
        return misleading(conditions, light: newest.light)
    }
}

/// Das erste Bild von „Heute“: Titel, großes Foto, Kacheln und was daraus folgt.
struct TileToday<Rows: View>: View {
    @Environment(\.screenHeight) private var screenHeight
    /// Neueste zuerst.
    let checks: [SmileCheck]
    let comparable: [SmileCheck]
    let story: SmileStory
    /// Tag des nächsten Fotos; `nil` = heute.
    let nextDay: Date?
    let onScan: () -> Void
    @ViewBuilder let rows: Rows

    private var isPoor: Bool { checks.first.map { !$0.countsInTrend } ?? false }
    private var isSmall: Bool { screenHeight > 0 && screenHeight < 540 }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            heading
            if let newest = checks.first {
                CheckStrip(check: newest, height: TileRow.photoHeight(screen: screenHeight, isSmall: isSmall), label: Self.label(newest.date))
                    .padding(.top, isSmall ? 8 : 16)
            }
            tiles.padding(.top, 2)
            result
                .padding(.horizontal, Smile.margin)
                .padding(.top, 10)
            rows.padding(.top, isSmall ? 10 : 14)
        }
    }

    static func label(_ date: Date) -> String { TextLanguage.calendar.isDateInToday(date) ? T("tab.today") : Day.short(date) }

    private var heading: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(story.title)
                .font(.system(size: isSmall ? 28 : 36, weight: .semibold))
                .tracking(-0.8)
                .foregroundStyle(Smile.ink)
                .accessibilityAddTraits(.isHeader)
            Text(story.detail).font(.body).foregroundStyle(Smile.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Smile.margin)
        .padding(.top, 8)
    }

    private var tiles: some View {
        let row = TileRow(photos: checks.count, counting: comparable.count)
        let shown: [SmileCheck] = Array(checks.prefix(row.photos).reversed())
        // „Heute“ heißt schon das Foto, das nicht zählt: Der Platz daneben ist für denselben Tag noch einmal.
        let next: String = isPoor ? T("tile.again") : nextDay.map { Day.short($0) } ?? T("tab.today")
        let later: [String] = Self.laterLabels(row, isEveryPhotoCounted: checks.count == comparable.count)
        let count: Int = shown.count + 1 + later.count
        return GeometryReader { box in
            let room: CGFloat = TileFont.room(row: box.size.width, tiles: count)
            HStack(spacing: TileFont.gap) {
                ForEach(shown) { check in PhotoTile(check: check, isSmall: isSmall, room: room) }
                NextTile(label: next, isDue: isPoor || nextDay == nil, room: room, onScan: onScan)
                ForEach(Array(later.enumerated()), id: \.offset) { _, label in LaterTile(label: label, room: room) }
            }
        }
        .frame(height: isSmall ? 126 : 150)
        // Die Kacheln wachsen kaum mit; alles Wichtige steht noch einmal als Text darüber und darunter.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    /// „Foto 3“ heißt ein freier Platz nur, wenn er auch der dritte in der Reihe ist. Zählt ein Foto nicht, passen Nummer und Platz
    /// nicht zusammen: Dann steht einmal „Danach“ da.
    static func laterLabels(_ row: TileRow, isEveryPhotoCounted: Bool) -> [String] {
        row.later.enumerated().map { index, number in
            if isEveryPhotoCounted { return T("photo.number", number) }
            return index == 0 ? T("tile.then") : ""
        }
    }

    @ViewBuilder
    private var result: some View {
        if isPoor {
            Text(poorLine).fixedSize(horizontal: false, vertical: true)
        } else if let newest = comparable.first {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("early.latest", SmileStory.shade(stage: newest.stage, low: newest.lowStage, high: newest.highStage)))
                    .font(.title3.weight(.semibold)).foregroundStyle(Smile.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("history.scale")).font(.subheadline).foregroundStyle(Smile.mute)
            }
            .accessibilityElement(children: .combine)
        }
    }

    private var poorLine: AttributedString {
        var first = AttributedString(T("poor.notCounted") + ". ")
        first.font = .body.weight(.semibold)
        first.foregroundColor = Smile.lamp
        var second = AttributedString(T("today.nonePoor.body"))
        second.font = .body
        second.foregroundColor = Smile.mute
        return first + second
    }
}

/// Ein Foto der Reihe: Tag, Ausschnitt mit Zähnen und Blatt, ob es zählt und warum nicht. Der Ausschnitt ist derselbe wie in den Streifen,
/// am Foto selbst wird nichts verändert.
private struct PhotoTile: View {
    let check: SmileCheck
    let isSmall: Bool
    /// Breite für Text.
    let room: CGFloat
    @State private var picture: SmilePicture?

    /// Ohne Blatt im Foto fehlt der Vergleich mit Weiß: dann steht statt des Ausschnitts der Grund da.
    private var hasPaper: Bool { check.analysis?.conditions.paper ?? true }
    private var reason: String { SmileStory.tileReason(check.analysis?.conditions, light: check.light) }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            TileLabel(text: TileToday<EmptyView>.label(check.date), room: room)
                .foregroundStyle(Smile.ink)
                .padding(.horizontal, TileFont.side)
            cut.frame(height: isSmall ? 42 : 62)
            status.padding(.horizontal, TileFont.side)
            Spacer(minLength: 0)
        }
        .padding(.top, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(check.countsInTrend ? Smile.soft : Smile.lamp.opacity(0.14))
        .clipped()
        .task(id: check.id) { picture = await SmileAlbum.picture(check.id.uuidString, data: check.photo) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    @ViewBuilder
    private var cut: some View {
        if hasPaper {
            SmileStrip(picture: SmileAlbum.cached(check.id.uuidString) ?? picture, height: isSmall ? 42 : 62)
        } else {
            Text(T("reason.noPaper"))
                .font(.system(size: TileFont.least))
                .foregroundStyle(Smile.mute)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .padding(.horizontal, 4)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Smile.line)
        }
    }

    @ViewBuilder
    private var status: some View {
        if check.countsInTrend {
            line(counted, weight: .medium, lines: 3).foregroundStyle(Smile.mute)
        } else {
            VStack(alignment: .leading, spacing: 0) {
                line(T("tile.notCounted"), weight: .semibold, lines: 1)
                line(reason, weight: .regular, lines: 2)
            }
            .foregroundStyle(Smile.lamp)
        }
    }

    /// Ohne Blatt zählt das Foto, die Schätzung ist aber gröber: Das sagt die Kachel in einem Satz.
    private var counted: String { T(hasPaper ? "tile.counts" : "tile.countsRough") }

    private func line(_ text: String, weight: Font.Weight, lines: Int) -> some View {
        // Gemessen wird mit der kräftigsten Schrift, das passt dann immer.
        let size: CGFloat = TileFont.size(text, from: TileFont.status(isSmall: isSmall), weight: .semibold, room: room, isOneLine: lines == 1)
        return Text(text)
            .font(.system(size: size, weight: weight))
            .lineLimit(lines)
            .allowsTightening(true)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var spoken: String {
        var parts: [String] = [Day.long(check.date)]
        if check.countsInTrend {
            parts.append(counted)
            parts.append(T("strip.a11y.range", check.lowStage, check.highStage))
        } else {
            parts.append(T("history.notCounted"))
            parts.append(SmileStory.poorReason(check.analysis?.conditions, light: check.light))
        }
        if !hasPaper { parts.append(T("reason.noPaper")) }
        return parts.joined(separator: ", ")
    }
}

/// Der leere Platz für das nächste Foto, antippbar wie der Knopf unten.
private struct NextTile: View {
    let label: String
    let isDue: Bool
    let room: CGFloat
    let onScan: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            onScan()
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                TileLabel(text: label, room: room)
                Spacer(minLength: 0)
                Image(systemName: "plus").font(.title3.weight(.medium)).accessibilityHidden(true)
            }
            .foregroundStyle(isDue ? Smile.accent : Smile.mute)
            .padding(.vertical, 8)
            .padding(.horizontal, TileFont.side)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Smile.page)
            .overlay { Rectangle().strokeBorder(isDue ? Smile.accent : Smile.quiet, lineWidth: isDue ? 2 : 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(label), \(T("scan.button"))")
    }
}

private struct LaterTile: View {
    /// Leer, wenn schon die Kachel davor alles sagt.
    let label: String
    let room: CGFloat

    var body: some View {
        TileLabel(text: label, room: room)
            .foregroundStyle(Smile.mute)
            .padding(.vertical, 8)
            .padding(.horizontal, TileFont.side)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .overlay { Rectangle().strokeBorder(Smile.line, lineWidth: 1) }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(label), \(T("a11y.open"))")
            .accessibilityHidden(label.isEmpty)
    }
}
