import SwiftUI
import PhotosUI
import CoreImage
import PhotoCore
import UniformTypeIdentifiers

/// Ein Foto der Serie mit eigenem Befund.
struct SerienBild: Identifiable {
    /// `belassen`: Der Nutzer behält das Foto, wie es ist. Eine Kopie davon wäre nur ein doppeltes Foto, darum wird keine gesichert.
    enum Lage { case gerichtet, gut, ansehen, weggelassen, gesichert, belassen }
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
    var arten: [BefundArt] { befunde.map(\.art) }

    var lage: Lage {
        if gesichert { return .gesichert }
        switch entscheidung {
        case .weglassen: return .weggelassen
        case .sichern:
            if korrektur != Korrektur() { return .gerichtet }
            return brauchtBlick || selbstGewaehlt ? .belassen : .gut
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
        // Dieselbe Einstellung noch einmal übernommen: Die Kopie in Fotos stimmt weiter.
        if k != korrektur { gesichert = false }
        korrektur = k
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
    /// Während `arbeitet`: Wird gesichert (sonst geprüft)?
    var sichert = false
    var mitFarbe = false
    var meldung: String?
    /// Zählt Prüf- und Sicherläufe; ein abgebrochener erkennt daran, dass er nicht mehr dran ist.
    @ObservationIgnored private var lauf = 0
    /// Eine Kopie wird gerade in Fotos geschrieben. Das lässt sich nicht zurückholen, darum endet ein Abbruch erst danach.
    @ObservationIgnored private var schreibt = false
    /// Woher die Fotodaten kommen und wohin die Kopie geht. Nur in Tests anders.
    @ObservationIgnored var holen: @MainActor (PhotosPickerItem) async throws -> Data? = { try await $0.loadTransferable(type: Data.self) }
    @ObservationIgnored var ablegen: @MainActor (Bildwerk.Datei) async -> Bildwerk.Sicherung = { await Bildwerk.inFotosSichern($0) }
    /// Wann die Serie geprüft wurde.
    var datum = Date.now

    var zuSichern: [SerienBild] { bilder.filter { $0.lage == .gerichtet } }

    /// Eine neue Serie würde gerichtete, noch nicht gesicherte Fotos verwerfen: vorher fragen.
    var neueSerieFragt: Bool { !zuSichern.isEmpty }

    /// „Prüfe 3 von 12 …“ oder „Sichere 3 von 12 …“
    var arbeitsZeile: String { T(sichert ? "serie.sichert" : "serie.arbeitet", fortschritt, gesamt) }

    /// „Heute, 12 Fotos“
    var kopfZeile: String { T("serie.kopf", BefundText.tag(datum), TZahl("serie.fotos", bilder.count)) }

    /// Jedes Foto steht in genau einer Gruppe, die Zahlen ergeben zusammen alle Fotos.
    static func gruppen(_ bilder: [SerienBild]) -> [(lage: SerienBild.Lage, zahl: Int)] {
        let reihe: [SerienBild.Lage] = [.ansehen, .gerichtet, .gesichert, .gut, .belassen, .weggelassen]
        return reihe.map { lage in (lage: lage, zahl: bilder.filter { $0.lage == lage }.count) }.filter { $0.zahl > 0 }
    }

    /// Nur für Bildschirmfotos (`-seedDemo YES -startTab serien`): zwölf verschiedene Beispielfotos, einige absichtlich
    /// dunkel, zu hell oder verwackelt gemacht: 3 zum Ansehen, 5 gerichtet, 4 schon gut. Gemessen wird wie bei echten Fotos.
    func beispiele() async {
        guard bilder.isEmpty else { return }
        datum = .now
        bilder = await Task.detached(priority: .userInitiated) {
            let liste: [(name: String, licht: Double)] = [
                ("katze-verwackelt", 0), ("hell", 0), ("fruehstueck-verwackelt", 0),
                ("meer", 0), ("rose", -2), ("strasse", -2), ("kueche", -2), ("markt", -2),
                ("hund", 0), ("kaefer", 0), ("blueten", 0), ("see", 0)
            ]
            return liste.compactMap { b in
                SerienBild.pruefen(Bildwerk.beispiel(b.name, licht: b.licht, kante: 640), mitFarbe: false)
            }
        }.value
    }

    /// Jedes Foto bekommt seinen eigenen Befund und Vorschlag. Ladefehler werden gezählt und gemeldet.
    @discardableResult
    func verarbeiten(_ items: [PhotosPickerItem]) async -> Bool {
        lauf += 1
        let dieser = lauf
        arbeitet = true
        sichert = false
        bilder = []
        datum = .now
        gesamt = items.count
        fortschritt = 0
        meldung = nil
        var nichtGeladen = 0
        let farbe = mitFarbe
        for item in items {
            fortschritt += 1
            let geholt = try? await holen(item)
            guard dieser == lauf else { return false }
            guard let daten = geholt else { nichtGeladen += 1; continue }
            let neu = await Task.detached(priority: .userInitiated) {
                Bildwerk.bild(aus: daten).flatMap { SerienBild.pruefen($0, item: item, mitFarbe: farbe, quelle: daten) }
            }.value
            guard dieser == lauf else { return false }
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

    /// Hört nach dem Foto auf, das gerade dran ist. Schon Geprüftes und schon Gesichertes bleibt; was noch lädt, wird verworfen.
    func abbrechen() {
        guard arbeitet, lauf > 0 else { return }
        lauf += 1
        if !schreibt { abgebrochen() }
    }

    private func abgebrochen() {
        arbeitet = false
        let fertig = sichert ? bilder.filter { $0.lage == .gesichert }.count : bilder.count
        meldung = sichert ? T("serie.sichern.abgebrochen", fertig) : T("serie.abgebrochen", fertig, gesamt)
        sichert = false
    }

    /// „Farbe mitrichten“ umgelegt: Vorschläge neu rechnen, selbst gewählte Stufen bleiben. Gesicherte Fotos auch,
    /// sonst entstünde beim nächsten Sichern eine zweite Kopie.
    func farbeUmstellen() async {
        guard !bilder.isEmpty, !arbeitet else { return }
        let alt = bilder, farbe = mitFarbe
        let neu = await Task.detached(priority: .userInitiated) {
            alt.map { bild in
                let k = Korrektur.vorschlag(fuer: bild.befunde, mitFarbe: farbe)
                guard !bild.selbstGewaehlt, !bild.gesichert, k != bild.korrektur else { return bild }
                var kopie = bild
                kopie.neueKorrektur(k)
                return kopie
            }
        }.value
        // Einzeln eintragen, damit eine Entscheidung, die inzwischen fiel, erhalten bleibt.
        for kopie in neu {
            guard let i = bilder.firstIndex(where: { $0.id == kopie.id }), !bilder[i].selbstGewaehlt, !bilder[i].gesichert,
                  bilder[i].korrektur != kopie.korrektur else { continue }
            bilder[i].korrektur = kopie.korrektur
            bilder[i].nachher = kopie.nachher
        }
    }

    /// Volle Auflösung je Foto neu laden, richten, als Kopie in Fotos sichern. Sagt genau, was nicht geklappt hat.
    func sichern() async {
        let liste = zuSichern
        lauf += 1
        let dieser = lauf
        arbeitet = true
        sichert = true
        meldung = nil
        gesamt = liste.count
        fortschritt = 0
        var gut = 0, schlecht = 0
        for bild in liste {
            fortschritt += 1
            guard let item = bild.item else { schlecht += 1; continue }
            let geholt = try? await holen(item)
            guard dieser == lauf else { return }
            guard let daten = geholt else { schlecht += 1; continue }
            let k = bild.korrektur
            let datei = await Task.detached(priority: .userInitiated) {
                Bildwerk.bild(aus: daten).flatMap { Bildwerk.datei(k, original: $0, quelle: daten) }
            }.value
            guard dieser == lauf else { return }
            guard let datei else { schlecht += 1; continue }
            schreibt = true
            let ausgang = await ablegen(datei)
            schreibt = false
            switch ausgang {
            case .gesichert:
                gut += 1
                if let i = bilder.firstIndex(where: { $0.id == bild.id }) { bilder[i].gesichert = true }
            case .fehler:
                schlecht += 1
            case .keinRecht:
                arbeitet = false
                sichert = false
                meldung = T("ergebnis.keinRecht")
                return
            }
            // Abbruch während des Schreibens: Diese Kopie ist schon da und zählt noch.
            guard dieser == lauf else { return abgebrochen() }
        }
        arbeitet = false
        sichert = false
        meldung = schlecht == 0 ? TZahl("serie.gesichert", gut) : T("serie.teilsGesichert", gut, schlecht)
        if gut > 0 { Haptics.success() }
    }
}

/// Serien: bis zu 50 Fotos auf einmal, jedes mit eigenem Befund. Drei Gruppen: was einen Blick braucht, was gerichtet ist, was schon gut war.
/// Fest unten steht genau ein Hauptknopf, der nächste Schritt: sichern, ansehen oder Fotos auswählen. Nur mit Voll.
struct SerieView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var schrift
    @Bindable var serie: Serie
    @State private var auswahl: [PhotosPickerItem] = []
    @State private var zeigeAuswahl = false
    @State private var ansicht: SerienZiel?
    @State private var fragt = false
    @State private var ende: CGFloat = 0

    private var gross: Bool { schrift.isAccessibilitySize }
    private var voll: Bool { core.purchases.hasAccess }

    private func gruppe(_ lage: SerienBild.Lage) -> [SerienBild] { serie.bilder.filter { $0.lage == lage } }

    var body: some View {
        Group {
            if let ziel = ansicht {
                SerienBildAnsicht(bilder: $serie.bilder, reihe: ziel.reihe, id: ziel.id) { ansicht = nil }
            } else {
                uebersicht
            }
        }
        .toolbar(ansicht == nil ? .visible : .hidden, for: .tabBar)
        .photosPicker(isPresented: $zeigeAuswahl, selection: $auswahl, maxSelectionCount: AppRecipe.serieMax,
                      matching: .images, preferredItemEncoding: .current)
        .alert(T("serie.neu.titel", serie.zuSichern.count), isPresented: $fragt) {
            Button(T("serie.neu"), role: .destructive) { zeigeAuswahl = true }
            Button(T("allgemein.abbrechen"), role: .cancel) {}
        } message: {
            Text(T("serie.neu.frage"))
        }
        .onChange(of: auswahl) { _, neu in
            guard !neu.isEmpty else { return }
            auswahl = []
            Task { if await serie.verarbeiten(neu) { core.notePositiveMoment() } }
        }
        .onChange(of: serie.mitFarbe) { _, _ in Task { await serie.farbeUmstellen() } }
        .task(id: voll) { await bildschirmfoto() }
    }

    /// Nur für Bildschirmfotos: Beispielserie, mit `-shotSerieGross YES` gleich das erste Foto, das einen Blick braucht.
    private func bildschirmfoto() async {
        let d = UserDefaults.standard
        guard d.bool(forKey: "seedDemo"), d.string(forKey: "startTab") == "serien", voll else { return }
        await serie.beispiele()
        if d.bool(forKey: "shotSerieGross") {
            oeffnen(gruppe(.ansehen))
            try? await Task.sleep(for: .seconds(1))
        }
        // `-shotSerieLaeuft pruefen` oder `sichern`: mitten in der Arbeit. `-shotSerieFrage YES`: Rückfrage vor einer neuen Serie.
        if let art = d.string(forKey: "shotSerieLaeuft") {
            serie.sichert = art == "sichern"
            serie.gesamt = serie.sichert ? serie.zuSichern.count : serie.bilder.count
            serie.fortschritt = 3
            serie.arbeitet = true
        }
        if d.bool(forKey: "shotSerieFrage") {
            fragt = true
            try? await Task.sleep(for: .seconds(1))
        }
        Bildwerk.fotoBereit()
    }

    private func oeffnen(_ reihe: [SerienBild], ab: SerienBild? = nil) {
        guard let erstes = ab ?? reihe.first else { return }
        ansicht = SerienZiel(id: erstes.id, reihe: reihe.map(\.id))
    }

    private var uebersicht: some View {
        Group {
            if voll && (serie.arbeitet || !serie.bilder.isEmpty) {
                ergebnisse
            } else {
                // Das Bild nimmt den freien Raum; passt nicht alles, rollt die Seite.
                ViewThatFits(in: .vertical) {
                    einstieg
                    ScrollView { einstieg }
                }
                .frame(maxHeight: .infinity, alignment: .top)
            }
        }
        .deckendeUhr()
        .fuss(unten: 16, ende: ende) { fussKnopf } // Luft zur Menüleiste
        .grund()
    }

    private var ergebnisse: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SeitenKopf(titel: T("serie.titel"), zeile: kopfZeile) { if !serie.arbeitet { menue } }
                if serie.arbeitet { laeuft } else { gruppen }
            }
            .background { UnterkanteMesser(unterkante: $ende) }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var kopfZeile: String? {
        guard voll else { return nil }
        if serie.arbeitet { return serie.arbeitsZeile }
        return serie.bilder.isEmpty ? nil : serie.kopfZeile
    }

    private var menue: some View {
        Menu {
            Toggle(T("serie.farbe"), isOn: $serie.mitFarbe)
            Button(T("serie.neu"), systemImage: "photo.on.rectangle") {
                if serie.neueSerieFragt { fragt = true } else { zeigeAuswahl = true }
            }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Farbe.tinte)
                .frame(width: 44, height: 44)
                .background(Farbe.flaeche, in: Circle())
                .contentShape(Circle())
        }
        .accessibilityLabel(T("serie.mehr"))
    }

    @ViewBuilder
    private var fussKnopf: some View {
        if !voll {
            HauptKnopf(titel: T("serie.vollAnsehen")) { core.isPaywallPresented = true }
        } else if serie.arbeitet {
            VStack(spacing: 6) {
                ProgressView(value: Double(serie.fortschritt), total: Double(max(1, serie.gesamt))).tint(Farbe.akzent).frame(height: 24)
                Verweis(titel: T("allgemein.abbrechen")) { serie.abbrechen() }
            }
        } else if !serie.zuSichern.isEmpty {
            HauptKnopf(titel: TZahl("serie.sichern", serie.zuSichern.count)) { Task { await serie.sichern() } }
        } else if !gruppe(.ansehen).isEmpty {
            HauptKnopf(titel: T("serie.ansehen")) { oeffnen(gruppe(.ansehen)) }
        } else {
            HauptKnopf(titel: T("serie.waehlen")) { zeigeAuswahl = true }
        }
    }

    private var laeuft: some View {
        BalkenLauf().frame(maxWidth: .infinity, minHeight: 380)
    }

    // MARK: Vor der Auswahl

    private var einstieg: some View {
        VStack(alignment: .leading, spacing: 0) {
            SeitenKopf(titel: T("serie.titel"))
            SerienRaster(zeilen: gross ? 2 : 4)
                .fixedSize(horizontal: false, vertical: true) // sonst teilt es sich die Höhe mit dem freien Raum darunter
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .padding(.top, 14)
            BeispielZeile(text: "beispiele.mehrere").padding(.top, 8)
            Spacer(minLength: 0)
            Satz(T("serie.leer")).padding(.top, 20)
            Beitext(T(voll ? "serie.leer.text" : "serie.voll")).padding(.top, 8)
            if voll {
                Toggle(isOn: $serie.mitFarbe) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(T("serie.farbe")).schrift(.text).foregroundStyle(Farbe.tinte)
                        Text(T("serie.farbe.text")).schrift(.neben).foregroundStyle(Farbe.leise)
                    }
                }
                .tint(Farbe.akzent)
                .padding(.top, 16)
            }
            meldung
        }
        .background { UnterkanteMesser(unterkante: $ende) }
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
    }

    @ViewBuilder
    private var meldung: some View {
        if let text = serie.meldung {
            Text(text).schrift(.neben).foregroundStyle(Farbe.akzent).fixedSize(horizontal: false, vertical: true).padding(.top, 14)
        }
    }

    // MARK: Gruppen

    /// Bei sehr großer Schrift mehr Luft vor jeder Überschrift; auf dem ersten Bild endet die Seite so nach den gerichteten Fotos.
    private var abstand: CGFloat { gross ? 24 : 12 }

    private var gruppen: some View {
        let ansehen = gruppe(.ansehen), gerichtet = gruppe(.gerichtet)
        return VStack(alignment: .leading, spacing: 0) {
            meldung
            if !ansehen.isEmpty {
                kopf(TZahl("serie.g.ansehen", ansehen.count)) {
                    // Ist nichts zu sichern, steht „Ansehen“ schon als Hauptknopf unten. Bei sehr großer Schrift genügen die Zeilen mit Pfeil.
                    if !gerichtet.isEmpty && !gross { Verweis(titel: T("serie.ansehen"), stark: true) { oeffnen(ansehen) }.fixedSize() }
                }
                .padding(.top, 14)
                grosse(ansehen).padding(.top, 10)
            }
            if !gerichtet.isEmpty {
                kopf(TZahl("serie.g.gerichtet", gerichtet.count)) { EmptyView() }.padding(.top, abstand)
                kacheln(gerichtet)
            }
            ForEach([SerienBild.Lage.gesichert, .gut, .belassen, .weggelassen], id: \.self) { lage in
                let fotos = gruppe(lage)
                if !fotos.isEmpty {
                    kopf(TZahl("serie.g.\(String(describing: lage))", fotos.count)) { EmptyView() }.padding(.top, abstand)
                    kacheln(fotos)
                }
            }
        }
    }

    private func kopf<Rechts: View>(_ text: String, @ViewBuilder _ rechts: () -> Rechts) -> some View {
        let knopf = rechts()
        let anordnung = gross ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 12))
        return anordnung {
            Text(text).schrift(.abschnitt).foregroundStyle(Farbe.tinte)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            knopf
        }
        .frame(minHeight: 44)
    }

    /// Was einen Blick braucht: drei gleich große Bilder mit dem Grund. Sind es mehr, steht auf dem dritten, wie viele noch folgen.
    /// Bei sehr großer Schrift steht der Grund neben dem Bild statt darin.
    private func grosse(_ fotos: [SerienBild]) -> some View {
        let anordnung = gross ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 3))
        return anordnung {
            ForEach(Array(fotos.prefix(3).enumerated()), id: \.element.id) { i, foto in
                let mehr = i == 2 ? max(0, fotos.count - 3) : 0
                Button { oeffnen(fotos, ab: foto) } label: {
                    if gross {
                        HStack(spacing: 14) {
                            blickBild(foto, mehr: mehr).frame(width: 100, height: 76)
                            Text(grund(foto)).schrift(.text).foregroundStyle(Farbe.tinte).multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                            Pfeil()
                        }
                        .contentShape(Rectangle())
                    } else {
                        blickBild(foto, mehr: mehr)
                            .frame(height: 150)
                            .overlay(alignment: .bottomLeading) { if mehr == 0 { FotoMarke(text: grund(foto)).padding(8) } }
                            .contentShape(Rectangle())
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(vorlesen(foto))
            }
        }
    }

    private func blickBild(_ foto: SerienBild, mehr: Int) -> some View {
        Farbe.flaeche
            .overlay { Image(uiImage: foto.vorher).resizable().scaledToFill() }
            .overlay {
                if mehr > 0 { Farbe.dunkelImFoto.opacity(0.55).overlay { Text("+\(mehr)").schrift(.abschnitt).foregroundStyle(.white) } }
            }
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    /// Kleine Kacheln, 68 × 88. Bei gerichteten Fotos zeigt das linke Stück das Original. Ab sechs Fotos rollt die Reihe zur Seite.
    @ViewBuilder
    private func kacheln(_ fotos: [SerienBild]) -> some View {
        let reihe = HStack(spacing: 3) {
            ForEach(fotos) { foto in
                Button { oeffnen([], ab: foto) } label: { SerienKachel(foto: foto, frei: fotos.count <= 5 && !gross) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(vorlesen(foto))
            }
            if fotos.count < 5 && !gross {
                ForEach(fotos.count..<5, id: \.self) { _ in Color.clear.frame(maxWidth: .infinity).frame(height: 1) }
            }
        }
        if fotos.count > 5 || gross {
            ScrollView(.horizontal, showsIndicators: false) { reihe.padding(.horizontal, 20) }.padding(.horizontal, -20)
        } else {
            reihe
        }
    }

    private func grund(_ foto: SerienBild) -> String { foto.grund.map { T("serie.kurz.\($0.rawValue)") } ?? "" }

    /// „Bild 3, unscharf“.
    private func vorlesen(_ foto: SerienBild) -> String {
        let nr = (serie.bilder.firstIndex { $0.id == foto.id } ?? 0) + 1
        return T("serie.bild", nr, foto.lage == .ansehen ? grund(foto) : T("serie.lage.\(String(describing: foto.lage))"))
    }
}

/// Vor der Auswahl: viele Fotos dicht nebeneinander, Spalte für Spalte heller, wie die fünf Streifen.
struct SerienRaster: View {
    /// Höchstens die vier Zeilen des Bildes; bei sehr großer Schrift nur die oberen zwei.
    let zeilen: Int

    var body: some View {
        Color.clear
            // Felder 3:4, fünf nebeneinander.
            .aspectRatio(CGFloat(Bildwerk.rasterSpalten * 3) / CGFloat(zeilen * 4), contentMode: .fit)
            .overlay(alignment: .top) {
                if let bild = Bildwerk.serienBild {
                    Image(uiImage: bild).resizable().aspectRatio(contentMode: .fill)
                }
            }
            .overlay { StreifenLinien().fill(Farbe.grund) }
            .overlay { querLinien }
            .clipped()
            .accessibilityHidden(true)
    }

    private var querLinien: some View {
        VStack(spacing: 0) {
            ForEach(0..<zeilen, id: \.self) { i in
                Color.clear.overlay(alignment: .top) {
                    if i > 0 { Rectangle().fill(Farbe.grund).frame(height: 2) }
                }
            }
        }
    }
}

struct SerienZiel: Identifiable {
    let id: UUID
    /// Fotos, die nacheinander angesehen werden („1 von 3“); leer = nur dieses eine.
    let reihe: [UUID]
}

struct SerienKachel: View {
    let foto: SerienBild
    /// Teilt sich die Breite mit den anderen; sonst feste 68 Punkte.
    var frei = false

    var body: some View {
        Farbe.flaeche
            .frame(width: frei ? nil : 68, height: 88)
            .frame(maxWidth: frei ? .infinity : nil)
            .overlay { Image(uiImage: foto.nachher).resizable().scaledToFill() }
            .overlay {
                if foto.korrektur != Korrektur() {
                    GeometryReader { g in
                        Image(uiImage: foto.vorher).resizable().scaledToFill()
                            .frame(width: g.size.width, height: g.size.height)
                            .mask(alignment: .leading) { Rectangle().frame(width: g.size.width * 0.38) }
                        Rectangle().fill(.white).frame(width: 1.5).offset(x: g.size.width * 0.38)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .opacity(foto.lage == .weggelassen ? 0.35 : 1)
            .contentShape(Rectangle())
    }
}

/// Ein Serienfoto groß, mit Entscheidung. Nach der Wahl folgt gleich das nächste, das einen Blick braucht.
struct SerienBildAnsicht: View {
    @Binding var bilder: [SerienBild]
    let reihe: [UUID]
    @State var id: UUID
    let schliessen: () -> Void
    @State private var kante: CGFloat = 0.5
    @State private var streifen: BefundArt?
    @Environment(\.dynamicTypeSize) private var schrift

    private var stelle: Int? { bilder.firstIndex { $0.id == id } }

    var body: some View {
        if let stelle {
            let foto = bilder[stelle]
            if let art = streifen {
                StreifenSeite(vorschau: foto.vorschau, befunde: foto.befunde, punkte: BefundRegeln.einstellbar(foto.befunde), mitGesicht: foto.gesicht,
                              korrektur: foto.korrektur, art: art, abbrechen: { streifen = nil }) { k in
                    streifen = nil
                    bilder[stelle].neueKorrektur(k)
                    bilder[stelle].selbstGewaehlt = true
                    entscheiden(.sichern, stelle)
                }
            } else {
                seite(foto, stelle)
            }
        } else {
            Farbe.grund.onAppear(perform: schliessen)
        }
    }

    private func seite(_ foto: SerienBild, _ stelle: Int) -> some View {
        let anders = foto.korrektur != Korrektur()
        return FotoSeite(bild: foto.vorher.size, zurueck: schliessen, titelOben: zaehler, art: .serie) { _ in
            VergleichFoto(original: foto.vorher, vorschlag: foto.nachher, kante: $kante, ruhig: !anders, unterUhr: false,
                          marken: (links: T("streifen.original"), rechts: T("streifen.mitte")))
        } inhalt: {
            VStack(alignment: .leading, spacing: 0) {
                if anders && schrift.isAccessibilitySize {
                    WortPaar(links: T("streifen.original"), rechts: T("streifen.mitte"))
                        .padding(.top, -8).padding(.bottom, 10)
                }
                Satz(titel(foto))
                if let satz = beitext(foto) { Beitext(satz).padding(.top, 8) }
                Verweis(titel: T("befund.selbst")) { streifen = BefundRegeln.zuerst(foto.befunde) }.padding(.top, 4)
            }
        } fuss: {
            knoepfe(foto, stelle)
        }
    }

    private var zaehler: String? {
        guard reihe.count > 1, let i = reihe.firstIndex(of: id) else { return nil }
        return T("serie.zaehler", i + 1, reihe.count)
    }

    private func titel(_ foto: SerienBild) -> String {
        foto.lage == .ansehen || foto.korrektur == Korrektur() ? BefundText.satz(foto.arten) : BefundText.ergebnisSatz(foto.befunde, korrektur: foto.korrektur)
    }

    private func beitext(_ foto: SerienBild) -> String? {
        switch foto.grund {
        case .unscharf: return T("serie.grund.unscharf")
        case .schief: return T("serie.grund.schief")
        case .ausgebrannt: return T("serie.grund.ausgebrannt")
        case nil: return nil
        }
    }

    /// Unscharfes ist nicht zu retten: Da ist „Weglassen“ der kräftige Knopf. Sonst „Sichern“.
    private func knoepfe(_ foto: SerienBild, _ stelle: Int) -> some View {
        let weg = foto.grund == .unscharf
        // Ohne Änderung wird nichts gesichert, also sagt es auch der Knopf nicht.
        let trotzdem = foto.korrektur == Korrektur() ? "serie.mitnehmen" : "serie.trotzdem"
        let anordnung = schrift.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 12))
        return anordnung {
            if weg {
                NebenKnopf(titel: T(trotzdem)) { entscheiden(.sichern, stelle) }
                HauptKnopf(titel: T("serie.weglassen")) { entscheiden(.weglassen, stelle) }
            } else {
                NebenKnopf(titel: T("serie.weglassen")) { entscheiden(.weglassen, stelle) }
                HauptKnopf(titel: T("serie.mitnehmen")) { entscheiden(foto.lage == .gut ? .offen : .sichern, stelle) }
            }
        }
    }

    /// Merkt die Entscheidung und zeigt das nächste offene Foto; gibt es keines mehr, geht es zurück zur Serie.
    private func entscheiden(_ wahl: SerienBild.Entscheidung, _ stelle: Int) {
        bilder[stelle].entscheidung = wahl
        kante = 0.5
        if !reihe.isEmpty, let naechstes = bilder.first(where: { $0.lage == .ansehen && reihe.contains($0.id) }) { id = naechstes.id } else { schliessen() }
    }
}
