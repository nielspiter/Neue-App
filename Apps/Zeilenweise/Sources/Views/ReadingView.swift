import SwiftUI
import SwiftData
import AVFoundation
import PhotoCore

/// Welches unsichere Wort gerade im Wort-Detail offen ist.
struct WordFocus: Identifiable, Hashable {
    let line: ReadLine
    let word: UncertainWord
    var id: String { line.id + "|" + word.text }
    static func == (a: WordFocus, b: WordFocus) -> Bool { a.id == b.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

/// Ergebnis zeilenweise (Platz 1, Entwurf 3-2): je Zeile Bildstreifen, Abschrift, heute, Übersetzung.
/// Wird für ein frisches Ergebnis und für eine Seite aus der Mappe benutzt.
struct ReadingView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges

    let reading: HandwritingReading
    let images: [UIImage]
    let isDemo: Bool
    /// Gespeicherte Seite (Mappe) oder `nil` für ein frisches Ergebnis.
    var document: SavedDocument? = nil
    var target: String = TargetLanguage.current
    /// Nur beim frischen Ergebnis: in die Mappe legen. Gibt die gespeicherte Seite zurück.
    var onSave: (([String: String]) -> SavedDocument?)? = nil
    var onRetake: (() -> Void)? = nil

    // Anfangs „heute + Übersetzung“, die buchstabengetreue Abschrift auf Wunsch (Pflicht-Verbesserung 2).
    @State private var showOriginal = false
    @State private var showModern = true
    @State private var showTranslation = true
    @State private var chosen: [String: String] = [:]
    @State private var focus: WordFocus?
    @State private var strips: StripCache?
    @State private var speaker = Speaker()
    @State private var shareItems: [Any]?
    @State private var saved: SavedDocument?
    @State private var copied = false

    var body: some View {
        ScrollViewReader { reader in
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    header
                    layerToggles
                    ForEach(Array(reading.lines.enumerated()), id: \.element.id) { index, line in
                        if reading.pageCount > 1 && (index == 0 || reading.lines[index - 1].page != line.page) {
                            RuleLabel(text: T("reading.page", line.page, reading.pageCount)).padding(.top, 6)
                        }
                        lineRow(line).id(line.id)
                        Rectangle().fill(Ink.hair).frame(height: 1)
                    }
                    extras
                    if isDemo { DemoPill() }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .task {
                if let document, document.lastLine > 1,
                   let line = reading.lines.first(where: { $0.line >= document.lastLine && $0.page == 1 }) ?? reading.lines.first(where: { $0.line >= document.lastLine }) {
                    try? await Task.sleep(for: .milliseconds(250))
                    reader.scrollTo(line.id, anchor: .top)
                }
                if ScreenshotSupport.opensWord, let line = reading.lines.first(where: { !$0.uncertainWords.isEmpty }), let word = line.uncertainWords.first {
                    try? await Task.sleep(for: .milliseconds(400))
                    focus = WordFocus(line: line, word: word)
                }
            }
        }
        .deskBackground()
        .safeAreaInset(edge: .bottom) { actionBar }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $focus) { item in
            WordDetailView(title: reading.title, line: item.line, word: item.word, strip: strips?.strip(for: item.line),
                           chosen: chosen[Readings.key(item.line, item.word)]) { pick in
                choose(pick, line: item.line, word: item.word)
            }
        }
        .sheet(isPresented: Binding(get: { shareItems != nil }, set: { if !$0 { shareItems = nil } })) {
            if let shareItems { ShareSheet(items: shareItems).ignoresSafeArea() }
        }
        .onAppear {
            if strips == nil { strips = StripCache(pages: pageImages) }
            chosen = document?.chosenReadings ?? chosen
            document?.lastOpened = .now
        }
        .onDisappear { speaker.stop() }
    }

    /// Im Demo-Modus gehören die Zeilen zur mitgelieferten Beispielseite, nicht zum eigenen Foto.
    private var pageImages: [UIImage] {
        if isDemo, let demo = UIImage(named: "demo-feldpost.jpg") { return [demo] }
        return images
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(reading.title.isEmpty ? T("doc.untitled") : reading.title)
                    .font(Typo.bold(28, .title))
                    .foregroundStyle(Ink.text)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                Text(T("reading.pages.short", reading.pageCount)).font(Typo.monoSmall).foregroundStyle(Ink.muted)
            }
            Text(meta).font(Typo.small).foregroundStyle(Ink.muted)
            LegibilityRuler(lines: reading.lines)
            RulerLegend(lines: reading.lines)
        }
        .padding(.top, 4)
    }

    private var meta: String {
        [reading.mainPerson, reading.approximateYear, reading.scriptName].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    private var layerToggles: some View {
        FlowTabs(spacing: 8) {
            toggle(T("layer.original"), isOn: $showOriginal)
            toggle(T("layer.modern"), isOn: $showModern)
            if target != reading.sourceLanguage.prefix(2).lowercased() || !showModern {
                toggle(AppLang.name(target), isOn: $showTranslation)
            }
        }
    }

    private func toggle(_ title: String, isOn: Binding<Bool>) -> some View {
        Button {
            isOn.wrappedValue.toggle()
            // Nie alle Ebenen aus: dann bleibt „heute“ an.
            if !showOriginal && !showModern && !showTranslation { showModern = true }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: isOn.wrappedValue ? "checkmark.square.fill" : "square")
                    .foregroundStyle(Ink.text)
                Text(title).font(Typo.bold(17))
            }
            .foregroundStyle(Ink.text)
            .padding(.horizontal, 12)
            .frame(minHeight: 44)
            .overlay(Rectangle().stroke(Ink.text, lineWidth: 1.2))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn.wrappedValue ? .isSelected : [])
    }

    private func lineRow(_ line: ReadLine) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(line.line)")
                .font(Typo.monoSmall)
                .foregroundStyle(Ink.muted)
                .frame(minWidth: 22, alignment: .trailing)
                .padding(.top, 10)
            VStack(alignment: .leading, spacing: 5) {
                LineStrip(image: strips?.strip(for: line), height: 42)
                if showOriginal {
                    Text(line.original.isEmpty ? "—" : line.original)
                        .font(Typo.monoSmall)
                        .foregroundStyle(Ink.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if showModern {
                    MarkedLineText(text: Readings.apply(line.modern, line: line, chosen: chosen), words: openWords(line),
                                   font: Typo.reading) { word in focus = WordFocus(line: line, word: word) }
                }
                if showTranslation && !line.translation.isEmpty {
                    Text(line.translation).font(Typo.italic(18)).foregroundStyle(Ink.translation)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if line.legibility == .illegible {
                    illegibleTag
                }
                if !line.uncertainWords.isEmpty {
                    Button {
                        if let first = line.uncertainWords.first { focus = WordFocus(line: line, word: first) }
                    } label: {
                        Text(T("reading.readings", line.uncertainWords.reduce(0) { $0 + max(1, $1.readings.count) }))
                            .font(Typo.monoSmall)
                            .foregroundStyle(Ink.unsure)
                            .frame(minHeight: 32)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.vertical, 4)
        .onAppear { if let document, line.page == 1 { document.lastLine = max(document.lastLine, line.line) } }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(T("reading.a11y.line", line.line, line.modern, line.translation))
    }

    /// Unsichere Wörter, die noch nicht entschieden sind (entschiedene werden normal gezeigt).
    private func openWords(_ line: ReadLine) -> [UncertainWord] {
        line.uncertainWords.filter { chosen[Readings.key(line, $0)] == nil }
    }

    private var illegibleTag: some View {
        HStack(spacing: 6) {
            Canvas { context, size in
                LegibilityRuler.drawSegment(.illegible, in: CGRect(origin: .zero, size: size), context: &context)
            }
            .frame(width: 28, height: 14)
            Text(T("reading.illegible")).font(Typo.monoSmall).foregroundStyle(Ink.illegible)
        }
    }

    @ViewBuilder private var extras: some View {
        if !reading.summary.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                RuleLabel(text: T("reading.summary"))
                Text(reading.summary).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 8)
        }
        if !reading.events.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                RuleLabel(text: T("folder.facts")).padding(.bottom, 6)
                ForEach(reading.events) { event in
                    EventRow(event: event, source: nil)
                    Rectangle().fill(Ink.hair).frame(height: 1)
                }
                if reading.events.contains(where: \.uncertain) {
                    Text(T("folder.facts.unsure")).font(Typo.small).foregroundStyle(Ink.unsure).padding(.top, 6)
                }
            }
            .padding(.top, 8)
        }
        if !reading.terms.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                RuleLabel(text: T("reading.terms"))
                ForEach(reading.terms) { term in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(term.term).font(Typo.bold(18)).foregroundStyle(Ink.text)
                        Text(term.meaning).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(.top, 8)
        }
        if !reading.note.isEmpty {
            Label(reading.note, systemImage: "exclamationmark.triangle")
                .font(Typo.small).foregroundStyle(Ink.muted).padding(.top, 4)
        }
        Text(T("reading.honest")).font(Typo.small).foregroundStyle(Ink.muted).padding(.top, 4)
        if let onRetake, document == nil {
            Button(T("reading.retake"), action: onRetake).buttonStyle(BlockButtonStyle()).padding(.top, 6)
        }
    }

    private var actionBar: some View {
        HStack(spacing: 0) {
            action(speaker.isSpeaking ? T("action.stop") : T("action.read"), speaker.isSpeaking ? "stop" : "speaker.wave.2") { speak() }
            divider
            action(copied ? T("action.copied") : T("action.copy"), copied ? "checkmark" : "doc.on.doc") { copy() }
            divider
            action(T("action.pdf"), "doc.richtext") { sharePDF() }
            divider
            if document == nil && onSave != nil {
                action(saved == nil ? T("action.save") : T("action.saved"), saved == nil ? "folder.badge.plus" : "folder.fill", filled: saved == nil) { save() }
            } else {
                action(T("action.share"), "square.and.arrow.up") { shareItems = [plainText] }
            }
        }
        .frame(height: 64)
        .background(Ink.sheet)
        .overlay(alignment: .top) { Rectangle().fill(Ink.text).frame(height: 1.5) }
    }

    private var divider: some View { Rectangle().fill(Ink.hair).frame(width: 1) }

    private func action(_ title: String, _ symbol: String, filled: Bool = false, _ run: @escaping () -> Void) -> some View {
        Button(action: run) {
            VStack(spacing: 4) {
                Image(systemName: symbol).font(.system(size: 18))
                Text(title).font(Typo.bold(14, .caption)).lineLimit(1).minimumScaleFactor(0.7)
            }
            .foregroundStyle(filled ? Color.white : Ink.text)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(filled ? Ink.accent : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Handlungen

    private func choose(_ pick: String, line: ReadLine, word: UncertainWord) {
        chosen[Readings.key(line, word)] = pick
        if let target = document ?? saved {
            target.chosenReadings = chosen
            try? context.save()
        }
        badges.evaluate("word_decided", when: true)
        focus = nil
    }

    /// Text aus den sichtbaren Ebenen, Zeile für Zeile.
    private var plainText: String {
        var out = [reading.title]
        for line in reading.lines {
            var parts: [String] = []
            if showOriginal { parts.append(line.original) }
            if showModern { parts.append(Readings.apply(line.modern, line: line, chosen: chosen)) }
            if showTranslation && !line.translation.isEmpty { parts.append(line.translation) }
            out.append("\(line.line)  " + parts.joined(separator: "\n    "))
        }
        out.append("— " + T("export.footer"))
        return out.joined(separator: "\n")
    }

    private func copy() {
        UIPasteboard.general.string = plainText
        Haptics.success()
        copied = true
        Task { try? await Task.sleep(for: .seconds(2)); copied = false }
    }

    private func speak() {
        if speaker.isSpeaking { speaker.stop(); return }
        let useTranslation = showTranslation && !showModern
        let text = reading.lines.map { useTranslation ? $0.translation : Readings.apply($0.modern, line: $0, chosen: chosen) }
            .map { $0.replacingOccurrences(of: "[...]", with: "…") }
            .joined(separator: "\n")
        speaker.speak(text, language: useTranslation ? target : reading.sourceLanguage)
    }

    private func sharePDF() {
        if let url = PDFExport.make(reading: reading, strips: strips, chosen: chosen,
                                    layers: (showOriginal, showModern, showTranslation)) {
            shareItems = [url]
        }
    }

    private func save() {
        guard saved == nil, let onSave else { return }
        saved = onSave(chosen)
        Haptics.success()
    }
}

/// Eine Zeile „Namen & Daten“: Zeichen, Art, Ort, Datum (unsicher mit „?“ in Ocker).
struct EventRow: View {
    let event: LifeEvent
    let source: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(event.sign).font(Typo.mono(20)).foregroundStyle(Ink.text).frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(event.place.isEmpty ? event.label : "\(event.label) · \(event.place)")
                    .font(Typo.bold(18)).foregroundStyle(Ink.text)
                if let source { Text(T("folder.from", source)).font(Typo.small).foregroundStyle(Ink.muted) }
            }
            Spacer(minLength: 8)
            Text(event.displayDate + (event.uncertain ? " ?" : ""))
                .font(Typo.mono(17))
                .foregroundStyle(event.uncertain ? Ink.unsure : Ink.text)
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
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
        synth.speak(utterance)
        isSpeaking = true
    }

    func stop() {
        synth.stopSpeaking(at: .immediate)
        isSpeaking = false
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in self.isSpeaking = false }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in self.isSpeaking = false }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

/// PDF mit Bildstreifen und den gewählten Ebenen (A4).
@MainActor
enum PDFExport {
    static func make(reading: HandwritingReading, strips: StripCache?, chosen: [String: String],
                     layers: (original: Bool, modern: Bool, translation: Bool)) -> URL? {
        let page = CGRect(x: 0, y: 0, width: 595, height: 842)
        let margin: CGFloat = 48
        let width = page.width - 2 * margin
        let name = (reading.title.isEmpty ? "Zeilenweise" : reading.title)
            .components(separatedBy: CharacterSet(charactersIn: "/\\:?*\"<>|")).joined(separator: "-")
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(name).pdf")
        let titleFont = UIFont(name: "AlegreyaSans-Bold", size: 22) ?? .boldSystemFont(ofSize: 22)
        let bodyFont = UIFont(name: "AlegreyaSans-Regular", size: 13) ?? .systemFont(ofSize: 13)
        let monoFont = UIFont(name: "SometypeMono-Regular", size: 10) ?? .monospacedSystemFont(ofSize: 10, weight: .regular)
        let italicFont = UIFont(name: "AlegreyaSans-Italic", size: 12) ?? .italicSystemFont(ofSize: 12)
        do {
            try UIGraphicsPDFRenderer(bounds: page).writePDF(to: url) { ctx in
                ctx.beginPage()
                var y = margin
                func draw(_ text: String, _ font: UIFont, _ color: UIColor = .black) {
                    let attributed = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: color])
                    let height = ceil(attributed.boundingRect(with: CGSize(width: width, height: .greatestFiniteMagnitude),
                                                             options: [.usesLineFragmentOrigin], context: nil).height)
                    if y + height > page.height - margin { ctx.beginPage(); y = margin }
                    attributed.draw(with: CGRect(x: margin, y: y, width: width, height: height), options: [.usesLineFragmentOrigin], context: nil)
                    y += height + 2
                }
                draw(reading.title, titleFont)
                y += 6
                for line in reading.lines {
                    if let strip = strips?.strip(for: line) {
                        let h = min(36, width * strip.size.height / max(1, strip.size.width))
                        if y + h > page.height - margin { ctx.beginPage(); y = margin }
                        strip.draw(in: CGRect(x: margin, y: y, width: h * strip.size.width / max(1, strip.size.height), height: h))
                        y += h + 2
                    }
                    if layers.original { draw("\(line.line)  \(line.original)", monoFont, .darkGray) }
                    if layers.modern { draw(Readings.apply(line.modern, line: line, chosen: chosen), bodyFont) }
                    if layers.translation && !line.translation.isEmpty { draw(line.translation, italicFont, UIColor(red: 0.48, green: 0.31, blue: 0, alpha: 1)) }
                    y += 6
                }
                if !reading.summary.isEmpty { y += 6; draw(reading.summary, bodyFont) }
                y += 10
                draw(T("export.footer"), monoFont, .gray)
            }
            return url
        } catch {
            return nil
        }
    }
}
