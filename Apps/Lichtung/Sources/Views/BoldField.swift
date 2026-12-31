import PhotoCore
import SwiftUI
import UIKit

// Neue Gestaltung (`LookVariant.bold`): ein großes Bildfeld aus den eigenen Fotos ersetzt Balken und Liste. Die zwei größten Bereiche sind
// Blöcke mit Namen und Betrag auf dem Bild, die übrigen ein Streifen darunter mit Namen und Betrag unter den Bildern.

/// Teilung des Bildfelds. Reine Rechnung (getestet).
enum SaldoLayout {
    static let gap: CGFloat = 4
    /// Kein Stück des Streifens ist schmaler oder flacher: So bleibt auch der kleinste Bereich zu sehen und zu treffen.
    static let touch: CGFloat = 44

    /// Breiten der Blöcke nach Speicherplatz. Keiner wird schmaler als sein Name; dafür gibt der andere ab.
    static func widths(_ bytes: [Int64], length: CGFloat, minima: [CGFloat]) -> [CGFloat] {
        guard bytes.count == 2, minima.count == 2 else { return bytes.isEmpty ? [] : [length] }
        let room: CGFloat = length - gap
        let whole: Double = Double(max(1, bytes[0] + bytes[1]))
        let share: CGFloat = room * CGFloat(Double(bytes[0]) / whole)
        let first: CGFloat = min(max(share, minima[0]), room - minima[1]).rounded()
        return [first, room - first]
    }

    /// Höhe des Streifens nach Speicherplatz, nie höher als gut zwei Fünftel des Felds.
    static func stripHeight(blocks: Int64, strip: Int64, height: CGFloat) -> CGFloat {
        guard strip > 0 else { return 0 }
        let least: CGFloat = height < 310 ? touch : 56
        let share: CGFloat = height * CGFloat(Double(strip) / Double(max(1, blocks + strip)))
        return min(max(share, least), height * 0.42).rounded()
    }

    /// Rechtecke der Blöcke und der Stücke im Streifen. Zusammen füllen sie das Feld, dazwischen überall dieselbe Lücke.
    static func frames(blocks: [Int64], strip: [Int64], in size: CGSize, minima: [CGFloat]) -> (blocks: [CGRect], strip: [CGRect]) {
        let low: CGFloat = stripHeight(blocks: blocks.reduce(0, +), strip: strip.reduce(0, +), height: size.height)
        let high: CGFloat = low > 0 ? size.height - low - gap : size.height
        var top: [CGRect] = []
        var x: CGFloat = 0
        for width in widths(blocks, length: size.width, minima: minima) {
            top.append(CGRect(x: x, y: 0, width: width, height: high))
            x += width + gap
        }
        guard low > 0 else { return (top, []) }
        var bottom: [CGRect] = []
        x = 0
        for slot in SpaceLayout.split(strip.map { Double($0) }, length: size.width + gap, minimum: touch + gap) {
            bottom.append(CGRect(x: x, y: high + gap, width: slot - gap, height: low))
            x += slot
        }
        return (top, bottom)
    }

    /// Bilder eines Blocks: eines groß, darunter eine Reihe kleiner. In flachen Blöcken steht nur das große.
    static func blockTiles(_ count: Int, in size: CGSize) -> [CGRect] {
        guard count > 0 else { return [] }
        let small: CGFloat = (size.height * 0.3).rounded()
        guard count > 1, small >= touch else { return [CGRect(origin: .zero, size: size)] }
        let big: CGFloat = size.height - small - gap
        let most: Int = size.width > 240 ? 4 : 2
        let row: Int = min(count - 1, most)
        let side: CGFloat = (size.width - gap * CGFloat(row - 1)) / CGFloat(row)
        let below: [CGRect] = (0..<row).map { i in
            CGRect(x: CGFloat(i) * (side + gap), y: big + gap, width: side, height: small)
        }
        return [CGRect(x: 0, y: 0, width: size.width, height: big)] + below
    }

    /// Bilder in einem Stück des Streifens: gleich breit, ungefähr quadratisch, höchstens sieben.
    static func stripTiles(_ count: Int, in size: CGSize) -> [CGRect] {
        guard count > 0 else { return [] }
        let ideal: CGFloat = max(touch, size.height * 0.95)
        let fitting: Int = Int(((size.width + gap) / (ideal + gap)).rounded())
        let row: Int = min(count, min(7, max(1, fitting)))
        let side: CGFloat = (size.width - gap * CGFloat(row - 1)) / CGFloat(row)
        return (0..<row).map { i in CGRect(x: CGFloat(i) * (side + gap), y: 0, width: side, height: size.height) }
    }

    /// Kleinste Höhe des Felds: Darunter wären die Motive nicht mehr zu erkennen.
    static let least: CGFloat = 270

    /// Höhe des Felds aus dem Platz, den die Seite wirklich hat. Passt alles, füllt es den Rest. Sonst endet `after` (die großen Videos) genau am
    /// unteren Rand, und was danach kommt, beginnt erst beim Rollen: Keine Zeile steht halb da.
    static func height(page: CGFloat, head: CGFloat, after: CGFloat, tail: CGFloat, width: CGFloat) -> CGFloat {
        let most: CGFloat = max(least, width * 1.15)
        guard page > 0 else { return least }
        let all: CGFloat = page - head - after - tail - 16
        if all >= least { return min(all, most).rounded(.down) }
        let room: CGFloat = page - head - after - 2
        return min(max(room, least), most).rounded(.down)
    }
}

/// Welcher Bereich wo steht.
struct SaldoPlan: Equatable {
    let blocks: [AreaKind]
    let strip: [AreaKind]
    /// Untereinander statt nebeneinander: größte Schrift, oder die Namen passen nicht in zwei Blöcke.
    let stacks: Bool

    var areas: [AreaKind] { blocks + strip }

    /// Die Bereiche der großen Zahl mit Betrag, der größte zuerst. Gibt es nur große Videos, zeigt das Feld sie.
    @MainActor static func areas(_ report: LibraryReport) -> [AreaKind] {
        let found: [AreaKind] = StartView.rows(report).filter { report.bytes($0) > 0 }
        if found.isEmpty, report.bytes(.videos) > 0 { return [.videos] }
        return found
    }

    /// `minima` = Breite, die jeder der ersten zwei Namen braucht.
    static func make(_ areas: [AreaKind], width: CGFloat, minima: [CGFloat], isLarge: Bool) -> SaldoPlan {
        let blocks: [AreaKind] = Array(areas.prefix(2))
        let needed: CGFloat = minima.prefix(2).reduce(0, +) + SaldoLayout.gap * CGFloat(max(0, blocks.count - 1))
        return SaldoPlan(blocks: blocks, strip: Array(areas.dropFirst(2)), stacks: isLarge || needed > width)
    }
}

/// Bilder eines Bereichs mit ihren Zeichen.
enum SaldoPictures {
    /// Serien und Duplikate: eine echte Gruppe, zuerst das Bild, das bleibt. Abgelaufenes: was die App vorschlägt. Alte Screenshots und Videos
    /// tragen kein Zeichen, dort wählt man selbst.
    static func block(_ area: AreaKind, _ report: LibraryReport) -> [NextPicture.Part] {
        groups(area, report, most: 20).first.map { parts($0) } ?? singles(area, report)
    }

    /// Im schmalen Streifen: die Gruppen nacheinander. Die kleinen Screenshots bleiben ohne Zeichen, es würde sie verdecken.
    static func strip(_ area: AreaKind, _ report: LibraryReport) -> [NextPicture.Part] {
        let found: [NextPicture.Part] = groups(area, report, most: 20).flatMap { parts($0) }
        if !found.isEmpty { return Array(found.prefix(7)) }
        return singles(area, report).map { NextPicture.Part(item: $0.item) }
    }

    private static func groups(_ area: AreaKind, _ report: LibraryReport, most: Int) -> [PictureGroup] {
        let first: [PictureGroup] = PictureGroup.all(area, report, most: most)
        // Sind die größten Gruppen alle verschont, liegt der Fund weiter hinten.
        return first.isEmpty ? PictureGroup.all(area, report, most: Int.max) : first
    }

    private static func parts(_ group: PictureGroup) -> [NextPicture.Part] {
        let away: [NextPicture.Part] = group.goes.prefix(4).map { NextPicture.Part(item: $0, sign: .goes) }
        return [NextPicture.Part(item: group.stays, sign: .stays)] + away
    }

    private static func singles(_ area: AreaKind, _ report: LibraryReport) -> [NextPicture.Part] {
        let sign: Sign.Kind? = area == .expired ? .goes : nil
        return report.candidates(area).prefix(7).map { NextPicture.Part(item: $0, sign: sign) }
    }
}

/// Was ein Tipp ins Bildfeld tut: den Bereich öffnen oder, solange die Durchsicht läuft, nur das Bild groß zeigen.
enum SaldoTap {
    case open((AreaKind) -> Void)
    case view((LibItem) -> Void)
}

/// Das Bildfeld.
struct SaldoField: View {
    let plan: SaldoPlan
    let report: LibraryReport
    let values: [AreaKind: String]
    let size: CGSize
    let minima: [CGFloat]
    /// Größe der Namen auf den Bildern.
    let titleSize: CGFloat
    let tap: SaldoTap

    var body: some View {
        if plan.stacks { stacked } else { field }
    }

    /// Breite, die ein Name auf dem Bild braucht: sein längstes Wort mit Pfeil und Rand. So bricht nie ein Wort in sich um.
    static func nameWidth(_ title: String, size: CGFloat) -> CGFloat {
        let font: UIFont = UIFont(name: LType.strong, size: size) ?? .systemFont(ofSize: size, weight: .semibold)
        let widths: [CGFloat] = title.split(separator: " ").map { word in
            (String(word) as NSString).size(withAttributes: [.font: font]).width
        }
        let longest: CGFloat = widths.max() ?? 0
        return max(118, (longest * 1.06 + size + 24).rounded(.up))
    }

    // MARK: Nebeneinander

    private var field: some View {
        let frames = SaldoLayout.frames(blocks: plan.blocks.map { report.bytes($0) }, strip: plan.strip.map { report.bytes($0) },
                                        in: size, minima: minima)
        return ZStack(alignment: .topLeading) {
            ForEach(Array(zip(plan.blocks, frames.blocks)), id: \.0) { area, rect in
                block(area, rect).offset(x: rect.minX, y: rect.minY)
            }
            ForEach(Array(zip(plan.strip, frames.strip)), id: \.0) { area, rect in
                strip(area, rect).offset(x: rect.minX, y: rect.minY)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    @ViewBuilder private func block(_ area: AreaKind, _ rect: CGRect) -> some View {
        let parts: [NextPicture.Part] = SaldoPictures.block(area, report)
        let tiles: [CGRect] = SaldoLayout.blockTiles(parts.count, in: rect.size)
        switch tap {
        case .open(let open):
            Button { open(area) } label: {
                pictures(area, parts, tiles, in: rect, isBlock: true).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(label(area))
            .accessibilityHint(AreaText.detail(area, report))
            .accessibilityIdentifier("start.area.\(area.rawValue)")
        case .view:
            pictures(area, parts, tiles, in: rect, isBlock: true)
        }
    }

    /// Name und Betrag stehen unter dem Streifen (`SaldoCaptions`) und führen zum selben Ziel; vorgelesen werden nur sie.
    @ViewBuilder private func strip(_ area: AreaKind, _ rect: CGRect) -> some View {
        let parts: [NextPicture.Part] = SaldoPictures.strip(area, report)
        let tiles: [CGRect] = SaldoLayout.stripTiles(parts.count, in: rect.size)
        switch tap {
        case .open(let open):
            Button { open(area) } label: {
                pictures(area, parts, tiles, in: rect, isBlock: false).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHidden(true)
        case .view:
            pictures(area, parts, tiles, in: rect, isBlock: false)
        }
    }

    private func pictures(_ area: AreaKind, _ parts: [NextPicture.Part], _ tiles: [CGRect], in rect: CGRect, isBlock: Bool) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(tiles.indices, id: \.self) { i in
                let isNamed: Bool = isBlock && i == 0
                let place: CGRect = tiles[i].offsetBy(dx: rect.minX, dy: rect.minY)
                tappable(parts[i]) { picture(parts[i], place, name: isNamed ? area : nil) }
                    .frame(width: tiles[i].width, height: tiles[i].height)
                    .offset(x: tiles[i].minX, y: tiles[i].minY)
            }
        }
        .frame(width: rect.width, height: rect.height, alignment: .topLeading)
    }

    /// Während der Durchsicht ist jedes Bild ein eigener Knopf.
    @ViewBuilder private func tappable<Content: View>(_ part: NextPicture.Part, @ViewBuilder content: () -> Content) -> some View {
        if case .view(let view) = tap {
            Button { view(part.item) } label: { content().contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .accessibilityLabel(pictureLabel(part))
                .accessibilityHint(T("viewer.open"))
        } else {
            content()
        }
    }

    private func picture(_ part: NextPicture.Part, _ place: CGRect, name: AreaKind?) -> some View {
        let radii: RectangleCornerRadii = SpaceField.corners(place, in: CGRect(origin: .zero, size: size))
        return Tile(item: part.item, corners: radii)
            .overlay { if part.item.isVideo { PlayMark(size: 24) } }
            .overlay(alignment: .bottom) { if let name { caption(name) } }
            .clipShape(UnevenRoundedRectangle(cornerRadii: radii, style: .continuous))
            .verdict(sign(part), size: name == nil ? 24 : 28)
    }

    /// Solange die Durchsicht läuft, trägt nur das bleibende Bild ein Zeichen: Gelöscht wird erst danach.
    private func sign(_ part: NextPicture.Part) -> Sign.Kind? {
        if case .view = tap { return part.sign == .stays ? .stays : nil }
        return part.sign
    }

    /// Weiße Schrift auf dunklem Verlauf. Er ist schon unter der ersten Zeile so dicht, dass sie auch auf einem weißen Screenshot zu lesen ist.
    private func caption(_ area: AreaKind) -> some View {
        let ink = Color(red: 0.04, green: 0.05, blue: 0.06)
        return VStack(spacing: 0) {
            LinearGradient(colors: [ink.opacity(0), ink.opacity(0.62)], startPoint: .top, endPoint: .bottom).frame(height: 36)
            VStack(alignment: .leading, spacing: 0) {
                name(area).lineLimit(2).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                Text(values[area] ?? "").lFont(.body).lineLimit(1).minimumScaleFactor(0.7)
            }
            .foregroundStyle(Color.white)
            .padding(.horizontal, 11)
            .padding(.bottom, 9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(LinearGradient(colors: [ink.opacity(0.62), ink.opacity(0.82)], startPoint: .top, endPoint: .bottom))
        }
        .allowsHitTesting(false)
    }

    private func name(_ area: AreaKind) -> Text {
        let title: Text = Text(area.title).font(.custom(LType.strong, fixedSize: titleSize))
        guard case .open = tap else { return title }
        // Der Pfeil hängt mit festem Leerzeichen am letzten Wort.
        let arrow: Text = Text(Image(systemName: "chevron.right")).font(.system(size: titleSize * 0.66, weight: .semibold))
        return title + Text(verbatim: "\u{00A0}") + arrow
    }

    // MARK: Untereinander

    private var stacked: some View {
        VStack(alignment: .leading, spacing: 22) {
            ForEach(plan.areas) { area in stackedArea(area, height: plan.strip.contains(area) ? 100 : 150) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private func stackedArea(_ area: AreaKind, height: CGFloat) -> some View {
        let parts: [NextPicture.Part] = Array(SaldoPictures.block(area, report).prefix(3))
        switch tap {
        case .open(let open):
            Button { open(area) } label: {
                VStack(alignment: .leading, spacing: 10) {
                    NextPicture(parts: parts, height: height)
                    SaldoName(title: area.title, value: values[area] ?? "", opens: true, wraps: true)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(label(area))
            .accessibilityHint(AreaText.detail(area, report))
            .accessibilityIdentifier("start.area.\(area.rawValue)")
        case .view:
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: SaldoLayout.gap) {
                    ForEach(parts) { part in
                        tappable(part) { Tile(item: part.item).verdict(sign(part), size: 26) }
                    }
                }
                .frame(height: height)
                SaldoName(title: area.title, value: values[area] ?? "", opens: false, wraps: true)
            }
        }
    }

    // MARK: Vorlesen

    private func label(_ area: AreaKind) -> String {
        var parts: [String] = [area.title, values[area] ?? ""]
        if area != .videos { parts.append(TCount("series.count", report.photos(area).count)) }
        return parts.joined(separator: ", ")
    }

    private func pictureLabel(_ part: NextPicture.Part) -> String {
        var parts: [String] = []
        if let date = part.item.date { parts.append(Fmt.day(date)) }
        parts.append(Fmt.size(part.item))
        if part.sign == .stays { parts.append(T("start.stays")) }
        return parts.joined(separator: ", ")
    }
}

/// Name mit Pfeil, darunter der Betrag.
struct SaldoName: View {
    let title: String
    let value: String
    var opens = true
    var isTrailing = false
    /// In großer Schrift darf der Name umbrechen.
    var wraps = false

    var body: some View {
        VStack(alignment: isTrailing ? .trailing : .leading, spacing: 0) {
            HStack(spacing: 6) {
                Text(title).lFont(.strong).foregroundStyle(LStyle.fg)
                if opens { Chevron() }
            }
            Text(value).lFont(.body).foregroundStyle(LStyle.mute)
        }
        .lineLimit(wraps ? nil : 1)
        .multilineTextAlignment(isTrailing ? .trailing : .leading)
        .fixedSize(horizontal: !wraps, vertical: true)
        .frame(minHeight: SaldoLayout.touch)
        .contentShape(Rectangle())
    }
}

/// Namen und Beträge unter dem Streifen: der erste links, der zweite rechts. Passen sie nicht nebeneinander, stehen sie untereinander. So ist
/// auch ein Bereich zu lesen, dessen Stück im Streifen schmaler ist als sein Name.
struct SaldoCaptions: View {
    let areas: [AreaKind]
    let report: LibraryReport
    let values: [AreaKind: String]
    let tap: SaldoTap

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(areas.indices, id: \.self) { i in
                    if i > 0 { Spacer(minLength: 16) }
                    entry(areas[i], isTrailing: i > 0)
                }
                if areas.count == 1 { Spacer(minLength: 0) }
            }
            VStack(alignment: .leading, spacing: 4) {
                ForEach(areas) { entry($0, isTrailing: false) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private func entry(_ area: AreaKind, isTrailing: Bool) -> some View {
        let value: String = values[area] ?? ""
        switch tap {
        case .open(let open):
            Button { open(area) } label: { SaldoName(title: area.title, value: value, isTrailing: isTrailing) }
                .buttonStyle(.plain)
                .accessibilityLabel([area.title, value, TCount("series.count", report.photos(area).count)].joined(separator: ", "))
                .accessibilityHint(AreaText.detail(area, report))
                .accessibilityIdentifier("start.area.\(area.rawValue)")
        case .view:
            SaldoName(title: area.title, value: value, opens: false, isTrailing: isTrailing)
                .accessibilityElement(children: .combine)
        }
    }
}

/// Eine Seite um das Bildfeld: `head` darüber, `after` direkt darunter, `tail` ganz unten. Das Feld bekommt den Platz, den die anderen lassen.
struct SaldoPage<Head: View, After: View, Tail: View>: View {
    let report: LibraryReport
    let tap: SaldoTap
    @ViewBuilder let head: () -> Head
    @ViewBuilder let after: () -> After
    @ViewBuilder let tail: () -> Tail
    @Environment(\.pageHeight) private var pageHeight
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .title) private var titleSize: CGFloat = 20
    @State private var headHeight: CGFloat = 0
    @State private var afterHeight: CGFloat = 0
    @State private var tailHeight: CGFloat = 0

    var body: some View {
        let width: CGFloat = UIScreen.main.bounds.width - 2 * LStyle.gutter
        let areas: [AreaKind] = SaldoPlan.areas(report)
        let minima: [CGFloat] = areas.prefix(2).map { SaldoField.nameWidth($0.title, size: titleSize) }
        let plan = SaldoPlan.make(areas, width: width, minima: minima, isLarge: typeSize.isAccessibilitySize)
        let height: CGFloat = SaldoLayout.height(page: pageHeight, head: headHeight, after: afterHeight, tail: tailHeight, width: width)
        let values: [AreaKind: String] = texts(areas)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) { head() }
                .background { HeightReader { headHeight = $0 } }
            if !areas.isEmpty {
                SaldoField(plan: plan, report: report, values: values, size: CGSize(width: width, height: height), minima: minima,
                           titleSize: titleSize, tap: tap)
            }
            VStack(alignment: .leading, spacing: 0) {
                if !plan.strip.isEmpty, !plan.stacks {
                    SaldoCaptions(areas: plan.strip, report: report, values: values, tap: tap).padding(.top, LStyle.isShortScreen ? 5 : 8)
                }
                after()
            }
            .background { HeightReader { afterHeight = $0 } }
            VStack(alignment: .leading, spacing: 0) { tail() }
                .background { HeightReader { tailHeight = $0 } }
        }
    }

    /// Beträge, die zusammengezählt genau die große Zahl ergeben.
    private func texts(_ areas: [AreaKind]) -> [AreaKind: String] {
        let amounts: [AreaKind: ByteSum] = StartView.amounts(report)
        var result: [AreaKind: String] = [:]
        for area in areas { result[area] = Fmt.size(amounts[area] ?? report.sum(area)) }
        return result
    }
}
