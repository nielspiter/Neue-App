import SwiftUI
import PhotoCore

/// Die drei Bereiche im Menü unten.
enum MainTab: String, CaseIterable, Identifiable {
    case ask, scam, notes
    var id: String { rawValue }

    /// Wort im Menü unten (kurz, eine Zeile).
    var title: String {
        switch self {
        case .ask: return T("tab.ask")
        case .scam: return T("tab.scam")
        case .notes: return T("tab.notes")
        }
    }

    /// Feines Linien-Symbol über dem Wort (SF Symbols, einheitliche Strichstärke).
    var symbol: String {
        switch self {
        case .ask: return "bubble.left"
        case .scam: return "checkmark.shield"
        case .notes: return "doc.text"
        }
    }

    /// Überschrift in der Kopfzeile (darf länger sein als das Menüwort).
    var headerTitle: String {
        switch self {
        case .ask: return T("app.name")
        case .scam: return T("scam.title")
        case .notes: return T("notes.title")
        }
    }
}

/// Hauptbereich: Kopfzeile mit „Profil“ oben rechts, Inhalt, Menü unten mit drei Wörtern.
/// Eigenes Menü statt `TabShell`, weil die Reiter dort bei den größten Schriftgrößen nur noch Symbole zeigen
/// (Zielgruppe ab 60 nutzt genau diese Größen; Wunsch an den Kern in APP.md).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @Environment(Reader.self) private var reader
    @AppStorage(AppLanguageChoice.storageKey) private var language = AppLanguageChoice.system.rawValue
    @State private var tab: MainTab = .ask

    var body: some View {
        @Bindable var asker = asker
        NavigationStack(path: $asker.path) {
            VStack(spacing: 0) {
                header
                Group {
                    switch tab {
                    case .ask: AskView(onShowScam: { tab = .scam })
                    case .scam: ScamView()
                    case .notes: NotesView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                // Sprache sofort umschalten: Inhalt neu zeichnen, Menü und geöffnete Seiten bleiben.
                .id(language)
                BottomMenu(selection: $tab)
                    .id(language)
            }
            .background(Look.paper.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .note(let id): NoteScreen(noteID: id)
                case .profile: ProfileView()
                }
            }
        }
        .tint(Look.accent)
        .sheet(isPresented: $asker.showsConsent) {
            ConsentSheet(
                onAgree: { asker.consentGiven(core: core, store: store) },
                onDecline: { asker.consentDeclined() }
            )
            .interactiveDismissDisabled()
        }
        .onChange(of: language) { _, _ in
            core.paywall = AppRecipe.makePaywall()
        }
        .onChange(of: asker.path) { _, path in
            if path.isEmpty { reader.stop() }
            asker.clearNotices()
        }
        // Eine Fehlermeldung gehört zu der Seite, auf der sie entstanden ist.
        .onChange(of: tab) { _, _ in asker.clearNotices() }
        .reviewPrompt(core: core, isBusy: isBusy)
        .onChange(of: asker.openTab) { _, wanted in
            guard let wanted else { return }
            tab = wanted
            asker.openTab = nil
        }
        .onAppear {
            ScreenshotSupport.seedIfRequested(store: store)
            if let start = ScreenshotSupport.startTab { tab = start }
            if let mode = ScreenshotSupport.openNote, let zettel = store.latest(mode) {
                tab = mode == .scam ? .scam : .ask
                asker.path = [.note(zettel.id)]
            }
            if ScreenshotSupport.opensProfile { asker.path = [.profile] }
            if ScreenshotSupport.showsConsent { asker.showsConsent = true }
        }
    }

    /// Apples Bewertungsfrage nie über einer offenen Antwort, während des Vorlesens oder einer laufenden Frage.
    private var isBusy: Bool {
        asker.isWorking || !asker.path.isEmpty || reader.state != .idle || asker.showsConsent
    }

    private var header: some View {
        HStack(alignment: .center, spacing: Look.tight) {
            Text(tab.headerTitle)
                .font(Look.headerTitle)
                .foregroundStyle(Look.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Look.tight)
            ProfileButton { asker.path = [.profile] }
        }
        .padding(.horizontal, Look.gutter)
        .padding(.top, Look.tight)
        .padding(.bottom, Look.tight)
    }
}

/// Knopf „Profil“ oben rechts: ein Wort, kein Symbol.
struct ProfileButton: View {
    let action: () -> Void

    init(action: @escaping () -> Void) {
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(T("profile.button"))
                .font(Look.bodyStrong)
                .foregroundStyle(Look.ink)
                .lineLimit(1)
                .padding(.horizontal, 12)
                .frame(minHeight: 48)
                .cardFrame()
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Menü unten: drei feine Symbole mit Wort, der gewählte Punkt in Smaragd.
/// Nie Symbole ohne Wort. Die Wörter wachsen nur bis „xxLarge“ mit, damit sie in einer Zeile bleiben;
/// bei größerer Schrift zeigt langes Drücken das Wort groß (Large Content Viewer).
struct BottomMenu: View {
    @Binding var selection: MainTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(MainTab.allCases) { tab in
                let isSelected = tab == selection
                Button {
                    selection = tab
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.symbol)
                            .font(.system(size: 22, weight: isSelected ? .semibold : .regular))
                            .accessibilityHidden(true)
                        Text(tab.title)
                            .font(Look.tab)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    }
                    .foregroundStyle(isSelected ? Look.accent : Look.mute)
                    .padding(.horizontal, 4)
                    .frame(maxWidth: .infinity, minHeight: 60)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.symbol) }
                .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .padding(.horizontal, 6)
        .overlay(alignment: .top) { Rectangle().fill(Look.rule).frame(height: Look.border) }
        .background(Look.paper.ignoresSafeArea(edges: .bottom))
    }
}

/// Kopfzeile von Unterseiten: „‹ Zurück“ als Wort, rechts wahlweise eine Überschrift in der Titelschrift.
struct BackBar: View {
    @Environment(\.dismiss) private var dismiss
    let title: String?

    init(title: String? = nil) {
        self.title = title
    }

    var body: some View {
        HStack(spacing: Look.tight) {
            Button {
                dismiss()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                        .font(Look.bodyStrong)
                        .accessibilityHidden(true)
                    Text(T("common.back"))
                        .font(Look.bodyStrong)
                }
                .foregroundStyle(Look.ink)
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Spacer(minLength: Look.tight)
            if let title {
                Text(title)
                    .font(Look.headerTitle)
                    .foregroundStyle(Look.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.trailing)
                    .accessibilityAddTraits(.isHeader)
            }
        }
        .padding(.horizontal, Look.gutter)
        .padding(.vertical, Look.tight)
    }
}

/// Fehler- oder Hinweiszeile mit Rahmen, links ausgerichtet.
struct NoticeLine: View {
    let text: String
    var color: Color = Look.caution

    var body: some View {
        Text(text)
            .font(Look.bodyStrong)
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
            .boxed(color: color)
    }
}
