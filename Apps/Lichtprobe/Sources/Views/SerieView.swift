import SwiftUI
import PhotosUI
import PhotoCore

/// Ein Foto der Serie mit eigenem Befund.
struct SerienBild: Identifiable {
    enum Lage { case gerichtet, gut, ansehen, weggelassen, gesichert }
    /// Was der Nutzer zu diesem Foto entschieden hat.
    enum Entscheidung { case offen, sichern, weglassen }

    let id = UUID()
    /// Leer nur bei den Beispielbildern für Bildschirmfotos.
    let item: PhotosPickerItem?
    /// Kleine Fassung (600 px) zum Rechnen und Zeigen.
    let vorschau: CIImage
    let vorher: UIImage
    var nachher: UIImage
    let befunde: [Befund]
    var korrektur: Korrektur
    /// Stufe selbst im Probestreifen gewählt: „Farbe mitrichten“ ändert dieses Foto nicht mehr.
    var selbstGewaehlt = false
    var entscheidung = Entscheidung.offen
    var gesichert = false

    /// Unscharf oder stark gekippt: Darüber entscheidet der Mensch.
    var brauchtBlick: Bool {
        befunde.contains { !$0.reparierbar || ($0.art == .horizont && abs($0.wert) > 6) }
    }

    var lage: Lage {
        if gesichert { return .gesichert }
        switch entscheidung {
        case .weglassen: return .weggelassen
        case .sichern: return .gerichtet
        case .offen:
            if brauchtBlick { return .ansehen }
            return korrektur == Korrektur() ? .gut : .gerichtet
        }
    }

    /// Prüft ein Foto und richtet die Vorschau. Farbe nur, wenn der Nutzer „Farbe mitrichten“ eingeschaltet hat.
    static func pruefen(_ original: CIImage, item: PhotosPickerItem? = nil, mitFarbe: Bool, lage: Messung? = nil) -> SerienBild? {
        let klein = Bildwerk.verkleinert(original, kante: 600)
        let befunde = BefundRegeln.befunde(aus: Bildwerk.labor.messen(original, lage: lage))
        let k = Korrektur.vorschlag(fuer: befunde, mitFarbe: mitFarbe)
        guard let vor = Bildwerk.ui(klein), let nach = Bildwerk.ui(Bildwerk.labor.anwenden(k, auf: klein)) else { return nil }
        return SerienBild(item: item, vorschau: klein, vorher: vor, nachher: nach, befunde: befunde, korrektur: k)
    }

    mutating func neueKorrektur(_ k: Korrektur) {
        korrektur = k
        gesichert = false
        if let bild = Bildwerk.ui(Bildwerk.labor.anwenden(k, auf: vorschau)) { nachher = bild }
    }
}

/// Serie: bis zu 50 Fotos auf einmal, jedes mit eigenem Befund. Was einen Blick braucht, steht zuerst und trägt einen Punkt.
/// Ein Hauptknopf fest über dem Menü: erst „N ansehen“, danach „N sichern“. Alles Weitere im Menü „…“. Nur mit Voll.
struct SerieView: View {
    @Environment(CoreServices.self) private var core
    @State private var auswahl: [PhotosPickerItem] = []
    @State private var bilder: [SerienBild] = []
    @State private var fortschritt = 0
    @State private var gesamt = 0
    @State private var arbeitet = false
    @State private var mitFarbe = false
    @State private var meldung: String?
    @State private var ansicht: SerienZiel?
    @State private var zeigeAuswahl = false

    struct SerienZiel: Identifiable { let id: UUID }

    private var zuSichern: [SerienBild] { bilder.filter { $0.lage == .gerichtet } }
    private var ansehen: [SerienBild] { bilder.filter { $0.lage == .ansehen } }
    private var sortiert: [SerienBild] { bilder.filter(\.brauchtBlick) + bilder.filter { !$0.brauchtBlick } }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    kopf
                    if !core.purchases.hasAccess || (bilder.isEmpty && !arbeitet) {
                        einstieg
                    } else {
                        raster
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            hauptknopf
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
        }
        .laborGrund()
        .photosPicker(isPresented: $zeigeAuswahl, selection: $auswahl, maxSelectionCount: AppRecipe.serieMax,
                      matching: .images, preferredItemEncoding: .current)
        .onChange(of: auswahl) { _, neu in
            guard !neu.isEmpty else { return }
            auswahl = []
            Task { await verarbeiten(neu) }
        }
        .onChange(of: mitFarbe) { _, _ in Task { await farbeUmstellen() } }
        .sheet(item: $ansicht) { ziel in
            SerienBildAnsicht(bilder: $bilder, id: ziel.id)
        }
        .task(id: core.purchases.hasAccess) { await beispielSerie() }
    }

    private var kopf: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("serie.titel"))
                    .font(Schrift.titel)
                    .foregroundStyle(Farbe.tinte)
                    .accessibilityAddTraits(.isHeader)
                if arbeitet {
                    Text(T("serie.arbeitet", fortschritt, gesamt)).etikett()
                } else if !bilder.isEmpty && core.purchases.hasAccess {
                    Text(T("serie.stand", bilder.count, zuSichern.count, ansehen.count)).etikett()
                }
            }
            Spacer(minLength: 8)
            if !bilder.isEmpty && !arbeitet && core.purchases.hasAccess { menue }
        }
        .padding(.top, 12)
    }

    private var menue: some View {
        Menu {
            if !ansehen.isEmpty && !zuSichern.isEmpty {
                Button(T("serie.sichernKnopf", zuSichern.count), systemImage: "square.and.arrow.down") { Task { await sichern() } }
            }
            Toggle(T("serie.farbe"), isOn: $mitFarbe)
            Button(T("serie.neu"), systemImage: "photo.on.rectangle") {
                bilder = []
                meldung = nil
            }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 20, weight: .regular))
                .foregroundStyle(Farbe.cyan)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(T("serie.mehr"))
    }

    /// Vor der Auswahl (und ohne Voll): was die Serie tut, mit Beispielfotos statt grauer Kästen.
    private var einstieg: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("serie.leer")).font(Schrift.text).foregroundStyle(Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
            LazyVGrid(columns: Self.spalten, spacing: 4) {
                ForEach(Array(["stadt", "wiese", "hund", "berge", "fruehstueck", "katze"].enumerated()), id: \.element) { i, name in
                    SerienKachel(bild: UIImage(named: "beispiel-\(name).jpg"), punkt: i == 0)
                }
            }
            .accessibilityHidden(true)
            if core.purchases.hasAccess {
                Toggle(isOn: $mitFarbe) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("serie.farbe")).font(Schrift.text).foregroundStyle(Farbe.tinte)
                        Text(T("serie.farbe.text")).font(Schrift.klein).foregroundStyle(Farbe.leise)
                    }
                }
                .tint(Farbe.cyan)
            } else {
                Text(T("serie.voll")).font(Schrift.text).foregroundStyle(Farbe.tinte)
            }
            if let meldung { Text(meldung).font(Schrift.klein).foregroundStyle(Farbe.cyan) }
        }
    }

    private static let spalten = Array(repeating: GridItem(.flexible(), spacing: 4), count: 3)

    private var raster: some View {
        VStack(alignment: .leading, spacing: 14) {
            LazyVGrid(columns: Self.spalten, spacing: 4) {
                ForEach(sortiert) { bild in
                    Button { ansicht = SerienZiel(id: bild.id) } label: {
                        SerienKachel(bild: bild.nachher, punkt: bild.lage == .ansehen, blass: bild.lage == .weggelassen)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("serie.bild", (bilder.firstIndex { $0.id == bild.id } ?? 0) + 1,
                                          T("serie.lage.\(String(describing: bild.lage))")))
                }
            }
            if let meldung {
                Text(meldung).font(Schrift.klein).foregroundStyle(Farbe.cyan)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private var hauptknopf: some View {
        if !core.purchases.hasAccess {
            HauptKnopf(titel: T("serie.vollAnsehen")) { core.isPaywallPresented = true }
        } else if arbeitet {
            ProgressView(value: Double(fortschritt), total: Double(max(1, gesamt))).tint(Farbe.cyan).frame(height: 54)
        } else if bilder.isEmpty {
            HauptKnopf(titel: T("serie.waehlen", AppRecipe.serieMax)) { zeigeAuswahl = true }
        } else if let erstes = sortiert.first(where: { $0.lage == .ansehen }) {
            HauptKnopf(titel: T("serie.ansehenKnopf", ansehen.count)) { ansicht = SerienZiel(id: erstes.id) }
        } else if !zuSichern.isEmpty {
            HauptKnopf(titel: T("serie.sichernKnopf", zuSichern.count)) { Task { await sichern() } }
        } else {
            HauptKnopf(titel: T("serie.waehlen", AppRecipe.serieMax)) { zeigeAuswahl = true }
        }
    }

    /// Nur für Bildschirmfotos (`-seedDemo YES -startTab serien`): zwölf verschiedene gemeinfreie Fotos, einige absichtlich
    /// dunkel, hell, schief oder unscharf. Horizont ist hier vorgegeben, weil die Bilderkennung im Simulator langsam ist.
    private func beispielSerie() async {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), bilder.isEmpty, core.purchases.hasAccess else { return }
        bilder = await Task.detached(priority: .userInitiated) {
            let liste: [(name: String, licht: Double, schief: Double, weich: Double)] = [
                ("meer", 0.8, 0, 0), ("wiese", -1.4, 0, 0), ("hund", 0, 0, 0), ("berge", 0, 3, 0), ("katze", 0, 0, 5), ("stadt", -1.6, 0, 0),
                ("kaefer", 0, 0, 0), ("strick", 0, 0, 0), ("fruehstueck", 0, 0, 6), ("jeans", -1.2, 0, 0), ("uhr", 0, 0, 0), ("salat", 0.9, 8, 0)
            ]
            return liste.compactMap { b in
                var bild = Bildwerk.verkleinert(Bildwerk.beispiel(b.name), kante: 360)
                let rand = bild.extent
                bild = Bildwerk.labor.anwenden(Korrektur(drehungGrad: b.schief, belichtung: b.licht), auf: bild)
                if b.weich > 0 { bild = bild.clampedToExtent().applyingGaussianBlur(sigma: b.weich / 2).cropped(to: rand) }
                let lage = Messung(helligkeit: 0, horizontGrad: b.schief == 0 ? nil : b.schief, gesichtHelligkeit: nil, blauRot: 1, kantenbreite: nil)
                return SerienBild.pruefen(bild, mitFarbe: false, lage: lage)
            }
        }.value
        Bildwerk.fotoBereit()
    }

    /// Jedes Foto bekommt seinen eigenen Befund und Vorschlag. Ladefehler werden gezählt und gemeldet.
    private func verarbeiten(_ items: [PhotosPickerItem]) async {
        arbeitet = true
        bilder = []
        gesamt = items.count
        fortschritt = 0
        meldung = nil
        var nichtGeladen = 0
        let farbe = mitFarbe
        for item in items {
            fortschritt += 1
            guard let daten = try? await item.loadTransferable(type: Data.self) else { nichtGeladen += 1; continue }
            let neu = await Task.detached(priority: .userInitiated) {
                Bildwerk.bild(aus: daten).flatMap { SerienBild.pruefen($0, item: item, mitFarbe: farbe) }
            }.value
            if let neu { bilder.append(neu) } else { nichtGeladen += 1 }
        }
        arbeitet = false
        if nichtGeladen > 0 { meldung = T("serie.nichtGeladen", nichtGeladen) }
        if !bilder.isEmpty { core.notePositiveMoment() }
    }

    /// „Farbe mitrichten“ umgelegt: Vorschläge neu rechnen, selbst gewählte Stufen bleiben.
    private func farbeUmstellen() async {
        guard !bilder.isEmpty, !arbeitet else { return }
        let alt = bilder, farbe = mitFarbe
        let neu = await Task.detached(priority: .userInitiated) {
            alt.map { bild in
                let k = Korrektur.vorschlag(fuer: bild.befunde, mitFarbe: farbe)
                guard !bild.selbstGewaehlt, k != bild.korrektur else { return bild }
                var kopie = bild
                kopie.neueKorrektur(k)
                return kopie
            }
        }.value
        // Einzeln eintragen, damit eine Entscheidung, die inzwischen fiel, erhalten bleibt.
        for kopie in neu {
            guard let i = bilder.firstIndex(where: { $0.id == kopie.id }), !bilder[i].selbstGewaehlt,
                  bilder[i].korrektur != kopie.korrektur else { continue }
            bilder[i].korrektur = kopie.korrektur
            bilder[i].nachher = kopie.nachher
            bilder[i].gesichert = false
        }
    }

    /// Volle Auflösung je Foto neu laden, richten, als Kopie in Fotos sichern. Sagt genau, was nicht geklappt hat.
    private func sichern() async {
        let liste = zuSichern
        arbeitet = true
        meldung = nil
        gesamt = liste.count
        fortschritt = 0
        var gut = 0, schlecht = 0
        for bild in liste {
            fortschritt += 1
            guard let item = bild.item, let daten = try? await item.loadTransferable(type: Data.self) else { schlecht += 1; continue }
            let k = bild.korrektur
            let datei = await Task.detached(priority: .userInitiated) {
                Bildwerk.bild(aus: daten).flatMap { Bildwerk.datei(k, original: $0, quelle: daten) }
            }.value
            guard let datei else { schlecht += 1; continue }
            switch await Bildwerk.inFotosSichern(datei) {
            case .gesichert:
                gut += 1
                if let i = bilder.firstIndex(where: { $0.id == bild.id }) { bilder[i].gesichert = true }
            case .fehler:
                schlecht += 1
            case .keinRecht:
                arbeitet = false
                meldung = T("ergebnis.keinRecht")
                return
            }
        }
        arbeitet = false
        meldung = schlecht == 0 ? T("serie.gesichert", gut) : T("serie.teilsGesichert", gut, schlecht)
        if gut > 0 { Haptics.success() }
    }
}

/// Ein Feld des Rasters: Foto quadratisch, Ecken 8, gelber Punkt nur, wenn ein Blick nötig ist.
struct SerienKachel: View {
    let bild: UIImage?
    var punkt = false
    var blass = false

    var body: some View {
        Farbe.flaeche
            .aspectRatio(1, contentMode: .fit)
            .overlay { if let bild { Image(uiImage: bild).resizable().scaledToFill() } }
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(alignment: .topTrailing) {
                if punkt {
                    Circle().fill(Farbe.hinweis)
                        .frame(width: 8, height: 8)
                        .padding(1.5)
                        .background(Color.white, in: Circle())
                        .padding(6)
                }
            }
            .opacity(blass ? 0.3 : 1)
            .contentShape(Rectangle())
            .accessibilityElement()
    }
}

/// Großansicht eines Serienbildes mit Entscheidung: sichern, weglassen oder im Probestreifen selbst einstellen.
/// Nach der Entscheidung folgt gleich das nächste Foto, das einen Blick braucht.
struct SerienBildAnsicht: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var bilder: [SerienBild]
    @State var id: UUID
    @State private var vorher = false
    @State private var streifen: StreifenZiel?

    private var stelle: Int? { bilder.firstIndex { $0.id == id } }
    private var offen: Int { bilder.filter { $0.lage == .ansehen }.count }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(offen > 0 ? T("serie.nochAnsehen", offen) : T("serie.titel")).etikett()
                Spacer()
                Button(T("streifen.fertig")) { dismiss() }
                    .font(Schrift.etikett)
                    .foregroundStyle(Farbe.cyan)
                    .frame(minHeight: 44)
            }
            if let stelle { inhalt(bilder[stelle], stelle) }
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .laborGrund()
        .sheet(item: $streifen) { ziel in
            if let stelle {
                ProbestreifenView(vorschau: bilder[stelle].vorschau, befunde: bilder[stelle].befunde,
                                  korrektur: bilder[stelle].korrektur, ziel: ziel) { k in
                    bilder[stelle].neueKorrektur(k)
                    bilder[stelle].selbstGewaehlt = true
                    bilder[stelle].entscheidung = .sichern
                }
            }
        }
    }

    @ViewBuilder
    private func inhalt(_ bild: SerienBild, _ stelle: Int) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Image(uiImage: vorher ? bild.vorher : bild.nachher)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(alignment: .bottomTrailing) { HaltenPille(vorher: vorher) }
                    .onLongPressGesture(minimumDuration: 0.05, maximumDistance: 40, perform: {}, onPressingChanged: { vorher = $0 })
                    .accessibilityLabel(T("ergebnis.bild"))
                if bild.befunde.isEmpty {
                    Text(T("befund.keiner")).font(Schrift.text).foregroundStyle(Farbe.tinte)
                }
                ForEach(bild.befunde) { b in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Circle().fill(Farbe.marke(b.art)).frame(width: 8, height: 8)
                        Text(BefundText.ergebnis(b, korrektur: bild.korrektur))
                            .font(Schrift.text)
                            .foregroundStyle(Farbe.tinte)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Button(T("streifen.mini")) {
                    streifen = StreifenZiel(art: bild.befunde.first(where: \.reparierbar)?.art ?? .dunkel)
                }
                .font(.callout)
                .foregroundStyle(Farbe.cyan)
                .frame(minHeight: 44)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        HauptKnopf(titel: T(bild.lage == .ansehen ? "serie.trotzdem" : "serie.mitnehmen")) { entscheiden(.sichern, stelle) }
        NebenKnopf(titel: T("serie.weglassen")) { entscheiden(.weglassen, stelle) }
    }

    /// Merkt die Entscheidung und zeigt das nächste offene Foto; gibt es keines mehr, schließt die Ansicht.
    private func entscheiden(_ wahl: SerienBild.Entscheidung, _ stelle: Int) {
        bilder[stelle].entscheidung = wahl
        vorher = false
        if let naechstes = bilder.first(where: { $0.lage == .ansehen }) { id = naechstes.id } else { dismiss() }
    }
}
