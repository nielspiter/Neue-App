import SwiftUI

/// Ich (Einstellungen): der Auto-Schutz ganz oben mit einem Satz, was er tut, und in Tinte, was ist, wenn das Zuhause nicht antwortet. Darunter
/// ruhige Zeilen; wann er nicht greift, steht in einem eigenen Blatt. Unten „Auf diesem iPhone“ und Homevia Plus.
struct ProfilAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var plus: PlusStore
    @EnvironmentObject private var tunnel: TunnelController
    @AppStorage(AppLanguageChoice.storageKey) private var sprache = AppLanguageChoice.system.rawValue
    let zeigeBezahlseite: () -> Void
    let zeigeZuhause: () -> Void
    @State private var zeigeGrenzen = UserDefaults.standard.bool(forKey: "demoGrenzen")
    @Environment(\.htPlatz) private var platz
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HTTitel(T("profile.title"))
                    autoSchutz
                        .padding(.top, 12)
                    regelZeilen
                    aufDiesemIPhone
                        .padding(.top, schrift.isAccessibilitySize ? 44 : 20)
                    Text(T("profile.version", ProfilAnsicht.appVersion))
                        .ht(.stunde, HTStyle.Farbe.leise)
                        .padding(.top, 10)
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.top, platz.klein ? 6 : 9)
                .padding(.bottom, HTStyle.Mass.abstand * 2)
            }
            .htStatusleiste()
            .background(HTStyle.Farbe.grund)
            .toolbar(.hidden, for: .navigationBar)
        }
        .tint(HTStyle.Farbe.text)
        .sheet(isPresented: $zeigeGrenzen) { GrenzenBlatt().htBlatt() }
    }

    static var appVersion: String {
        (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "1.0"
    }

    // MARK: Auto-Schutz oben

    /// Hält die Notbremse das Internet an, wenn das Zuhause nicht antwortet? Nicht bei „nur Heimnetz“ und nicht, solange sie ruht.
    private var bremseWirkt: Bool {
        daten.autoSchutz.notbremse && daten.aktivesZuhause?.nurHeimnetz != true && tunnel.anmeldung?.notbremse != true
    }

    @ViewBuilder
    private var autoSchutz: some View {
        if plus.freischaltung.erlaubt(.autoSchutz) {
            VStack(alignment: .leading, spacing: 0) {
                Toggle(isOn: $daten.autoSchutz.aktiv) {
                    Text(T("profile.auto").fest)
                        .ht(.abschnitt, HTStyle.Farbe.text)
                }
                .toggleStyle(HTSchiebeschalter())
                // Nur wenn iOS das Ausschalten nicht angenommen hat: nicht „aus“ zeigen, was noch an ist.
                if !daten.autoSchutz.aktiv, tunnel.regelnAktiv, tunnel.eingerichteteID != nil, tunnel.fehlerKey != nil {
                    WortKnopf(text: T("route.phone.autostill"), farbe: HTStyle.Farbe.schlecht) {
                        Task { await TunnelBedienung.regelnSchreiben(daten.autoSchutz, zuhause: daten.zuhause, tunnel: tunnel) }
                    }
                }
                satz(T("profile.auto.one"), HTStyle.Farbe.leise)
                if daten.autoSchutz.aktiv {
                    satz(T(bremseWirkt ? "profile.auto.warn.brake" : "profile.auto.warn"), HTStyle.Farbe.text)
                        .padding(.top, 4)
                }
                WortKnopf(text: T("profile.auto.limits"), pfeil: true) { zeigeGrenzen = true }
                    .padding(.bottom, 2)
            }
        } else {
            VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
                HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
                    Text(T("profile.auto").fest)
                        .ht(.abschnitt, HTStyle.Farbe.text)
                    Spacer(minLength: HTStyle.Mass.eng)
                    Text(T("homes.locked"))
                        .ht(.zusatz, HTStyle.Farbe.leise)
                }
                satz(T("profile.auto.locked"), HTStyle.Farbe.leise)
                Button(T("plus.show"), action: zeigeBezahlseite)
                    .buttonStyle(HTHauptKnopf())
                    .padding(.vertical, 8)
            }
        }
    }

    private func satz(_ text: String, _ farbe: Color) -> some View {
        Text(text.fest)
            .ht(.satz, farbe)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Zeilen: Notbremse, Mobilfunk, Bescheid, Vertraute WLANs, Meine Zuhause

    private var regelZeilen: some View {
        VStack(alignment: .leading, spacing: 0) {
            if plus.freischaltung.erlaubt(.autoSchutz) {
                schalter(T("profile.killswitch.row"), T("profile.killswitch.one"), $daten.autoSchutz.notbremse)
                if daten.autoSchutz.notbremse, let key = notbremseKey { zusatz(T(key)) }
                schalter(T("profile.cellular.row"), T("profile.auto.cellular"), $daten.autoSchutz.mobilfunkSchuetzen)
                    .disabled(!daten.autoSchutz.aktiv)
                    .opacity(daten.autoSchutz.aktiv ? 1 : 0.5)
            }
            if tunnel.kannBescheidGeben { bescheidZeile }
            if plus.freischaltung.erlaubt(.autoSchutz) {
                NavigationLink {
                    VertrauteWLANsAnsicht()
                } label: {
                    HTZeile(titel: T("profile.trusted"), wert: "\(daten.autoSchutz.bereinigteWLANs.count)", kurz: true)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(T("profile.trusted")))
                .accessibilityValue(Text(T("profile.trusted.count", String(daten.autoSchutz.bereinigteWLANs.count))))
            }
            Button(action: zeigeZuhause) {
                HTZeile(titel: T("homes.title"), wert: "\(daten.zuhause.count)", kurz: true)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(T("homes.title")))
            .accessibilityValue(Text(T("homes.count", String(daten.zuhause.count))))
        }
    }

    /// Nur wenn die Notbremse gerade nicht tut, was die Zeile verspricht.
    private var notbremseKey: String? {
        if tunnel.anmeldung?.notbremse == true { return "profile.killswitch.rests" }
        return daten.aktivesZuhause?.nurHeimnetz == true ? "profile.killswitch.homeonly" : nil
    }

    private func schalter(_ titel: String, _ unter: String, _ an: Binding<Bool>) -> some View {
        VStack(spacing: 0) {
            Haarlinie()
            Toggle(isOn: an) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(titel.fest).ht(.zeile, HTStyle.Farbe.text)
                    Text(unter.fest).ht(.zusatz, HTStyle.Farbe.leise)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            }
            .toggleStyle(HTSchiebeschalter())
            .padding(.vertical, 8)
        }
    }

    private func zusatz(_ text: String) -> some View {
        Text(text.fest)
            .ht(.zusatz, HTStyle.Farbe.leise)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 10)
    }

    private var tunnelNurHeimnetz: Bool { daten.zuhause.first { $0.id == tunnel.eingerichteteID }?.nurHeimnetz == true }

    /// Mitteilung, wenn der Tunnel aufgibt. Nur bei WireGuard: Das iOS-eigene VPN sagt keiner App Bescheid.
    @ViewBuilder private var bescheidZeile: some View {
        schalter(T(tunnelNurHeimnetz ? "lost.row.homeonly" : "lost.row"), T("lost.row.sub"),
                 Binding(get: { tunnel.bescheidAn }, set: { an in Task { await tunnel.bescheidSetzen(an) } }))
        if tunnel.bescheidGesperrt { zusatz(T("lost.blocked")) }
    }

    // MARK: Auf diesem iPhone

    private var spracheName: String {
        let wahl = AppLanguageChoice(rawValue: sprache) ?? .system
        if wahl == .system {
            let code = AppLanguageChoice.resolvedCode
            let eigen = AppLanguageChoice(rawValue: code)?.nativeName ?? code
            return T("profile.language.system", eigen)
        }
        return wahl.nativeName
    }

    private var aufDiesemIPhone: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("profile.onphone").fest)
                .ht(.zusatz, HTStyle.Farbe.leise)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 6)
            Menu {
                Picker(T("profile.language"), selection: $sprache) {
                    ForEach(AppLanguageChoice.allCases) { Text($0.nativeName).tag($0.rawValue) }
                }
            } label: {
                HTZeile(titel: T("profile.language"), wert: spracheName)
            }
            .accessibilityLabel(Text(T("profile.language")))
            .accessibilityValue(Text(spracheName))
            NavigationLink { SpeicherAnsicht() } label: { HTZeile(titel: T("profile.storage")) }
                .buttonStyle(.plain)
            NavigationLink { DatenschutzHilfeAnsicht() } label: { HTZeile(titel: T("profile.privacyhelp")) }
                .buttonStyle(.plain)
            Button(action: zeigeBezahlseite) {
                HTZeile(titel: T("profile.plus"), wert: T(plus.hatPlus ? "profile.plus.bought" : "profile.plus.free.short"))
            }
            .buttonStyle(.plain)
        }
    }
}

/// „Wann greift der Auto-Schutz nicht?“: die Fälle, der wichtigste zuerst.
struct GrenzenBlatt: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @Environment(\.dismiss) private var schliessen
    @Environment(\.htPlatz) private var platz

    /// Titel und Satz je Fall. Mobilfunk fehlt, wenn der Auto-Schutz dort auch greift. Bei WireGuard ohne Notbremse kommt er nach der Anmeldung
    /// von selbst zurück, sonst erst mit der App.
    static func faelle(mobilfunk: Bool, kommtVonSelbst: Bool) -> [(titel: String, satz: String)] {
        var alle = [("limit.home", "limit.home.sub"), ("limit.portal", kommtVonSelbst ? "limit.portal.sub.wg" : "limit.portal.sub"), ("profile.trusted", "limit.trusted.sub")]
        if !mobilfunk { alle.append(("profile.cellular.row", "limit.cell.sub")) }
        alle.append(("limit.pause", "limit.pause.sub"))
        return alle.map { (titel: $0.0, satz: $0.1) }
    }

    private var faelle: [(titel: String, satz: String)] {
        Self.faelle(mobilfunk: daten.autoSchutz.mobilfunkSchuetzen, kommtVonSelbst: tunnel.kannBescheidGeben && !daten.autoSchutz.notbremse)
    }

    var body: some View {
        VStack(spacing: 0) {
            BlattKopf(zurueck: nil) { Rundknopf(art: .kreuz, name: T("common.close")) { schliessen() }.padding(.trailing, -4) }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HTTitel(T("limits.title"))
                        .padding(.bottom, 14)
                    ForEach(faelle, id: \.titel) { fall in
                        HTZeile(titel: T(fall.titel), unter: T(fall.satz), pfeil: false, hoehe: platz.klein ? 60 : 70, rand: platz.klein ? 5.5 : 8)
                            .accessibilityElement(children: .combine)
                    }
                    if !daten.zuhause.isEmpty, !tunnel.kannBescheidGeben {
                        Text(T("limit.notice").fest)
                            .ht(.zusatz, HTStyle.Farbe.leise)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 14)
                    }
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.bottom, HTStyle.Mass.abstand * 2)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

/// Vertraute WLANs (aus „Ich“ geöffnet): Namen als schlichte Wörter, antippen entfernt; eigenes WLAN hinzufügen.
struct VertrauteWLANsAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @State private var neuesWLAN = ""
    @State private var eingabeOffen = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HTTitel(T("profile.trusted"))
                Text(T("profile.trusted.lead"))
                    .ht(.satz, HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
                Haarlinie()
                    .padding(.top, HTStyle.Mass.abstand)
                UmbruchLayout(abstand: 6) {
                    ForEach(daten.autoSchutz.bereinigteWLANs, id: \.self) { name in
                        Button {
                            daten.vertrautEntfernen(name)
                        } label: {
                            HStack(spacing: 6) {
                                Text(name)
                                    .ht(.satz)
                                    .lineLimit(2)
                                Text(verbatim: "×")
                                    .ht(.satz, HTStyle.Farbe.leise)
                            }
                            .foregroundStyle(HTStyle.Farbe.text)
                            .padding(.horizontal, 12)
                            .frame(minHeight: HTStyle.Mass.minZiel)
                            .background(HTStyle.Farbe.flaeche)
                            .clipShape(Capsule())
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text(T("profile.trusted.remove.a11y", name)))
                    }
                    Button {
                        eingabeOffen.toggle()
                    } label: {
                        Text(T("profile.trusted.addtag"))
                            .ht(.satz, HTStyle.Farbe.leise)
                            .padding(.horizontal, 12)
                            .frame(minHeight: HTStyle.Mass.minZiel)
                            .overlay(Capsule()
                                .stroke(HTStyle.Farbe.linie, style: StrokeStyle(lineWidth: HTStyle.Mass.rahmen, dash: [4, 3])))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.vertical, 10)
                if daten.autoSchutz.bereinigteWLANs.isEmpty {
                    Text(T("profile.trusted.empty"))
                        .ht(.zusatz, HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if eingabeOffen {
                    eingabe
                }
                if let aktuell = daten.letzterBefund?.name, !daten.autoSchutz.istVertraut(aktuell) {
                    Button(T("profile.trusted.current", aktuell)) { daten.vertrautHinzufuegen(aktuell) }
                        .ht(.wort, HTStyle.Farbe.text)
                        .multilineTextAlignment(.leading)
                        .frame(minHeight: HTStyle.Mass.minZiel, alignment: .leading)
                }
            }
            .padding(.horizontal, HTStyle.Mass.rand)
            .padding(.top, HTStyle.Mass.eng)
            .padding(.bottom, HTStyle.Mass.abstand * 2)
        }
        .background(HTStyle.Farbe.grund)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(HTStyle.Farbe.grund, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var eingabe: some View {
        HStack(spacing: HTStyle.Mass.eng) {
            TextField(T("profile.trusted.field"), text: $neuesWLAN)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .ht(.satz, HTStyle.Farbe.text)
                .padding(.horizontal, HTStyle.Mass.eng)
                .frame(minHeight: HTStyle.Mass.minZiel)
                .background(HTStyle.Farbe.flaeche)
                .clipShape(RoundedRectangle(cornerRadius: HTStyle.Mass.radius))
                .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius).stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.rahmen))
                .onSubmit(hinzufuegen)
            Button(T("profile.trusted.add"), action: hinzufuegen)
                .buttonStyle(HTZeilenKnopf())
                .disabled(neuesWLAN.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding(.bottom, HTStyle.Mass.eng)
    }

    private func hinzufuegen() {
        daten.vertrautHinzufuegen(neuesWLAN)
        neuesWLAN = ""
    }
}

/// Tagebuch & Speicher: was die App wo speichert, wie viele Tagebuch-Einträge es gibt, Tagebuch leeren.
struct SpeicherAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @State private var leerenFragen = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
                HTTitel(T("profile.storage"))
                satz(T("diary.local"))
                satz(T("profile.storage.count", String(daten.tagebuch.eintraege.count)))
                satz(T("profile.storage.notes"))
                satz(T("setup.access.privacy"))
                satz(T("profile.storage.nothing"))
                // Immer da: Die Merkzettel des WireGuard-Tunnels gibt es auch ohne Einträge und ohne Plus.
                Button(T("diary.clear")) { leerenFragen = true }
                    .ht(.wort, HTStyle.Farbe.schlecht)
                    .frame(minHeight: HTStyle.Mass.minZiel)
            }
            .padding(.horizontal, HTStyle.Mass.rand)
            .padding(.top, HTStyle.Mass.eng)
            .padding(.bottom, HTStyle.Mass.abstand * 2)
        }
        .background(HTStyle.Farbe.grund)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(HTStyle.Farbe.grund, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(T("diary.clear.title"), isPresented: $leerenFragen, titleVisibility: .visible) {
            Button(T("diary.clear.confirm"), role: .destructive) { TunnelBedienung.tagebuchLeeren(daten: daten, tunnel: tunnel) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("diary.clear.keeps"))
        }
    }

    private func satz(_ s: String) -> some View {
        Text(s)
            .ht(.satz, HTStyle.Farbe.leise)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Datenschutz & Hilfe: ein klarer Satz zum Datenschutz, kurze Hilfe, Version.
struct DatenschutzHilfeAnsicht: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
                HTTitel(T("profile.privacyhelp"))
                Text(T("profile.privacy.lead"))
                    .ht(.zustand, HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, HTStyle.Mass.eng)
                Text(T("vpninfo.title"))
                    .ht(.zeileStark, HTStyle.Farbe.text)
                    .padding(.top, HTStyle.Mass.abstand)
                    .accessibilityAddTraits(.isHeader)
                VPNDatenHinweisText()
                satz(T("profile.privacy.text"))
                Haarlinie()
                    .padding(.top, HTStyle.Mass.eng)
                Text(T("profile.help.title"))
                    .ht(.zusatz, HTStyle.Farbe.leise)
                    .accessibilityAddTraits(.isHeader)
                satz(T("profile.auto.help"))
                satz(T("profile.auto.killswitch.help"))
                satz(T("lost.row.help"))
                satz(T("profile.help.portal"))
                satz(T("setup.guide.note"))
                Text(T("profile.version", ProfilAnsicht.appVersion))
                    .ht(.zusatz, HTStyle.Farbe.leise)
                    .padding(.top, HTStyle.Mass.eng)
            }
            .padding(.horizontal, HTStyle.Mass.rand)
            .padding(.top, HTStyle.Mass.eng)
            .padding(.bottom, HTStyle.Mass.abstand * 2)
        }
        .background(HTStyle.Farbe.grund)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(HTStyle.Farbe.grund, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func satz(_ s: String) -> some View {
        Text(s)
            .ht(.satz, HTStyle.Farbe.leise)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
