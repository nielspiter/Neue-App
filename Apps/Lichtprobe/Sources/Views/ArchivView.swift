import SwiftUI
import SwiftData
import PhotoCore

/// Archiv: jedes gerichtete Foto davor und danach. Das neueste Paar steht groß oben, ältere klein darunter. Nur auf diesem Gerät gespeichert.
struct ArchivView: View {
    let onWaehlen: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var schrift
    @State private var offen: Abzug?
    /// Gerade Gelöschtes, das „Rückgängig“ zurückholt. Nur solange diese Seite offen ist.
    @State private var geloescht: [AbzugKopie] = []
    @State private var fehler = false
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
        .safeAreaInset(edge: .bottom, spacing: 0) { if !geloescht.isEmpty { rueckgaengig } }
        .onDisappear { geloescht = [] }
        .alert(T("archiv.fehler"), isPresented: $fehler) { Button(T("allgemein.schliessen"), role: .cancel) {} }
        .fullScreenCover(item: $offen) { abzug in
            ArchivAnsicht(abzug: abzug, schliessen: { offen = nil }) {
                offen = nil
                // Erst löschen, wenn die Seite zu ist: Sie zeigt den Eintrag noch, während sie verschwindet.
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(600))
                    loeschen(abzug)
                }
            }
        }
        .task(id: abzuege.count) {
            // Nur für Bildschirmfotos (`-shotArchivOffen YES`).
            if UserDefaults.standard.bool(forKey: "shotArchivOffen"), abzuege.count > 3 { offen = abzuege.dropFirst().first }
            // `-shotArchivGeloescht YES`: die Zeile „Rückgängig“.
            if UserDefaults.standard.bool(forKey: "shotArchivGeloescht"), abzuege.count > 3, geloescht.isEmpty { loeschen(abzuege[1]) }
        }
    }

    private func loeschen(_ abzug: Abzug) {
        guard let kopie = AbzugKopie.vorDemLoeschen(abzug) else { return }
        context.delete(abzug)
        guard context.sichern() else {
            fehler = true
            return
        }
        geloescht.append(kopie)
        AccessibilityNotification.Announcement("\(T("archiv.geloescht")). \(T("allgemein.rueckgaengig"))").post()
    }

    /// Bleibt stehen, bis jemand zurückholt, schließt oder die Seite verlässt. Bei großer Schrift steht der Satz allein in seiner Zeile.
    private var rueckgaengig: some View {
        let anordnung = gross ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
        return anordnung {
            Text(T("archiv.geloescht")).schrift(.text).foregroundStyle(Farbe.tinte).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 12) {
                Verweis(titel: T("allgemein.rueckgaengig"), stark: true) {
                    Haptics.tick()
                    guard let kopie = geloescht.last else { return }
                    context.insert(kopie.eintrag())
                    // Erst wenn es wirklich wieder da ist, verschwindet das Angebot.
                    if context.sichern() { geloescht.removeLast() } else { fehler = true }
                }
                Button { geloescht = [] } label: {
                    Image(systemName: "xmark").font(.system(size: 15, weight: .semibold)).foregroundStyle(Farbe.leise)
                        .frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("allgemein.schliessen"))
            }
        }
        .padding(.leading, 20)
        .padding(.trailing, 8)
        .padding(.vertical, 6)
        .background(Farbe.flaeche)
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

    private var liste: some View {
        List {
            ForEach(abzuege) { abzug in
                Button { offen = abzug } label: { ArchivZeile(abzug: abzug, neuestes: abzug.persistentModelID == abzuege.first?.persistentModelID) }
                    .buttonStyle(.plain)
                    .listRowBackground(Farbe.grund)
                    .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 22, trailing: 20))
                    .listRowSeparator(.hidden)
            }
            .onDelete { indizes in
                for abzug in indizes.map({ abzuege[$0] }) { loeschen(abzug) }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .contentMargins(.top, 0, for: .scrollContent)
        .contentMargins(.bottom, 24, for: .scrollContent)
    }
}

/// Ein Eintrag. Das neueste Paar füllt die Breite; ältere stehen klein neben Befund, Maß und Tag. Fotos immer ganz, in ihrer eigenen Form.
struct ArchivZeile: View {
    let abzug: Abzug
    var neuestes = false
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
            } else if neuestes {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 3) {
                        ganz(vorher).overlay(alignment: .bottomLeading) { FotoMarke(text: T("ergebnis.vorher")).padding(10) }
                        ganz(nachher).overlay(alignment: .bottomLeading) { FotoMarke(text: T("ergebnis.nachher")).padding(10) }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        titel(.abschnitt)
                        Spacer(minLength: 8)
                        tag
                    }
                    massZeile.padding(.top, -6)
                }
                .padding(.bottom, 6)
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
    nonisolated static let feld = CGSize(width: 88, height: 118)
    nonisolated static func klein(_ bild: CGSize) -> CGSize { FotoMass.eingepasst(bild, in: feld).size }

    private func titel(_ stufe: Schrift) -> some View {
        Text(BefundText.archivTitel(abzug.arten, korrektur: abzug.korrektur)).schrift(stufe).foregroundStyle(Farbe.tinte).fixedSize(horizontal: false, vertical: true)
    }

    /// Was an diesem Foto wirklich geändert wurde: „+2 Stufen · 2,5°“.
    private var mass: String? { abzug.korrektur.flatMap(BefundText.mass) }

    @ViewBuilder
    private var massZeile: some View {
        if let mass { Text(mass).schrift(.neben).monospacedDigit().foregroundStyle(Farbe.leise).fixedSize(horizontal: false, vertical: true) }
    }

    private var tag: some View {
        Text(BefundText.tagUndUhrzeit(abzug.datum)).schrift(.neben).foregroundStyle(Farbe.leise).lineLimit(1).minimumScaleFactor(0.7)
    }

    /// In voller Breite, so hoch, wie das Foto es verlangt.
    private func ganz(_ b: UIImage?) -> some View {
        let form = b.map { $0.size.width / max(1, $0.size.height) } ?? 0.75
        return bild(b).aspectRatio(form, contentMode: .fit).frame(maxWidth: .infinity)
    }

    private func bild(_ b: UIImage?) -> some View {
        Farbe.flaeche
            .overlay { if let b { Image(uiImage: b).resizable().scaledToFill() } }
            .clipped()
            .accessibilityHidden(true)
    }
}

/// Ein Archiv-Eintrag groß. Hochformat: Die Linie ziehen vergleicht davor und danach. Querformat: beide Fotos ganz untereinander, wenn sie passen.
/// Teilen und Löschen unten.
struct ArchivAnsicht: View {
    let abzug: Abzug
    let schliessen: () -> Void
    let loeschen: () -> Void
    @State private var kante: CGFloat = 0.5
    @State private var teilen: TeilenZiel?
    @State private var fehler = false
    @State private var vorher: UIImage?
    @State private var nachher: UIImage?
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        GeometryReader { geo in
            let ganz = geo.size.height + geo.safeAreaInsets.top + geo.safeAreaInsets.bottom
            let gross = schrift.isAccessibilitySize
            // Untereinander nur, wenn beide dieselbe Form haben; sonst würde eines verzerrt.
            let gleich: Bool = VergleichFoto.gleicheForm(vorher?.size ?? .zero, nachher?.size ?? .zero)
            seite(zweimal: !gross && gleich && vorher.map { FotoMass.passtZweimal($0.size, breite: geo.size.width, ganz: ganz) } ?? false)
        }
        .grund()
    }

    private func seite(zweimal: Bool) -> some View {
        FotoSeite(bild: vorher?.size ?? CGSize(width: 4, height: 3), oberRand: FotoMass.oberRand(zweimal ? [vorher] : [vorher, nachher]),
                  zurueck: schliessen, art: zweimal ? .stapel : .normal) { platz in
            if let vorher, let nachher, zweimal {
                VStack(spacing: 2) {
                    ganzes(vorher, "ergebnis.vorher")
                    ganzes(nachher, "ergebnis.nachher")
                }
            } else if let vorher, let nachher {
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
                Satz(BefundText.archivTitel(abzug.arten, korrektur: abzug.korrektur))
                // Wie in der Liste: was an diesem Foto wirklich geändert wurde, und wann.
                Text(BefundText.archivZeile(abzug.korrektur, abzug.datum)).schrift(.neben).monospacedDigit().foregroundStyle(Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 6)
                if fehler { Beitext(T("teilen.fehler")).padding(.top, 10) }
            }
        } fuss: {
            VStack(spacing: 6) {
                HauptKnopf(titel: T("ergebnis.teilen")) {
                    let url = Bildwerk.teilDatei(abzug.nachher, endung: "jpg")
                    teilen = url.map { TeilenZiel(datei: $0) }
                    fehler = url == nil
                }
                // Keine Rückfrage: Im Archiv steht danach „Rückgängig“.
                Button(action: loeschen) {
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
    }

    private func ganzes(_ bild: UIImage, _ wort: String) -> some View {
        Image(uiImage: bild).resizable()
            .overlay(alignment: .bottomLeading) { FotoMarke(text: T(wort)).padding(12) }
            .accessibilityElement()
            .accessibilityLabel(T(wort))
    }
}
