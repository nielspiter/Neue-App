import SwiftUI
import PhotosUI
import PhotoCore

/// Ein Foto der Serie mit eigenem Befund.
struct SerienBild: Identifiable {
    enum Lage { case gerichtet, gut, ansehen }
    let id = UUID()
    let item: PhotosPickerItem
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
                    .foregroundStyle(Farbe.aufCyan)
                    .background(Farbe.cyan)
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
                ForEach(Array(bilder.enumerated()), id: \.element.id) { index, bild in
                    Button { ansicht = bild } label: { rahmen(index + 1, bild) }
                        .buttonStyle(.plain)
                }
            }
            if !arbeitet {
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
            Circle().stroke(Color(white: 0.85), lineWidth: 2).frame(width: 12, height: 12)
        case .ansehen:
            Circle().fill(Color.white).overlay(Circle().stroke(Farbe.cyan, lineWidth: 3)).frame(width: 16, height: 16)
        }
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
            guard let daten = try? await bild.item.loadTransferable(type: Data.self),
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
