import SwiftUI
import SwiftData
import PhotoCore

/// „Skripte“: Fächer-Regal (je Fach ein Regalbrett mit Stapeln, Höhe des blauen Teils = sicher gewusst).
struct DecksView: View {
    let onScan: () -> Void
    @Query(sort: \Deck.created, order: .reverse) private var decks: [Deck]

    private var subjects: [String] {
        var seen: [String] = []
        for deck in decks where !seen.contains(deck.subject) { seen.append(deck.subject) }
        return seen
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    if decks.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(T("decks.empty")).foregroundStyle(Palette.muted)
                            Button(T("start.empty.button"), action: onScan).buttonStyle(.primary)
                        }
                        .bogenFeld()
                    }
                    ForEach(subjects, id: \.self) { subject in
                        shelf(subject, decks.filter { $0.subject == subject })
                    }
                }
                .padding(20)
                .padding(.bottom, 80)
            }
            .bogenHintergrund()
            .navigationTitle(T("decks.title"))
            .navigationDestination(for: UUID.self) { id in
                if let deck = decks.first(where: { $0.id == id }) { DeckDetailView(deck: deck) }
            }
        }
    }

    private func shelf(_ subject: String, _ items: [Deck]) -> some View {
        let all = items.flatMap(\.cards)
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(Subjects.title(subject)).font(.headline).foregroundStyle(Palette.ink)
                Spacer()
                Text(T("decks.secure", Repetition.securePercent(all)))
                    .font(.caption.monospacedDigit().weight(.semibold))
                    .foregroundStyle(Palette.blue)
            }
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

    /// Ein Stapel als Buchrücken: Höhe nach Kartenzahl, blauer Anteil = sicher gewusst.
    private func spine(_ deck: Deck) -> some View {
        let height = CGFloat(min(180, 90 + deck.cards.count * 4))
        let secure = CGFloat(Repetition.securePercent(deck.cards)) / 100
        return ZStack(alignment: .bottom) {
            Rectangle().fill(Palette.card)
            Rectangle().fill(Palette.blueSoft).frame(height: height * secure)
            VStack(alignment: .leading, spacing: 4) {
                Text(deck.title).font(.caption.weight(.bold)).foregroundStyle(Palette.ink).lineLimit(4)
                Spacer(minLength: 0)
                Text(T("decks.count", deck.cards.count)).font(.caption2.monospacedDigit()).foregroundStyle(Palette.muted)
            }
            .padding(8)
        }
        .frame(width: 96, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous)).overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Palette.line, lineWidth: 1))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("decks.a11y", deck.title, deck.cards.count, Repetition.securePercent(deck.cards)))
    }
}

/// Ein Stapel: alle Karten, lernen, löschen.
struct DeckDetailView: View {
    let deck: Deck
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var session: LearnSession?
    @State private var confirmDelete = false
    @State private var exportURL: URL?

    private func mark(_ card: StudyCard) -> Kaestchen.Mark {
        if card.box >= 3 { return .crossed }
        return card.timesWrong > 0 && card.box == 0 ? .wrong : .empty
    }

    var body: some View {
        List {
            Section {
                Button(T("deck.learnAll")) { session = LearnSession(cards: deck.cards.shuffled()) }
                    .disabled(deck.cards.isEmpty)
                LabeledContent(T("deck.secure"), value: "\(Repetition.securePercent(deck.cards)) %")
                LabeledContent(T("deck.created"), value: deck.created.local(date: .abbreviated, time: .omitted))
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
            Section(T("deck.cards")) {
                ForEach(deck.cards.sorted { $0.due < $1.due }) { card in
                    HStack(alignment: .top, spacing: 10) {
                        Kaestchen(state: mark(card), size: 18)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(card.front).foregroundStyle(Palette.ink)
                            Text(card.isQuestion ? T("learn.question") : T("learn.card"))
                                .font(.caption).foregroundStyle(Palette.muted)
                        }
                    }
                }
                .onDelete { offsets in
                    let sorted = deck.cards.sorted { $0.due < $1.due }
                    for i in offsets { context.delete(sorted[i]) }
                    try? context.save()
                }
            }
            if let exportURL {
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
        .onAppear { exportURL = AnkiExport.file(for: deck) }
        .confirmationDialog(T("deck.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("deck.delete"), role: .destructive) {
                context.delete(deck)
                try? context.save()
                dismiss()
            }
        }
        .fullScreenCover(item: $session) { session in
            LearnView(cards: session.cards, onClose: { self.session = nil })
        }
    }
}

/// Stapel als Textdatei für Anki (Tab-getrennt: Vorderseite, Rückseite). Wird nur auf dem Gerät erzeugt.
enum AnkiExport {
    static func text(for deck: Deck) -> String {
        var lines = ["#separator:tab", "#html:false"]
        for card in deck.cards {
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
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("TintaTempo-\(name.isEmpty ? "Stapel" : name).txt")
        do {
            try text(for: deck).write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }

    private static func clean(_ s: String) -> String {
        s.replacingOccurrences(of: "\t", with: " ").replacingOccurrences(of: "\n", with: " ")
    }
}
