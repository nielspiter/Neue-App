import SwiftUI
import SwiftData
import Speech
import StoreKit
import PhotoCore

/// Ich nach Ich-B1: grüne Karte „Es wird nichts übertragen“, dann Speicher, Sprache, Export, Einwilligungs-Hinweis und Abo.
/// Eigene Seite statt `CoreSettingsView`, weil deren Datenschutz-Block von Fotos und einem KI-Dienst spricht
/// (Wunsch an den Kern in APP.md).
struct ProfileView: View {
    /// Schließt offene Abschriften, bevor alles gelöscht wird.
    var onBeforeDeleteAll: () -> Void = {}
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Query private var conversations: [Conversation]
    @AppStorage("wortlaut.language") private var language = ""
    @AppStorage(AppLanguageChoice.storageKey) private var appLanguage = ""
    @AppStorage("wortlaut.consentEachTime") private var consentEachTime = false
    @State private var options = ExportOptions.saved
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var restoreMessage: String?
    @State private var bytes: Int64 = 0

    private typealias P = AppRecipe.Palette

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(T("me.title")).paperTitle().padding(.top, 8)
                    trustCard
                }
                .listRowSeparator(.hidden)
                .listRowBackground(P.paper)

                Section {
                    LabeledContent(T("me.storage"), value: T("me.storage.value", conversations.count,
                                                              ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)))
                    Picker(T("me.appLanguage"), selection: $appLanguage) {
                        Text(T("me.appLanguage.system")).tag("")
                        ForEach(AppLanguageChoice.codes, id: \.self) { code in
                            Text(AppLanguageChoice.ownName(code)).tag(code)
                        }
                    }
                    Picker(T("me.language"), selection: languageBinding) {
                        ForEach(Self.languages, id: \.self) { code in
                            Text(Self.languageName(code)).tag(code)
                        }
                    }
                    if !Self.isOnDevice(languageBinding.wrappedValue) {
                        Text(T("me.language.notOnDevice")).font(.footnote).foregroundStyle(P.brick)
                    }
                }
                .listRowBackground(P.card)

                Section(T("me.export")) {
                    Toggle(T("me.export.speakers"), isOn: $options.speakers)
                    Toggle(T("me.export.timestamps"), isOn: $options.timestamps)
                }
                .listRowBackground(P.card)
                .onChange(of: options) { _, value in value.save() }

                Section {
                    Toggle(isOn: $consentEachTime) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("me.consent"))
                            Text(T("me.consent.sub")).font(.footnote).foregroundStyle(P.muted)
                        }
                    }
                } footer: {
                    Text(T("me.consent.footer"))
                }
                .listRowBackground(P.card)

                Section(T("me.subscription")) {
                    if core.purchases.hasAccess {
                        LabeledContent(T("me.plus"), value: T("me.plus.active"))
                        Button(T("me.manage")) { showManage = true }
                    } else {
                        Button { core.isPaywallPresented = true } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(T("me.free")).foregroundStyle(P.ink)
                                    Text(T("me.free.sub", Allowance.freePerWeek)).font(.footnote).foregroundStyle(P.muted)
                                }
                                Spacer()
                                Text(T("me.try")).font(.footnote.weight(.semibold)).foregroundStyle(.white)
                                    .padding(.horizontal, 10).padding(.vertical, 5)
                                    .background(P.brick, in: Capsule())
                            }
                        }
                    }
                    Button(T("me.restore")) {
                        Task {
                            let ok = await core.purchases.restore()
                            restoreMessage = ok ? T("me.restore.ok") : T("me.restore.none")
                        }
                    }
                }
                .listRowBackground(P.card)

                Section {
                    NavigationLink(T("me.datasheet")) { DataSheetView() }
                    Button(T("me.privacy")) { openURL(core.config.legal.privacy) }
                    Button(T("me.terms")) { openURL(core.config.legal.terms) }
                    if let support = core.config.legal.support { Button(T("me.support")) { openURL(support) } }
                    Button(T("me.delete"), role: .destructive) { confirmDelete = true }
                } footer: {
                    Text(T("me.footer", Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"))
                }
                .listRowBackground(P.card)
            }
            .scrollContentBackground(.hidden)
            .background(P.paper)
            .toolbar(.hidden, for: .navigationBar)
            .manageSubscriptionsSheet(isPresented: $showManage)
            .onAppear { bytes = Storage.usedBytes() }
            .confirmationDialog(T("me.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("me.delete.confirm"), role: .destructive) { deleteAll() }
            } message: {
                Text(T("me.delete.body"))
            }
            .alert(restoreMessage ?? "", isPresented: Binding(get: { restoreMessage != nil }, set: { if !$0 { restoreMessage = nil } })) {
                Button(T("common.ok")) {}
            }
        }
    }

    private var trustCard: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "checkmark.shield").font(.title2).foregroundStyle(.white)
            VStack(alignment: .leading, spacing: 4) {
                Text(T("me.trust.title")).font(.system(.headline, design: .serif)).foregroundStyle(.white)
                Text(T("me.trust.body")).font(.subheadline).foregroundStyle(.white.opacity(0.9))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(P.fir, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private var languageBinding: Binding<String> {
        Binding(get: { language.isEmpty ? Recorder.preferredLanguage : language }, set: { language = $0 })
    }

    static let languages = ["de-DE", "de-AT", "de-CH", "en-GB", "en-US", "fr-FR", "es-ES", "it-IT",
                            "pt-PT", "nl-NL", "pl-PL", "tr-TR"]

    static func languageName(_ code: String) -> String {
        AppLanguageChoice.locale.localizedString(forIdentifier: code) ?? code
    }

    static func isOnDevice(_ code: String) -> Bool {
        SFSpeechRecognizer(locale: Locale(identifier: code))?.supportsOnDeviceRecognition ?? false
    }

    private func deleteAll() {
        onBeforeDeleteAll()
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            reallyDeleteAll()
        }
    }

    private func reallyDeleteAll() {
        try? context.delete(model: Conversation.self)
        try? context.delete(model: Folder.self)
        try? context.save()
        Storage.deleteAll()
        bytes = 0
        UserDefaults.standard.removeObject(forKey: "wortlaut.firstOfferShown")
    }
}

/// Datenblatt: was gespeichert und was übertragen wird (Pflicht nach Projekt-Regel).
struct DataSheetView: View {
    var body: some View {
        List {
            Section(T("data.stored")) {
                Text(T("data.stored.audio"))
                Text(T("data.stored.text"))
                Text(T("data.stored.settings"))
            }
            Section(T("data.sent")) {
                Text(T("data.sent.nothing"))
            }
            Section(T("data.speech")) {
                Text(T("data.speech.body"))
            }
            Section(T("data.share")) {
                Text(T("data.share.body"))
            }
        }
        .navigationTitle(T("me.datasheet"))
    }
}
