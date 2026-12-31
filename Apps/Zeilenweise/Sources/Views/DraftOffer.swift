import PhotoCore
import SwiftData
import SwiftUI

/// Was die neue Gestaltung über einen Entwurf sagt. Alles aus dem Entwurf gerechnet, nichts behauptet.
struct DraftFacts {
    /// Offene unsichere Wörter der ganzen Seite.
    let openWords: Int
    /// Die ersten Zeilen des ersten Fotos; leer, wenn dieses Foto nicht gesichert werden konnte.
    let firstLines: [ReadLine]
    let lineCount: Int
    let year: String

    init(_ draft: PageDraft, limit: Int) {
        let page = PageText(draft.reading, edits: draft.edits, baseLanguage: draft.language)
        let lines: [ReadLine] = draft.reading.lines
        openWords = lines.reduce(0) { sum, line in sum + page.openWords(line).count }
        if let first = lines.first, first.page >= 1, draft.pages.count >= first.page {
            firstLines = Array(lines.prefix(while: { $0.page == first.page }).prefix(limit))
        } else {
            firstLines = []
        }
        lineCount = lines.count
        year = draft.reading.approximateYear
    }

    /// „1829, 14 Zeilen“
    @MainActor var caption: String {
        let count = lineCount == 1 ? T("draft.lines.one") : T("draft.lines", lineCount)
        return [year, count].filter { !$0.isEmpty }.joined(separator: ", ")
    }
}

/// Nach einem Neustart in der neuen Gestaltung (`LookVariant.bold`): die Seite, die noch nicht in der Mappe liegt, mit ihrer eigenen
/// Handschrift. Schließen heißt „später“, der Entwurf bleibt; verworfen wird nur nach einer Rückfrage.
struct DraftOfferScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    let draft: PageDraft
    let onSaved: () -> Void
    let onClose: () -> Void
    @State private var isReading = false
    @State private var asksToDiscard = false
    @State private var saveFailed = false

    var body: some View {
        if isReading {
            DraftScreen(draft: draft, onSaved: onSaved, onClose: onClose)
        } else {
            offer
        }
    }

    private var offer: some View {
        GeometryReader { geo in
            let facts = DraftFacts(draft, limit: geo.size.height < 700 ? 3 : 6)
            VStack(spacing: 0) {
                HStack {
                    Spacer(minLength: 0)
                    Button(action: onClose) { RoundSymbol(symbol: "xmark") }.buttonStyle(.plain).accessibilityLabel(T("common.close"))
                }
                .padding(.horizontal, StyleMetrics.margin)
                .padding(.vertical, 6)
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        content(facts)
                        // Bei sehr großer Schrift bleibt unten nur der Hauptknopf fest, sonst wäre für den Text kein Platz.
                        if typeSize.isAccessibilitySize { otherButtons.padding(.top, 24) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, StyleMetrics.endPadding)
                }
                .scrollBounceBehavior(.basedOnSize)
                buttons
            }
        }
        .deskBackground()
        .confirmationDialog(T("result.close.title"), isPresented: $asksToDiscard, titleVisibility: .visible) {
            Button(T("result.close.discard"), role: .destructive) { DraftStore.clear(); onClose() }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("result.close.text"))
        }
        // Ein zweiter Dialog an derselben Ansicht würde den ersten verdecken.
        .background {
            Color.clear.alert(T("save.failed.title"), isPresented: $saveFailed) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("save.failed.text"))
            }
        }
    }

    private func content(_ facts: DraftFacts) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("draft.offer.title")).font(Typo.screenTitle).foregroundStyle(Ink.text).accessibilityAddTraits(.isHeader)
                Text(T("draft.offer.sub")).font(Typo.body).foregroundStyle(Ink.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, StyleMetrics.margin)
            if !facts.firstLines.isEmpty {
                SourceBand(source: source, lines: facts.firstLines)
                    .accessibilityHidden(true)
                    .padding(.top, 20)
            }
            VStack(alignment: .leading, spacing: 4) {
                if !draft.reading.title.isEmpty {
                    Text(draft.reading.title).font(Typo.bold(20, .title3)).foregroundStyle(Ink.text)
                }
                Text(facts.caption).font(Typo.small).foregroundStyle(Ink.muted)
                if facts.openWords > 0 {
                    Text(facts.openWords == 1 ? T("reading.unsure.one") : T("reading.unsure", facts.openWords))
                        .font(Typo.small).foregroundStyle(Ink.unsureText)
                }
                if draft.missing > 0 {
                    Text(T("draft.missing")).font(Typo.small).foregroundStyle(Ink.text).padding(.top, 4)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, StyleMetrics.margin)
            .padding(.top, 20)
        }
    }

    private var buttons: some View {
        VStack(spacing: 8) {
            Button(action: save) { Text(T("action.save")).frame(maxWidth: .infinity) }.buttonStyle(BlockButtonStyle(filled: true))
                .padding(.horizontal, StyleMetrics.margin)
            if !typeSize.isAccessibilitySize { otherButtons }
        }
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(Ink.desk.ignoresSafeArea(edges: .bottom))
        .fadesContentAbove()
    }

    private var otherButtons: some View {
        VStack(spacing: 4) {
            Button { isReading = true } label: { Text(T("draft.open")).frame(maxWidth: .infinity) }.buttonStyle(BlockButtonStyle())
            Button { asksToDiscard = true } label: {
                Text(T("result.close.discard")).font(Typo.bold(17, .headline)).foregroundStyle(Ink.danger)
                    .frame(maxWidth: .infinity, minHeight: 48).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, StyleMetrics.margin)
    }

    private var source: PageSource {
        let pages: [Data] = draft.pages
        let page = PageText(draft.reading, edits: draft.edits, baseLanguage: draft.language)
        return PageSource(id: "draft-\(draft.id)", title: draft.reading.title, page: page) {
            pages.compactMap { UIImage(data: $0) }
        }
    }

    /// Wie in `DraftScreen`; der Entwurf selbst verschwindet erst, wenn die Seite wirklich in der Mappe liegt.
    private func save() {
        let document = SavedDocument(reading: draft.reading, pages: draft.pages, targetLanguage: draft.language, edits: draft.edits)
        guard document.file(in: context) else { saveFailed = true; return }
        document.celebrate(draft.edits, context: context, badges: badges, core: core)
        onSaved()
        onClose()
    }
}
