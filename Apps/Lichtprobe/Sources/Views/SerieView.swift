import SwiftUI
import PhotosUI
import CoreImage.CIFilterBuiltins
import PhotoCore
import UniformTypeIdentifiers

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

    /// Was die gesicherte Kopie nicht mehr kann (Live, HDR, …).
    var verluste: [Bildwerk.Verlust] = []

    /// Ist ein Gesicht im Bild? Nur dann steht im Probestreifen der Hinweis zur Haut.
    var gesicht = false

    /// Warum ein Mensch hinsehen soll.
    enum Grund: String { case unscharf, schief, ausgebrannt }

    /// Unscharf, deutlich gekippt (ab 3°) oder teils ausgebrannt: Darüber entscheidet der Mensch.
    var grund: Grund? {
        if befunde.contains(where: { !$0.reparierbar }) { return .unscharf }
        if befunde.contains(where: { $0.art == .horizont && abs($0.wert) >= BefundRegeln.horizontAnsehenAb }) { return .schief }
        return befunde.contains(where: \.ausgebrannt) ? .ausgebrannt : nil
    }
    var brauchtBlick: Bool { grund != nil }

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
    static func pruefen(_ original: CIImage, item: PhotosPickerItem? = nil, mitFarbe: Bool, quelle: Data? = nil) -> SerienBild? {
        let klein = Bildwerk.verkleinert(original, kante: 600)
        let messung = Bildwerk.labor.messen(original)
        let befunde = BefundRegeln.befunde(aus: messung)
        let k = Korrektur.vorschlag(fuer: befunde, mitFarbe: mitFarbe)
        guard let vor = Bildwerk.ui(klein), let nach = Bildwerk.ui(Bildwerk.labor.anwenden(k, auf: klein)) else { return nil }
        let live = item?.supportedContentTypes.contains { $0.conforms(to: .livePhoto) } ?? false
        return SerienBild(item: item, vorschau: klein, vorher: vor, nachher: nach, befunde: befunde, korrektur: k,
                          verluste: Bildwerk.verluste(quelle, istLive: live), gesicht: messung.gesicht != nil)
    }

    mutating func neueKorrektur(_ k: Korrektur) {
        korrektur = k
        gesichert = false
        if let bild = Bildwerk.ui(Bildwerk.labor.anwenden(k, auf: vorschau)) { nachher = bild }
    }
}

/// Die laufende Serie. Liegt in der App und nicht in der Ansicht, damit sie Reiter- und Sprachwechsel übersteht.
@MainActor
@Observable
final class Serie {
    var bilder: [SerienBild] = []
    var fortschritt = 0
    var gesamt = 0
    var arbeitet = false
    var mitFarbe = false
    var meldung: String?

    var zuSichern: [SerienBild] { bilder.filter { $0.lage == .gerichtet } }

    func leeren() {
        bilder = []
        meldung = nil
    }

    /// „12 Fotos · 5 gerichtet · 4 gut · 3 ansehen“: Jedes Foto steht in genau einer Gruppe, die Zahlen ergeben zusammen alle Fotos.
    var stand: String {
        ([T("serie.stand", bilder.count)] + Self.gruppen(bilder).map { T("serie.stand.\(String(describing: $0.lage))", $0.zahl) }).joined(separator: " · ")
    }

    static func gruppen(_ bilder: [SerienBild]) -> [(lage: SerienBild.Lage, zahl: Int)] {
        let reihe: [SerienBild.Lage] = [.gesichert, .gerichtet, .gut, .weggelassen, .ansehen]
        return reihe.map { lage in (lage: lage, zahl: bilder.filter { $0.lage == lage }.count) }.filter { $0.zahl > 0 }
    }

    /// Nur für Bildschirmfotos (`-seedDemo YES -startTab serien`): zwölf verschiedene gemeinfreie Fotos, einige absichtlich
    /// dunkel, hell oder unscharf gemacht. Gemessen wird wie bei echten Fotos.
    func beispiele() async {
        guard bilder.isEmpty else { return }
        bilder = await Task.detached(priority: .userInitiated) {
            let liste: [(name: String, licht: Double, weich: Double)] = [
                ("kueste", 0, 0), ("wiese", -2, 0), ("hund", 0, 0), ("brandung", 0, 0), ("katze", 0, 5), ("stadt", -2.2, 0),
                ("kaefer", 0, 0), ("strick", 0, 0), ("fruehstueck", 0, 6), ("jeans", -2, 0), ("uhr", 0, 0), ("garten", 0, 0)
            ]
            return liste.compactMap { b in
                var bild = Bildwerk.verkleinert(Bildwerk.beispiel(b.name), kante: 640)
                let rand = bild.extent
                if b.licht != 0 {
                    let f = CIFilter.exposureAdjust()
                    f.inputImage = bild
                    f.ev = Float(b.licht)
                    bild = f.outputImage ?? bild
                }
                if b.weich > 0 { bild = bild.clampedToExtent().applyingGaussianBlur(sigma: b.weich).cropped(to: rand) }
                return SerienBild.pruefen(bild, mitFarbe: false)
            }
        }.value
    }

    /// Jedes Foto bekommt seinen eigenen Befund und Vorschlag. Ladefehler werden gezählt und gemeldet.
    @discardableResult
    func verarbeiten(_ items: [PhotosPickerItem]) async -> Bool {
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
                Bildwerk.bild(aus: daten).flatMap { SerienBild.pruefen($0, item: item, mitFarbe: farbe, quelle: daten) }
            }.value
            if let neu { bilder.append(neu) } else { nichtGeladen += 1 }
        }
        arbeitet = false
        // Vor dem Sichern sagen, was fehlt und was die Kopien nicht mehr können.
        let live = bilder.filter { $0.verluste.contains(.live) }.count, hdr = bilder.filter { $0.verluste.contains(.hdr) }.count
        let saetze = [nichtGeladen > 0 ? T("serie.nichtGeladen", nichtGeladen) : nil, live > 0 ? T("serie.live", live) : nil,
                      hdr > 0 ? T("serie.hdr", hdr) : nil].compactMap { $0 }
        meldung = saetze.isEmpty ? nil : saetze.joined(separator: " ")
        return !bilder.isEmpty
    }

    /// „Farbe mitrichten“ umgelegt: Vorschläge neu rechnen, selbst gewählte Stufen bleiben.
    func farbeUmstellen() async {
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
    func sichern() async {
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

/// Serie: bis zu 50 Fotos auf einmal, jedes mit eigenem Befund. Was einen Blick braucht, steht zuerst und trägt einen Punkt.
/// Ein Hauptknopf fest über dem Menü: erst „N ansehen“, danach „N sichern“. Alles Weitere im Menü „…“. Nur mit Voll.
struct SerieView: View {
    @Environment(CoreServices.self) private var core
    @Bindable var serie: Serie
    @State private var auswahl: [PhotosPickerItem] = []
    @State private var ansicht: SerienZiel?
    @State private var zeigeAuswahl = false
    @Environment(\.dynamicTypeSize) private var schrift

    struct SerienZiel: Identifiable { let id: UUID }

    private var bilder: [SerienBild] { serie.bilder }
    private var zuSichern: [SerienBild] { serie.zuSichern }
    private var ansehen: [SerienBild] { bilder.filter { $0.lage == .ansehen } }
    private var sortiert: [SerienBild] { bilder.filter(\.brauchtBlick) + bilder.filter { !$0.brauchtBlick } }

    private var zeigtEinstieg: Bool { !core.purchases.hasAccess || (bilder.isEmpty && !serie.arbeitet) }

    var body: some View {
        Group {
            if zeigtEinstieg && !schrift.isAccessibilitySize {
                // Die fünf Fotos nehmen allen Platz, den Text und Knopf übrig lassen.
                VStack(alignment: .leading, spacing: 16) {
                    kopf
                    einstieg
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 8)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        kopf
                        if zeigtEinstieg { einstieg } else { raster }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 32)
                }
                .deckendeUhr()
            }
        }
        .fuss { hauptknopf }
        .laborGrund()
        .photosPicker(isPresented: $zeigeAuswahl, selection: $auswahl, maxSelectionCount: AppRecipe.serieMax,
                      matching: .images, preferredItemEncoding: .current)
        .onChange(of: auswahl) { _, neu in
            guard !neu.isEmpty else { return }
            auswahl = []
            Task { if await serie.verarbeiten(neu) { core.notePositiveMoment() } }
        }
        .onChange(of: serie.mitFarbe) { _, _ in Task { await serie.farbeUmstellen() } }
        .sheet(item: $ansicht) { ziel in
            SerienBildAnsicht(bilder: $serie.bilder, id: ziel.id)
        }
        .task(id: core.purchases.hasAccess) {
            guard UserDefaults.standard.bool(forKey: "seedDemo"), core.purchases.hasAccess else { return }
            await serie.beispiele()
            // Bildschirmfoto der Großansicht: erstes Foto, das einen Blick braucht.
            if UserDefaults.standard.bool(forKey: "shotSerieGross"), let erstes = ansehen.first {
                ansicht = SerienZiel(id: erstes.id)
                try? await Task.sleep(for: .seconds(1))
            }
            Bildwerk.fotoBereit()
        }
    }

    private var kopf: some View {
        SeitenKopf(titel: T("serie.titel"), zeile: kopfZeile) {
            if !bilder.isEmpty && !serie.arbeitet && core.purchases.hasAccess { menue }
        }
    }

    private var kopfZeile: String? {
        guard core.purchases.hasAccess else { return nil }
        if serie.arbeitet { return T("serie.arbeitet", serie.fortschritt, serie.gesamt) }
        return bilder.isEmpty ? nil : serie.stand
    }

    private var menue: some View {
        Menu {
            if !ansehen.isEmpty && !zuSichern.isEmpty {
                Button(T("serie.sichernKnopf", zuSichern.count), systemImage: "square.and.arrow.down") { Task { await serie.sichern() } }
            }
            Toggle(T("serie.farbe"), isOn: $serie.mitFarbe)
            Button(T("serie.neu"), systemImage: "photo.on.rectangle") {
                serie.leeren()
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

    /// Vor der Auswahl (und ohne Voll): fünf verschiedene Fotos nebeneinander, so wie die Serie sie nimmt.
    private var einstieg: some View {
        VStack(alignment: .leading, spacing: 14) {
            FuenfFelder(bilder: Self.beispiele, einMotiv: false, ecken: 6)
                .frame(height: schrift.isAccessibilitySize ? 180 : nil)
                .frame(minHeight: 160)
            Text(T("serie.leer")).font(Schrift.kopf).foregroundStyle(Farbe.tinte)
                .fixedSize(horizontal: false, vertical: true)
            if core.purchases.hasAccess {
                Toggle(isOn: $serie.mitFarbe) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("serie.farbe")).font(Schrift.text).foregroundStyle(Farbe.tinte)
                        Text(T("serie.farbe.text")).font(Schrift.klein).foregroundStyle(Farbe.leise)
                    }
                }
                .tint(Farbe.cyan)
            } else {
                Text(vollZeile).font(Schrift.klein).foregroundStyle(Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let meldung = serie.meldung { Text(meldung).font(Schrift.klein).foregroundStyle(Farbe.cyan) }
        }
    }

    private static let beispiele: [UIImage] = ["stadt", "wiese", "hund", "fruehstueck", "katze"].compactMap { UIImage(named: "beispiel-\($0).jpg") }

    /// Preis erst, wenn Apple ihn genannt hat.
    private var vollZeile: String {
        guard let jahr = Tarif.alle(core.purchases).first(where: { $0.art == .jahr }) else { return T("serie.voll") }
        return T("serie.voll.preis", jahr.zeile)
    }

    private static let spalten = Array(repeating: GridItem(.flexible(), spacing: 4), count: 3)

    /// Grund in einem Wort, solange über das Foto noch nicht entschieden ist.
    private func kapsel(_ bild: SerienBild) -> String? {
        guard bild.lage == .ansehen, let grund = bild.grund else { return nil }
        return T("serie.kurz.\(grund.rawValue)")
    }

    /// „Foto 3: Stark gedreht, Rand prüfen“.
    private func vorlesen(_ bild: SerienBild) -> String {
        let nr = (bilder.firstIndex { $0.id == bild.id } ?? 0) + 1
        if bild.lage == .ansehen, let grund = bild.grund { return T("serie.bild", nr, T("serie.grund.\(grund.rawValue)")) }
        return T("serie.bild", nr, T("serie.lage.\(String(describing: bild.lage))"))
    }

    private var raster: some View {
        VStack(alignment: .leading, spacing: 14) {
            if bilder.isEmpty { BalkenLauf().frame(maxWidth: .infinity, minHeight: 380) }
            LazyVGrid(columns: Self.spalten, spacing: 4) {
                ForEach(sortiert) { bild in
                    Button { ansicht = SerienZiel(id: bild.id) } label: {
                        SerienKachel(bild: bild.nachher, kapsel: kapsel(bild), blass: bild.lage == .weggelassen)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(vorlesen(bild))
                }
            }
            if let meldung = serie.meldung {
                Text(meldung).font(Schrift.klein).foregroundStyle(Farbe.cyan)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private var hauptknopf: some View {
        if !core.purchases.hasAccess {
            HauptKnopf(titel: T("serie.vollAnsehen")) { core.isPaywallPresented = true }
        } else if serie.arbeitet {
            ProgressView(value: Double(serie.fortschritt), total: Double(max(1, serie.gesamt))).tint(Farbe.cyan).frame(height: 54)
        } else if bilder.isEmpty {
            HauptKnopf(titel: T("serie.waehlen", AppRecipe.serieMax)) { zeigeAuswahl = true }
        } else if let erstes = sortiert.first(where: { $0.lage == .ansehen }) {
            HauptKnopf(titel: T("serie.ansehenKnopf", ansehen.count)) { ansicht = SerienZiel(id: erstes.id) }
        } else if !zuSichern.isEmpty {
            HauptKnopf(titel: T("serie.sichernKnopf", zuSichern.count)) { Task { await serie.sichern() } }
        } else {
            HauptKnopf(titel: T("serie.waehlen", AppRecipe.serieMax)) { zeigeAuswahl = true }
        }
    }
}

/// Ein Feld des Rasters: Foto quadratisch, Ecken 6 wie die Streifen. Wo ein Blick nötig ist, steht der Grund im Foto.
struct SerienKachel: View {
    let bild: UIImage?
    var kapsel: String?
    var blass = false

    var body: some View {
        Farbe.flaeche
            .aspectRatio(1, contentMode: .fit)
            .overlay { if let bild { Image(uiImage: bild).resizable().scaledToFill() } }
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(alignment: .bottomLeading) {
                if let kapsel {
                    Text(kapsel)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.black)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .dynamicTypeSize(...DynamicTypeSize.xLarge)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Farbe.gelb, in: Capsule())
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
                ProbestreifenView(vorschau: bilder[stelle].vorschau, befunde: bilder[stelle].befunde, mitGesicht: bilder[stelle].gesicht,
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
                let unveraendert = bild.korrektur == Korrektur()
                FotoFlaeche(bild: vorher ? bild.vorher : bild.nachher, mindestens: 0.8,
                            marke: T(vorher || unveraendert ? "streifen.original" : "ergebnis.gerichtet"),
                            hinweis: vorher || unveraendert ? nil : T("ergebnis.halten"))
                    .onLongPressGesture(minimumDuration: 0.05, maximumDistance: 40, perform: {}, onPressingChanged: { vorher = $0 })
                    .accessibilityLabel(T("ergebnis.bild"))
                if let grund = bild.grund {
                    Text(T("serie.grund.\(grund.rawValue)")).font(Schrift.kopf).foregroundStyle(Farbe.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if bild.befunde.isEmpty {
                    Text(T("befund.keiner")).font(Schrift.text).foregroundStyle(Farbe.tinte)
                }
                // Was schon als Grund oben steht, kommt nicht noch einmal.
                ForEach(bild.befunde.filter { $0.reparierbar && !$0.ausgebrannt }) { b in
                    PunktZeile(farbe: Farbe.marke(b.art), text: BefundText.ergebnis(b, korrektur: bild.korrektur))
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
