import SwiftUI
import SwiftData
import PhotoCore

/// Start „Lesen“: die zuletzt gelesene Seite mit einer einzigen großen Zeile Handschrift, „Weiterlesen“ und darunter die
/// drei Seiten davor. Personen stehen nur in der Mappe.
struct HomeView: View {
    @Query(sort: \SavedDocument.lastOpened, order: .reverse) private var documents: [SavedDocument]
    let onScan: () -> Void
    @State private var opened: SavedDocument?
    @State private var showsDemo = false
    @State private var strips: (key: String, cache: PageStrips)?

    var body: some View {
        Group {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("ManuLinea").font(Typo.bold(17, .headline)).foregroundStyle(Ink.accentText).padding(.bottom, 14)
                        .accessibilityAddTraits(.isHeader)
                    if let last = documents.first, let page = last.page {
                        lastRead(last, page)
                    } else {
                        firstVisit
                    }
                    recent
                }
                .padding(.horizontal, StyleMetrics.margin)
                .padding(.top, 10)
                .padding(.bottom, StyleMetrics.endPadding)
            }
            .deskBackground()
            .keepsClockClear()
            .fullScreenCover(item: $opened) { DocumentScreen(document: $0) }
            .fullScreenCover(isPresented: $showsDemo) { DemoReadingScreen() }
            .task(id: documents.count) {
                guard ScreenshotSupport.opensPage, opened == nil, let last = documents.first else { return }
                opened = last
            }
        }
    }

    private func lastRead(_ document: SavedDocument, _ page: PageText) -> some View {
        let line = SavedDocument.current(in: page.reading.lines, page: document.lastPage, line: document.lastLine)
        return VStack(alignment: .leading, spacing: 0) {
            Text(document.title).font(Typo.bold(30, .title1)).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
            Text([document.person, page.reading.approximateYear, page.reading.scriptName].filter { !$0.isEmpty }.joined(separator: " · "))
                .font(Typo.small).foregroundStyle(Ink.muted).padding(.top, 4)
            LegibilityRuler(lines: page.reading.lines, current: line?.id).padding(.top, 14)
            RulerLegend(lines: page.reading.lines).padding(.top, 8)
            if let line {
                LargeLine(strips: strips?.key == key(document, line) ? strips?.cache : nil, line: line).padding(.top, 20)
                MarkedLineText(text: page.modern(line), marks: page.marks(line, .modern), font: Typo.reading).padding(.top, 10)
                Button { opened = document } label: {
                    Text(Self.continueTitle(line, pages: page.reading.pageCount)).frame(maxWidth: .infinity)
                }
                .buttonStyle(BlockButtonStyle(filled: true))
                .padding(.top, 18)
                .task(id: key(document, line)) {
                    // Schon fertig ausgeschnitten (Rückkehr von einer Seite): nichts neu rechnen.
                    if let strips, strips.key == key(document, line), strips.cache.isReady(line) { return }
                    let cache = PageStrips(pages: document.images)
                    cache.showsPhotos = page.edits.showsPhotoStrips
                    strips = (key(document, line), cache)
                    await cache.prepare([line], in: page)
                }
            }
        }
    }

    /// Ändert sich die Zeile oder ihre Lage, wird neu ausgeschnitten.
    private func key(_ document: SavedDocument, _ line: ReadLine) -> String {
        "\(document.persistentModelID.hashValue)|\(line.id)|\(document.edits.offsets[line.id] ?? 0)|\(document.edits.showsPhotoStrips)"
    }

    static func continueTitle(_ line: ReadLine, pages: Int) -> String {
        pages > 1 ? T("home.continue.page", line.page, line.line) : T("home.continue", line.line)
    }

    /// Erster Besuch: eine Zeile, die sich vor den Augen in Druckschrift verwandelt, statt leerer Fläche.
    private var firstVisit: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("home.empty.title")).font(Typo.bold(30, .title1)).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("home.empty.body", AppRecipe.freePages)).font(Typo.body).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
            SampleLine().padding(.top, 28)
            Button(action: onScan) { Text(T("home.empty.scan")).frame(maxWidth: .infinity) }
                .buttonStyle(BlockButtonStyle(filled: true)).padding(.top, 28)
            Button { showsDemo = true } label: { Text(T("home.empty.demo")).frame(maxWidth: .infinity) }
                .buttonStyle(BlockButtonStyle()).padding(.top, 12)
        }
    }

    /// Bis zu drei weitere Seiten, zuletzt geöffnete zuerst.
    @ViewBuilder private var recent: some View {
        let others = documents.dropFirst().prefix(3)
        if !others.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                RuleLabel(text: T("home.recent")).padding(.bottom, 2)
                ForEach(others) { document in
                    Button { opened = document } label: { DocumentRow(document: document) }.buttonStyle(.plain)
                }
            }
            .padding(.top, 28)
        }
    }
}

/// Eine Seite in einer Liste: Titel, Jahr, Pfeil, Haarlinie.
struct DocumentRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let document: SavedDocument

    var body: some View {
        let reading = document.reading
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                KindMark(kind: reading?.documentKind ?? "other")
                VStack(alignment: .leading, spacing: 2) {
                    Text(document.title).font(Typo.body).foregroundStyle(Ink.text).lineLimit(typeSize.isAccessibilitySize ? 4 : 2)
                    if typeSize.isAccessibilitySize { year(reading) }
                }
                .padding(.vertical, 6)
                Spacer(minLength: 8)
                if !typeSize.isAccessibilitySize { year(reading) }
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Ink.muted)
            }
            .frame(minHeight: 55)
            Rectangle().fill(Ink.rule).frame(height: 0.5)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private func year(_ reading: HandwritingReading?) -> some View {
        if let text = reading?.approximateYear, !text.isEmpty { Text(text).font(Typo.small.monospacedDigit()).foregroundStyle(Ink.muted) }
    }
}

/// Eine Zeile Handschrift groß: lange Zeilen auf zwei Reihen verteilt, damit die Schrift wirklich zu sehen ist.
struct LargeLine: View {
    let strips: PageStrips?
    let line: ReadLine
    private static let height: CGFloat = 64

    var body: some View {
        Group {
            if let ink = strips?.ink(of: line), !ink.words.isEmpty {
                let layout = RulerLayout(ink: ink, parts: Self.parts(ink), width: StyleMetrics.contentWidth, height: Self.height)
                VStack(spacing: 2) {
                    ForEach(layout.rows.indices, id: \.self) { index in
                        Canvas { context, size in Self.draw(layout, row: index, in: context, size: size) }.frame(height: Self.height)
                    }
                }
            } else {
                HandwritingStrip(strips: strips, line: line, height: Self.height)
            }
        }
        .accessibilityHidden(true)
    }

    /// Zwei Reihen, wenn die Schrift in einer deutlich kleiner als die Reihe wäre.
    private static func parts(_ ink: InkLine) -> Int {
        let scale = StyleMetrics.contentWidth / max(1, ink.right - ink.left)
        return ink.height * scale < height * 0.85 && ink.words.count >= 4 ? 2 : 1
    }

    private static func draw(_ layout: RulerLayout, row index: Int, in context: GraphicsContext, size: CGSize) {
        let row = layout.rows[index], ink = layout.ink
        let left = ink.words[row.slots.lowerBound].start
        let lean = ink.slant * size.height / 2
        let from = row.slots.lowerBound == 0 ? -size.width : ((ink.words[row.slots.lowerBound - 1].end + left) / 2 - left) * row.scale
        let last = row.slots.upperBound - 1
        let to = last == ink.words.count - 1 ? 2 * size.width : ((ink.words[last].end + ink.words[last + 1].start) / 2 - left) * row.scale
        var clip = Path()
        clip.move(to: CGPoint(x: from + lean, y: 0)); clip.addLine(to: CGPoint(x: to + lean, y: 0))
        clip.addLine(to: CGPoint(x: to - lean, y: size.height)); clip.addLine(to: CGPoint(x: from - lean, y: size.height)); clip.closeSubpath()
        var writing = context
        writing.clip(to: clip)
        var image = writing.resolve(Image(uiImage: ink.image).renderingMode(.template))
        image.shading = .color(Ink.text)
        writing.draw(image, in: CGRect(x: -left * row.scale, y: (size.height - ink.height * row.scale) / 2, width: ink.width * row.scale, height: ink.height * row.scale))
    }
}

/// Beispielzeile auf dem leeren Start: Das Lineal läuft einmal darüber und bleibt in der Mitte stehen.
struct SampleLine: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var layout: RulerLayout?
    @State private var progress = 0.0

    var body: some View {
        ZStack(alignment: .leading) {
            if let layout {
                RulerLineCanvas(layout: layout, progress: progress, showsRuler: true)
            }
        }
        .frame(maxWidth: .infinity, minHeight: StyleMetrics.line, alignment: .leading)
        .overlay(alignment: .bottom) { Rectangle().fill(Ink.rule).frame(height: 0.5).offset(y: 6) }
        .accessibilityElement()
        .accessibilityLabel(T("home.empty.sample"))
        .task {
            guard layout == nil, let demo = UIImage(named: "demo-feldpost.jpg"), let line = ScreenshotSupport.demoReading()?.lines.dropFirst(2).first,
                  let strip = LineGeometry.strip(of: demo, top: line.top, bottom: line.bottom) else { return }
            let words = line.original
            guard let ink = await Task.detached(operation: { InkMask.make(from: strip, text: words) }).value else { return }
            let made = RulerLayout(ink: ink, printed: PrintLayout.assign(Words.tokens(line.modern), to: ink.words.count), kept: [], width: StyleMetrics.contentWidth)
            layout = made
            guard !reduceMotion, !ScreenshotSupport.isShot else { progress = made.half; return }
            try? await Task.sleep(for: .milliseconds(500))
            withAnimation(.easeInOut(duration: 1.6)) { progress = made.half }
        }
    }
}

/// Personen und ihre Seiten in der Mappe.
enum Folder {
    /// Reiter: Personen nach Anzahl der Seiten, Seiten ohne Person unter „Ohne Person“ am Ende.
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
    @State private var renaming = false
    @State private var newPerson = ""
    @State private var confirmDelete = false

    var body: some View {
        NavigationStack { content }
    }

    private var content: some View {
        Group {
            if let reading = document.reading {
                ReadingView(reading: reading, images: document.images, isDemo: false, document: document, target: document.targetLanguage)
            } else {
                Text(T("doc.broken")).font(Typo.body).padding()
            }
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(T("doc.person"), systemImage: "person.crop.rectangle") { newPerson = document.person; renaming = true }
                    Button(T("doc.delete"), systemImage: "trash", role: .destructive) { confirmDelete = true }
                } label: {
                    Image(systemName: "person.crop.rectangle").accessibilityLabel(T("doc.manage"))
                }
            }
        }
        .alert(T("doc.person"), isPresented: $renaming) {
            TextField(T("doc.person.placeholder"), text: $newPerson)
            Button(T("common.save")) { document.person = newPerson.trimmingCharacters(in: .whitespaces); try? context.save() }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("doc.person.hint"))
        }
        .confirmationDialog(T("doc.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("doc.delete"), role: .destructive) {
                let page = document, store = context
                dismiss()
                // Erst löschen, wenn die Ansicht zu ist: Sie liest bis dahin noch aus der Seite.
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(700))
                    store.delete(page)
                    try? store.save()
                }
            }
        }
    }
}

/// Das Beispiel „Feldpost an die Mutter“ zum Ansehen ohne Foto.
struct DemoReadingScreen: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if let reading = ScreenshotSupport.demoReading() {
                    let sample = LineTranslator.sampleReading(reading, in: TargetLanguage.current)
                    ReadingView(reading: sample.reading, images: [], isDemo: true, target: sample.language)
                }
            }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } } }
        }
    }
}
