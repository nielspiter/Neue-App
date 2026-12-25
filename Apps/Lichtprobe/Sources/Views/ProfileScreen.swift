import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Profil: Abo, Sprache, Datenschutz, Hilfe. Eigene Seite statt `CoreSettingsView`, weil dessen Datenschutz-Teil
/// eine Foto-Übertragung an einen KI-Dienst beschreibt, die es in Gradino nicht gibt.
struct ProfileScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @AppStorage(AppSprache.key) private var language = ""
    @Query private var abzuege: [Abzug]
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var restoreMessage: String?

    var body: some View {
        ScrollViewReader { rolle in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    SeitenKopf(titel: T("tab.profil"))
                    abo
                    app
                    daten
                    hilfe
                    Text(T("profil.version", Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""))
                        .font(.footnote)
                        .foregroundStyle(Farbe.leise)
                        .padding(.top, 16)
                        .id("ende")
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 40)
            }
            .deckendeUhr()
            .task {
                // Nur für Bildschirmfotos: Seitenende bzw. Löschfrage zeigen.
                let d = UserDefaults.standard
                if d.bool(forKey: "shotProfilUnten") { rolle.scrollTo("ende", anchor: .bottom) }
                if d.bool(forKey: "shotLoeschfrage") { confirmDelete = true }
            }
        }
        .laborGrund()
        .manageSubscriptionsSheet(isPresented: $showManage)
        .alert(T("profil.archivLoeschen.titel"), isPresented: $confirmDelete) {
            Button(T("profil.archivLoeschen"), role: .destructive) {
                try? context.delete(model: Abzug.self)
                Bildwerk.teilenAufraeumen()
            }
            Button(T("allgemein.abbrechen"), role: .cancel) {}
        } message: {
            Text(T("profil.archivLoeschen.frage"))
        }
    }

    // MARK: Abschnitte

    private var abo: some View {
        abschnitt("profil.abschnitt.abo") {
            if core.purchases.hasAccess {
                text(T("profil.voll.aktiv"))
                Haarlinie()
                zeile("profil.abo.verwalten") { showManage = true }
            } else {
                text(T("profil.gratis", WochenKontingent(defaults: .standard).uebrig(), AppRecipe.gratisProWoche))
                Haarlinie()
                zeile("profil.voll.ansehen", Farbe.cyan) { core.isPaywallPresented = true }
            }
            Haarlinie()
            zeile("profil.wiederherstellen") {
                Task {
                    restoreMessage = AppRecipe.wiederhergestellt(await core.purchases.restorePurchases())
                }
            }
            if let restoreMessage { text(restoreMessage, Farbe.leise) }
        }
    }

    private var app: some View {
        abschnitt("profil.abschnitt.app") {
            HStack {
                Text(T("profil.sprache")).font(Schrift.text).foregroundStyle(Farbe.tinte)
                Spacer(minLength: 8)
                Picker(T("profil.sprache"), selection: $language) {
                    Text(T("profil.sprache.iphone")).tag("")
                    ForEach(AppSprache.supported, id: \.self) { code in
                        Text(AppSprache.nativeName(code)).tag(code)
                    }
                }
                .labelsHidden()
                .tint(Farbe.leise)
            }
            .frame(minHeight: 50)
        }
    }

    private var daten: some View {
        abschnitt("profil.abschnitt.daten") {
            Text(T("profil.daten.text"))
                .font(Schrift.klein)
                .foregroundStyle(Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 10)
            Haarlinie()
            zeile("profil.datenschutz") { openURL(core.config.legal.privacy) }
            // Ohne Einträge gibt es nichts zu löschen, dann fehlt die Zeile.
            if !abzuege.isEmpty || UserDefaults.standard.bool(forKey: "shotLoeschfrage") {
                Haarlinie()
                zeile("profil.archivLoeschen", .red, pfeil: false) { confirmDelete = true }
            }
        }
    }

    private var hilfe: some View {
        abschnitt("profil.abschnitt.hilfe") {
            if let support = core.config.legal.support {
                zeile("profil.hilfe") { openURL(support) }
                Haarlinie()
            }
            zeile("profil.bedingungen") { openURL(core.config.legal.terms) }
            Haarlinie()
            zeile("profil.fragebogen") { core.resetOnboarding() }
        }
    }

    // MARK: Bausteine

    private func abschnitt(_ key: String, @ViewBuilder inhalt: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T(key))
                .font(.system(.subheadline, weight: .semibold))
                .foregroundStyle(Farbe.leise)
                .padding(.bottom, 4)
                .accessibilityAddTraits(.isHeader)
            inhalt()
        }
        .padding(.top, 24)
    }

    private func text(_ inhalt: String, _ farbe: Color = Farbe.tinte) -> some View {
        Text(inhalt)
            .font(Schrift.text)
            .foregroundStyle(farbe)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
    }

    private func zeile(_ key: String, _ farbe: Color = Farbe.tinte, pfeil: Bool = true, aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) {
            HStack(spacing: 8) {
                Text(T(key))
                    .font(Schrift.text)
                    .foregroundStyle(farbe)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                if pfeil { Pfeil() }
            }
            .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
