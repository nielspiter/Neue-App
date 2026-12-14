import SwiftUI

/// Profil: Plus, Auto-Schutz, vertraute WLANs, Sprache, Datenschutz.
struct ProfilAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var plus: PlusStore
    @AppStorage(AppLanguageChoice.storageKey) private var sprache = AppLanguageChoice.system.rawValue
    let zeigeBezahlseite: () -> Void
    @State private var neuesWLAN = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
                    Text(T("profile.title"))
                        .font(HTStyle.Schrift.titel)
                        .padding(.top, HTStyle.Mass.abstand)
                    plusAbschnitt
                    autoAbschnitt
                    spracheAbschnitt
                    datenschutzAbschnitt
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.bottom, HTStyle.Mass.abstand * 2)
            }
            .background(HTStyle.Farbe.grund)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var plusAbschnitt: some View {
        Abschnitt(titel: T("profile.plus")) {
            if plus.hatPlus {
                Text(T("profile.plus.active"))
                    .font(HTStyle.Schrift.zeile)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                PlusHinweis(text: T("profile.plus.free"), oeffnen: zeigeBezahlseite)
            }
        }
    }

    private var autoAbschnitt: some View {
        Abschnitt(titel: T("profile.auto")) {
            if plus.freischaltung.erlaubt(.autoSchutz) {
                Toggle(T("profile.auto.toggle"), isOn: $daten.autoSchutz.aktiv)
                    .font(HTStyle.Schrift.zeile)
                    .tint(HTStyle.Farbe.akzent)
                    .frame(minHeight: HTStyle.Mass.minZiel)
                Toggle(T("profile.auto.cellular"), isOn: $daten.autoSchutz.mobilfunkSchuetzen)
                    .font(HTStyle.Schrift.zeile)
                    .tint(HTStyle.Farbe.akzent)
                    .frame(minHeight: HTStyle.Mass.minZiel)
                    .disabled(!daten.autoSchutz.aktiv)
                Text(T("profile.auto.help"))
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                vertrauteListe
            } else {
                Text(T("profile.auto.locked"))
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var vertrauteListe: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("profile.trusted"))
                .font(HTStyle.Schrift.zeileStark)
                .padding(.top, HTStyle.Mass.eng)
            if daten.autoSchutz.bereinigteWLANs.isEmpty {
                Text(T("profile.trusted.empty"))
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
            }
            ForEach(daten.autoSchutz.bereinigteWLANs, id: \.self) { name in
                HStack {
                    Text(name).font(HTStyle.Schrift.zeile)
                    Spacer()
                    Button(T("profile.trusted.remove")) { daten.vertrautEntfernen(name) }
                        .font(HTStyle.Schrift.klein)
                        .foregroundStyle(HTStyle.Farbe.schlecht)
                        .accessibilityLabel(T("profile.trusted.remove.a11y", name))
                }
                .frame(minHeight: HTStyle.Mass.minZiel)
            }
            HStack(spacing: HTStyle.Mass.eng) {
                TextField(T("profile.trusted.field"), text: $neuesWLAN)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .font(HTStyle.Schrift.zeile)
                    .padding(.horizontal, HTStyle.Mass.eng)
                    .frame(minHeight: HTStyle.Mass.minZiel)
                    .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius).stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.linie))
                Button(T("profile.trusted.add")) {
                    daten.vertrautHinzufuegen(neuesWLAN)
                    neuesWLAN = ""
                }
                .font(HTStyle.Schrift.zeileStark)
                .foregroundStyle(HTStyle.Farbe.akzent)
                .frame(minHeight: HTStyle.Mass.minZiel)
                .disabled(neuesWLAN.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            if let aktuell = daten.letzterBefund?.name, !daten.autoSchutz.istVertraut(aktuell) {
                Button(T("profile.trusted.current", aktuell)) { daten.vertrautHinzufuegen(aktuell) }
                    .buttonStyle(HTNebenKnopf())
            }
        }
    }

    private var spracheAbschnitt: some View {
        Abschnitt(titel: T("profile.language")) {
            Picker(T("profile.language"), selection: $sprache) {
                ForEach(AppLanguageChoice.allCases) { Text($0.nativeName).tag($0.rawValue) }
            }
            .pickerStyle(.menu)
            .tint(HTStyle.Farbe.akzent)
            .frame(minHeight: HTStyle.Mass.minZiel)
        }
    }

    private var datenschutzAbschnitt: some View {
        Abschnitt(titel: T("profile.privacy")) {
            Text(T("profile.privacy.text"))
                .font(HTStyle.Schrift.zeile)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("profile.version", appVersion))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.leise)
                .padding(.top, HTStyle.Mass.eng)
        }
    }

    private var appVersion: String {
        (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "1.0"
    }
}
