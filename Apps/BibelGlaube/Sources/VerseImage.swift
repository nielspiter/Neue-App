import SwiftUI
import UIKit
import LinkPresentation
import PhotoCore

/// Vers als Bild zum Teilen: oben im Dunkelblau der Vers in der Leseschrift, darunter Stelle und Ausgabe, unten frei das Buch (dieselben
/// Bilder wie auf „Entdecken“). Gerechnet wird erst, wenn jemand teilt; es entsteht keine Datei in der App.
struct VerseImage: Hashable, Sendable {
    let text: String
    /// „Psalm 23,1 · Lutherbibel 1912“.
    let source: String
    /// Name des Buchbilds.
    let photo: String

    /// Maße in Bildpunkten.
    static let width: CGFloat = 1080
    private static let margin: CGFloat = 84
    /// So hoch reicht das Buch auf allen Bildern vom unteren Rand (wie auf „Entdecken“: 0,64 der Breite), dort steht nie Schrift.
    static let book: CGFloat = 692
    /// Platz für Stelle und Ausgabe unter dem Vers.
    private static let sourceRoom: CGFloat = 96
    /// Kleinste Schrift: Auf dem iPhone in voller Breite gut 14 Punkt.
    static let smallest: CGFloat = 40
    private static let steps: [(height: CGFloat, sizes: [CGFloat])] = [
        (height: 1556, sizes: [76, 70, 64, 58, 52, 48]), (height: 1920, sizes: [58, 52, 48, 44, smallest])
    ]

    /// Schriftgröße des Verses und Höhe des Bildes.
    struct Fit: Equatable, Sendable {
        let size: CGFloat
        let height: CGFloat
    }

    /// `nil`, wenn es keinen Text gibt oder die gewählten Verse zusammen nicht lesbar auf ein Bild passen.
    static func make(_ refs: [VerseRef], in translation: Translation) -> VerseImage? {
        let sorted = refs.sorted()
        let bible = Bible.text(translation)
        guard let first = sorted.first else { return nil }
        var words = ""
        var last: VerseRef?
        for ref in sorted {
            guard let text = bible?.text(ref), !text.isEmpty else { return nil }
            // Fehlt dazwischen ein Vers, steht das im Bild.
            if let last { words += last.chapter == ref.chapter && last.verse + 1 == ref.verse ? " " : " … " }
            words += Bible.lines(text, book: ref.book, in: translation)
            last = ref
        }
        let image = VerseImage(text: Bible.quoted(Bible.quote(words)),
                               source: "\(Numbering.label(sorted, in: translation)) · \(translation.title)",
                               photo: photo(for: first))
        // Ein einzelner Vers passt immer (Test mit den längsten Versen aller Ausgaben).
        return sorted.count == 1 || image.fit != nil ? image : nil
    }

    /// Gehört der Vers zu einem Thema, dessen Bild; sonst je Vers immer dasselbe der acht.
    static func photo(for ref: VerseRef) -> String {
        let all = VerseTopic.all
        if let own = all.first(where: { $0.refs.contains(ref) }) { return own.bookPhoto }
        return all[(ref.bookOrder + ref.chapter + ref.verse) % all.count].bookPhoto
    }

    /// Größte Schrift, die passt: erst im Maß des Buchbilds, für lange Verse in einem höheren Bild.
    var fit: Fit? {
        for step in Self.steps {
            let room = step.height - Self.book - Self.margin - Self.sourceRoom
            if let size = step.sizes.first(where: { textHeight($0) <= room }) { return Fit(size: size, height: step.height) }
        }
        return nil
    }

    private func attributes(_ size: CGFloat) -> [NSAttributedString.Key: Any] {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = size * 0.1
        return [.font: UIFont(name: AppFont.scriptureName, size: size) ?? UIFont.systemFont(ofSize: size),
                .foregroundColor: UIColor.white, .paragraphStyle: paragraph]
    }

    private func textHeight(_ size: CGFloat) -> CGFloat {
        let room = CGSize(width: Self.width - 2 * Self.margin, height: .greatestFiniteMagnitude)
        return (text as NSString).boundingRect(with: room, options: [.usesLineFragmentOrigin, .usesFontLeading],
                                               attributes: attributes(size), context: nil).height.rounded(.up)
    }

    /// Das fertige Bild; `nil`, wenn der Text nicht passt.
    func render() -> UIImage? {
        guard let fit else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let size = CGSize(width: Self.width, height: fit.height)
        // Farbe der Buchbilder am oberen Rand.
        let shade = UIColor(red: 1 / 255, green: 12 / 255, blue: 72 / 255, alpha: 1)
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            shade.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            if let picture = BookImage.load(photo), picture.size.width > 0 {
                let height = Self.width * picture.size.height / picture.size.width
                let top = size.height - height
                picture.draw(in: CGRect(x: 0, y: top, width: Self.width, height: height))
                // Ist das Bild höher als das Foto, läuft das Foto oben weich in seine Farbe aus.
                if top > 0, let fade = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                                  colors: [shade.cgColor, shade.withAlphaComponent(0).cgColor] as CFArray, locations: [0, 1]) {
                    context.cgContext.drawLinearGradient(fade, start: CGPoint(x: 0, y: top), end: CGPoint(x: 0, y: top + height * 0.14),
                                                         options: [.drawsBeforeStartLocation])
                }
            }
            let height = textHeight(fit.size)
            let left = Self.margin, wide = Self.width - 2 * Self.margin
            (text as NSString).draw(with: CGRect(x: left, y: Self.margin, width: wide, height: height),
                                    options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: attributes(fit.size), context: nil)
            let line = NSMutableParagraphStyle()
            line.lineBreakMode = .byTruncatingTail
            var sourceSize: CGFloat = 36
            func sourceText() -> NSAttributedString {
                NSAttributedString(string: source, attributes: [.font: UIFont.systemFont(ofSize: sourceSize, weight: .semibold),
                                                                .foregroundColor: UIColor.white, .paragraphStyle: line])
            }
            // Eine lange Stelle mit langem Namen der Ausgabe bleibt in einer Zeile.
            while sourceText().size().width > wide, sourceSize > 24 { sourceSize -= 2 }
            sourceText().draw(with: CGRect(x: left, y: Self.margin + height + 28, width: wide, height: sourceSize * 1.4),
                              options: [.usesLineFragmentOrigin], context: nil)
        }
    }
}

/// „Teilen“ mit Auswahl: als Text oder als Bild. Passt der Text auf kein Bild, teilt der Knopf gleich den Text.
struct VerseShare<Sign: View>: View {
    let text: String
    let image: VerseImage?
    @ViewBuilder let sign: Sign
    @State private var picture: SharedPicture?

    var body: some View {
        if let image {
            Menu {
                Button {
                    picture = image.render().map { SharedPicture(image: $0, title: image.source) }
                } label: { Label(T("share.image"), systemImage: "photo") }
                ShareLink(item: text) { Label(T("share.text"), systemImage: "text.quote") }
            } label: {
                sign
            }
            .accessibilityLabel(T("action.share"))
            .sheet(item: $picture) { PictureSheet(picture: $0).presentationDetents([.medium, .large]).ignoresSafeArea() }
        } else {
            ShareLink(item: text) { sign }
                .buttonStyle(.plain)
                .accessibilityLabel(T("action.share"))
        }
    }
}

struct SharedPicture: Identifiable {
    let id = UUID()
    let image: UIImage
    let title: String
}

/// Teilen-Blatt des iPhones für das Bild. „Bild sichern“ fehlt mit Absicht: Lucevia greift nicht auf Fotos zu (Datenschutz-Seite), und ohne
/// die Erlaubnis dafür bräche iOS die App dort ab.
struct PictureSheet: UIViewControllerRepresentable {
    let picture: SharedPicture
    static let left: [UIActivity.ActivityType] = [.saveToCameraRoll, .assignToContact]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: [Item(picture)], applicationActivities: nil)
        controller.excludedActivityTypes = Self.left
        return controller
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}

    /// Das Bild mit „Psalm 23,1 · Lutherbibel 1912“ als Titel im Blatt.
    private final class Item: NSObject, UIActivityItemSource {
        private let picture: SharedPicture

        init(_ picture: SharedPicture) { self.picture = picture }

        func activityViewControllerPlaceholderItem(_ controller: UIActivityViewController) -> Any { picture.image }

        func activityViewController(_ controller: UIActivityViewController, itemForActivityType type: UIActivity.ActivityType?) -> Any? { picture.image }

        func activityViewController(_ controller: UIActivityViewController, subjectForActivityType type: UIActivity.ActivityType?) -> String { picture.title }

        func activityViewControllerLinkMetadata(_ controller: UIActivityViewController) -> LPLinkMetadata? {
            let data = LPLinkMetadata()
            data.title = picture.title
            data.imageProvider = NSItemProvider(object: picture.image)
            return data
        }
    }
}
