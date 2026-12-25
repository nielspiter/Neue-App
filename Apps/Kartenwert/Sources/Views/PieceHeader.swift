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
    let guides: CenteringGuides?
    let width: CGFloat
    /// „Ändern“ neben dem Namen; `nil` = kein Knopf.
    var onEdit: (() -> Void)?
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
        } else {
            VStack(alignment: .leading, spacing: 0) {
                EdgeMeasure(guides: guides) { picture(width) }
                    .frame(maxWidth: .infinity)
                    .padding(.top, guides == nil ? 16 : 30)
                    .padding(.bottom, guides == nil ? 28 : 44)
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 1) {
                        title(22, .title2)
                        Text(parts.joined(separator: " · "))
                            .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    if let onEdit {
                        Button(T("fix.short"), action: onEdit)
                            .buttonStyle(.kwLink)
                            .accessibilityLabel(T("fix.title"))
                            .padding(.top, -8)
                    }
                }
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
