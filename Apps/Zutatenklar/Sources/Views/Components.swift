import SwiftUI
import PhotoCore

extension Verdict {
    /// Schriftfarbe der Stufe, in hell und dunkel gut lesbar; immer zusammen mit dem Wort (nie nur Farbe).
    var color: Color {
        switch self {
        case .fits: return ZKStyle.fits
        case .unclear: return ZKStyle.unclear
        case .conflicts: return ZKStyle.conflicts
        }
    }

    /// Farbe des kleinen Punkts neben dem Wort.
    var dot: Color { self == .unclear ? ZKStyle.unclearDot : color }
}

extension CheckStatus {
    var color: Color { tone.color }

    /// Wort am Satzanfang („Fraglich“).
    var headline: String { word.prefix(1).uppercased() + word.dropFirst() }
}

extension Check {
    /// Hersteller gefragt, Antwort noch nicht eingetragen.
    var waitsForAnswer: Bool { askedMakerAt != nil && !makerAnswered }
    /// Nur der Produktname, für enge Zeilen.
    var shortName: String { productName.isEmpty ? T("product.unknown") : productName }
}

/// Punkt und Wort: Stufe einer Zutat oder eines Produkts. Der günstige Fall heißt „nichts Fragliches“, nie pauschal „passt“ (A12).
struct DotWord: View {
    let text: String
    let color: Color

    var body: some View {
        HStack(alignment: .center, spacing: 6) {
            Circle().fill(color).frame(width: 8, height: 8).accessibilityHidden(true)
            Text(text).font(ZKStyle.text(14)).foregroundStyle(ZKStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

struct VerdictMark: View {
    let verdict: Verdict
    var body: some View { DotWord(text: verdict.word, color: verdict.dot) }
}

/// Zustand eines Produkts in Listen; überall dasselbe Wort (A12).
struct StatusMark: View {
    let status: CheckStatus
    var body: some View { DotWord(text: status.word, color: status.tone.dot) }
}

/// Einstufung je Ernährungsweise im Lexikon.
struct DietDot: View {
    let diet: Diet
    let verdict: Verdict
    var showsDiet = false

    var body: some View {
        DotWord(text: showsDiet ? "\(diet.title): \(verdict.word)" : verdict.word, color: verdict.dot)
            .accessibilityLabel("\(diet.title): \(verdict.word)")
    }
}

/// Zeile „Siegel gesehen“ (P5): nie eine eigene Bestätigung.
struct SealRow: View {
    let seal: Seal

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("seal.seen", seal.label)).font(ZKStyle.text(15, weight: .semibold))
            Text(T("seal.hint")).font(ZKStyle.text(14)).foregroundStyle(ZKStyle.mute)
        }
        .foregroundStyle(ZKStyle.ink)
        .accessibilityElement(children: .combine)
    }
}

/// Vorschaubild eines geprüften Produkts.
struct ProductThumb: View {
    let data: Data?
    var size: CGFloat = 52

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    ZKStyle.paper
                    Image(systemName: "text.alignleft").foregroundStyle(ZKStyle.mute)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .accessibilityHidden(true)
    }
}
