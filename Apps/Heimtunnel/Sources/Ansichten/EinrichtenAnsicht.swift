import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// „Zuhause einrichten“ als eine Folge von Seiten in einem Blatt. Zuerst: Was steht bei dir zu Hause? Danach je Weg seine Schritte:
/// FRITZ!Box (IPSec) und eigener Server (IKEv2) vier, WireGuard zwei. Oben wächst die Röhre je fertigem Schritt um einen Abschnitt bis zum
/// Haus, nie grün und ohne Licht: Eingerichtet ist noch nicht verbunden. „Bearbeiten“ zeigt dieselben Seiten ohne Vorbereitung.
struct EinrichtenAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    @Environment(\.dismiss) private var schliessen
    @Environment(\.htPlatz) private var platz
    @Environment(\.dynamicTypeSize) private var schrift
    @Environment(\.accessibilityReduceMotion) private var wenigBewegung

    enum Seite: Equatable {
        case frage, anleitung, adresse, zugang, name, einlesen, gelesen, fertig
    }

    enum Feld: Hashable { case adresse, konto, kennwort, geheimnis, gruppe, name, wgName }

    @State private var seite: Seite = .frage
    @State private var eingabe = EinrichtungsEingabe()
    /// Der Gruppenname folgt dem Konto, bis man ihn ändert.
    @State private var gruppeEigen = false
    @State private var fehlerAnzeigen = false
    @State private var speichert = false
    @State private var speicherFehler: String?
    @State private var loeschenFragen = false
    /// Gesichert: Die Röhre ist bis zum Haus gebaut, dann schließt das Blatt.
    @State private var gebaut = false
    /// Abgehakt beim Vorbereiten am Computer. Gilt, solange das Blatt offen ist.
    @State private var erledigt: Set<String> = []
    /// Kennwort oder Schlüssel im Klartext. Verdeckt sich wieder, sobald man die Seite oder die App verlässt.
    @State private var klartext = Klartext<Feld>()
    /// Neu angelegt und von iOS angenommen.
    @State private var fertigID: UUID?
    /// Die erste Verbindung scheiterte, und der Zugang wird gerade geprüft: Es ist schon gespeichert und wird geändert, nicht noch einmal angelegt.
    @State private var nachbessern: HomeTunnel?
    /// Wie das Anlegen ausging: Lief schon ein Tunnel, lässt Homevia ihn in Ruhe und behauptet über das neue Zuhause nichts.
    @State private var angelegt = TunnelBedienung.Angelegt.probiert
    // WireGuard
    @State private var sucherOffen = false
    @State private var dateiOffen = false
    @State private var wgFehler: String?
    @State private var wgKonfig: WireGuardKonfig?
    @State private var wgName = ""
    /// So stand es beim Öffnen: Was sich seitdem geändert hat, geht nicht ohne Frage verloren.
    @State private var anfang = Anfang()
    @State private var verwerfenFragen = false
    @FocusState private var feld: Feld?
    @Environment(\.openURL) private var openURL
    @ScaledMetric(relativeTo: .body) private var faktor: CGFloat = 1
    private let vorhanden: HomeTunnel?
    /// Gesetzt = vorhandenes Zuhause ändern statt neu anlegen.
    private var bearbeiten: HomeTunnel? { vorhanden ?? nachbessern }
    /// Aufklärung (VPNDatenHinweisSeite) einmal vor der ersten Einrichtung.
    @AppStorage(VPNDatenHinweisSpeicher.schluessel) private var hinweisGesehen = false

    init(bearbeiten: HomeTunnel? = nil) { vorhanden = bearbeiten }

    private var gross: Bool { schrift.isAccessibilitySize }
    private var istFritz: Bool { eingabe.art == .fritzIPSec }

    var body: some View {
        VStack(spacing: 0) {
            if seite != .fertig {
                BlattKopf(zurueck: zurueckKnopf) {
                    WortKnopf(text: T("common.cancel")) {
                        if istOffen { verwerfenFragen = true } else { schliessen() }
                    }
                }
            }
            if seite == .fertig {
                FertigSeite(zuhauseID: fertigID, schritte: eingabe.art == .fritzIPSec || wgKonfig == nil ? 4 : 2, angelegt: angelegt,
                            zugangPruefen: zugangPruefen) { schliessen() }
            } else if !hinweisGesehen && bearbeiten == nil {
                VPNDatenHinweisSeite { hinweisGesehen = true }
            } else {
                HTSeite(feld: feld.map { Self.kennung($0) }) {
                    inhalt
                } fuss: {
                    fuss
                }
            }
        }
        .onAppear(perform: vorbelegen)
        .interactiveDismissDisabled(speichert || istOffen)
        .onChange(of: eingabe) { _, _ in entwurfSichern() }
        .onChange(of: erledigt) { _, _ in entwurfSichern() }
        .sichernHinweis(daten)
        .confirmationDialog(T("setup.discard.title"), isPresented: $verwerfenFragen, titleVisibility: .visible) {
            Button(T("setup.discard.confirm"), role: .destructive) {
                if bearbeiten == nil { EinrichtungsEntwurf.loeschen() }
                schliessen()
            }
            Button(T("setup.discard.keep"), role: .cancel) {}
        }
        .confirmationDialog(T("homes.delete.title"), isPresented: $loeschenFragen, titleVisibility: .visible) {
            Button(T("homes.delete.confirm"), role: .destructive) {
                guard let home = bearbeiten else { return }
                Task {
                    await TunnelBedienung.loeschen(home, daten: daten, tunnel: tunnel, plus: plus)
                    schliessen()
                }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("homes.delete.message"))
        }
        .sheet(isPresented: $sucherOffen) {
            WireGuardQRSucher(gescheitert: {
                sucherOffen = false
                wgFehler = T("wg.error.camera")
            }) { text in
                sucherOffen = false
                wgPruefen(text)
            }
            .ignoresSafeArea()
        }
        .fileImporter(isPresented: $dateiOffen, allowedContentTypes: [.data, .plainText]) { wgDatei($0) }
        .onChange(of: feld) { alt, neu in
            if alt == .gruppe { gruppeAufraeumen() }
            // Kurz in Safari nachgesehen und zurück: Ein verdecktes Feld leerte iOS beim ersten Buchstaben. Darum geht es wieder auf.
            if let neu, klartext.weiterschreiben(neu, leer: wert(neu).isEmpty) { Task { feld = neu } }
        }
        // Kommt, bevor iOS das Bild für die App-Übersicht macht.
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            if let f = feld, klartext.offen.contains(f) { feld = nil }
            klartext.verlassen()
        }
    }

    struct Anfang: Equatable {
        var eingabe = EinrichtungsEingabe()
        var wireGuard: String?
        var wgName = ""
    }

    /// Ginge beim Schließen etwas verloren? Neu: Kennwort, Schlüssel oder gelesener QR-Code; alles andere merkt sich `EinrichtungsEntwurf`.
    /// Beim Ändern jede Abweichung vom Gespeicherten.
    static func istOffen(_ jetzt: Anfang, anfang: Anfang, bearbeiten: Bool) -> Bool {
        guard bearbeiten else { return !jetzt.eingabe.kennwort.isEmpty || !jetzt.eingabe.geheimnis.isEmpty || jetzt.wireGuard != nil }
        return jetzt != anfang
    }

    private var stand0: Anfang { Anfang(eingabe: eingabe, wireGuard: wgKonfig?.wgQuickText, wgName: wgName) }

    private var istOffen: Bool {
        seite != .fertig && !gebaut && !UserDefaults.standard.bool(forKey: "seedDemo") && Self.istOffen(stand0, anfang: anfang, bearbeiten: bearbeiten != nil)
    }

    private func entwurfSichern() {
        guard bearbeiten == nil, seite != .fertig, !speichert, !UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        EinrichtungsEntwurf(eingabe, erledigt: erledigt).sichern()
    }

    /// Woran die Seite das Feld wiederfindet, wenn die Tastatur kommt.
    static func kennung(_ f: Feld) -> String { "feld-\(f)" }

    private func wert(_ f: Feld) -> String {
        switch f {
        case .kennwort: return eingabe.kennwort
        case .geheimnis: return eingabe.geheimnis
        case .adresse, .konto, .gruppe, .name, .wgName: return ""
        }
    }

    // MARK: Fortschritt

    /// Fertige Schritte und Zahl der Schritte dieses Wegs. nil auf der Frage: Da ist der Weg noch offen.
    static func stand(_ seite: Seite, bearbeiten: Bool) -> (fertig: Int, von: Int)? {
        switch seite {
        case .frage, .fertig: return nil
        case .anleitung: return (0, 4)
        case .adresse: return bearbeiten ? (0, 3) : (1, 4)
        case .zugang: return bearbeiten ? (1, 3) : (2, 4)
        case .name: return bearbeiten ? (2, 3) : (3, 4)
        case .einlesen: return (0, 2)
        case .gelesen: return (1, 2)
        }
    }

    private var stand: (fertig: Int, von: Int)? { Self.stand(seite, bearbeiten: bearbeiten != nil) }

    /// Beim Bearbeiten steht die Röhre schon.
    private var abschnitte: CGFloat {
        let von = stand?.von ?? 4
        return bearbeiten != nil || gebaut ? CGFloat(von) : CGFloat(stand?.fertig ?? 0)
    }

    private var zurueckKnopf: (() -> Void)? {
        guard hinweisGesehen || bearbeiten != nil, vorige != nil, !speichert else { return nil }
        return {
            guard let ziel = vorige else { return }
            fehlerAnzeigen = false
            wgFehler = nil
            wechseln(ziel)
        }
    }

    private var vorige: Seite? {
        switch seite {
        case .frage, .fertig: return nil
        case .anleitung: return .frage
        case .adresse: return bearbeiten == nil ? .anleitung : nil
        case .zugang: return .adresse
        case .name: return .zugang
        case .einlesen: return bearbeiten == nil ? .frage : .gelesen
        case .gelesen: return bearbeiten == nil ? .einlesen : nil
        }
    }

    /// Wo die Angabe steht, an der es lag: bei einer unbekannten Adresse die Adresse, sonst Konto und Kennwort.
    static func pruefSeite(_ grund: String?, art: TunnelArt) -> Seite {
        if art == .wireGuard { return .gelesen }
        return grund == "error.server.notfound" ? .adresse : .zugang
    }

    /// Nach einem Fehler, der an den Angaben liegt: direkt dorthin, so wie sie eingegeben wurden.
    private func zugangPruefen(_ grund: String?) {
        guard let home = daten.zuhause.first(where: { $0.id == fertigID }) else { return schliessen() }
        nachbessern = home
        anfang = stand0
        fehlerAnzeigen = false
        wechseln(Self.pruefSeite(grund, art: home.art))
    }

    private func wechseln(_ ziel: Seite) {
        feld = nil
        speicherFehler = nil
        klartext = Klartext()
        withAnimation(wenigBewegung ? nil : .easeInOut(duration: 0.4)) { seite = ziel }
    }

    // MARK: Inhalt

    private var inhalt: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Mit offener Tastatur zählt nur, was man schreibt: Titel, Feld und Knopf sind dann ganz zu sehen.
            if !tippt {
                BauRoehre(stand: abschnitte, schritte: stand?.von ?? 4, groesse: RoehrenGroesse.einrichten(platz, gross: gross), mitHaus: seite != .frage)
                    .padding(.bottom, stand == nil ? 16 : (platz.klein ? 6 : 10))
                if let stand {
                    Text(T("setup.step", stand.fertig + 1, stand.von).fest)
                        .ht(.zusatz, HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, platz.klein ? 0 : 2)
                }
            }
            HTTitel(titel)
                .padding(.top, tippt && !engeZeilen ? 6 : 0)
            // Erst die Frage, dann wie lange es dauert und wo es am besten geht.
            if seite == .frage {
                Text(T("setup.pick.lead").fest)
                    .ht(.zusatz, HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
            }
            Group {
                switch seite {
                case .frage: frage
                case .anleitung: anleitung
                case .adresse: adresse
                case .zugang: zugang
                case .name: nameSchritt
                case .einlesen: einlesen
                case .gelesen: gelesen
                case .fertig: EmptyView()
                }
            }
            if let home = bearbeiten {
                WortKnopf(text: T("homes.delete.confirm"), farbe: HTStyle.Farbe.schlecht) { loeschenFragen = true }
                    .accessibilityLabel(Text(T("homes.delete.a11y", home.name)))
                    .padding(.top, 20)
            }
            if let speicherFehler { fehlerZeile(speicherFehler) }
        }
        .padding(.horizontal, HTStyle.Mass.rand)
        .padding(.bottom, tippt ? 0 : HTStyle.Mass.eng)
        .animation(wenigBewegung ? nil : .easeOut(duration: 0.2), value: tippt)
    }

    private var titel: String {
        switch seite {
        case .frage: return T("setup.kind.title")
        case .anleitung: return T(istFritz ? "setup.prep.title" : "setup.ike.title")
        case .adresse: return T(istFritz ? "setup.q.address" : "setup.q.address.ike")
        case .zugang: return T("setup.q.access")
        case .name: return T("setup.q.name")
        case .einlesen: return T("setup.wg.title")
        case .gelesen: return T(bearbeiten == nil ? "setup.wg.found" : "homes.edit.title")
        case .fertig: return ""
        }
    }

    // MARK: Was steht bei dir zu Hause?

    private var frage: some View {
        VStack(alignment: .leading, spacing: 0) {
            wahl("FRITZ!Box", T("setup.pick.fritz")) { beginnen(.fritzIPSec) }
            if WireGuardFreigabe.sichtbar {
                wahl("WireGuard", T("setup.pick.wg")) { wechseln(.einlesen) }
                    .accessibilityHint(Text(T("setup.wg.hint")))
            }
            wahl(T("setup.pick.ikev2"), T("setup.pick.ikev2.sub")) { beginnen(.ikev2) }
            Haarlinie()
            Text(T("setup.pick.note").fest)
                .ht(.zusatz, HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 18)
        }
        .padding(.top, 16)
    }

    private func wahl(_ name: String, _ unter: String, _ tun: @escaping () -> Void) -> some View {
        Button(action: tun) { HTZeile(titel: name, unter: unter, hoehe: 76, rolle: .wahl) }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
    }

    private func beginnen(_ art: TunnelArt) {
        if eingabe.art != art { eingabe.art = art }
        wechseln(.anleitung)
    }

    // MARK: Vorbereiten

    private var anleitung: some View {
        VStack(alignment: .leading, spacing: 0) {
            if istFritz {
                NummerSchritt(nummer: 1, titel: T("setup.prep.1"), text: T("setup.prep.1.sub"), fertig: haken(1)) { EmptyView() }
                NummerSchritt(nummer: 2, titel: T("setup.prep.2"), text: T("setup.prep.2.path"), fertig: haken(2)) { EmptyView() }
                // Kein eigener Kreis: Abgehakt werden die drei Angaben darunter.
                NummerSchritt(nummer: 3, titel: T("setup.prep.3"), text: nil, fertig: .constant(Self.angaben.isSubset(of: erledigt)), kreis: false) { begriffe }
            } else {
                NummerSchritt(nummer: 1, titel: "**" + T("setup.ike.address") + "**", text: T("setup.ike.address.sub"), fertig: haken(1)) { EmptyView() }
                NummerSchritt(nummer: 2, titel: "**" + T("setup.ike.login") + "**", text: T("setup.ike.login.sub"), fertig: haken(2)) { EmptyView() }
                NummerSchritt(nummer: 3, titel: "**" + T("setup.ike.remote") + "**", text: T("setup.ike.remote.sub"), fertig: haken(3)) { EmptyView() }
            }
        }
        .padding(.top, 8)
    }

    /// Die drei Angaben des dritten Schritts. Sind alle da, ist er fertig.
    static let angaben: Set<String> = ["adresse", "konto", "schluessel"]

    /// Merker eines Schritts. Jeder Weg hat eigene: Was bei der FRITZ!Box erledigt ist, ist es beim eigenen Server noch nicht.
    static func punkt(_ art: TunnelArt, _ nummer: Int) -> String { "\(art.rawValue)-\(nummer)" }

    private func haken(_ nummer: Int) -> Binding<Bool> { haken(Self.punkt(eingabe.art, nummer)) }

    private func haken(_ punkt: String) -> Binding<Bool> {
        Binding(get: { erledigt.contains(punkt) }, set: { an in
            withAnimation(.easeOut(duration: 0.2)) { if an { _ = erledigt.insert(punkt) } else { _ = erledigt.remove(punkt) } }
        })
    }

    /// Genau die Wörter der nächsten Seiten, je mit Fundort. Den Gruppennamen übernimmt Homevia vom Konto, er steht erst dort.
    private var begriffe: some View {
        VStack(alignment: .leading, spacing: 0) {
            begriff(T("setup.term.address"), T("setup.src.address"), haken("adresse"))
            begriff(T("setup.term.account") + " · " + T("setup.access.password"), T("setup.src.user"), haken("konto"))
            begriff(T("setup.access.secret"), T("setup.src.vpn"), haken("schluessel"))
        }
    }

    private func begriff(_ wort: String, _ ort: String, _ fertig: Binding<Bool>) -> some View {
        Button { fertig.wrappedValue.toggle() } label: {
            HStack(alignment: .firstTextBaseline, spacing: platz.schmal ? 6 : 10) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(wort.fest).ht(.begriff, fertig.wrappedValue ? HTStyle.Farbe.leise : HTStyle.Farbe.text)
                    if !fertig.wrappedValue { Text(ort.fest).ht(.zusatz, HTStyle.Farbe.leise) }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                HakenKreis(an: fertig.wrappedValue, zu: .begriff)
            }
            .padding(.vertical, platz.schmal ? 0 : 4)
            .frame(minHeight: HTStyle.Mass.minZiel)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(fertig.wrappedValue ? .isSelected : [])
    }

    // MARK: Adresse

    private var adresse: some View {
        VStack(alignment: .leading, spacing: 0) {
            EinzelFeld(aktiv: true) {
                TextField("abc123xyz.myfritz.net", text: $eingabe.serverAdresse)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.next)
                    .onSubmit(weiter)
                    .focused($feld, equals: .adresse)
                    .accessibilityLabel(T(istFritz ? "setup.term.address" : "setup.address.field"))
            }
            .id(Self.kennung(.adresse))
            fehlerText(fuer: [.adresseFehlt, .adresseUngueltig])
            Text(T(istFritz ? "setup.q.address.help" : "setup.ike.address.sub").fest)
                .ht(.zusatz, HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 14)
    }

    // MARK: Zugang

    private var zugang: some View {
        VStack(alignment: .leading, spacing: 0) {
            EingabeZeile(name: T("setup.term.account"), aktiv: feld == .konto, eng: engeZeilen, anteil: anteil) {
                TextField("anna", text: $eingabe.konto)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.next)
                    .onSubmit { feld = .kennwort }
                    .focused($feld, equals: .konto)
                    .accessibilityLabel(T("setup.access.account"))
            }
            .id(Self.kennung(.konto))
            fehlerText(fuer: [.kontoFehlt])
            geheimeZeile(.kennwort, T("setup.access.password"), $eingabe.kennwort) { feld = istFritz ? .geheimnis : .gruppe }
            fehlerText(fuer: [.kennwortFehlt])
            if istFritz {
                // Derselbe Name wie beim Vorbereiten. Der Schlüssel ist lang: Er steht unter seinem Namen in voller Breite.
                let hoch = gross || Self.schluesselGestapelt(eng: engeZeilen, offen: klartext.offen.contains(.geheimnis))
                geheimeZeile(.geheimnis, T(hoch ? "setup.access.secret" : "setup.secret.name"), unter: hoch ? nil : T("setup.term.secret"),
                             $eingabe.geheimnis, gestapelt: hoch) { feld = .gruppe }
                fehlerText(fuer: [.geheimnisFehlt])
                EingabeZeile(name: T("setup.access.group"), aktiv: feld == .gruppe, eng: engeZeilen, anteil: anteil, zusatz: gruppeEigen || eingabe.konto.isEmpty ? nil : T("setup.group.same")) {
                    TextField("anna", text: gruppe)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.next)
                        .onSubmit(weiter)
                        .focused($feld, equals: .gruppe)
                        .accessibilityLabel(T("setup.access.group"))
                        .accessibilityHint(Text(T("setup.access.group.help")))
                }
                .id(Self.kennung(.gruppe))
            } else {
                EingabeZeile(name: T("setup.ike.remote"), aktiv: feld == .gruppe, eng: engeZeilen) {
                    TextField(T("setup.access.remoteid.example"), text: $eingabe.gruppe)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.next)
                        .onSubmit(weiter)
                        .focused($feld, equals: .gruppe)
                        .accessibilityLabel(T("setup.access.remoteid"))
                }
                .id(Self.kennung(.gruppe))
            }
            if !tippt {
                Text(T("setup.access.keep").fest)
                    .ht(.zusatz, HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
            }
        }
        .padding(.top, engeZeilen ? 4 : 10)
    }

    /// Kleines iPhone mit Tastatur: Zeilen 44 statt 48 hoch, dann stehen der Titel und alle vier Zeilen ganz darüber.
    private var engeZeilen: Bool { tippt && platz.klein && seite == .zugang }

    /// Linke Spalte. „Geheimer Schlüssel“ braucht bei der FRITZ!Box etwas mehr Platz als „Remote-ID“.
    private var anteil: CGFloat { istFritz ? 0.42 : 0.38 }

    /// Kennwort oder Schlüssel, mit einem Auge zum Nachlesen: Ein langer Schlüssel lässt sich sonst nicht prüfen.
    private func geheimeZeile(_ f: Feld, _ name: String, unter: String? = nil, _ text: Binding<String>, gestapelt fest: Bool = false,
                              _ weiter: @escaping () -> Void) -> some View {
        let offen = klartext.offen.contains(f), rolle = HTRolle.zeile.schrift(platz, gross: gross, faktor: faktor).punkt
        let halbe = Self.wertBreite(platz, anteil: anteil), ganze = Self.wertBreite(platz, anteil: nil)
        // Ein sichtbares Kennwort rückt nur dann unter seinen Namen, wenn es daneben nicht in eine Zeile passt.
        let gestapelt = fest || (offen && Self.festeBreite(text.wrappedValue, punkt: rolle) > halbe)
        let weite = gestapelt || gross ? ganze : halbe
        // 320 breit mit Tastatur: Der Name braucht dort schon zwei Zeilen, der zweite Name wartet, bis sie zu ist.
        return EingabeZeile(name: name, aktiv: feld == f, eng: engeZeilen, anteil: anteil, unter: engeZeilen && platz.schmal ? nil : unter,
                            gestapelt: gestapelt, auge: AugeKnopf(offen: offen, name: name) { aufdecken(f) }) {
            Group {
                if offen {
                    // Feste Zeichenbreite: l, 1 und I sind zu unterscheiden. Bis drei Zeilen, damit nichts abgeschnitten ist.
                    TextField("", text: Self.einzeilig(text, eingabe: weiter), axis: .vertical)
                        .lineLimit(1...3)
                        .font(.system(size: Self.klartextPunkt(rolle, zeichen: text.wrappedValue.count, weite: weite), weight: .medium, design: .monospaced))
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .background { OhneErsetzung(aktiv: feld == f) }
                } else {
                    // Kleinere Punkte: Auch ein langer Schlüssel passt ohne „…“ in die Zeile.
                    SecureField("", text: text)
                        .font(.system(size: Self.punkteGroesse(gross ? (platz.klein ? 25 : 28) : 13, zeichen: text.wrappedValue.count, weite: weite), weight: .medium))
                }
            }
            .submitLabel(.next)
            .onSubmit(weiter)
            .focused($feld, equals: f)
            .accessibilityLabel(unter.map { name + ", " + $0 } ?? name)
        }
        .id(Self.kennung(f))
    }

    /// Der Schlüssel steht unter seinem Namen, sichtbar oder nicht: Beim Aufdecken springt nichts. Nur auf dem kleinen iPhone bleibt er mit
    /// offener Tastatur daneben, solange er verdeckt ist, damit alle vier Zeilen und der Knopf zu sehen sind.
    static func schluesselGestapelt(eng: Bool, offen: Bool) -> Bool { !eng || offen }

    /// Platz für den Wert neben dem Auge, auf dem schmalsten iPhone der Klasse. `anteil`: Breite des Worts links; nil: Der Wert steht darunter.
    static func wertBreite(_ platz: HTPlatz, anteil: CGFloat?) -> CGFloat {
        let zeile: CGFloat = (platz.schmal ? 320 : 375) - 2 * HTStyle.Mass.rand
        let links = anteil.map { (zeile * $0).rounded() + 12 } ?? 0
        // 4 Luft: So eng rechnet auch iOS nicht.
        return zeile - links - HTStyle.Mass.minZiel - 4
    }

    static func festeBreite(_ text: String, punkt: CGFloat) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: UIFont.monospacedSystemFont(ofSize: punkt, weight: .medium)]).width
    }

    /// Schriftgröße des sichtbaren Werts: 16 Zeichen stehen auf jeder Breite und bei jeder Schriftgröße in einer Zeile. Längere werden bis 17
    /// kleiner, dann brechen sie am Zeilenende um.
    static func klartextPunkt(_ rolle: CGFloat, zeichen: Int, weite: CGFloat) -> CGFloat {
        let passt = weite / festeBreite(String(repeating: "0", count: max(1, zeichen)), punkt: 1)
        return min(rolle, max(17, passt))
    }

    /// Größe der Punkte, wenn der Wert verdeckt ist. Jede Größe wird gemessen: Kleine Schrift läuft bei iOS weiter, als sich aus großer ergibt.
    static func punkteGroesse(_ hoechstens: CGFloat, zeichen: Int, weite: CGFloat) -> CGFloat {
        let punkte = String(repeating: "•", count: max(1, zeichen))
        var punkt = hoechstens
        while punkt > 4, HTMessung.breite(punkte, punkt: punkt, gewicht: .medium) > weite * 0.96 { punkt -= 0.5 }
        return punkt
    }

    private func aufdecken(_ f: Feld) {
        let schreibt = feld == f
        if klartext.offen.contains(f) {
            klartext.verdecken(f)
            // Ein verdecktes Feld leert iOS beim Weiterschreiben. Darum geht die Tastatur zu, statt dass der nächste Buchstabe alles löscht.
            if schreibt { feld = nil }
        } else {
            klartext.aufdecken(f)
            if schreibt { Task { feld = f } }
        }
    }

    /// Ein Feld über mehrere Zeilen macht aus „Weiter“ einen Umbruch. Der gehört nie ins Kennwort, auch nicht beim Einfügen.
    static func einzeilig(_ text: Binding<String>, eingabe: @escaping () -> Void) -> Binding<String> {
        Binding(get: { text.wrappedValue }, set: { neu in
            let rein = neu.components(separatedBy: .newlines).joined()
            text.wrappedValue = rein
            if rein != neu { eingabe() }
        })
    }

    /// Zeigt das Konto, solange niemand etwas anderes schreibt.
    private var gruppe: Binding<String> {
        Binding(get: { gruppeEigen ? eingabe.gruppe : eingabe.konto }, set: { neu in
            guard gruppeEigen || neu != eingabe.konto else { return }
            gruppeEigen = true
            eingabe.gruppe = neu
        })
    }

    /// Leer oder gleich dem Konto heißt wieder „wie Konto“.
    private func gruppeAufraeumen() {
        guard istFritz, !Self.zeigtMehr(eingabe) else { return }
        eingabe.gruppe = ""
        gruppeEigen = false
    }

    /// Weicht der Gruppenname vom Benutzernamen ab, steht er beim Ändern gleich offen da: Sonst bliebe ein falscher Wert unsichtbar.
    static func zeigtMehr(_ e: EinrichtungsEingabe) -> Bool { !e.gruppe.isEmpty && e.gruppe != e.konto }

    // MARK: Name

    private var nameSchritt: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                namensFeld($eingabe.name, .name, beispiel: T("demo.home1"))
                fehlerText(fuer: [.nameFehlt])
            }
            .id(Self.kennung(.name))
            if bearbeiten == nil, !tippt, !tunnelLaeuft { iosHinweis(.satz, HTStyle.Farbe.text).padding(.top, 14) }
        }
        .padding(.top, 14)
    }

    /// Eine Zeile statt eines nachgebauten Dialogs: Antippen lässt sich hier nur der Knopf unten.
    private func iosHinweis(_ rolle: HTRolle, _ farbe: Color) -> some View {
        // Was danach von selbst geschieht, steht vor dem Tipp da. Läuft schon ein Tunnel, probiert Homevia nichts aus.
        Text((T("setup.ios.next") + (pausiert ? "" : " " + T("setup.ios.then"))).mitFett)
            .ht(rolle, farbe)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Schon ausgefüllt, mit einem Kreuz zum Leeren.
    private func namensFeld(_ text: Binding<String>, _ kennung: Feld, beispiel: String) -> some View {
        EinzelFeld(aktiv: true) {
            HStack(spacing: 0) {
                TextField(beispiel, text: text)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .focused($feld, equals: kennung)
                    .accessibilityLabel(T("setup.name.field"))
                if !text.wrappedValue.isEmpty {
                    Button { text.wrappedValue = "" } label: {
                        Zeichen(art: .kreuz, groesse: 18, strich: 2, farbe: HTStyle.Farbe.leise)
                            .frame(width: HTStyle.Mass.minZiel, height: HTStyle.Mass.minZiel, alignment: .trailing)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    // 44 hoch zu treffen, ohne das Feld zu strecken.
                    .padding(.vertical, -4)
                    .accessibilityLabel(Text(T("setup.name.clear")))
                }
            }
        }
    }

    /// Vorschlag für den Namen: Meist gibt es nur ein Zuhause, dann reicht „FRITZ!Box“ oder „Zuhause“.
    static func namensVorschlag(_ art: TunnelArt) -> String {
        art == .fritzIPSec ? "FRITZ!Box" : T("route.home")
    }

    // MARK: WireGuard

    private var einlesen: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("setup.wg.where").fest)
                .ht(.satz, HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            Text(T("setup.wg.path").fest)
                .ht(.zustand, HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
            if let wgFehler { fehlerZeile(wgFehler).padding(.top, 10) }
            if WireGuardQRSucher.kameraAus {
                Text(T("wg.camera.off").fest)
                    .ht(.zusatz, HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
                WortKnopf(text: T("wg.camera.settings"), pfeil: true) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
            }
            if !gross {
                Spacer(minLength: 12)
                SucherBild()
                    .frame(maxWidth: .infinity)
                Spacer(minLength: 12)
            }
        }
    }

    private var gelesen: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let k = wgKonfig, !tippt {
                WertZeile(name: T("wg.import.server"), wert: k.serverName ?? "–")
                // 320 breit: ohne diese Zeile, damit Name, Hinweis und Knopf ohne Rollen zu sehen sind.
                if !platz.schmal { WertZeile(name: T("wg.import.address"), wert: k.schnittstelle.adressen.joined(separator: ", ")) }
                WertZeile(name: T("wg.import.route"), wert: T(k.allesUeberZuhause ? "wg.import.route.all" : "wg.import.route.home"))
            }
            let kleiner = platz.klein && !gross
            VStack(alignment: .leading, spacing: 0) {
                Text(T("setup.wg.name").fest)
                    .ht(.zusatz, HTStyle.Farbe.leise)
                    .padding(.top, tippt ? 14 : (platz.klein ? 12 : 20))
                    .accessibilityHidden(true)
                namensFeld($wgName, .wgName, beispiel: T("wg.name.default"))
            }
            .id(Self.kennung(.wgName))
            if bearbeiten == nil, !tippt, !tunnelLaeuft {
                iosHinweis(kleiner ? .zusatz : .satz, kleiner ? HTStyle.Farbe.leise : HTStyle.Farbe.text)
                    .padding(.top, kleiner ? 7 : 14)
            }
        }
        .padding(.top, 10)
    }

    private func wgDatei(_ ergebnis: Result<URL, Error>) {
        switch ergebnis {
        case .success(let url):
            switch WireGuardDatei.lesen(url) {
            case .success(let text): wgPruefen(text)
            case .failure(let fehler): wgFehler = T(fehler.rawValue)
            }
        case .failure:
            wgFehler = T(WireGuardDatei.Fehler.nichtGeoeffnet.rawValue)
        }
    }

    private func wgPruefen(_ text: String) {
        switch WireGuardKonfig.lesen(text) {
        case .success(let k):
            wgKonfig = k
            wgFehler = nil
            if wgName.isEmpty { wgName = bearbeiten?.name ?? T("wg.name.default") }
            wechseln(.gelesen)
        case .failure(let f):
            wgFehler = T(f.rawValue)
        }
    }

    // MARK: Fehler

    @ViewBuilder
    private func fehlerText(fuer arten: [EingabeFehler]) -> some View {
        if fehlerAnzeigen, let f = eingabe.fehler().first(where: { arten.contains($0) }) { fehlerZeile(T(f.rawValue)) }
    }

    private func fehlerZeile(_ text: String) -> some View {
        Text(text.fest)
            .ht(.zusatz, HTStyle.Farbe.schlecht)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 6)
    }

    /// Fehler, die den aktuellen Schritt betreffen.
    private var fehlerImSchritt: [EingabeFehler] {
        let alle = eingabe.fehler()
        switch seite {
        case .frage, .anleitung, .einlesen, .gelesen, .fertig: return []
        case .adresse: return alle.filter { $0 == .adresseFehlt || $0 == .adresseUngueltig }
        case .zugang: return alle.filter { $0 == .kontoFehlt || $0 == .kennwortFehlt || $0 == .geheimnisFehlt }
        case .name: return alle
        }
    }

    // MARK: Knöpfe

    /// Mit offener Tastatur bleibt nur der Hauptknopf, direkt darüber: So ist das Feld auch auf dem kleinen iPhone zu sehen.
    private var tippt: Bool { feld != nil }

    @ViewBuilder private var fuss: some View {
        if seite == .frage {
            if HeimErinnerung.wirdAngeboten(vorhanden: daten.zuhause.count, bearbeitet: bearbeiten != nil) {
                HeimErinnerungKnopf()
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.bottom, platz.klein ? 8 : 20)
            } else {
                Color.clear.frame(height: 1)
            }
        } else {
            VStack(spacing: 0) {
                switch seite {
                case .einlesen:
                    Button(T("wg.import.scan")) { sucherOffen = true }
                        .buttonStyle(HTHauptKnopf(aktiv: kannScannen))
                        .disabled(!kannScannen)
                    Button(T("wg.import.file")) { dateiOffen = true }
                        .buttonStyle(HTTextKnopf())
                case .gelesen:
                    Button(T(bearbeiten == nil ? "setup.finish" : "homes.edit.save"), action: wgSichern)
                        .buttonStyle(HTHauptKnopf(aktiv: !speichert))
                        .disabled(speichert || wgKonfig == nil)
                    if !tippt {
                        Button(T("wg.import.again")) { wechseln(.einlesen) }
                            .buttonStyle(HTTextKnopf())
                    }
                case .anleitung:
                    Button(T("setup.enter"), action: weiter)
                        .buttonStyle(HTHauptKnopf())
                case .frage, .fertig:
                    EmptyView()
                case .adresse, .zugang, .name:
                    Button(seite == .name ? T(bearbeiten == nil ? "setup.finish" : "homes.edit.save") : T("common.next"), action: weiter)
                        .buttonStyle(HTHauptKnopf(aktiv: !speichert))
                        .disabled(speichert)
                }
            }
            .padding(.horizontal, HTStyle.Mass.rand)
            .padding(.top, tippt ? 6 : 0)
            // Der Balken von iOS zählt schon 34: zusammen 42 über dem Rand, auf dem kleinen iPhone 14.
            .padding(.bottom, tippt ? 12 : (platz.klein ? 14 : 8))
        }
    }

    private var kannScannen: Bool { WireGuardQRSucher.moeglich || UserDefaults.standard.bool(forKey: "seedDemo") }

    private func wgSichern() {
        guard let konfig = wgKonfig else { return }
        let name = wgName
        Task {
            if let home = bearbeiten {
                let neu = daten.wireGuardKonfig(home)?.wgQuickText != konfig.wgQuickText
                await aenderungSichern(zugangNeu: neu) { try daten.aendernWireGuard(home.id, name: name, konfig: konfig) }
            } else {
                await wireGuardFertig(konfig, name: name)
            }
        }
    }

    private func weiter() {
        if seite == .zugang { gruppeAufraeumen() }
        guard fehlerImSchritt.isEmpty else {
            fehlerAnzeigen = true
            return
        }
        fehlerAnzeigen = false
        switch seite {
        case .anleitung: wechseln(.adresse)
        case .adresse: wechseln(.zugang)
        case .zugang:
            if bearbeiten == nil, eingabe.name.isEmpty { eingabe.name = Self.namensVorschlag(eingabe.art) }
            wechseln(.name)
        case .name: Task { await fertig() }
        case .frage, .einlesen, .gelesen, .fertig: break
        }
    }

    /// Anlegen, an iOS geben, ausprobieren (`TunnelBedienung.neuesZuhause`). Hat jemand „Nicht erlauben“ getippt, gibt es nichts zu zeigen, das
    /// Blatt schließt wie bisher.
    private func neuAnlegen(_ anlegen: () throws -> HomeTunnel) async {
        guard plus.freischaltung.darfZuhauseAnlegen(vorhanden: daten.zuhause.count) else { return }
        speichert = true
        speicherFehler = nil
        defer { speichert = false }
        do {
            let neu = try await TunnelBedienung.neuesZuhause(daten: daten, tunnel: tunnel, autoSchutz: plus.hatPlus ? daten.autoSchutz : nil,
                                                             anlegen: anlegen)
            HeimErinnerung.loeschen()
            EinrichtungsEntwurf.loeschen()
            guard neu.art != .abgelehnt else { return await fertigGebaut() }
            angelegt = neu.art
            fertigID = neu.home.id
            wechseln(.fertig)
        } catch {
            speicherFehler = T("setup.error.keychain")
        }
    }

    /// Dann bleibt der bisherige Tunnel, und iOS wird nichts gefragt.
    private var tunnelLaeuft: Bool { tunnel.stehtEiner }

    /// Dann verbindet Homevia nach dem Einrichten nicht von selbst.
    private var pausiert: Bool { plus.hatPlus && daten.autoSchutz.aktiv && tunnel.autoPausiert }

    /// Die Röhre erreicht das Haus, dann schließt das Blatt.
    private func fertigGebaut() async {
        withAnimation(wenigBewegung ? nil : .easeInOut(duration: 0.4)) { gebaut = true }
        if !wenigBewegung { try? await Task.sleep(nanoseconds: 500_000_000) }
        schliessen()
    }

    // MARK: Vorbelegen

    private func vorbelegen() {
        let d = UserDefaults.standard
        if d.bool(forKey: "seedDemo"), bearbeiten == nil {
            demoSeite(d.string(forKey: "demoSchritt") ?? "")
            return
        }
        guard let home = bearbeiten else { return entwurfHolen() }
        guard seite == .frage else { return }
        if home.art == .wireGuard {
            wgKonfig = daten.wireGuardKonfig(home)
            wgName = home.name
            seite = .gelesen
        } else {
            eingabe = daten.eingabe(fuer: home)
            gruppeEigen = Self.zeigtMehr(eingabe)
            // Folgt sie dem Konto, bleibt sie leer: Ein geändertes Konto nimmt sie sonst nicht mit.
            if istFritz, !gruppeEigen { eingabe.gruppe = "" }
            seite = .adresse
        }
        anfang = stand0
    }

    /// Weiter, wo man war: bei der Adresse, oder noch beim Vorbereiten.
    private func entwurfHolen() {
        guard seite == .frage, eingabe == EinrichtungsEingabe(), let entwurf = EinrichtungsEntwurf.laden() else { return }
        eingabe = entwurf.eingabe
        erledigt = Set(entwurf.erledigt)
        gruppeEigen = Self.zeigtMehr(eingabe)
        seite = entwurf.adresse.isEmpty ? .anleitung : .adresse
    }

    /// Nur für Belegbilder: `-seedDemo YES -demoSchritt anleitung | 1 | 2 | 3 | server | wg | gelesen | fertig |
    /// gespeichert | pausiert | getrennt`, `-demoTastatur YES`, `-demoSichtbar YES`.
    private func demoSeite(_ schritt: String) {
        let name = T("demo.home1")
        if ["1", "2", "3"].contains(schritt) {
            eingabe = EinrichtungsEingabe(name: schritt == "3" ? name : "", art: .fritzIPSec, serverAdresse: "abc123xyz.myfritz.net", konto: "anna",
                                          kennwort: "Beispiel27", gruppe: "", geheimnis: "Beispiel27Muster")
        }
        if UserDefaults.standard.bool(forKey: "demoSichtbar") { [Feld.kennwort, .geheimnis].forEach { klartext.aufdecken($0) } }
        switch schritt {
        case "anleitung": seite = .anleitung
        case "haken":
            erledigt = [Self.punkt(.fritzIPSec, 1), Self.punkt(.fritzIPSec, 2), "adresse"]
            seite = .anleitung
        case "1": seite = .adresse
        case "2": seite = .zugang
        case "3": seite = .name
        case "server":
            eingabe.art = .ikev2
            seite = .anleitung
        case "wg": seite = .einlesen
        case "gelesen":
            let key = Data(repeating: 7, count: 32).base64EncodedString()
            let text = "[Interface]\nPrivateKey = \(key)\nAddress = 192.168.178.201/24\n[Peer]\nPublicKey = \(key)\nAllowedIPs = 0.0.0.0/0, ::/0\nEndpoint = k7m2x9q4w1.myfritz.net:51820\n"
            wgKonfig = try? WireGuardKonfig.lesen(text).get()
            wgName = name
            seite = .gelesen
        case "fertig", "gespeichert", "pausiert", "getrennt":
            if schritt == "gespeichert" { angelegt = .gespeichert }
            if schritt == "pausiert" { angelegt = .pausiert }
            seite = .fertig
        default: break
        }
        guard UserDefaults.standard.bool(forKey: "demoTastatur") else { return }
        Task {
            // Auf einem langsamen Mac steht das Blatt beim ersten Mal noch nicht.
            for _ in 0..<4 {
                try? await Task.sleep(nanoseconds: 700_000_000)
                if feld == nil { feld = schritt == "gelesen" ? .wgName : (schritt == "2" ? .gruppe : (schritt == "1" ? .adresse : .name)) }
            }
        }
    }

    // MARK: Sichern

    /// Ändern und, wenn iOS dieses Zuhause schon kennt, die VPN-Einstellungen gleich mit erneuern.
    private func aenderungSichern(zugangNeu: Bool, _ aendern: () throws -> HomeTunnel?) async {
        speichert = true
        defer { speichert = false }
        do {
            guard let home = try aendern() else { return }
            if vorhanden == nil {
                let neu = await TunnelBedienung.nachgebessert(home, autoSchutz: plus.hatPlus ? daten.autoSchutz : nil, tunnel: tunnel)
                guard neu.art != .abgelehnt else { return schliessen() }
                angelegt = neu.art
                nachbessern = nil
                wechseln(.fertig)
                return
            }
            await TunnelBedienung.geaendert(home, zugangNeu: zugangNeu, autoSchutz: plus.hatPlus ? daten.autoSchutz : nil, tunnel: tunnel)
            schliessen()
        } catch {
            speicherFehler = T("setup.error.keychain")
        }
    }

    private func fertig() async {
        if let home = bearbeiten {
            let neu = eingabe.andererZugang(als: daten.eingabe(fuer: home))
            await aenderungSichern(zugangNeu: neu) { try daten.aendern(home.id, eingabe) }
            return
        }
        await neuAnlegen { try daten.anlegen(eingabe) }
    }

    /// WireGuard: Zuhause aus den geprüften Einstellungen anlegen, dann wie bei IPSec an iOS übergeben (Abfrage „VPN hinzufügen?“).
    private func wireGuardFertig(_ konfig: WireGuardKonfig, name: String) async {
        await neuAnlegen { try daten.anlegenWireGuard(name: name, konfig: konfig) }
    }
}

/// Welche geheimen Felder gerade im Klartext stehen. Verlässt man die App, sind alle zu; das zuletzt offene geht beim Weiterschreiben wieder auf.
struct Klartext<Feld: Hashable> {
    private(set) var offen: Set<Feld> = []
    private(set) var gemerkt: Set<Feld> = []

    mutating func aufdecken(_ f: Feld) {
        offen.insert(f)
        gemerkt.remove(f)
    }

    /// Von Hand verdeckt bleibt verdeckt.
    mutating func verdecken(_ f: Feld) {
        offen.remove(f)
        gemerkt.remove(f)
    }

    mutating func verlassen() {
        gemerkt.formUnion(offen)
        offen = []
    }

    /// Wahr, wenn das Feld dafür wieder aufgegangen ist.
    mutating func weiterschreiben(_ f: Feld, leer: Bool) -> Bool {
        guard gemerkt.contains(f) else { return false }
        gemerkt.remove(f)
        guard !leer else { return false }
        offen.insert(f)
        return true
    }
}

/// Ein nummerierter Schritt: große leichte Ziffer links, Satz und Fundort rechts, darüber eine Haarlinie.
private struct NummerSchritt<Zusatz: View>: View {
    let nummer: Int
    let titel: String
    let text: String?
    /// Abgehakt bleibt nur die Überschrift stehen: Am Computer sieht man auf einen Blick, was noch fehlt.
    let fertig: Binding<Bool>
    /// Ohne Kreis ist die Zeile nur Überschrift: Was darunter steht, wird einzeln abgehakt und bleibt immer sichtbar.
    var kreis = true
    @ViewBuilder var zusatz: Zusatz
    @Environment(\.htPlatz) private var platz
    @Environment(\.dynamicTypeSize) private var schrift
    @ScaledMetric(relativeTo: .body) private var faktor: CGFloat = 1

    /// Um so viel ist die Ziffer höher als die Großbuchstaben des Satzes.
    private var tiefer: CGFloat {
        let gross = schrift.isAccessibilitySize
        return 2 * (HTRolle.nummer.schrift(platz, gross: gross, faktor: faktor).halbeKappe - HTRolle.satz.schrift(platz, gross: gross, faktor: faktor).halbeKappe)
    }

    var body: some View {
        let gross = schrift.isAccessibilitySize, spalte: CGFloat = gross ? 40 : 34
        VStack(spacing: 0) {
            Haarlinie()
            if kreis {
                Button { fertig.wrappedValue.toggle() } label: { zeile(spalte) }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(fertig.wrappedValue ? .isSelected : [])
            } else {
                zeile(spalte)
                    .accessibilityElement(children: .combine)
            }
            if !kreis || !fertig.wrappedValue { zusatz.padding(.leading, spalte) }
        }
        .padding(.bottom, (kreis && fertig.wrappedValue) || Zusatz.self == EmptyView.self ? 0 : 8)
    }

    private func zeile(_ spalte: CGFloat) -> some View {
        let an = fertig.wrappedValue
        return HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(verbatim: "\(nummer)")
                .ht(.nummer, an ? HTStyle.Farbe.leise : HTStyle.Farbe.text)
                // Oberkante der Ziffer auf der Oberkante der Großbuchstaben daneben.
                .alignmentGuide(.firstTextBaseline) { d in d[.firstTextBaseline] - tiefer }
                .frame(width: spalte, alignment: .leading)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(titel.mitFett)
                    .ht(.satz, an ? HTStyle.Farbe.leise : HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
                if let text, !an {
                    Text(text.fest)
                        .ht(.zusatz, HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            if kreis {
                HakenKreis(an: an, zu: .satz)
                    .padding(.leading, platz.schmal ? 6 : 10)
            }
        }
        .padding(.vertical, platz.schmal ? 7 : (platz.klein || schrift.isAccessibilitySize ? 9 : 13))
        .frame(minHeight: HTStyle.Mass.minZiel)
        .contentShape(Rectangle())
    }
}

/// Kreis zum Abhaken, mittig zur ersten Zeile daneben. In Tinte: Grün heißt in dieser App immer „geschützt“.
private struct HakenKreis: View {
    let an: Bool
    let zu: HTRolle
    @Environment(\.htPlatz) private var platz
    @Environment(\.htGrund) private var grund
    @Environment(\.dynamicTypeSize) private var schrift
    @ScaledMetric(relativeTo: .body) private var faktor: CGFloat = 1

    var body: some View {
        let gross = schrift.isAccessibilitySize, seite: CGFloat = gross ? 32 : (platz.schmal ? 22 : 24)
        let kappe = zu.schrift(platz, gross: gross, faktor: faktor).halbeKappe
        ZStack {
            Circle().fill(an ? HTStyle.Farbe.text : Color.clear)
            Circle().strokeBorder(an ? HTStyle.Farbe.text : HTStyle.Farbe.fern, lineWidth: 1.6)
            if an {
                HTZeichen(art: .haken)
                    .stroke(grund, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
                    .frame(width: seite * 0.62, height: seite * 0.62)
            }
        }
        .frame(width: seite, height: seite)
        .alignmentGuide(.firstTextBaseline) { d in d[VerticalAlignment.center] + kappe }
        .accessibilityHidden(true)
    }
}

/// Einzelnes Eingabefeld: groß, nur mit einer kräftigen Linie darunter.
private struct EinzelFeld<Inhalt: View>: View {
    let aktiv: Bool
    @ViewBuilder let inhalt: Inhalt
    @Environment(\.htPlatz) private var platz

    var body: some View {
        VStack(spacing: 0) {
            inhalt
                .ht(.eingabe, HTStyle.Farbe.text)
                .frame(minHeight: platz.klein ? 42 : 50)
            Rectangle()
                .fill(aktiv ? HTStyle.Farbe.text : HTStyle.Farbe.linie)
                .frame(height: 2)
        }
        .padding(.bottom, platz.klein ? 8 : 12)
    }
}

/// Eingabe als Zeile: links das Wort, rechts der Wert; die aktive Zeile hat eine kräftige Linie.
private struct EingabeZeile<Inhalt: View>: View {
    let name: String
    let aktiv: Bool
    var eng = false
    /// Breite des Worts links.
    var anteil: CGFloat = 0.38
    var zusatz: String?
    /// Zweiter Name darunter, klein.
    var unter: String?
    /// Der Wert steht unter dem Wort, in voller Breite bis zum Auge.
    var gestapelt = false
    var auge: AugeKnopf?
    @ViewBuilder let inhalt: Inhalt
    @Environment(\.htPlatz) private var platz
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        VStack(spacing: 0) {
            if schrift.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 0) {
                    wort
                    HStack(alignment: .firstTextBaseline, spacing: 0) {
                        inhalt.ht(.zeile, HTStyle.Farbe.text)
                        auge
                    }
                    rechts
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 8)
            } else {
                // Dieselben Felder in beiden Anordnungen: Beim Wechsel bleibt offen, wo man gerade schreibt.
                let reihe = gestapelt ? AnyLayout(VStackLayout(alignment: .leading, spacing: 1)) : AnyLayout(ZeilenRaster(anteil: anteil))
                reihe {
                    VStack(alignment: .leading, spacing: 0) {
                        wort
                        if let unter {
                            Text(unter.fest)
                                .ht(.stunde, HTStyle.Farbe.leise)
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityHidden(true)
                        }
                    }
                    HStack(alignment: .firstTextBaseline, spacing: auge == nil ? 12 : 0) {
                        inhalt.ht(.zeile, HTStyle.Farbe.text)
                        rechts
                        auge
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, eng ? 4 : (platz.klein ? 6 : 8))
                .frame(minHeight: eng ? 44 : (platz.klein ? 48 : 54))
            }
            Rectangle()
                .fill(aktiv ? HTStyle.Farbe.text : HTStyle.Farbe.linie)
                .frame(height: aktiv ? 2 : 1)
                .frame(height: 2, alignment: .bottom)
        }
    }

    private var wort: some View {
        Text(name.fest)
            .ht(platz.schmal || gestapelt || schrift.isAccessibilitySize ? .zusatz : .liste, HTStyle.Farbe.leise)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityHidden(true)
    }

    @ViewBuilder private var rechts: some View {
        if let zusatz {
            Text(zusatz)
                .ht(.zusatz, HTStyle.Farbe.leise)
                .lineLimit(1)
                .fixedSize()
        }
    }
}

/// Zeigt oder verdeckt Kennwort und Schlüssel: 44 × 44 pt zu treffen, ohne die Zeile zu strecken.
private struct AugeKnopf: View {
    let offen: Bool
    let name: String
    let tun: () -> Void
    @Environment(\.htPlatz) private var platz
    @Environment(\.dynamicTypeSize) private var schrift
    @ScaledMetric(relativeTo: .body) private var faktor: CGFloat = 1

    var body: some View {
        let kappe = HTRolle.zeile.schrift(platz, gross: schrift.isAccessibilitySize, faktor: faktor).halbeKappe
        Button(action: tun) {
            HTZeichen(art: offen ? .augeZu : .auge)
                .stroke(HTStyle.Farbe.leise, style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round))
                .frame(width: 24, height: 24)
                .frame(width: HTStyle.Mass.minZiel, height: HTStyle.Mass.minZiel, alignment: .trailing)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, -12)
        .alignmentGuide(.firstTextBaseline) { d in d[VerticalAlignment.center] + kappe }
        .accessibilityLabel(Text(T(offen ? "setup.hide" : "setup.reveal", name)))
    }
}

/// Zwei Spalten einer Eingabe-Zeile: 38 oder 42 % für das Wort, der Rest für den Wert, beide auf derselben Grundlinie.
private struct ZeilenRaster: Layout {
    let anteil: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let breite = proposal.width ?? 335
        return CGSize(width: breite, height: teile(breite, subviews).hoehe)
    }

    func placeSubviews(in rahmen: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        let t = teile(rahmen.width, subviews)
        subviews[0].place(at: CGPoint(x: rahmen.minX, y: rahmen.minY + t.links), anchor: .topLeading, proposal: ProposedViewSize(width: t.breite, height: nil))
        subviews[1].place(at: CGPoint(x: rahmen.minX + t.breite + 12, y: rahmen.minY + t.rechts), anchor: .topLeading,
                          proposal: ProposedViewSize(width: rahmen.width - t.breite - 12, height: nil))
    }

    private func teile(_ breite: CGFloat, _ s: Subviews) -> (breite: CGFloat, links: CGFloat, rechts: CGFloat, hoehe: CGFloat) {
        guard s.count == 2 else { return (0, 0, 0, 0) }
        let links = (breite * anteil).rounded()
        let a = s[0].dimensions(in: ProposedViewSize(width: links, height: nil)), b = s[1].dimensions(in: ProposedViewSize(width: breite - links - 12, height: nil))
        // Bei zwei Zeilen links bleibt die erste auf der Linie des Werts.
        let linie = max(a[.firstTextBaseline], b[.firstTextBaseline])
        let versatzA = linie - a[.firstTextBaseline], versatzB = linie - b[.firstTextBaseline]
        return (links, versatzA, versatzB, max(versatzA + a.height, versatzB + b.height))
    }
}

/// Ein gelesener Wert: Der Wert bricht nie mitten in der Zahl, stattdessen bricht das Wort links um.
private struct WertZeile: View {
    let name: String
    let wert: String
    @Environment(\.htPlatz) private var platz
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        VStack(spacing: 0) {
            if schrift.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 0) {
                    Text(name.fest).ht(.zusatz, HTStyle.Farbe.leise)
                    Text(wert).ht(.zeile, HTStyle.Farbe.text)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 8)
            } else {
                HStack(alignment: .firstTextBaseline, spacing: platz.schmal ? 6 : 12) {
                    Text(name.fest)
                        .ht(platz.schmal ? .kopf : .liste, HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(wert)
                        .ht(platz.schmal ? .textknopf : .zeile, HTStyle.Farbe.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .layoutPriority(1)
                }
                .padding(.vertical, platz.klein ? 6 : 8)
                .frame(minHeight: platz.schmal ? 43 : (platz.klein ? 49 : 55))
            }
            Haarlinie()
        }
        .accessibilityElement(children: .combine)
    }
}
