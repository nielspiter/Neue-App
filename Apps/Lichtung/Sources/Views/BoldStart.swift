import PhotoCore
import SwiftUI

// Neue Gestaltung des Starts (`LookVariant.bold`): Serien und Duplikate als zwei Bildfelder mit ihrem Namen darüber, die übrigen Bereiche
// als Liste. Während der ersten Durchsicht erscheinen dieselben Bildfelder mit dem, was schon gefunden ist.

/// Eine echte Gruppe: das Bild, das nach dem Vorschlag der App bleibt, und was dafür gehen kann.
struct PictureGroup: Identifiable, Equatable {
    let stays: LibItem
    let goes: [LibItem]

    var id: String { stays.id }
    /// Das bleibende zuerst, höchstens drei: So ist jede Gruppe eine Zeile.
    var pictures: [LibItem] { [stays] + Array(goes.prefix(2)) }

    /// Die größten Gruppen eines Bereichs. Nur Serien und Duplikate haben welche; ohne Vorschlag gibt es keine Gruppe.
    static func all(_ area: AreaKind, _ report: LibraryReport, most: Int) -> [PictureGroup] {
        switch area {
        case .series:
            let groups: [PictureGroup] = report.series.prefix(most).compactMap { series in
                let away: [LibItem] = series.deletable().map(\.item)
                guard !away.isEmpty, series.members.indices.contains(series.keepIndex) else { return nil }
                return PictureGroup(stays: series.members[series.keepIndex].item, goes: away)
            }
            return groups
        case .duplicates:
            let spared: Set<String> = report.spared ?? []
            let groups: [PictureGroup] = report.duplicates.prefix(most).compactMap { group in
                let away: [LibItem] = group.extras.filter { !spared.contains($0.id) }
                guard let first = group.items.first, !away.isEmpty else { return nil }
                return PictureGroup(stays: first, goes: away)
            }
            return groups
        case .expired, .oldScreenshots, .videos, .blurry:
            return []
        }
    }
}

/// Aufteilung des neuen Starts. Reine Rechnung (getestet).
enum BoldStart {
    /// Bereiche mit eigenem Bildfeld, immer in derselben Reihenfolge.
    static func fields(_ report: LibraryReport) -> [AreaKind] {
        let paired: [AreaKind] = [.series, .duplicates]
        return paired.filter { report.bytes($0) > 0 && !PictureGroup.all($0, report, most: 20).isEmpty }
    }

    /// Alles andere mit Betrag als Liste: die gezählten Bereiche, der größte zuerst, dann was man selbst wählt.
    static func list(_ report: LibraryReport) -> [AreaKind] {
        let shown: [AreaKind] = fields(report)
        let counted: [AreaKind] = StartView.rows(report).filter { report.bytes($0) > 0 && !shown.contains($0) }
        let own: [AreaKind] = [.videos, .blurry].filter { report.count($0) > 0 }
        return counted + own
    }

    /// Gruppen untereinander: So viele, dass die Liste darunter noch ins erste Bild passt.
    static func rows(large: Bool, screen: CGFloat) -> Int {
        if large { return 1 }
        return screen < 830 ? 2 : 3
    }

    static func tileHeight(large: Bool, screen: CGFloat) -> CGFloat {
        if large { return 84 }
        return LStyle.isShort(screen) ? 44 : 54
    }
}

/// Name und Betrag über einem Bildfeld.
struct PictureFieldHead: View {
    let title: String
    let value: String
    var opens = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 6) {
                Text(title).lFont(.strong).foregroundStyle(LStyle.fg)
                if opens { Chevron() }
            }
            Text(value).lFont(.body).foregroundStyle(LStyle.mute)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Eine Gruppe als Zeile in voller Farbe. Nur das bleibende Bild trägt ein Zeichen: Was gehen kann, ist noch nicht gelöscht.
struct PictureGroupRow: View {
    let group: PictureGroup
    let height: CGFloat
    /// Gesetzt = jedes Bild lässt sich groß ansehen.
    var onView: ((LibItem) -> Void)? = nil

    var body: some View {
        HStack(spacing: 3) {
            ForEach(group.pictures) { item in
                if let onView {
                    Button { onView(item) } label: { tile(item) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(label(item))
                        .accessibilityHint(T("viewer.open"))
                } else {
                    tile(item)
                }
            }
        }
        .frame(height: height)
    }

    private func tile(_ item: LibItem) -> some View {
        Tile(item: item, radius: LStyle.tileRadius)
            .verdict(item.id == group.stays.id ? .stays : nil, size: 20)
            .contentShape(Rectangle())
    }

    private func label(_ item: LibItem) -> String {
        var parts: [String] = []
        if let date = item.date { parts.append(Fmt.day(date)) }
        parts.append(Fmt.size(item))
        if item.id == group.stays.id { parts.append(T("start.stays")) }
        return parts.joined(separator: ", ")
    }
}

/// Bildfeld eines Bereichs: Name und Betrag, direkt darunter seine Gruppen.
struct PictureField: View {
    let area: AreaKind
    let value: String
    let groups: [PictureGroup]
    /// Gruppen nebeneinander: zwei, wenn das Feld die ganze Breite hat.
    var perRow = 1
    let height: CGFloat
    var opens = false
    var onView: ((LibItem) -> Void)? = nil

    private var lines: [[PictureGroup]] {
        let step: Int = max(1, perRow)
        return stride(from: 0, to: groups.count, by: step).map { start in
            Array(groups[start..<min(start + step, groups.count)])
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            PictureFieldHead(title: area.title, value: value, opens: opens)
            VStack(spacing: 3) {
                ForEach(lines.indices, id: \.self) { index in
                    HStack(spacing: 14) {
                        ForEach(lines[index]) { group in
                            PictureGroupRow(group: group, height: height, onView: onView)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }
}

/// Zeile der Liste: Name, Betrag, Pfeil. Bereiche, die man selbst wählt, sagen dazu, dass sie nicht mitzählen.
struct BoldAreaRow: View {
    let area: AreaKind
    let value: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isLarge: Bool = typeSize.isAccessibilitySize
        HStack(spacing: 10) {
            if isLarge {
                VStack(alignment: .leading, spacing: 2) {
                    name
                    amount
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            } else {
                name.lineLimit(1).minimumScaleFactor(0.7)
                Spacer(minLength: 8)
                amount.lineLimit(1).fixedSize()
            }
            Chevron()
        }
        .padding(.vertical, isLarge ? 10 : 0)
        .frame(minHeight: 46)
        .contentShape(Rectangle())
    }

    private var name: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(area.title).lFont(.body).foregroundStyle(LStyle.fg)
            if !LibraryReport.counted.contains(area) {
                Text(T("videos.pick")).lFont(.tiny).foregroundStyle(LStyle.mute)
            }
        }
        .multilineTextAlignment(.leading)
    }

    private var amount: some View { Text(value).lFont(.body).foregroundStyle(LStyle.mute) }
}

/// Erste Durchsicht in der neuen Gestaltung: Anteil als Zahl und Balken, darunter die Funde als Bilder. Leere Felder gibt es nicht.
struct BoldScanning: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var viewing: LibItem?

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            state.accessibilityElement(children: .combine)
            if !store.finds.isEmpty, let report = store.foundSoFar { found(report) }
            Text(T("scan.running")).lFont(.strong).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true).padding(.top, 24)
            Text(T("scan.running.detail")).lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true).padding(.top, 6)
            if !store.finds.isEmpty { Hint(T("scan.found.hint")).padding(.top, 10) }
        }
        .mediaViewer($viewing)
    }

    private var state: some View {
        let percent: Int = Int((store.progress * 100).rounded())
        let size: CGFloat = LStyle.isShortScreen ? 60 : 76
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(percent)").font(.custom(LType.light, fixedSize: size)).tracking(-3)
                Text("%").font(.custom(LType.light, fixedSize: size / 2))
            }
            .foregroundStyle(LStyle.fg)
            ShareBar(fraction: store.progress)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.3), value: store.progress)
                .padding(.top, 6)
            if !store.finds.isEmpty {
                Text(foundText).lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
            }
        }
    }

    private var foundText: String {
        let amount: String = T("scan.found", Fmt.size(store.finds))
        return amount + ", " + TCount("series.count", store.finds.count)
    }

    private func found(_ report: LibraryReport) -> some View {
        let singles: [AreaKind] = [.oldScreenshots, .expired].filter { !report.photos($0).isEmpty }
        return VStack(alignment: .leading, spacing: 18) {
            BoldFields(report: report, amounts: StartView.amounts(report), onView: { viewing = $0 })
            ForEach(singles) { area in strip(area, report) }
        }
        .padding(.top, 18)
        .accessibilityIdentifier("scan.found")
    }

    /// Einzelne Funde ohne Gruppe: nur die Bilder, ohne Zeichen.
    private func strip(_ area: AreaKind, _ report: LibraryReport) -> some View {
        let most: Int = isLarge ? 3 : 5
        let items: [LibItem] = Array(report.photos(area).prefix(most))
        return VStack(alignment: .leading, spacing: 6) {
            PictureFieldHead(title: area.title, value: Fmt.size(report.sum(area)))
            HStack(spacing: 6) {
                ForEach(items) { item in
                    Button { viewing = item } label: { Tile(item: item).contentShape(Rectangle()) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(label(item))
                        .accessibilityHint(T("viewer.open"))
                }
                // Wenige Bilder werden nicht breiter.
                ForEach(items.count..<max(most, items.count), id: \.self) { _ in Color.clear.accessibilityHidden(true) }
            }
            .frame(height: isLarge ? 96 : 64)
        }
    }

    private func label(_ item: LibItem) -> String {
        let day: String? = item.date.map { Fmt.day($0) }
        return [day, Fmt.size(item)].compactMap { $0 }.joined(separator: ", ")
    }
}

/// Serien und Duplikate nebeneinander, bei größter Schrift untereinander. Gibt es nur eines davon, hat es die ganze Breite.
struct BoldFields: View {
    let report: LibraryReport
    let amounts: [AreaKind: ByteSum]
    /// Start: öffnet den Bereich.
    var onOpen: ((AreaKind) -> Void)? = nil
    /// Durchsicht: zeigt ein Bild groß.
    var onView: ((LibItem) -> Void)? = nil
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let areas: [AreaKind] = BoldStart.fields(report)
        let isLarge: Bool = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 20)) : AnyLayout(HStackLayout(alignment: .top, spacing: 14))
        if !areas.isEmpty {
            layout {
                ForEach(areas) { area in field(area, isAlone: areas.count == 1 && !isLarge) }
            }
        }
    }

    @ViewBuilder private func field(_ area: AreaKind, isAlone: Bool) -> some View {
        if let onOpen {
            Button { onOpen(area) } label: { pictures(area, isAlone: isAlone).contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(area.title + ", " + value(area))
                .accessibilityHint(AreaText.detail(area, report))
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { onOpen(area) }
                .accessibilityIdentifier("start.area.\(area.rawValue)")
        } else {
            pictures(area, isAlone: isAlone)
        }
    }

    private func value(_ area: AreaKind) -> String { Fmt.size(amounts[area] ?? report.sum(area)) }

    private func pictures(_ area: AreaKind, isAlone: Bool) -> some View {
        let isLarge: Bool = typeSize.isAccessibilitySize
        let screen: CGFloat = UIScreen.main.bounds.height
        let perRow: Int = isAlone ? 2 : 1
        let most: Int = BoldStart.rows(large: isLarge, screen: screen) * perRow
        return PictureField(area: area, value: value(area), groups: PictureGroup.all(area, report, most: most), perRow: perRow,
                            height: BoldStart.tileHeight(large: isLarge, screen: screen), opens: onOpen != nil, onView: onView)
    }
}
