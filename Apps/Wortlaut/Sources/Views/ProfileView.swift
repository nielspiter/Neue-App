import SwiftUI
import SwiftData
import Speech
import StoreKit
import PhotoCore

/// Ich nach Ich-Empfehlung (Variante 4): große Überschrift, Datenblatt wie ein Beleg („Übertragen: nichts“, Ort,
/// Speicher, Konto), darunter eine gruppierte Liste mit Sprache, Erkennung, Teilen, Einwilligungs-Hinweis, Abo und Rechtlichem.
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
    @State private var showDataSheet = false

    private typealias P = AppRecipe.Palette

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(T("me.title")).paperTitle()
                        .padding(.top, 8)
                        .listRowInsets(EdgeInsets(top: 4, leading: 4, bottom: 4, trailing: 4))
                    Button { showDataSheet = true } label: { dataSheetCard }
                        .buttonStyle(.plain)
                        .listRowInsets(EdgeInsets(top: 4, leading: 4, bottom: 4, trailing: 4))
                }
                .listRowSeparator(.hidden)
                .listRowBackground(P.paper)

                Section {
                    Picker(selection: $appLanguage) {
                        Text(T("me.appLanguage.system")).tag("")
                        ForEach(AppLanguageChoice.codes, id: \.self) { code in
                            Text(AppLanguageChoice.ownName(code)).tag(code)
                        }
                    } label: {
                        Label(T("me.appLanguage"), systemImage: "globe")
                    }
                    Picker(selection: languageBinding) {
                        ForEach(Self.languages, id: \.self) { code in
                            Text(Self.languageName(code)).tag(code)
                        }
                    } label: {
                        Label(T("me.language"), systemImage: "mic")
                    }
                    if !UserDefaults.standard.bool(forKey: "seedDemo"), !Self.isOnDevice(languageBinding.wrappedValue) {
                        Text(T("me.language.notOnDevice")).font(.footnote).foregroundStyle(P.brick)
                    }
                    NavigationLink {
                        ExportSettingsView(options: $options)
                    } label: {
                        LabeledContent {
                            Text(options.speakers ? T("me.export.speakersOn") : T("me.export.speakersOff"))
                        } label: {
                            Label(T("me.export"), systemImage: "square.and.arrow.up")
                        }
                    }
                    Toggle(isOn: $consentEachTime) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T("me.consent"))
                                Text(T("me.consent.sub")).font(.footnote).foregroundStyle(P.muted)
                            }
                        } icon: {
                            Image(systemName: "hand.raised")
                        }
                    }
                    .tint(P.brick)
                } footer: {
                    Text(T("me.consent.footer"))
                }
                .listRowBackground(P.card)
                .onChange(of: options) { _, value in value.save() }

                Section {
                    if core.purchases.hasAccess {
                        LabeledContent {
                            Text(T("me.plus.active"))
                        } label: {
                            Label(T("me.plus"), systemImage: "sparkles")
                        }
                        Button(T("me.manage")) { showManage = true }
                    } else {
                        Button { core.isPaywallPresented = true } label: {
                            HStack {
                                Label {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(T("me.plus")).foregroundStyle(P.ink)
                                        Text(T("me.free.sub", Allowance.freePerWeek)).font(.footnote).foregroundStyle(P.muted)
                                    }
                                } icon: {
                                    Image(systemName: "sparkles").foregroundStyle(P.ink)
                                }
                                Spacer()
                                Text(T("me.free") + " · " + T("me.try"))
                                    .font(.subheadline)
                                    .underline()
                                    .foregroundStyle(P.ink)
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
                    Button(T("me.privacy")) { openURL(core.config.legal.privacy) }
                    Button(T("me.terms")) { openURL(core.config.legal.terms) }
                    if let support = core.config.legal.support { Button(T("me.support")) { openURL(support) } }
                } footer: {
                    Text(T("me.footer", Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"))
                }
                .listRowBackground(P.card)

                // Gefährliche Aktion räumlich abgesetzt (Astra R3), mit Rückfrage.
                Section {
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Label(T("me.delete"), systemImage: "trash").foregroundStyle(P.danger)
                    }
                }
                .listRowBackground(P.card)
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(P.paper)
            .tint(P.ink)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $showDataSheet) { DataSheetView() }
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

    /// Datenblatt wie ein Beleg: dunkle Linie oben, vier Zeilen, gestrichelte Linie, „Es wird nichts übertragen.“
    private var dataSheetCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.shield").foregroundStyle(P.ink)
                Text(T("me.datasheet")).font(.headline).foregroundStyle(P.ink)
                Spacer(minLength: 8)
                Text(T("me.sheet.asOf")).font(.caption).foregroundStyle(P.muted)
                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(P.muted)
            }
            VStack(alignment: .leading, spacing: 6) {
                sheetRow(T("data.sent"), T("me.sheet.sent.value"), bold: true)
                sheetRow(T("me.sheet.stored"), T("me.sheet.stored.value"))
                sheetRow(T("me.sheet.place"), placeText)
                sheetRow(T("me.sheet.account"), T("me.sheet.account.value"))
            }
            .font(.subheadline)
            Rectangle()
                .fill(Color.clear)
                .frame(height: 1)
                .overlay(DashLine().stroke(P.line, style: StrokeStyle(lineWidth: 1.5, dash: [4, 3])))
            Label(T("me.trust.title"), systemImage: "lock")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(P.ink)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(P.card)
        .overlay(alignment: .top) { Rectangle().fill(P.ink).frame(height: 3) }
        .clipShape(RoundedRectangle(cornerRadius: AppRecipe.radius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: AppRecipe.radius, style: .continuous).stroke(P.line, lineWidth: 1))
        .accessibilityElement(children: .combine)
    }

    private func sheetRow(_ label: String, _ value: String, bold: Bool = false) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(label)
                .foregroundStyle(P.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(width: 100, alignment: .leading)
            Text(value)
                .fontWeight(bold ? .semibold : .regular)
                .foregroundStyle(P.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// „nur dieses iPhone · 4 Gespräche · 12 MB“.
    private var placeText: String {
        let count = conversations.count
        let countText = count == 1 ? T("folders.count.one") : T("folders.count", count)
        return T("me.sheet.place.value", countText, ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file))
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

/// Teilen-Einstellungen: Sprecher und Zeitmarken in Text, PDF und Untertiteln.
struct ExportSettingsView: View {
    @Binding var options: ExportOptions

    var body: some View {
        List {
            Section {
                Toggle(T("me.export.speakers"), isOn: $options.speakers)
                Toggle(T("me.export.timestamps"), isOn: $options.timestamps)
            }
            .listRowBackground(AppRecipe.Palette.card)
            .tint(AppRecipe.Palette.brick)
        }
        .scrollContentBackground(.hidden)
        .background(AppRecipe.Palette.paper)
        .navigationTitle(T("me.export"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Waagerechte Linie (für die gestrichelte Trennlinie im Datenblatt).
struct DashLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}
