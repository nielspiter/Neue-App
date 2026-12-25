import SwiftUI
import SwiftData
import Speech
import StoreKit
import PhotoCore

/// Ich: große Überschrift, Datenblatt („Übertragen: nichts“, Ort, Speicher, Konto), darunter eine flache Liste mit Sprache, Erkennung, Teilen, Einwilligungs-Hinweis, Abo und Rechtlichem.
/// Eigene Seite statt `CoreSettingsView`, weil deren Datenschutz-Block von Fotos und einem KI-Dienst spricht
/// (Wunsch an den Kern in APP.md).
struct ProfileView: View {
    @Environment(\.openPlus) private var openPlus
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var conversations: [Conversation]
    @AppStorage("wortlaut.language") private var language = ""
    @AppStorage(AppLanguageChoice.storageKey) private var appLanguage = ""
    @AppStorage(ConsentNote.key) private var consentEachTime = true
    @State private var options = ExportOptions.saved
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var restoreMessage: String?
    @State private var bytes: Int64 = 0
    @State private var showDataSheet = false

    private typealias P = AppRecipe.Palette

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
            List {
                Section {
                    Text(T("me.title")).paperTitle()
                        .plainRow(top: 12, bottom: 12)
                    Button { showDataSheet = true } label: { dataSheetCard }
                        .buttonStyle(.plain)
                        .plainRow()
                }

                groupGap
                Section {
                    Picker(selection: $appLanguage) {
                        Text(T("me.appLanguage.system")).tag("")
                        ForEach(AppLanguageChoice.codes, id: \.self) { code in
                            Text(AppLanguageChoice.ownName(code)).tag(code)
                        }
                    } label: {
                        Label(T("me.appLanguage"), systemImage: "globe")
                    }
                    NavigationLink {
                        RecognitionLanguageView(selection: languageBinding)
                    } label: {
                        if typeSize >= .xxLarge {
                            VStack(alignment: .leading, spacing: 2) {
                                Label(T("me.language"), systemImage: "mic")
                                Text(Self.shortLanguageName(languageBinding.wrappedValue)).foregroundStyle(P.muted)
                            }
                        } else {
                            HStack(spacing: 8) {
                                Label(T("me.language"), systemImage: "mic")
                                Spacer(minLength: 0)
                                Text(Self.shortLanguageName(languageBinding.wrappedValue)).foregroundStyle(P.muted)
                                    .lineLimit(1).fixedSize()
                            }
                        }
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
                }
                .flatRows()
                .onChange(of: options) { _, value in value.save() }
                smallPrint(T("me.consent.footer"))

                Section {
                    if core.purchases.hasAccess {
                        LabeledContent {
                            Text(T("me.plus.active"))
                        } label: {
                            Label(T("me.plus"), systemImage: "infinity")
                        }
                        Button(T("me.manage")) { showManage = true }
                    } else {
                        Button(action: openPlus) {
                            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(spacing: 8))
                            layout {
                                Label {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(T("me.plus")).foregroundStyle(P.ink)
                                        Text(T("me.free.sub", Allowance.freePerWeek)).font(.footnote).foregroundStyle(P.muted)
                                    }
                                } icon: {
                                    Image(systemName: "infinity").foregroundStyle(P.ink)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                Text(T("me.free") + " · " + T("me.try"))
                                    .font(.subheadline)
                                    .underline()
                                    .foregroundStyle(P.ink)
                            }
                        }
                    }
                    Button(T("me.restore")) {
                        Task {
                            restoreMessage = PlusPlan.restoreMessage(await core.purchases.restorePurchases())
                        }
                    }
                }
                .flatRows()

                groupGap
                Section {
                    Button(T("me.privacy")) { openURL(core.config.legal.privacy) }
                    Button(T("me.terms")) { openURL(core.config.legal.terms) }
                    if let support = core.config.legal.support { Button(T("me.support")) { openURL(support) } }
                }
                .flatRows()
                smallPrint(T("me.footer", Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"))

                // Gefährliche Aktion räumlich abgesetzt (Astra R3), mit Rückfrage.
                Section {
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Label(T("me.delete"), systemImage: "trash").foregroundStyle(P.danger)
                    }
                    .accessibilityIdentifier("me.delete")
                    .id("end")
                }
                .flatRows()
            }
            // Nur für Bildschirmfotos: `-shotEnd YES` zeigt das Ende der Seite, `-shotSheet deleteAll` die Rückfrage.
            .task {
                let defaults = UserDefaults.standard
                guard defaults.bool(forKey: "shotEnd") || defaults.string(forKey: "shotSheet") == "deleteAll" else { return }
                try? await Task.sleep(for: .milliseconds(500))
                proxy.scrollTo("end", anchor: .bottom)
                if defaults.string(forKey: "shotSheet") == "deleteAll" { confirmDelete = true }
            }
            }
            .listStyle(.plain)
            .environment(\.defaultMinListRowHeight, 1)
            .scrollContentBackground(.hidden)
            .background(P.paper)
            .coversStatusBar()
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

    /// Abstand statt Kästen: Die Gruppen der Seite trennt nur Luft.
    private var groupGap: some View { Color.clear.frame(height: 26).accessibilityHidden(true).plainRow() }

    private func smallPrint(_ text: String) -> some View {
        Text(text).font(.footnote).foregroundStyle(P.muted)
            .fixedSize(horizontal: false, vertical: true)
            .plainRow(top: 10, bottom: 26)
    }

    /// Datenblatt: groß der wichtigste Satz, darunter kurze Zeilen.
    private var dataSheetCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("me.trust.title"))
                    .font(AppRecipe.Typo.gantari(24, .semibold, relativeTo: .title2))
                    .foregroundStyle(P.ink)
                    .keepsWordsWhole()
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(P.muted)
            }
            VStack(alignment: .leading, spacing: 8) {
                sheetRow(T("data.sent"), T("me.sheet.sent.value"), bold: true)
                sheetRow(T("me.sheet.stored"), T("me.sheet.stored.value"))
                sheetRow(T("me.sheet.size"), sizeText)
                sheetRow(T("me.sheet.account"), T("me.sheet.account.value"))
                sheetRow(T("me.sheet.backup"), T("me.sheet.backup.value"))
            }
            .font(.subheadline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private func sheetRow(_ label: String, _ value: String, bold: Bool = false) -> some View {
        // Bei großer Schrift steht der Wert unter dem Wort; nebeneinander würden beide zerbrechen.
        let stacks = typeSize >= .xxxLarge
        let layout = stacks ? AnyLayout(VStackLayout(alignment: .leading, spacing: 1)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 10))
        return layout {
            Text(label)
                .foregroundStyle(P.muted)
                .lineLimit(stacks ? nil : 1)
                .minimumScaleFactor(0.8)
                .frame(width: stacks ? nil : 100, alignment: .leading)
            Text(value)
                .fontWeight(bold ? .semibold : .regular)
                .foregroundStyle(P.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// „4 Gespräche · 12 MB“; ohne Tondateien nur die Anzahl.
    private var sizeText: String {
        let count = conversations.count
        let countText = count == 1 ? T("folders.count.one") : T("folders.count", count)
        return bytes > 0 ? countText + " · " + ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file) : countText
    }

    private var languageBinding: Binding<String> {
        Binding(get: { language.isEmpty ? Recorder.preferredLanguage : language }, set: { language = $0 })
    }

    static let languages = ["de-DE", "de-AT", "de-CH", "en-GB", "en-US", "fr-FR", "es-ES", "it-IT",
                            "pt-PT", "nl-NL", "pl-PL", "tr-TR"]

    static func languageName(_ code: String) -> String {
        AppLanguageChoice.locale.localizedString(forIdentifier: code) ?? code
    }

    /// Kurz für die Zeile unter „Ich“: „Deutsch“ (das Land steht in der Auswahl).
    static func shortLanguageName(_ code: String) -> String {
        AppLanguageChoice.locale.localizedString(forLanguageCode: String(code.prefix(2)))?.capitalized(with: AppLanguageChoice.locale) ?? code
    }

    static func isOnDevice(_ code: String) -> Bool {
        SFSpeechRecognizer(locale: Locale(identifier: code))?.supportsOnDeviceRecognition ?? false
    }

    /// Schließt erst alle offenen Abschriften, löscht dann wirklich alles und sagt, ob es gelungen ist.
    private func deleteAll() {
        NotificationCenter.default.post(name: Player.stopAll, object: nil)
        NotificationCenter.default.post(name: Removal.willDelete, object: nil)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            let done = Removal.deleteEverything(context: context)
            NotificationCenter.default.post(name: RecentSearches.didChange, object: nil)
            bytes = Storage.usedBytes()
            restoreMessage = done ? T("me.delete.done") : T("me.delete.failed")
        }
    }
}

/// Datenblatt: was gespeichert und was übertragen wird (Pflicht nach Projekt-Regel).
struct DataSheetView: View {
    private typealias P = AppRecipe.Palette

    var body: some View {
        List {
            block(T("data.stored"), [T("data.stored.audio"), T("data.stored.text"), T("data.stored.settings"), T("data.stored.count")])
            block(T("data.sent"), [T("data.sent.nothing")])
            block(T("data.backup"), [T("data.backup.body")])
            block(T("data.speech"), [T("data.speech.body")])
            block(T("data.share"), [T("data.share.body")])
        }
        .listStyle(.plain)
        .environment(\.defaultMinListRowHeight, 1)
        .scrollContentBackground(.hidden)
        .background(P.paper)
        .navigationTitle(T("me.datasheet"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(P.paper, for: .navigationBar)
    }

    /// Überschrift, darunter die Sätze mit Haarlinien dazwischen, wie auf den übrigen Seiten.
    @ViewBuilder
    private func block(_ title: String, _ lines: [String]) -> some View {
        Text(title).paperHeading()
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .plainRow(top: 22, bottom: 2)
        ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
            VStack(alignment: .leading, spacing: 0) {
                if index > 0 { Rectangle().fill(P.line).frame(height: 1) }
                Text(line).font(.body).foregroundStyle(P.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 10)
            }
            .plainRow()
        }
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

/// Sprache der Erkennung wählen. Kann das iPhone sie noch nicht ohne Internet, steht hier, wie sie geladen wird;
/// ab iOS 26 geht das direkt in der App (geladen wird nur das Sprachpaket von Apple, Ton wird nie gesendet).
struct RecognitionLanguageView: View {
    @Binding var selection: String
    @State private var pack = SpeechPack()

    private typealias P = AppRecipe.Palette

    var body: some View {
        List {
            if !pack.worksOffline || pack.isOffered || pack.state == .ready {
                Section {
                    if !pack.worksOffline {
                        Text(T("me.language.notOnDevice")).font(.subheadline).foregroundStyle(P.ink)
                    }
                    if pack.isOffered {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(T("pack.title")).font(.headline).foregroundStyle(P.ink)
                            Text(T("pack.body")).font(.subheadline).foregroundStyle(P.muted)
                            SpeechPackButton(pack: pack)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                    } else if pack.state == .ready {
                        Text(T("pack.done")).font(.subheadline).foregroundStyle(P.ink)
                    }
                }
                .listRowBackground(P.card)
            }
            Section {
                ForEach(ProfileView.languages, id: \.self) { code in
                    Button { selection = code } label: {
                        HStack {
                            Text(ProfileView.languageName(code)).foregroundStyle(P.ink)
                            Spacer()
                            if code == selection { Image(systemName: "checkmark").fontWeight(.semibold).foregroundStyle(P.brick) }
                        }
                    }
                    .accessibilityAddTraits(code == selection ? AccessibilityTraits.isSelected : AccessibilityTraits())
                }
            }
            .listRowBackground(P.card)
        }
        .scrollContentBackground(.hidden)
        .background(P.paper)
        .navigationTitle(T("me.language"))
        .navigationBarTitleDisplayMode(.inline)
        .task(id: selection) { await pack.check(selection) }
    }
}
