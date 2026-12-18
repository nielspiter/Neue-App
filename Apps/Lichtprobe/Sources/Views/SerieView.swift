import SwiftUI
import PhotosUI
import PhotoCore

/// Ein Foto der Serie mit eigenem Befund.
struct SerienBild: Identifiable {
    enum Lage { case gerichtet, gut, ansehen }
    let id = UUID()
    /// Leer nur bei den Beispielbildern für Bildschirmfotos.
    let item: PhotosPickerItem?
    let vorher: UIImage
    let nachher: UIImage
    let befunde: [Befund]
    let korrektur: Korrektur

    var lage: Lage {
        if befunde.contains(where: { !$0.reparierbar }) { return .ansehen }
        if befunde.contains(where: { $0.art == .horizont && abs($0.wert) > 6 }) { return .ansehen }
        return befunde.isEmpty ? .gut : .gerichtet
    }
}

/// Serie (Platz 1: Filmstreifen): bis zu 50 Fotos einer Reihe, jedes mit eigenem Befund, gleiche Richtung.
/// Unten „19 sichern · 5 ansehen“. Nur mit Voll.
struct SerieView: View {
    @Environment(CoreServices.self) private var core
    @State private var auswahl: [PhotosPickerItem] = []
    @State private var bilder: [SerienBild] = []
    @State private var fortschritt = 0
    @State private var arbeitet = false
    @State private var gesichert: Int?
    @State private var ansicht: SerienBild?

    private var zuSichern: [SerienBild] { bilder.filter { $0.lage == .gerichtet } }
    private var ansehen: [SerienBild] { bilder.filter { $0.lage == .ansehen } }
    /// „Ansehen“ zuerst (Zweitprüfer + Astra Runde 1): was Aufmerksamkeit braucht, steht oben links.
    private var sortiert: [(nr: Int, bild: SerienBild)] {
        let nummeriert = bilder.enumerated().map { (nr: $0.offset + 1, bild: $0.element) }
        return nummeriert.filter { $0.bild.lage == .ansehen } + nummeriert.filter { $0.bild.lage != .ansehen }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("serie.titel"))
                        .font(Schrift.titel)
                        .foregroundStyle(Farbe.tinte)
                        .padding(.top, 12)
                        .accessibilityAddTraits(.isHeader)
                    if !core.purchases.hasAccess {
                        gesperrt
                    } else if bilder.isEmpty && !arbeitet {
                        waehlen
                    } else {
                        filmstreifen
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .laborGrund()
            .toolbar(.hidden, for: .navigationBar)
            .onChange(of: auswahl) { _, neu in
                guard !neu.isEmpty else { return }
                Task { await verarbeiten(neu) }
            }
            .sheet(item: $ansicht) { bild in
                SerienBildAnsicht(bild: bild)
            }
            .task(id: core.purchases.hasAccess) { await beispielSerie() }
        }
    }

    private var gesperrt: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("serie.leer")).font(Schrift.text).foregroundStyle(Farbe.leise)
            Filmrand(zahl: 6)
            Text(T("serie.voll")).font(Schrift.text).foregroundStyle(Farbe.tinte)
            HauptKnopf(titel: T("serie.vollAnsehen")) { core.isPaywallPresented = true }
        }
    }

    private var waehlen: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("serie.leer")).font(Schrift.text).foregroundStyle(Farbe.leise)
            Filmrand(zahl: 6)
            PhotosPicker(selection: $auswahl, maxSelectionCount: AppRecipe.serieMax, matching: .images) {
                Text(T("serie.waehlen", AppRecipe.serieMax))
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .foregroundStyle(Farbe.aufKnopf)
                    .background(Farbe.knopf, in: Capsule())
            }
        }
    }

    private var filmstreifen: some View {
        VStack(alignment: .leading, spacing: 14) {
            if arbeitet {
                Text(T("serie.arbeitet", fortschritt, auswahl.count)).etikett(Farbe.leise)
            } else {
                Text(T("serie.stand", bilder.count, zuSichern.count, ansehen.count)).etikett()
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 6) {
                ForEach(sortiert, id: \.bild.id) { eintrag in
                    Button { ansicht = eintrag.bild } label: { rahmen(eintrag.nr, eintrag.bild) }
                        .buttonStyle(.plain)
                }
            }
            if !arbeitet {
                if let erstes = ansehen.first {
                    NebenKnopf(titel: T("serie.ansehenKnopf", ansehen.count)) { ansicht = erstes }
                }
                HauptKnopf(titel: T("serie.sichern", zuSichern.count, ansehen.count), aktiv: !zuSichern.isEmpty) {
                    Task { await sichern() }
                }
                if let gesichert {
                    Text(T("serie.gesichert", gesichert)).font(Schrift.wert).foregroundStyle(Farbe.cyan)
                }
                NebenKnopf(titel: T("serie.neu")) {
                    bilder = []; auswahl = []; gesichert = nil
                }
            }
        }
    }

    /// Ein Bild als Kontaktbogen-Feld: schwarzer Rand mit Randnummer, Zeichen für die Lage.
    private func rahmen(_ nr: Int, _ bild: SerienBild) -> some View {
        VStack(spacing: 0) {
            Image(uiImage: bild.nachher)
                .resizable()
                .scaledToFill()
                .frame(height: 92)
                .clipped()
            HStack {
                Text(String(format: "%02d", nr)).font(Schrift.etikett).foregroundStyle(Color(white: 0.85))
                Spacer()
                lageZeichen(bild.lage)
            }
            .padding(.horizontal, 6)
            .frame(height: 26)
        }
        .padding(4)
        .background(Color.black)
        .accessibilityElement()
        .accessibilityLabel(T("serie.bild", nr, T("serie.lage.\(String(describing: bild.lage))")))
    }

    @ViewBuilder
    private func lageZeichen(_ lage: SerienBild.Lage) -> some View {
        switch lage {
        case .gerichtet:
            Image(systemName: "checkmark.circle.fill").font(.system(size: 16)).foregroundStyle(.white, Farbe.cyan)
        case .gut:
            Image(systemName: "checkmark.circle").font(.system(size: 16)).foregroundStyle(Color(white: 0.85))
        case .ansehen:
            Image(systemName: "exclamationmark.circle.fill").font(.system(size: 16)).foregroundStyle(Color.black, Farbe.gelb)
        }
    }

    /// Nur für Bildschirmfotos (`-seedDemo YES -startTab serien`): zwölf Abwandlungen des Beispielbildes.
    /// Klein (320 Punkte) und erst nach dem ersten Bild des Bildschirms: in voller Größe blieb der Bildschirm leer,
    /// Stück für Stück zeigte das Foto eine halbe Serie (Bildschirmfotos 18.12.). Alle zwölf erscheinen zusammen.
    private func beispielSerie() async {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), bilder.isEmpty, core.purchases.hasAccess else { return }
        try? await Task.sleep(for: .milliseconds(150))
        let basis = Bildwerk.verkleinert(Bildwerk.beispiel(), kante: 320)
        let lage = Bildwerk.labor.messen(basis)
        var neu: [SerienBild] = []
        for i in 0..<12 {
            var abwandlung = Korrektur()
            abwandlung.belichtung = [-1.2, 0, -0.6, 0.9, 0, -0.3][i % 6]
            abwandlung.waerme = i % 4 == 0 ? -900 : 0
            var bild = Bildwerk.labor.anwenden(abwandlung, auf: basis)
            if i == 4 || i == 9 { bild = bild.applyingGaussianBlur(sigma: 6).cropped(to: basis.extent) }
            let befunde = BefundRegeln.befunde(aus: Bildwerk.labor.messen(bild, lage: lage))
            let k = Korrektur.vorschlag(fuer: befunde)
            guard let vor = Bildwerk.ui(bild), let nach = Bildwerk.ui(Bildwerk.labor.anwenden(k, auf: bild)) else { continue }
            neu.append(SerienBild(item: nil, vorher: vor, nachher: nach, befunde: befunde, korrektur: k))
        }
        bilder = neu
    }

    /// Jedes Foto bekommt seinen eigenen Befund und Vorschlag.
    private func verarbeiten(_ items: [PhotosPickerItem]) async {
        arbeitet = true
        bilder = []
        fortschritt = 0
        gesichert = nil
        for item in items {
            fortschritt += 1
            guard let daten = try? await item.loadTransferable(type: Data.self),
                  let bild = Bildwerk.bild(aus: daten) else { continue }
            let klein = Bildwerk.verkleinert(bild, kante: 600)
            let befunde = BefundRegeln.befunde(aus: Bildwerk.labor.messen(klein))
            let k = Korrektur.vorschlag(fuer: befunde)
            guard let vor = Bildwerk.ui(klein), let nach = Bildwerk.ui(Bildwerk.labor.anwenden(k, auf: klein)) else { continue }
            bilder.append(SerienBild(item: item, vorher: vor, nachher: nach, befunde: befunde, korrektur: k))
        }
        arbeitet = false
        core.notePositiveMoment()
    }

    /// Volle Auflösung je Foto neu laden, richten, als Kopie in Fotos sichern.
    private func sichern() async {
        arbeitet = true
        var n = 0
        fortschritt = 0
        for bild in zuSichern {
            fortschritt += 1
            guard let item = bild.item,
                  let daten = try? await item.loadTransferable(type: Data.self),
                  let original = Bildwerk.bild(aus: daten),
                  let jpeg = Bildwerk.jpeg(Bildwerk.labor.anwenden(bild.korrektur, auf: original)) else { continue }
            if await Bildwerk.inFotosSichern(jpeg) { n += 1 }
        }
        gesichert = n
        arbeitet = false
    }
}

/// Großansicht eines Serienbildes: Vorher/Nachher und Befund.
struct SerienBildAnsicht: View {
    @Environment(\.dismiss) private var dismiss
    let bild: SerienBild
    @State private var vorher = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(T(vorher ? "ergebnis.vorher" : "ergebnis.nachher")).etikett()
                Spacer()
                Button(T("streifen.fertig")) { dismiss() }
                    .font(Schrift.etikett)
                    .foregroundStyle(Farbe.cyan)
                    .frame(minHeight: 44)
            }
            Image(uiImage: vorher ? bild.vorher : bild.nachher)
                .resizable()
                .scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .onLongPressGesture(minimumDuration: 0.05, maximumDistance: 40, perform: {}, onPressingChanged: { vorher = $0 })
            Text(T("ergebnis.halten")).etikett(Farbe.leise)
            if bild.befunde.isEmpty {
                Text(T("befund.keiner")).font(Schrift.text).foregroundStyle(Farbe.tinte)
            }
            ForEach(bild.befunde) { b in
                HStack(alignment: .firstTextBaseline) {
                    Circle().fill(Farbe.marke(b.art)).frame(width: 10, height: 10)
                    Text(b.reparierbar ? BefundText.erledigt(b) : BefundText.titel(b.art) + " – " + T("befund.nichtReparierbar"))
                        .font(Schrift.text)
                        .foregroundStyle(Farbe.tinte)
                }
            }
            Spacer()
        }
        .padding(18)
        .laborGrund()
    }
}

/// Leerer Filmstreifen mit Randnummern (Markenzeichen der Serie).
struct Filmrand: View {
    let zahl: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...zahl, id: \.self) { i in
                VStack(spacing: 0) {
                    Rectangle().fill(Color(white: 0.22 + Double(i % 3) * 0.12)).frame(height: 54)
                    Text(String(format: "%02d", i))
                        .font(Schrift.etikett)
                        .foregroundStyle(Color(white: 0.8))
                        .frame(height: 20)
                }
                .padding(3)
                .background(Color.black)
            }
        }
        .accessibilityHidden(true)
    }
}
