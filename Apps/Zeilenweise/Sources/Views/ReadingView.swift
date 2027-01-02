import SwiftUI
import SwiftData
import AVFoundation
import PhotoCore

/// Welches unsichere Wort gerade im Wort-Detail offen ist.
struct WordFocus: Identifiable, Hashable {
    let line: ReadLine
    let word: UncertainWord
    var id: String { PageText.key(line, word) }
    static func == (a: WordFocus, b: WordFocus) -> Bool { a.id == b.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

/// Seiten, die sich über der Lesung öffnen.
enum ReadingRoute: Hashable {
    case word(WordFocus)
    case facts
}

/// Alles, was sich beim Rollen ändert, ohne dass die ganze Seite neu gezeichnet wird.
@MainActor
final class ReadingDesk {
    private var follow = ReadingFollow()
    var snapshot: ScrollSnapshot { follow.snapshot }
    /// Liegt im Inhalt des Rollbereichs; darüber findet sich die Rollfläche.
    weak var marker: UIView?
    /// Die Seite steht, alle Zeilen sind fertig.
    var isComplete: Bool { follow.isComplete }
    private var isScheduled = false

    private var scroll: UIScrollView? {
        var view = marker?.superview
        while let current = view, !(current is UIScrollView) { view = current.superview }
        return view as? UIScrollView
    }

    /// Neue Lage der Zeilen. Gerollt wird erst nach dem laufenden Bildaufbau; mittendrin nimmt SwiftUI die Verschiebung wieder zurück.
    /// Rückgabe: die Zeile, die jetzt oben steht, wenn der Nutzer gerollt hat.
    func update(_ new: ScrollSnapshot) -> String? {
        let isTouched = !follow.isComplete && !follow.isFree && (scroll.map { $0.isTracking || $0.isDecelerating } ?? false)
        let outcome = follow.update(new, isTouched: isTouched)
        if outcome.needsMove { schedule() }
        return outcome.line
    }

    private func schedule() {
        guard !isScheduled else { return }
        isScheduled = true
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.isScheduled = false
            self.adjust()
        }
    }

    /// Rückt die Seite nach.
    private func adjust() {
        guard let scroll else { follow.moved(by: 0); return }
        scroll.layoutIfNeeded()
        let inset = scroll.adjustedContentInset
        let from = scroll.contentOffset.y
        let y = follow.target(from: from, top: -inset.top, visible: scroll.bounds.height - inset.top - inset.bottom,
                              end: scroll.contentSize.height - scroll.bounds.height + inset.bottom)
        let isFar = abs(y - from) > 0.5
        follow.moved(by: isFar ? y - from : 0)
        if isFar { scroll.contentOffset = CGPoint(x: scroll.contentOffset.x, y: y) }
    }

    /// Zur gemerkten Zeile rollen und sie oben halten, bis alle Zeilen fertig sind. Mit VoiceOver nur einmal hinrollen, sonst zöge die
    /// Seite beim Weiterblättern zurück; Weiterblättern zählt dann sofort als Lesen.
    func hold(at id: String) {
        follow.hold(id)
        guard follow.held != nil else { return }
        adjust()
        if UIAccessibility.isVoiceOverRunning { follow.free(at: scroll.map { $0.contentOffset.y + $0.adjustedContentInset.top } ?? snapshot.offset) }
    }

    /// Die Seite beginnt oben: Es gibt nichts zu halten, jedes Rollen zählt sofort, auch solange unten noch Zeilen entstehen.
    func begin() { follow.free(at: snapshot.offset) }

    /// Fertig aufgebaut: prüfen, dass die gemerkte Zeile wirklich oben steht; ab jetzt zählt Rollen als Lesen.
    func complete() async {
        // Lange Seiten wachsen auf einem langsamen Gerät noch nach. Erst wenn die Lage fünfmal hintereinander gleich bleibt
        // (höchstens knapp vier Sekunden), ist die Seite wirklich fertig.
        var calm = 0
        for _ in 0..<60 where calm < 5 && !follow.isFree {
            let before = snapshot
            if let top = follow.heldTop, abs(top) > 1 { adjust() }
            try? await Task.sleep(for: .milliseconds(60))
            calm = snapshot == before ? calm + 1 : 0
        }
        follow.complete()
    }
}

private struct ScrollMarker: UIViewRepresentable {
    let desk: ReadingDesk

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        desk.marker = view
        return view
    }

    func updateUIView(_ view: UIView, context: Context) { desk.marker = view }
}

private struct ScrollKey: PreferenceKey {
    static let defaultValue = ScrollSnapshot()
    static func reduce(value: inout ScrollSnapshot, nextValue: () -> ScrollSnapshot) {
        let next = nextValue()
        if next.offset != 0 { value.offset = next.offset }
        value.frames += next.frames
    }
}

/// Eine gelesene Seite: Zeile für Zeile der Streifen aus dem Foto, darunter was er heißt. Für ein frisches Ergebnis, eine Seite aus der
/// Mappe und ein Beispiel.
struct ReadingView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.scenePhase) private var scenePhase
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    /// Neue Gestaltung (nur in Testversionen): Wort unter Wort, siehe `WordPage.swift`.
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    let reading: HandwritingReading
    let images: [UIImage]
    /// Kennung des Beispiels, sonst leer.
    let sampleID: String
    /// Gespeicherte Seite (Mappe) oder `nil`.
    let document: SavedDocument?
    let onClose: () -> Void
    /// Nur beim frischen Ergebnis: in die Mappe legen. Gibt die gespeicherte Seite zurück.
    var onSave: ((PageEdits) -> SavedDocument?)?
    var onRetake: (() -> Void)?
    /// Nur bei einer Seite aus der Mappe.
    var onPerson: (() -> Void)?
    var onDelete: (() -> Void)?
    /// Meldet dem Ablauf, ob beim Schließen etwas verloren ginge.
    var onSavedChange: (Bool) -> Void = { _ in }
    /// Jede Änderung an einer Seite, die noch nicht in der Mappe liegt (für den Entwurf).
    var onEdits: (PageEdits) -> Void = { _ in }

    @State private var page: PageText
    @State private var shown: ShownText
    @State private var desk: ReadingDesk
    @State private var path: [ReadingRoute] = []
    @State private var editing: ReadLine?
    @State private var strips: PageStrips?
    @State private var speaker = Speaker()
    @State private var share: ShareItem?
    @State private var showsPhoto = false
    @State private var saved: SavedDocument?
    @State private var copied = false
    @State private var isTranslating = false
    @State private var translating: Task<Void, Never>?
    @State private var problem: String?
    @State private var asksConsent = false
    /// Das Ablegen in der Mappe ist gescheitert (Speicher voll).
    @State private var saveFailed = false
    /// Eine Änderung an einer Seite der Mappe ließ sich nicht sichern.
    @State private var changeFailed = false
    @State private var pdfFailed = false
    /// „Zeile ändern“ öffnet sich, weil die Stelle eines Worts nicht eindeutig ist.
    @State private var editsUnclearWord = false
    /// Diese Zeile (oder ihr Satz) steht in voller Farbe da, die übrigen etwas zurückgenommen, alle gleich groß. Ein Tipp auf eine Zeile wechselt.
    @State private var active: String?
    /// In der Übersetzung steht eine Zeile manchmal in zwei Sätzen: dieser Block wurde angetippt.
    @State private var activeBlock: Int?
    /// So viele Zeilen sind schon aufgedeckt (nur ein frisches Ergebnis legt sie nacheinander hin).
    @State private var laidOut: Int
    /// Neue Gestaltung: die Handschrift je Zeile, in Wörter geteilt.
    @State private var pairs: [String: InkWordStore.Entry] = [:]
    /// Zeilen, deren Wörter gesucht sind (gefunden oder nicht) oder auf sich warten lassen: Sie stehen nie leer da.
    @State private var tried: Set<String> = []
    /// Vergrößerung der Handschrift, an der ersten geteilten Zeile bestimmt; danach bleibt sie.
    @State private var zoom: CGFloat?
    @State private var sight = WordSight()

    init(reading: HandwritingReading, images: [UIImage], sampleID: String = "", document: SavedDocument? = nil, target: String = TargetLanguage.current,
         onClose: @escaping () -> Void, onSave: ((PageEdits) -> SavedDocument?)? = nil, onRetake: (() -> Void)? = nil,
         onPerson: (() -> Void)? = nil, onDelete: (() -> Void)? = nil, onSavedChange: @escaping (Bool) -> Void = { _ in },
         edits: PageEdits? = nil, onEdits: @escaping (PageEdits) -> Void = { _ in }, desk: ReadingDesk? = nil) {
        self.reading = reading; self.images = images; self.sampleID = sampleID; self.document = document
        self.onClose = onClose; self.onSave = onSave; self.onRetake = onRetake; self.onPerson = onPerson; self.onDelete = onDelete
        self.onSavedChange = onSavedChange; self.onEdits = onEdits
        let page = PageText(reading, edits: document?.edits ?? edits ?? PageEdits(), baseLanguage: target)
        _desk = State(initialValue: desk ?? ReadingDesk())
        _page = State(initialValue: page)
        _shown = State(initialValue: ShownText.first(for: page, chosen: document?.shownLanguage))
        let start = document.flatMap { SavedDocument.current(in: reading.lines, page: $0.lastPage, line: $0.lastLine) }
        _active = State(initialValue: (start ?? reading.lines.first)?.id)
        let isStill = onSave == nil || ScreenshotSupport.isShot || UIAccessibility.isReduceMotionEnabled || UIAccessibility.isVoiceOverRunning
        _laidOut = State(initialValue: isStill ? .max : 0)
    }

    private var source: String { String(reading.sourceLanguage.prefix(2)).lowercased() }
    private var isSample: Bool { !sampleID.isEmpty }
    private var title: String { reading.title.isEmpty ? T("doc.untitled") : page.renamed(document?.title ?? reading.title) }

    /// Dieselbe Seite für „Namen und Daten“ und das Wort-Detail.
    private var pageSource: PageSource {
        PageSource(id: document.map { "doc-\($0.persistentModelID.hashValue)" } ?? (isSample ? "sample-\(sampleID)" : "fresh-\(reading.fingerprint)"),
                   title: title, page: page, sampleID: sampleID, document: document) { [images] in images }
    }

    var body: some View {
        NavigationStack(path: $path) {
            lesson
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: ReadingRoute.self) { route in
                    Group {
                        switch route {
                        case .facts:
                            FactsView(sources: [pageSource], onBack: back)
                        case .word(let item):
                            WordDetailView(source: pageSource, line: item.line, word: item.word, onBack: back,
                                           onChoose: { choose($0, line: item.line, word: item.word) }, onUndo: { undo(line: item.line, word: item.word) })
                        }
                    }
                    .toolbar(.hidden, for: .navigationBar)
                }
        }
        .sheet(item: $editing, onDismiss: { editsUnclearWord = false }) { line in
            LineEditView(line: line, page: page, language: shown.language ?? page.baseLanguage, photo: pagePhoto(line),
                         note: editsUnclearWord ? T("line.unclearWord") : nil) { edited in
                commit(edited)
            }
        }
        .sheet(item: $share) { item in
            ShareSheet(items: item.items) { ExportFolder.clear() }.ignoresSafeArea()
        }
        .alert(T("translation.consent.title", core.config.aiService.name), isPresented: $asksConsent) {
            Button(T("translation.consent.agree")) { core.giveAIConsent(); if let code = shown.language { startTranslation(code) } }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("translation.consent.text", core.config.aiService.name))
        }
        .background {
            // Zwei Hinweise an derselben Ansicht würden sich verdecken.
            Color.clear.alert(T("save.failed.title"), isPresented: $saveFailed) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("save.failed.text"))
            }
        }
        .changeAlert($changeFailed)
        .pdfAlert($pdfFailed)
        .fullScreenCover(isPresented: $showsPhoto) { OriginalPhotoView(images: images) }
        .onDisappear {
            speaker.stop()
            stopTranslation()
            if document != nil { try? context.save() }
        }
        .onChange(of: scenePhase) { _, phase in if phase != .active, document != nil { try? context.save() } }
    }

    private func back() { if !path.isEmpty { path.removeLast() } }

    @ViewBuilder private var lesson: some View {
        if isBold { boldLesson } else { classicLesson }
    }

    private var classicLesson: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    heading.padding(.horizontal, StyleMetrics.margin)
                    if shown == .original { rows } else { sentences }
                    extras.padding(.horizontal, StyleMetrics.margin)
                }
                .padding(.bottom, StyleMetrics.endPadding)
                .background { ScrollMarker(desk: desk) }
                .background {
                    GeometryReader { geo in
                        Color.clear.preference(key: ScrollKey.self, value: ScrollSnapshot(offset: -geo.frame(in: .named("reading")).minY))
                    }
                }
            }
            .coordinateSpace(name: "reading")
            .onPreferenceChange(ScrollKey.self) { snapshot in
                MainActor.assumeIsolated {
                    if let id = desk.update(snapshot) { remember(id) }
                }
            }
            .task { await open() }
        }
        .deskBackground()
        .safeAreaInset(edge: .bottom, spacing: 0) { actionBar }
    }

    /// Abschrift: Zeile für Zeile, wie sie auf dem Blatt steht.
    private var rows: some View {
        ForEach(Array(reading.lines.enumerated()), id: \.element.id) { index, line in
            if index == 0 || reading.lines[index - 1].page != line.page { pageLabel(line.page) }
            row(line)
                .opacity(index < laidOut ? 1 : 0)
                .offset(y: index < laidOut ? 0 : 14)
        }
    }

    /// Heutige Schreibweise und Übersetzung: Satz für Satz, darüber die Briefzeilen, in denen er steht.
    private var sentences: some View {
        let all = blocks
        let large = active.flatMap { largeBlock($0, in: all) }
        return ForEach(all) { block in
            if let page = newPage(block, in: all) { pageLabel(page) }
            sentence(block, isActive: block.id == large)
                .opacity(block.id < laidOut ? 1 : 0)
                .offset(y: block.id < laidOut ? 0 : 14)
        }
    }

    /// Seitenzahl, wenn mit diesem Block eine neue Seite beginnt.
    private func newPage(_ block: SentenceBlock, in all: [SentenceBlock]) -> Int? {
        guard let page = block.lines.first?.page else { return nil }
        guard block.id > 0 else { return page }
        return all[block.id - 1].lines.first?.page == page ? nil : page
    }

    @ViewBuilder private func pageLabel(_ number: Int) -> some View {
        if reading.pageCount > 1 {
            RuleLabel(text: T("reading.page", number, reading.pageCount))
                .padding(.horizontal, StyleMetrics.margin).padding(.top, 12).padding(.bottom, 10)
        }
    }

    private var blocks: [SentenceBlock] {
        let text = page
        guard let language = shown.language else {
            return Passage.blocks(of: reading.lines, translation: { text.modern($0) }, source: { text.modern($0) })
        }
        return Passage.blocks(of: reading.lines, translation: { text.line($0, language: language).translation }, source: { text.modern($0) })
    }

    /// Block mit der groß gezeigten Zeile: der angetippte, sonst der erste, in dem sie steht.
    private func largeBlock(_ id: String, in all: [SentenceBlock]) -> Int? {
        if let activeBlock, all.indices.contains(activeBlock), all[activeBlock].contains(id) { return activeBlock }
        return all.first { $0.contains(id) }?.id
    }

    /// Satzweise beginnt das Weiterlesen am Anfang des Satzes.
    private func openingID(_ line: ReadLine) -> String {
        guard shown != .original, !isWords else { return line.id }
        return blocks.first { $0.contains(line.id) }?.anchor?.id ?? line.id
    }

    private func pagePhoto(_ line: ReadLine) -> UIImage? {
        guard let pages = strips?.pages, pages.indices.contains(line.page - 1) else { return nil }
        return pages[line.page - 1]
    }

    // MARK: Öffnen

    private func open() async {
        // Nur beim ersten Erscheinen, nicht nach der Rückkehr vom Wort-Detail.
        guard strips == nil else { return }
        let cache = PageStrips(pages: images, name: pageSource.id)
        strips = cache
        document?.lastOpened = .now
        let start = document.flatMap { SavedDocument.current(in: reading.lines, page: $0.lastPage, line: $0.lastLine) }
        if let shot = ScreenshotSupport.translation, languages.contains(shot) { show(.translation(shot)) }
        if ScreenshotSupport.translation == "modern" { show(.modern) }
        // Zuerst die Zeilen, die gleich zu sehen sind, dann der Rest.
        // Satzweise beginnt der Block oft eine Zeile früher; auch sie gehört an den Anfang.
        var opening = start
        if let start, shown != .original, let block = blocks.first(where: { $0.contains(start.id) }) { opening = block.lines.first }
        let first = reading.lines.firstIndex { $0.id == opening?.id } ?? 0
        let before = Array(reading.lines[..<first].reversed())
        let order = Array(reading.lines[first...]) + before
        let text = page
        let prepared = Task { @MainActor in
            // Zeile für Zeile, damit die ersten sofort dastehen.
            for line in order {
                await pair(line, in: text)
                await cache.prepare([line], in: text)
                await cache.prepareInk(stripLines([line], in: text), in: text)
            }
        }
        layOut()
        try? await Task.sleep(for: .milliseconds(120))
        if let start, start.id != reading.lines.first?.id { desk.hold(at: openingID(start)) } else { desk.begin() }
        try? await Task.sleep(for: .milliseconds(200))
        openForScreenshot()
        await prepared.value
        // Einen Bildaufbau abwarten: Erst dann stehen die letzten Zeilen in ihrer endgültigen Höhe.
        try? await Task.sleep(for: .milliseconds(150))
        await desk.complete()
    }

    /// Frisches Ergebnis: Die Zeilen legen sich nacheinander hin, Streifen und Text zusammen.
    private func layOut() {
        guard laidOut == 0 else { return }
        Task { @MainActor in
            for index in reading.lines.indices.prefix(12) {
                withAnimation(.easeOut(duration: 0.35)) { laidOut = index + 1 }
                try? await Task.sleep(for: .milliseconds(60))
            }
            laidOut = .max
        }
    }

    private func openForScreenshot() {
        if ScreenshotSupport.opensWord, let line = reading.lines.first(where: { !$0.uncertainWords.isEmpty }), let word = line.uncertainWords.first {
            path = [.word(WordFocus(line: line, word: word))]
        }
        if ScreenshotSupport.opensFacts { path = [.facts] }
        if ScreenshotSupport.opensEditor { editing = reading.lines.first { !$0.uncertainWords.isEmpty } ?? reading.lines.first }
        if ScreenshotSupport.opensPhoto { showsPhoto = true }
        if ScreenshotSupport.showsLinePhoto { linesAsPhoto.wrappedValue = true }
    }

    /// Lesestand der gespeicherten Seite.
    private func remember(_ id: String) {
        guard let document = document ?? saved, document.lastLineID != id, let line = reading.lines.first(where: { $0.id == id }) else { return }
        document.lastPage = line.page
        document.lastLine = line.line
    }

    // MARK: Kopf

    /// Fest oben: schließen, Fassung wählen, teilen. Bei sehr großer Schrift steht die Auswahl in eigener Zeile.
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Button(action: onClose) { RoundSymbol(symbol: "xmark") }.buttonStyle(.plain).accessibilityLabel(T("common.close"))
                Spacer(minLength: 0)
                if !typeSize.isAccessibilitySize {
                    versionMenu
                    Spacer(minLength: 0)
                }
                if !images.isEmpty, !isBold { photoButton }
                shareMenu
            }
            if typeSize.isAccessibilitySize { versionMenu }
        }
        .padding(.horizontal, StyleMetrics.margin)
        .padding(.vertical, 6)
        .background(Ink.desk)
    }

    private func name(_ text: ShownText) -> String { text.name(of: page) }

    private var versionMenu: some View {
        Menu {
            ForEach([ShownText.modern, .original] + languages.map(ShownText.translation), id: \.self) { version in
                Button { show(version) } label: {
                    if version == shown { Label(name(version), systemImage: "checkmark") } else { Text(name(version)) }
                }
            }
        } label: {
            PillLabel(title: name(shown), selected: false, opens: true)
        }
        .accessibilityLabel(T("layer.choose"))
        .accessibilityValue(name(shown))
    }

    /// Das unveränderte Foto, einen Tipp entfernt.
    private var photoButton: some View {
        Button { showsPhoto = true } label: { RoundSymbol(symbol: "photo") }
            .buttonStyle(.plain)
            .accessibilityLabel(T("photo.original"))
    }

    private var shareMenu: some View {
        Menu {
            Button(speaker.isSpeaking ? T("action.stop") : T("action.read"), systemImage: speaker.isSpeaking ? "stop" : "speaker.wave.2") { speak() }
            Button(T("action.copy"), systemImage: "doc.on.doc") { copy() }
            Button(T("action.share"), systemImage: "square.and.arrow.up") { share = ShareItem(items: [plainText]) }
            Button(T("action.pdf"), systemImage: "doc.richtext") { Task { await sharePDF() } }
            if isBold, !images.isEmpty { Button(T("photo.original"), systemImage: "photo") { showsPhoto = true } }
        } label: {
            RoundSymbol(symbol: "square.and.arrow.up")
        }
        .accessibilityLabel(T("action.menu"))
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(page.signed(title)).font(Typo.screenTitle).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if !FactList.facts(of: page).isEmpty {
                Button { path = [.facts] } label: { ForwardLabel(title: T("folder.facts")) }.buttonStyle(.plain)
            }
            translationStatus
        }
        .padding(.top, 6)
        .padding(.bottom, 4)
    }

    /// Sprachen, die sich zeigen lassen. Ist das Übersetzen gelesener Seiten abgeschaltet, nur die schon vorhandenen Übersetzungen.
    private var languages: [String] { LineTranslator.languages(for: page) }

    /// Unter dem Titel: läuft, gescheitert, oder Übersetzungen, die noch zum alten Wortlaut gehören.
    @ViewBuilder private var translationStatus: some View {
        if isTranslating {
            HStack(spacing: 10) {
                ProgressView()
                Text(T("translation.running")).font(Typo.small).foregroundStyle(Ink.muted)
            }
            .padding(.top, 8)
        } else if let language = shown.language, LineTranslator.isSwitchedOn {
            let open = page.untranslated(in: language).count
            if problem != nil || open > 0 {
                VStack(alignment: .leading, spacing: 2) {
                    Text(problem ?? T("translation.outdated", open)).font(Typo.small).foregroundStyle(Ink.unsureText)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("translation.renew")) { startTranslation(language) }
                        .font(Typo.bold(15, .subheadline)).foregroundStyle(Ink.accentText).frame(minHeight: 44)
                }
                .padding(.top, 8)
            }
        }
    }

    // MARK: Zeilen

    /// Zeilen, deren Tinte gebraucht wird: alle, bei „Zeilen als Foto zeigen“ nur die mit unsicheren Wörtern, um sie dort zu markieren.
    private func inkLines(_ lines: [ReadLine], in text: PageText) -> [ReadLine] {
        text.edits.showsPhoto ? lines.filter { !text.openWords($0).isEmpty } : lines
    }

    /// Unsichere Wörter mit ihrer Lage im Streifen. Ist die Stelle nicht eindeutig, bleibt sie dort unmarkiert.
    private func spots(_ line: ReadLine) -> [BandSpot] {
        guard let strips else { return [] }
        return page.openWords(line).compactMap { word in
            guard let range = PageText.place(word, of: line, in: .original) else { return nil }
            let slots = Words.slots(of: range, in: line.original)
            return strips.place(of: slots, in: line).map { BandSpot(word: word, place: $0) }
        }
    }

    /// Zeile der Abschrift.
    private func row(_ line: ReadLine) -> some View {
        let now = page.line(line, language: page.baseLanguage)
        let ink = page.edits.showsPhoto ? nil : strips?.ink(of: line)
        return ReadingRow(line: line, text: page.original(line), marks: page.marks(line, .original),
                          words: page.openWords(line) + page.decidedWords(line), open: page.openWords(line),
                          isEdited: now.isEdited, cut: strips?.cut(of: line), ink: ink, isWaiting: isWaiting(line),
                          aspect: strips?.aspect(of: line, in: page) ?? 14, hasPhoto: strips?.hasPhoto(line) ?? true, isActive: line.id == active,
                          spots: spots(line), doubt: page.isDoubtful(line) ? PageText.doubtNote(line) : nil, onSelect: { select(line) },
                          onWord: { open($0, in: line) }, onEdit: { edit(line) })
            .background { frameReader(line.id) }
    }

    /// Die Tinte dieser Zeile ist noch nicht gerechnet.
    private func isWaiting(_ line: ReadLine) -> Bool {
        guard !page.edits.showsPhoto else { return false }
        return strips?.isWaiting(line) ?? true
    }

    /// Markierte Wörter der heutigen Schreibweise im Text des Satzes. In einer Übersetzung lassen sie sich nicht zuordnen.
    private func marks(in block: SentenceBlock) -> [LineMark] {
        guard shown == .modern else { return [] }
        let text = page
        let all = block.lines.flatMap { line -> [LineMark] in
            let own = block.marks(text.marks(line, .modern), of: line, text: text.modern(line))
            return own.map { LineMark(line: line, mark: $0) }
        }
        return all.sorted { $0.mark.range.lowerBound < $1.mark.range.lowerBound }
    }

    /// Meldet dem Lesestand, wo diese Zeile (oder der Satz, der mit ihr beginnt) steht.
    private func frameReader(_ id: String) -> some View {
        GeometryReader { geo in
            let frame = geo.frame(in: .named("reading"))
            Color.clear.preference(key: ScrollKey.self, value: ScrollSnapshot(frames: [LineFrame(id: id, top: frame.minY, bottom: frame.maxY)]))
        }
    }

    private func sentence(_ block: SentenceBlock, isActive: Bool) -> some View {
        let now = block.lines.map { page.line($0, language: shown.language ?? page.baseLanguage) }
        let isStale = shown.language != nil && now.contains(where: \.translationIsStale)
        let isNew = isBold && shown.language != nil && !page.edits.showsPhoto
        return SentenceRow(block: block, source: pageSource, language: shown.language, strips: strips, large: isActive ? active : nil, isModern: shown == .modern,
                           marks: marks(in: block), isStale: isStale, isEdited: now.contains(where: \.isEdited),
                           spots: Dictionary(block.lines.map { ($0.id, spots($0)) }, uniquingKeysWith: { one, _ in one }),
                           onSelect: { select($0, block: block.id) }, onWord: { open($0, in: $1) }, onEdit: { edit($0) },
                           place: isNew ? linePlace(block) : nil, pairs: pairs, zoom: zoom ?? 2,
                           isSearching: findsWords && !block.lines.allSatisfy { tried.contains($0.id) || pairs[$0.id] != nil })
            .background {
                if let anchor = block.anchor { frameReader(anchor.id) }
            }
            .background { if isNew { SightReader(ids: block.lines.map(\.id)) } }
    }

    /// „Zeile 2 bis 4 von 14“
    private func linePlace(_ block: SentenceBlock) -> String? {
        guard let first = block.lines.first, let last = block.lines.last else { return nil }
        return HomeView.place(from: first, to: last, in: reading.lines)
    }

    private func select(_ line: ReadLine, block: Int? = nil) {
        guard active != line.id || activeBlock != block else { return }
        Haptics.tick()
        active = line.id
        activeBlock = block
        if let target = document ?? saved { target.lastPage = line.page; target.lastLine = line.line }
    }

    private func edit(_ line: ReadLine) {
        Haptics.tap()
        editing = line
    }

    /// Wort-Detail öffnen. Ist nicht eindeutig, welche Stelle gemeint ist, berichtigt der Nutzer die Zeile selbst.
    private func open(_ word: UncertainWord, in line: ReadLine) {
        if page.layers(line, word).isEmpty {
            editsUnclearWord = true
            editing = line
        } else {
            path = [.word(WordFocus(line: line, word: word))]
        }
    }

    /// Unter den Zeilen: worum es geht, alte Begriffe, was man mit der Seite noch tun kann.
    private var extras: some View {
        VStack(alignment: .leading, spacing: 28) {
            if !reading.summary.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    RuleLabel(text: T("reading.summary"))
                    Text(page.signed(page.renamed(reading.summary))).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
                }
            }
            if !reading.terms.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    RuleLabel(text: T("reading.terms"))
                    ForEach(reading.terms) { term in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(term.term).font(Typo.bold(17)).foregroundStyle(Ink.text)
                            Text(term.meaning).font(Typo.body).foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                Text([reading.scriptName, reading.approximateYear].filter { !$0.isEmpty }.joined(separator: ", "))
                if !reading.note.isEmpty { Text(reading.note).fixedSize(horizontal: false, vertical: true) }
                Text(T("line.hint")).fixedSize(horizontal: false, vertical: true)
                Text(T("reading.honest")).fixedSize(horizontal: false, vertical: true)
            }
            .font(Typo.small).foregroundStyle(Ink.muted)
            tools
        }
        .padding(.top, 20)
    }

    private var tools: some View {
        VStack(spacing: 0) {
            Hairline()
            if isBold, !images.isEmpty { Button { showsPhoto = true } label: { ListRow(title: T("photo.original")) } }
            if !images.isEmpty {
                Toggle(isOn: linesAsPhoto) { Text(T("photo.strips.on")).font(Typo.body).foregroundStyle(Ink.text).multilineTextAlignment(.leading) }
                    .tint(Ink.accent)
                    // Der Schalter zeichnet etwas breiter, als er sich meldet: Platz bis zum Seitenrand.
                    .padding(.trailing, 6)
                    .frame(minHeight: 55)
                Hairline()
            }
            if let onRetake, saved == nil { Button(action: onRetake) { ListRow(title: T("reading.retake")) } }
            if let onPerson { Button(action: onPerson) { ListRow(title: T("doc.person"), value: document?.person ?? "") } }
            if let onDelete { Button(action: onDelete) { ListRow(title: T("doc.delete"), color: Ink.danger) { EmptyView() } } }
        }
        .buttonStyle(.plain)
    }

    // MARK: Neue Gestaltung: Wort unter Wort

    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    /// Wort unter Wort steht nur die heutige Schreibweise da. Übersetzung, Abschrift, „Zeilen als Foto zeigen“ und sehr große Schrift
    /// behalten den bisherigen Aufbau, ebenso jede einzelne Zeile, deren Wörter sich nicht sicher zuordnen lassen.
    private var isWords: Bool {
        isBold && shown == .modern && !page.edits.showsPhoto && !typeSize.isAccessibilitySize && !images.isEmpty
    }

    /// Die Wörter der Handschrift werden gebraucht: unter ihnen das heutige Wort, in der Übersetzung gleich groß unter dem Satz.
    private var findsWords: Bool {
        isBold && shown != .original && !page.edits.showsPhoto && !typeSize.isAccessibilitySize && !images.isEmpty
    }

    private var boldLesson: some View {
        VStack(spacing: 0) {
            header
            GeometryReader { geo in boldScroll(fold: geo.size.height) }
        }
        .deskBackground()
        .safeAreaInset(edge: .bottom, spacing: 0) { boldBar }
        .onChange(of: [isWords, findsWords]) { _, _ in
            let text = page
            Task {
                for line in reading.lines { await pair(line, in: text) }
                await strips?.prepareInk(stripLines(reading.lines, in: text), in: text)
            }
        }
    }

    private func boldScroll(fold: CGFloat) -> some View {
        ScrollView {
            Group {
                if isWords {
                    // Keine Reihe steht beim Öffnen halb hinter der Leiste.
                    FoldBlocks(fold: fold, luft: 8) {
                        boldHeading
                        wordRows
                        boldExtras
                    }
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        boldHeading
                        if typeSize.isAccessibilitySize {
                            VStack(alignment: .leading, spacing: 16) {
                                checkCard.dynamicTypeSize(...DynamicTypeSize.accessibility2)
                                honest
                            }
                            .padding(.horizontal, StyleMetrics.margin).padding(.vertical, 16)
                        }
                        if shown == .original { rows } else { sentences }
                        VStack(alignment: .leading, spacing: 28) { boldExtras }.padding(.top, 20)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, StyleMetrics.endPadding)
            .background { ScrollMarker(desk: desk) }
            .background {
                GeometryReader { geo in
                    let offset: CGFloat = -geo.frame(in: .named("reading")).minY
                    Color.clear.preference(key: ScrollKey.self, value: ScrollSnapshot(offset: offset))
                        .preference(key: SightKey.self, value: SightFrames(offset: offset))
                }
            }
        }
        .coordinateSpace(name: "reading")
        .overlay(alignment: .bottom) { if !typeSize.isAccessibilitySize { SightEdge(sight: sight) } }
        .onPreferenceChange(SightKey.self) { frames in
            MainActor.assumeIsolated { sight.update(frames, fold: fold, lines: reading.lines) }
        }
        .onPreferenceChange(ScrollKey.self) { snapshot in
            MainActor.assumeIsolated {
                if let id = desk.update(snapshot) { remember(id) }
            }
        }
        .task { await open() }
    }

    private var boldHeading: some View {
        VStack(alignment: .leading, spacing: 2) {
            // Eine Zeile, damit mehr vom Brief zu sehen ist.
            ViewThatFits(in: .horizontal) {
                Text(page.sureNote).font(Typo.bold(22, .title2)).fixedSize()
                Text(page.sureNote).font(Typo.bold(20, .title3)).fixedSize()
                Text(page.sureNote).font(Typo.bold(20, .title3)).fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(Ink.text)
            .accessibilityAddTraits(.isHeader)
            Text(caption).font(Typo.small.monospacedDigit()).foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
            translationStatus
        }
        .padding(.horizontal, StyleMetrics.margin)
        .padding(.top, 6)
    }

    /// „Fanny an Wilhelm, 1829“
    private var caption: String {
        let name = page.signed(title), year = reading.approximateYear
        return year.isEmpty || name.contains(year) ? name : "\(name), \(year)"
    }

    /// Reihen der Seite; jede ist ein eigener Block, damit keine angeschnitten wird.
    @ViewBuilder private var wordRows: some View {
        let limit = StyleMetrics.contentWidth
        let font = WordUnder.font()
        let items = WordFlow.items(page, pairs: pairs, zoom: zoom ?? 2, limit: limit) { WordUnder.width($0, font) }
        ForEach(items) { item in
            block(item, font: font, limit: limit).layoutValue(key: FoldGap.self, value: FoldGap(usual: 12, least: 4, most: 24))
        }
    }

    @ViewBuilder private func block(_ item: WordFlow.Item, font: UIFont, limit: CGFloat) -> some View {
        switch item {
        case .page(let number):
            pageLabel(number)
        case .strip(let line):
            wholeLine(line, limit: limit).modifier(LaidOut(isDown: isDown(line))).background { frameReader(line.id) }
                .background { SightReader(ids: [line.id]) }
        case .row(let row):
            WordUnder(row: row, font: font, limit: limit, onWord: { open($0, in: $1) }, onEdit: { edit($0) })
                .modifier(LaidOut(isDown: row.columns.first.map { isDown($0.line) } ?? true))
                .background { rowFrames(row) }
                .background { SightReader(ids: row.columns.map(\.line.id)) }
                .modifier(SpokenRow(row: row, page: page, onWord: { open($0, in: $1) }, onEdit: { edit($0) }))
        }
    }

    /// Schon hingelegt? (nur ein frisches Ergebnis legt die Zeilen nacheinander hin)
    private func isDown(_ line: ReadLine) -> Bool {
        laidOut == .max || (reading.lines.firstIndex { $0.id == line.id } ?? 0) < laidOut
    }

    /// Meldet dem Lesestand die Briefzeilen, die in dieser Reihe beginnen.
    private func rowFrames(_ row: WordFlow.Row) -> some View {
        let ids: [String] = row.columns.filter(\.startsLine).map(\.line.id)
        return GeometryReader { geo in
            let frame = geo.frame(in: .named("reading"))
            let frames: [LineFrame] = ids.map { LineFrame(id: $0, top: frame.minY, bottom: frame.maxY) }
            Color.clear.preference(key: ScrollKey.self, value: ScrollSnapshot(frames: frames))
        }
    }

    /// Eine Zeile, deren Wörter sich nicht sicher zuordnen lassen: die ganze Handschrift, darunter der ganze Text, mit ihrem Hinweis.
    @ViewBuilder private func wholeLine(_ line: ReadLine, limit: CGFloat) -> some View {
        if tried.contains(line.id) {
            let text = page.modern(line)
            let doubt: String? = page.isDoubtful(line) ? PageText.doubtNote(line) : nil
            VStack(alignment: .leading, spacing: 8) {
                if strips?.hasPhoto(line) ?? true {
                    LineStrip(cut: strips?.cut(of: line), aspect: strips?.aspect(of: line, in: page) ?? 14, ink: strips?.ink(of: line),
                              isWaiting: strips?.isWaiting(line) ?? true, isActive: true, spots: spots(line), onSpot: { open($0, in: line) })
                }
                VStack(alignment: .leading, spacing: 2) {
                    MarkedLineText(text: text, marks: page.marks(line, .modern), font: Font(WordUnder.fitting(text, limit: limit)), onWord: { open($0, in: line) })
                    if let doubt { Text(doubt).font(Typo.tiny).foregroundStyle(Ink.unsureText) }
                    if page.edits.lines[line.id] != nil { Text(T("line.edited")).font(Typo.tiny).foregroundStyle(Ink.muted) }
                }
                .padding(.horizontal, StyleMetrics.margin)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .onLongPressGesture(minimumDuration: 0.45) { edit(line) }
            .modifier(SpokenLines(lines: [line], text: Words.shown(text), page: page, onWord: { open($0, in: $1) }, onEdit: { edit($0) }))
        } else {
            Color.clear.frame(height: 110).accessibilityHidden(true)
        }
    }

    /// Sucht die Wörter einer Zeile in der Handschrift. Dauert es, steht sie bis dahin ganz da.
    private func pair(_ line: ReadLine, in text: PageText) async {
        guard findsWords, pairs[line.id] == nil, !tried.contains(line.id) else { return }
        guard let row = WordPairs.whole(line, in: text) else { tried.insert(line.id); return }
        let clock = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(700))
            if !Task.isCancelled { tried.insert(line.id) }
        }
        defer { clock.cancel() }
        let source = pageSource
        let made = await InkWordStore.whole(row, of: source)
        // Inzwischen verschoben: Das neuere Ergebnis gilt.
        guard !Task.isCancelled, page.position(line) == source.page.position(line) else { return }
        if let made {
            if zoom == nil {
                let font = WordUnder.font()
                zoom = WordFlow.zoom(made, row: row, limit: StyleMetrics.contentWidth) { WordUnder.width($0, font) }
            }
            pairs[line.id] = made
        }
        tried.insert(line.id)
    }

    /// Zeilen, die als ganzer Streifen dastehen und deshalb ihre freigestellte Tinte brauchen.
    private func stripLines(_ lines: [ReadLine], in text: PageText) -> [ReadLine] {
        let all = inkLines(lines, in: text)
        guard isWords else { return all }
        return all.filter { pairs[$0.id] == nil || WordPairs.whole($0, in: text) == nil }
    }

    /// Unter den Wörtern: alles, was die Seite sonst noch weiß und kann. Jeder Teil ist ein eigener Block.
    @ViewBuilder private var boldExtras: some View {
        if !FactList.facts(of: page).isEmpty {
            Button { path = [.facts] } label: { ForwardLabel(title: T("folder.facts")) }.buttonStyle(.plain).modifier(ExtraBlock())
        }
        if !reading.summary.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                RuleLabel(text: T("reading.summary"))
                Text(page.signed(page.renamed(reading.summary))).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            }
            .modifier(ExtraBlock())
        }
        if !reading.terms.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                RuleLabel(text: T("reading.terms"))
                ForEach(reading.terms) { term in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(term.term).font(Typo.bold(17)).foregroundStyle(Ink.text)
                        Text(term.meaning).font(Typo.body).foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .modifier(ExtraBlock())
        }
        VStack(alignment: .leading, spacing: 8) {
            Text([reading.scriptName, reading.approximateYear].filter { !$0.isEmpty }.joined(separator: ", "))
            if !reading.note.isEmpty { Text(reading.note).fixedSize(horizontal: false, vertical: true) }
            Text(T(isWords ? "reading.words.hint" : "line.hint")).fixedSize(horizontal: false, vertical: true)
        }
        .font(Typo.small).foregroundStyle(Ink.muted)
        .modifier(ExtraBlock())
        tools.modifier(ExtraBlock())
    }

    private var honest: some View {
        Text(T("reading.honest")).font(typeSize.isAccessibilitySize ? Typo.small : Typo.tiny).foregroundStyle(Ink.muted)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Fest unten: wo man gerade ist, das nächste unsichere Wort, der Hinweis, der Hauptknopf. Bei sehr großer Schrift stehen Wort und Hinweis oben in der Seite.
    private var boldBar: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !typeSize.isAccessibilitySize {
                if isWords || (shown.language != nil && !page.edits.showsPhoto) { SightRow(sight: sight) }
                checkCard
                honest
            }
            mainButton.dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        .padding(.horizontal, StyleMetrics.margin)
        .padding(.top, 4)
        .padding(.bottom, 8)
        .background(Ink.desk.ignoresSafeArea(edges: .bottom))
        // Abschrift: hohe Streifen laufen weich aus. Sonst endet die Seite an einer ganzen Zeile (`SightEdge`).
        .fadesContentAbove(always: shown == .original)
        .overlay(alignment: .top) { copiedNote }
    }

    @ViewBuilder private var checkCard: some View {
        let checks = PageCheck.all(in: page)
        if let next = checks.first {
            CheckCard(checks: checks, place: { HomeView.shortPlace(of: $0, in: reading.lines) }, onOpen: { check($0) }) { clip(next) }
        }
    }

    private func check(_ item: PageCheck) {
        if let word = item.word { open(word, in: item.line) } else { edit(item.line) }
    }

    /// Das Wort in der Handschrift; nur, wenn seine Stelle sicher ist.
    @ViewBuilder private func clip(_ item: PageCheck) -> some View {
        if let word = item.word, let range = PageText.place(word, of: item.line, in: .original) {
            let slots = Words.slots(of: range, in: item.line.original)
            if let piece = piece(slots, of: item.line) {
                let scale: CGFloat = min(26 / max(1, piece.height), 110 / max(1, piece.width))
                Image(uiImage: piece.image).renderingMode(.template).resizable().interpolation(.high).foregroundStyle(Ink.text)
                    .frame(width: piece.width * scale, height: piece.height * scale)
                    .accessibilityHidden(true)
            } else if strips?.place(of: slots, in: item.line) != nil {
                SourceClip(source: pageSource, line: item.line, slots: slots, maxHeight: 26).frame(maxWidth: 160)
            }
        }
    }

    private func piece(_ slots: Range<Int>, of line: ReadLine) -> InkPiece? {
        guard let entry = pairs[line.id], let pieces = entry.pieces, let index = entry.groups.firstIndex(of: slots), index < pieces.count else { return nil }
        return pieces[index]
    }

    // MARK: Leiste unten

    private var openWords: [(line: ReadLine, word: UncertainWord)] {
        reading.lines.flatMap { line in page.openWords(line).map { (line: line, word: $0) } }
    }

    private var actionBar: some View {
        let open = openWords
        let gaps = reading.lines.reduce(0) { $0 + Words.gaps(in: page.original($1)) }
        let lines = page.doubtfulLines
        // Nebeneinander nur, wenn beides ohne Umbruch passt; sonst untereinander mit genug Abstand zum Tippen.
        let button = mainButton
        return Group {
            if open.isEmpty && gaps == 0 && lines.isEmpty {
                button.frame(maxWidth: .infinity)
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 16) { doubts(open, gaps, lines).fixedSize(); Spacer(minLength: 0); button.fixedSize() }
                    VStack(alignment: .leading, spacing: 14) { doubts(open, gaps, lines); button.frame(maxWidth: .infinity) }
                }
            }
        }
        // Über der Schrift soll auch in größter Stufe noch die Seite zu sehen sein.
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.horizontal, StyleMetrics.margin)
        .padding(.vertical, 12)
        .background(Ink.desk.ignoresSafeArea(edges: .bottom))
        .fadesContentAbove(always: true)
        .overlay(alignment: .top) { copiedNote }
    }

    @ViewBuilder private var copiedNote: some View {
        if copied {
            Text(T("action.copied")).font(Typo.bold(15, .subheadline)).foregroundStyle(Ink.desk)
                .padding(.horizontal, 16).padding(.vertical, 10)
                .background(Ink.text, in: Capsule())
                .offset(y: -52)
                .transition(.opacity)
        }
    }

    /// „1 Wort prüfen“ führt zum nächsten offenen Wort, „2 Stellen unlesbar“ zur ersten Lücke, „1 Zeile prüfen“ zur
    /// ersten Zeile, die als Ganzes unsicher ist.
    private func doubts(_ open: [(line: ReadLine, word: UncertainWord)], _ gaps: Int, _ lines: [ReadLine]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if let next = open.first {
                doubt(open.count == 1 ? T("reading.unsure.one") : T("reading.unsure", open.count)) { self.open(next.word, in: next.line) }
            }
            if gaps > 0 {
                doubt(gaps == 1 ? T("reading.illegible.one") : T("reading.illegible", gaps)) {
                    if let line = reading.lines.first(where: { Words.gaps(in: page.original($0)) > 0 }) { edit(line) }
                }
            }
            if let line = lines.first {
                doubt(lines.count == 1 ? T("reading.doubtful.one") : T("reading.doubtful", lines.count)) { edit(line) }
            }
        }
    }

    private func doubt(_ text: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text).font(Typo.bold(16, .callout)).foregroundStyle(Ink.unsureText)
                .padding(.horizontal, 16)
                .frame(minHeight: 44)
                .background(Ink.unsure.opacity(0.16), in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder private var mainButton: some View {
        if onSave != nil && saved == nil {
            Button { save() } label: { wide(Text(T("action.save"))) }.buttonStyle(BlockButtonStyle(filled: true))
        } else if saved != nil {
            Button(action: onClose) { wide(Label(T("action.saved"), systemImage: "checkmark")) }
                .buttonStyle(BlockButtonStyle(filled: true))
                .accessibilityHint(T("common.close"))
        } else {
            Button { speak() } label: {
                wide(Label(speaker.isSpeaking ? T("action.stop") : T("action.read"), systemImage: speaker.isSpeaking ? "stop.fill" : "speaker.wave.2.fill"))
            }
            .buttonStyle(BlockButtonStyle(filled: true))
        }
    }

    /// Füllt die Breite, die der Knopf bekommt; nebeneinander genügt die eigene.
    private func wide<Content: View>(_ content: Content) -> some View { content.frame(maxWidth: .infinity) }

    // MARK: Handlungen

    /// Änderungen übernehmen und, wenn die Seite schon in der Mappe liegt, sofort sichern.
    private func commit(_ edited: PageText) {
        // Verschobener Ausschnitt: Die Wörter dieser Zeile werden neu gesucht.
        for line in reading.lines where page.position(line) != edited.position(line) {
            pairs[line.id] = nil
            tried.remove(line.id)
        }
        // Eine zurückgenommene Handänderung lässt sich wieder Wort für Wort zeigen.
        for line in reading.lines where pairs[line.id] == nil && page.edits.lines[line.id] != edited.edits.lines[line.id] { tried.remove(line.id) }
        page = edited
        problem = nil
        if let target = document ?? saved {
            target.apply(edited.edits)
            if !SavedDocument.keep(context) { reportUnsavedChange() }
        } else {
            onEdits(edited.edits)
        }
        Task {
            for line in reading.lines { await pair(line, in: edited) }
            await strips?.prepare(reading.lines, in: edited)
            await strips?.prepareInk(stripLines(reading.lines, in: edited), in: edited)
        }
    }

    /// Erst wenn „Zeile ändern“ ganz zu ist, kann iOS den Hinweis zeigen.
    private func reportUnsavedChange() {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(700))
            changeFailed = true
        }
    }

    private func choose(_ pick: String, line: ReadLine, word: UncertainWord) {
        var edited = page
        edited.choose(pick, line: line, word: word)
        commit(edited)
        badges.evaluate("word_decided", when: true)
    }

    private func undo(line: ReadLine, word: UncertainWord) {
        var edited = page
        edited.unchoose(line: line, word: word)
        commit(edited)
    }

    /// Ausschnitte aus dem Foto statt der freigestellten Tinte, je Seite gemerkt.
    private var linesAsPhoto: Binding<Bool> {
        Binding {
            page.edits.showsPhoto
        } set: { isOn in
            var edited = page
            edited.edits.showsPhoto = isOn
            commit(edited)
        }
    }

    private func show(_ version: ShownText) {
        stopTranslation()
        problem = nil
        activeBlock = nil
        shown = version
        if let target = document ?? saved { target.shownLanguage = version.language ?? ""; try? context.save() }
        guard let code = version.language, LineTranslator.isSwitchedOn else { return }
        // Andere Sprache als die der Lesung: gleich übersetzen. Nur Überholtes erneuert der Nutzer selbst.
        let open = page.untranslated(in: code)
        if open.count == reading.lines.filter({ !page.modern($0).isEmpty }).count, !open.isEmpty { startTranslation(code) }
    }

    private func stopTranslation() {
        translating?.cancel()
        isTranslating = false
    }

    /// Eine laufende Anfrage für eine andere Sprache wird abgelöst, nicht abgewartet.
    private func startTranslation(_ code: String) {
        stopTranslation()
        guard isSample || core.analysis.isDemo || core.hasAIConsent else { asksConsent = true; return }
        translating = Task { await translate(code) }
    }

    private func translate(_ code: String) async {
        let lines = page.untranslated(in: code).map { LineTranslator.Line(id: $0.id, text: page.modern($0)) }
        guard !lines.isEmpty else { isTranslating = false; problem = nil; return }
        isTranslating = true
        problem = nil
        // Abgelöst: Die neue Anfrage führt die Anzeige weiter.
        defer { if !Task.isCancelled { isTranslating = false } }
        do {
            let found = try await LineTranslator.translate(lines, from: source, to: code, client: core.analysis, isSample: isSample)
            guard !Task.isCancelled else { return }
            var edited = page
            edited.store(found, language: code)
            commit(edited)
        } catch is CancellationError {
            return
        } catch {
            if !Task.isCancelled, shown.language == code { problem = error.localizedDescription }
        }
    }

    private var activeLayers: PageText.Layers {
        PageText.Layers(original: shown == .original, modern: shown != .original, translation: shown.language != nil)
    }

    private var plainText: String {
        page.plainText(title: title, layers: activeLayers, language: shown.language ?? page.baseLanguage, footer: T("export.footer"))
    }

    private func copy() {
        UIPasteboard.general.string = plainText
        Haptics.success()
        AccessibilityNotification.Announcement(T("action.copied")).post()
        withAnimation { copied = true }
        Task { try? await Task.sleep(for: .seconds(2)); withAnimation { copied = false } }
    }

    private func speak() {
        if speaker.isSpeaking { speaker.stop(); return }
        // Vorgelesen wird, was dasteht: die Übersetzung in ihrer Sprache, sonst die heutige Schreibweise.
        let version = shown.language == nil ? ShownText.modern : shown
        let text = reading.lines.map { version.text($0, in: page).replacingOccurrences(of: "[...]", with: "…") }.joined(separator: "\n")
        speaker.speak(text, language: version.language ?? reading.sourceLanguage)
    }

    private func sharePDF() async {
        await strips?.prepare(reading.lines, in: page)
        await strips?.prepareInk(inkLines(reading.lines, in: page), in: page)
        if let url = PDFExport.make(page: page, title: title, strips: strips, layers: activeLayers, language: shown.language ?? page.baseLanguage) {
            share = ShareItem(items: [url])
        } else {
            pdfFailed = true
        }
    }

    private func save() {
        guard saved == nil, let onSave else { return }
        guard let document = onSave(page.edits) else { saveFailed = true; return }
        // Bleibt offen, solange der Nutzer keine Fassung gewählt hat.
        if shown != ShownText.first(for: page, chosen: nil) { document.shownLanguage = shown.language ?? "" }
        try? context.save()
        saved = document
        onSavedChange(true)
        Haptics.success()
    }
}

/// Eine Zeile: Streifen aus dem Foto, darunter, was er heißt. Antippen: hervorheben. Lange drücken: ändern.
struct ReadingRow: View {
    let line: ReadLine
    let text: String
    let marks: [WordMark]
    /// Unsichere und schon entschiedene Wörter; beide bleiben erreichbar.
    let words: [UncertainWord]
    let open: [UncertainWord]
    let isEdited: Bool
    let cut: LineCut?
    let ink: InkLine?
    let isWaiting: Bool
    let aspect: CGFloat
    let hasPhoto: Bool
    /// Die Zeile, die gerade gelesen wird: Handschrift in voller Farbe und große Druckschrift darunter.
    let isActive: Bool
    let spots: [BandSpot]
    /// Hinweis, wenn die Zeile als Ganzes unsicher gelesen ist.
    let doubt: String?
    let onSelect: () -> Void
    let onWord: (UncertainWord) -> Void
    let onEdit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: isActive ? 10 : 5) {
            if hasPhoto {
                LineStrip(cut: cut, aspect: aspect, ink: ink, isWaiting: isWaiting, isActive: isActive, spots: spots, onSpot: onWord)
            }
            VStack(alignment: .leading, spacing: 2) {
                if isActive {
                    MarkedLineText(text: text, marks: marks, font: Typo.medium(26, .title1), onWord: onWord)
                } else {
                    FittedLine(text: text, marks: marks, onWord: onWord)
                }
                if let doubt { Text(doubt).font(Typo.tiny).foregroundStyle(Ink.unsureText) }
                if isEdited { Text(T("line.edited")).font(Typo.tiny).foregroundStyle(Ink.muted) }
            }
            .padding(.horizontal, StyleMetrics.margin)
        }
        // Oben Luft: Rollt die Seite zu dieser Zeile, klebt die Handschrift nicht an der Kopfleiste.
        .padding(.top, StyleMetrics.rowTop)
        .padding(.bottom, isActive ? 20 : 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .onTapGesture(perform: onSelect)
        .onLongPressGesture(minimumDuration: 0.45, perform: onEdit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(isActive ? .isSelected : [])
        .accessibilityAction(named: T("line.edit")) { onEdit() }
        .accessibilityActions {
            ForEach(Array(words.enumerated()), id: \.offset) { _, word in Button(T("word.a11y.open", word.text)) { onWord(word) } }
        }
    }

    private var spoken: String {
        var parts = [T("reading.a11y.line", line.line, Words.shown(text))]
        if !open.isEmpty { parts.append(T("reading.a11y.unsure", open.map(\.text).joined(separator: ", "))) }
        if let doubt { parts.append(doubt) }
        return parts.joined(separator: " ")
    }
}

/// Ein markiertes Wort im Satz und die Briefzeile, in der es steht.
struct LineMark {
    let line: ReadLine
    let mark: WordMark
}

/// Ein Satz in heutiger Schreibweise oder Übersetzung: seine Briefzeilen, darunter der ganze Satz. Antippen hebt den
/// Satz hervor, langes Drücken ändert die Briefzeile unter dem Finger.
struct SentenceRow: View {
    let block: SentenceBlock
    let source: PageSource
    /// Sprache der gezeigten Übersetzung; `nil` bei heutiger Schreibweise.
    let language: String?
    let strips: PageStrips?
    /// Gewählte Zeile, wenn sie in diesem Block steht; dann ist der ganze Satz hervorgehoben.
    let large: String?
    /// Heutige Schreibweise; nur dort stehen die Wörter in derselben Reihenfolge wie im Original.
    let isModern: Bool
    let marks: [LineMark]
    let isStale: Bool
    let isEdited: Bool
    let spots: [String: [BandSpot]]
    let onSelect: (ReadLine) -> Void
    let onWord: (UncertainWord, ReadLine) -> Void
    let onEdit: (ReadLine) -> Void
    /// Neue Gestaltung, Übersetzung: Zuerst steht der Satz da, darunter, aus welchen Briefzeilen er kommt. Die Handschrift zeigt nur der
    /// gewählte Satz, kräftig und genau so weit, wie er reicht; bei den anderen holt sie ein Tipp. `nil`: bisheriger Aufbau.
    var place: String? = nil
    /// Die Handschrift in Wörter geteilt: So steht sie in der Übersetzung in derselben Größe wie über den heutigen Wörtern.
    var pairs: [String: InkWordStore.Entry] = [:]
    var zoom: CGFloat = 2
    /// Die Wörter werden noch gesucht: Bis dahin bleibt der Platz leer.
    var isSearching = false
    /// Wo der Text in der ersten Zeile beginnt und in der letzten endet (Anteil der Breite).
    @State private var start: CGFloat?
    @State private var end: CGFloat?
    /// Die beiden Stellen sind gesucht, ob gefunden oder nicht.
    @State private var isPlaced = false

    private var isActive: Bool { large != nil }
    private var page: PageText { source.page }
    private var hasPhoto: Bool { block.lines.first.map { strips?.hasPhoto($0) ?? true } ?? false }
    /// Zeile, der ein Tipp auf den Text gilt.
    private var main: ReadLine? { block.lines.first { $0.id == large } ?? block.anchor ?? block.lines.first }
    private var font: Font { block.lines.count > 1 ? Typo.medium(22, .title2) : Typo.medium(26, .title1) }

    var body: some View {
        VStack(alignment: .leading, spacing: isActive ? 12 : 8) {
            if hasPhoto, place == nil { picture }
            VStack(alignment: .leading, spacing: 2) {
                MarkedLineText(text: block.raw, marks: marks.map(\.mark), font: isActive ? font : place == nil ? Typo.body : Typo.medium(19, .title3),
                               onMark: marks.isEmpty ? nil : { onWord(marks[$0].mark.word, marks[$0].line) })
                    .background { if place != nil { SightReader(isSpan: true, line: textLine) } }
                ForEach(doubts, id: \.self) { Text($0).font(Typo.tiny).foregroundStyle(Ink.unsureText) }
                if isStale { Text(T("translation.stale")).font(Typo.tiny).foregroundStyle(Ink.unsureText) }
                if isEdited { Text(T("line.edited")).font(Typo.tiny).foregroundStyle(Ink.muted) }
            }
            .padding(.horizontal, StyleMetrics.margin)
            if let place {
                origin(place).padding(.horizontal, StyleMetrics.margin).background { SightReader(isSpan: true) }
                if hasPhoto, isActive { handwriting }
            }
        }
        .padding(.top, StyleMetrics.rowTop)
        .padding(.bottom, isActive ? 20 : 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .onTapGesture { if let main { onSelect(main) } }
        .onLongPressGesture(minimumDuration: 0.45) { if let main { onEdit(main) } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(isActive ? .isSelected : [])
        .accessibilityActions {
            ForEach(block.lines) { line in Button("\(T("line.edit")) \(line.line)") { onEdit(line) } }
            ForEach(words) { item in Button(T("word.a11y.open", item.word.text)) { onWord(item.word, item.line) } }
        }
    }

    /// „Zeile 2 bis 4 von 14“ und, solange die Handschrift nicht dasteht, der Weg zu ihr. Der Tipp gilt dem ganzen Satz.
    private func origin(_ place: String) -> some View {
        let lines = Text(place).font(Typo.small.monospacedDigit()).foregroundStyle(Ink.muted)
        let show = Text(T("reading.original.show")).font(Typo.medium(15, .subheadline)).foregroundStyle(Ink.accentText)
        return Group {
            if hasPhoto, !isActive {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) { lines.fixedSize(); show.fixedSize() }
                    VStack(alignment: .leading, spacing: 2) { lines; show }
                }
            } else {
                lines
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Übliche Höhe einer Textzeile dieses Satzes.
    private var textLine: CGFloat {
        let size: CGFloat = isActive ? (block.lines.count > 1 ? 22 : 26) : 19
        let style: UIFont.TextStyle = isActive ? (block.lines.count > 1 ? .title2 : .title1) : .title3
        let base = UIFont.systemFont(ofSize: size, weight: .medium)
        return UIFontMetrics(forTextStyle: style).scaledFont(for: base, maximumPointSize: Typo.largest(size)).lineHeight
    }

    /// Die Briefzeilen des gewählten Satzes, groß und auf Reihen umbrochen; ohne sicher gefundene Wörter die ganzen Zeilen.
    @ViewBuilder private var handwriting: some View {
        let limit: CGFloat = StyleMetrics.contentWidth
        if let rows = WordFlow.inkRows(shownLines, of: block, in: page, pairs: pairs, zoom: zoom, limit: limit) {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(rows) { row in
                    WordUnder(row: row, font: WordUnder.font(), limit: limit, isInkOnly: true, onWord: onWord, onEdit: onEdit)
                        .background { SightReader(isSpan: true) }
                }
            }
        } else if isSearching {
            Color.clear.frame(height: 130)
        } else {
            picture.background { SightReader(isSpan: true) }
        }
    }

    @ViewBuilder private var picture: some View {
        if !page.edits.showsPhoto {
            VStack(spacing: 0) {
                ForEach(shownLines) { line in strip(line) }
            }
            .task(id: block) { await findEnds() }
        } else {
            SourceBand(source: source, lines: block.lines, passage: block.passage, isPale: !isActive,
                       estimate: strips?.aspect(of: block.lines, in: page), spots: spots, onSpot: onWord, onLine: onSelect, onHold: onEdit)
        }
    }

    private func strip(_ line: ReadLine) -> some View {
        LineStrip(cut: strips?.cut(of: line), aspect: strips?.aspect(of: line, in: page) ?? 14, ink: strips?.ink(of: line),
                  isWaiting: strips?.isWaiting(line) ?? true, isActive: isActive, span: span(line), trims: place != nil,
                  spots: spots[line.id] ?? [], onSpot: { onWord($0, line) })
            .contentShape(Rectangle())
            .onTapGesture { onSelect(line) }
            .onLongPressGesture(minimumDuration: 0.45) { onEdit(line) }
    }

    /// Zeilen über dem Text. Teilt ein sehr langer Satz eine Zeile und lässt sich die Stelle im Original nicht bestimmen (Übersetzung),
    /// steht sie nur im Block darüber.
    private var shownLines: [ReadLine] {
        guard block.repeatsLine, block.start == nil, start == nil, isPlaced || !isModern else { return block.lines }
        return Array(block.lines.dropFirst())
    }

    /// Der Teil der ersten und letzten Zeile, der zum Text darunter gehört; `nil`: die ganze Zeile. Der Rest bleibt blass stehen.
    private func span(_ line: ReadLine) -> ClosedRange<CGFloat>? {
        var from: CGFloat = 0, to: CGFloat = 1
        if line.id == block.lines.first?.id { from = start ?? block.start.flatMap { CutStore.measured($0, in: source) } ?? 0 }
        if line.id == block.lines.last?.id { to = end ?? block.end.flatMap { CutStore.measured($0, in: source) } ?? 1 }
        guard from > 0 || to < 1, from < to else { return nil }
        return from...to
    }

    private func findEnds() async {
        var from: CGFloat?, to: CGFloat?
        if let spot = block.start { from = await CutStore.place(of: spot, in: source) }
        if let spot = block.end { to = await CutStore.place(of: spot, in: source) }
        if isModern, let cut = block.startCut { from = await CutStore.place(of: cut, in: source) }
        if isModern, let cut = block.endCut { to = await CutStore.place(of: cut, in: source) }
        guard !Task.isCancelled else { return }
        start = from
        end = to
        isPlaced = true
    }

    /// Was in diesem Satz unsicher ist. In der heutigen Schreibweise sind die Wörter selbst markiert; in einer Übersetzung stehen sie
    /// hier, mit demselben Zeichen wie in Kopie und PDF.
    private var doubts: [String] { page.doubtNotes(for: block.lines, language: language) }

    /// Unsichere und schon entschiedene Wörter; beide bleiben erreichbar.
    private var words: [WordFocus] {
        block.lines.flatMap { line in (page.openWords(line) + page.decidedWords(line)).map { WordFocus(line: line, word: $0) } }
    }

    private var spoken: String {
        var parts = [T("reading.a11y.line", block.lines.first?.line ?? 1, block.text)]
        let open = block.lines.flatMap { page.openWords($0).map(\.text) }
        if !open.isEmpty { parts.append(T("reading.a11y.unsure", open.joined(separator: ", "))) }
        parts += page.doubtNotes(for: block.lines.filter(page.isDoubtful), language: nil)
        return parts.joined(separator: " ")
    }
}

/// Vorlesen in der Sprache der Zeile (Latein fällt auf Deutsch zurück, wenn keine Stimme da ist).
@Observable
final class Speaker: NSObject, AVSpeechSynthesizerDelegate {
    private let synth = AVSpeechSynthesizer()
    private(set) var isSpeaking = false

    override init() {
        super.init()
        synth.delegate = self
    }

    func speak(_ text: String, language: String) {
        let utterance = AVSpeechUtterance(string: text)
        let code = String(language.prefix(2))
        utterance.voice = AVSpeechSynthesisVoice(language: code) ?? AVSpeechSynthesisVoice(language: "de-DE")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.9
        // Auch bei stummgeschaltetem iPhone hörbar: Der Nutzer hat „Vorlesen“ selbst angetippt.
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: .duckOthers)
        synth.speak(utterance)
        isSpeaking = true
    }

    /// Musik anderer Apps wieder laut stellen.
    private func ended() {
        guard !synth.isSpeaking else { return }
        isSpeaking = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    func stop() {
        guard isSpeaking else { return }
        synth.stopSpeaking(at: .immediate)
        isSpeaking = false
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in self.ended() }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in self.ended() }
    }
}

struct ShareItem: Identifiable {
    let id = UUID()
    let items: [Any]
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    /// Läuft, wenn geteilt oder abgebrochen wurde (Zwischendateien löschen).
    let onDone: () -> Void

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        controller.completionWithItemsHandler = { _, _, _, _ in onDone() }
        return controller
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

/// Zwischenablage für PDF-Dateien, die gerade geteilt werden. Wird nach dem Teilen, beim Start und bei „Daten löschen“ geleert.
enum ExportFolder {
    static var url: URL { FileManager.default.temporaryDirectory.appendingPathComponent("ManuLinea-Export", isDirectory: true) }

    static func clear() { try? FileManager.default.removeItem(at: url) }

    static func file(named name: String) -> URL? {
        guard (try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)) != nil else { return nil }
        return url.appendingPathComponent(name)
    }
}

/// PDF mit der Handschrift und den gewählten Ebenen (A4).
@MainActor
enum PDFExport {
    static func make(page text: PageText, title: String, strips: PageStrips?, layers: PageText.Layers, language: String) -> URL? {
        let page = CGRect(x: 0, y: 0, width: 595, height: 842)
        let margin: CGFloat = 48
        let width = page.width - 2 * margin
        let name = (title.isEmpty ? "ManuLinea" : title)
            .components(separatedBy: CharacterSet(charactersIn: "/\\:?*\"<>|")).joined(separator: "-")
            // Länger als 255 Bytes darf ein Dateiname nicht sein, sonst entsteht keine PDF.
            .prefix(60)
        guard let url = ExportFolder.file(named: "\(name).pdf") else { return nil }
        let titleFont = UIFont.systemFont(ofSize: 22, weight: .semibold)
        let bodyFont = UIFont.systemFont(ofSize: 13)
        let smallFont = UIFont.systemFont(ofSize: 10)
        let ink = UIColor(red: 0.106, green: 0.141, blue: 0.188, alpha: 1), muted = UIColor(red: 0.357, green: 0.4, blue: 0.451, alpha: 1)
        do {
            try UIGraphicsPDFRenderer(bounds: page).writePDF(to: url) { ctx in
                ctx.beginPage()
                var y = margin
                func draw(_ text: String, _ font: UIFont, _ color: UIColor) {
                    guard !text.isEmpty else { return }
                    let attributed = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: color])
                    let height = ceil(attributed.boundingRect(with: CGSize(width: width, height: .greatestFiniteMagnitude),
                                                             options: [.usesLineFragmentOrigin], context: nil).height)
                    if y + height > page.height - margin { ctx.beginPage(); y = margin }
                    attributed.draw(with: CGRect(x: margin, y: y, width: width, height: height), options: [.usesLineFragmentOrigin], context: nil)
                    y += height + 2
                }
                draw(title, titleFont, ink)
                y += 6
                for line in text.reading.lines {
                    let now = text.line(line, language: language)
                    let clean = text.edits.showsPhoto ? nil : strips?.ink(of: line)?.image.withTintColor(ink, renderingMode: .alwaysOriginal)
                    if let strip = clean ?? strips?.cut(of: line)?.image {
                        let h = min(46, width * strip.size.height / max(1, strip.size.width))
                        // Handschrift und ihre erste Textzeile bleiben zusammen auf einer Seite.
                        if y + h + 20 > page.height - margin { ctx.beginPage(); y = margin }
                        strip.draw(in: CGRect(x: margin, y: y, width: h * strip.size.width / max(1, strip.size.height), height: h))
                        y += h + 2
                    }
                    let number = text.number(of: line) + "  "
                    if layers.original { draw(number + text.written(line, .original), bodyFont, ink) }
                    if layers.modern { draw(number + text.written(line, .modern), bodyFont, ink) }
                    let translation = layers.translation ? text.writtenTranslation(line, language: language) : ""
                    if !translation.isEmpty { draw(translation, bodyFont, muted) }
                    y += 8
                }
                let summary = text.signed(text.renamed(text.reading.summary))
                if !summary.isEmpty { y += 6; draw(summary, bodyFont, ink) }
                y += 10
                if DoubtSign.isUsed(in: text.plainText(title: title, layers: layers, language: language, footer: "") + summary) {
                    draw(DoubtSign.legend, smallFont, muted)
                }
                draw(T("export.footer"), smallFont, muted)
            }
            return url
        } catch {
            return nil
        }
    }
}
