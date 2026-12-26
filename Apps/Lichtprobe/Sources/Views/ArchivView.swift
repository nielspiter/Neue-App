import SwiftUI
import SwiftData
import PhotoCore

/// Archiv: jedes gerichtete Foto davor und danach. Das neueste Paar steht groß oben, ältere klein darunter. Nur auf diesem Gerät gespeichert.
struct ArchivView: View {
    let onWaehlen: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var schrift
    @State private var offen: Abzug?
    private static let paar = Bildwerk.fertigesPaar("markt")
    @Query(sort: \Abzug.datum, order: .reverse) private var abzuege: [Abzug]

    private var gross: Bool { schrift.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SeitenKopf(titel: T("archiv.titel")).padding(.horizontal, 20)
            if abzuege.isEmpty { leer } else { liste.deckendeLeiste().padding(.top, 11) }
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .grund()
        .fullScreenCover(item: $offen) { abzug in
            ArchivAnsicht(abzug: abzug, schliessen: { offen = nil }) {
                offen = nil
                // Erst löschen, wenn die Seite zu ist: Sie zeigt den Eintrag noch, während sie verschwindet.
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(600))
                    context.delete(abzug)
                }
            }
        }
        .task(id: abzuege.count) {
            // Nur für Bildschirmfotos (`-shotArchivOffen YES`).
            if UserDefaults.standard.bool(forKey: "shotArchivOffen"), abzuege.count > 3 { offen = abzuege.dropFirst().first }
        }
    }

    // MARK: Noch nichts gerichtet

    private var leer: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if !gross { spalten.padding(.top, 11).padding(.bottom, 12) }
                HStack(spacing: 3) {
                    beispielHaelfte(Self.paar?.vorher)
                    beispielHaelfte(Self.paar?.nachher)
                }
                .frame(height: gross ? 180 : 265)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(alignment: .bottomLeading) { FotoMarke(text: T("archiv.beispiel")).padding(12) }
                .accessibilityElement()
                .accessibilityLabel(T("archiv.beispiel"))
                Satz(T("archiv.leer")).padding(.top, 26)
                Beitext(T("archiv.leer.text")).padding(.top, 8)
                Verweis(titel: T("scan.button"), stark: true, aktion: onWaehlen).padding(.top, 8)
            }
            .padding(.horizontal, 20)
            .padding(.top, gross ? 12 : 0)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    /// Über jeder Hälfte des Beispiels steht, was sie zeigt.
    private var spalten: some View {
        HStack(spacing: 3) {
            Text(T("ergebnis.vorher")).frame(maxWidth: .infinity, alignment: .leading)
            Text(T("ergebnis.nachher")).frame(maxWidth: .infinity, alignment: .leading)
        }
        .schrift(.neben)
        .foregroundStyle(Farbe.leise)
        .accessibilityHidden(true)
    }

    /// Eine Hälfte: das ganze Motiv, mittig.
    private func beispielHaelfte(_ bild: UIImage?) -> some View {
        GeometryReader { geo in
            if let bild {
                let r = FotoMass.gefuellt(bild.size, in: geo.size)
                Image(uiImage: bild).resizable()
                    .frame(width: r.width, height: r.height)
                    .offset(x: r.minX, y: r.minY)
            }
        }
        .background(Farbe.flaeche)
        .clipped()
    }

    // MARK: Liste

    private func hatGriff(_ abzug: Abzug) -> Bool { !gross && abzug.persistentModelID == abzuege.first?.persistentModelID }

    /// Das neueste Paar hat einen Griff zum Ziehen, darum liegt dort kein Knopf über dem Foto und kein Wischen zum Löschen (geht in der Ansicht).
    @ViewBuilder
    private func eintrag(_ abzug: Abzug) -> some View {
        if hatGriff(abzug) {
            ArchivNeuestes(abzug: abzug) { offen = abzug }
        } else {
            Button { offen = abzug } label: { ArchivZeile(abzug: abzug) }.buttonStyle(.plain)
        }
    }

    private var liste: some View {
        List {
            ForEach(abzuege) { abzug in
                eintrag(abzug)
                    .deleteDisabled(hatGriff(abzug))
                    .listRowBackground(Farbe.grund)
                    .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 22, trailing: 20))
                    .listRowSeparator(.hidden)
            }
            .onDelete { indizes in
                for i in indizes { context.delete(abzuege[i]) }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .contentMargins(.top, 0, for: .scrollContent)
        .contentMargins(.bottom, 24, for: .scrollContent)
    }
}

/// Das neueste Foto über die ganze Breite, davor und danach am Streifengriff. Ein Tipp öffnet es.
struct ArchivNeuestes: View {
    let abzug: Abzug
    let oeffnen: () -> Void
    @State private var kante: CGFloat = 0.5
    @State private var vorher: UIImage?
    @State private var nachher: UIImage?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            foto
            Button(action: oeffnen) { ArchivText(abzug: abzug).contentShape(Rectangle()) }
                .buttonStyle(.plain)
        }
        .padding(.bottom, 6)
        .task(id: abzug.persistentModelID) {
            vorher = UIImage(data: abzug.vorher)
            nachher = UIImage(data: abzug.nachher)
        }
    }

    private var form: CGFloat {
        guard let g = vorher?.size, g.width > 0, g.height > 0 else { return 0.75 }
        return g.width / g.height
    }

    private var foto: some View {
        Farbe.flaeche
            .aspectRatio(form, contentMode: .fit)
            .overlay {
                if let vorher, let nachher {
                    VergleichFoto(original: vorher, vorschlag: nachher, kante: $kante, unterUhr: false,
                                  marken: (links: T("ergebnis.vorher"), rechts: T("ergebnis.nachher")), nurGriff: true)
                        .onTapGesture(perform: oeffnen)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

/// Befund, Tag und was geändert wurde, unter dem neuesten Foto.
struct ArchivText: View {
    let abzug: Abzug

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(BefundText.archivTitel(abzug.arten)).schrift(.abschnitt).foregroundStyle(Farbe.tinte).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Text(BefundText.tag(abzug.datum)).schrift(.neben).foregroundStyle(Farbe.leise).lineLimit(1).minimumScaleFactor(0.7)
            }
            if let mass = abzug.korrektur.flatMap(BefundText.mass) {
                Text(mass).schrift(.neben).monospacedDigit().foregroundStyle(Farbe.leise).fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Ein älterer Eintrag: Paar neben Befund, Maß und Tag; bei sehr großer Schrift untereinander. Fotos immer ganz, in ihrer eigenen Form.
struct ArchivZeile: View {
    let abzug: Abzug
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        let vorher = UIImage(data: abzug.vorher), nachher = UIImage(data: abzug.nachher)
        Group {
            if schrift.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) { titel(.textStark); tag }
                    ganz(vorher).overlay(alignment: .bottomLeading) { FotoMarke(text: T("ergebnis.vorher")).padding(10) }
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    ganz(nachher).overlay(alignment: .bottomLeading) { FotoMarke(text: T("ergebnis.nachher")).padding(10) }
                        .overlay(alignment: .topTrailing) { if let mass { FotoMarke(text: mass).padding(10) } }
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            } else {
                HStack(spacing: 16) {
                    let g = Self.klein(vorher?.size ?? CGSize(width: 3, height: 4))
                    HStack(spacing: 2) {
                        bild(vorher).frame(width: g.width, height: g.height)
                        bild(nachher).frame(width: g.width, height: g.height)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    // Gleich breit, egal welche Form die Fotos haben: Die Texte stehen untereinander.
                    .frame(width: Self.feld.width * 2 + 2, alignment: .leading)
                    VStack(alignment: .leading, spacing: 3) {
                        titel(.textStark)
                        massZeile
                        tag
                    }
                    Spacer(minLength: 0)
                }
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Platz eines kleinen Fotos.
    nonisolated static let feld = CGSize(width: 100, height: 118)
    nonisolated static func klein(_ bild: CGSize) -> CGSize { FotoMass.eingepasst(bild, in: feld).size }

    private func titel(_ stufe: Schrift) -> some View {
        Text(BefundText.archivTitel(abzug.arten)).schrift(stufe).foregroundStyle(Farbe.tinte).fixedSize(horizontal: false, vertical: true)
    }

    /// Was an diesem Foto wirklich geändert wurde: „+2 Stufen · 2,5°“.
    private var mass: String? { abzug.korrektur.flatMap(BefundText.mass) }

    @ViewBuilder
    private var massZeile: some View {
        if let mass { Text(mass).schrift(.neben).monospacedDigit().foregroundStyle(Farbe.leise).fixedSize(horizontal: false, vertical: true) }
    }

    private var tag: some View {
        Text(BefundText.tag(abzug.datum)).schrift(.neben).foregroundStyle(Farbe.leise).lineLimit(1).minimumScaleFactor(0.7)
    }

    /// In voller Breite, so hoch, wie das Foto es verlangt.
    private func ganz(_ b: UIImage?) -> some View {
        let form = b.map { $0.size.width / max(1, $0.size.height) } ?? 0.75
        return bild(b).aspectRatio(form, contentMode: .fit).frame(maxWidth: .infinity)
    }

    private func bild(_ b: UIImage?) -> some View {
        Farbe.flaeche
            .overlay { if let b { Image(uiImage: b).resizable() } }
            .clipped()
            .accessibilityHidden(true)
    }
}

/// Ein Archiv-Eintrag groß: Die Linie ziehen vergleicht davor und danach. Teilen und Löschen unten.
struct ArchivAnsicht: View {
    let abzug: Abzug
    let schliessen: () -> Void
    let loeschen: () -> Void
    @State private var kante: CGFloat = 0.5
    @State private var fragt = false
    @State private var teilen: TeilenZiel?
    @State private var vorher: UIImage?
    @State private var nachher: UIImage?
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        FotoSeite(bild: vorher?.size ?? CGSize(width: 4, height: 3), oberRand: FotoMass.oberRand([vorher, nachher]), zurueck: schliessen) { platz in
            if let vorher, let nachher {
                VergleichFoto(original: vorher, vorschlag: nachher, kante: $kante, unterUhr: platz.randlos,
                              marken: (links: T("ergebnis.vorher"), rechts: T("ergebnis.nachher")))
            } else {
                Farbe.flaeche
            }
        } inhalt: {
            VStack(alignment: .leading, spacing: 0) {
                if schrift.isAccessibilitySize {
                    WortPaar(links: T("ergebnis.vorher"), rechts: T("ergebnis.nachher")).padding(.top, -8).padding(.bottom, 10)
                }
                Satz(BefundText.archivTitel(abzug.arten))
                // Wie in der Liste: was an diesem Foto wirklich geändert wurde.
                if let mass = abzug.korrektur.flatMap(BefundText.mass) { Beitext(mass).padding(.top, 6) }
                Text(abzug.datum.local(date: .long, time: .shortened) + "\n" + T("archiv.klein")).schrift(.neben).foregroundStyle(Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 10)
            }
        } fuss: {
            VStack(spacing: 6) {
                HauptKnopf(titel: T("ergebnis.teilen")) {
                    if let url = Bildwerk.teilDatei(abzug.nachher, endung: "jpg") { teilen = TeilenZiel(datei: url) }
                }
                Button { fragt = true } label: {
                    Text(T("archiv.loeschen")).schrift(.text).foregroundStyle(Farbe.loeschen)
                        .frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .onAppear {
            vorher = UIImage(data: abzug.vorher)
            nachher = UIImage(data: abzug.nachher)
        }
        .sheet(item: $teilen) { TeilenBlatt(datei: $0.datei).presentationDetents([.medium, .large]) }
        .alert(T("archiv.loeschen.frage"), isPresented: $fragt) {
            Button(T("archiv.loeschen"), role: .destructive, action: loeschen)
            Button(T("allgemein.abbrechen"), role: .cancel) {}
        } message: {
            Text(T("archiv.loeschen.text"))
        }
    }
}
