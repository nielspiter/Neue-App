import SwiftUI

/// Assistent: Zuhause einrichten, Entwurf „Alle Schritte auf einer feinen Linie“ (Fassung 2): Titel groß und leicht,
/// alle Schritte an einer senkrechten Haarlinie (erledigt grün, aktueller aufgeklappt, offene leise), der letzte Halt zeigt die
/// iOS-Abfrage „VPN-Konfiguration hinzufügen“ vorab, gekennzeichnet als „So sieht es gleich aus“.
/// FRITZ!Box-IPSec mit Menüweg, IKEv2 für eigene Server. WireGuard (QR-Code) ist ehrlich als „kommt bald“ gekennzeichnet.
struct EinrichtenAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    @Environment(\.dismiss) private var schliessen

    private enum Schritt: Int, CaseIterable {
        case art, anleitung, adresse, zugang, name

        var lampenKey: String {
            switch self {
            case .art: return "setup.lamp.kind"
            case .anleitung: return "setup.lamp.guide"
            case .adresse: return "setup.lamp.address"
            case .zugang: return "setup.lamp.access"
            case .name: return "setup.lamp.name"
            }
        }
    }

    @State private var schritt: Schritt = .art
    @State private var eingabe = EinrichtungsEingabe()
    @State private var fehlerAnzeigen = false
    @State private var speichert = false
    @State private var speicherFehler: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    kopf
                        .padding(.top, HTStyle.Mass.eng)
                    schritte
                        .padding(.top, 26)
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
                knoepfe
                    .padding(.horizontal, HTStyle.Mass.randFeld)
                    .padding(.top, 6)
                    .padding(.bottom, HTStyle.Mass.eng)
                    .background(HTStyle.Farbe.grund)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(HTStyle.Farbe.grund, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { schliessen() }
                        .foregroundStyle(HTStyle.Farbe.text)
                }
                ToolbarItem(placement: .primaryAction) {
                    Text(T("setup.step", String(schritt.rawValue + 1), String(Schritt.allCases.count)))
                        .font(HTStyle.Schrift.abschnitt)
                        .foregroundStyle(HTStyle.Farbe.leise)
                }
            }
        }
    }

    // MARK: Kopf

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("setup.title"))
                .font(HTStyle.Schrift.ortGross)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T("setup.lead"))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Schritte auf der feinen Linie

    private var schritte: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Schritt.allCases, id: \.rawValue) { s in
                SchrittHalt(stand: stand(s), letzter: s == .name) {
                    haltInhalt(s)
                }
            }
        }
    }

    private func stand(_ s: Schritt) -> SchrittStand {
        if s.rawValue < schritt.rawValue { return .erledigt }
        return s == schritt ? .jetzt : .offen
    }

    /// Aktueller Schritt aufgeklappt, erledigte leise mit „erledigt“, offene nur mit Namen.
    @ViewBuilder
    private func haltInhalt(_ s: Schritt) -> some View {
        if s == schritt {
            inhalt
        } else if s.rawValue < schritt.rawValue {
            Text(verbatim: T(s.lampenKey) + " · " + T("setup.done"))
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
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
        case .art: artWahl
        case .anleitung: anleitung
        case .adresse: adresse
        case .zugang: zugang
        case .name: nameSchritt
        }
    }

    // MARK: Schritt 1: Art

    private var artWahl: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
            Text(T("setup.kind.title")).font(HTStyle.Schrift.frage).fixedSize(horizontal: false, vertical: true)
            artZeile(.fritzIPSec, titel: T("kind.fritz"), text: T("setup.kind.fritz"))
            artZeile(.ikev2, titel: T("kind.ikev2"), text: T("setup.kind.ikev2"))
            VStack(alignment: .leading, spacing: 2) {
                Text(T("kind.wireguard")).font(HTStyle.Schrift.zeileStark).foregroundStyle(HTStyle.Farbe.leise)
                Text(T("setup.kind.wireguard")).font(HTStyle.Schrift.klein).foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, HTStyle.Mass.eng)
            .accessibilityElement(children: .combine)
        }
    }

    private func artZeile(_ art: TunnelArt, titel: String, text: String) -> some View {
        let gewaehlt = eingabe.art == art
        return Button {
            eingabe.art = art
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng + 2) {
                Leuchte(farbe: gewaehlt ? .gruen : .aus)
                    .alignmentGuide(.firstTextBaseline) { d in d[.bottom] - 1 }
                VStack(alignment: .leading, spacing: 2) {
                    Text(titel).font(HTStyle.Schrift.zeileStark).foregroundStyle(HTStyle.Farbe.text)
                    Text(text).font(HTStyle.Schrift.klein).foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .frame(minHeight: HTStyle.Mass.minZiel)
            .fixedSize(horizontal: false, vertical: true)
            .background(gewaehlt ? HTStyle.Farbe.flaeche : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: HTStyle.Mass.radiusTaste, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radiusTaste, style: .continuous)
                .stroke(gewaehlt ? Color.clear : HTStyle.Farbe.haar, lineWidth: HTStyle.Mass.linie))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(gewaehlt ? .isSelected : [])
    }

    // MARK: Schritt 2: Anleitung

    private var anleitung: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
            Text(T(eingabe.art == .fritzIPSec ? "setup.guide.fritz.title" : "setup.guide.ikev2.title"))
                .font(HTStyle.Schrift.frage).fixedSize(horizontal: false, vertical: true)
            let schritte = eingabe.art == .fritzIPSec
                ? ["setup.guide.fritz.1", "setup.guide.fritz.2", "setup.guide.fritz.3", "setup.guide.fritz.4", "setup.guide.fritz.5"]
                : ["setup.guide.ikev2.1", "setup.guide.ikev2.2", "setup.guide.ikev2.3"]
            if eingabe.art == .fritzIPSec {
                Text(fett(T("setup.path.intro")))
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
                menueweg(["setup.path.1", "setup.path.2", "setup.path.3"])
                    .padding(.bottom, HTStyle.Mass.eng)
            }
            ForEach(Array(schritte.enumerated()), id: \.offset) { nr, key in
                HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
                    Text(verbatim: "\(nr + 1)")
                        .font(HTStyle.Schrift.uhrzeit)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .frame(minWidth: 22, alignment: .leading)
                    Text(T(key))
                        .font(HTStyle.Schrift.zeile)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 4)
            }
            Text(T("setup.guide.note"))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Schritt 3: Adresse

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

    // MARK: Schritt 4: Zugang

    private var zugang: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
            Text(T("setup.access.title")).font(HTStyle.Schrift.frage).fixedSize(horizontal: false, vertical: true)
            feld(T("setup.access.account"), text: $eingabe.konto, beispiel: "anna")
            fehlerText(fuer: [.kontoFehlt])
            geheimFeld(T("setup.access.password"), text: $eingabe.kennwort)
            fehlerText(fuer: [.kennwortFehlt])
            if eingabe.art == .fritzIPSec {
                feld(T("setup.access.group"), text: $eingabe.gruppe, beispiel: eingabe.konto.isEmpty ? "anna" : eingabe.konto)
                Text(T("setup.access.group.help"))
                    .font(HTStyle.Schrift.klein).foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                geheimFeld(T("setup.access.secret"), text: $eingabe.geheimnis)
                fehlerText(fuer: [.geheimnisFehlt])
            } else {
                feld(T("setup.access.remoteid"), text: $eingabe.gruppe, beispiel: T("setup.access.remoteid.example"))
            }
            Text(T("setup.access.privacy"))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Schritt 5: Name

    private var nameSchritt: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
            Text(T("setup.name.title")).font(HTStyle.Schrift.frage).fixedSize(horizontal: false, vertical: true)
            feld(T("setup.name.field"), text: $eingabe.name, beispiel: T("demo.home1"))
            fehlerText(fuer: [.nameFehlt])
            Text(T("setup.name.ios"))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
            iosVorschau
                .padding(.top, HTStyle.Mass.eng)
        }
    }

    /// Nachgebaute iOS-Abfrage, deutlich als Vorschau gekennzeichnet (Zweitprüfer). Nicht antippbar.
    private var iosVorschau: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
            Text(T("setup.ios.preview"))
                .font(HTStyle.Schrift.abschnitt)
                .foregroundStyle(HTStyle.Farbe.leise)
            VStack(spacing: 0) {
                VStack(spacing: 4) {
                    Text(T("setup.ios.title"))
                        .font(HTStyle.Schrift.zeileStark)
                        .foregroundStyle(HTStyle.Farbe.text)
                    Text(T("setup.ios.body"))
                        .font(HTStyle.Schrift.mini)
                        .foregroundStyle(HTStyle.Farbe.leise)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, HTStyle.Mass.abstand)
                .padding(.vertical, 14)
                Haarlinie()
                HStack(spacing: 0) {
                    Text(T("setup.ios.deny"))
                        .font(HTStyle.Schrift.klein)
                        .frame(maxWidth: .infinity)
                    Rectangle().fill(HTStyle.Farbe.haar).frame(width: HTStyle.Mass.linie)
                    Text(T("setup.ios.allow"))
                        .font(HTStyle.Schrift.kleinStark)
                        .frame(maxWidth: .infinity)
                }
                .foregroundStyle(HTStyle.Farbe.akzent)
                .frame(minHeight: HTStyle.Mass.minZiel)
            }
            .frame(maxWidth: HTStyle.Mass.iosAbfrage)
            .background(HTStyle.Farbe.grund)
            .clipShape(RoundedRectangle(cornerRadius: HTStyle.Mass.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius, style: .continuous)
                .stroke(HTStyle.Farbe.haar, lineWidth: HTStyle.Mass.linie))
            .shadow(color: HTStyle.Farbe.schatten, radius: 12, x: 0, y: 6)
            .frame(maxWidth: .infinity)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Bausteine

    /// Text mit **fett** markierten Stellen (Markdown); bei Fehlern unformatiert.
    private func fett(_ s: String) -> AttributedString {
        (try? AttributedString(markdown: s)) ?? AttributedString(s)
    }

    /// Menüweg als Akzent-Wörter mit „›“ dazwischen, bricht bei Platzmangel um.
    private func menueweg(_ keys: [String]) -> some View {
        UmbruchLayout(abstand: 6) {
            ForEach(Array(keys.enumerated()), id: \.offset) { nr, key in
                HStack(spacing: 6) {
                    if nr > 0 {
                        Text(verbatim: "›")
                            .font(HTStyle.Schrift.zeile)
                            .foregroundStyle(HTStyle.Farbe.leise)
                    }
                    Text(T(key))
                        .font(HTStyle.Schrift.zeileMittel)
                        .foregroundStyle(HTStyle.Farbe.akzent)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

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
        case .art, .anleitung: return []
        case .adresse: return alle.filter { $0 == .adresseFehlt || $0 == .adresseUngueltig }
        case .zugang: return alle.filter { $0 == .kontoFehlt || $0 == .kennwortFehlt || $0 == .geheimnisFehlt }
        case .name: return alle
        }
    }

    private var knoepfe: some View {
        VStack(spacing: 2) {
            Button(schritt == .name ? T("setup.finish") : T("common.next")) { weiter() }
                .buttonStyle(HTHauptKnopf(aktiv: !speichert))
                .disabled(speichert)
            if schritt != .art {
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

    private func weiter() {
        guard fehlerImSchritt.isEmpty else {
            fehlerAnzeigen = true
            return
        }
        fehlerAnzeigen = false
        if let s = Schritt(rawValue: schritt.rawValue + 1) {
            schritt = s
        } else {
            Task { await fertig() }
        }
    }

    private func fertig() async {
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
}
