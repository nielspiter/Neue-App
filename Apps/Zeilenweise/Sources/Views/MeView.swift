import SwiftUI
import SwiftData
import PhotoCore

/// „Ich“: wie viele Seiten frei sind, Sprachen, Bildnachweise, Zustimmung, Rechtliches, Löschen. Preise stehen nur auf der Bezahlseite.
struct MeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @AppStorage(AppLang.key) private var appLanguage = AppLang.system
    @AppStorage(TargetLanguage.key) private var target = ""
    /// Bisherige oder neue Gestaltung (nur in Testversionen wählbar).
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var path: [Page] = []
    @State private var showsConsent = false
    @State private var asksToDelete = false
    @State private var deleteFailed = false
    let onLanguageChange: () -> Void

    private enum Page: Hashable { case credits, legal }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("tab.me")).font(Typo.screenTitle).foregroundStyle(Ink.text).padding(.bottom, 18)
                        .accessibilityAddTraits(.isHeader)
                    pages
                    languages.padding(.top, 22)
                    more.padding(.top, 18)
                    deletion.padding(.top, 10)
                    if LookVariant.isTestBuild { looks.padding(.top, 18) }
                }
                .buttonStyle(.plain)
                .padding(.horizontal, StyleMetrics.margin)
                .padding(.top, 14)
                .padding(.bottom, StyleMetrics.endPadding)
            }
            .deskBackground()
            .keepsClockClear()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Page.self) { page in
                switch page {
                case .credits:
                    CreditsView()
                case .legal:
                    CoreSettingsView(onDeleteAllData: { _ = deleteAll() }) { EmptyView() }
                        .navigationTitle(T("me.legal"))
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar(.visible, for: .navigationBar)
                        .task { if ScreenshotSupport.opensSettings { await ScreenshotSupport.scrollDown() } }
                }
            }
            .task {
                if ScreenshotSupport.opensSettings { path = [.legal] }
                if ScreenshotSupport.opensCredits { path = [.credits] }
            }
        }
        .changeAlert($deleteFailed)
    }

    // MARK: Seiten

    private var pages: some View {
        VStack(alignment: .leading, spacing: 0) {
            Group {
                if core.purchases.hasAccess {
                    let month = MonthlyPages.own
                    headline(T("me.pages.month", month.used, MonthlyPages.limit))
                    note(T("me.pages.rule", month.renewal.dayAndMonth))
                } else {
                    let left = core.gate.freeScansLeft
                    headline(left == 1 ? T("me.free.one") : T("me.free", left))
                    note(T("me.free.samples"))
                }
            }
            let pack = PackPages.own.left(of: core.gate.paidScansLeft)
            if pack > 0 {
                Text(pack == 1 ? T("me.pages.pack.one") : T("me.pages.pack", pack)).font(Typo.body).foregroundStyle(Ink.text).padding(.top, 10)
                if core.purchases.hasAccess { note(T("me.pages.pack.rule", MonthlyPages.limit)) }
            }
            if !core.purchases.hasAccess {
                Button { core.isPaywallPresented = true } label: { Text(T("me.offers")).frame(maxWidth: .infinity) }
                    .buttonStyle(BlockButtonStyle())
                    .padding(.top, 14)
            }
        }
    }

    private func headline(_ text: String) -> some View {
        Text(text).font(Typo.bold(28, .title1)).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
    }

    private func note(_ text: String) -> some View {
        Text(text).font(Typo.small).foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 4)
    }

    // MARK: Sprachen

    private var currentTarget: String { AppLang.codes.contains(target) ? target : TargetLanguage.current }

    private func name(_ code: String) -> String { code == "de" ? T("lang.de.modern") : AppLang.name(code) }

    private func pick(_ code: String) {
        AppLang.choose(code)
        appLanguage = code == AppLang.system ? AppLang.system : code
        onLanguageChange()
    }

    private var languages: some View {
        VStack(spacing: 0) {
            // Die gewählte Sprache steht sofort unter der alten Zeile.
            TargetSample(language: currentTarget).padding(.horizontal, -StyleMetrics.margin).padding(.bottom, 6)
            choice(T("me.target"), value: name(currentTarget)) {
                Section(T("me.target.hint")) {
                    ForEach(AppLang.codes, id: \.self) { code in
                        option(name(code), selected: code == currentTarget) { TargetLanguage.choose(code); target = code }
                    }
                }
            }
            choice(T("me.appLanguage"), value: appLanguage == AppLang.system ? T("lang.system") : AppLang.ownName(appLanguage)) {
                option(T("lang.system"), selected: appLanguage == AppLang.system) { pick(AppLang.system) }
                ForEach(AppLang.codes, id: \.self) { code in
                    option(AppLang.ownName(code), selected: code == appLanguage) { pick(code) }
                }
            }
        }
    }

    private func option(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) { if selected { Label(title, systemImage: "checkmark") } else { Text(title) } }
    }

    /// Zeile mit Beschriftung links und gewähltem Wert rechts; ein Tipp öffnet die Auswahl.
    private func choice<Options: View>(_ label: String, value: String, @ViewBuilder options: () -> Options) -> some View {
        Menu(content: options) {
            ListRow(title: label) {
                HStack(spacing: 8) {
                    Text(value).font(Typo.body)
                    Image(systemName: "chevron.up.chevron.down").font(Typo.bold(12)).accessibilityHidden(true)
                }
                .foregroundStyle(Ink.accentText)
            }
        }
        .accessibilityLabel(label)
        .accessibilityValue(value)
    }

    // MARK: Nachweise, Zustimmung, Rechtliches

    private var more: some View {
        VStack(spacing: 0) {
            Button { path = [.credits] } label: { ListRow(title: T("credits.title")) }
            Button { showsConsent = true } label: { ListRow(title: T("me.consent"), value: T(core.hasAIConsent ? "me.consent.given" : "me.consent.none")) }
                .confirmationDialog(T("me.consent"), isPresented: $showsConsent, titleVisibility: .visible) {
                    if core.hasAIConsent { Button(T("me.data.withdraw"), role: .destructive) { core.withdrawAIConsent() } }
                    Button(T("common.close"), role: .cancel) {}
                } message: {
                    Text(core.hasAIConsent ? T("me.data.text") : T("me.data.noConsent"))
                }
            Button { path = [.legal] } label: { ListRow(title: T("me.legal")) }
        }
    }

    // MARK: Gestaltung

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    private var looks: some View {
        let chosen = LookVariant(rawValue: lookRaw) ?? .classic
        return choice(T("look.title"), value: chosen.title) {
            ForEach(LookVariant.allCases) { look in
                option(look.title, selected: look == chosen) { lookRaw = look.rawValue }
            }
        }
    }

    // MARK: Löschen

    private var deletion: some View {
        VStack(alignment: .leading, spacing: 0) {
            deleteButton
            note(T("me.keep"))
        }
    }

    private var deleteButton: some View {
        Button { asksToDelete = true } label: {
            Text(T("me.delete")).font(Typo.body).foregroundStyle(Ink.danger).frame(minHeight: 44).contentShape(Rectangle())
        }
        .confirmationDialog(coreText("settings.delete.confirmTitle"), isPresented: $asksToDelete, titleVisibility: .visible) {
            Button(coreText("settings.delete.confirm"), role: .destructive) { if deleteAll() { core.resetOnboarding() } }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(coreText("settings.delete.message"))
        }
    }

    /// `false`: Es ging nicht, und der Hinweis sagt es.
    private func deleteAll() -> Bool {
        let done = AppData.deleteAll(context: context, badges: badges)
        deleteFailed = !done
        return done
    }
}

/// Herkunft der Beispielseiten. Die Lizenz CC BY verlangt, dass Urheber, Quelle und Änderung in der App stehen.
struct CreditsView: View {
    struct Credit: Identifiable {
        let id: String
        /// Urheber und Bestand, in jeder Sprache gleich.
        let source: String
        let license: String
        let link: String
    }

    static let credits = [
        Credit(id: "wilhelm",
               source: "Fanny Mendelssohn, 1829. Staatsbibliothek zu Berlin – PK, MA Depos. 3,5 (Mappe 2), Bl. 18r. Transkription: Kuhn, Schmidt-Hensel, „Fanny loves Wilhelm“ v1.0.",
               license: "Public Domain Mark 1.0; Transkription CC BY 4.0", link: "https://doi.org/10.5281/zenodo.15223355"),
        Credit(id: "aarau",
               source: "Alfred Escher, Korrespondenz, 1864. Staatsarchiv Zürich. ICDAR2017 READ: Sánchez, Romero, Toselli, Villegas, Vidal.",
               license: "CC BY 4.0", link: "https://doi.org/10.5281/zenodo.835489"),
        Credit(id: "humboldt",
               source: "Alexander von Humboldt, Kosmos-Vorlesung, 1827/28. Staatsbibliothek zu Berlin – PK, Ms. germ. qu. 2345, S. 259. Transkription: Deutsches Textarchiv.",
               license: "Public Domain Mark 1.0; Transkription CC BY 4.0", link: "https://www.deutschestextarchiv.de/nn_msgermqu2345_1827"),
        Credit(id: "greifswald",
               source: "Konzilsprotokoll, 1794/95. Universitätsarchiv Greifswald. Grüning, Leifert, Michael, Strauß, Weidemann, Labahn.",
               license: "CC BY 4.0", link: "https://doi.org/10.5281/zenodo.215383")
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                Text(T("credits.title")).font(Typo.screenTitle).foregroundStyle(Ink.text).accessibilityAddTraits(.isHeader)
                Text(T("credits.changes")).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
                let sources = Samples.sources()
                ForEach(Self.credits) { credit in
                    VStack(alignment: .leading, spacing: 4) {
                        if let source = sources.first(where: { $0.sampleID == credit.id }) {
                            if let line = source.firstLine {
                                SourceBand(source: source, lines: [line]).padding(.horizontal, -StyleMetrics.margin).padding(.bottom, 6)
                            }
                            Text(source.title).font(Typo.bold(20, .title3)).foregroundStyle(Ink.text)
                        }
                        Text(credit.source).font(Typo.small).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
                        Text(credit.license).font(Typo.small).foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
                        if let url = URL(string: credit.link) { link(credit.link.replacingOccurrences(of: "https://", with: ""), url) }
                    }
                }
                if let url = URL(string: "https://creativecommons.org/licenses/by/4.0/") { link("creativecommons.org/licenses/by/4.0", url) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, StyleMetrics.margin)
            .padding(.bottom, StyleMetrics.endPadding)
        }
        .deskBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }

    private func link(_ title: String, _ url: URL) -> some View {
        Link(destination: url) {
            Text(title).font(Typo.small).foregroundStyle(Ink.accentText).multilineTextAlignment(.leading)
                .frame(minHeight: 44, alignment: .leading).contentShape(Rectangle())
        }
    }
}

/// Alles, was die App selbst ablegt. Fragebogen, zwischengespeicherte Ergebnisse und Zustimmung löscht der Kern. Zähler und
/// App-Sprache bleiben; das steht in der Rückfrage.
@MainActor
enum AppData {
    /// `false`, wenn das iPhone die Seiten nicht löschen konnte: Dann ist alles noch da.
    @discardableResult
    static func deleteAll(context: ModelContext, badges: BadgeStore, defaults: UserDefaults = .standard,
                          saving: (ModelContext) throws -> Void = { try $0.save() }) -> Bool {
        guard let documents = try? context.fetch(FetchDescriptor<SavedDocument>()) else { return false }
        for document in documents { context.delete(document) }
        guard SavedDocument.keep(context, saving: saving) else {
            context.rollback()
            return false
        }
        badges.reset()
        defaults.removeObject(forKey: TargetLanguage.key)
        defaults.removeObject(forKey: LookVariant.storageKey)
        // Merker älterer Fassungen.
        defaults.removeObject(forKey: "zeilenweise.rulerUsed")
        CutStore.clear()
        ExportFolder.clear()
        DraftStore.clear()
        return true
    }
}
