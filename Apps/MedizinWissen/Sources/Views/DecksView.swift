import SwiftUI
import SwiftData
import PhotoCore

/// „Skripte“: die eigenen Seiten als Vorschau, zuerst die mit offenen Stellen; ab acht Skripten nach Fächern. Dazu die Suche in allen Karten.
struct DecksView: View {
    let onScan: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Deck.created, order: .reverse) private var decks: [Deck]
    @Query private var cards: [StudyCard]
    @State private var search = ""
    @State private var isSearching = false
    @FocusState private var searchFocused: Bool
    @State private var selected: StudyCard?
    @State private var creating = false
    @State private var path: [UUID] = []
    /// Zuletzt gelöschte Karte aus der Suche, für „Rückgängig“.
    @State private var removed: CardBackup?
    @State private var saveFailed = false
    @State private var deleteFailed = false

    /// Ab so vielen Skripten stehen sie nach Fächern.
    private static let groupedFrom = 8

    private var sorted: [Deck] {
        decks.map { deck in (deck: deck, due: deck.cards.filter { $0.isDue() }.map(\.due).min() ?? .distantFuture) }
            .sorted { $0.due < $1.due }
            .map { $0.deck }
    }

    private var subjects: [String] {
        var seen: [String] = []
        for deck in sorted where !seen.contains(deck.subject) { seen.append(deck.subject) }
        return seen
    }

    private var query: String { search.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var hits: [StudyCard] { cards.filter { $0.matches(query) } }
    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 18, alignment: .top), count: typeSize.isAccessibilitySize ? 1 : 2)
    }

    var body: some View {
        GeometryReader { stack(bottom: $0.safeAreaInsets.bottom) }
    }

    private func stack(bottom: CGFloat) -> some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    if decks.isEmpty {
                        VStack(alignment: .leading, spacing: 14) {
                            Text(T("decks.empty")).foregroundStyle(Palette.muted)
                            Button(T("start.empty.button"), action: onScan).buttonStyle(.ink)
                            SampleButton()
                        }
                    } else if !query.isEmpty {
                        results
                    } else if decks.count >= Self.groupedFrom {
                        ForEach(subjects, id: \.self) { subject in
                            VStack(alignment: .leading, spacing: 12) {
                                Text(Subjects.title(subject)).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink)
                                grid(sorted.filter { $0.subject == subject })
                            }
                        }
                    } else {
                        grid(sorted)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Palette.margin)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if let removed {
                    CardUndoBar(onUndo: {
                        if removed.restore(in: context) { self.removed = nil } else { saveFailed = true }
                    }, onClose: { self.removed = nil })
                    .padding(.horizontal, Palette.margin)
                    .padding(.vertical, 8)
                    .background(Palette.paper)
                }
            }
            .saveFailedAlert($saveFailed)
            .saveFailedAlert($deleteFailed, text: T("delete.failed"))
            .topCover()
            .bogenHintergrund()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let deck = decks.first(where: { $0.id == id }) { DeckDetailView(deck: deck, onDeleteFailed: { deleteFailed = true }).modifier(AboveTabBar(outer: bottom)) }
            }
            .sheet(item: $selected) { card in
                CardDetailSheet(card: card) { delete(card) }
            }
            .sheet(isPresented: $creating) {
                DeckEditor(title: T("deck.new"), name: "", subject: "other") { name, subject in
                    let deck = Deck(title: name, subject: subject)
                    context.insert(deck)
                    if !StudyStore.keep(context) { afterDismissal { saveFailed = true } }
                    path = [deck.id]
                }
            }
            .task {
                // Nur für Bildschirmfotos (`-shotDeck YES`, `-shotCard YES`).
                try? await Task.sleep(for: .milliseconds(800))
                // Die Nieren-Seite mit der Abbildung; Diabetes zeigen schon die Bilder vom Lernen.
                let shown = decks.first { $0.subject == "physiology" } ?? decks.first
                if UserDefaults.standard.bool(forKey: "shotDeck"), let deck = shown { path = [deck.id] }
                if UserDefaults.standard.bool(forKey: "shotCard") { selected = shown?.cards.first { $0.isQuestion } }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                PageTitle(T("decks.title"))
                Spacer(minLength: 8)
                if !decks.isEmpty {
                    RoundButton(symbol: isSearching ? "xmark" : "magnifyingglass", label: isSearching ? T("common.cancel") : T("decks.search")) {
                        isSearching.toggle()
                        search = ""
                        searchFocused = isSearching
                    }
                }
                RoundButton(symbol: "plus", label: T("deck.new")) { creating = true }
            }
            if isSearching {
                TextField(T("decks.search"), text: $search)
                    .focused($searchFocused)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                    .padding(.horizontal, 16)
                    .frame(minHeight: 48)
                    .background(Palette.card, in: Capsule())
                    .overlay(Capsule().stroke(Palette.line, lineWidth: 1))
            }
        }
    }

    private func delete(_ card: StudyCard) {
        selected = nil
        afterDismissal {
            // Zweimal schnell getippt: „Rückgängig“ vom ersten Mal bleibt stehen.
            guard !card.isGone else { return }
            removed = StudyStore.remove(card, in: context)
            deleteFailed = removed == nil
        }
    }

    @ViewBuilder private var results: some View {
        if hits.isEmpty {
            Text(T("decks.search.none", query)).foregroundStyle(Palette.muted)
        }
        LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(hits) { card in
                Button { selected = card } label: {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(card.front.glued).foregroundStyle(Palette.ink)
                        Text(card.deck?.title ?? "").font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    .multilineTextAlignment(.leading)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func grid(_ items: [Deck]) -> some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 30) {
            ForEach(items) { deck in
                NavigationLink(value: deck.id) { tile(deck) }
                    .buttonStyle(.plain)
            }
        }
    }

    private func tile(_ deck: Deck) -> some View {
        let due = Repetition.dueCards(deck.cards)
        return VStack(alignment: .leading, spacing: 2) {
            // Eine Spalte (größte Schrift): nur der obere Teil, sonst füllt ein Foto den ganzen Bildschirm.
            if typeSize.isAccessibilitySize {
                DeckPreview(deck: deck).frame(height: 240).padding(.bottom, 10)
            } else {
                DeckPreview(deck: deck).aspectRatio(1 / PageTile.ratio, contentMode: .fit).padding(.bottom, 10)
            }
            Text(deck.title).font(.body.weight(.semibold)).foregroundStyle(Palette.ink).lineLimit(2)
            Text(DeckStatus.text(deck, due: due))
                .font(.subheadline.weight(due.isEmpty ? .regular : .semibold))
                .foregroundStyle(due.isEmpty ? Palette.muted : Palette.ink)
        }
        .multilineTextAlignment(.leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([deck.title, Subjects.title(deck.subject), DeckStatus.text(deck, due: due), T("decks.secure", Repetition.securePercent(deck.cards))].joined(separator: ", "))
        .accessibilityAddTraits(.isButton)
    }
}

/// Wann in einem Skript wieder etwas verdeckt wird. Gezählt werden Fragen, wie im Titel von „Lernen“.
enum DeckStatus {
    static func text(_ deck: Deck, due: [StudyCard], now: Date = .now) -> String {
        if !due.isEmpty { return TN("decks.due", due.count) }
        guard let next = Repetition.nextUp(deck.cards, now: now) else { return T("decks.count.none") }
        let days = Repetition.daysLeft(until: next.date, now: now) ?? 0
        let day: String
        if days <= 1 {
            day = NextDay.name(next.date, now: now)
        } else {
            day = days < 7 ? T("day.weekday", next.date.local(.dateTime.weekday(.wide))) : T("day.on", next.date.local(.dateTime.day().month(.abbreviated)))
        }
        return T("decks.next", next.count, day)
    }
}

/// Foto der ersten Seite mit ihren Streifen: An Überschriften und Abbildungen erkennt man sie wieder.
/// Ohne Foto steht ein Blatt mit den eigenen Fragen da.
struct DeckPreview: View {
    let deck: Deck
    /// Schrift der Fragen auf einem Blatt ohne Foto.
    var textSize: CGFloat = 14

    var body: some View {
        Group {
            if let number = deck.pageNumbers.first {
                PageTile(page: deck.page(number), marks: deck.marks(page: number))
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(deck.cards.prefix(5)) { card in
                        Text(card.front).font(.system(size: textSize, design: .serif)).foregroundStyle(Palette.ink).lineLimit(2)
                    }
                }
                .padding(textSize + 2)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            }
        }
        .shadow(color: Color(hex: 0x141822, opacity: 0.10), radius: 9, y: 4)
        .accessibilityHidden(true)
    }
}

extension StudyCard {
    /// Suche in Frage, Antwort, Fallbeschreibung und Antwortmöglichkeiten, ohne auf Akzente oder Großschreibung zu achten.
    func matches(_ query: String) -> Bool {
        !query.isEmpty && ([front, back, vignette] + options).contains { $0.localizedStandardContains(query) }
    }
}

/// Name und Fach eines Skripts.
struct DeckEditor: View {
    let title: String
    @State var name: String
    @State var subject: String
    let onSave: (String, String) -> Void
    private let original: (name: String, subject: String)
    @State private var confirmClose = false
    @Environment(\.dismiss) private var dismiss

    init(title: String, name: String, subject: String, onSave: @escaping (String, String) -> Void) {
        self.title = title
        _name = State(initialValue: name)
        _subject = State(initialValue: subject)
        original = (name, subject)
        self.onSave = onSave
    }

    private var hasChanges: Bool { name != original.name || subject != original.subject }

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                Section { TextField(T("deck.name"), text: $name) }
                Section {
                    Picker(T("practice.subject"), selection: $subject) {
                        ForEach(Subjects.all, id: \.self) { Text(Subjects.title($0)).tag($0) }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .bogenHintergrund()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(hasChanges)
            .confirmationDialog(T("edit.discard"), isPresented: $confirmClose, titleVisibility: .visible) {
                Button(T("edit.discard.confirm"), role: .destructive) { dismiss() }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) {
                        if hasChanges { confirmClose = true } else { dismiss() }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        onSave(trimmed, subject)
                        dismiss()
                    }
                    .disabled(trimmed.isEmpty)
                }
            }
        }
    }
}

/// Ein Skript: lernen, Karten ansehen, schreiben, ändern, löschen, für Anki ausgeben.
struct DeckDetailView: View {
    let deck: Deck
    /// Beim Löschen ist diese Seite schon zu: Scheitert es, sagt es die Seite davor.
    let onDeleteFailed: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var session: LearnSession?
    @State private var selected: StudyCard?
    @State private var confirmDelete = false
    @State private var editingDeck = false
    @State private var adding = false
    @State private var exportURL: URL?
    @State private var photoHeight: CGFloat = 0
    @State private var removed: [CardBackup] = []
    @State private var saveFailed = false
    @State private var deleteFailed = false

    private var sorted: [StudyCard] { deck.cards.sorted { ($0.due, $0.front) < ($1.due, $1.front) } }

    private func mark(_ card: StudyCard) -> MiniStrip.Mark {
        if card.isDue() { return .covered }
        return card.lastAnswer == 0 ? .wrong : .known
    }

    var body: some View {
        GeometryReader { geo in list(photoWidth: max(geo.size.width - 2 * Palette.margin, 1), gap: Self.gap(photo: photoHeight, room: geo.size.height)) }
            .bogenHintergrund()
    }

    /// Höhe des Knopfbereichs unten (`bottomArea`).
    private static let buttonArea: CGFloat = 82

    /// Passt unter das Foto keine ganze Zeile mehr, beginnt die Liste erst unter dem Knopf: Sonst steht dort nur ein weißer Kartenrand.
    static func gap(photo: CGFloat, room: CGFloat) -> CGFloat {
        let left = room - buttonArea - photo
        return photo > 0 && left > 0 && left < 100 ? left : 0
    }

    private var photoReader: some View {
        GeometryReader { geo in
            Color.clear.onChange(of: geo.size.height, initial: true) { _, height in photoHeight = height }
        }
    }

    /// Das Foto ist genau so breit wie der Knopf unten, unabhängig vom Rand, den iOS der Liste gibt.
    private func list(photoWidth: CGFloat, gap: CGFloat) -> some View {
        List {
            if !deck.pageNumbers.isEmpty {
                Section {
                    ForEach(deck.pageNumbers, id: \.self) { number in
                        SheetView(page: deck.page(number), marks: deck.marks(page: number), label: T("source.photo.a11y", number), bleeds: false)
                            .frame(width: photoWidth)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .background { if deck.pageNumbers.count == 1 { photoReader } }
                            .padding(.bottom, gap)
                    }
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
                .listRowSeparator(.hidden)
            }
            Section {
                LabeledContent(T("practice.subject"), value: Subjects.title(deck.subject))
                LabeledContent(T("deck.secure"), value: "\(Repetition.securePercent(deck.cards)) %")
                LabeledContent(T("deck.created"), value: deck.created.local(date: .abbreviated, time: .omitted))
                if !deck.note.isEmpty { Text(deck.note).font(.footnote).foregroundStyle(Palette.muted) }
            }
            Section {
                ForEach(sorted) { card in
                    Button { selected = card } label: { cardRow(card) }
                        .buttonStyle(.plain)
                }
                .onDelete { offsets in
                    let current = sorted
                    let gone = offsets.filter { current.indices.contains($0) }
                    removed = gone.compactMap { StudyStore.remove(current[$0], in: context) }
                    deleteFailed = removed.count < gone.count
                    refreshExport()
                }
                Button { adding = true } label: { Label(T("card.new"), systemImage: "plus").foregroundStyle(Palette.ink) }
            } header: {
                Text(T("deck.cards"))
            }
            if !deck.termNames.isEmpty {
                Section {
                    ForEach(Array(zip(deck.termNames, deck.termShorts).enumerated()), id: \.offset) { _, term in
                        DisclosureGroup(term.0) {
                            Text(term.1).font(.subheadline).foregroundStyle(Palette.muted)
                        }
                    }
                } header: {
                    Text(T("result.terms"))
                } footer: {
                    Text(T("result.terms.note"))
                }
            }
            if let exportURL, !deck.cards.isEmpty {
                Section {
                    ShareLink(item: exportURL) {
                        Label(T("deck.export"), systemImage: "square.and.arrow.up").foregroundStyle(Palette.ink)
                    }
                } footer: {
                    Text(T("deck.export.footer"))
                }
            }
            Section {
                Button(T("deck.delete"), role: .destructive) { confirmDelete = true }.foregroundStyle(Palette.redText)
            }
        }
        .scrollContentBackground(.hidden)
        // Kein Leerraum über dem Foto.
        .contentMargins(.top, 0, for: .scrollContent)
        .bogenHintergrund()
        .navigationTitle(deck.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .primaryAction) { Button(T("result.edit")) { editingDeck = true } } }
        .bottomArea {
            VStack(spacing: 8) {
                if !removed.isEmpty { CardUndoBar(onUndo: restore, onClose: { removed = [] }) }
                Button(T("deck.learnAll")) { session = LearnSession(cards: deck.cards.shuffled()) }
                    .buttonStyle(.ink)
                    .disabled(deck.cards.isEmpty)
            }
        }
        .saveFailedAlert($saveFailed)
        .saveFailedAlert($deleteFailed, text: T("delete.failed"))
        .onAppear(perform: refreshExport)
        .task { await PlaceSearch.run(deck, in: context) }
        .confirmationDialog(T("deck.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("deck.delete"), role: .destructive) {
                let deck = self.deck
                let context = self.context
                let onDeleteFailed = self.onDeleteFailed
                dismiss()
                afterDismissal {
                    if StudyStore.delete(deck, in: context) { AnkiExport.removeFiles() } else { onDeleteFailed() }
                }
            }
        }
        .sheet(isPresented: $editingDeck) {
            DeckEditor(title: T("result.edit"), name: deck.title, subject: deck.subject) { name, subject in
                deck.title = name
                deck.subject = subject
                if !StudyStore.keep(context) { afterDismissal { saveFailed = true } }
                refreshExport()
            }
        }
        .sheet(isPresented: $adding) {
            CardEditor(title: T("card.new"), fields: CardFields()) { fields in
                let card = StudyCard(front: fields.front, back: fields.back)
                card.isOwn = true
                deck.add(card)
                if !StudyStore.keep(context) { afterDismissal { saveFailed = true } }
                refreshExport()
            }
        }
        .sheet(item: $selected, onDismiss: refreshExport) { card in
            CardDetailSheet(card: card) {
                selected = nil
                afterDismissal {
                    // Zweimal schnell getippt: „Rückgängig“ vom ersten Mal bleibt stehen.
                    guard !card.isGone else { return }
                    removed = [StudyStore.remove(card, in: context)].compactMap { $0 }
                    deleteFailed = removed.isEmpty
                    refreshExport()
                }
            }
        }
        .fullScreenCover(item: $session) { session in
            LearnView(cards: session.cards, onClose: { self.session = nil })
        }
    }

    private func restore() {
        let open = removed.filter { !$0.restore(in: context) }
        removed = open
        if !open.isEmpty { saveFailed = true }
        refreshExport()
    }

    private func cardRow(_ card: StudyCard) -> some View {
        HStack(alignment: .top, spacing: 10) {
            MiniStrip(mark: mark(card)).padding(.top, 4)
            VStack(alignment: .leading, spacing: 2) {
                Text(card.front.glued).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                Text(card.isQuestion ? T("learn.question") : T("learn.card"))
                    .font(.caption).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 0)
            if card.needsCheck {
                Image(systemName: "exclamationmark.circle")
                    .foregroundStyle(Palette.redText)
                    .accessibilityLabel(T("learn.check"))
            }
        }
        .contentShape(Rectangle())
    }

    /// Die Datei muss immer dem Stand des Skripts entsprechen.
    private func refreshExport() { exportURL = AnkiExport.file(for: deck) }
}

/// Skript als Textdatei für Anki (Tab-getrennt: Vorderseite, Rückseite). Wird nur auf dem Gerät erzeugt.
enum AnkiExport {
    static func text(for deck: Deck) -> String {
        var lines = ["#separator:tab", "#html:false"]
        for card in deck.cards.sorted(by: { ($0.isQuestion ? 1 : 0, $0.front) < ($1.isQuestion ? 1 : 0, $1.front) }) {
            var front = card.front
            var back = card.back
            if card.isQuestion {
                let letters = ["A", "B", "C", "D", "E"]
                let options = card.options.enumerated().map { "\(letters[min($0.offset, 4)]) \($0.element)" }
                front = ([card.vignette, card.front] + options).filter { !$0.isEmpty }.joined(separator: " · ")
                back = [letters[min(max(card.correctIndex, 0), 4)], card.back].filter { !$0.isEmpty }.joined(separator: " · ")
            }
            let notes = notes(for: card)
            if !notes.isEmpty { back += " (" + notes.joined(separator: " ") + ")" }
            lines.append(clean(front) + "\t" + clean(back))
        }
        return lines.joined(separator: "\n") + "\n"
    }

    /// Was die Karte in der App kennzeichnet, steht auch in der Datei: Dort fehlt sonst jeder Hinweis auf eine unsichere Antwort.
    static func notes(for card: StudyCard) -> [String] {
        guard !card.isOwn else { return [] }
        var notes: [String] = []
        if card.needsCheck { notes.append(T("learn.check")) }
        if !card.fromMaterial { notes.append(T("learn.source.general") + ".") }
        if card.isQuoteMissing { notes.append(T("source.missing")) }
        return notes
    }

    static func file(for deck: Deck) -> URL? {
        let name = deck.title.components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }.joined(separator: "-")
        let url = folder.appendingPathComponent("TintaTempo-\(name.isEmpty ? "Anki" : String(name.prefix(60))).txt")
        do {
            // Nur die Datei des gerade offenen Skripts aufheben.
            removeFiles()
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try text(for: deck).write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }

    static var folder: URL { FileManager.default.temporaryDirectory.appendingPathComponent("AnkiExport", isDirectory: true) }

    static func removeFiles() { try? FileManager.default.removeItem(at: folder) }

    /// Eine Karte je Zeile. Felder mit Anführungszeichen (oder `#` am Anfang, das Anki als Kommentar liest) stehen nach
    /// der Anki-Anleitung selbst in Anführungszeichen, innere werden verdoppelt.
    static func clean(_ s: String) -> String {
        let line = s.components(separatedBy: .newlines).joined(separator: " ").replacingOccurrences(of: "\t", with: " ")
        guard line.contains("\"") || line.hasPrefix("#") else { return line }
        return "\"" + line.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}
