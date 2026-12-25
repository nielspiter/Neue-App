import SwiftUI
import SwiftData
import CoreImage.CIFilterBuiltins

/// Archiv: gerichtete Bilder mit Vorher/Nachher-Kante, neueste oben. Nur auf diesem Gerät gespeichert.
struct ArchivView: View {
    @Environment(\.modelContext) private var context
    @State private var offen: Abzug?
    @Environment(\.dynamicTypeSize) private var schrift
    @Query(sort: \Abzug.datum, order: .reverse) private var abzuege: [Abzug]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SeitenKopf(titel: T("archiv.titel"), zeile: nil)
                .padding(.horizontal, 18)
                .padding(.bottom, 6)
            if abzuege.isEmpty { leer } else { liste }
        }
        .laborGrund()
        .task { await beispielArchiv() }
        .sheet(item: $offen) { abzug in
            ArchivAnsicht(abzug: abzug, punkte: punkteText(abzug)) {
                offen = nil
                // Erst löschen, wenn das Blatt zu ist: Es zeigt den Eintrag noch, während es verschwindet.
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(600))
                    context.delete(abzug)
                }
            }
        }
    }

    /// Noch nichts gerichtet: fünf leere Felder, die auf ihr erstes Foto warten.
    private var leer: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 2) {
                    ForEach(0..<5, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(Farbe.cyan.opacity(FuenfBalken.deckkraft[i] * 0.35))
                    }
                }
                .frame(height: schrift.isAccessibilitySize ? 160 : 260)
                .accessibilityHidden(true)
                Text(T("archiv.leer")).font(Schrift.kopf).foregroundStyle(Farbe.tinte)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 32)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var liste: some View {
        List {
            ForEach(abzuege) { abzug in
                Button { offen = abzug } label: { zeile(abzug) }
                    .buttonStyle(.plain)
                    .listRowBackground(Farbe.grund)
                    .listRowInsets(EdgeInsets(top: 6, leading: 18, bottom: 6, trailing: 18))
                    .listRowSeparatorTint(Farbe.linie)
            }
            .onDelete { indizes in
                for i in indizes { context.delete(abzuege[i]) }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .contentMargins(.bottom, 24, for: .scrollContent)
    }

    /// Nur für Bildschirmfotos (`-seedDemo YES -startTab archiv`): drei Einträge aus gemeinfreien Beispielfotos.
    private func beispielArchiv() async {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), abzuege.isEmpty else { return }
        let paare = await Task.detached(priority: .userInitiated) {
            let liste: [(name: String, licht: Double)] = [("brandung", 0), ("berge", -2), ("wiese", -2)]
            return liste.compactMap { b -> (vor: Data, nach: Data, punkte: [String])? in
                var bild = Bildwerk.verkleinert(Bildwerk.beispiel(b.name), kante: 800)
                if b.licht != 0 {
                    let f = CIFilter.exposureAdjust()
                    f.inputImage = bild
                    f.ev = Float(b.licht)
                    bild = f.outputImage ?? bild
                }
                let befunde = BefundRegeln.befunde(aus: Bildwerk.labor.messen(bild))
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
            try? await Task.sleep(for: .seconds(1))
        }
        Bildwerk.fotoBereit()
    }

    private func zeile(_ abzug: Abzug) -> some View {
        let anordnung = schrift.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 14))
        return anordnung {
            VorherNachher(vorher: UIImage(data: abzug.vorher), nachher: UIImage(data: abzug.nachher))
                .frame(width: 112, height: 80)
            VStack(alignment: .leading, spacing: 4) {
                Text(abzug.datum.local(date: .abbreviated, time: .shortened))
                    .font(Schrift.wert)
                    .foregroundStyle(Farbe.tinte)
                Text(punkteText(abzug))
                    .font(Schrift.klein)
                    .foregroundStyle(Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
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

/// Ein Archiv-Eintrag groß: Kante ziehen vergleicht Vorher und Nachher. Das Blatt ist nur so hoch wie sein Inhalt.
struct ArchivAnsicht: View {
    @Environment(\.dismiss) private var dismiss
    let abzug: Abzug
    let punkte: String
    let loeschen: () -> Void
    @State private var kante: CGFloat = 0.5
    @State private var fragt = false
    @State private var teilen: TeilenZiel?
    @State private var hoehe: CGFloat = 520

    var body: some View {
        let vorher = UIImage(data: abzug.vorher), nachher = UIImage(data: abzug.nachher)
        let groesse = nachher?.size ?? CGSize(width: 4, height: 3)
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(abzug.datum.local(date: .abbreviated, time: .shortened)).etikett()
                    Spacer()
                    Button(T("streifen.fertig")) { dismiss() }
                        .font(Schrift.etikett)
                        .foregroundStyle(Farbe.cyan)
                        .frame(minHeight: 44)
                }
                Color.clear
                    .aspectRatio(max(0.9, groesse.width / max(1, groesse.height)), contentMode: .fit)
                    .overlay {
                        GeometryReader { geo in
                            VorherNachher(vorher: vorher, nachher: nachher, kante: kante)
                                .gesture(DragGesture(minimumDistance: 0).onChanged { wert in
                                    kante = min(1, max(0, wert.location.x / max(1, geo.size.width)))
                                })
                        }
                        .aspectRatio(groesse.width / max(1, groesse.height), contentMode: .fit)
                    }
                HStack {
                    Text(T("ergebnis.vorher"))
                    Spacer()
                    Text(T("ergebnis.nachher"))
                }
                .font(.footnote)
                .foregroundStyle(Farbe.leise)
                Text(punkte).font(Schrift.text).foregroundStyle(Farbe.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("archiv.klein")).font(.footnote).foregroundStyle(Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                Haarlinie()
                HStack {
                    knopf(T("ergebnis.teilen"), "square.and.arrow.up", Farbe.cyan) {
                        if let url = Bildwerk.teilDatei(abzug.nachher, endung: "jpg") { teilen = TeilenZiel(datei: url) }
                    }
                    Spacer()
                    knopf(T("archiv.loeschen"), "trash", .red) { fragt = true }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .background {
                GeometryReader { geo in
                    Color.clear
                        .onAppear { hoehe = geo.size.height }
                        .onChange(of: geo.size.height) { _, neu in hoehe = neu }
                }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .laborGrund()
        .presentationDetents([.height(hoehe)])
        .sheet(item: $teilen) { TeilenBlatt(datei: $0.datei).presentationDetents([.medium, .large]) }
        .alert(T("archiv.loeschen.frage"), isPresented: $fragt) {
            Button(T("archiv.loeschen"), role: .destructive, action: loeschen)
            Button(T("allgemein.abbrechen"), role: .cancel) {}
        } message: {
            Text(T("archiv.loeschen.text"))
        }
    }

    private func knopf(_ titel: String, _ symbol: String, _ farbe: Color, aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) {
            Label(titel, systemImage: symbol)
                .font(Schrift.text)
                .foregroundStyle(farbe)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
