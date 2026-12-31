import SwiftUI
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): ein großes Foto, darunter alle Fotos der Reihe als Kacheln mit Zähnen und Blatt.
// Titel, Knopf und Zeilen kommen aus `TodayView`.

/// Welche Kacheln in die Reihe passen (getestet): höchstens fünf, die nächste ist immer dabei.
struct TileRow: Equatable {
    static let most = 5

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
        min(max(screen - (isSmall ? 312 : 396), 150), 240)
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
        let next: String = isPoor ? T("photo.number", row.next) : nextDay.map { Day.short($0) } ?? T("tab.today")
        return HStack(spacing: 2) {
            ForEach(shown) { check in PhotoTile(check: check, isSmall: isSmall) }
            NextTile(label: next, isDue: isPoor || nextDay == nil, onScan: onScan)
            ForEach(row.later, id: \.self) { number in LaterTile(label: T("photo.number", number)) }
        }
        .frame(height: isSmall ? 114 : 128)
        // Die Kacheln wachsen nicht mit; alles Wichtige steht noch einmal als Text darüber und darunter.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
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
                Text(T("sheet.second.detail")).font(.subheadline).foregroundStyle(Smile.mute)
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
    @State private var picture: SmilePicture?

    /// Ohne Blatt im Foto fehlt der Vergleich mit Weiß: dann steht statt des Ausschnitts der Grund da.
    private var hasPaper: Bool { check.analysis?.conditions.paper ?? true }
    private var reason: String { SmileStory.poorReason(check.analysis?.conditions, light: check.light) }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(TileToday<EmptyView>.label(check.date))
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Smile.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 7)
            cut.frame(height: isSmall ? 34 : 46)
            status.padding(.horizontal, 7)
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
            SmileStrip(picture: SmileAlbum.cached(check.id.uuidString) ?? picture, height: isSmall ? 34 : 46)
        } else {
            Text(T("reason.noPaper"))
                .font(.caption2)
                .foregroundStyle(Smile.mute)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 4)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Smile.line)
        }
    }

    @ViewBuilder
    private var status: some View {
        if check.countsInTrend {
            Text(T("tile.counts")).font(.caption.weight(.medium)).foregroundStyle(Smile.mute).lineLimit(1).minimumScaleFactor(0.7)
        } else {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("history.notCounted")).font(.caption.weight(.semibold)).lineLimit(1)
                Text(reason).font(.caption).lineLimit(2)
            }
            .minimumScaleFactor(0.7)
            .foregroundStyle(Smile.lamp)
        }
    }

    private var spoken: String {
        var parts: [String] = [Day.long(check.date)]
        if check.countsInTrend {
            parts.append(T("tile.counts"))
            parts.append(T("strip.a11y.range", check.lowStage, check.highStage))
        } else {
            parts.append(T("history.notCounted"))
            parts.append(reason)
        }
        if !hasPaper { parts.append(T("reason.noPaper")) }
        return parts.joined(separator: ", ")
    }
}

/// Der leere Platz für das nächste Foto, antippbar wie der Knopf unten.
private struct NextTile: View {
    let label: String
    let isDue: Bool
    let onScan: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            onScan()
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                Text(label).font(.footnote.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                Image(systemName: "plus").font(.title3.weight(.medium)).accessibilityHidden(true)
            }
            .foregroundStyle(isDue ? Smile.accent : Smile.mute)
            .padding(8)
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
    let label: String

    var body: some View {
        Text(label)
            .font(.footnote.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(Smile.mute)
            .padding(8)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .overlay { Rectangle().strokeBorder(Smile.line, lineWidth: 1) }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(label), \(T("a11y.open"))")
    }
}
