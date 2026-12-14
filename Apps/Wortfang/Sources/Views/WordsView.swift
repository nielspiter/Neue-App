import SwiftUI
import PhotoCore

/// „Wörter“: alle Wörter der Lernsprache, durchsuchbar, Filter „bitte prüfen“ und „heute dran“.
struct WordsView: View {
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @State private var search = ""
    @State private var filter = "all"
    @State private var editing: WordCard?

    private var words: [WordCard] {
        let now = CoreClock.now
        let all = store.words(language: target)
        let filtered: [WordCard]
        switch filter {
        case "review": filtered = all.filter(\.needsReview)
        case "due": filtered = all.filter { $0.due <= now }
        default: filtered = all
        }
        let query = search.trimmingCharacters(in: .whitespaces).lowercased()
        let found = query.isEmpty ? filtered : filtered.filter {
            $0.display.lowercased().contains(query) || $0.translation.lowercased().contains(query)
        }
        return found.sorted { $0.lemma.localizedCaseInsensitiveCompare($1.lemma) == .orderedAscending }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker(T("words.filter"), selection: $filter) {
                        Text(T("words.filter.all")).tag("all")
                        Text(T("words.filter.due")).tag("due")
                        Text(T("words.filter.review")).tag("review")
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                }
                Section {
                    if words.isEmpty {
                        Text(T("words.empty")).foregroundStyle(Stil.leise)
                    }
                    ForEach(words) { word in
                        HStack(spacing: Stil.abstand) {
                            WordRow(word: word, onEdit: { editing = word })
                            FachZeichen(box: word.box)
                        }
                    }
                    .onDelete { offsets in
                        let list = words
                        for index in offsets { store.deleteWord(list[index].id) }
                    }
                } footer: {
                    Text(T("words.footer", store.words(language: target).count))
                }
            }
            .scrollContentBackground(.hidden)
            .wortGrund()
            .navigationTitle(T("words.title"))
            .searchable(text: $search, prompt: T("words.search"))
            .sheet(item: $editing) { word in
                WordEditSheet(word: word, onSave: { store.update($0) }, onDelete: { store.deleteWord(word.id) })
            }
        }
    }
}

/// Fach im Karteikasten als fünf kleine Striche (gefüllt bis zum aktuellen Fach).
struct FachZeichen: View {
    let box: Int

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<Wiederholung.abstaende.count, id: \.self) { index in
                Rectangle()
                    .fill(index <= box ? Stil.akzent : Stil.linie)
                    .frame(width: 4, height: 12)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("word.box.a11y", box + 1))
    }
}

/// Wort ändern: Grundform, Artikel, Mehrzahl, Satz, Übersetzung. Speichern bestätigt das Wort („bitte prüfen“ entfällt).
struct WordEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft: WordCard
    let onSave: (WordCard) -> Void
    let onDelete: (() -> Void)?

    init(word: WordCard, onSave: @escaping (WordCard) -> Void, onDelete: (() -> Void)? = nil) {
        _draft = State(initialValue: word)
        self.onSave = onSave
        self.onDelete = onDelete
    }

    var body: some View {
        NavigationStack {
            Form {
                WordFields(lemma: $draft.lemma, article: $draft.article, plural: $draft.plural, example: $draft.example,
                           exampleTranslation: $draft.exampleTranslation, translation: $draft.translation)
                if draft.needsReview {
                    Section {
                        Text(T("edit.review.hint")).foregroundStyle(Stil.signal)
                    }
                }
                if let onDelete {
                    Section {
                        Button(T("edit.delete"), role: .destructive) {
                            onDelete()
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle(T("edit.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        var word = draft
                        word.needsReview = false
                        onSave(word)
                        dismiss()
                    }
                    .disabled(draft.lemma.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

/// Eingabefelder eines Worts (für gespeicherte und frisch gefangene Wörter).
struct WordFields: View {
    @Binding var lemma: String
    @Binding var article: String
    @Binding var plural: String
    @Binding var example: String
    @Binding var exampleTranslation: String
    @Binding var translation: String

    var body: some View {
        Section {
            TextField(T("edit.article"), text: $article)
                .textInputAutocapitalization(.never)
            TextField(T("edit.lemma"), text: $lemma)
                .textInputAutocapitalization(.never)
            TextField(T("edit.plural"), text: $plural)
                .textInputAutocapitalization(.never)
        } header: {
            Text(T("edit.section.word"))
        }
        Section {
            TextField(T("edit.translation"), text: $translation)
        } header: {
            Text(T("edit.section.translation"))
        }
        Section {
            TextField(T("edit.example"), text: $example, axis: .vertical)
            TextField(T("edit.exampleTranslation"), text: $exampleTranslation, axis: .vertical)
        } header: {
            Text(T("edit.section.example"))
        }
    }
}
