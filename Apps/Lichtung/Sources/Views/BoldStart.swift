import PhotoCore
import SwiftUI

// Neue Gestaltung (`LookVariant.bold`). Erste Durchsicht: Serien und Duplikate als Bildfelder mit ihrem Namen darüber, einzelne Funde als
// Reihe. Start danach: aufgebaut wie bisher, aber was nicht mitzählt, steht als eigener Block unter den Zeilen (`NotCounted`).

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

/// Aufteilung der Bildfelder. Reine Rechnung (getestet).
enum BoldStart {
    /// Bereiche mit eigenem Bildfeld, immer in derselben Reihenfolge.
    static func fields(_ report: LibraryReport) -> [AreaKind] {
        let paired: [AreaKind] = [.series, .duplicates]
        return paired.filter { report.bytes($0) > 0 && !PictureGroup.all($0, report, most: 20).isEmpty }
    }

    /// Gruppen untereinander: So viele, dass auch die einzelnen Funde darunter noch ins erste Bild passen.
    static func rows(large: Bool, screen: CGFloat) -> Int {
        if large { return 1 }
        return screen < 830 ? 2 : 3
    }

    static func tileHeight(large: Bool, screen: CGFloat) -> CGFloat {
        if large { return 84 }
        return LStyle.isShort(screen) ? 44 : 54
    }

    /// Bildfläche auf dem Start: mit vier Bereichen so hoch, dass alles ohne Rollen passt; auf dem kleinen iPhone so, dass der erste Blick
    /// genau unter der Zeile „Große Videos“ endet. Fehlen Bereiche, bekommt sie deren Platz, statt dass darunter eine Lücke bleibt.
    static func pictureHeight(large: Bool, screen: CGFloat, rows: Int) -> CGFloat {
        if large { return 150 }
        let base: CGFloat = LStyle.isShort(screen) ? 116 : min(180, max(104, screen - 720))
        let free: CGFloat = CGFloat(max(0, 4 - rows)) * 45
        return base + min(90, free)
    }

    /// Bildfläche, wenn es nur große Videos gibt: Sie nimmt den Platz des Balkens und der fehlenden Zeilen. `rows` = Zeilen ohne Betrag,
    /// `hasMore` = darunter steht noch die Gruppe mit Unscharfem.
    static func videoHeight(large: Bool, screen: CGFloat, rows: Int, hasMore: Bool) -> CGFloat {
        if large { return 150 }
        let base: CGFloat = LStyle.isShort(screen) ? 106 : min(268, max(106, screen - 692))
        let free: CGFloat = max(0, 150 - CGFloat(rows) * 45)
        return base + free + (hasMore ? 0 : 70)
    }
}

/// Was nicht zur großen Zahl gehört: große Videos und Unscharfes, als eigene Gruppe mit Namen, in denselben Zeilen wie die Bereiche darüber.
/// Der Betrag der Videos ist oft größer als die große Zahl; darum steht neben dem Namen, dass er nicht mitzählt.
struct NotCounted: View {
    let areas: [AreaKind]
    let report: LibraryReport
    /// „nicht mitgezählt“. Entfällt, wenn es nur große Videos gibt: Dann ist ihre Summe die große Zahl.
    let hasNote: Bool
    /// Kleine iPhones: Name und erste Zeile stehen ganz über dem Knopf, die zweite ganz darunter.
    let isTight: Bool
    let open: (AreaKind) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Videos zuerst. Was oben schon als Bild steht, kommt hier nicht noch einmal.
    static func areas(_ report: LibraryReport, shown: AreaKind?) -> [AreaKind] {
        let all: [AreaKind] = [.videos, .blurry]
        return all.filter { $0 != shown && report.count($0) > 0 }
    }

    var body: some View {
        if !areas.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                heading
                ForEach(areas, id: \.self) { area in
                    // Kleine iPhones: Dort endet der erste Blick genau hier, eine Linie stünde doppelt.
                    if area != areas.first, !isTight { ThinRule() }
                    Button { open(area) } label: { row(area) }
                        .buttonStyle(.plain)
                        .accessibilityElement(children: .combine)
                        .accessibilityHint(AreaText.detail(area, report))
                        .accessibilityIdentifier("start.area.\(area.rawValue)")
                }
            }
            .padding(.top, isTight ? 10 : 12)
        }
    }

    /// Name der Gruppe, rechts daneben „nicht mitgezählt“; passt das nicht in eine Zeile, darunter.
    private var heading: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                title.fixedSize()
                Spacer(minLength: 0)
                if hasNote { note.fixedSize() }
            }
            VStack(alignment: .leading, spacing: 0) {
                title.fixedSize(horizontal: false, vertical: true)
                if hasNote { note.fixedSize(horizontal: false, vertical: true) }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var title: some View { Text(T("start.also")).lFont(.strong).foregroundStyle(LStyle.fg) }
    private var note: some View { Text(T("videos.pick")).lFont(.small).foregroundStyle(LStyle.mute) }

    /// Dieselbe Zeile wie bei den gezählten Bereichen darüber, nur mit Zeichen statt Ton.
    private func row(_ area: AreaKind) -> some View {
        let title = Text(area.title).lFont(.body).foregroundStyle(LStyle.fg)
        let sum = Text(StartView.size(area, report) ?? "").lFont(.body).foregroundStyle(LStyle.mute)
        let isLarge: Bool = typeSize.isAccessibilitySize
        return HStack(spacing: 10) {
            Image(systemName: area == .videos ? "play.fill" : "eye")
                .font(.system(size: 11)).foregroundStyle(LStyle.mute).frame(width: 12).accessibilityHidden(true)
            if isLarge {
                VStack(alignment: .leading, spacing: 2) {
                    title
                    sum
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            } else {
                title.lineLimit(1).minimumScaleFactor(0.7)
                Spacer(minLength: 8)
                sum.lineLimit(1).fixedSize()
            }
            Chevron()
        }
        .padding(.vertical, isLarge ? 10 : 0)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }
}

/// Name und Betrag über einem Bildfeld.
struct PictureFieldHead: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).lFont(.strong).foregroundStyle(LStyle.fg)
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
    /// Antippen zeigt ein Bild groß.
    let onView: (LibItem) -> Void

    var body: some View {
        HStack(spacing: 3) {
            ForEach(group.pictures) { item in
                Button { onView(item) } label: { tile(item) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(label(item))
                    .accessibilityHint(T("viewer.open"))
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
    let onView: (LibItem) -> Void

    private var lines: [[PictureGroup]] {
        let step: Int = max(1, perRow)
        return stride(from: 0, to: groups.count, by: step).map { start in
            Array(groups[start..<min(start + step, groups.count)])
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            PictureFieldHead(title: area.title, value: value)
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
            // Beides gehört ins erste Bild, noch vor die Funde: Nichts wird hochgeladen, nichts ist schon gelöscht.
            if store.finds.isEmpty {
                Text(T("scan.running")).lFont(.strong).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true).padding(.top, 24)
                Text(T("scan.running.detail")).lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true).padding(.top, 6)
            } else {
                Hint(T("scan.running.detail")).padding(.top, 4)
                Hint(T("scan.found.hint")).padding(.top, 4)
                if let report = store.foundSoFar { found(report) }
            }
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
                Text(foundText).lFont(.strong).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true).padding(.top, 10)
            }
        }
    }

    private var foundText: String {
        let amount: String = T("scan.found", Fmt.size(store.finds))
        return amount + ", " + TCount("series.count", store.finds.count)
    }

    private func found(_ report: LibraryReport) -> some View {
        let singles: [AreaKind] = [.oldScreenshots, .expired].filter { !report.photos($0).isEmpty }
        let isShort: Bool = LStyle.isShortScreen && !isLarge
        return VStack(alignment: .leading, spacing: isShort ? 12 : 18) {
            BoldFields(report: report, amounts: StartView.amounts(report)) { viewing = $0 }
            ForEach(singles) { area in strip(area, report) }
        }
        .padding(.top, isShort ? 12 : 18)
        .accessibilityIdentifier("scan.found")
    }

    /// Einzelne Funde ohne Gruppe: nur die Bilder, ohne Zeichen.
    private func strip(_ area: AreaKind, _ report: LibraryReport) -> some View {
        let most: Int = isLarge ? 3 : 5
        let items: [LibItem] = Array(report.photos(area).prefix(most))
        return VStack(alignment: .leading, spacing: 6) {
            PictureFieldHead(title: area.name(isClear: true), value: Fmt.size(report.sum(area)))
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
    /// Zeigt ein Bild groß.
    let onView: (LibItem) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let areas: [AreaKind] = BoldStart.fields(report)
        let isLarge: Bool = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 20)) : AnyLayout(HStackLayout(alignment: .top, spacing: 14))
        if !areas.isEmpty {
            layout {
                ForEach(areas) { area in pictures(area, isAlone: areas.count == 1 && !isLarge) }
            }
        }
    }

    private func value(_ area: AreaKind) -> String { Fmt.size(amounts[area] ?? report.sum(area)) }

    private func pictures(_ area: AreaKind, isAlone: Bool) -> some View {
        let isLarge: Bool = typeSize.isAccessibilitySize
        let screen: CGFloat = UIScreen.main.bounds.height
        let perRow: Int = isAlone ? 2 : 1
        let most: Int = BoldStart.rows(large: isLarge, screen: screen) * perRow
        return PictureField(area: area, value: value(area), groups: PictureGroup.all(area, report, most: most), perRow: perRow,
                            height: BoldStart.tileHeight(large: isLarge, screen: screen), onView: onView)
    }
}
