import SwiftUI
import UIKit

/// Titel einer Seite: überall gleiche Höhe, gleicher Rand, gleiche Schrift. Darunter wahlweise eine graue Zeile, rechts ein Knopf.
struct SeitenKopf<Rechts: View>: View {
    let titel: String
    var zeile: String?
    @ViewBuilder var rechts: () -> Rechts

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text(titel)
                    .font(Schrift.titel)
                    .foregroundStyle(Farbe.tinte)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityAddTraits(.isHeader)
                if let zeile {
                    Text(zeile)
                        .font(Schrift.klein)
                        .foregroundStyle(Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 8)
            rechts()
        }
        .padding(.top, 12)
    }
}

extension SeitenKopf where Rechts == EmptyView {
    init(titel: String, zeile: String? = nil) {
        self.init(titel: titel, zeile: zeile, rechts: { EmptyView() })
    }
}

/// Ein Foto in voller Breite. Hochformat füllt nur eine fast quadratische Fläche und steht dann mittig, damit Befund und Knopf
/// ohne Scrollen zu sehen sind.
struct FotoFlaeche: View {
    let bild: UIImage
    /// Kleinstes Verhältnis Breite zu Höhe der Fläche.
    var mindestens: CGFloat = 1.1

    var body: some View {
        Color.clear
            .aspectRatio(max(mindestens, bild.size.width / max(1, bild.size.height)), contentMode: .fit)
            .overlay {
                Image(uiImage: bild)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    // Feine Kante, damit helle Fotos auf Weiß nicht ausfransen.
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Color.primary.opacity(0.1), lineWidth: 0.5))
            }
            .contentShape(Rectangle())
    }
}

/// Punkt mit Satz, für Ergebnis-Zeilen.
struct PunktZeile: View {
    let farbe: Color
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Circle().fill(farbe).frame(width: 8, height: 8)
                .alignmentGuide(.firstTextBaseline) { d in d[VerticalAlignment.center] + 5 }
            Text(text)
                .font(Schrift.text)
                .foregroundStyle(Farbe.tinte)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Das Teilen-Blatt von iOS. Danach ist die Datei wieder weg, egal ob geteilt oder abgebrochen wurde.
struct TeilenBlatt: UIViewControllerRepresentable {
    let datei: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let blatt = UIActivityViewController(activityItems: [datei], applicationActivities: nil)
        blatt.completionWithItemsHandler = { _, _, _, _ in Bildwerk.teilenAufraeumen() }
        return blatt
    }

    func updateUIViewController(_ blatt: UIActivityViewController, context: Context) {}
}

struct TeilenZiel: Identifiable {
    let datei: URL
    var id: URL { datei }
}
