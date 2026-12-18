import SwiftUI
import SwiftData

/// Archiv: gerichtete Bilder mit Vorher/Nachher-Kante, neueste oben. Nur auf diesem Gerät gespeichert.
struct ArchivView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Abzug.datum, order: .reverse) private var abzuege: [Abzug]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if abzuege.isEmpty {
                        Text(T("archiv.leer"))
                            .font(Schrift.text)
                            .foregroundStyle(Farbe.leise)
                            .listRowBackground(Farbe.grund)
                    }
                    ForEach(abzuege) { abzug in
                        zeile(abzug)
                            .listRowBackground(Farbe.grund)
                    }
                    .onDelete { indizes in
                        for i in indizes { context.delete(abzuege[i]) }
                    }
                } header: {
                    Text(T("archiv.titel"))
                        .font(Schrift.titel)
                        .foregroundStyle(Farbe.tinte)
                        .textCase(nil)
                        .padding(.bottom, 6)
                        .accessibilityAddTraits(.isHeader)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .laborGrund()
            .toolbar(.hidden, for: .navigationBar)
            .task { beispielArchiv() }
        }
    }

    /// Nur für Bildschirmfotos (`-seedDemo YES -startTab archiv`): drei Einträge aus Abwandlungen des Beispielbildes.
    private func beispielArchiv() {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), abzuege.isEmpty else { return }
        let basis = Bildwerk.verkleinert(Bildwerk.beispiel(), kante: 480)
        let lage = Bildwerk.labor.messen(basis)
        let tage: [Double] = [0, 1, 3]
        for (i, belichtung) in [-0.8, 0.0, 0.7].enumerated() {
            var abwandlung = Korrektur()
            abwandlung.belichtung = belichtung
            abwandlung.waerme = i == 1 ? -900 : 0
            let bild = Bildwerk.labor.anwenden(abwandlung, auf: basis)
            let befunde = BefundRegeln.befunde(aus: Bildwerk.labor.messen(bild, lage: lage))
            let k = Korrektur.vorschlag(fuer: befunde)
            guard let vor = Bildwerk.jpeg(bild, qualitaet: 0.8),
                  let nach = Bildwerk.jpeg(Bildwerk.labor.anwenden(k, auf: bild), qualitaet: 0.8) else { continue }
            context.insert(Abzug(datum: .now.addingTimeInterval(-tage[i] * 86_400 - Double(i) * 3_600),
                                 vorher: vor, nachher: nach, punkte: befunde.map(\.art.rawValue)))
        }
    }

    private func zeile(_ abzug: Abzug) -> some View {
        HStack(spacing: 14) {
            VorherNachher(vorher: UIImage(data: abzug.vorher), nachher: UIImage(data: abzug.nachher))
                .frame(width: 112, height: 80)
            VStack(alignment: .leading, spacing: 4) {
                Text(abzug.datum.local(date: .abbreviated, time: .shortened))
                    .font(Schrift.wert)
                    .foregroundStyle(Farbe.tinte)
                Text(punkteText(abzug))
                    .font(Schrift.klein)
                    .foregroundStyle(Farbe.leise)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }

    private func punkteText(_ abzug: Abzug) -> String {
        let arten = abzug.punkte.compactMap(BefundArt.init(rawValue:))
        if arten.isEmpty { return T("befund.keiner") }
        return arten.map(BefundText.titel).joined(separator: " · ")
    }
}

/// Vorher links, Nachher rechts, mit senkrechter Kante in Cyan.
struct VorherNachher: View {
    let vorher: UIImage?
    let nachher: UIImage?

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                if let nachher {
                    Image(uiImage: nachher).resizable().scaledToFill().frame(width: geo.size.width, height: geo.size.height).clipped()
                }
                if let vorher {
                    Image(uiImage: vorher).resizable().scaledToFill().frame(width: geo.size.width, height: geo.size.height).clipped()
                        .mask(alignment: .leading) { Rectangle().frame(width: geo.size.width / 2) }
                }
                Rectangle().fill(Farbe.cyan).frame(width: 3).offset(x: geo.size.width / 2 - 1.5)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityHidden(true)
    }
}
