import SwiftUI
import PhotoCore

/// Die drei Bereiche im Menü unten.
enum MainTab: String, CaseIterable, Identifiable {
    case ask, scam, notes
    var id: String { rawValue }

    var title: String {
        switch self {
        case .ask: return T("tab.ask")
        case .scam: return T("tab.scam")
        case .notes: return T("tab.notes")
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
                    case .ask: AskView(onShowNotes: { tab = .notes })
                    case .scam: ScamView()
                    case .notes: NotesView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                // Sprache sofort umschalten: Inhalt neu zeichnen, Menü und geöffnete Seiten bleiben.
                .id(language)
                BottomMenu(selection: $tab)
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

    private var header: some View {
        HStack(alignment: .firstTextBaseline, spacing: Look.tight) {
            Text(tab == .ask ? T("app.name") : tab.title)
                .font(Look.screenTitle)
                .foregroundStyle(Look.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Look.tight)
            Button {
                asker.path = [.profile]
            } label: {
                Text(T("profile.button"))
                    .font(Look.bodyStrong)
                    .foregroundStyle(Look.ink)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 48)
                    .overlay(RoundedRectangle(cornerRadius: Look.radius).stroke(Look.rule, lineWidth: Look.border))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, Look.gutter)
        .padding(.top, Look.tight)
        .padding(.bottom, Look.tight)
    }
}

/// Menü unten: drei gleich breite Felder mit Wort, das aktive Feld gefüllt. Keine Symbole ohne Wort.
struct BottomMenu: View {
    @Binding var selection: MainTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(MainTab.allCases) { tab in
                let isSelected = tab == selection
                Button {
                    selection = tab
                } label: {
                    Text(tab.title)
                        .font(Look.tab)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(isSelected ? Look.onAccent : Look.ink)
                        .frame(maxWidth: .infinity, minHeight: 64)
                        .padding(.horizontal, 4)
                        .background(isSelected ? Look.accent : Look.paper)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
                if tab != MainTab.allCases.last {
                    Rectangle().fill(Look.rule).frame(width: Look.border)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .overlay(alignment: .top) { Rectangle().fill(Look.rule).frame(height: Look.border) }
        .background(Look.paper.ignoresSafeArea(edges: .bottom))
    }
}

/// Kopfzeile von Unterseiten: „Zurück“ als Wort.
struct BackBar: View {
    @Environment(\.dismiss) private var dismiss
    var title: String?

    var body: some View {
        HStack(spacing: Look.tight) {
            Button {
                dismiss()
            } label: {
                Text(T("common.back"))
                    .font(Look.bodyStrong)
                    .foregroundStyle(Look.ink)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 48)
                    .overlay(RoundedRectangle(cornerRadius: Look.radius).stroke(Look.rule, lineWidth: Look.border))
            }
            .buttonStyle(.plain)
            if let title {
                Text(title)
                    .font(Look.sectionTitle)
                    .foregroundStyle(Look.ink)
                    .lineLimit(2)
                    .accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength: 0)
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
