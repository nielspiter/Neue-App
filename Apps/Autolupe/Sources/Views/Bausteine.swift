import SwiftUI
import UIKit
import PhotoCore

// Kleine Bausteine, die mehrere Bildschirme teilen: große Zahlen, Kapsel-Schalter, Zeilen mit Pfeil, Fund-Zeile,
// Foto mit Ring auf der Fundstelle, Fortschrittslinie.

// MARK: - Feste Größen, die mit der Systemschrift mitwachsen

private struct ScaledSize: ViewModifier {
    @ScaledMetric private var size: CGFloat
    let weight: Font.Weight

    init(size: CGFloat, weight: Font.Weight, relativeTo style: Font.TextStyle) {
        _size = ScaledMetric(wrappedValue: size, relativeTo: style)
        self.weight = weight
    }

    func body(content: Content) -> some View {
        content.font(.system(size: size, weight: weight).monospacedDigit())
    }
}

extension View {
    /// Systemschrift in genauer Größe (Titel 32, Betrag 46), wächst mit der eingestellten Schriftgröße bis etwa zum 1,4-Fachen.
    func lupeSize(_ size: CGFloat, _ weight: Font.Weight, relativeTo style: Font.TextStyle = .largeTitle) -> some View {
        modifier(ScaledSize(size: size, weight: weight, relativeTo: style))
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

/// Seitentitel und Urteil: der wichtigste Satz einer Seite.
struct TitleText: View {
    let text: String
    var size: CGFloat = 32

    var body: some View {
        Text(text)
            .lupeSize(size, .semibold)
            .tracking(-0.6)
            .foregroundStyle(Lupe.fg)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Große Spanne „450–850 €“ mit einer ruhigen Zeile darunter.
struct AmountBlock: View {
    let text: String
    let caption: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(text)
                .lupeSize(46, .regular)
                .tracking(-1.4)
                .foregroundStyle(Lupe.fg)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            if let caption {
                Text(caption).font(.body).foregroundStyle(Lupe.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Schalter, Zeilen, Linien

/// Kapsel-Schalter: 44 pt hoch, heller Grund, Auswahl weiß.
struct LupeSwitch: View {
    struct Item: Identifiable {
        let id: String
        let title: String
    }

    let items: [Item]
    @Binding var selection: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Bei sehr großer Schrift untereinander: Nebeneinander wären die Wörter abgeschnitten.
        let isTall = typeSize.isAccessibilitySize
        let frame = RoundedRectangle(cornerRadius: isTall ? 20 : 12, style: .continuous)
        LupeStack(spacing: 0, stacked: .center) {
            ForEach(items) { item in
                let on = selection == item.id
                Button {
                    guard !on else { return }
                    selection = item.id
                    Haptics.tick()
                } label: {
                    Text(item.title)
                        .lupe(on ? .bodyStrong : .body)
                        .foregroundStyle(on ? Lupe.fg : Lupe.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, 14)
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background {
                            if on { RoundedRectangle(cornerRadius: isTall ? 17 : 9, style: .continuous).fill(Lupe.bg).shadow(color: .black.opacity(0.10), radius: 2, y: 1) }
                        }
                        // Antippbar auch im Rand darum: zusammen 44 pt, sichtbar bleibt es schlank.
                        .contentShape(Rectangle().inset(by: -3))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(3)
        .frame(minHeight: 44)
        .background(Lupe.soft, in: frame)
    }
}

/// Eine Zeile, die weiterführt: Titel links, Wert rechts, Pfeil.
struct LinkRow: View {
    let title: String
    var value: String?
    var height: CGFloat = 52
    /// Nummer des Funds am Auto.
    var number: Int?
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            HStack(spacing: 10) {
                if let number { FindingNumber(number: number) }
                LupeStack(spacing: 4) {
                    Text(title).font(.body).foregroundStyle(Lupe.fg)
                        .multilineTextAlignment(.leading)
                    LupeSpacer()
                    if let value {
                        Text(value).font(.body.monospacedDigit()).foregroundStyle(Lupe.mute)
                            .lineLimit(1).minimumScaleFactor(0.8)
                    }
                }
                Glyph(kind: .chevron, size: 12).foregroundStyle(Lupe.mute)
            }
            .frame(minHeight: height)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}

/// Fortschrittslinie, 4 pt.
struct ProgressLine: View {
    let done: Int
    let total: Int

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Lupe.soft)
                if done > 0 {
                    Capsule().fill(Lupe.btn)
                        .frame(width: max(4, proxy.size.width * CGFloat(done) / CGFloat(max(total, 1))))
                }
            }
        }
        .frame(height: 4)
        .accessibilityHidden(true)
    }
}

/// Runder Knopf mit Zeichen, 44 pt.
struct RoundIconButton: View {
    let glyph: GlyphKind
    let label: String
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            Glyph(kind: glyph, size: 20)
                .foregroundStyle(Lupe.fg)
                .frame(width: 44, height: 44)
                .background(Lupe.soft, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Knopf nur aus Text, als zweite Wahl unter dem Hauptknopf.
struct QuietButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(Lupe.fg)
            .multilineTextAlignment(.center)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

// MARK: - Fund

/// Ein Fund als Zeile: rundes Foto, Name, was der Betrag bezahlt, Betrag. Bei großer Schrift alles untereinander.
struct FindingRow: View {
    let finding: Finding
    let image: UIImage?
    /// Auto mit dem Punkt dieses Funds; nur bei sehr großer Schrift, wo kein großes Auto über der Liste steht.
    var place: ParkedCar?
    /// `false`, wenn derselbe Betrag gleich darunter groß steht.
    var showsAmount = true
    let onTap: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button {
            Haptics.tick()
            onTap()
        } label: {
            Group {
                if typeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 20) {
                            LensView(image: image, spot: finding.spot, size: 96, isSmall: true, zoom: finding.lensZoom)
                            if let place { place.frame(width: place.height * CarPlace.aspect + 12) }
                        }
                        words
                    }
                    .padding(.vertical, 16)
                } else {
                    HStack(spacing: 14) {
                        LensView(image: image, spot: finding.spot, size: 68, isSmall: true, zoom: finding.lensZoom)
                        words
                        Spacer(minLength: 0)
                        Glyph(kind: .chevron, size: 14).foregroundStyle(Lupe.mute)
                    }
                    .padding(.vertical, 6)
                    .frame(minHeight: 88)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(finding.title).font(.body.weight(.semibold))
            if !finding.subline.isEmpty { Text(finding.subline).font(.subheadline).foregroundStyle(Lupe.mute) }
            if showsAmount { Text(finding.amountText).font(.body.weight(.semibold).monospacedDigit()) }
            // Unsicheres ist schon in der Liste zu erkennen, nicht erst nach dem Antippen.
            if let doubt = finding.listDoubt { Text(doubt).font(.subheadline).foregroundStyle(Lupe.mute) }
        }
        .foregroundStyle(Lupe.fg)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

extension Finding {
    /// Betrag; ohne Abschlag die Schwere in Worten.
    var amountText: String {
        if dismissed { return T("finding.dismissed") }
        return discountHigh > 0 ? Fmt.euroRange(discountLow, discountHigh) : T(severity.titleKey)
    }

    /// Kurzer Name am Bild: „Delle“, „Kratzer“, „Reifen“.
    var kindTitle: String { T("kind.\(Finding.kinds.contains(kind) ? kind : "other")") }

    /// Arten aus dem Rezept der Auswertung.
    static let kinds = ["paint", "panel_gap", "dent", "scratch", "rust", "crack", "glass", "light", "tire", "brake", "leak", "warning_light",
                        "interior_wear", "odometer", "structure", "other"]

    /// Zweite Zeile im Bericht: beim Reifen immer der Hinweis zum Nachmessen, sonst was der Betrag bezahlt, sonst die Begründung.
    var subline: String {
        if kind == "tire" { return [T("tread.check"), work].compactMap { $0 }.joined(separator: " ") }
        return work ?? reason
    }

    /// „Unsicher“ für die Zeile in der Liste; sonst `nil`. Ein verworfener Fund braucht den Zusatz nicht.
    var listDoubt: String? { confidence == .low && !dismissed ? confidence.title : nil }

    /// „Station 2 · recht sicher“. Der Ort steht im Titel; der Name der Station nennt manchmal ein anderes Bauteil.
    var placeText: String {
        let sure = confidence.title
        return T("report.station", station.number) + " · " + sure.prefix(1).lowercased() + sure.dropFirst()
    }

    /// Vergrößerung im runden Foto: Ein Reifen braucht seine Ränder, sonst sieht man nur Gummi.
    var lensZoom: CGFloat { kind == "tire" ? 2 : 3 }
}

// MARK: - Foto mit Fundstelle

/// Ausschnitt eines Fotos für eine feste Fläche, so geschoben, dass die Fundstelle sichtbar bleibt. Reine Rechnung (getestet).
enum SpotCrop {
    /// Lage des ganzen, flächendeckend vergrößerten Bildes in der Fläche. `zoom`: noch näher heran; `lift`: so weit über der Mitte steht die Stelle.
    static func imageRect(image: CGSize, box: CGSize, spot: CGPoint?, zoom: CGFloat = 1, lift: CGFloat = 0) -> CGRect {
        guard image.width > 0, image.height > 0, box.width > 0, box.height > 0 else { return CGRect(origin: .zero, size: box) }
        let scale: CGFloat = max(box.width / image.width, box.height / image.height) * max(zoom, 1)
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        let focus = spot ?? CGPoint(x: 0.5, y: 0.5)
        func offset(_ box: CGFloat, _ full: CGFloat, _ at: CGFloat, _ lift: CGFloat) -> CGFloat { min(0, max(box - full, box / 2 - lift - at * full)) }
        return CGRect(x: offset(box.width, size.width, focus.x, 0), y: offset(box.height, size.height, focus.y, lift),
                      width: size.width, height: size.height)
    }

    /// Mitte des Rings; am Rand so weit hereingerückt, dass der Ring ganz zu sehen ist.
    static func ringCenter(imageRect rect: CGRect, box: CGSize, spot: CGPoint, ring: CGFloat) -> CGPoint {
        let half = ring / 2 + 4
        func clamp(_ v: CGFloat, _ limit: CGFloat) -> CGFloat { min(max(v, half), max(half, limit - half)) }
        return CGPoint(x: clamp(rect.minX + spot.x * rect.width, box.width), y: clamp(rect.minY + spot.y * rect.height, box.height))
    }
}

extension SpotCrop {
    /// Linke obere Ecke eines Schilds neben dem Ring. Zuerst zum näheren Bildrand hin, denn ein Schaden läuft eher zur Mitte; dann
    /// gegenüber, darunter, darüber. Das Schild liegt auf keinem Ring; nur wenn nirgends Platz ist, bleibt es unten im Bild.
    static func tagOrigin(ring center: CGPoint, others: [CGPoint], diameter: CGFloat, tag: CGSize, box: CGSize) -> CGPoint {
        let gap: CGFloat = diameter / 2 + 6
        let left = CGPoint(x: center.x - gap - tag.width, y: center.y - tag.height / 2)
        let right = CGPoint(x: center.x + gap, y: center.y - tag.height / 2)
        let below = CGPoint(x: center.x - tag.width / 2, y: center.y + gap)
        let above = CGPoint(x: center.x - tag.width / 2, y: center.y - gap - tag.height)
        let sides: [CGPoint] = center.x <= box.width / 2 ? [left, right] : [right, left]
        let inside = CGRect(origin: .zero, size: box).insetBy(dx: 4, dy: 4)
        let rings: [CGRect] = others.map { CGRect(x: $0.x - diameter / 2, y: $0.y - diameter / 2, width: diameter, height: diameter) }
        for origin in sides + [below, above] {
            let rect = CGRect(origin: origin, size: tag)
            if inside.contains(rect), !rings.contains(where: { $0.intersects(rect) }) { return origin }
        }
        return CGPoint(x: min(max(below.x, 4), max(4, box.width - tag.width - 4)), y: max(4, box.height - tag.height - 4))
    }
}

/// Foto über die volle Breite. Alle Funde darauf sind eingekreist: der gewählte dick und rot, die anderen dünn und weiß.
struct SpotPhoto: View {
    struct Mark: Identifiable {
        let id: UUID
        let spot: CGPoint
        let title: String
        let price: String?
    }

    @Environment(\.dynamicTypeSize) private var typeSize
    let image: UIImage
    var marks: [Mark] = []
    var selected: UUID?
    var onSelect: ((UUID) -> Void)?
    static let ring: CGFloat = 112

    /// Mitte aller Stellen, damit der Ausschnitt möglichst jede zeigt.
    static func focus(_ marks: [Mark]) -> CGPoint? {
        guard !marks.isEmpty else { return nil }
        let n = CGFloat(marks.count)
        return CGPoint(x: marks.map(\.spot.x).reduce(0, +) / n, y: marks.map(\.spot.y).reduce(0, +) / n)
    }

    var body: some View {
        GeometryReader { proxy in
            let rect = SpotCrop.imageRect(image: image.size, box: proxy.size, spot: Self.focus(marks))
            ZStack(alignment: .topLeading) {
                Image(uiImage: image)
                    .resizable()
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
                    .accessibilityLabel(T(marks.isEmpty ? "a11y.photo" : "a11y.photo.spot"))
                    .accessibilityAddTraits(.isImage)
                // Der gewählte Fund zuletzt, damit sein Ring oben liegt.
                ForEach(marks.filter { $0.id != selected } + marks.filter { $0.id == selected }) { mark in
                    ring(mark)
                        .position(center(mark, rect, proxy.size))
                }
                // Bei sehr großer Schrift hätte das Schild neben Ring und Schaden keinen Platz; der Betrag steht gleich unter dem Foto.
                if !typeSize.isAccessibilitySize {
                    ForEach(marks) { mark in
                        if let price = mark.price {
                            priceTag(price, ring: center(mark, rect, proxy.size),
                                others: marks.filter { $0.id != mark.id }.map { center($0, rect, proxy.size) }, box: proxy.size)
                        }
                    }
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
            .clipped()
        }
    }

    private func center(_ mark: Mark, _ rect: CGRect, _ box: CGSize) -> CGPoint {
        SpotCrop.ringCenter(imageRect: rect, box: box, spot: mark.spot, ring: Self.ring)
    }

    /// Betrag neben dem Ring, auf dem Foto immer dunkel auf Weiß. Vorgelesen wird er am Ring.
    private func priceTag(_ price: String, ring: CGPoint, others: [CGPoint], box: CGSize) -> some View {
        let diameter = Self.ring
        return PriceTag(text: price)
            .environment(\.colorScheme, .light)
            .alignmentGuide(.leading) { size in
                -SpotCrop.tagOrigin(ring: ring, others: others, diameter: diameter, tag: CGSize(width: size.width, height: size.height), box: box).x
            }
            .alignmentGuide(.top) { size in
                -SpotCrop.tagOrigin(ring: ring, others: others, diameter: diameter, tag: CGSize(width: size.width, height: size.height), box: box).y
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func ring(_ mark: Mark) -> some View {
        let isOn = mark.id == selected
        return Button {
            Haptics.tick()
            onSelect?(mark.id)
        } label: {
            ZStack {
                Circle().strokeBorder(isOn ? Color.white : Color.black.opacity(0.35), lineWidth: isOn ? 8 : 4)
                Circle().strokeBorder(isOn ? LupeHex(Lupe.pinHex.light).color : Color.white, lineWidth: isOn ? 4 : 2)
                    .padding(isOn ? 2 : 1)
            }
            .frame(width: Self.ring, height: Self.ring)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .allowsHitTesting(onSelect != nil)
        .accessibilityLabel([mark.title, mark.price].compactMap { $0 }.joined(separator: ", "))
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// Kleine Marke „Beispiel“ für alles, was nicht aus echten Fotos stammt.
struct SampleTag: View {
    var body: some View {
        Text(T("demo.tag")).lupe(.noteStrong)
            .foregroundStyle(Color.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Color.black.opacity(0.62), in: Capsule())
    }
}

/// Schließen in der Kopfzeile eines Blatts: überall dasselbe Kreuz, immer links; das Wort wird nur vorgelesen.
struct SheetCloseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Glyph(kind: .close, size: 18)
                .foregroundStyle(Lupe.fg)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(T("common.close"))
    }
}

/// Schließen über einem Foto: weißer Kreis, auf jedem Bild gut zu sehen.
struct PhotoCloseButton: View {
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            Glyph(kind: .close, size: 18)
                .foregroundStyle(Color(red: 0.06, green: 0.09, blue: 0.13))
                .frame(width: 44, height: 44)
                .background(Color.white, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
    }
}

/// „Nicht weiterfahren“: gefüllte Fläche mit Achteck und Überschrift. Gelbe Hinweise sind nur eine Textzeile mit Dreieck; der
/// Unterschied bleibt so auch ohne Farbe erkennbar.
struct StopNotice: View {
    let stops: [DriveStop]

    var body: some View {
        if !stops.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                LupeStack(alignment: .firstTextBaseline, spacing: 8) {
                    Image(systemName: "exclamationmark.octagon.fill").font(.title3.weight(.bold)).accessibilityHidden(true)
                    Text(DriveStop.title(stops)).lupe(.head)
                    LupeSpacer()
                }
                ForEach(stops, id: \.self) { stop in
                    Text(stop.text).font(.body.weight(.semibold))
                    if stop.isBrakeLight { Text(T("stop.handbrake")).font(.body) }
                }
            }
            .foregroundStyle(Lupe.onAc)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(Lupe.warn, in: RoundedRectangle(cornerRadius: Lupe.radius, style: .continuous))
            .accessibilityElement(children: .combine)
        }
    }
}

/// Ein Hinweis in zwei Stufen: der erste Satz nennt, was ist, der Rest, was zu tun ist. Zusammen immer der ganze Wortlaut (getestet).
struct NoticeWords: Equatable {
    let head: String
    let rest: String?

    /// `softBreaks`: weiche Trennstellen aus den Texten nur bei sehr großer Schrift behalten.
    init(_ full: String, softBreaks: Bool = true) {
        let text: String = softBreaks ? full : full.replacingOccurrences(of: "\u{00AD}", with: "")
        guard let end = text.range(of: ". ") else {
            head = text
            rest = nil
            return
        }
        head = String(text[..<end.lowerBound]) + "."
        rest = String(text[end.upperBound...])
    }
}

/// „Nicht weiterfahren“ als Überschrift der neuen Garage: die einzige rote Fläche, groß der Titel, dann die Ursache, dann was zu tun ist.
/// Derselbe Wortlaut wie in `StopNotice`.
struct StopLead: View {
    let stops: [DriveStop]
    let isShort: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            LupeStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "exclamationmark.octagon.fill").font(.title2.weight(.bold)).accessibilityHidden(true)
                Text(DriveStop.title(stops)).lupeSize(isShort ? 27 : 31, .bold, relativeTo: .title).tracking(-0.5)
                    .accessibilityAddTraits(.isHeader)
                LupeSpacer()
            }
            ForEach(stops, id: \.self) { stop in cause(stop) }
        }
        .foregroundStyle(Lupe.onAc)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Lupe.warn, in: RoundedRectangle(cornerRadius: Lupe.radius, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func cause(_ stop: DriveStop) -> some View {
        let words = NoticeWords(stop.text, softBreaks: typeSize.isAccessibilitySize)
        return VStack(alignment: .leading, spacing: 3) {
            Text(words.head).lupe(.head)
            if let rest = words.rest { Text(rest).font(.body.weight(.medium)) }
            if stop.isBrakeLight { Text(T("stop.handbrake")).font(.body.weight(.medium)) }
        }
    }
}

/// Hinweis in der neuen Garage: Zeichen, ein kurzer fetter Satz, darunter in dunkler Schrift der Rat. Unter „Nicht weiterfahren“ steht
/// stattdessen `NoticeFold`.
struct NoticeRow: View {
    let sign: String
    let head: String
    let lines: [String]
    /// Nur ohne rote Fläche darüber: Dann ist diese Zeile das Wichtigste und ihr erster Satz rot.
    var isRed = false
    let isShort: Bool

    var body: some View {
        LupeStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: sign).font(.body.weight(.semibold)).foregroundStyle(Lupe.warn)
                .frame(minWidth: 24)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(head).lupe(.rowTitle).foregroundStyle(isRed ? Lupe.warn : Lupe.fg)
                ForEach(lines, id: \.self) { Text($0).font(isShort ? .subheadline : .body).foregroundStyle(Lupe.fg) }
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Weitere Warnung unter „Nicht weiterfahren“: eine Zeile, die „nicht fahren“ immer nennt. Ein Tipp klappt den ganzen Wortlaut auf;
/// VoiceOver liest ihn sofort.
struct NoticeFold: View {
    let short: String
    let full: String
    @State private var isOpen = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private func clean(_ text: String) -> String {
        typeSize.isAccessibilitySize ? text : text.replacingOccurrences(of: "\u{00AD}", with: "")
    }

    var body: some View {
        Button {
            Haptics.tick()
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { isOpen.toggle() }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "exclamationmark.triangle").font(.body.weight(.semibold)).foregroundStyle(Lupe.fg)
                    .frame(minWidth: 24)
                VStack(alignment: .leading, spacing: 4) {
                    Text(clean(short)).font(.body.weight(.semibold))
                    if isOpen { Text(clean(full)).font(.body) }
                }
                .foregroundStyle(Lupe.fg)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Image(systemName: isOpen ? "chevron.up" : "chevron.down").font(.caption.weight(.semibold)).foregroundStyle(Lupe.mute)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .padding(.vertical, 6)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(full)
    }
}

/// „Was jetzt zu tun ist“ bei „Nicht weiterfahren“: die Ursache mit ihrem ganzen Wortlaut, dann die Schritte der Reihe nach.
struct StopSteps: View {
    let stops: [DriveStop]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    TitleText(text: T("stop.now"), size: 28)
                    ForEach(Array(DriveStop.steps(stops).enumerated()), id: \.offset) { index, step in row(index + 1, step) }
                    StopNotice(stops: stops)
                }
                .lupeWholeWords()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Lupe.margin)
            }
            .lupeScreen()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    SheetCloseButton { dismiss() }
                }
            }
        }
    }

    private func row(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(String(number)).font(.title3.weight(.bold).monospacedDigit()).frame(minWidth: 24, alignment: .leading)
            Text(text).font(.title3).fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Lupe.fg)
        .accessibilityElement(children: .combine)
    }
}

/// Mehrere Schäden: jede Nummer vom Auto mit ihrem Namen, gut lesbar. Ein Tipp zeigt das Foto dazu. Passen die Namen nicht nebeneinander,
/// stehen sie untereinander.
struct DamageList: View {
    /// Nummer wie am Auto und Name.
    let items: [LensItem]
    let selected: UUID
    let onSelect: (UUID) -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) { entries(isOneLine: true) }
            VStack(spacing: 6) { entries(isOneLine: false) }
        }
    }

    private func entries(isOneLine: Bool) -> some View {
        ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
            entry(index + 1, item, isOneLine: isOneLine)
        }
    }

    private func entry(_ number: Int, _ item: LensItem, isOneLine: Bool) -> some View {
        let isSelected: Bool = item.id == selected
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        return Button {
            Haptics.tick()
            onSelect(item.id)
        } label: {
            HStack(spacing: 8) {
                FindingNumber(number: number)
                Text(item.name).font(.body.weight(isSelected ? .semibold : .regular)).foregroundStyle(Lupe.fg)
                    .lineLimit(isOneLine ? 1 : 2)
                    .fixedSize(horizontal: isOneLine, vertical: true)
                if !isOneLine { Spacer(minLength: 0) }
            }
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(Lupe.soft, in: shape)
            .overlay(shape.strokeBorder(isSelected ? Lupe.warn : Color.clear, lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(number), " + item.name)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Hinweis unter „Nicht weiterfahren“, der das Fahren nicht betrifft: eine Zeile, antippbar. Zu lange Namen brechen um statt abzuschneiden.
struct NoticeLink: View {
    let sign: String
    let text: String
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Weiche Trennstellen nur bei sehr großer Schrift.
    private var words: String { typeSize.isAccessibilitySize ? text : text.replacingOccurrences(of: "\u{00AD}", with: "") }

    var body: some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: sign).font(.body.weight(.semibold)).foregroundStyle(Lupe.fg)
                    .frame(minWidth: 24)
                    .accessibilityHidden(true)
                Text(words).font(.body).foregroundStyle(Lupe.fg)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Glyph(kind: .chevron, size: 12).foregroundStyle(Lupe.mute)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}

/// Fragen vor dem Urteil: Im Stand leuchtet die Bremsleuchte bei jedem Auto mit angezogener Handbremse, und eine unbekannte rote Leuchte klärt
/// nur das Handbuch.
struct LampQuestions: View {
    @Environment(GarageStore.self) private var store
    let inspectionID: UUID

    var body: some View {
        if let inspection = store.inspection(inspectionID), inspection.asksAboutLights {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(inspection.handbrakeQuestions, id: \.self) { handbrake($0, inspection.lampTitle($0)) }
                ForEach(inspection.manualQuestions, id: \.self) { manual($0, inspection.lampTitle($0)) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func manual(_ name: String, _ title: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            IssueLine(text: T("lamp.look", title))
            Text(T("lamp.look.ask")).lupe(.bodyStrong).foregroundStyle(Lupe.fg)
            answer(T("lamp.look.yes")) { store.confirmLight(name, in: inspectionID) }
            answer(T("lamp.look.no")) { store.calmLight(name, in: inspectionID) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func handbrake(_ name: String, _ title: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("issue.lights", title)).lupe(.rowTitle).foregroundStyle(Lupe.fg)
            Text(T("lamp.ask")).lupe(.bodyStrong).foregroundStyle(Lupe.fg)
            Text(T("lamp.ask.hint")).lupe(.body).foregroundStyle(Lupe.mute)
            answer(T("lamp.ask.no")) { store.setWarningLight(name, cleared: true, in: inspectionID) }
            answer(T("lamp.ask.yes")) { store.confirmLight(name, in: inspectionID) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func answer(_ title: String, _ action: @escaping () -> Void) -> some View { LampAnswer(title: title, action: action) }
}

/// Antwort zu einer Leuchte: ein Tipp.
struct LampAnswer: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button {
            action()
            Haptics.tick()
        } label: {
            Text(title).lupe(.bodyStrong).foregroundStyle(Lupe.ac)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Je Achse „nachgemessen“: schließt die Lücke, die ein Foto nicht schließen kann.
struct TreadChecks: View {
    @Environment(GarageStore.self) private var store
    let inspectionID: UUID

    var body: some View {
        let record = store.inspection(inspectionID)?.record(.tires)
        if let record, record.done {
            VStack(alignment: .leading, spacing: 4) {
                row(front: true, isChecked: record.treadFrontChecked == true)
                row(front: false, isChecked: record.treadRearChecked == true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func row(front: Bool, isChecked: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if isChecked { Text(T(front ? "tread.front.checked" : "tread.rear.checked")).lupe(.body).foregroundStyle(Lupe.mute) }
            Button {
                store.setTreadChecked(front: front, !isChecked, in: inspectionID)
                Haptics.tick()
            } label: {
                Text(T(isChecked ? "tread.uncheck" : front ? "tread.front.check" : "tread.rear.check")).lupe(.bodyStrong).foregroundStyle(Lupe.ac)
                    .multilineTextAlignment(.leading)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Auffälliger Messwert oder gelbe Leuchte: eine Zeile mit Dreieck.
struct IssueLine: View {
    let text: String

    var body: some View {
        LupeStack(alignment: .firstTextBaseline, spacing: 6) {
            Image(systemName: "exclamationmark.triangle").font(.body.weight(.semibold)).accessibilityHidden(true)
            Text(text).lupe(.rowTitle)
        }
        .foregroundStyle(Lupe.warn)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// Speichern hat nicht geklappt: Das steht dort, wo gerade gearbeitet wird, nicht nur im Profil.
struct SaveNotice: View {
    @Environment(GarageStore.self) private var store

    /// Reine Zuordnung (getestet).
    static func key(isLocked: Bool, error: String?) -> String? {
        if isLocked { return "profile.data.locked" }
        return error == nil ? nil : "save.failed"
    }

    var body: some View {
        if let key = Self.key(isLocked: store.isLocked, error: store.lastError) {
            IssueLine(text: T(key))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Lupe.margin)
                .padding(.vertical, 8)
                .background(Lupe.bg)
        }
    }
}

/// Was auf den Fotos nicht zu beurteilen war.
struct UncheckedNote: View {
    let lines: [String]

    var body: some View {
        if !lines.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("report.unchecked")).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                ForEach(lines, id: \.self) { Text($0).lupe(.body).foregroundStyle(Lupe.mute) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
        }
    }
}

/// Ein Schaden, von zwei Stationen aus zu sehen: zählt einmal. Im Zweifel fragt die App, und jede Antwort lässt sich ändern.
struct SameDamageList: View {
    @Environment(GarageStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    let inspectionID: UUID
    /// Nur Paare mit diesen Funden; `nil` = alle.
    var findings: Set<UUID>?

    private var links: [Damage.Link] {
        (store.inspection(inspectionID)?.damageLinks ?? []).filter { link in
            findings.map { $0.contains(link.first.id) || $0.contains(link.second.id) } ?? true
        }
    }

    var body: some View {
        if !links.isEmpty {
            VStack(alignment: .leading, spacing: 14) { ForEach(links) { row($0) } }
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func row(_ link: Damage.Link) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            if link.asks { Text(T("same.title")).lupe(.rowTitle).foregroundStyle(Lupe.fg) }
            Text(link.text).lupe(.body).foregroundStyle(Lupe.mute)
            if link.asks, link.isMerged { Text(T("same.until")).lupe(.body).foregroundStyle(Lupe.mute) }
            if link.asks {
                if typeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 0) { answers(link) }
                } else {
                    HStack(spacing: 24) { answers(link) }
                }
            } else {
                choice(T(link.isMerged ? "same.split" : "same.join")) { store.setSameDamage(link, !link.isMerged, in: inspectionID) }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private func answers(_ link: Damage.Link) -> some View {
        choice(T("same.yes")) { store.setSameDamage(link, true, in: inspectionID) }
        choice(T("same.no")) { store.setSameDamage(link, false, in: inspectionID) }
    }

    private func choice(_ title: String, _ action: @escaping () -> Void) -> some View {
        Button {
            action()
            Haptics.tick()
        } label: {
            Text(title).lupe(.bodyStrong).foregroundStyle(Lupe.ac)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Hinweis zum Reifenprofil: Eindruck vom Foto und wie man nachmisst. Nennt nie einen Wert aus dem Foto.
struct TreadNote: View {
    let tread: TreadImpression

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T(tread.key)).lupe(.rowTitle).foregroundStyle(tread == .veryLow ? Lupe.warn : Lupe.fg)
            Text(T("tread.how")).lupe(.body).foregroundStyle(Lupe.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// Text, der auch in sehr großer Schrift nur zwischen Wörtern umbricht: Das System trennt sonst mitten im Wort („lau-fen“).
/// Passt ein einzelnes Wort nicht in die Zeile, wird die Schrift kleiner.
struct WholeWordText: View {
    let text: String
    var style: UIFont.TextStyle = .body
    /// Seitenrand links und rechts.
    let margin: CGFloat
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            let width = UIScreen.main.bounds.width - 2 * margin
            let size = WholeWords.size(text, wanted: WholeWords.points(style, typeSize), width: width)
            Text(WholeWords.lines(text, size: size, width: width))
                .font(.system(size: size))
                .accessibilityLabel(text)
        } else {
            Text(text).font(Font(UIFont.preferredFont(forTextStyle: style, compatibleWith: WholeWords.traits(typeSize))))
        }
    }
}

enum WholeWords {
    static func traits(_ typeSize: DynamicTypeSize) -> UITraitCollection {
        UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(typeSize))
    }

    /// Punktgröße eines Textstils bei der eingestellten Schriftgröße.
    static func points(_ style: UIFont.TextStyle, _ typeSize: DynamicTypeSize) -> CGFloat {
        UIFont.preferredFont(forTextStyle: style, compatibleWith: traits(typeSize)).pointSize
    }

    /// Größte Schrift bis `wanted`, bei der das längste Wort in die Zeile passt.
    static func size(_ text: String, wanted: CGFloat, width: CGFloat, weight: UIFont.Weight = .regular) -> CGFloat {
        let longest = words(text).map { measure($0, wanted, weight) }.max() ?? 0
        let room = width * 0.96
        guard longest > room, longest > 0, room > 0 else { return wanted }
        return (wanted * room / longest).rounded(.down)
    }

    /// Setzt die Zeilenumbrüche selbst, immer an einem Leerzeichen.
    static func lines(_ text: String, size: CGFloat, width: CGFloat) -> String {
        var lines: [String] = []
        for word in words(text) {
            if let last = lines.last, measure(last + " " + word, size, .regular) <= width * 0.97 {
                lines[lines.count - 1] = last + " " + word
            } else {
                lines.append(word)
            }
        }
        return lines.joined(separator: "\n")
    }

    private static func words(_ text: String) -> [String] {
        text.split(whereSeparator: { $0 == " " || $0 == "\n" }).map(String.init)
    }

    private static func measure(_ text: String, _ size: CGFloat, _ weight: UIFont.Weight) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: weight)]).width
    }
}
