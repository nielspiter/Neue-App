import SwiftUI
import SwiftData
import PhotoCore

/// Archiv: jedes gerichtete Foto davor und danach, neueste oben. Nur auf diesem Gerät gespeichert.
/// Die Spalten „Vorher“ und „Nachher“ bleiben beim Rollen stehen.
struct ArchivView: View {
    let onWaehlen: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var schrift
    @State private var offen: Abzug?
    private static let paar = Bildwerk.fertigesPaar("kueste")
    @Query(sort: \Abzug.datum, order: .reverse) private var abzuege: [Abzug]

    private var gross: Bool { schrift.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SeitenKopf(titel: T("archiv.titel")).padding(.horizontal, 20)
            if !gross { spalten.padding(.horizontal, 20).padding(.top, 11).padding(.bottom, 12) }
            if abzuege.isEmpty { leer } else { liste.deckendeLeiste() }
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

    private var spalten: some View {
        HStack(spacing: 3) {
            Text(T("ergebnis.vorher")).frame(maxWidth: .infinity, alignment: .leading)
            Text(T("ergebnis.nachher")).frame(maxWidth: .infinity, alignment: .leading)
        }
        .schrift(.neben)
        .foregroundStyle(Farbe.leise)
        .accessibilityHidden(true)
    }

    // MARK: Noch nichts gerichtet

    private var leer: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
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

    /// Rechter Teil des Küstenfotos, dort steht die Kuh.
    private func beispielHaelfte(_ bild: UIImage?) -> some View {
        GeometryReader { geo in
            if let bild {
                let r = FotoMass.gefuellt(bild.size, in: geo.size)
                Image(uiImage: bild).resizable()
                    .frame(width: r.width, height: r.height)
                    .offset(x: (geo.size.width - r.width) * 0.82, y: r.minY)
            }
        }
        .background(Farbe.flaeche)
        .clipped()
    }

    // MARK: Liste

    private var liste: some View {
        List {
            ForEach(abzuege) { abzug in
                Button { offen = abzug } label: { ArchivZeile(abzug: abzug) }
                    .buttonStyle(.plain)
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

/// Ein Eintrag: Befund und Tag, darunter das Bildpaar.
struct ArchivZeile: View {
    let abzug: Abzug
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        let vorher = UIImage(data: abzug.vorher), nachher = UIImage(data: abzug.nachher)
        VStack(alignment: .leading, spacing: 8) {
            if schrift.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 2) { titel; tag }
                bild(vorher, 220).overlay(alignment: .bottomLeading) { FotoMarke(text: T("ergebnis.vorher")).padding(10) }
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                bild(nachher, 220).overlay(alignment: .bottomLeading) { FotoMarke(text: T("ergebnis.nachher")).padding(10) }
                    .overlay(alignment: .topTrailing) { mass.padding(10) }
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    titel
                    Spacer(minLength: 8)
                    tag
                }
                HStack(spacing: 3) {
                    bild(vorher, 131)
                    bild(nachher, 131)
                }
                .overlay(alignment: .bottomTrailing) { mass.padding(8) }
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var titel: some View {
        Text(BefundText.archivTitel(abzug.arten)).schrift(.textStark).foregroundStyle(Farbe.tinte).fixedSize(horizontal: false, vertical: true)
    }

    /// Was an diesem Foto wirklich geändert wurde: „+2 Stufen · 2,5°“.
    @ViewBuilder
    private var mass: some View {
        if let text = abzug.korrektur.flatMap(BefundText.mass) { FotoMarke(text: text) }
    }

    private var tag: some View {
        Text(BefundText.tag(abzug.datum)).schrift(.neben).foregroundStyle(Farbe.leise).lineLimit(1).minimumScaleFactor(0.7)
    }

    private func bild(_ b: UIImage?, _ hoehe: CGFloat) -> some View {
        Farbe.flaeche
            .frame(maxWidth: .infinity)
            .frame(height: hoehe)
            .overlay { if let b { Image(uiImage: b).resizable().scaledToFill() } }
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
