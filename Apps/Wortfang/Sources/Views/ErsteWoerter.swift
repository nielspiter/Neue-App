import SwiftUI
import PhotoCore

/// „Wörter“ am ersten Tag (neue Gestaltung): die Wörter der ersten Runde als Ausschnitte mit rotem Punkt („fehlt heute“) und
/// Übersetzung. Das Lernwort selbst steht erst nach der Runde hier.
struct ErsteWoerter: View {
    let runde: [WordCard]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text(TN("words.first.title", runde.count)).schrift(.titel).foregroundStyle(Stil.tinte)
                    .accessibilityAddTraits(.isHeader)
                Text(TN("words.first.body", runde.count)).schrift(.text).foregroundStyle(Stil.leise)
            }
            .fixedSize(horizontal: false, vertical: true)
            WortKacheln(woerter: runde, spalten: 4) { word in
                WortAusschnitt(word: word)
                    .overlay(alignment: .topTrailing) {
                        Circle().fill(Stil.fehlt).frame(width: 9, height: 9)
                            .padding(2).background(Circle().fill(Color.white))
                            .padding(7)
                            .accessibilityHidden(true)
                    }
            } text: { word in
                Text(word.translation.gesetzt).schrift(.klein).foregroundStyle(Stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 20)
    }
}

/// Raster aus Ausschnitt und Text darunter; bei großer Schrift zwei Spalten, in den Bedienungshilfen-Größen eine Zeile je Wort.
struct WortKacheln<Bild: View, Beschriftung: View>: View {
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    let woerter: [WordCard]
    let spalten: Int
    @ViewBuilder let bild: (WordCard) -> Bild
    @ViewBuilder let text: (WordCard) -> Beschriftung

    var body: some View {
        if schriftgroesse.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(woerter) { word in
                    HStack(spacing: 14) {
                        bild(word).frame(width: 84)
                        text(word).frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        } else {
            LazyVGrid(columns: raster, alignment: .leading, spacing: 18) {
                ForEach(woerter) { word in
                    VStack(alignment: .leading, spacing: 6) {
                        bild(word)
                        text(word)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    private var raster: [GridItem] {
        let zahl: Int = schriftgroesse >= .xxLarge ? 2 : spalten
        return Array(repeating: GridItem(.flexible(), spacing: 12, alignment: .top), count: zahl)
    }
}

/// Quadratischer Ausschnitt des Dings, so breit wie sein Platz; ohne Foto oder Lage bleibt eine ruhige Fläche.
struct WortAusschnitt: View {
    let word: WordCard

    var body: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Stil.flaeche)
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                GeometryReader { geo in WortBild(word: word, seite: geo.size.width, radius: 14) }
            }
            .accessibilityHidden(true)
    }
}
