import SwiftUI

/// Ich (Einstellungen): der Auto-Schutz ganz oben mit einem Satz, was er tut, und in Tinte, was ist, wenn das Zuhause nicht antwortet. Darunter
/// ruhige Zeilen; wann er nicht greift, steht in einem eigenen Blatt. Unten „Auf diesem iPhone“ und Homevia Plus.
struct ProfilAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var plus: PlusStore
    @EnvironmentObject private var tunnel: TunnelController
    @AppStorage(AppLanguageChoice.storageKey) private var sprache = AppLanguageChoice.system.rawValue
    @AppStorage(LookVariant.storageKey) private var gestaltung = LookVariant.classic.rawValue
    let zeigeBezahlseite: () -> Void
    let zeigeZuhause: () -> Void
    /// WLAN oder Mobilfunk ist da.
    let netzDa: Bool
    @State private var pauseFehler: String?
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
                    if LookVariant.isTestBuild { gestaltungWaehlen.padding(.top, 20) }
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
        .sheet(isPresented: $zeigeGrenzen) { GrenzenBlatt(netzDa: netzDa).htBlatt() }
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    private var gestaltungWaehlen: some View {
        let gewaehlt = LookVariant(rawValue: gestaltung) ?? .classic
        return Menu {
            Picker(T("look.title"), selection: $gestaltung) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            HTZeile(titel: T("look.title"), wert: gewaehlt.title)
        }
        .accessibilityLabel(Text(T("look.title")))
        .accessibilityValue(Text(gewaehlt.title))
    }

    static var appVersion: String {
        (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "1.0"
    }

    // MARK: Auto-Schutz oben

    /// Dieselbe Lage wie auf „Unterwegs“: Beide Seiten sagen über Notbremse und Auto-Schutz immer dasselbe.
    private var lage: StartLage { TunnelBedienung.lage(daten: daten, tunnel: tunnel, plus: plus, netzDa: netzDa) }

    @ViewBuilder
    private var autoSchutz: some View {
        if plus.freischaltung.erlaubt(.autoSchutz) {
            VStack(alignment: .leading, spacing: 0) {
                Toggle(isOn: $daten.autoSchutz.aktiv) {
                    Text(T("profile.auto").fest)
                        .ht(.abschnitt, HTStyle.Farbe.text)
                }
                .toggleStyle(HTSchiebeschalter(ruht: pausiert))
                // Nur wenn iOS das Ausschalten nicht angenommen hat: nicht „aus“ zeigen, was noch an ist.
                if !daten.autoSchutz.aktiv, tunnel.regelnAktiv, tunnel.eingerichteteID != nil, tunnel.fehlerKey != nil {
                    WortKnopf(text: T("route.phone.autostill"), farbe: HTStyle.Farbe.schlecht) {
                        Task { await TunnelBedienung.regelnSchreiben(daten.autoSchutz, zuhause: daten.zuhause, tunnel: tunnel) }
                    }
                }
                // In der Pause startet nichts von selbst: Dann steht nur da, was gerade gilt.
                if !pausiert { satz(T("profile.auto.one"), HTStyle.Farbe.leise) }
                if pausiert {
                    pause
                } else {
                    if let key = lage.autoSatzKey {
                        satz(T(key), HTStyle.Farbe.text)
                            .padding(.top, 4)
                    }
                    WortKnopf(text: T("profile.auto.limits"), pfeil: true) { zeigeGrenzen = true }
                        .padding(.bottom, 2)
                }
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

    private var pausiert: Bool { lage.auto == .pausiert }

    /// Was gerade ist, und gleich darunter der Weg hinaus. Der Punkt ist gelb: Die Pause hat man selbst gewählt, Rot bleibt für Störungen.
    /// Nimmt iOS das Ende nicht an, steht darunter warum, und die Pause bleibt stehen.
    private var pause: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                ZustandsPunkt(farbe: HTStyle.Farbe.warnung, groesse: 8, zu: .zusatz)
                Text(T(lage.autoSatzKey ?? "profile.auto.paused").fest)
                    .ht(.zusatz, HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            .padding(.top, 6)
            Button(T("pause.end")) {
                Task {
                    await tunnel.pauseBeenden(autoSchutz: plus.hatPlus ? daten.autoSchutz : nil)
                    pauseFehler = tunnel.autoPausiert ? tunnel.fehlerKey : nil
                }
            }
            .buttonStyle(HTAntwortKnopf(breit: false))
            .padding(.top, 8)
            .padding(.bottom, 14)
            if let pauseFehler {
                Text(T(pauseFehler).fest)
                    .ht(.zusatz, HTStyle.Farbe.schlecht)
                    .fixedSize(horizontal: false, vertical: true)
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
                // Ohne Auto-Schutz startet nichts von selbst und nichts wird angehalten: Dann sind beide gesperrt; ihre Stellung bleibt für das nächste Mal.
                schalter(T("profile.killswitch.row"), T(lage.bremsSatzKey), $daten.autoSchutz.notbremse, gesperrt: !daten.autoSchutz.aktiv, ruht: pausiert)
                schalter(T("profile.cellular.row"), T("profile.auto.cellular"), $daten.autoSchutz.mobilfunkSchuetzen, gesperrt: !daten.autoSchutz.aktiv, ruht: pausiert)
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

    /// Gesperrt verblassen Name und Schalter; der Satz, der sagt warum, bleibt gut lesbar.
    private func schalter(_ titel: String, _ unter: String, _ an: Binding<Bool>, gesperrt: Bool = false, ruht: Bool = false) -> some View {
        VStack(spacing: 0) {
            Haarlinie()
            Toggle(isOn: an) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(titel.fest).ht(.zeile, gesperrt ? HTStyle.Farbe.leise : HTStyle.Farbe.text)
                    Text(unter.fest).ht(.zusatz, HTStyle.Farbe.leise)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            }
            .toggleStyle(HTSchiebeschalter(gesperrt: gesperrt, ruht: ruht))
            .disabled(gesperrt)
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
        schalter(T(tunnelNurHeimnetz ? "lost.row.homeonly" : "lost.row"), T(lage.bescheidSatzKey),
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
    @EnvironmentObject private var plus: PlusStore
    let netzDa: Bool
    @Environment(\.dismiss) private var schliessen
    @Environment(\.htPlatz) private var platz

    /// Titel und Satz je Fall. Mobilfunk fehlt, wenn der Auto-Schutz dort auch greift. Bei WireGuard ohne Notbremse kommt er nach der Anmeldung
    /// von selbst zurück, sonst erst mit der App; die Notbremse ruht so lange überall.
    static func faelle(mobilfunk: Bool, kommtVonSelbst: Bool, bremse: Bool = false, nurHeimnetz: Bool = false) -> [(titel: String, satz: String)] {
        let portal = bremse ? "limit.portal.sub.brake" : (kommtVonSelbst ? "limit.portal.sub.wg" : "limit.portal.sub")
        var alle = [("limit.home", nurHeimnetz ? "limit.home.sub.homeonly" : "limit.home.sub"), ("limit.portal", portal), ("profile.trusted", "limit.trusted.sub")]
        if !mobilfunk { alle.append(("profile.cellular.row", "limit.cell.sub")) }
        alle.append(("limit.pause", "limit.pause.sub"))
        return alle.map { (titel: $0.0, satz: $0.1) }
    }

    private var faelle: [(titel: String, satz: String)] {
        TunnelBedienung.lage(daten: daten, tunnel: tunnel, plus: plus, netzDa: netzDa).grenzen(auchMobil: daten.autoSchutz.mobilfunkSchuetzen)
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
    /// Eben mit einem Tipp entfernt: Darunter steht der Weg zurück.
    @State private var entfernt: String?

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
                            entfernt = name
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
                if let name = entfernt, !daten.autoSchutz.istVertraut(name) {
                    WortKnopf(text: T("profile.trusted.undo", name)) {
                        daten.vertrautHinzufuegen(name)
                        entfernt = nil
                    }
                }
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
    static let datenschutz = URL(string: "https://nielspiter.github.io/Neue-App/homevia/privacy.html")!
    static let hilfe = URL(string: "https://nielspiter.github.io/Neue-App/homevia/support.html")!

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
                Link(destination: Self.datenschutz) { HTZeile(titel: T("profile.policy")) }
                Link(destination: Self.hilfe) { HTZeile(titel: T("profile.support")) }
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
