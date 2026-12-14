import SwiftUI

/// Ich, Fassung 2 „Stillgrau“ (Abstimmung Runde 1: Variante 2 „Regeln als ganze Sätze“ + Verbesserungen des Zweitprüfers):
/// Kopf „Ich“ groß und leicht mit Plus-Stand, Regeln als ganze Sätze mit feinen Schaltern und Untertitel, vertraute WLANs als
/// schlichte Wörter, Allgemein (Sprache, Plus) als Zeilen, Datenschutz als ein klarer Satz am Ende („Bei uns gespeichert: nichts“).
struct ProfilAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var plus: PlusStore
    @AppStorage(AppLanguageChoice.storageKey) private var sprache = AppLanguageChoice.system.rawValue
    let zeigeBezahlseite: () -> Void
    @State private var neuesWLAN = ""
    @State private var eingabeOffen = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    kopf
                        .padding(.top, HTStyle.Mass.abstand)
                    vonSelbst
                        .padding(.top, 14)
                    vertraute
                        .padding(.top, HTStyle.Mass.abstand)
                    zeilen
                        .padding(.top, HTStyle.Mass.abstand)
                    datenschutz
                        .padding(.top, 18)
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.bottom, HTStyle.Mass.abstand * 2)
            }
            .background(HTStyle.Farbe.grund)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var kopf: some View {
        HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
            Text(T("profile.title"))
                .font(HTStyle.Schrift.ortGross)
                .foregroundStyle(HTStyle.Farbe.text)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: HTStyle.Mass.eng)
            Button(action: zeigeBezahlseite) {
                HStack(alignment: .center, spacing: 6) {
                    if plus.hatPlus { Leuchte(farbe: .gruen, groesse: 6) }
                    Text(T("profile.plus.badge", plus.hatPlus ? T("profile.plus.bought") : T("profile.plus.free.short")))
                        .font(HTStyle.Schrift.klein)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .frame(minHeight: HTStyle.Mass.minZiel)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private func ueberschrift(_ text: String) -> some View {
        Text(text)
            .font(HTStyle.Schrift.abschnitt)
            .foregroundStyle(HTStyle.Farbe.leise)
            .accessibilityAddTraits(.isHeader)
            .padding(.bottom, 2)
    }

    // MARK: Von selbst

    private var vonSelbst: some View {
        VStack(alignment: .leading, spacing: 0) {
            ueberschrift(T("profile.auto"))
            if plus.freischaltung.erlaubt(.autoSchutz) {
                Haarlinie()
                Toggle(isOn: $daten.autoSchutz.aktiv) { regelText(T("profile.auto.toggle"), unter: T("profile.auto.toggle.sub")) }
                    .toggleStyle(HTSchiebeschalter())
                    .padding(.vertical, 4)
                Haarlinie()
                Toggle(isOn: $daten.autoSchutz.mobilfunkSchuetzen) { regelText(T("profile.auto.cellular")) }
                    .toggleStyle(HTSchiebeschalter())
                    .padding(.vertical, 4)
                    .disabled(!daten.autoSchutz.aktiv)
                    .opacity(daten.autoSchutz.aktiv ? 1 : 0.5)
                Haarlinie()
                Toggle(isOn: $daten.autoSchutz.notbremse) { regelText(T("profile.auto.killswitch"), unter: T("profile.auto.killswitch.sub")) }
                    .toggleStyle(HTSchiebeschalter())
                    .padding(.vertical, 4)
                if daten.autoSchutz.notbremse {
                    Text(T("profile.auto.killswitch.help"))
                        .font(HTStyle.Schrift.mini)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 4)
                }
                Text(T("profile.auto.help"))
                    .font(HTStyle.Schrift.mini)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            } else {
                Haarlinie()
                Text(T("profile.auto.locked"))
                    .font(HTStyle.Schrift.regel)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, HTStyle.Mass.eng)
                Button(T("plus.show"), action: zeigeBezahlseite)
                    .buttonStyle(HTNebenKnopf())
            }
        }
    }

    private func regelText(_ s: String, unter: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(s)
                .font(HTStyle.Schrift.regel)
                .foregroundStyle(HTStyle.Farbe.text)
            if let unter {
                Text(unter)
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Vertraute WLANs

    @ViewBuilder
    private var vertraute: some View {
        if plus.freischaltung.erlaubt(.autoSchutz) {
            VStack(alignment: .leading, spacing: 0) {
                ueberschrift(T("profile.trusted"))
                Haarlinie()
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
                            .padding(.horizontal, HTStyle.aktiv.leicht ? 12 : 9)
                            .frame(minHeight: HTStyle.Mass.minZiel)
                            .background(HTStyle.aktiv.leicht ? HTStyle.Farbe.flaeche : Color.clear)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(HTStyle.aktiv.leicht ? Color.clear : HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.rahmen))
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
        }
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

    // MARK: Sprache und Plus

    private var spracheName: String {
        let wahl = AppLanguageChoice(rawValue: sprache) ?? .system
        if wahl == .system {
            let code = AppLanguageChoice.resolvedCode
            let eigen = AppLanguageChoice(rawValue: code)?.nativeName ?? code
            return T("profile.language.system", eigen)
        }
        return wahl.nativeName
    }

    private var zeilen: some View {
        VStack(alignment: .leading, spacing: 0) {
            ueberschrift(T("profile.general"))
            Haarlinie()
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
            Button(action: zeigeBezahlseite) {
                zeile(T("profile.plus"), wert: plus.hatPlus ? T("profile.plus.bought") : T("profile.plus.free.short"))
            }
            .buttonStyle(.plain)
            Haarlinie()
        }
    }

    private func zeile(_ titel: String, wert: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
            Text(titel)
                .font(HTStyle.Schrift.regelStark)
                .foregroundStyle(HTStyle.Farbe.text)
            Spacer(minLength: HTStyle.Mass.eng)
            Text(verbatim: "\(wert) ›")
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.leise)
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 12)
        .frame(minHeight: HTStyle.Mass.minZiel)
        .contentShape(Rectangle())
    }

    // MARK: Datenschutz

    private var datenschutz: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("profile.privacy.lead"))
                    .font(HTStyle.Schrift.zeileStark)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("profile.privacy.text"))
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .top) { Haarlinie() }
            .accessibilityElement(children: .combine)
            Text(T("profile.version", appVersion))
                .font(HTStyle.Schrift.mini)
                .foregroundStyle(HTStyle.Farbe.leise)
        }
    }

    private var appVersion: String {
        (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "1.0"
    }
}
