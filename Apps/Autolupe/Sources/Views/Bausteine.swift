import SwiftUI
import UIKit
import PhotoCore

// Kleine Bausteine, die mehrere Bildschirme teilen: große Zahlen, Kapsel-Schalter, Zeilen mit Pfeil, Befund-Zeile,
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
    /// Systemschrift in genauer Größe (Urteil 32, Betrag 44), wächst mit der eingestellten Schriftgröße.
    func lupeSize(_ size: CGFloat, _ weight: Font.Weight, relativeTo style: Font.TextStyle = .title) -> some View {
        modifier(ScaledSize(size: size, weight: weight, relativeTo: style))
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}

/// Urteil: der wichtigste Satz eines Ergebnisses.
struct VerdictText: View {
    let text: String

    var body: some View {
        Text(text)
            .lupeSize(32, .semibold)
            .tracking(-0.4)
            .foregroundStyle(Lupe.fg)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Große Spanne „400–700 €“ mit einer ruhigen Zeile darunter.
struct AmountBlock: View {
    let low: Double
    let high: Double
    let caption: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(Fmt.euroRange(low, high))
                .lupeSize(44, .regular, relativeTo: .largeTitle)
                .tracking(-0.8)
                .foregroundStyle(Lupe.fg)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text(caption).lupe(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Schalter, Zeilen, Linien

/// Kapsel-Schalter: 36 pt hoch, heller Grund, Auswahl weiß.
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
        let frame = RoundedRectangle(cornerRadius: isTall ? 20 : 18, style: .continuous)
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
                        .frame(maxWidth: .infinity, minHeight: 30)
                        .background {
                            if on { RoundedRectangle(cornerRadius: isTall ? 17 : 15, style: .continuous).fill(Lupe.thumb).shadow(color: .black.opacity(0.10), radius: 2, y: 1) }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(3)
        .frame(minHeight: 36)
        .background(Lupe.soft, in: frame)
    }
}

/// Eine Zeile, die weiterführt: Titel links, Wert rechts, Pfeil.
struct LinkRow: View {
    let title: String
    var value: String?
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
                        Text(value).lupe(.mono).foregroundStyle(Lupe.mute)
                            .lineLimit(1).minimumScaleFactor(0.8)
                    }
                }
                Glyph(kind: .chevron, size: 12).foregroundStyle(Lupe.mute)
            }
            .frame(minHeight: 52)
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
            .font(.body.weight(.medium))
            .foregroundStyle(Lupe.ac)
            .multilineTextAlignment(.center)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

// MARK: - Befund

/// Befund in zwei Zeilen: Titel und Betrag. Antippen zeigt Begründung, Frage, Sicherheit und Station.
struct FindingLine<Extra: View>: View {
    let finding: Finding
    let isOpen: Bool
    let onTap: () -> Void
    @ViewBuilder var extra: Extra

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                Haptics.tick()
                onTap()
            } label: {
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(finding.title).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(finding.amountText).lupe(.mono).foregroundStyle(finding.isFlag ? Lupe.warn : Lupe.mute)
                    }
                    Spacer(minLength: 8)
                    Glyph(kind: .chevron, size: 12)
                        .foregroundStyle(Lupe.mute)
                        .rotationEffect(.degrees(isOpen ? -90 : 90))
                }
                .padding(.vertical, 10)
                .frame(minHeight: 60)
                .contentShape(Rectangle())
                .opacity(finding.dismissed ? 0.45 : 1)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(T(isOpen ? "a11y.collapse" : "a11y.expand"))
            if isOpen {
                VStack(alignment: .leading, spacing: 10) {
                    if !finding.reason.isEmpty {
                        Text(finding.reason).lupe(.body).foregroundStyle(Lupe.fg)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if !finding.question.isEmpty {
                        Text(T("result.ask", finding.question)).lupe(.bodyStrong).foregroundStyle(Lupe.fg)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text(finding.factsText).lupe(.note).foregroundStyle(Lupe.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    extra
                }
                .padding(.bottom, 14)
            }
            LupeRule()
        }
    }
}

extension Finding {
    /// Betrag der zweiten Zeile; ohne Abschlag die Schwere in Worten.
    var amountText: String {
        if dismissed { return T("finding.dismissed") }
        return discountHigh > 0 ? Fmt.euroRange(discountLow, discountHigh) : T(severity.titleKey)
    }

    /// „Mittel sicher · deutlicher Mangel · Station 2“
    var factsText: String {
        [confidence.title, T(severity.titleKey), T("report.station", station.number)].joined(separator: " · ")
    }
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

/// Foto über die volle Breite mit rotem Ring auf der Fundstelle.
struct SpotPhoto: View {
    let image: UIImage
    var spot: CGPoint?
    var height: CGFloat = 220
    static let ring: CGFloat = 44

    var body: some View {
        GeometryReader { proxy in
            let rect = SpotCrop.imageRect(image: image.size, box: proxy.size, spot: spot)
            ZStack(alignment: .topLeading) {
                Image(uiImage: image)
                    .resizable()
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
                if let spot {
                    ZStack {
                        Circle().strokeBorder(Color.white.opacity(0.9), lineWidth: 1.5).frame(width: Self.ring + 3, height: Self.ring + 3)
                        Circle().strokeBorder(Lupe.pin, lineWidth: 3).frame(width: Self.ring, height: Self.ring)
                    }
                    .position(SpotCrop.ringCenter(imageRect: rect, box: proxy.size, spot: spot, ring: Self.ring))
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
            .clipped()
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T(spot == nil ? "a11y.photo" : "a11y.photo.spot"))
        .accessibilityAddTraits(.isImage)
    }
}

/// Mitgeliefertes Beispielbild (selbst gerechnet, siehe `qa/beispielfotos/Autolupe/LIZENZEN.md`).
enum SamplePhoto {
    static var image: UIImage? {
        Bundle.main.path(forResource: "demo-scan", ofType: "jpg").flatMap(UIImage.init(contentsOfFile:))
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
