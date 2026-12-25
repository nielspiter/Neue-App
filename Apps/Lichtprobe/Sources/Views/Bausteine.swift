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
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .accessibilityAddTraits(.isHeader)
                if let zeile {
                    Text(zeile)
                        .font(Schrift.klein)
                        .foregroundStyle(Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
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
    var mindestens: CGFloat = 0.95
    /// Was zu sehen ist: „Original“, „Gerichtet“ oder die gewählte Stufe.
    var marke: String?
    /// Kleiner Hinweis unten im Foto.
    var hinweis: String?
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        Color.clear
            .aspectRatio(max(mindestens, bild.size.width / max(1, bild.size.height)), contentMode: .fit)
            // Sehr große Schrift: Das Foto macht Platz, damit der Befund ohne Rollen zu lesen ist.
            .frame(maxHeight: schrift.isAccessibilitySize ? 180 : nil)
            .frame(maxWidth: .infinity)
            .overlay {
                Image(uiImage: bild)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    // Feine Kante, damit helle Fotos auf Weiß nicht ausfransen.
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Color.primary.opacity(0.1), lineWidth: 0.5))
                    .overlay(alignment: .topLeading) { if let marke { FotoMarke(text: marke) } }
                    .overlay(alignment: .bottom) { if let hinweis, !schrift.isAccessibilitySize { FotoMarke(text: hinweis) } }
            }
            .contentShape(Rectangle())
    }
}

/// Kleine Beschriftung im Foto, weiß auf dunkel.
struct FotoMarke: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.footnote.weight(.medium))
            .foregroundStyle(.white)
            .lineLimit(1)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Color.black.opacity(0.6), in: Capsule())
            .padding(10)
            .accessibilityHidden(true)
    }
}

/// Pfeil am Ende einer antippbaren Zeile. Wächst mit der Schrift.
struct Pfeil: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Farbe.leise)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .accessibilityHidden(true)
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
