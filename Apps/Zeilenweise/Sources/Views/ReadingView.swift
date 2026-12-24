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

/// Stand des Leselineals einer Zeile (0 = Handschrift, 1 = Druckschrift). Eigener Merker je Zeile, damit beim Streichen nur
/// diese Zeile neu gezeichnet wird.
@MainActor
@Observable
final class RulerState {
    var progress: Double = 0
    /// Das Lineal steht mitten in dieser Zeile (halb Druckschrift, halb Handschrift).
    var restsHalfway = false
}

/// Alles, was sich beim Rollen und Streichen ändert, ohne dass die ganze Seite neu gezeichnet wird.
@MainActor
final class ReadingDesk {
    private var rulers: [String: RulerState] = [:]
    var tracker = ReadingTracker()
    private(set) var snapshot = ScrollSnapshot()
    /// Liegt im Inhalt des Rollbereichs; darüber findet sich die Rollfläche.
    weak var marker: UIView?
    /// Alle Zeilen sind freigestellt, die Seite wächst nicht mehr.
    private(set) var isComplete = false
    /// Diese Zeile bleibt oben, solange die Zeilen noch wachsen und der Nutzer nicht selbst rollt.
    private var held: String?
    private var hasUserScrolled = false
    /// Um so viel ist der Inhalt über der Leseposition gewachsen, seit zuletzt nachgerückt wurde.
    private var pendingGrowth: CGFloat = 0
    private var isScheduled = false

    private var scroll: UIScrollView? {
        var view = marker?.superview
        while let current = view, !(current is UIScrollView) { view = current.superview }
        return view as? UIScrollView
    }

    /// Neue Lage der Zeilen. Wächst über der Leseposition etwas, rückt die Seite mit: Die Zeile unter dem Auge bleibt, wo sie ist.
    /// Gerollt wird erst nach dem laufenden Bildaufbau; mittendrin nimmt SwiftUI die Verschiebung wieder zurück.
    /// Rückgabe: die Zeile, die jetzt oben steht, wenn der Nutzer gerollt hat.
    func update(_ new: ScrollSnapshot) -> String? {
        let old = snapshot
        let growth = ScrollAnchor.growth(from: old, to: new)
        snapshot = new
        if !isComplete, !hasUserScrolled, let scroll, scroll.isTracking || scroll.isDecelerating {
            // Ab hier bestimmt der Nutzer, wo die Seite steht.
            hasUserScrolled = true
            held = nil
            tracker.settle(at: old.offset)
        }
        if held != nil {
            if let top = heldTop, abs(top) > 1 { schedule() }
            return nil
        }
        if growth != 0 {
            pendingGrowth += growth
            schedule()
        }
        guard pendingGrowth == 0, isComplete || hasUserScrolled else { return nil }
        return tracker.line(offset: new.offset, frames: new.frames)
    }

    private var heldTop: CGFloat? {
        guard let held else { return nil }
        return snapshot.frames.first { $0.id == held }?.top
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

    /// Rückt die Seite nach. Rückgabe: ob sich etwas bewegt hat.
    @discardableResult
    private func adjust() -> Bool {
        guard let scroll else { pendingGrowth = 0; return false }
        scroll.layoutIfNeeded()
        let isHolding = held != nil
        let delta = isHolding ? (heldTop ?? 0) : pendingGrowth
        pendingGrowth = 0
        let inset = scroll.adjustedContentInset
        let from = scroll.contentOffset.y
        // Solange die Zeilen wachsen, hinkt `contentSize` hinterher; dann zählt, wie weit die Zeilen wirklich reichen.
        let visible = scroll.bounds.height - inset.top - inset.bottom
        let linesEnd = from + (snapshot.frames.map(\.bottom).max() ?? 0) - visible
        let last = max(-inset.top, scroll.contentSize.height - scroll.bounds.height + inset.bottom, linesEnd)
        let y = max(-inset.top, min(last, from + delta))
        guard abs(y - from) > 0.5 else { return false }
        // Nachrücken ist kein Lesen: Der Messpunkt wandert mit.
        if !isHolding { tracker.shift(by: y - from) }
        scroll.contentOffset = CGPoint(x: scroll.contentOffset.x, y: y)
        return true
    }

    /// Zur gemerkten Zeile rollen und sie oben halten, bis alle Zeilen fertig sind. Mit VoiceOver nur einmal hinrollen,
    /// sonst zöge die Seite beim Weiterblättern zurück.
    func hold(at id: String) {
        guard !hasUserScrolled, !isComplete else { return }
        held = id
        adjust()
        if UIAccessibility.isVoiceOverRunning { held = nil }
    }

    /// Fertig freigestellt: prüfen, dass die gemerkte Zeile wirklich oben steht; ab jetzt zählt Rollen als Lesen.
    func complete() async {
        // Lange Seiten wachsen auf einem langsamen Gerät noch nach. Erst wenn die Lage fünfmal hintereinander gleich bleibt
        // (höchstens knapp vier Sekunden), ist die Seite wirklich fertig.
        var calm = 0
        for _ in 0..<60 where calm < 5 && !hasUserScrolled {
            let before = snapshot
            if let top = heldTop, abs(top) > 1 { adjust() }
            try? await Task.sleep(for: .milliseconds(60))
            calm = snapshot == before ? calm + 1 : 0
        }
        held = nil
        if !hasUserScrolled { tracker.settle(at: snapshot.offset) }
        isComplete = true
    }

    func ruler(_ id: String) -> RulerState {
        if let known = rulers[id] { return known }
        let new = RulerState()
        rulers[id] = new
        return new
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

/// Ergebnis zeilenweise: Handschrift freigestellt, darüber das Leselineal. Übersetzung nur auf Wunsch.
/// Wird für ein frisches Ergebnis und für eine Seite aus der Mappe benutzt.
struct ReadingView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.scenePhase) private var scenePhase
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @AppStorage("zeilenweise.rulerUsed") private var knowsRuler = false

    let reading: HandwritingReading
    let images: [UIImage]
    let isDemo: Bool
    /// Gespeicherte Seite (Mappe) oder `nil` für ein frisches Ergebnis.
    let document: SavedDocument?
    /// Nur beim frischen Ergebnis: in die Mappe legen. Gibt die gespeicherte Seite zurück.
    var onSave: ((PageEdits) -> SavedDocument?)?
    var onRetake: (() -> Void)?
    /// Nur beim frischen Ergebnis: schließen, wenn die Seite gesichert ist.
    var onDone: (() -> Void)?
    /// Meldet dem Ablauf, ob beim Schließen etwas verloren ginge.
    var onSavedChange: (Bool) -> Void = { _ in }

    @State private var page: PageText
    /// Gezeigte Übersetzung ("" = keine).
    @State private var language: String
    @State private var showsOriginal = false
    @State private var desk: ReadingDesk
    @State private var focus: WordFocus?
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
    /// „Zeile ändern“ öffnet sich, weil die Stelle eines Worts nicht eindeutig ist.
    @State private var editsUnclearWord = false
    @State private var intro: Task<Void, Never>?

    init(reading: HandwritingReading, images: [UIImage], isDemo: Bool, document: SavedDocument? = nil, target: String = TargetLanguage.current,
         onSave: ((PageEdits) -> SavedDocument?)? = nil, onRetake: (() -> Void)? = nil, onDone: (() -> Void)? = nil,
         onSavedChange: @escaping (Bool) -> Void = { _ in }, desk: ReadingDesk? = nil) {
        self.reading = reading; self.images = images; self.isDemo = isDemo; self.document = document
        self.onSave = onSave; self.onRetake = onRetake; self.onDone = onDone; self.onSavedChange = onSavedChange
        _desk = State(initialValue: desk ?? ReadingDesk())
        _page = State(initialValue: PageText(reading, edits: document?.edits ?? PageEdits(), baseLanguage: target))
        let shown = document?.shownLanguage ?? ""
        let known = PageText(reading, edits: document?.edits ?? PageEdits(), baseLanguage: target).translatedLanguages
        _language = State(initialValue: LineTranslator.isSwitchedOn || known.contains(shown) ? shown : "")
    }

    private var source: String { String(reading.sourceLanguage.prefix(2)).lowercased() }
    private var isLatin: Bool { source == "la" }
    /// Sehr große Schrift: Die gedruckte Zeile steht groß unter der Handschrift statt darüber.
    private var printsBelow: Bool { typeSize >= .xxLarge }

    var body: some View {
        Group {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    ForEach(Array(reading.lines.enumerated()), id: \.element.id) { index, line in
                        if reading.pageCount > 1 && (index == 0 || reading.lines[index - 1].page != line.page) {
                            RuleLabel(text: T("reading.page", line.page, reading.pageCount)).padding(.top, 20).padding(.bottom, 4)
                        }
                        row(line).id(line.id)
                    }
                    extras
                    if isDemo { DemoPill().padding(.top, 16) }
                }
                .padding(.horizontal, StyleMetrics.margin)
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
        .keepsClockClear()
        .safeAreaInset(edge: .bottom, spacing: 0) { actionBar }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $focus) { item in
            WordDetailView(title: page.renamed(reading.title), line: item.line, word: item.word, strips: strips, page: page,
                           onChoose: { choose($0, line: item.line, word: item.word) }, onUndo: { undo(line: item.line, word: item.word) })
        }
        .sheet(item: $editing, onDismiss: { editsUnclearWord = false }) { line in
            LineEditView(line: line, page: page, language: shownLanguage, photo: pagePhoto(line), note: editsUnclearWord ? T("line.unclearWord") : nil) { edited in
                commit(edited)
            }
        }
        .sheet(item: $share) { item in
            ShareSheet(items: item.items) { ExportFolder.clear() }.ignoresSafeArea()
        }
        .alert(T("translation.consent.title", core.config.aiService.name), isPresented: $asksConsent) {
            Button(T("translation.consent.agree")) { core.giveAIConsent(); startTranslation(language) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("translation.consent.text", core.config.aiService.name))
        }
        .fullScreenCover(isPresented: $showsPhoto) { OriginalPhotoView(images: pageImages) }
        .onDisappear {
            speaker.stop()
            intro?.cancel()
            stopTranslation()
            if document != nil { try? context.save() }
        }
        .onChange(of: scenePhase) { _, phase in if phase != .active, document != nil { try? context.save() } }
    }

    /// Im Beispiel gehören die Zeilen zur mitgelieferten Seite, nicht zum eigenen Foto.
    private var pageImages: [UIImage] {
        if isDemo, let demo = UIImage(named: "demo-feldpost.jpg") { return [demo] }
        return images
    }

    private func pagePhoto(_ line: ReadLine) -> UIImage? {
        guard let pages = strips?.pages, pages.indices.contains(line.page - 1) else { return nil }
        return pages[line.page - 1]
    }

    // MARK: Öffnen

    private func open() async {
        // Nur beim ersten Erscheinen, nicht nach der Rückkehr vom Wort-Detail.
        guard strips == nil else { return }
        strips = PageStrips(pages: pageImages)
        strips?.showsPhotos = page.edits.showsPhotoStrips
        document?.lastOpened = .now
        let start = document.flatMap { SavedDocument.current(in: reading.lines, page: $0.lastPage, line: $0.lastLine) }
        rest(at: start ?? reading.lines.first)
        if let shot = ScreenshotSupport.translation, languages.contains(shot) { toggleTranslation(to: shot) }
        // Zuerst die Zeilen, die gleich zu sehen sind, dann der Rest.
        let first = reading.lines.firstIndex { $0.id == start?.id } ?? 0
        let order = Array(reading.lines[first...]) + Array(reading.lines[..<first])
        let cache = strips, text = page
        let prepared = Task { @MainActor in await cache?.prepare(order, in: text) }
        try? await Task.sleep(for: .milliseconds(250))
        let resumed = start?.id == reading.lines.first?.id ? nil : start?.id
        if let resumed { desk.hold(at: resumed) }
        try? await Task.sleep(for: .milliseconds(350))
        await openForScreenshot()
        await prepared.value
        // Einen Bildaufbau abwarten: Erst dann stehen die letzten Zeilen in ihrer endgültigen Höhe.
        try? await Task.sleep(for: .milliseconds(150))
        await desk.complete()
        if document == nil { runIntro() }
    }

    private func openForScreenshot() async {
        if ScreenshotSupport.opensWord, let line = reading.lines.first(where: { !$0.uncertainWords.isEmpty }), let word = line.uncertainWords.first {
            focus = WordFocus(line: line, word: word)
        }
        if ScreenshotSupport.opensEditor { editing = reading.lines.first { !$0.uncertainWords.isEmpty } ?? reading.lines.first }
        if ScreenshotSupport.opensPhoto { showsPhoto = true }
        if ScreenshotSupport.showsStrips { toggleStrips() }
    }

    /// Ruhezustand: Gelesenes ist Druckschrift, die aktuelle Zeile steht halb unter dem Lineal, der Rest ist Handschrift.
    private func rest(at current: ReadLine?) {
        var isBefore = true
        for line in reading.lines {
            let ruler = desk.ruler(line.id)
            let isCurrent = line.id == current?.id
            if isCurrent { isBefore = false }
            ruler.restsHalfway = isCurrent
            ruler.progress = isBefore && current != nil ? 1 : 0
        }
    }

    /// Frisches Ergebnis: Das Lineal läuft einmal selbst über die ersten Zeilen und zeigt so, wie es geht.
    private func runIntro() {
        let stops = ScreenshotSupport.stopsIntro
        guard !reduceMotion, !ScreenshotSupport.isShot || stops, intro == nil else { return }
        intro = Task { @MainActor in
            let lines = Array(reading.lines.prefix(10))
            if let first = lines.first { desk.ruler(first.id).restsHalfway = false }
            for (index, line) in lines.enumerated() {
                guard !Task.isCancelled else { break }
                let ruler = desk.ruler(line.id)
                // Nur für das Bildschirmfoto: mitten im Lauf stehen bleiben.
                if stops, index == 4 { ruler.restsHalfway = true; return }
                withAnimation(.linear(duration: 0.4)) { ruler.progress = 1 }
                try? await Task.sleep(for: .milliseconds(430))
            }
            guard !Task.isCancelled else { return }
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.5)) { for line in lines { desk.ruler(line.id).progress = 0 } }
            if let first = lines.first { desk.ruler(first.id).restsHalfway = true }
        }
    }

    /// Der Nutzer greift ein: Der Selbstlauf hört auf.
    private func stopIntro() { intro?.cancel() }

    /// Lesestand der gespeicherten Seite.
    private func remember(_ id: String) {
        guard let document = document ?? saved, document.lastLineID != id, let line = reading.lines.first(where: { $0.id == id }) else { return }
        document.lastPage = line.page
        document.lastLine = line.line
    }

    // MARK: Kopf

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(reading.title.isEmpty ? T("doc.untitled") : page.renamed(reading.title))
                .font(Typo.bold(28, .title1))
                .foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(meta).font(Typo.small).foregroundStyle(Ink.muted).padding(.top, 4)
            LegibilityRuler(lines: reading.lines).padding(.top, 16)
            // Legende und „Alles aufdecken“ in einer Zeile; passt das nicht (lange Wörter, große Schrift), untereinander.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { RulerLegend(lines: reading.lines).fixedSize(); Spacer(minLength: 8); revealAllButton.fixedSize() }
                VStack(alignment: .leading, spacing: 0) { RulerLegend(lines: reading.lines).padding(.top, 8); revealAllButton }
            }
            layers.padding(.top, 6)
            translationStatus
            if !knowsRuler {
                Text(T("ruler.hint")).font(Typo.small).foregroundStyle(Ink.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 14)
            }
        }
        .padding(.top, 4)
        .padding(.bottom, 10)
    }

    private var meta: String {
        [page.mainPerson, reading.approximateYear, reading.scriptName].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    private var layers: some View {
        FlowTabs(spacing: 8) {
            pill(T(isLatin ? "layer.resolved" : "layer.modern"), selected: !showsOriginal) { showsOriginal = false }
            pill(T("layer.original"), selected: showsOriginal) { showsOriginal = true }
            translationMenu
        }
    }

    private var revealAllButton: some View { RevealAllButton(rulers: reading.lines.map { desk.ruler($0.id) }, action: revealAll) }

    private func pill(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) { PillLabel(title: title, selected: selected) }
            .buttonStyle(.plain)
            .accessibilityAddTraits(selected ? .isSelected : [])
    }

    /// Sprachen, die sich zeigen lassen. Ist das Übersetzen gelesener Seiten abgeschaltet, nur die schon vorhandenen Übersetzungen.
    private var languages: [String] {
        LineTranslator.languages(for: page)
    }

    /// Übersetzung nur auf Wunsch. Gibt es genau eine, genügt ein Schalter; sonst eine Auswahl.
    @ViewBuilder private var translationMenu: some View {
        if languages.count == 1, let only = languages.first {
            pill(T("translation.title"), selected: !language.isEmpty) { toggleTranslation(to: language.isEmpty ? only : "") }
                .accessibilityValue(language.isEmpty ? T("translation.off") : AppLang.name(only))
        } else if !languages.isEmpty {
            Menu {
                if !language.isEmpty { Button(T("translation.off"), systemImage: "xmark") { toggleTranslation(to: "") } }
                ForEach(languages, id: \.self) { code in
                    Button { toggleTranslation(to: code) } label: {
                        if code == language { Label(AppLang.name(code), systemImage: "checkmark") } else { Text(AppLang.name(code)) }
                    }
                }
            } label: {
                PillLabel(title: language.isEmpty ? T("translation.title") : AppLang.name(language), selected: !language.isEmpty, opens: true)
            }
            .accessibilityLabel(T("translation.title"))
            .accessibilityValue(language.isEmpty ? T("translation.off") : AppLang.name(language))
        }
    }

    /// Unter den Schaltern: läuft, gescheitert, oder Übersetzungen, die noch zum alten Wortlaut gehören.
    @ViewBuilder private var translationStatus: some View {
        if isTranslating {
            HStack(spacing: 10) {
                ProgressView()
                Text(T("translation.running")).font(Typo.small).foregroundStyle(Ink.muted)
            }
            .padding(.top, 12)
        } else if !language.isEmpty, LineTranslator.isSwitchedOn {
            let open = page.untranslated(in: language).count
            if problem != nil || open > 0 {
                VStack(alignment: .leading, spacing: 2) {
                    Text(problem ?? T("translation.outdated", open)).font(Typo.small).foregroundStyle(Ink.unsureText)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("translation.renew")) { startTranslation(language) }
                        .font(Typo.bold(15, .subheadline)).foregroundStyle(Ink.accentText).frame(minHeight: 44)
                }
                .padding(.top, 10)
            }
        }
    }

    // MARK: Zeilen

    private var shownLanguage: String { language.isEmpty ? page.baseLanguage : language }

    private func row(_ line: ReadLine) -> some View {
        let now = page.line(line, language: shownLanguage)
        return ReadingRow(line: line, now: now, open: page.openWords(line), decided: page.decidedWords(line),
                          marks: page.marks(line, showsOriginal ? .original : .modern), showsOriginal: showsOriginal, showsTranslation: !language.isEmpty,
                          printsBelow: printsBelow, ruler: desk.ruler(line.id), strips: strips,
                          onUse: { used(line) }, onWord: { open($0, in: line) }, onEdit: { stopIntro(); editing = line })
            .background {
                GeometryReader { geo in
                    let frame = geo.frame(in: .named("reading"))
                    Color.clear.preference(key: ScrollKey.self, value: ScrollSnapshot(frames: [LineFrame(id: line.id, top: frame.minY, bottom: frame.maxY)]))
                }
            }
    }

    /// Wort-Detail öffnen. Ist nicht eindeutig, welche Stelle gemeint ist, berichtigt der Nutzer die Zeile selbst.
    private func open(_ word: UncertainWord, in line: ReadLine) {
        stopIntro()
        if page.layers(line, word).isEmpty {
            editsUnclearWord = true
            editing = line
        } else {
            focus = WordFocus(line: line, word: word)
        }
    }

    /// Das Lineal wurde über eine Zeile geführt: Hier liest der Nutzer gerade.
    private func used(_ line: ReadLine) {
        stopIntro()
        for other in reading.lines where other.id != line.id { desk.ruler(other.id).restsHalfway = false }
        if !knowsRuler { knowsRuler = true }
        remember(line.id)
    }

    private func revealAll(_ on: Bool) {
        stopIntro()
        Haptics.tap()
        for line in reading.lines { desk.ruler(line.id).restsHalfway = false }
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.6)) {
            for line in reading.lines { desk.ruler(line.id).progress = on ? 1 : 0 }
        }
    }

    @ViewBuilder private var extras: some View {
        VStack(alignment: .leading, spacing: 28) {
            if !reading.summary.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    RuleLabel(text: T("reading.summary"))
                    Text(page.renamed(reading.summary)).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
                }
            }
            if !page.events.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    RuleLabel(text: T("folder.facts")).padding(.bottom, 4)
                    ForEach(Array(page.events.enumerated()), id: \.offset) { _, event in EventRow(event: event, source: nil) }
                    if page.events.contains(where: \.uncertain) {
                        Text(T("folder.facts.unsure")).font(Typo.small).foregroundStyle(Ink.unsureText).padding(.top, 8)
                    }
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
                if !reading.note.isEmpty { Text(reading.note).fixedSize(horizontal: false, vertical: true) }
                Text(T("reading.honest")).fixedSize(horizontal: false, vertical: true)
            }
            .font(Typo.small).foregroundStyle(Ink.muted)
        }
        .padding(.top, 28)
    }

    // MARK: Leiste unten

    private var actionBar: some View {
        HStack(spacing: 12) {
            if onSave != nil && saved == nil {
                Button { save() } label: { Text(T("action.save")).frame(maxWidth: .infinity) }.buttonStyle(BlockButtonStyle(filled: true))
            } else if let onDone, saved != nil {
                Button(action: onDone) { Label(T("action.saved"), systemImage: "checkmark").frame(maxWidth: .infinity) }
                    .buttonStyle(BlockButtonStyle(filled: true))
                    .accessibilityHint(T("common.close"))
            } else {
                Button { speak() } label: {
                    Label(speaker.isSpeaking ? T("action.stop") : T("action.read"), systemImage: speaker.isSpeaking ? "stop.fill" : "speaker.wave.2.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(BlockButtonStyle(filled: true))
            }
            moreMenu
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.horizontal, StyleMetrics.margin)
        .padding(.vertical, 10)
        .background(Ink.desk.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Ink.rule).frame(height: 0.5) }
        .overlay(alignment: .top) {
            if copied {
                Text(T("action.copied")).font(Typo.bold(15, .subheadline)).foregroundStyle(Ink.desk)
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(Ink.text, in: Capsule())
                    .offset(y: -52)
                    .transition(.opacity)
            }
        }
    }

    private var moreMenu: some View {
        Menu {
            if onSave != nil {
                Button(speaker.isSpeaking ? T("action.stop") : T("action.read"), systemImage: speaker.isSpeaking ? "stop" : "speaker.wave.2") { speak() }
            }
            Button(T("action.copy"), systemImage: "doc.on.doc") { copy() }
            Button(T("action.share"), systemImage: "square.and.arrow.up") { share = ShareItem(items: [plainText]) }
            Button(T("action.pdf"), systemImage: "doc.richtext") { Task { await sharePDF() } }
            Divider()
            Button(T("photo.original"), systemImage: "photo") { showsPhoto = true }
            Button(T(page.edits.showsPhotoStrips ? "photo.strips.off" : "photo.strips.on"), systemImage: page.edits.showsPhotoStrips ? "pencil.line" : "photo.on.rectangle") { toggleStrips() }
            if let onRetake, document == nil { Button(T("reading.retake"), systemImage: "camera", action: onRetake) }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Ink.text)
                .frame(width: StyleMetrics.pill, height: StyleMetrics.pill)
                .background(Ink.hair, in: Circle())
                .contentShape(Circle())
        }
        .accessibilityLabel(T("doc.more"))
    }

    // MARK: Handlungen

    /// Änderungen übernehmen und, wenn die Seite schon in der Mappe liegt, sofort sichern.
    private func commit(_ edited: PageText) {
        page = edited
        problem = nil
        if let target = document ?? saved {
            target.apply(edited.edits)
            try? context.save()
        }
        Task { await strips?.prepare(reading.lines, in: edited) }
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

    /// Freigestellte Tinte oder Ausschnitte aus dem Foto, je Seite gemerkt.
    private func toggleStrips() {
        stopIntro()
        var edited = page
        edited.edits.showsPhotoStrips.toggle()
        strips?.showsPhotos = edited.edits.showsPhotoStrips
        commit(edited)
    }

    private func toggleTranslation(to code: String) {
        stopTranslation()
        problem = nil
        language = code
        if let target = document ?? saved { target.shownLanguage = code; try? context.save() }
        guard !code.isEmpty, LineTranslator.isSwitchedOn else { return }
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
        guard isDemo || core.analysis.isDemo || core.hasAIConsent else { asksConsent = true; return }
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
            let found = try await LineTranslator.translate(lines, from: source, to: code, client: core.analysis, isSample: isDemo)
            guard !Task.isCancelled else { return }
            var edited = page
            edited.store(found, language: code)
            commit(edited)
        } catch is CancellationError {
            return
        } catch {
            if !Task.isCancelled, language == code { problem = error.localizedDescription }
        }
    }

    private var activeLayers: PageText.Layers { PageText.Layers(original: showsOriginal, modern: !showsOriginal, translation: !language.isEmpty) }

    private var plainText: String {
        page.plainText(title: page.renamed(reading.title), layers: activeLayers, language: shownLanguage, footer: T("export.footer"))
    }

    private func copy() {
        UIPasteboard.general.string = plainText
        Haptics.success()
        withAnimation { copied = true }
        Task { try? await Task.sleep(for: .seconds(2)); withAnimation { copied = false } }
    }

    private func speak() {
        if speaker.isSpeaking { speaker.stop(); return }
        let text = reading.lines.map { page.modern($0).replacingOccurrences(of: "[...]", with: "…") }.joined(separator: "\n")
        speaker.speak(text, language: reading.sourceLanguage)
    }

    private func sharePDF() async {
        await strips?.prepare(reading.lines, in: page)
        if let url = PDFExport.make(page: page, strips: strips, layers: activeLayers, language: shownLanguage) { share = ShareItem(items: [url]) }
    }

    private func save() {
        guard saved == nil, let onSave, let document = onSave(page.edits) else { return }
        document.shownLanguage = language
        try? context.save()
        saved = document
        onSavedChange(true)
        Haptics.success()
    }
}

/// „Alles in Druckschrift“ und zurück. Eigene Ansicht, damit das Streichen über eine Zeile nicht die ganze Seite neu zeichnet.
struct RevealAllButton: View {
    let rulers: [RulerState]
    let action: (Bool) -> Void

    var body: some View {
        let all = rulers.allSatisfy { $0.progress >= 1 }
        Button(all ? T("ruler.hideAll") : T("ruler.revealAll")) { action(!all) }
            .font(Typo.medium(15, .subheadline))
            .foregroundStyle(Ink.accentText)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }
}

struct PillLabel: View {
    let title: String
    let selected: Bool
    /// Öffnet eine Auswahl (kleiner Pfeil).
    var opens = false

    var body: some View {
        HStack(spacing: 6) {
            Text(title).font(Typo.medium(15, .subheadline)).lineLimit(1).minimumScaleFactor(0.7)
            if opens { Image(systemName: "chevron.down").font(.system(size: 11, weight: .semibold)) }
        }
        .foregroundStyle(selected ? Ink.accentText : Ink.text)
        .padding(.horizontal, 14)
        .frame(minHeight: 44)
        .background(selected ? Ink.tint : Ink.hair, in: Capsule())
        .contentShape(Capsule())
    }
}

/// Eine Zeile: Nummer, Handschrift mit Leselineal, auf Wunsch die Übersetzung, darunter eine Haarlinie.
struct ReadingRow: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let line: ReadLine
    let now: EffectiveLine
    let open: [UncertainWord]
    /// Schon entschieden: weiter antippbar, mit feiner durchgezogener Linie.
    let decided: [UncertainWord]
    /// Dieselben Wörter an ihrer Stelle im gezeigten Text.
    let marks: [WordMark]
    let showsOriginal: Bool
    let showsTranslation: Bool
    let printsBelow: Bool
    let ruler: RulerState
    let strips: PageStrips?
    let onUse: () -> Void
    let onWord: (UncertainWord) -> Void
    let onEdit: () -> Void
    @State private var isDragging = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 0) {
                Text("\(line.line)").font(Typo.tiny).foregroundStyle(Ink.muted).lineLimit(1).minimumScaleFactor(0.6)
                    .frame(width: StyleMetrics.numberColumn, height: StyleMetrics.line, alignment: .leading)
                writing
            }
            Group {
                if showsPrintBelow {
                    MarkedLineText(text: text, marks: marks, font: Typo.reading, onWord: onWord).padding(.top, 2)
                }
                if showsTranslation && !now.translation.isEmpty {
                    Text(now.translation).font(Typo.body).foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
                    if now.translationIsStale { Text(T("translation.stale")).font(Typo.tiny).foregroundStyle(Ink.unsureText) }
                }
                if now.isEdited { Text(T("line.edited")).font(Typo.tiny).foregroundStyle(Ink.muted) }
            }
            .padding(.leading, StyleMetrics.numberColumn)
            Rectangle().fill(Ink.rule).frame(height: 0.5).padding(.top, 7)
        }
        .padding(.top, 7)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityHint(T("line.a11y.hint"))
        .accessibilityAction { reveal() }
        .accessibilityAction(named: T("line.edit")) { onEdit() }
        .accessibilityActions {
            ForEach(Array((open + decided).enumerated()), id: \.offset) { _, word in Button(T("word.a11y.open", word.text)) { onWord(word) } }
        }
    }

    private var width: CGFloat { StyleMetrics.contentWidth - StyleMetrics.numberColumn }
    private var text: String { showsOriginal ? now.original : now.modern }

    @ViewBuilder private var writing: some View {
        if let layout {
            let progress = ruler.restsHalfway && ruler.progress == 0 ? layout.half : ruler.progress
            RulerLineCanvas(layout: layout, progress: printsBelow ? 0 : progress, showsRuler: !printsBelow)
                .overlay {
                    RulerTouch(onDrag: { point, _ in drag(layout, point) }, onDragEnd: { endDrag(layout) },
                               onTap: { point, _ in tap(layout, point) }, onHold: { Haptics.tap(); onEdit() })
                }
        } else {
            Group {
                if case .photo(let photo) = strips?.state(of: line) {
                    PhotoStrip(photo: photo, width: width)
                } else {
                    HandwritingStrip(strips: strips, line: line).frame(width: width)
                }
            }
                .overlay {
                    RulerTouch(onDrag: { _, _ in }, onDragEnd: {}, onTap: { _, _ in reveal() }, onHold: { Haptics.tap(); onEdit() })
                }
        }
    }

    /// Ohne freigestellte Wörter kann das Lineal nichts ersetzen: Dann steht der Text auf Fingertipp darunter.
    private var showsPrintBelow: Bool {
        guard !text.isEmpty else { return false }
        if printsBelow { return true }
        switch strips?.state(of: line) {
        case .photo, .missing: return true
        case .ink(let ink): return ink.words.isEmpty
        case .loading, .none: return false
        }
    }

    private var layout: RulerLayout? {
        guard let ink = strips?.ink(of: line), !ink.words.isEmpty else { return nil }
        var layout = Self.layout(ink: ink, line: line, now: now, open: open, showsOriginal: showsOriginal, width: width)
        layout.decided = Set(decided.flatMap { Self.slots(of: $0, in: line, count: ink.words.count) })
        layout.decidedPrint = Set(marks.filter { !$0.isOpen }.flatMap { Self.printSlots(of: $0, in: text, count: ink.words.count) })
        return layout
    }

    /// Plätze eines Worts in der Handschrift (gezählt wird in der unveränderten Abschrift). Ist die Stelle nicht eindeutig, alle
    /// infrage kommenden.
    static func slots(of word: UncertainWord, in line: ReadLine, count: Int) -> [Int] {
        PageText.candidates(word, of: line, in: .original).flatMap { place -> [Int] in
            let before = Words.tokens(String(line.original[..<place.lowerBound])).count
            // Beginnt das Wort mitten in einem Stück („(Hansen“), gehört es zu diesem Stück.
            let glued = place.lowerBound > line.original.startIndex && !line.original[line.original.index(before: place.lowerBound)].isWhitespace
            let first = glued ? max(0, before - 1) : before
            return Array(first..<(first + max(1, Words.tokens(String(line.original[place])).count))).filter { $0 < count }
        }
    }

    /// Plätze, an denen ein Wort des gezeigten Texts gedruckt steht.
    static func printSlots(of mark: WordMark, in text: String, count: Int) -> [Int] {
        let tokens = Words.tokens(text).count
        let before = String(text.prefix(mark.range.lowerBound))
        let glued = before.last.map { !$0.isWhitespace } ?? false
        let first = max(0, Words.tokens(before).count - (glued ? 1 : 0))
        let length = max(1, Words.tokens(String(text.dropFirst(mark.range.lowerBound).prefix(mark.range.count))).count)
        return (first..<(first + length)).filter { $0 < tokens }.map { PrintLayout.slot(of: $0, tokens: tokens, slots: count) }
    }

    static func layout(ink: InkLine, line: ReadLine, now: EffectiveLine, open: [UncertainWord], showsOriginal: Bool, width: CGFloat) -> RulerLayout {
        let slots = Words.tokens(line.original)
        let printed = PrintLayout.assign(Words.tokens(showsOriginal ? now.original : now.modern), to: ink.words.count)
        var kept = Set<Int>()
        for word in open { kept.formUnion(Self.slots(of: word, in: line, count: ink.words.count)) }
        // Unlesbare Stellen bleiben Handschrift, bis der Nutzer die Zeile berichtigt hat.
        if !now.isEdited { for (slot, token) in slots.enumerated() where token.contains("[") && slot < ink.words.count { kept.insert(slot) } }
        return RulerLayout(ink: ink, printed: printed, kept: kept, width: width)
    }

    private func drag(_ layout: RulerLayout, _ point: CGPoint) {
        if !isDragging { isDragging = true; onUse(); Haptics.tick() }
        ruler.restsHalfway = false
        ruler.progress = max(0.001, layout.progress(at: point))
    }

    /// Losgelassen: Das Lineal bleibt liegen; ganz am Ende gilt die Zeile als aufgedeckt, ganz am Anfang wieder als Handschrift.
    private func endDrag(_ layout: RulerLayout) {
        isDragging = false
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.15)) {
            if ruler.progress > 0.96 { ruler.progress = 1 } else if ruler.progress < 0.04 { ruler.progress = 0 }
        }
    }

    private func tap(_ layout: RulerLayout, _ point: CGPoint) {
        let progress = ruler.restsHalfway && ruler.progress == 0 ? layout.half : ruler.progress
        if let place = layout.place(at: point, progress: progress) {
            if let hit = touched(place, slots: layout.ink.words.count) { onWord(hit); return }
            // Unlesbare Stelle: von Hand ergänzen.
            let tokens = Words.tokens(line.original)
            if layout.kept.contains(place.slot), tokens.indices.contains(place.slot), tokens[place.slot].contains("[") { onEdit(); return }
        }
        reveal()
    }

    /// Das unsichere oder entschiedene Wort unter dem Finger: bei Handschrift nach der Abschrift, bei Druck nach dem gedruckten Text.
    private func touched(_ place: RulerLayout.Place, slots: Int) -> UncertainWord? {
        if place.isPrint { return marks.first { Self.printSlots(of: $0, in: text, count: slots).contains(place.slot) }?.word }
        return (open + decided).first { Self.slots(of: $0, in: line, count: slots).contains(place.slot) }
    }

    private func reveal() {
        onUse()
        ruler.restsHalfway = false
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.45)) { ruler.progress = ruler.progress >= 1 ? 0 : 1 }
    }

    private var spoken: String {
        var parts = [T("reading.a11y.line", line.line, text)]
        if !open.isEmpty { parts.append(T("reading.a11y.unsure", open.map(\.text).joined(separator: ", "))) }
        if showsTranslation && !now.translation.isEmpty { parts.append(T("reading.a11y.translation", now.translation)) }
        return parts.joined(separator: " ")
    }
}

/// Eine Zeile „Namen & Daten“: Zeichen, Art, Ort, Datum (unsicher mit „?“).
struct EventRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let event: LifeEvent
    let source: String?

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(event.sign).font(Typo.sans(20)).foregroundStyle(Ink.muted).frame(width: 24)
                VStack(alignment: .leading, spacing: 2) {
                    Text(event.place.isEmpty ? event.label : "\(event.label) · \(event.place)")
                        .font(Typo.medium(17)).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
                    // Große Schrift: das Datum darunter, sonst brächen Orte mitten im Wort um.
                    if typeSize.isAccessibilitySize { date }
                    if let source { Text(T("folder.from", source)).font(Typo.small).foregroundStyle(Ink.muted) }
                }
                Spacer(minLength: 8)
                if !typeSize.isAccessibilitySize { date }
            }
            .padding(.vertical, 12)
            Rectangle().fill(Ink.rule).frame(height: 0.5)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var date: some View {
        let shown = event.displayDate
        if !shown.isEmpty || event.uncertain {
            Text([shown, event.uncertain ? "?" : ""].filter { !$0.isEmpty }.joined(separator: " "))
                .font(Typo.sans(17).monospacedDigit())
                .foregroundStyle(event.uncertain ? Ink.unsureText : Ink.text)
        }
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
    static func make(page text: PageText, strips: PageStrips?, layers: PageText.Layers, language: String) -> URL? {
        let page = CGRect(x: 0, y: 0, width: 595, height: 842)
        let margin: CGFloat = 48
        let width = page.width - 2 * margin
        let title = text.renamed(text.reading.title)
        let name = (title.isEmpty ? "ManuLinea" : title)
            .components(separatedBy: CharacterSet(charactersIn: "/\\:?*\"<>|")).joined(separator: "-")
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
                    if let strip = strips?.ink(of: line)?.image.withTintColor(ink, renderingMode: .alwaysOriginal) ?? strips?.photo(of: line) {
                        let h = min(40, width * strip.size.height / max(1, strip.size.width))
                        // Handschrift und ihre erste Textzeile bleiben zusammen auf einer Seite.
                        if y + h + 20 > page.height - margin { ctx.beginPage(); y = margin }
                        strip.draw(in: CGRect(x: margin, y: y, width: h * strip.size.width / max(1, strip.size.height), height: h))
                        y += h + 2
                    }
                    let number = "\(line.line)  "
                    if layers.original { draw(number + now.original, bodyFont, ink) }
                    if layers.modern { draw(number + now.modern, bodyFont, ink) }
                    if layers.translation && !now.translation.isEmpty {
                        draw(now.translationIsStale ? "\(now.translation) (\(T("translation.stale")))" : now.translation, bodyFont, muted)
                    }
                    y += 8
                }
                if !text.reading.summary.isEmpty { y += 6; draw(text.renamed(text.reading.summary), bodyFont, ink) }
                y += 10
                draw(T("export.footer"), smallFont, muted)
            }
            return url
        } catch {
            return nil
        }
    }
}
