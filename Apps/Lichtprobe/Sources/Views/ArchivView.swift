import SwiftUI
import SwiftData

/// Archiv: gerichtete Bilder mit Vorher/Nachher-Kante, neueste oben. Nur auf diesem Gerät gespeichert.
struct ArchivView: View {
    @Environment(\.modelContext) private var context
    @State private var offen: Abzug?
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
                        Button { offen = abzug } label: { zeile(abzug) }
                            .buttonStyle(.plain)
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
            .task { await beispielArchiv() }
            .sheet(item: $offen) { ArchivAnsicht(abzug: $0, punkte: punkteText($0)) }
        }
    }

    /// Nur für Bildschirmfotos (`-seedDemo YES -startTab archiv`): drei Einträge aus gemeinfreien Beispielfotos.
    private func beispielArchiv() async {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), abzuege.isEmpty else { return }
        let paare = await Task.detached(priority: .userInitiated) {
            let liste: [(name: String, licht: Double)] = [("meer", 0), ("berge", -1.6), ("wiese", -1.8)]
            let ohneHorizont = Messung(helligkeit: 0, horizontGrad: nil, gesichtHelligkeit: nil, blauRot: 1)
            return liste.compactMap { b -> (vor: Data, nach: Data, punkte: [String])? in
                let bild = Bildwerk.labor.anwenden(Korrektur(belichtung: b.licht), auf: Bildwerk.verkleinert(Bildwerk.beispiel(b.name), kante: 800))
                let befunde = BefundRegeln.befunde(aus: Bildwerk.labor.messen(bild, lage: b.name == "meer" ? Bildwerk.beispielLage : ohneHorizont))
                let k = Korrektur.vorschlag(fuer: befunde, mitFarbe: false)
                guard let vor = Bildwerk.jpeg(bild, qualitaet: 0.8),
                      let nach = Bildwerk.jpeg(Bildwerk.labor.anwenden(k, auf: bild), qualitaet: 0.8) else { return nil }
                return (vor: vor, nach: nach, punkte: befunde.map(\.art.rawValue))
            }
        }.value
        for (paar, tage) in zip(paare, [0.0, 1.1, 3.2]) {
            context.insert(Abzug(datum: .now.addingTimeInterval(-tage * 86_400), vorher: paar.vor, nachher: paar.nach, punkte: paar.punkte))
        }
        if UserDefaults.standard.bool(forKey: "shotArchivOffen") {
            try? await Task.sleep(for: .milliseconds(300))
            offen = abzuege.first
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
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func punkteText(_ abzug: Abzug) -> String {
        let arten = abzug.punkte.compactMap(BefundArt.init(rawValue:))
        if arten.isEmpty { return T("befund.keiner") }
        return arten.map(BefundText.titel).joined(separator: " · ")
    }
}

/// Ein Archiv-Eintrag groß: Kante ziehen vergleicht Vorher und Nachher.
struct ArchivAnsicht: View {
    @Environment(\.dismiss) private var dismiss
    let abzug: Abzug
    let punkte: String
    @State private var kante: CGFloat = 0.5

    var body: some View {
        let vorher = UIImage(data: abzug.vorher), nachher = UIImage(data: abzug.nachher)
        let groesse = nachher?.size ?? CGSize(width: 4, height: 3)
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(abzug.datum.local(date: .abbreviated, time: .shortened)).etikett()
                Spacer()
                Button(T("streifen.fertig")) { dismiss() }
                    .font(Schrift.etikett)
                    .foregroundStyle(Farbe.cyan)
                    .frame(minHeight: 44)
            }
            GeometryReader { geo in
                VorherNachher(vorher: vorher, nachher: nachher, kante: kante)
                    .gesture(DragGesture(minimumDistance: 0).onChanged { wert in
                        kante = min(1, max(0, wert.location.x / max(1, geo.size.width)))
                    })
            }
            .aspectRatio(groesse.width / max(1, groesse.height), contentMode: .fit)
            HStack {
                Text(T("ergebnis.vorher"))
                Spacer()
                Text(T("ergebnis.nachher"))
            }
            .font(.footnote)
            .foregroundStyle(Farbe.leise)
            Text(punkte).font(Schrift.text).foregroundStyle(Farbe.tinte)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .laborGrund()
    }
}

/// Vorher links, Nachher rechts, mit senkrechter Kante in Cyan.
struct VorherNachher: View {
    let vorher: UIImage?
    let nachher: UIImage?
    /// Lage der Kante, 0 = nur Nachher, 1 = nur Vorher.
    var kante: CGFloat = 0.5

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                if let nachher {
                    Image(uiImage: nachher).resizable().scaledToFill().frame(width: geo.size.width, height: geo.size.height).clipped()
                }
                if let vorher {
                    Image(uiImage: vorher).resizable().scaledToFill().frame(width: geo.size.width, height: geo.size.height).clipped()
                        .mask(alignment: .leading) { Rectangle().frame(width: geo.size.width * kante) }
                }
                Rectangle().fill(Farbe.cyan).frame(width: 2).offset(x: geo.size.width * kante - 1)
            }
            .contentShape(Rectangle())
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityHidden(true)
    }
}
