import SwiftUI
import PhotoCore

/// Öffnet den Probestreifen für einen Punkt, auf Wunsch gleich mit einer Stufe.
struct StreifenZiel: Identifiable, Equatable {
    var art: BefundArt
    var stufe = 2
    var id: String { "\(art.rawValue)-\(stufe)" }
}

/// Korrektur mit dem lebenden Probestreifen: fünf Stufen desselben Fotos nebeneinander, die gewählte füllt das Bild.
/// Mehrere Punkte folgen im selben Blatt aufeinander; erst am Ende wird übernommen. Feinregler nur auf Wunsch.
struct ProbestreifenView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var schrift
    let vorschau: CIImage
    let befunde: [Befund]
    /// Ist ein Gesicht im Bild? Nur dann steht der Hinweis zur Haut da.
    let mitGesicht: Bool
    /// Bekommt die gewählte Korrektur, wenn alle Punkte durch sind.
    let fertig: (Korrektur) -> Void

    @State private var korrektur: Korrektur
    @State private var art: BefundArt
    @State private var gewaehlt: Int
    @State private var gefuellt = false
    @State private var stufen: [Korrektur] = []
    @State private var bilder: [UIImage] = []
    @State private var fein = false
    @State private var feinWert = 0.0

    init(vorschau: CIImage, befunde: [Befund], mitGesicht: Bool, korrektur: Korrektur, ziel: StreifenZiel, fertig: @escaping (Korrektur) -> Void) {
        self.vorschau = vorschau
        self.befunde = befunde
        self.mitGesicht = mitGesicht
        self.fertig = fertig
        _korrektur = State(initialValue: korrektur)
        _art = State(initialValue: ziel.art)
        _gewaehlt = State(initialValue: ziel.stufe)
    }

    private var punkte: [BefundArt] { befunde.filter(\.reparierbar).map(\.art) }
    private var naechster: BefundArt? {
        guard let i = punkte.firstIndex(of: art), i + 1 < punkte.count else { return nil }
        return punkte[i + 1]
    }
    private var kopfText: String {
        let name = T("streifen.art.\(art.rawValue)")
        guard let i = punkte.firstIndex(of: art) else { return name }
        return T("streifen.kopf", i + 1, name)
    }
    private var erklaerung: String {
        let text = T("streifen.erklaerung.\(art.rawValue)")
        return mitGesicht && art != .horizont ? text + " " + T("streifen.haut") : text
    }
    private struct Auftrag: Equatable { var art: BefundArt; var fein: Double }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(kopfText).etikett()
                Spacer()
                Button(T("allgemein.abbrechen")) { dismiss() }
                    .font(Schrift.etikett)
                    .foregroundStyle(Farbe.cyan)
                    .frame(minHeight: 44)
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    LebenderStreifen(bilder: bilder, gewaehlt: $gewaehlt, gefuellt: $gefuellt, hoehe: hoehe, art: art)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(gewaehlt == 2 ? T("streifen.vorschlag") : T("streifen.gewaehlt", BefundText.gewaehlt(gewaehlt, art: art)))
                            .font(Schrift.kopf)
                            .foregroundStyle(Farbe.tinte)
                        Text(erklaerung)
                            .font(Schrift.klein)
                            .foregroundStyle(Farbe.leise)
                            .fixedSize(horizontal: false, vertical: true)
                        Button { fein.toggle() } label: {
                            Text(T("streifen.feinregler")).etikett(Farbe.leise).frame(minHeight: 44)
                        }
                        if fein {
                            Slider(value: $feinWert, in: -1...1, step: 0.1)
                                .tint(Farbe.cyan)
                                .accessibilityLabel(T("streifen.feinregler"))
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
            }
            .scrollBounceBehavior(.basedOnSize)

            HauptKnopf(titel: naechster == nil ? T("streifen.uebernehmen") : T("streifen.weiter", (punkte.firstIndex(of: art) ?? 0) + 2),
                       aktiv: stufen.count == 5) { weiter() }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
        }
        .laborGrund()
        // Nur so hoch wie nötig; bei großer Schrift und mit Feinregler die ganze Höhe.
        .presentationDetents(schrift.isAccessibilitySize || fein ? [.large] : [.height(hoehe + 320)])
        .task(id: Auftrag(art: art, fein: feinWert)) { await berechnen() }
    }

    /// 300 Punkte, bei Hochformat etwas mehr, damit nicht zu viel vom Motiv abgeschnitten wird.
    private var hoehe: CGFloat { vorschau.extent.height > vorschau.extent.width ? 420 : 300 }

    /// Fünf Stufen um den Vorschlag (verschoben um den Feinregler) im Hintergrund berechnen.
    private func berechnen() async {
        var basis = korrektur
        // Farbe wird nicht vorab gerichtet: die Mitte des Streifens ist trotzdem der Vorschlag.
        if art.istFarbe && basis.waerme == 0 { basis.waerme = Korrektur.vorschlag(fuer: befunde).waerme }
        basis = basis.verschoben(art, um: feinWert)
        let neu = Korrektur.probestreifen(basis, art: art)
        let bild = vorschau
        let gerechnet = await Task.detached(priority: .userInitiated) { Bildwerk.fassungen(neu, von: bild, kante: 1000) }.value
        guard !Task.isCancelled else { return }
        stufen = neu
        bilder = gerechnet
        Bildwerk.fotoBereit()
    }

    private func weiter() {
        guard gewaehlt < stufen.count else { return }
        korrektur = stufen[gewaehlt]
        if let naechster {
            stufen = []
            bilder = []
            gewaehlt = 2
            gefuellt = false
            feinWert = 0
            art = naechster
        } else {
            fertig(korrektur)
            dismiss()
        }
    }
}
