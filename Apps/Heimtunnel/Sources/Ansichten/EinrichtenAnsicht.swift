import SwiftUI

/// Assistent: Zuhause einrichten in Schritten. FRITZ!Box-IPSec mit Textanleitung, IKEv2 für eigene Server.
/// WireGuard (QR-Code) ist ehrlich als „kommt bald“ gekennzeichnet (SOLL Phase 2).
struct EinrichtenAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    @Environment(\.dismiss) private var schliessen

    private enum Schritt: Int, CaseIterable {
        case art, anleitung, adresse, zugang, name
    }

    @State private var schritt: Schritt = .art
    @State private var eingabe = EinrichtungsEingabe()
    @State private var fehlerAnzeigen = false
    @State private var speichert = false
    @State private var speicherFehler: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: HTStyle.Mass.abstand) {
                    Text(T("setup.step", String(schritt.rawValue + 1), String(Schritt.allCases.count)))
                        .font(HTStyle.Schrift.abschnitt)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .padding(.top, HTStyle.Mass.eng)
                    fortschritt
                    inhalt
                    if let speicherFehler {
                        Text(speicherFehler)
                            .font(HTStyle.Schrift.klein)
                            .foregroundStyle(HTStyle.Farbe.schlecht)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    knoepfe
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.bottom, HTStyle.Mass.abstand * 2)
            }
            .background(HTStyle.Farbe.grund)
            .navigationTitle(T("setup.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { schliessen() }
                }
            }
        }
    }

    /// Fünf Abschnitte einer Linie (kein Ring), erledigte durchgezogen.
    private var fortschritt: some View {
        HStack(spacing: 4) {
            ForEach(Schritt.allCases, id: \.rawValue) { s in
                Rectangle()
                    .fill(s.rawValue <= schritt.rawValue ? HTStyle.Farbe.akzent : HTStyle.Farbe.linie)
                    .frame(height: HTStyle.Mass.strecke)
            }
        }
        .accessibilityHidden(true)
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
            Text(T("setup.kind.title")).font(HTStyle.Schrift.titel)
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
            HStack(alignment: .top, spacing: HTStyle.Mass.eng + 4) {
                Rectangle()
                    .fill(gewaehlt ? HTStyle.Farbe.akzent : HTStyle.Farbe.linie)
                    .frame(width: HTStyle.Mass.ampelBalken)
                VStack(alignment: .leading, spacing: 2) {
                    Text(titel).font(HTStyle.Schrift.zeileStark).foregroundStyle(HTStyle.Farbe.text)
                    Text(text).font(HTStyle.Schrift.klein).foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, HTStyle.Mass.eng)
            .fixedSize(horizontal: false, vertical: true)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(gewaehlt ? .isSelected : [])
    }

    // MARK: Schritt 2: Anleitung

    private var anleitung: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
            Text(T(eingabe.art == .fritzIPSec ? "setup.guide.fritz.title" : "setup.guide.ikev2.title"))
                .font(HTStyle.Schrift.titel)
            let schritte = eingabe.art == .fritzIPSec
                ? ["setup.guide.fritz.1", "setup.guide.fritz.2", "setup.guide.fritz.3", "setup.guide.fritz.4", "setup.guide.fritz.5"]
                : ["setup.guide.ikev2.1", "setup.guide.ikev2.2", "setup.guide.ikev2.3"]
            ForEach(Array(schritte.enumerated()), id: \.offset) { nr, key in
                HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
                    Text(verbatim: "\(nr + 1).")
                        .font(HTStyle.Schrift.zahl)
                        .foregroundStyle(HTStyle.Farbe.akzent)
                        .frame(minWidth: 28, alignment: .leading)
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
            Text(T("setup.address.title")).font(HTStyle.Schrift.titel)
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
            Text(T("setup.access.title")).font(HTStyle.Schrift.titel)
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
            Text(T("setup.name.title")).font(HTStyle.Schrift.titel)
            feld(T("setup.name.field"), text: $eingabe.name, beispiel: T("demo.home1"))
            fehlerText(fuer: [.nameFehlt])
            Text(T("setup.name.ios"))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Bausteine

    private func feld(_ titel: String, text: Binding<String>, beispiel: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(titel).font(HTStyle.Schrift.klein.weight(.semibold)).foregroundStyle(HTStyle.Farbe.text)
            TextField(beispiel, text: text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .font(HTStyle.Schrift.zeile)
                .padding(.horizontal, HTStyle.Mass.eng)
                .frame(minHeight: HTStyle.Mass.minZiel)
                .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius).stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.linie))
                .accessibilityLabel(titel)
        }
    }

    private func geheimFeld(_ titel: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(titel).font(HTStyle.Schrift.klein.weight(.semibold)).foregroundStyle(HTStyle.Farbe.text)
            SecureField("", text: text)
                .font(HTStyle.Schrift.zeile)
                .padding(.horizontal, HTStyle.Mass.eng)
                .frame(minHeight: HTStyle.Mass.minZiel)
                .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius).stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.linie))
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
        VStack(spacing: HTStyle.Mass.eng) {
            Button(schritt == .name ? T("setup.finish") : T("common.next")) { weiter() }
                .buttonStyle(HTHauptKnopf(aktiv: !speichert))
                .disabled(speichert)
            if schritt != .art {
                Button(T("common.back")) {
                    fehlerAnzeigen = false
                    if let s = Schritt(rawValue: schritt.rawValue - 1) { schritt = s }
                }
                .buttonStyle(HTNebenKnopf())
            }
        }
        .padding(.top, HTStyle.Mass.abstand)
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
