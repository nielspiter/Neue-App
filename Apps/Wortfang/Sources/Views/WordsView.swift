import SwiftUI
import PhotoCore

/// „Wörter“ (Entwurf Wörter V2, Platz 1): die Merktreppe groß, darunter der Plan „heute · morgen · diese Woche“,
/// dann die Wortliste mit Stufe und nächstem Termin; unsichere Wörter gestempelt. Suche und Filter darüber.
struct WordsView: View {
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @State private var search = ""
    @State private var filter = "all"
    @State private var editing: WordCard?

    private var alle: [WordCard] { store.words(language: target) }

    private var words: [WordCard] {
        let now = CoreClock.now
        let filtered: [WordCard]
        switch filter {
        case "review": filtered = alle.filter(\.needsReview)
        case "due": filtered = alle.filter { $0.due <= now }
        default: filtered = alle
        }
        let query = search.trimmingCharacters(in: .whitespaces).lowercased()
        let found = query.isEmpty ? filtered : filtered.filter {
            $0.display.lowercased().contains(query) || $0.translation.lowercased().contains(query)
        }
        return found.sorted { $0.lemma.localizedCaseInsensitiveCompare($1.lemma) == .orderedAscending }
    }

    var body: some View {
        let now = CoreClock.now
        let plan = Planvorschau.zaehle(alle, now: now)
        return ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                SeitenKopf(titel: T("words.title"), zusatz: T("words.collected", alle.count))
                MerktreppeBild(stufen: Merktreppe.stufen(alle), faellig: RundenPlan.faelligeZahl(alle, now: now))
                planBox(plan)
                suche
                liste(now: now)
            }
            .padding(.horizontal, Stil.rand)
            .padding(.vertical, 12)
        }
        .wortGrund()
        .sheet(item: $editing) { word in
            WordEditSheet(word: word, onSave: { store.update($0) }, onDelete: { store.deleteWord(word.id) })
        }
    }

    /// Drei Felder: heute · morgen · diese Woche.
    private func planBox(_ plan: Planvorschau) -> some View {
        HStack(spacing: 0) {
            planFeld(T("plan.today"), plan.heute)
            Rectangle().fill(Stil.linie).frame(width: Stil.strich)
            planFeld(T("plan.tomorrow"), plan.morgen)
            Rectangle().fill(Stil.linie).frame(width: Stil.strich)
            planFeld(T("plan.week"), plan.woche)
        }
        .fixedSize(horizontal: false, vertical: true)
        .wortFlaeche()
        .accessibilityElement(children: .combine)
    }

    private func planFeld(_ titel: String, _ zahl: Int) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Etikett(titel)
            Text("\(zahl)").schrift(.bandZahl).foregroundStyle(Stil.tinte)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var suche: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(Stil.leise).accessibilityHidden(true)
                TextField(T("words.search"), text: $search)
                    .schrift(.text)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
            }
            .padding(.horizontal, 10)
            .frame(minHeight: 44)
            .wortFlaeche()
            HStack(spacing: 6) {
                filterKnopf("all", T("words.filter.all"))
                filterKnopf("due", T("words.filter.due"))
                filterKnopf("review", T("words.filter.review"))
                Spacer(minLength: 0)
            }
        }
    }

    private func filterKnopf(_ id: String, _ titel: String) -> some View {
        let aktiv = filter == id
        return Button {
            filter = id
        } label: {
            Text(titel)
                .schrift(.notizStark)
                .foregroundStyle(aktiv ? Stil.aufAkzent : Stil.tinte)
                .lineLimit(1)
                .padding(.horizontal, 10)
                .frame(minHeight: 34)
                .background(aktiv ? Stil.akzent : Stil.karte)
                .overlay(Rectangle().stroke(Stil.linie, lineWidth: Stil.strich))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(aktiv ? .isSelected : [])
    }

    private func liste(now: Date) -> some View {
        VStack(spacing: 0) {
            if words.isEmpty {
                Text(T("words.empty")).schrift(.text).foregroundStyle(Stil.leise)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 12)
            }
            ForEach(words) { word in
                Button { editing = word } label: { WortZeile(word: word, now: now) }
                    .buttonStyle(.plain)
                Rectangle().fill(Stil.linie).frame(height: Stil.haar)
            }
            Text(T("words.footer", alle.count))
                .schrift(.notiz)
                .foregroundStyle(Stil.leise)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 10)
        }
    }
}

/// Zeile der Wortliste: Wort fett, Übersetzung leise, rechts „Stufe 3 · 21.12.“.
struct WortZeile: View {
    let word: WordCard
    let now: Date

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            VStack(alignment: .leading, spacing: 3) {
                (Text(word.display).font(SchriftRolle.textStark.font).foregroundColor(Stil.tinte)
                    + Text(" " + word.translation).font(SchriftRolle.text.font).foregroundColor(Stil.leise))
                    .fixedSize(horizontal: false, vertical: true)
                if word.needsReview { PruefStempel() }
            }
            Spacer(minLength: 8)
            Text(T("word.step", word.stufe) + " · " + termin)
                .schrift(.notizStark)
                .foregroundStyle(Stil.tinte)
                .lineLimit(1)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("catch.edit.hint"))
    }

    private var termin: String {
        if word.due <= now { return T("word.due.today") }
        return word.due.local(.dateTime.day().month(.twoDigits))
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
                Section {
                    SpickzettelBox(article: draft.article, plural: draft.plural, language: draft.language)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }
                Section {
                    HStack {
                        Text(T("word.step", draft.stufe)).schrift(.textStark)
                        Spacer()
                        Text(draft.due <= CoreClock.now ? T("word.due.today") : draft.due.local(date: .abbreviated, time: .omitted))
                            .schrift(.text)
                            .foregroundStyle(Stil.leise)
                    }
                } header: {
                    Etikett(T("stair.title"))
                }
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
            .scrollContentBackground(.hidden)
            .wortGrund()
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
