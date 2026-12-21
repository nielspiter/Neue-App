import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Profil: Abo, Sprache, Datenschutz, Hilfe. Eigene Liste statt `CoreSettingsView`, weil dessen Datenschutz-Teil
/// eine Foto-Übertragung an einen KI-Dienst beschreibt, die es in Lichtprobe nicht gibt.
struct ProfileScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @AppStorage(AppSprache.key) private var language = ""
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var restoreMessage: String?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if core.purchases.hasAccess {
                        Label(T("profil.voll.aktiv"), systemImage: "checkmark.square")
                        Button(T("profil.abo.verwalten")) { showManage = true }
                    } else {
                        Text(T("profil.gratis", WochenKontingent(defaults: .standard).uebrig(), AppRecipe.gratisProWoche))
                        Button(T("profil.voll.ansehen")) { core.isPaywallPresented = true }
                    }
                    Button(T("profil.wiederherstellen")) {
                        Task {
                            let ok = await core.purchases.restore()
                            restoreMessage = ok ? T("profil.wiederhergestellt") : T("profil.nichtsGefunden")
                        }
                    }
                    if let restoreMessage {
                        Text(restoreMessage).font(Schrift.klein).foregroundStyle(Farbe.leise)
                    }
                } header: {
                    Text(T("profil.abschnitt.abo"))
                }

                Section {
                    Picker(T("profil.sprache"), selection: $language) {
                        Text(T("profil.sprache.iphone")).tag("")
                        ForEach(AppSprache.supported, id: \.self) { code in
                            Text(AppSprache.nativeName(code)).tag(code)
                        }
                    }
                } header: {
                    Text(T("profil.abschnitt.app"))
                }

                Section {
                    Text(T("profil.daten.text"))
                        .font(Schrift.klein)
                        .foregroundStyle(Farbe.tinte)
                    Button(T("profil.datenschutz")) { openURL(core.config.legal.privacy) }
                    Button(T("profil.archivLoeschen"), role: .destructive) { confirmDelete = true }
                } header: {
                    Text(T("profil.abschnitt.daten"))
                }

                Section {
                    if let support = core.config.legal.support {
                        Button(T("profil.hilfe")) { openURL(support) }
                    }
                    Button(T("profil.bedingungen")) { openURL(core.config.legal.terms) }
                    Button(T("profil.fragebogen")) { core.resetOnboarding() }
                } header: {
                    Text(T("profil.abschnitt.hilfe"))
                } footer: {
                    Text(T("profil.version", Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""))
                }
            }
            .navigationTitle(T("tab.profil"))
            .scrollContentBackground(.hidden)
            .laborGrund()
            .onChange(of: language) { _, neu in
                // Die Bezahlseite (Kern) richtet sich nach der Sprache der App bei iOS; gilt ab dem nächsten Öffnen.
                if neu.isEmpty { UserDefaults.standard.removeObject(forKey: "AppleLanguages") } else { UserDefaults.standard.set([neu], forKey: "AppleLanguages") }
            }
            .manageSubscriptionsSheet(isPresented: $showManage)
            .confirmationDialog(T("profil.archivLoeschen.frage"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("profil.archivLoeschen"), role: .destructive) {
                    try? context.delete(model: Abzug.self)
                }
            }
        }
    }
}
