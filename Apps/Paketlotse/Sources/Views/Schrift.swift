import SwiftUI
import UIKit

/// Schriftrollen der App. Größe, Stärke und Zeilenhöhe stehen nur hier, zum Zeichnen und zum Nachmessen.
/// Ab Bedienungshilfen-Größe 1 wachsen Titel und Namen bis zur höchsten Stufe, alles andere bis Stufe 3, damit Name und Code zuerst zu lesen sind.
enum Stil {
    /// `titelKlein` = langer Name neben dem Bild · `lage` = Lagezeile im Kopf · `text` = Namen in Listen · `zeile` = Beschriftungen und Felder ·
    /// `unterzeile` = 17 im Kopf und in Sätzen · `wann` = linke Spalte von Start und Verlauf · `neben` = 15 · `code` = kleiner Code in Listen.
    case titel, titelKlein, lage, text, zeile, mittel, stark, unterzeile, wann, neben, nebenStark, klein, code, knopf

    enum Staerke {
        case normal, mittel, halbfett

        var font: Font.Weight { self == .normal ? .regular : self == .mittel ? .medium : .semibold }
        var uiFont: UIFont.Weight { self == .normal ? .regular : self == .mittel ? .medium : .semibold }
    }

    /// Fertig gerechnete Schrift für eine Textgröße.
    struct Satz {
        let groesse: CGFloat
        let staerke: Staerke
        let laufweite: CGFloat
        /// Höhe einer Zeile, wie im Entwurf.
        let zeile: CGFloat

        var font: Font { .system(size: groesse, weight: staerke.font) }
        var uiFont: UIFont { .systemFont(ofSize: groesse, weight: staerke.uiFont) }
        /// Was zur eigenen Höhe der Schrift noch fehlt, halb darüber und halb darunter. Bei großen Titeln etwas weniger als null.
        var luft: CGFloat { zeile - uiFont.lineHeight }
    }

    func satz(_ stufe: DynamicTypeSize) -> Satz {
        let gilt = min(stufe, grenze)
        let gross = gilt.isAccessibilitySize
        let v = gross ? vorlageGross : vorlage
        let groesse = UIFont.preferredFont(forTextStyle: v.stil, compatibleWith: UITraitCollection(preferredContentSizeCategory: gilt.kategorie)).pointSize
        return Satz(groesse: groesse, staerke: v.staerke, laufweite: v.laufweite, zeile: groesse * v.zeile)
    }

    private typealias Vorlage = (stil: UIFont.TextStyle, staerke: Staerke, laufweite: CGFloat, zeile: CGFloat)

    private var vorlage: Vorlage {
        switch self {
        case .titel: return (.largeTitle, .halbfett, -0.9, 40.0 / 34)
        case .titelKlein: return (.title1, .halbfett, -0.75, 34.0 / 28)
        case .lage: return (.title3, .halbfett, 0, 26.0 / 20)
        case .text, .zeile, .unterzeile: return (.body, .normal, 0, 22.0 / 17)
        case .mittel: return (.body, .mittel, 0, 22.0 / 17)
        case .stark, .knopf: return (.body, .halbfett, 0, 22.0 / 17)
        case .wann: return (.subheadline, .mittel, 0, 22.0 / 15)
        case .neben: return (.subheadline, .normal, 0, 20.0 / 15)
        case .nebenStark: return (.subheadline, .halbfett, 0, 20.0 / 15)
        case .klein: return (.footnote, .normal, 0, 18.0 / 13)
        case .code: return (.title1, .halbfett, -0.56, 36.0 / 28)
        }
    }

    private var vorlageGross: Vorlage {
        switch self {
        case .titel, .titelKlein: return (.body, .halbfett, -1.5, 60.0 / 53)
        case .text: return (.body, .normal, -1.5, 60.0 / 53)
        case .zeile: return (.body, .normal, 0, 46.0 / 40)
        case .mittel: return (.body, .mittel, 0, 46.0 / 40)
        case .stark, .knopf: return (.body, .halbfett, 0, 46.0 / 40)
        case .lage, .nebenStark: return (.callout, .halbfett, 0, 45.0 / 38)
        case .wann: return (.callout, .mittel, 0, 45.0 / 38)
        case .unterzeile, .neben: return (.callout, .normal, 0, 45.0 / 38)
        case .klein: return (.footnote, .normal, 0, 1.2)
        case .code: return (.title1, .halbfett, -1, 74.0 / 66)
        }
    }

    private var grenze: DynamicTypeSize {
        switch self {
        case .titel, .titelKlein, .text: return .accessibility5
        default: return .accessibility3
        }
    }

    /// Dieselbe Schrift wie `schrift(_:)`, zum Nachmessen.
    func gemessen(_ stufe: DynamicTypeSize) -> [NSAttributedString.Key: Any] {
        let s = satz(stufe)
        return [.font: s.uiFont, .kern: s.laufweite]
    }

    /// Breite eines Textes in einer Zeile.
    func breite(_ text: String, _ stufe: DynamicTypeSize) -> CGFloat {
        ceil((text as NSString).size(withAttributes: gemessen(stufe)).width)
    }

    /// So viele Zeilen braucht ein Text in dieser Breite.
    func zeilen(_ text: String, in breite: CGFloat, _ stufe: DynamicTypeSize) -> Int {
        guard !text.isEmpty else { return 0 }
        let hoehe = (text as NSString).boundingRect(with: CGSize(width: breite, height: 10_000), options: [.usesLineFragmentOrigin],
                                                    attributes: gemessen(stufe), context: nil).height
        return max(1, Int((hoehe / satz(stufe).uiFont.lineHeight).rounded()))
    }
}

private struct Schrift: ViewModifier {
    let stil: Stil
    @Environment(\.dynamicTypeSize) private var stufe

    func body(content: Content) -> some View {
        let s = stil.satz(stufe)
        content.font(s.font).tracking(s.laufweite).lineSpacing(max(0, s.luft)).padding(.vertical, s.luft / 2)
    }
}

extension View {
    func schrift(_ stil: Stil) -> some View { modifier(Schrift(stil: stil)) }
}

/// Das eine Raster. Drei Lücken: `luecke` zwischen allem, was für sich steht, `knopf` Knopf an Knopf und Überschrift an Inhalt,
/// `eng` für Zusammengehöriges.
@MainActor
enum Mass {
    nonisolated static let rand: CGFloat = 24
    nonisolated static let luecke: CGFloat = 24
    nonisolated static let knopf: CGFloat = 12
    nonisolated static let eng: CGFloat = 8
    /// Breite der linken Spalte auf Start und im Verlauf: Der Inhalt beginnt bei 128.
    nonisolated static let spalte: CGFloat = 104
    /// Auf iPad und quer nicht breiter als gut lesbar.
    static let breiteste: CGFloat = 560
    /// Breite einer Textzeile zwischen den Rändern.
    static var textBreite: CGFloat { min(UIScreen.main.bounds.width, breiteste) - 2 * rand }
    /// Niedriger Bildschirm (iPhone SE, iPhone-Ansicht auf dem iPad).
    static var niedrig: Bool { UIScreen.main.bounds.height < 700 }

    /// Halber Abstand zwischen zwei Zeilen der Startliste, auf dem kleinen iPhone etwas enger.
    static var zeileHalb: CGFloat { niedrig ? 10 : 12 }

    /// Höhe der Statusleiste.
    static var statusleiste: CGFloat {
        let fenster = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        let oben = (fenster.first(where: \.isKeyWindow) ?? fenster.first)?.safeAreaInsets.top ?? 0
        // Vor dem ersten Aufbau ist sie noch null.
        return oben > 0 ? oben : niedrig ? 20 : 59
    }

    /// Auf dem kleinen iPhone beginnt die Kopfzeile vier unter der Statusleiste.
    static var kopfOben: CGFloat { niedrig ? 4 : 0 }

    /// Titel ohne Kopfzeile: 72 vom oberen Rand, auf dem kleinen iPhone 30.
    static var titelOben: CGFloat { obenBei(statusleiste) }
    /// Titel unter einer Kopfzeile von 44: 112 vom oberen Rand, auf dem kleinen iPhone 78.
    static var titelUnterKopf: CGFloat { unterKopfBei(statusleiste) }

    nonisolated static func obenBei(_ leiste: CGFloat) -> CGFloat { leiste < 40 ? 10 : min(14, max(6, 72 - leiste)) }
    nonisolated static func unterKopfBei(_ leiste: CGFloat) -> CGFloat { leiste < 40 ? 10 : min(10, max(4, 68 - leiste)) }
}
