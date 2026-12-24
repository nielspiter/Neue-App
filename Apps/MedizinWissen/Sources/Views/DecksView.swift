import SwiftUI
import SwiftData
import PhotoCore

/// „Skripte“: Fächer-Regal (je Fach ein Regalbrett mit Stapeln, Höhe des grünen Teils = sicher gewusst) und Suche in allen Karten.
struct DecksView: View {
    let onScan: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Deck.created, order: .reverse) private var decks: [Deck]
    @Query private var cards: [StudyCard]
    @State private var search = ""
    @State private var selected: StudyCard?
    @State private var creating = false
    @State private var path: [UUID] = []

    private var subjects: [String] {
        var seen: [String] = []
        for deck in decks where !seen.contains(deck.subject) { seen.append(deck.subject) }
        return seen
    }

    private var query: String { search.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var hits: [StudyCard] { cards.filter { $0.matches(query) } }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    if decks.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(T("decks.empty")).foregroundStyle(Palette.muted)
                            Button(T("start.empty.button"), action: onScan).buttonStyle(.ink)
                            SampleButton()
                        }
                        .bogenFeld()
                    } else if !query.isEmpty {
                        results
                    } else {
                        ForEach(subjects, id: \.self) { subject in
                            shelf(subject, decks.filter { $0.subject == subject })
                        }
                    }
                }
                .padding(20)
                .padding(.bottom, 40)
            }
            .bogenHintergrund()
            .navigationTitle(T("decks.title"))
            .searchable(text: $search, prompt: Text(T("decks.search")))
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { creating = true } label: { Image(systemName: "plus") }
                        .accessibilityLabel(T("deck.new"))
                }
            }
            .navigationDestination(for: UUID.self) { id in
                if let deck = decks.first(where: { $0.id == id }) { DeckDetailView(deck: deck) }
            }
            .sheet(item: $selected) { card in
                CardDetailSheet(card: card) { delete(card) }
            }
            .sheet(isPresented: $creating) {
                DeckEditor(title: T("deck.new"), name: "", subject: "other") { name, subject in
                    let deck = Deck(title: name, subject: subject)
                    context.insert(deck)
                    try? context.save()
                    path = [deck.id]
                }
            }
            .task {
                // Nur für Bildschirmfotos (`-shotDeck YES`, `-shotCard YES`).
                try? await Task.sleep(for: .milliseconds(800))
                if UserDefaults.standard.bool(forKey: "shotDeck"), let deck = decks.first { path = [deck.id] }
                if UserDefaults.standard.bool(forKey: "shotCard") { selected = cards.first { $0.isQuestion } }
            }
        }
    }

    private func delete(_ card: StudyCard) {
        selected = nil
        afterDismissal {
            context.delete(card)
            try? context.save()
        }
    }

    @ViewBuilder private var results: some View {
        if hits.isEmpty {
            Text(T("decks.search.none", query)).foregroundStyle(Palette.muted)
        }
        LazyVStack(alignment: .leading, spacing: 10) {
            ForEach(hits) { card in
                Button { selected = card } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(card.front).foregroundStyle(Palette.ink)
                        Text(card.deck?.title ?? "").font(.caption).foregroundStyle(Palette.muted)
                    }
                    .multilineTextAlignment(.leading)
                    .bogenFeld(padding: 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func shelf(_ subject: String, _ items: [Deck]) -> some View {
        let all = items.flatMap(\.cards)
        return VStack(alignment: .leading, spacing: 10) {
            PairRow {
                Text(Subjects.title(subject)).font(.headline).foregroundStyle(Palette.ink)
            } trailing: {
                Text(T("decks.secure", Repetition.securePercent(all)))
                    .font(.footnote.monospacedDigit().weight(.semibold))
                    .foregroundStyle(Palette.accentText)
            }
            if typeSize.isAccessibilitySize {
                // Buchrücken sind zu schmal für sehr große Schrift: dann Zeilen.
                ForEach(items) { deck in
                    NavigationLink(value: deck.id) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(deck.title).foregroundStyle(Palette.ink)
                            Text(TN("decks.count", deck.cards.count)).font(.footnote).foregroundStyle(Palette.muted)
                        }
                        .multilineTextAlignment(.leading)
                        .bogenFeld(padding: 14)
                    }
                    .buttonStyle(.plain)
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .bottom, spacing: 12) {
                        ForEach(items) { deck in
                            NavigationLink(value: deck.id) { spine(deck) }
                                .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 2)
                }
                Capsule().fill(Palette.line).frame(height: 2)
            }
        }
    }

    /// Ein Stapel als Buchrücken: Höhe nach Kartenzahl, grüner Anteil = sicher gewusst.
    private func spine(_ deck: Deck) -> some View {
        let height = CGFloat(min(200, 120 + deck.cards.count * 4))
        let secure = CGFloat(Repetition.securePercent(deck.cards)) / 100
        return ZStack(alignment: .bottom) {
            Rectangle().fill(Palette.card)
            Rectangle().fill(Palette.blueSoft).frame(height: height * secure)
            VStack(alignment: .leading, spacing: 4) {
                Text(deck.title).font(.footnote.weight(.semibold)).foregroundStyle(Palette.ink).lineLimit(4)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Text(TN("decks.count", deck.cards.count)).font(.caption2.monospacedDigit()).foregroundStyle(Palette.muted)
            }
            .padding(10)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .frame(width: 128, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Palette.line, lineWidth: 1))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([deck.title, TN("decks.count", deck.cards.count), T("decks.secure", Repetition.securePercent(deck.cards))].joined(separator: ", "))
    }
}

extension StudyCard {
    /// Suche in Frage, Antwort, Fallbeschreibung und Antwortmöglichkeiten, ohne auf Akzente oder Großschreibung zu achten.
    func matches(_ query: String) -> Bool {
        !query.isEmpty && ([front, back, vignette] + options).contains { $0.localizedStandardContains(query) }
    }
}

/// Name und Fach eines Stapels.
struct DeckEditor: View {
    let title: String
    @State var name: String
    @State var subject: String
    let onSave: (String, String) -> Void
    @Environment(\.dismiss) private var dismiss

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
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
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

/// Ein Stapel: lernen, Karten ansehen, schreiben, ändern, löschen, für Anki ausgeben.
struct DeckDetailView: View {
    let deck: Deck
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var session: LearnSession?
    @State private var selected: StudyCard?
    @State private var confirmDelete = false
    @State private var editingDeck = false
    @State private var adding = false
    @State private var exportURL: URL?

    private var sorted: [StudyCard] { deck.cards.sorted { ($0.due, $0.front) < ($1.due, $1.front) } }

    private func mark(_ card: StudyCard) -> Kaestchen.Mark {
        if card.box >= 3 { return .crossed }
        return card.timesWrong > 0 && card.box == 0 ? .wrong : .empty
    }

    var body: some View {
        List {
            Section {
                Button(T("deck.learnAll")) { session = LearnSession(cards: deck.cards.shuffled()) }
                    .fontWeight(.semibold)
                    .disabled(deck.cards.isEmpty)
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
                    for i in offsets where current.indices.contains(i) { context.delete(current[i]) }
                    try? context.save()
                    refreshExport()
                }
                Button { adding = true } label: { Label(T("card.new"), systemImage: "plus") }
            } header: {
                Text(T("deck.cards"))
            }
            if !deck.termNames.isEmpty {
                Section(T("result.terms")) {
                    ForEach(Array(zip(deck.termNames, deck.termShorts).enumerated()), id: \.offset) { _, term in
                        DisclosureGroup(term.0) {
                            Text(term.1).font(.subheadline).foregroundStyle(Palette.muted)
                        }
                    }
                }
            }
            if let exportURL, !deck.cards.isEmpty {
                Section {
                    ShareLink(item: exportURL) {
                        Label(T("deck.export"), systemImage: "square.and.arrow.up")
                    }
                } footer: {
                    Text(T("deck.export.footer"))
                }
            }
            Section {
                Button(T("deck.delete"), role: .destructive) { confirmDelete = true }
            }
        }
        .scrollContentBackground(.hidden)
        .bogenHintergrund()
        .navigationTitle(deck.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .primaryAction) { Button(T("result.edit")) { editingDeck = true } } }
        .onAppear(perform: refreshExport)
        .confirmationDialog(T("deck.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("deck.delete"), role: .destructive) {
                let deck = self.deck
                let context = self.context
                dismiss()
                afterDismissal {
                    context.delete(deck)
                    try? context.save()
                }
            }
        }
        .sheet(isPresented: $editingDeck) {
            DeckEditor(title: T("result.edit"), name: deck.title, subject: deck.subject) { name, subject in
                deck.title = name
                deck.subject = subject
                try? context.save()
                refreshExport()
            }
        }
        .sheet(isPresented: $adding) {
            CardEditor(title: T("card.new"), fields: CardFields()) { fields in
                let card = StudyCard(front: fields.front, back: fields.back)
                card.isOwn = true
                deck.add(card)
                try? context.save()
                refreshExport()
            }
        }
        .sheet(item: $selected, onDismiss: refreshExport) { card in
            CardDetailSheet(card: card) {
                selected = nil
                afterDismissal {
                    context.delete(card)
                    try? context.save()
                    refreshExport()
                }
            }
        }
        .fullScreenCover(item: $session) { session in
            LearnView(cards: session.cards, onClose: { self.session = nil })
        }
    }

    private func cardRow(_ card: StudyCard) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Kaestchen(state: mark(card), size: 18)
            VStack(alignment: .leading, spacing: 2) {
                Text(card.front).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                Text(card.isQuestion ? T("learn.question") : T("learn.card"))
                    .font(.caption).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 0)
            if card.needsCheck {
                Image(systemName: "exclamationmark.circle.fill")
                    .foregroundStyle(Palette.redText)
                    .accessibilityLabel(T("learn.check"))
            }
        }
        .contentShape(Rectangle())
    }

    /// Die Datei muss immer dem Stand des Stapels entsprechen.
    private func refreshExport() { exportURL = AnkiExport.file(for: deck) }
}

/// Stapel als Textdatei für Anki (Tab-getrennt: Vorderseite, Rückseite). Wird nur auf dem Gerät erzeugt.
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
                back = "\(letters[min(max(card.correctIndex, 0), 4)]) · \(card.back)"
            }
            lines.append(clean(front) + "\t" + clean(back))
        }
        return lines.joined(separator: "\n") + "\n"
    }

    static func file(for deck: Deck) -> URL? {
        let name = deck.title.components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }.joined(separator: "-")
        let url = folder.appendingPathComponent("TintaTempo-\(name.isEmpty ? "Anki" : String(name.prefix(60))).txt")
        do {
            // Nur die Datei des gerade offenen Stapels aufheben.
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
