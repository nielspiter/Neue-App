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
}

/// Hauptbereich: Seite mit eigener Überschrift und „Profil“ oben rechts, Menü unten mit drei Wörtern.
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
                Group {
                    switch tab {
                    case .ask: AskView()
                    case .scam: ScamView()
                    case .notes: NotesView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                // Sprache sofort umschalten: Inhalt neu zeichnen, Menü und geöffnete Seiten bleiben.
                .id(language)
                // Gerade gelöscht: „Rückgängig“ bleibt stehen, bis es genutzt, geschlossen oder anderswo weitergemacht wird.
                if store.lastDeleted != nil, !asker.hidesMenu {
                    UndoBar()
                }
                if !asker.hidesMenu {
                    BottomMenu(selection: $tab)
                        .id(language)
                }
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
                onDecline: { asker.consentDeclined(core: core, store: store) }
            )
            .keepsTextSize()
            .interactiveDismissDisabled()
        }
        .onChange(of: language) { _, _ in
            core.paywall = AppRecipe.makePaywall()
        }
        .onChange(of: asker.path) { _, path in
            if path.isEmpty { reader.stop() } else { store.dropUndo() }
            asker.clearNotices()
        }
        // Eine Fehlermeldung gehört zu der Seite, auf der sie entstanden ist.
        .onChange(of: tab) { _, _ in
            asker.clearNotices()
            store.dropUndo()
        }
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
            if ScreenshotSupport.opensHarmless, let zettel = store.notes.first(where: { $0.mode == .scam && $0.note.verdict == .likelyHarmless }) {
                tab = .scam
                asker.path = [.note(zettel.id)]
            }
            if ScreenshotSupport.opensProfile { asker.path = [.profile] }
            if ScreenshotSupport.showsConsent { asker.showsConsent = true }
        }
        .task {
            // Bildschirmfoto „gelöscht“: erst löschen, wenn der Reiter schon gewechselt ist.
            guard ScreenshotSupport.showsDeleted else { return }
            try? await Task.sleep(nanoseconds: 500_000_000)
            if let first = store.notes.first { store.delete(id: first.id) }
        }
    }

    /// Apples Bewertungsfrage nie über einer offenen Antwort, während des Vorlesens oder einer laufenden Frage.
    private var isBusy: Bool {
        asker.isWorking || !asker.path.isEmpty || reader.state != .idle || asker.showsConsent
    }
}

/// Menü unten: drei Zeichen aus der Welt der Schnur mit Wort, der gewählte Punkt schwarz und kräftig.
/// Nie Zeichen ohne Wort. Bei den größten Schriften wachsen die Wörter auf 20 pt, damit sie in einer Zeile bleiben;
/// langes Drücken zeigt das Wort groß (Large Content Viewer).
struct BottomMenu: View {
    @Binding var selection: MainTab
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 0) {
            ForEach(MainTab.allCases) { tab in item(tab) }
        }
        .padding(.horizontal, 6)
        .overlay(alignment: .top) { Rectangle().fill(Look.rule).frame(height: Look.border) }
        .background(Look.paper, ignoresSafeAreaEdges: .bottom)
    }

    private func item(_ tab: MainTab) -> some View {
        let isSelected = tab == selection
        return Button {
            selection = tab
        } label: {
            VStack(spacing: 3) {
                TabGlyph(tab: tab)
                    .stroke(style: StrokeStyle(lineWidth: isSelected ? 2.5 : 2, lineCap: .round, lineJoin: .round))
                    .frame(width: 28, height: 28)
                    .accessibilityHidden(true)
                Text(tab.title)
                    .font(.system(size: typeSize.isAccessibilitySize ? 20 : 17, weight: isSelected ? .semibold : .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(isSelected ? Look.ink : Look.mute)
            .padding(.horizontal, 3)
            .frame(maxWidth: .infinity, minHeight: 62)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityShowsLargeContentViewer { Text(tab.title) }
        .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
    }
}

/// Über dem Menü: „Antwort gelöscht“ und „Rückgängig“. Läuft nicht von selbst ab; das Kreuz nimmt die Zeile weg.
struct UndoBar: View {
    @Environment(NoteStore.self) private var store

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                label.lineLimit(1)
                Spacer(minLength: 0)
                undoButton
                close
            }
            // Große Schrift, lange Sprache: Der Satz bekommt seine eigene Zeile.
            VStack(alignment: .leading, spacing: 0) {
                label.padding(.top, 8)
                HStack(spacing: 12) {
                    undoButton
                    Spacer(minLength: 0)
                    close
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.leading, Look.gutter)
        .padding(.trailing, 8)
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Look.card)
        .onAppear { AccessibilityNotification.Announcement(T("notes.deleted") + ". " + T("notes.undo")).post() }
    }

    private var label: some View {
        Text(T("notes.deleted"))
            .font(Look.body)
            .foregroundStyle(Look.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var undoButton: some View {
        Button {
            Haptics.tick()
            store.undoDelete()
        } label: {
            Text(T("notes.undo"))
                .font(Look.button)
                .foregroundStyle(Look.accentText)
                .fixedSize()
                .frame(minWidth: 44, minHeight: 48)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var close: some View {
        Button { store.dropUndo() } label: {
            Image(systemName: "xmark")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Look.mute)
                .frame(width: 44, height: 48)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
    }
}

/// Fehler- oder Hinweiszeile auf ruhiger Fläche. Rot nur, wenn wirklich Gefahr besteht.
struct NoticeLine: View {
    let text: String
    var color: Color = Look.ink

    var body: some View {
        Text(text)
            .font(Look.body)
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
            .boxed()
    }
}
