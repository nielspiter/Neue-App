import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Profil: oben die Gratis-Fotos der Woche als fünf Streifen des eigenen Fotos, dann Daten und App. Eigene Seite statt `CoreSettingsView`, weil dessen Datenschutz-Teil
/// eine Foto-Übertragung an einen KI-Dienst beschreibt, die es in Gradino nicht gibt.
struct ProfileScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var schrift
    @AppStorage(AppSprache.key) private var language = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Query private var abzuege: [Abzug]
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var loeschFehler = false
    @State private var restoreMessage: String?
    /// Läuft ein Abo? Erst bekannt, wenn Apple geantwortet hat; zählt nur nach einem Einmalkauf.
    @State private var aboLaeuft = false
    /// Das zuletzt gerichtete eigene Foto; ohne eines steht das Beispiel da.
    @State private var eigenes: UIImage?
    private static let beispiel = Bildwerk.fertigesPaar("hund")?.nachher

    private var neuestes: Abzug? { abzuege.filter { !$0.isGone }.max { $0.datum < $1.datum } }

    var body: some View {
        ScrollViewReader { rolle in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    SeitenKopf(titel: T("tab.profil"))
                    voll.padding(.top, 21)
                    daten
                    app
                    Text(T("profil.version", Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""))
                        .schrift(.fein)
                        .foregroundStyle(Farbe.leise)
                        .padding(.top, 16)
                        .id("ende")
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .deckendeUhr()
            .deckendeLeiste()
            .task {
                // Nur für Bildschirmfotos: Seitenende bzw. Löschfrage zeigen.
                let d = UserDefaults.standard
                if d.bool(forKey: "shotProfilUnten") { rolle.scrollTo("ende", anchor: .bottom) }
                if d.bool(forKey: "shotLoeschfrage") { confirmDelete = true }
            }
        }
        .task(id: neuestes?.datum) { eigenes = neuestes.flatMap { UIImage(data: $0.nachher) } }
        .task(id: core.purchases.hasLifetime) { aboLaeuft = await AppRecipe.aboLaeuft() }
        .grund()
        .manageSubscriptionsSheet(isPresented: $showManage)
        .alert(T("profil.archivLoeschen.titel"), isPresented: $confirmDelete) {
            Button(T("profil.archivLoeschen"), role: .destructive) {
                if !Abzug.alleLoeschen(in: context) { loeschFehler = true }
                Bildwerk.teilenAufraeumen()
            }
            Button(T("allgemein.abbrechen"), role: .cancel) {}
        } message: {
            Text(T("profil.archivLoeschen.frage"))
        }
        .alert(T("archiv.fehler"), isPresented: $loeschFehler) { Button(T("allgemein.schliessen"), role: .cancel) {} }
    }

    /// `-shotEinmalkauf YES` nur für Bildschirmfotos.
    private var einmalkauf: Bool { core.purchases.hasLifetime || UserDefaults.standard.bool(forKey: "shotEinmalkauf") }

    // MARK: Abschnitte

    private var voll: some View {
        VStack(alignment: .leading, spacing: 0) {
            if core.purchases.hasAccess {
                stand(AppRecipe.gratisProWoche, T("profil.voll.aktiv"), T("profil.voll.text"))
                if AppRecipe.zeigtAboVerwalten(einmalkauf: einmalkauf, aboLaeuft: aboLaeuft) {
                    zeile("profil.abo.verwalten") { showManage = true }
                }
            } else {
                let rest = GratisStand.gemeinsam.uebrig
                stand(rest, TZahl("profil.rest", rest), T(rest == AppRecipe.gratisProWoche ? "profil.woche.neu" : "profil.montag", AppRecipe.gratisProWoche))
                zeile("profil.voll.ansehen", Farbe.akzent) { core.isPaywallPresented = true }
            }
            Haarlinie()
            zeile("profil.wiederherstellen", ende: .keins) {
                Task { restoreMessage = AppRecipe.wiederhergestellt(await core.purchases.restorePurchases()) }
            }
            if let restoreMessage { Text(restoreMessage).schrift(.neben).foregroundStyle(Farbe.leise).fixedSize(horizontal: false, vertical: true) }
        }
    }

    /// Fünf Streifen für fünf Gratis-Fotos der Woche: übrige in voller Farbe, verbrauchte blass. Mit Voll ist das ganze Foto da.
    /// Das Foto steht ganz da, der Text daneben; bei sehr großer Schrift darunter.
    private func stand(_ offen: Int, _ titel: String, _ text: String) -> some View {
        let gross = schrift.isAccessibilitySize
        let anordnung = gross ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16)) : AnyLayout(HStackLayout(spacing: 16))
        return anordnung {
            streifen(offen)
            VStack(alignment: .leading, spacing: 4) {
                kopf(titel)
                Beitext(text)
            }
        }
        .padding(.bottom, 8)
    }

    private func streifen(_ offen: Int) -> some View {
        let bild = eigenes ?? Self.beispiel
        let platz = CGSize(width: 150, height: schrift.isAccessibilitySize ? 150 : 180)
        let g = FotoMass.eingepasst(bild?.size ?? CGSize(width: 3, height: 4), in: platz).size
        return WochenStreifen(bild: bild, offen: offen)
            .frame(width: g.width, height: g.height)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var daten: some View {
        VStack(alignment: .leading, spacing: 0) {
            kopf(T("profil.abschnitt.daten")).padding(.bottom, 4)
            Text(T("profil.daten.text")).schrift(.neben).foregroundStyle(Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 4)
            zeile("profil.datenschutz", ende: .hinaus) { openURL(core.config.legal.privacy) }
            // Ohne Einträge gibt es nichts zu löschen, dann fehlt die Zeile.
            if !abzuege.isEmpty || UserDefaults.standard.bool(forKey: "shotLoeschfrage") {
                Haarlinie()
                zeile("profil.archivLoeschen", Farbe.loeschen, ende: .keins) { confirmDelete = true }
            }
        }
        .padding(.top, 22)
    }

    private var app: some View {
        VStack(alignment: .leading, spacing: 0) {
            kopf(T("profil.abschnitt.app")).padding(.bottom, 4)
            sprache
            if let support = core.config.legal.support {
                Haarlinie()
                zeile("profil.hilfe", ende: .hinaus) { openURL(support) }
            }
            Haarlinie()
            zeile("profil.bedingungen", ende: .hinaus) { openURL(core.config.legal.terms) }
            Haarlinie()
            zeile("profil.fragebogen") { core.resetOnboarding() }
            if LookVariant.isTestBuild {
                Haarlinie()
                gestaltung
            }
        }
        .padding(.top, 22)
    }

    private var sprache: some View {
        Menu {
            Picker(T("profil.sprache"), selection: $language) {
                Text(T("profil.sprache.iphone")).tag("")
                ForEach(AppSprache.supported, id: \.self) { code in Text(AppSprache.nativeName(code)).tag(code) }
            }
        } label: {
            zeilenText("profil.sprache", Farbe.tinte, wert: language.isEmpty ? T("profil.sprache.iphone") : AppSprache.nativeName(language), ende: .pfeil)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung des Starts.
    private var gestaltung: some View {
        let gewaehlt: LookVariant = LookVariant(rawValue: lookRaw) ?? .classic
        return Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            zeilenText("look.title", Farbe.tinte, wert: gewaehlt.title, ende: .pfeil)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("profil.lookVariant")
    }

    // MARK: Bausteine

    private enum Ende { case pfeil, hinaus, keins }

    private func kopf(_ text: String) -> some View {
        Text(text).schrift(.abschnitt).foregroundStyle(Farbe.tinte)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private func zeile(_ key: String, _ farbe: Color = Farbe.tinte, ende: Ende = .pfeil, aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) { zeilenText(key, farbe, wert: nil, ende: ende) }.buttonStyle(.plain)
    }

    private func zeilenText(_ key: String, _ farbe: Color, wert: String?, ende: Ende) -> some View {
        let gross = schrift.isAccessibilitySize
        return HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 0) {
                Text(T(key)).schrift(.text).foregroundStyle(farbe).fixedSize(horizontal: false, vertical: true)
                if gross, let wert { Text(wert).schrift(.neben).foregroundStyle(Farbe.leise) }
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 8)
            if !gross, let wert { Text(wert).schrift(.text).foregroundStyle(Farbe.leise).lineLimit(1).minimumScaleFactor(0.7) }
            if ende != .keins { Pfeil(hinaus: ende == .hinaus) }
        }
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
        .contentShape(Rectangle())
    }
}
