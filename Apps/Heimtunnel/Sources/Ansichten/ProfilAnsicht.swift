import SwiftUI

/// Ich (Einstellungen) nach Abstimmung Runde 2: Astra 6-a. Titel groß und leicht, der Auto-Schutz-Schalter direkt oben mit zwei Sätzen
/// (wann er greift, wann nicht), darunter ruhige Zeilen: Vertraute WLANs, Mobilfunk, Meine Zuhause, Notbremse (eigener Schalter),
/// „Auf diesem iPhone“: Sprache, Tagebuch & Speicher, Datenschutz & Hilfe; unten der Stand von Homevia Plus.
struct ProfilAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var plus: PlusStore
    @EnvironmentObject private var tunnel: TunnelController
    @AppStorage(AppLanguageChoice.storageKey) private var sprache = AppLanguageChoice.system.rawValue
    let zeigeBezahlseite: () -> Void
    let zeigeZuhause: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("profile.title"))
                        .font(HTStyle.Schrift.ortGross)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, HTStyle.Mass.abstand)
                    autoSchutz
                        .padding(.top, 22)
                    regelZeilen
                        .padding(.top, 18)
                    aufDiesemIPhone
                        .padding(.top, 26)
                    plusZeile
                        .padding(.top, 28)
                    Text(T("profile.version", ProfilAnsicht.appVersion))
                        .font(HTStyle.Schrift.mini)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .padding(.top, HTStyle.Mass.eng)
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.bottom, HTStyle.Mass.abstand * 2)
            }
            .background(HTStyle.Farbe.grund)
            .toolbar(.hidden, for: .navigationBar)
        }
        .tint(HTStyle.Farbe.text)
    }

    static var appVersion: String {
        (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "1.0"
    }

    // MARK: Auto-Schutz oben

    @ViewBuilder
    private var autoSchutz: some View {
        if plus.freischaltung.erlaubt(.autoSchutz) {
            VStack(alignment: .leading, spacing: 6) {
                Toggle(isOn: $daten.autoSchutz.aktiv) {
                    Text(T("profile.auto"))
                        .font(HTStyle.Schrift.ort)
                        .foregroundStyle(HTStyle.Farbe.text)
                }
                .toggleStyle(HTSchiebeschalter())
                // Nur wenn iOS das Ausschalten nicht angenommen hat: nicht „aus“ zeigen, was noch an ist.
                if !daten.autoSchutz.aktiv, tunnel.regelnAktiv, tunnel.eingerichteteID != nil, tunnel.fehlerKey != nil {
                    Button(T("route.phone.autostill")) {
                        Task { await TunnelBedienung.regelnSchreiben(daten.autoSchutz, zuhause: daten.zuhause, tunnel: tunnel) }
                    }
                    .font(HTStyle.Schrift.zeileMittel)
                    .foregroundStyle(HTStyle.Farbe.schlecht)
                    .frame(minHeight: HTStyle.Mass.minZiel, alignment: .leading)
                }
                Text(T("profile.auto.when"))
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("profile.auto.whennot"))
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                if !daten.zuhause.isEmpty, !tunnel.kannBescheidGeben {
                    Text(T("profile.auto.nonotice"))
                        .font(HTStyle.Schrift.zeile)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
                HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
                    Text(T("profile.auto"))
                        .font(HTStyle.Schrift.ort)
                        .foregroundStyle(HTStyle.Farbe.text)
                    Spacer(minLength: HTStyle.Mass.eng)
                    Text(T("homes.locked"))
                        .font(HTStyle.Schrift.klein)
                        .foregroundStyle(HTStyle.Farbe.leise)
                }
                Text(T("profile.auto.locked"))
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("plus.show"), action: zeigeBezahlseite)
                    .buttonStyle(HTNebenKnopf())
            }
        }
    }

    // MARK: Zeilen: Vertraute WLANs, Mobilfunk, Meine Zuhause, Notbremse

    private var regelZeilen: some View {
        VStack(alignment: .leading, spacing: 0) {
            if plus.freischaltung.erlaubt(.autoSchutz) {
                Haarlinie()
                NavigationLink {
                    VertrauteWLANsAnsicht()
                } label: {
                    zeile(T("profile.trusted"), wert: T("profile.trusted.count", String(daten.autoSchutz.bereinigteWLANs.count)))
                }
                .buttonStyle(.plain)
                Haarlinie()
                Toggle(isOn: $daten.autoSchutz.mobilfunkSchuetzen) {
                    zeilenText(T("profile.cellular.row"), unter: T("profile.auto.cellular"))
                }
                .toggleStyle(HTSchiebeschalter())
                .padding(.vertical, 6)
                .disabled(!daten.autoSchutz.aktiv)
                .opacity(daten.autoSchutz.aktiv ? 1 : 0.5)
            }
            Haarlinie()
            Button(action: zeigeZuhause) {
                zeile(T("homes.title"), wert: T("homes.count", String(daten.zuhause.count)))
            }
            .buttonStyle(.plain)
            if plus.freischaltung.erlaubt(.autoSchutz) {
                Haarlinie()
                Toggle(isOn: $daten.autoSchutz.notbremse) {
                    zeilenText(T("profile.killswitch.row"), unter: T("profile.killswitch.sub"))
                }
                .toggleStyle(HTSchiebeschalter())
                .padding(.vertical, 6)
                if daten.autoSchutz.notbremse {
                    Text(T(notbremseKey))
                        .font(HTStyle.Schrift.mini)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, HTStyle.Mass.eng)
                }
            }
            if tunnel.kannBescheidGeben { bescheidZeile }
            Haarlinie()
        }
    }

    private var notbremseKey: String {
        if tunnel.anmeldung?.notbremse == true { return "profile.killswitch.rests" }
        return daten.aktivesZuhause?.nurHeimnetz == true ? "profile.killswitch.homeonly" : "profile.auto.killswitch.help"
    }

    private var tunnelNurHeimnetz: Bool { daten.zuhause.first { $0.id == tunnel.eingerichteteID }?.nurHeimnetz == true }

    /// Mitteilung, wenn der Tunnel aufgibt. Nur bei WireGuard: Das iOS-eigene VPN sagt keiner App Bescheid.
    @ViewBuilder private var bescheidZeile: some View {
        Haarlinie()
        Toggle(isOn: Binding(get: { tunnel.bescheidAn }, set: { an in Task { await tunnel.bescheidSetzen(an) } })) {
            zeilenText(T(tunnelNurHeimnetz ? "lost.row.homeonly" : "lost.row"), unter: T("lost.row.sub"))
        }
        .toggleStyle(HTSchiebeschalter())
        .padding(.vertical, 6)
        if tunnel.bescheidGesperrt {
            Text(T("lost.blocked"))
                .font(HTStyle.Schrift.mini)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, HTStyle.Mass.eng)
        }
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
            Text(T("profile.onphone"))
                .font(HTStyle.Schrift.abschnitt)
                .foregroundStyle(HTStyle.Farbe.leise)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 2)
            Menu {
                Picker(T("profile.language"), selection: $sprache) {
                    ForEach(AppLanguageChoice.allCases) { Text($0.nativeName).tag($0.rawValue) }
                }
            } label: {
                zeile(T("profile.language"), wert: spracheName)
            }
            .accessibilityLabel(Text(T("profile.language")))
            .accessibilityValue(Text(spracheName))
            Haarlinie()
            NavigationLink {
                SpeicherAnsicht()
            } label: {
                zeile(T("profile.storage"), wert: "")
            }
            .buttonStyle(.plain)
            Haarlinie()
            NavigationLink {
                DatenschutzHilfeAnsicht()
            } label: {
                zeile(T("profile.privacyhelp"), wert: "")
            }
            .buttonStyle(.plain)
            Haarlinie()
        }
    }

    // MARK: Homevia Plus

    private var plusZeile: some View {
        VStack(alignment: .leading, spacing: 0) {
            Haarlinie()
            Button(action: zeigeBezahlseite) {
                zeile(T("profile.plus"), wert: plus.hatPlus ? T("profile.plus.bought") : T("profile.plus.free.short"))
            }
            .buttonStyle(.plain)
            Haarlinie()
        }
    }

    // MARK: Bausteine

    private func zeilenText(_ s: String, unter: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(s)
                .font(HTStyle.Schrift.regel)
                .foregroundStyle(HTStyle.Farbe.text)
            Text(unter)
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.leise)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func zeile(_ titel: String, wert: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
            Text(titel)
                .font(HTStyle.Schrift.regel)
                .foregroundStyle(HTStyle.Farbe.text)
                .multilineTextAlignment(.leading)
            Spacer(minLength: HTStyle.Mass.eng)
            Text(verbatim: wert.isEmpty ? "›" : wert + " ›")
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.leise)
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 12)
        .frame(minHeight: HTStyle.Mass.minZiel)
        .contentShape(Rectangle())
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
                Text(T("profile.trusted"))
                    .font(HTStyle.Schrift.titel)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .accessibilityAddTraits(.isHeader)
                Text(T("profile.trusted.lead"))
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.leise)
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
                                    .font(HTStyle.Schrift.zeile)
                                    .lineLimit(2)
                                Text(verbatim: "×")
                                    .font(HTStyle.Schrift.zeile)
                                    .foregroundStyle(HTStyle.Farbe.leise)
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
                            .font(HTStyle.Schrift.zeile)
                            .foregroundStyle(HTStyle.Farbe.leise)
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
                        .font(HTStyle.Schrift.mini)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if eingabeOffen {
                    eingabe
                }
                if let aktuell = daten.letzterBefund?.name, !daten.autoSchutz.istVertraut(aktuell) {
                    Button(T("profile.trusted.current", aktuell)) { daten.vertrautHinzufuegen(aktuell) }
                        .font(HTStyle.Schrift.kleinStark)
                        .foregroundStyle(HTStyle.Farbe.text)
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
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.text)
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
                Text(T("profile.storage"))
                    .font(HTStyle.Schrift.titel)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .accessibilityAddTraits(.isHeader)
                satz(T("diary.local"))
                satz(T("profile.storage.count", String(daten.tagebuch.eintraege.count)))
                satz(T("profile.storage.notes"))
                satz(T("setup.access.privacy"))
                satz(T("profile.storage.nothing"))
                // Immer da: Die Merkzettel des WireGuard-Tunnels gibt es auch ohne Einträge und ohne Plus.
                Button(T("diary.clear")) { leerenFragen = true }
                    .font(HTStyle.Schrift.zeileMittel)
                    .foregroundStyle(HTStyle.Farbe.schlecht)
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
            .font(HTStyle.Schrift.zeile)
            .foregroundStyle(HTStyle.Farbe.leise)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Datenschutz & Hilfe: ein klarer Satz zum Datenschutz, kurze Hilfe, Version.
struct DatenschutzHilfeAnsicht: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
                Text(T("profile.privacyhelp"))
                    .font(HTStyle.Schrift.titel)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .accessibilityAddTraits(.isHeader)
                Text(T("profile.privacy.lead"))
                    .font(HTStyle.Schrift.zeileStark)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, HTStyle.Mass.eng)
                Text(T("vpninfo.title"))
                    .font(HTStyle.Schrift.zeilenTitel)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .padding(.top, HTStyle.Mass.abstand)
                    .accessibilityAddTraits(.isHeader)
                VPNDatenHinweisText()
                satz(T("profile.privacy.text"))
                Haarlinie()
                    .padding(.top, HTStyle.Mass.eng)
                Text(T("profile.help.title"))
                    .font(HTStyle.Schrift.abschnitt)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .accessibilityAddTraits(.isHeader)
                satz(T("profile.auto.help"))
                satz(T("profile.help.portal"))
                satz(T("setup.guide.note"))
                Text(T("profile.version", ProfilAnsicht.appVersion))
                    .font(HTStyle.Schrift.mini)
                    .foregroundStyle(HTStyle.Farbe.leise)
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
            .font(HTStyle.Schrift.zeile)
            .foregroundStyle(HTStyle.Farbe.leise)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
