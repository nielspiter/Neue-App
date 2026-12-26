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
                        .contentShape(Rectangle())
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
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            HStack(spacing: 10) {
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

/// Ein Fund als Zeile: rundes Foto, Name, Reparatur, Spielraum beim Preis. Bei großer Schrift alles untereinander.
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
            if showsAmount { Text(finding.labelledAmount).font(.body.weight(.semibold).monospacedDigit()) }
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

    /// Betrag mit dem Wort, wofür er steht: „Spielraum 200–400 €“ ist, was sich beim Preis verhandeln lässt, keine Werkstattrechnung.
    var labelledAmount: String { discountHigh > 0 && !dismissed ? T("finding.range", amountText) : amountText }

    /// Kurzer Name am Bild: „Delle“, „Kratzer“, „Reifen“.
    var kindTitle: String { T("kind.\(Finding.kinds.contains(kind) ? kind : "other")") }

    /// Arten aus dem Rezept der Auswertung.
    static let kinds = ["paint", "panel_gap", "dent", "scratch", "rust", "crack", "glass", "light", "tire", "brake", "leak", "warning_light",
                        "interior_wear", "odometer", "structure", "other"]

    /// Zweite Zeile im Bericht: beim Reifen immer der Hinweis zum Nachmessen, sonst die Reparatur, sonst die Begründung.
    var subline: String {
        if kind == "tire" { return [T("tread.check"), work].compactMap { $0 }.joined(separator: " ") }
        return work.map { T("amount.covers", $0) } ?? reason
    }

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
    /// Lage des ganzen, flächendeckend vergrößerten Bildes in der Fläche.
    static func imageRect(image: CGSize, box: CGSize, spot: CGPoint?) -> CGRect {
        guard image.width > 0, image.height > 0, box.width > 0, box.height > 0 else { return CGRect(origin: .zero, size: box) }
        let scale = max(box.width / image.width, box.height / image.height)
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        let focus = spot ?? CGPoint(x: 0.5, y: 0.5)
        func offset(_ box: CGFloat, _ full: CGFloat, _ at: CGFloat) -> CGFloat { min(0, max(box - full, box / 2 - at * full)) }
        return CGRect(x: offset(box.width, size.width, focus.x), y: offset(box.height, size.height, focus.y),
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
        return PriceTag(text: price, shrinks: false)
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

/// Kopfzeile einer Unterseite oder eines Blatts: links ein runder Knopf, rechts höchstens eine Aktion. Beide Knöpfe stehen auf der
/// Inhaltskante; die Leiste des Systems setzt sie daneben und zieht das Kreuz zu einem Oval.
struct PageHeader<Trailing: View>: View {
    var glyph: GlyphKind = .close
    var title: String?
    let onLeave: () -> Void
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        HStack(spacing: 10) {
            RoundIconButton(glyph: glyph, label: glyph == .back ? CoreText.current("common.back") : T("common.close"), action: onLeave)
            Text(title ?? "").lupe(.body).foregroundStyle(Lupe.mute)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity)
                .accessibilityHidden(title == nil)
            trailing().fixedSize().frame(minWidth: 44, minHeight: 44)
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .padding(.horizontal, Lupe.margin)
        .padding(.top, glyph == .back ? 0 : 12)
        .padding(.bottom, 6)
        .background(Lupe.bg)
    }
}

extension PageHeader where Trailing == Color {
    init(glyph: GlyphKind = .close, title: String? = nil, onLeave: @escaping () -> Void) {
        self.init(glyph: glyph, title: title, onLeave: onLeave) { Color.clear }
    }
}

extension View {
    /// Eigene Kopfzeile statt der des Systems.
    func lupeHeader<Header: View>(@ViewBuilder _ header: () -> Header) -> some View {
        safeAreaInset(edge: .top, spacing: 0, content: header)
            .toolbar(.hidden, for: .navigationBar)
    }
}

/// Ohne Kopfzeile des Systems schaltet iOS das Zurückwischen vom Rand ab; das holt es zurück.
struct SwipeBack: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Host { Host() }
    func updateUIViewController(_ controller: Host, context: Context) {}

    final class Host: UIViewController {
        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            navigationController?.interactivePopGestureRecognizer?.delegate = Gate.shared
            navigationController?.interactivePopGestureRecognizer?.isEnabled = true
        }
    }

    /// Nur auf Unterseiten und nie mitten in einem Wechsel.
    final class Gate: NSObject, UIGestureRecognizerDelegate {
        static let shared = Gate()

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            guard let stack = gestureRecognizer.view?.next as? UINavigationController else { return false }
            return stack.viewControllers.count > 1 && stack.transitionCoordinator == nil
        }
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
