import SwiftUI

/// Assistent „Zuhause einrichten“ nach Abstimmung Runde 2: Astra 4-a mit dem Menüfinder aus 4-b.
/// Seite 1: Titel groß und leicht, drei ruhige nummerierte Schritte (1 fritz.box öffnen, 2 Menüfinder als Baum im Feld,
/// 3 Zugangsdaten notieren), Hauptknopf „Daten eintragen“, darunter der Wechsel zu IKEv2.
/// Danach die Eingaben (Adresse, Zugang, Name) an der feinen Schritt-Linie; der letzte Halt kündigt die iOS-Abfrage an.
/// FRITZ!Box per IPSec, eigener Server per IKEv2, WireGuard per QR-Code/Datei (eigenes Blatt, `WireGuardImportAnsicht`).
struct EinrichtenAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    @Environment(\.dismiss) private var schliessen

    private enum Schritt: Int, CaseIterable {
        case anleitung, adresse, zugang, name

        var lampenKey: String {
            switch self {
            case .anleitung: return "setup.lamp.guide"
            case .adresse: return "setup.lamp.address"
            case .zugang: return "setup.lamp.access"
            case .name: return "setup.lamp.name"
            }
        }
    }

    /// Eine Zählung für alles: Vorbereiten, Adresse, Zugang, Name. Beim Ändern gibt es nichts vorzubereiten.
    private var datenSchritte: [Schritt] { bearbeiten == nil ? Schritt.allCases : [.adresse, .zugang, .name] }

    @State private var schritt: Schritt = .anleitung
    @State private var eingabe = EinrichtungsEingabe()
    @State private var fehlerAnzeigen = false
    @State private var speichert = false
    @State private var speicherFehler: String?
    @State private var zeigeWireGuard = false
    @State private var loeschenFragen = false
    /// Angaben, die fast immer leer bleiben dürfen (Gruppenname, Remote-ID), erst auf Wunsch.
    @State private var mehrAngaben = false
    /// Kleines iPhone: Der Menüpfad steht in einer Zeile, damit alle drei Schritte der Anleitung über dem Knopf zu sehen sind.
    @State private var klein = false
    /// Gesetzt = vorhandenes Zuhause ändern statt neu anlegen.
    var bearbeiten: HomeTunnel?
    /// Aufklärung (VPNDatenHinweisSeite) einmal vor der ersten Einrichtung.
    @AppStorage(VPNDatenHinweisSpeicher.schluessel) private var hinweisGesehen = false

    private var istFritz: Bool { eingabe.art == .fritzIPSec }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let home = bearbeiten, home.art == .wireGuard {
                        wireGuardBearbeiten(home)
                    } else if schritt == .anleitung {
                        anleitungSeite
                            .padding(.top, HTStyle.Mass.eng)
                    } else {
                        datenKopf
                            .padding(.top, HTStyle.Mass.eng)
                        datenLinie
                            .padding(.top, 26)
                    }
                    if let home = bearbeiten { loeschKnopf(home).padding(.top, 28) }
                    if let speicherFehler {
                        Text(speicherFehler)
                            .font(HTStyle.Schrift.klein)
                            .foregroundStyle(HTStyle.Farbe.schlecht)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, HTStyle.Mass.abstand)
                    }
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.bottom, HTStyle.Mass.abstand * 2)
            }
            .background(HTStyle.Farbe.grund)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if bearbeiten?.art != .wireGuard {
                    knoepfe
                        .padding(.horizontal, HTStyle.Mass.randFeld)
                        .padding(.top, 6)
                        .padding(.bottom, HTStyle.Mass.eng)
                        .htKnopfBereich()
                }
            }
            .onAppear(perform: vorbelegen)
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
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(HTStyle.Farbe.grund, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { schliessen() }
                        .foregroundStyle(HTStyle.Farbe.text)
                }
            }
            .overlay {
                if !hinweisGesehen && bearbeiten == nil {
                    VPNDatenHinweisSeite { hinweisGesehen = true }
                }
            }
            .sheet(isPresented: $zeigeWireGuard) {
                ScrollView {
                    WireGuardImportAnsicht(fertig: { konfig, name in
                        Task { await wireGuardFertig(konfig, name: name) }
                    }, speichert: speichert)
                }
                .background(HTStyle.Farbe.grund)
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { klein = StartAnsicht.istKlein($0) }
    }

    // MARK: Seite 1: drei ruhige Schritte (Astra 4-a) mit Menüfinder (4-b)

    private var anleitungSeite: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T(istFritz ? "setup.title.fritz" : "setup.title.ikev2"))
                .font(HTStyle.Schrift.ortGross)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T(istFritz ? (klein ? "setup.lead.fritz.short" : "setup.lead.fritz") : "setup.lead.ikev2"))
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, HTStyle.Mass.eng)
            Haarlinie()
                .padding(.top, klein ? 6 : 10)
            if istFritz {
                NummerSchritt(nummer: 1, titel: T("setup.s1.title"), text: T("setup.s1.text"), klein: klein) { EmptyView() }
                Haarlinie()
                NummerSchritt(nummer: 2, titel: T("setup.s2.title"), text: T("setup.s2.text"), klein: klein) {
                    if klein { menuePfad } else { menueFinder.padding(.top, 6) }
                }
                Haarlinie()
                NummerSchritt(nummer: 3, titel: T("setup.s3.title"), text: T("setup.s3.text"), klein: klein) { EmptyView() }
            } else {
                NummerSchritt(nummer: 1, titel: T("setup.ikev2.s1"), text: T("setup.guide.ikev2.1"), klein: klein) { EmptyView() }
                Haarlinie()
                NummerSchritt(nummer: 2, titel: T("setup.ikev2.s2"), text: T("setup.guide.ikev2.2"), klein: klein) { EmptyView() }
                Haarlinie()
                NummerSchritt(nummer: 3, titel: T("setup.ikev2.s3"), text: T("setup.guide.ikev2.3"), klein: klein) { EmptyView() }
            }
            Haarlinie()
            if WireGuardFreigabe.sichtbar {
                // Eine Zeile, damit sie beim Öffnen ganz über dem Knopf steht; für wen sie gedacht ist, steht im Blatt dahinter.
                Button(T("setup.wg.open")) { zeigeWireGuard = true }
                    .font(HTStyle.Schrift.zeileMittel)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .frame(minHeight: HTStyle.Mass.minZiel, alignment: .leading)
                    .accessibilityHint(Text(T("setup.wg.hint")))
            }
        }
    }

    /// Dasselbe in einer Zeile: „System › FRITZ!Box-Benutzer › VPN“, der letzte Schritt halbfett.
    private var menuePfad: some View {
        let weg = Text(verbatim: T("setup.path.1") + " › " + T("setup.path.2").nurAmLeerzeichen + " › ").font(HTStyle.Schrift.zeile)
        return VStack(alignment: .leading, spacing: 2) {
            (weg + Text(T("setup.path.3")).font(HTStyle.Schrift.zeileStark))
                .fixedSize(horizontal: false, vertical: true)
            Text(T("setup.finder.last.short"))
                .font(HTStyle.Schrift.zeile)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(HTStyle.Farbe.text)
        .accessibilityElement(children: .combine)
    }

    /// Menü der FRITZ!Box als kleiner Baum im hellen Feld (Astra 4-b): System › FRITZ!Box-Benutzer › VPN.
    private var menueFinder: some View {
        VStack(alignment: .leading, spacing: 5) {
            ebene(0, T("setup.path.1"), stark: false)
            ebene(1, T("setup.path.2"), stark: false)
            ebene(2, T("setup.path.3"), stark: true)
            Haarlinie()
                .padding(.top, 2)
            Text(T("setup.finder.last"))
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(HTStyle.Mass.eng)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(HTStyle.Farbe.flaeche)
        .clipShape(RoundedRectangle(cornerRadius: HTStyle.Mass.radius, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    /// Eine Menü-Ebene, eingerückt mit feinen senkrechten Linien.
    private func ebene(_ tiefe: Int, _ text: String, stark: Bool) -> some View {
        HStack(spacing: 0) {
            ForEach(0..<tiefe, id: \.self) { _ in
                Rectangle()
                    .fill(HTStyle.Farbe.linie)
                    .frame(width: HTStyle.Mass.linie)
                    .padding(.leading, 4)
                    .padding(.trailing, 13)
            }
            Text(text)
                .font(stark ? HTStyle.Schrift.zeileStark : (tiefe == 0 ? HTStyle.Schrift.zeilenTitel : HTStyle.Schrift.zeile))
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Eingaben an der feinen Linie

    private var datenKopf: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T(bearbeiten == nil ? "setup.title" : "homes.edit.title"))
                .font(HTStyle.Schrift.ortGross)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T(istFritz ? "kind.fritz" : "kind.ikev2"))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var datenLinie: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Erledigtes ist eine Zeile, damit der jetzige Schritt Platz hat.
            let fertig = datenSchritte.filter { $0.rawValue < schritt.rawValue }.count
            if fertig > 0 {
                SchrittHalt(stand: .erledigt, nummer: fertig) {
                    Text(T("setup.done.count", fertig, datenSchritte.count))
                        .font(HTStyle.Schrift.zeile)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            ForEach(Array(datenSchritte.enumerated()).dropFirst(fertig), id: \.offset) { nr, s in
                SchrittHalt(stand: stand(s), nummer: nr + 1, letzter: s == .name) {
                    haltInhalt(s)
                }
            }
        }
    }

    private func stand(_ s: Schritt) -> SchrittStand {
        if s.rawValue < schritt.rawValue { return .erledigt }
        return s == schritt ? .jetzt : .offen
    }

    /// Aktueller Schritt aufgeklappt, offene nur mit Namen (erledigte stehen zusammen darüber).
    @ViewBuilder
    private func haltInhalt(_ s: Schritt) -> some View {
        if s == schritt {
            inhalt
        } else {
            Text(T(s.lampenKey))
                .font(HTStyle.Schrift.zeilenTitel)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var inhalt: some View {
        switch schritt {
        case .anleitung: EmptyView()
        case .adresse: adresse
        case .zugang: zugang
        case .name: nameSchritt
        }
    }

    // MARK: Daten 1: Adresse

    private var adresse: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
            Text(T("setup.address.title")).font(HTStyle.Schrift.frage).fixedSize(horizontal: false, vertical: true)
            Text(T(eingabe.art == .fritzIPSec ? "setup.address.help.fritz" : "setup.address.help.ikev2"))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
            feld(T("setup.address.field"), text: $eingabe.serverAdresse, beispiel: "abc123xyz.myfritz.net")
                .keyboardType(.URL)
            fehlerText(fuer: [.adresseFehlt, .adresseUngueltig])
        }
    }

    // MARK: Daten 2: Zugang

    private var zugang: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
            Text(T("setup.access.title")).font(HTStyle.Schrift.frage).fixedSize(horizontal: false, vertical: true)
            feld(T("setup.access.account"), text: $eingabe.konto, beispiel: "anna")
            fehlerText(fuer: [.kontoFehlt])
            geheimFeld(T("setup.access.password"), text: $eingabe.kennwort)
            fehlerText(fuer: [.kennwortFehlt])
            if eingabe.art == .fritzIPSec {
                geheimFeld(T("setup.access.secret"), text: $eingabe.geheimnis)
                fehlerText(fuer: [.geheimnisFehlt])
            }
            Text(T("setup.access.privacy"))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
            DisclosureGroup(isExpanded: $mehrAngaben) {
                VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
                    if eingabe.art == .fritzIPSec {
                        feld(T("setup.access.group"), text: $eingabe.gruppe, beispiel: eingabe.konto.isEmpty ? "anna" : eingabe.konto)
                        Text(T("setup.access.group.help"))
                            .font(HTStyle.Schrift.klein).foregroundStyle(HTStyle.Farbe.leise)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        feld(T("setup.access.remoteid"), text: $eingabe.gruppe, beispiel: T("setup.access.remoteid.example"))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, HTStyle.Mass.eng)
            } label: {
                Text(T("setup.more"))
                    .font(HTStyle.Schrift.zeileMittel)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .frame(minHeight: HTStyle.Mass.minZiel)
            }
            .tint(HTStyle.Farbe.leise)
        }
    }

    /// Weicht der Gruppenname vom Benutzernamen ab, steht er beim Ändern gleich offen da: Sonst bliebe ein falscher Wert unsichtbar.
    static func zeigtMehr(_ e: EinrichtungsEingabe) -> Bool { !e.gruppe.isEmpty && e.gruppe != e.konto }

    // MARK: Daten 3: Name

    private var nameSchritt: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
            Text(T("setup.name.title")).font(HTStyle.Schrift.frage).fixedSize(horizontal: false, vertical: true)
            nameFeld
            fehlerText(fuer: [.nameFehlt])
            // Eine Zeile statt eines nachgebauten Dialogs: Antippen lässt sich hier nur der Knopf unten.
            if bearbeiten == nil {
                Text((try? AttributedString(markdown: T("setup.ios.next"))) ?? AttributedString(T("setup.ios.next")))
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, HTStyle.Mass.eng)
            }
        }
    }

    /// Schon ausgefüllt, mit einem Kreuz zum Leeren.
    private var nameFeld: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("setup.name.field")).font(HTStyle.Schrift.kleinStark).foregroundStyle(HTStyle.Farbe.text)
            HStack(spacing: 0) {
                TextField(T("demo.home1"), text: $eingabe.name)
                    .autocorrectionDisabled()
                    .font(HTStyle.Schrift.satz)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .padding(.leading, 12)
                    .frame(minHeight: HTStyle.Mass.minZiel)
                    .accessibilityLabel(T("setup.name.field"))
                if !eingabe.name.isEmpty {
                    Button { eingabe.name = "" } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(HTStyle.Farbe.leise)
                            .frame(width: HTStyle.Mass.minZiel, height: HTStyle.Mass.minZiel)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(T("setup.name.clear")))
                }
            }
            .background(HTStyle.Farbe.flaeche)
            .clipShape(RoundedRectangle(cornerRadius: HTStyle.Mass.radius))
            .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius).stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.rahmen))
        }
    }

    /// Vorschlag für den Namen: Meist gibt es nur ein Zuhause, dann reicht „FRITZ!Box“ oder „Zuhause“.
    static func namensVorschlag(_ art: TunnelArt) -> String {
        art == .fritzIPSec ? "FRITZ!Box" : T("route.home")
    }

    // MARK: Bausteine

    private func feld(_ titel: String, text: Binding<String>, beispiel: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(titel).font(HTStyle.Schrift.kleinStark).foregroundStyle(HTStyle.Farbe.text)
            TextField(beispiel, text: text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .font(HTStyle.Schrift.zeile)
                .padding(.horizontal, HTStyle.Mass.eng)
                .frame(minHeight: HTStyle.Mass.minZiel)
                .background(HTStyle.Farbe.flaeche)
                .clipShape(RoundedRectangle(cornerRadius: HTStyle.Mass.radius))
                .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius).stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.rahmen))
                .accessibilityLabel(titel)
        }
    }

    private func geheimFeld(_ titel: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(titel).font(HTStyle.Schrift.kleinStark).foregroundStyle(HTStyle.Farbe.text)
            SecureField("", text: text)
                .font(HTStyle.Schrift.zeile)
                .padding(.horizontal, HTStyle.Mass.eng)
                .frame(minHeight: HTStyle.Mass.minZiel)
                .background(HTStyle.Farbe.flaeche)
                .clipShape(RoundedRectangle(cornerRadius: HTStyle.Mass.radius))
                .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius).stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.rahmen))
                .accessibilityLabel(titel)
        }
    }

    @ViewBuilder
    private func fehlerText(fuer arten: [EingabeFehler]) -> some View {
        if fehlerAnzeigen, let f = eingabe.fehler().first(where: { arten.contains($0) }) {
            Text(T(f.rawValue))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.schlecht)
        }
    }

    /// Fehler, die den aktuellen Schritt betreffen.
    private var fehlerImSchritt: [EingabeFehler] {
        let alle = eingabe.fehler()
        switch schritt {
        case .anleitung: return []
        case .adresse: return alle.filter { $0 == .adresseFehlt || $0 == .adresseUngueltig }
        case .zugang: return alle.filter { $0 == .kontoFehlt || $0 == .kennwortFehlt || $0 == .geheimnisFehlt }
        case .name: return alle
        }
    }

    @ViewBuilder
    private var knoepfe: some View {
        if schritt == .anleitung {
            VStack(spacing: 4) {
                Button(T("setup.enter")) { weiter() }
                    .buttonStyle(HTHauptKnopf())
                Button(T(istFritz ? "setup.switch.ikev2" : "setup.switch.fritz")) {
                    eingabe.art = istFritz ? .ikev2 : .fritzIPSec
                }
                .font(HTStyle.Schrift.zeileMittel)
                .foregroundStyle(HTStyle.Farbe.text)
                .frame(minHeight: HTStyle.Mass.minZiel)
            }
        } else {
            VStack(spacing: 2) {
                Button(schritt == .name ? T(bearbeiten == nil ? "setup.finish" : "homes.edit.save") : T("common.next")) { weiter() }
                    .buttonStyle(HTHauptKnopf(aktiv: !speichert))
                    .disabled(speichert)
                if bearbeiten == nil || schritt != .adresse {
                    Button(T("common.back")) {
                        fehlerAnzeigen = false
                        if let s = Schritt(rawValue: schritt.rawValue - 1) { schritt = s }
                    }
                    .font(HTStyle.Schrift.zeileMittel)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .frame(minHeight: HTStyle.Mass.minZiel)
                }
            }
        }
    }

    private func weiter() {
        guard fehlerImSchritt.isEmpty else {
            fehlerAnzeigen = true
            return
        }
        fehlerAnzeigen = false
        if let s = Schritt(rawValue: schritt.rawValue + 1) {
            if s == .name, bearbeiten == nil, eingabe.name.isEmpty { eingabe.name = Self.namensVorschlag(eingabe.art) }
            schritt = s
        } else {
            Task { await fertig() }
        }
    }

    // MARK: Bearbeiten

    private func vorbelegen() {
        // Nur für Belegbilder: `-seedDemo YES -demoSchritt 1…3` zeigt die Dateneingabe.
        let d = UserDefaults.standard
        if d.bool(forKey: "seedDemo"), bearbeiten == nil, let s = Schritt(rawValue: d.integer(forKey: "demoSchritt")), s != .anleitung {
            eingabe = EinrichtungsEingabe(name: s == .name ? T("demo.home1") : "", art: .fritzIPSec, serverAdresse: "abc123xyz.myfritz.net", konto: "anna",
                                          kennwort: "beispiel", gruppe: "anna", geheimnis: "beispiel")
            schritt = s
            return
        }
        guard let home = bearbeiten, home.art != .wireGuard, schritt == .anleitung else { return }
        eingabe = daten.eingabe(fuer: home)
        mehrAngaben = Self.zeigtMehr(eingabe)
        schritt = .adresse
    }

    private func wireGuardBearbeiten(_ home: HomeTunnel) -> some View {
        WireGuardImportAnsicht(fertig: { konfig, name in
            Task { await aenderungSichern { try daten.aendernWireGuard(home.id, name: name, konfig: konfig) } }
        }, speichert: speichert, vorhanden: daten.wireGuardKonfig(home), vorhandenerName: home.name)
        .padding(.horizontal, -HTStyle.Mass.rand)
    }

    private func loeschKnopf(_ home: HomeTunnel) -> some View {
        Button(T("homes.delete.confirm")) { loeschenFragen = true }
            .font(HTStyle.Schrift.zeileMittel)
            .foregroundStyle(HTStyle.Farbe.schlecht)
            .frame(minHeight: HTStyle.Mass.minZiel, alignment: .leading)
            .accessibilityLabel(Text(T("homes.delete.a11y", home.name)))
    }

    /// Ändern und, wenn iOS dieses Zuhause schon kennt, die VPN-Einstellungen gleich mit erneuern.
    private func aenderungSichern(_ aendern: () throws -> HomeTunnel?) async {
        speichert = true
        defer { speichert = false }
        do {
            guard let home = try aendern() else { return }
            await TunnelBedienung.aenderungSchreiben(home, autoSchutz: plus.hatPlus ? daten.autoSchutz : nil, tunnel: tunnel)
            schliessen()
        } catch {
            speicherFehler = T("setup.error.keychain")
        }
    }

    private func fertig() async {
        if let home = bearbeiten {
            await aenderungSichern { try daten.aendern(home.id, eingabe) }
            return
        }
        guard plus.freischaltung.darfZuhauseAnlegen(vorhanden: daten.zuhause.count) else { return }
        speichert = true
        defer { speichert = false }
        do {
            let home = try daten.anlegen(eingabe)
            // iOS fragt jetzt „VPN-Konfiguration hinzufügen?“. Lehnt der Nutzer ab, bleibt das Zuhause gespeichert;
            // „Nach Hause tunneln“ fragt beim nächsten Mal erneut.
            _ = await tunnel.uebernehmen(home, autoSchutz: plus.hatPlus ? daten.autoSchutz : nil)
            schliessen()
        } catch {
            speicherFehler = T("setup.error.keychain")
        }
    }

    /// WireGuard: Zuhause aus den geprüften Einstellungen anlegen, dann wie bei IPSec an iOS übergeben (Abfrage „VPN hinzufügen?“).
    private func wireGuardFertig(_ konfig: WireGuardKonfig, name: String) async {
        guard plus.freischaltung.darfZuhauseAnlegen(vorhanden: daten.zuhause.count) else {
            zeigeWireGuard = false
            return
        }
        speichert = true
        defer { speichert = false }
        do {
            let home = try daten.anlegenWireGuard(name: name, konfig: konfig)
            zeigeWireGuard = false
            _ = await tunnel.uebernehmen(home, autoSchutz: plus.hatPlus ? daten.autoSchutz : nil)
            schliessen()
        } catch {
            zeigeWireGuard = false
            speicherFehler = T("setup.error.keychain")
        }
    }
}

/// Ein ruhiger nummerierter Schritt (Astra 4-a): große leichte Ziffer links, Titel und Satz rechts, optional ein Zusatz darunter.
private struct NummerSchritt<Zusatz: View>: View {
    let nummer: Int
    let titel: String
    let text: String
    let klein: Bool
    @ViewBuilder var zusatz: Zusatz

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            Text(verbatim: "\(nummer)")
                .font(HTStyle.Schrift.schrittNummer)
                .foregroundStyle(HTStyle.Farbe.text)
                .frame(minWidth: 22, alignment: .leading)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(titel)
                    .font(HTStyle.Schrift.zeilenTitel)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(text)
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                zusatz
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, klein ? 6 : 9)
    }
}
