import SwiftUI
import PhotoCore

/// „Wörter“ (Astra 5-b „Persönliches Lexikon“, im Prägeband-Stil gebaut): Suche in beiden Sprachen, Reiter
/// „A bis Z · fällig · Nach Szene · prüfen“, darunter ein Register mit großen Buchstaben. Ein Wort antippen klappt den
/// Eintrag auf: Artikel, Mehrzahl, Beispielsatz mit Übersetzung, Herkunfts-Szene, Prüfstand, Stufe und nächster Termin;
/// dort anhören, üben, bearbeiten und Vorschläge bestätigen. Die Merktreppe bleibt groß auf „Heute“.
struct WordsView: View {
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @State private var search = ""
    @State private var ansicht = "az"
    @State private var offen: UUID?
    @State private var editing: WordCard?
    @State private var ueben: WordCard?

    private var alle: [WordCard] { store.words(language: target) }

    private func treffer(now: Date) -> [WordCard] {
        let gefiltert: [WordCard]
        switch ansicht {
        case "due": gefiltert = alle.filter { $0.wiederholbar && $0.due <= now }
        case "review": gefiltert = alle.filter(\.needsReview)
        default: gefiltert = alle
        }
        let frage = Eingabe.normal(search)
        guard !frage.isEmpty else { return gefiltert }
        return gefiltert.filter {
            Eingabe.normal($0.display).contains(frage) || Eingabe.normal($0.translation).contains(frage)
        }
    }

    /// Gruppen: alphabetisch oder nach Herkunfts-Szene.
    private func gruppen(_ liste: [WordCard]) -> [RegisterGruppe] {
        guard ansicht == "scene" else { return Register.gruppen(liste) }
        var gruppen: [RegisterGruppe] = []
        for scene in store.sceneList(language: target) {
            let ids = Set(scene.words.map(\.id))
            let woerter = liste.filter { ids.contains($0.id) }
            if !woerter.isEmpty {
                gruppen.append(RegisterGruppe(id: scene.id.uuidString, titel: scene.displayTitle, woerter: woerter))
            }
        }
        return gruppen
    }

    var body: some View {
        let now = CoreClock.now
        let liste = treffer(now: now)
        let faellig = alle.filter { $0.wiederholbar && $0.due <= now }.count
        let pruefen = alle.filter(\.needsReview).count
        return NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    SeitenKopf(titel: T("words.title"), zusatz: T("words.entries", alle.count))
                    suchfeld
                    reiterLeiste(faellig: faellig, pruefen: pruefen)
                    Rectangle().fill(Stil.linie).frame(height: Stil.strich)
                    if liste.isEmpty {
                        Text(T("words.empty")).schrift(.text).foregroundStyle(Stil.leise)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    } else {
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(gruppen(liste)) { gruppe in
                                gruppenBlock(gruppe, now: now)
                            }
                        }
                    }
                    Text(T("words.footer2"))
                        .schrift(.notiz)
                        .foregroundStyle(Stil.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Stil.rand)
                .padding(.vertical, 12)
            }
            .wortGrund()
            .navigationDestination(for: UUID.self) { id in
                SceneDetailView(sceneID: id)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .sheet(item: $editing) { word in
            WordEditSheet(word: word, onSave: { store.update($0) }, onDelete: { store.deleteWord(word.id) })
        }
        .fullScreenCover(item: $ueben) { word in
            RoundView(einzelWort: word, onClose: { ueben = nil })
        }
    }

    private var suchfeld: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(Stil.leise).accessibilityHidden(true)
            TextField(T("words.search.both", Lernsprache.name(Erklaersprache.code), Lernsprache.name(target)), text: $search)
                .schrift(.text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
        }
        .padding(.horizontal, 10)
        .frame(minHeight: 44)
        .wortFlaeche()
    }

    private func reiterLeiste(faellig: Int, pruefen: Int) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 14) {
                reiter("az", T("words.tab.az"))
                reiter("due", T("words.tab.due", faellig))
                reiter("scene", T("words.tab.scene"))
                reiter("review", T("words.tab.review", pruefen))
                Spacer(minLength: 0)
            }
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 14) {
                    reiter("az", T("words.tab.az"))
                    reiter("due", T("words.tab.due", faellig))
                }
                HStack(spacing: 14) {
                    reiter("scene", T("words.tab.scene"))
                    reiter("review", T("words.tab.review", pruefen))
                }
            }
        }
    }

    /// Reiter als Text mit blauem Unterstrich, wenn gewählt.
    private func reiter(_ id: String, _ titel: String) -> some View {
        let aktiv = ansicht == id
        return Button {
            if !aktiv { Haptics.tick() }
            ansicht = id
            offen = nil
        } label: {
            Text(titel)
                .schrift(aktiv ? .textStark : .text)
                .foregroundStyle(aktiv ? Stil.akzentText : Stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 6)
                .overlay(alignment: .bottom) {
                    Capsule().fill(aktiv ? Stil.tinte : Color.clear).frame(height: 2)
                }
                .frame(minHeight: 40)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(aktiv ? .isSelected : [])
    }

    /// Buchstabe groß links (Staatliches, Blau) oder Szenen-Titel oben; rechts die Einträge.
    private func gruppenBlock(_ gruppe: RegisterGruppe, now: Date) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if ansicht == "scene" {
                Text(gruppe.titel)
                    .schrift(.titel)
                    .foregroundStyle(Stil.akzentText)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
                    .accessibilityAddTraits(.isHeader)
                eintraege(gruppe.woerter, now: now)
            } else {
                HStack(alignment: .top, spacing: Stil.abstand) {
                    Text(gruppe.titel)
                        .schrift(.kopf)
                        .foregroundStyle(Stil.akzentText)
                        .frame(minWidth: 30, alignment: .leading)
                        .padding(.top, 6)
                        .accessibilityHidden(true)
                    eintraege(gruppe.woerter, now: now)
                }
            }
        }
        .overlay(alignment: .bottom) { Rectangle().fill(Stil.regel).frame(height: Stil.haar) }
    }

    private func eintraege(_ woerter: [WordCard], now: Date) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(woerter) { word in
                LexikonEintrag(
                    word: word,
                    szene: store.scene(containing: word.id),
                    now: now,
                    offen: offen == word.id,
                    onToggle: {
                        withAnimation(.easeInOut(duration: Motion.select)) { offen = offen == word.id ? nil : word.id }
                    },
                    onUeben: { ueben = word },
                    onBearbeiten: { editing = word },
                    onBestaetigen: { store.bestaetige(word.id) }
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Ein Lexikon-Eintrag: zu Wort und Übersetzung; aufgeklappt wie ein Wörterbuch-Artikel.
struct LexikonEintrag: View {
    let word: WordCard
    let szene: SceneEntry?
    let now: Date
    let offen: Bool
    let onToggle: () -> Void
    let onUeben: () -> Void
    let onBearbeiten: () -> Void
    let onBestaetigen: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button(action: onToggle) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(word.display)
                            .schrift(.wort)
                            .foregroundStyle(offen ? Stil.akzentText : Stil.tinte)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(word.translation + (offen && !word.plural.isEmpty ? " · " + word.plural : ""))
                            .schrift(.text)
                            .foregroundStyle(offen ? Stil.tinte : Stil.leise)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 4)
                    if word.needsReview && !offen { PruefStempel() }
                    Image(systemName: offen ? "chevron.down" : "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Stil.leise)
                        .accessibilityHidden(true)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("words.entry.hint"))
            if offen { artikel }
        }
        .padding(.vertical, 10)
        .overlay(alignment: .top) { Rectangle().fill(Stil.regel).frame(height: Stil.haar) }
    }

    @ViewBuilder
    private var artikel: some View {
        Button {
            Aussprache.shared.sprich(word.display, sprache: word.language)
        } label: {
            Label(T("words.listen"), systemImage: "speaker.wave.2")
        }
        .buttonStyle(WortLinkTaste())
        .accessibilityLabel(T("word.speak.a11y", word.display))
        if !word.example.isEmpty {
            VStack(alignment: .leading, spacing: 3) {
                Text(word.example).schrift(.textStark).foregroundStyle(Stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                if !word.exampleTranslation.isEmpty {
                    Text(word.exampleTranslation).schrift(.notiz).foregroundStyle(Stil.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Stil.hauch)
            .overlay(alignment: .leading) { Capsule().fill(Stil.akzent).frame(width: 3).padding(.vertical, 4) }
        }
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            if let szene {
                NavigationLink(value: szene.id) {
                    Text(szene.displayTitle + " ›")
                        .schrift(.notizStark)
                        .foregroundStyle(Stil.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .buttonStyle(.plain)
            }
            Spacer(minLength: 4)
            status
        }
        Text(planZeile)
            .schrift(.notiz)
            .foregroundStyle(Stil.leise)
            .fixedSize(horizontal: false, vertical: true)
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 18) { aktionen }
            VStack(alignment: .leading, spacing: 0) { aktionen }
        }
    }

    @ViewBuilder
    private var aktionen: some View {
        if word.needsReview {
            Button(T("words.confirm"), action: onBestaetigen).buttonStyle(WortLinkTaste())
        }
        Button(T("words.practice"), action: onUeben).buttonStyle(WortLinkTaste())
        Button(T("words.edit"), action: onBearbeiten).buttonStyle(WortLinkTaste())
    }

    /// Prüfstand: geprüft (Startpaket oder von dir bestätigt), Vorschlag der KI oder „bitte prüfen“.
    @ViewBuilder
    private var status: some View {
        if word.needsReview {
            PruefStempel()
        } else if word.istGeprueft {
            Etikett(T("word.status.checked"), farbe: Stil.akzentText)
        } else {
            Etikett(T("word.status.suggestion"), farbe: Stil.leise)
        }
    }

    /// „Stufe 3 von 5 · 7-Tage-Stufe · heute fällig“ oder „… · wieder am 21.12.“.
    private var planZeile: String {
        let stufe = T("word.plan.step", word.stufe, Merktreppe.stufenZahl, Merktreppe.tage(stufe: word.stufe - 1))
        if word.needsReview { return stufe + " · " + T("word.plan.waiting") }
        let termin = word.due <= now ? T("word.plan.dueNow") : T("word.plan.dueOn", word.due.local(.dateTime.day().month(.twoDigits)))
        return stufe + " · " + termin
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
                        // Vom Nutzer geprüft: darf in die Wiederholung und gilt als geprüft.
                        word.needsReview = false
                        word.confirmed = true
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
