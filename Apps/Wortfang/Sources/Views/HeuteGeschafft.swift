import PhotoCore
import SwiftUI

/// Ein Foto mit den Wörtern, die heute daraus geübt sind.
struct GeuebtesFoto: Identifiable {
    let szene: SceneEntry
    let geuebt: Set<UUID>

    var id: UUID { szene.id }

    /// Alle Fotos des Tages. Steht dasselbe Wort in mehreren Fotos, zählt es nur im ersten: Die App merkt sich seinen Stand für alle zugleich.
    static func heute(_ szenen: [SceneEntry], tag: String) -> [GeuebtesFoto] {
        var gezaehlt: Set<String> = []
        var fotos: [GeuebtesFoto] = []
        for szene in szenen {
            var ids: Set<UUID> = []
            for word in szene.words {
                guard let zuletzt = word.lastSeen, Kalendertag.text(zuletzt) == tag else { continue }
                if gezaehlt.insert(Eingabe.schluessel(word)).inserted { ids.insert(word.id) }
            }
            if !ids.isEmpty { fotos.append(GeuebtesFoto(szene: szene, geuebt: ids)) }
        }
        return fotos
    }

    /// Welche Fotos nebeneinander stehen: Hochformate zu zweit, Querformate und ein übriges Hochformat über die ganze Breite.
    static func reihen(hochformat: [Bool]) -> [[Int]] {
        let hoch: [Int] = hochformat.indices.filter { hochformat[$0] }
        let quer: [Int] = hochformat.indices.filter { !hochformat[$0] }
        var ergebnis: [[Int]] = stride(from: 0, to: hoch.count, by: 2).map { start in
            Array(hoch[start..<min(start + 2, hoch.count)])
        }
        ergebnis += quer.map { [$0] }
        return ergebnis
    }
}

/// „Für heute geschafft.“: alle Fotos der heutigen Runden groß, jedes geübte Wort mit Haken an seinem Ding.
struct GeschaffteFotos: View {
    @Environment(WortSpeicher.self) private var store
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    let fotos: [GeuebtesFoto]
    /// Höhe der Seite: Zwei Reihen passen samt Titel und Knopf hinein.
    let seite: CGFloat
    let breite: CGFloat
    let onOpenScene: (SceneEntry) -> Void

    private var gross: Bool { schriftgroesse.isAccessibilitySize }

    var body: some View {
        let hoch: [Bool] = fotos.map { istHoch($0) }
        let reihen: [[Int]] = gross ? fotos.indices.map { [$0] } : GeuebtesFoto.reihen(hochformat: hoch)
        VStack(alignment: .leading, spacing: 12) {
            ForEach(reihen, id: \.self) { reihe in
                HStack(alignment: .top, spacing: 3) {
                    ForEach(reihe, id: \.self) { stelle in
                        zelle(fotos[stelle], erste: stelle == reihe.first)
                    }
                }
                .frame(maxHeight: hoechstens(reihe, hoch: hoch) + 40)
            }
        }
    }

    private func istHoch(_ foto: GeuebtesFoto) -> Bool {
        guard let bild = store.bild(for: foto.szene) else { return false }
        return bild.size.height > bild.size.width
    }

    /// Ein Querformat steht ganz da und lässt den Hochformaten den größeren Teil. Steht nur eine Reihe da, nimmt sie den ganzen Platz.
    private func hoechstens(_ reihe: [Int], hoch: [Bool]) -> CGFloat {
        if gross { return 220 }
        guard let stelle = reihe.first, !hoch[stelle] else { return max(seite * 0.62, 150) }
        let ganz: CGFloat = Bildfeld.hoechsteHoehe(store.bild(for: fotos[stelle].szene), breite: breite)
        let anteil: CGFloat = fotos.count == 1 ? seite * 0.62 : seite * 0.28
        return max(min(ganz, anteil), 150)
    }

    private func zelle(_ foto: GeuebtesFoto, erste: Bool) -> some View {
        let szene: SceneEntry = foto.szene
        let woerter: [WordCard] = szene.words.filter { foto.geuebt.contains($0.id) }
        let zahl: String = TN("scene.practised", woerter.count)
        let ansage: String = ([szene.displayTitle, zahl] + woerter.map(\.display)).joined(separator: ", ")
        return VStack(alignment: .leading, spacing: 8) {
            SzenenFoto(bild: store.bild(for: szene), schilder: Schild.aus(woerter) { _ in .richtig }, ausschnitt: .alle,
                       schrift: gross ? Schildschrift.groesse(schriftgroesse) : 15, frei: szene.freieStellen,
                       nachbarn: szene.nachbarn(ohne: foto.geuebt), aussen: .alle,
                       ohneDing: woerter.filter { $0.lage == nil }.count, ansage: ansage, onTipp: { sprich($0, in: woerter) })
                .frame(minHeight: 150, maxHeight: .infinity)
                .onTapGesture { onOpenScene(szene) }
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { onOpenScene(szene) }
            unterschrift(szene.displayTitle, zahl)
                .padding(.leading, erste ? Stil.rand : 12)
                .padding(.trailing, 8)
                // Das Foto sagt dasselbe schon.
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func unterschrift(_ titel: String, _ zahl: String) -> some View {
        let name = Text(titel).schrift(.notizStark).foregroundStyle(Stil.tinte)
        let geuebt = Text(zahl).schrift(.klein).foregroundStyle(Stil.leise)
        if gross {
            VStack(alignment: .leading, spacing: 2) {
                name
                geuebt
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .fixedSize(horizontal: false, vertical: true)
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                name
                geuebt
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
        }
    }

    private func sprich(_ id: UUID, in woerter: [WordCard]) {
        guard let word = woerter.first(where: { $0.id == id }) else { return }
        Aussprache.shared.sprich(word.display, sprache: word.language)
    }
}
