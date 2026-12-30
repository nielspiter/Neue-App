import SwiftUI
import PhotoCore

/// Kopf einer Karte: groß in der Mitte, darunter Name und Ausgabe. In sehr großer Schrift steht die Karte klein neben dem
/// Namen, damit der Preis im ersten Bild bleibt.
struct CardHeader: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let image: UIImage?
    let name: String
    /// Set, Nummer, Variante, Sprache.
    let parts: [String]
    let width: CGFloat
    /// Abstand zwischen Bild und Name.
    var gap: CGFloat = 22
    var onPicture: (() -> Void)?

    var body: some View {
        if typeSize.isAccessibilitySize {
            HStack(alignment: .top, spacing: 18) {
                picture(122)
                VStack(alignment: .leading, spacing: 2) {
                    title(17, .body)
                    Text(parts.joined(separator: "\n"))
                        .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                        .minimumScaleFactor(0.5)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 12)
        } else {
            VStack(alignment: .leading, spacing: 0) {
                picture(width)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                    .padding(.bottom, gap)
                VStack(alignment: .leading, spacing: 1) {
                    title(22, .title2)
                    Text(parts.joined(separator: ", "))
                        .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func title(_ size: CGFloat, _ style: Font.TextStyle) -> some View {
        Text(name)
            .font(KWStyle.head(size, relativeTo: style))
            .minimumScaleFactor(0.6)
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder
    private func picture(_ width: CGFloat) -> some View {
        let face = CardFace(image: image, name: name, width: width)
            .background { RoundedRectangle(cornerRadius: width * 0.05, style: .continuous).fill(KWStyle.bg).kwShade(width > 150 ? 1 : 0.6) }
        if let onPicture {
            Button(action: onPicture) { face }.buttonStyle(.plain)
        } else {
            face
        }
    }
}

/// Kopf des Ergebnisses: die eben umgedrehte Karte in der Mitte. Beim Umdrehen liegen zwei verdeckte dahinter; danach verschwinden sie.
/// Darunter links Name und Ausgabe.
struct RevealedCard: View {
    let image: UIImage?
    let name: String
    let parts: [String]
    let width: CGFloat
    /// Drehung der vorderen Karte in Grad; 0 = liegt offen.
    let angle: Double
    let showsFront: Bool
    let onPicture: () -> Void

    private var isOpen: Bool { showsFront && angle == 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                ZStack {
                    back(13, x: 16)
                    back(6.5, x: 8)
                }
                .opacity(isOpen ? 0 : 1)
                .animation(.easeOut(duration: 0.25).delay(0.25), value: isOpen)
                Button(action: onPicture) { front }.buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity)
            .padding(.bottom, 14)
            Text(name)
                .font(KWStyle.head(22, relativeTo: .title2))
                .accessibilityAddTraits(.isHeader)
            Text(parts.joined(separator: ", "))
                .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func back(_ degrees: Double, x: CGFloat) -> some View {
        CardBack(width: width)
            .shadow(color: KWStyle.shade.opacity(0.2), radius: 6, y: 5)
            .rotationEffect(.degrees(degrees), anchor: UnitPoint(x: 0.2, y: 1))
            .offset(x: x, y: 4)
            .accessibilityHidden(true)
    }

    private var front: some View {
        Group {
            if showsFront { CardFace(image: image, name: name, width: width) } else { CardBack(width: width) }
        }
        .shadow(color: KWStyle.shade.opacity(0.34), radius: 15, y: 18)
        .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), perspective: 0.4)
        .contentShape(Rectangle())
    }
}

/// Eine Angabe je Zeile: links leise der Name, rechts der Wert; in großer Schrift untereinander.
struct FactRow: View {
    let title: String
    let value: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(title).foregroundStyle(KWStyle.mute).fixedSize()
                Spacer(minLength: 0)
                Text(value).fontWeight(.medium).fixedSize()
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).foregroundStyle(KWStyle.mute)
                Text(value).fontWeight(.medium)
            }
        }
        .font(KWStyle.body(15, relativeTo: .subheadline))
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 46, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
