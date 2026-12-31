import SwiftUI
import SwiftData
import PhotoCore

/// „Lesen“: der Satz, an dem es weitergeht, groß und ganz, darüber seine Zeilen im Original. Darunter die nächsten zwei Zeilen als
/// Vorgeschmack. Beim ersten Besuch steht hier das mitgelieferte Beispiel, als solches benannt.
struct HomeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \SavedDocument.lastOpened, order: .reverse) private var documents: [SavedDocument]
    /// Bisherige oder neue Gestaltung (nur in Testversionen wählbar).
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    let onScan: () -> Void
    @State private var opened: SavedDocument?
    @State private var deleteFailed = false
    @State private var sample: PageSource?

    var body: some View {
        GeometryReader { geo in page(fold: geo.size.height) }
        .deskBackground()
        .keepsClockClear()
        .safeAreaInset(edge: .bottom, spacing: 0) { ScanBar(action: onScan) }
        .fullScreenCover(item: $opened) { DocumentScreen(document: $0, onDeleteFailed: { deleteFailed = true }) }
        .changeAlert($deleteFailed)
        .fullScreenCover(item: $sample) { SampleScreen(source: $0) }
        .task(id: documents.count) {
            guard ScreenshotSupport.opensPage, opened == nil,
                  let page = documents.first(where: { $0.sampleID == ScreenshotSupport.sampleToOpen }) ?? documents.first else { return }
            opened = page
        }
    }

    /// - Parameter fold: Höhe des sichtbaren Teils über dem Knopf.
    private func page(fold: CGFloat) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let source = current {
                    lesson(source, fold: fold)
                } else {
                    Text(T("doc.broken")).font(Typo.body).foregroundStyle(Ink.muted).padding(StyleMetrics.margin)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 14)
            .padding(.bottom, StyleMetrics.endPadding)
            .coordinateSpace(.named(BoldPassage<EmptyView>.space))
        }
    }

    /// Die zuletzt geöffnete Seite, sonst das erste Beispiel.
    private var current: PageSource? {
        documents.lazy.compactMap { PageSource($0) }.first ?? Samples.sources().first
    }

    private func lesson(_ source: PageSource, fold: CGFloat) -> some View {
        let lines = source.page.reading.lines
        let saved = source.saved
        let line = SavedDocument.current(in: lines, page: saved?.lastPage ?? 1, line: saved?.lastLine ?? 1)
        let passage = line.map { Passage.find(at: $0, in: lines) { source.shown.text($0, in: source.page) } }
        // iPhone SE und ähnlich niedrige Bildschirme.
        let isTight: Bool = fold < 560
        return VStack(alignment: .leading, spacing: 0) {
            Group {
                Text(source.page.signed(source.title)).font(Typo.screenTitle).foregroundStyle(Ink.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if !source.subtitle.isEmpty { Text(source.subtitle).font(Typo.small).foregroundStyle(Ink.muted).padding(.top, 2) }
            }
            .padding(.horizontal, StyleMetrics.margin)
            if let passage {
                if let rows = wordRows(passage, of: source) {
                    BoldPassage(source: source, passage: passage, rows: rows, fold: fold, isTight: isTight, onOpen: { open(source) }) { classic(passage, of: source) }
                        .padding(.top, isTight ? 10 : 20)
                } else {
                    classic(passage, of: source)
                }
            }
        }
    }

    /// Neue Gestaltung (`BoldPassage`): Wort für Wort unter der Handschrift. `nil` = bisheriger Aufbau: bei einer Übersetzung in eine andere
    /// Sprache, ungleicher Wortzahl, „Zeilen als Foto zeigen“ und sehr großer Schrift.
    private func wordRows(_ passage: Passage, of source: PageSource) -> [WordRow]? {
        guard LookVariant.shown(lookRaw) == .bold, !typeSize.isAccessibilitySize else { return nil }
        guard source.shown == .modern, !source.page.edits.showsPhoto else { return nil }
        return WordPairs.rows(of: passage, in: source.page)
    }

    /// Bisherige Gestaltung: die Zeilen des Satzes als Foto, darunter der ganze Satz.
    private func classic(_ passage: Passage, of source: PageSource) -> some View {
        let lines = source.page.reading.lines
        let shown = source.page.preview(passage.text, of: passage.window, language: source.shown.language)
        return VStack(alignment: .leading, spacing: 0) {
            SourceBand(source: source, lines: passage.window, passage: passage).padding(.top, typeSize.isAccessibilitySize ? 14 : 22)
            VStack(alignment: .leading, spacing: 0) {
                Text(Self.place(of: passage, in: lines)).font(Typo.small).foregroundStyle(Ink.muted)
                Text(shown.text).font(Typo.passage).foregroundStyle(Ink.text).lineSpacing(1)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 4)
                if !shown.note.isEmpty { note(shown.note) }
                Button { open(source) } label: { ForwardLabel(title: T("home.continue")) }.buttonStyle(.plain).padding(.top, 4)
            }
            .padding(.horizontal, StyleMetrics.margin)
            .padding(.top, 18)
            // In sehr großer Schrift füllt der Satz den Bildschirm; eine angeschnittene Zeile darunter hülfe niemandem.
            if !typeSize.isAccessibilitySize { next(after: passage, in: source).padding(.top, 26) }
        }
    }

    /// Die zwei Zeilen nach dem gezeigten Ausschnitt.
    private func next(after passage: Passage, in source: PageSource) -> some View {
        let lines = source.page.reading.lines.filter { $0.page == passage.line.page }
        let from = (lines.firstIndex { $0.id == passage.window.last?.id } ?? lines.count - 1) + 1
        return VStack(alignment: .leading, spacing: 16) {
            ForEach(lines.dropFirst(from).prefix(2)) { line in
                VStack(alignment: .leading, spacing: 8) {
                    SourceBand(source: source, lines: [line])
                    VStack(alignment: .leading, spacing: 2) {
                        let shown = source.page.preview(source.shown.text(line, in: source.page), of: [line], language: source.shown.language)
                        Text(T("line.number", line.line)).font(Typo.tiny).foregroundStyle(Ink.muted)
                        FittedLine(text: shown.text)
                        if !shown.note.isEmpty { note(shown.note) }
                    }
                    .padding(.horizontal, StyleMetrics.margin)
                }
            }
        }
    }

    private func note(_ text: String) -> some View {
        Text(text).font(Typo.tiny).foregroundStyle(Ink.unsureText).fixedSize(horizontal: false, vertical: true)
    }

    private func open(_ source: PageSource) {
        if let document = source.saved { opened = document } else { sample = source }
    }

    /// „Zeile 9 bis 11 von 14“: alle Zeilen, aus denen der Satz stammt.
    static func place(of passage: Passage, in lines: [ReadLine]) -> String {
        guard let first = passage.window.first, let last = passage.window.last, first.id != last.id else { return place(of: passage.line, in: lines) }
        return place(from: first, to: last, in: lines)
    }

    /// Dasselbe für zwei Zeilen einer Seite.
    static func place(from first: ReadLine, to last: ReadLine, in lines: [ReadLine]) -> String {
        guard first.id != last.id else { return place(of: first, in: lines) }
        let own = lines.filter { $0.page == first.page }
        let count = max(own.count, own.map(\.line).max() ?? 1)
        return (lines.map(\.page).max() ?? 1) > 1 ? T("lines.of.page", first.line, last.line, count, first.page) : T("lines.of", first.line, last.line, count)
    }

    /// „Zeile 8“, bei mehreren Seiten mit der Seite.
    static func shortPlace(of line: ReadLine, in lines: [ReadLine]) -> String {
        (lines.map(\.page).max() ?? 1) > 1 ? place(of: line, in: lines) : T("line.number", line.line)
    }

    /// „Zeile 10 von 14“, bei mehreren Seiten mit der Seite.
    static func place(of line: ReadLine, in lines: [ReadLine]) -> String {
        let own = lines.filter { $0.page == line.page }
        let count = max(own.count, own.map(\.line).max() ?? 1)
        return (lines.map(\.page).max() ?? 1) > 1 ? T("line.of.page", line.line, count, line.page) : T("line.of", line.line, count)
    }
}

/// Personen und ihre Seiten in der Mappe.
enum Folder {
    /// Personen nach Anzahl der Seiten, Seiten ohne Person am Ende.
    static func people(_ documents: [SavedDocument]) -> [String] {
        var counts: [String: Int] = [:]
        for document in documents { counts[name(of: document), default: 0] += 1 }
        let unnamed = T("folder.noPerson")
        return counts.keys.sorted { a, b in
            if (a == unnamed) != (b == unnamed) { return b == unnamed }
            return counts[a, default: 0] != counts[b, default: 0] ? counts[a, default: 0] > counts[b, default: 0] : a < b
        }
    }

    static func name(of document: SavedDocument) -> String {
        document.person.trimmingCharacters(in: .whitespaces).isEmpty ? T("folder.noPerson") : document.person
    }

    static func documents(of person: String, in documents: [SavedDocument]) -> [SavedDocument] {
        documents.filter { name(of: $0) == person }.sorted { $0.createdAt > $1.createdAt }
    }
}

/// Eine Seite aus der Mappe: Lesung zeilenweise, Person ändern, löschen.
struct DocumentScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Bindable var document: SavedDocument
    /// Beim Löschen ist diese Ansicht schon zu: Scheitert es, sagt es die Seite darunter.
    let onDeleteFailed: () -> Void
    @State private var renaming = false
    @State private var newPerson = ""
    @State private var confirmDelete = false
    @State private var changeFailed = false

    var body: some View {
        Group {
            if let reading = document.reading {
                ReadingView(reading: reading, images: document.images, sampleID: document.sampleID, document: document, target: document.targetLanguage,
                            onClose: { dismiss() }, onPerson: { newPerson = document.person; renaming = true }, onDelete: { confirmDelete = true })
            } else {
                broken
            }
        }
        .alert(T("doc.person"), isPresented: $renaming) {
            TextField(T("doc.person.placeholder"), text: $newPerson)
            Button(T("common.save")) {
                document.person = newPerson.trimmingCharacters(in: .whitespaces)
                if !SavedDocument.keep(context) { changeFailed = true }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("doc.person.hint"))
        }
        .changeAlert($changeFailed)
        .confirmationDialog(T("doc.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("doc.delete"), role: .destructive) {
                let page = document, store = context, report = onDeleteFailed
                dismiss()
                // Erst löschen, wenn die Ansicht zu ist: Sie liest bis dahin noch aus der Seite.
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(700))
                    if !page.remove(from: store) { report() }
                }
            }
        }
    }

    private var broken: some View {
        VStack(alignment: .leading, spacing: 20) {
            Button { dismiss() } label: { RoundSymbol(symbol: "xmark") }.buttonStyle(.plain).accessibilityLabel(T("common.close"))
            Text(T("doc.broken")).font(Typo.body).foregroundStyle(Ink.text)
            Button { confirmDelete = true } label: { Text(T("doc.delete")).frame(maxWidth: .infinity) }.buttonStyle(BlockButtonStyle())
            Spacer(minLength: 0)
        }
        .padding(StyleMetrics.margin)
        .frame(maxWidth: .infinity, alignment: .leading)
        .deskBackground()
    }
}

/// Ein mitgeliefertes Beispiel zum Ansehen, ohne Foto und ohne Eintrag in der Mappe.
struct SampleScreen: View {
    @Environment(\.dismiss) private var dismiss
    let source: PageSource

    var body: some View {
        ReadingView(reading: source.page.reading, images: source.images(), sampleID: source.sampleID, target: source.page.baseLanguage, onClose: { dismiss() })
    }
}
