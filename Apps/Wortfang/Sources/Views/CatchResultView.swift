import SwiftUI
import PhotoCore

/// Ergebnis nach dem Foto: oben das eigene Foto mit Wortschildern an den Dingen, darunter je Wort eine Zeile mit Artikel,
/// Wort, Übersetzung und Beispielsatz. Dass alles Vorschläge sind, steht einmal oben; nur unsichere Wörter tragen
/// „bitte prüfen“, vom Nutzer geprüfte „geprüft“ (Astra P0 Nr. 1: nie „sicher“, solange niemand geprüft hat). Unten Szenen-Name und „Als Szene sichern“ – Foto bis Szene in 3 Tipps.
struct CatchResultView: View {
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard

    let image: UIImage
    let result: CaptureResult
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; mit der gespeicherten Szene oder `nil` (verworfen).
    let onDone: (SceneEntry?) -> Void

    @State private var words: [CaughtWord]
    @State private var title: String
    @State private var editing: CaughtWord?
    /// Rückfrage, bevor das Ergebnis verworfen wird: Es hat ein Gratis-Foto gekostet.
    @State private var verwerfen: Verwerfen?
    @FocusState private var titelFokus: Bool

    private enum Verwerfen { case schliessen, neuesFoto }

    /// Das Beispiel-Ergebnis ohne Netzdienst ist italienisch; echte Ergebnisse kommen in der Lernsprache.
    private var sprache: String { isDemo ? DemoDaten.sprache : target }

    init(image: UIImage, result: CaptureResult, isDemo: Bool, onRetake: @escaping () -> Void, onDone: @escaping (SceneEntry?) -> Void) {
        self.image = image
        self.result = result
        self.isDemo = isDemo
        self.onRetake = onRetake
        self.onDone = onDone
        _words = State(initialValue: result.items.filter { !$0.lemma.isEmpty })
        _title = State(initialValue: result.sceneTitle)
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    SzenenFoto(bild: image, schilder: Schild.aus(words), hoehe: 420, ganz: true) { id in
                        guard let word = words.first(where: { $0.id == id }) else { return }
                        Aussprache.shared.sprich(word.display, sprache: sprache)
                    }
                    .frame(maxWidth: .infinity)
                    .background(Stil.fotoGrund)
                    VStack(alignment: .leading, spacing: 14) {
                        kopf
                        liste
                        if result.isText && !result.lines.isEmpty { textZeilen }
                        SpickzettelBox(article: "", plural: "", language: sprache)
                        if !result.tip.isEmpty {
                            Text(result.tip).schrift(.notiz).foregroundStyle(Stil.leise)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        SourceNote(.estimated, source: T("catch.source"))
                        szenenName
                    }
                    .padding(.horizontal, Stil.rand)
                }
                .padding(.bottom, 12)
            }
            VStack(spacing: 4) {
                Button(TN("catch.save.count", words.count)) { save() }
                    .buttonStyle(WortTaste(aktiv: !words.isEmpty))
                    .disabled(words.isEmpty)
                Button(T("catch.retake")) { verwerfe(.neuesFoto) }
                    .buttonStyle(WortLinkTaste())
            }
            .padding(.horizontal, Stil.rand)
            .padding(.top, 10)
            .background(Stil.papier.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { Rectangle().fill(Stil.regel).frame(height: Stil.haar) }
        }
        .wortGrund()
        .overlay(alignment: .topTrailing) {
            Button { verwerfe(.schliessen) } label: {
                Image(systemName: "xmark")
                    .font(.body.weight(.bold))
                    .foregroundStyle(Stil.tinte)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Stil.karte).shadow(color: .black.opacity(0.12), radius: 6, y: 2))
            }
            .padding(12)
            // Fester Kreis: Das Kreuz soll in großer Schrift nicht darüber hinauswachsen.
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .accessibilityLabel(T("common.close"))
        }
        .unterUhr()
        .confirmationDialog(T("catch.discard.title"), isPresented: Binding(
            get: { verwerfen != nil }, set: { if !$0 { verwerfen = nil } }
        ), titleVisibility: .visible, presenting: verwerfen) { art in
            Button(T("catch.discard.confirm"), role: .destructive) { ausfuehren(art) }
            Button(T("catch.discard.keep"), role: .cancel) {}
        } message: { _ in
            Text(T("catch.discard.body"))
        }
        .sheet(item: $editing) { word in
            CaughtEditSheet(word: word, language: sprache, onSave: { changed in
                if let index = words.firstIndex(where: { $0.id == changed.id }) { words[index] = changed }
            }, onDelete: {
                words.removeAll { $0.id == word.id }
            })
        }
    }

    private func verwerfe(_ art: Verwerfen) {
        if words.isEmpty { ausfuehren(art) } else { verwerfen = art }
    }

    private func ausfuehren(_ art: Verwerfen) {
        switch art {
        case .schliessen: onDone(nil)
        case .neuesFoto: onRetake()
        }
    }

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .lastTextBaseline) {
                Text(TN("catch.caught", words.count))
                    .schrift(.titel)
                    .foregroundStyle(Stil.tinte)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                Etikett(Lernsprache.name(sprache))
            }
            Text(T("catch.suggestions.note"))
                .schrift(.notiz)
                .foregroundStyle(Stil.leise)
                .fixedSize(horizontal: false, vertical: true)
            if isDemo { DemoPill() }
        }
    }

    private var liste: some View {
        VStack(spacing: 0) {
            ForEach(words) { word in
                CaughtRow(word: word, language: sprache, onEdit: { editing = word })
                if word.id != words.last?.id {
                    Rectangle().fill(Stil.regel).frame(height: Stil.haar)
                }
            }
            if words.isEmpty {
                Text(T("words.empty")).schrift(.text).foregroundStyle(Stil.leise).padding(Stil.abstand)
            }
        }
        .padding(.top, 5)
        .wortBlock()
    }

    private var textZeilen: some View {
        VStack(alignment: .leading, spacing: 8) {
            Etikett(TN("catch.lines", result.lines.count))
            ForEach(Array(result.lines.enumerated()), id: \.offset) { _, line in
                VStack(alignment: .leading, spacing: 2) {
                    Text(line.original).schrift(.textStark).foregroundStyle(Stil.tinte)
                    Text(line.translation).schrift(.notiz).foregroundStyle(Stil.leise)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(Stil.abstand)
        .frame(maxWidth: .infinity, alignment: .leading)
        .wortFlaeche()
    }

    private var szenenName: some View {
        HStack(spacing: 10) {
            Etikett(T("catch.scene"))
            TextField(T("catch.title.placeholder"), text: $title)
                .schrift(.textStark)
                .foregroundStyle(Stil.tinte)
                .focused($titelFokus)
            Button { titelFokus = true } label: {
                Image(systemName: "pencil")
                    .foregroundStyle(Stil.tinte)
                    .frame(width: 36, height: 36)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("scene.rename"))
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 48)
        .wortFlaeche()
    }

    private func save() {
        let now = CoreClock.now
        let cards = words.map { $0.card(language: sprache, now: now) }
        let scene = store.addScene(title: title, language: sprache, words: cards, image: image,
                                   zeilen: result.isText ? result.lines : [], now: now)
        Haptics.success()
        onDone(scene)
    }
}

/// Zeile eines gefangenen Worts: Artikel und Wort groß, Übersetzung, Beispielsatz, Hinweis bei unsicheren Wörtern.
struct CaughtRow: View {
    let word: CaughtWord
    let language: String
    let onEdit: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Button(action: onEdit) {
                HStack(alignment: .top, spacing: 10) {
                    VStack(alignment: .leading, spacing: 3) {
                        (Text(word.display).font(SchriftRolle.wort.font).foregroundColor(Stil.tinte)
                            + Text("  " + word.translation).font(SchriftRolle.text.font).foregroundColor(Stil.leise))
                            .fixedSize(horizontal: false, vertical: true)
                        if !word.example.isEmpty {
                            Text(word.example).schrift(.notiz).italic().foregroundStyle(Stil.tinte)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if word.brauchtPruefung(sprache: language) {
                            PruefStempel()
                            Text(word.note.isEmpty ? T("catch.tapToFix") : word.note)
                                .schrift(.notiz)
                                .foregroundStyle(Stil.leise)
                                .fixedSize(horizontal: false, vertical: true)
                        } else if word.geprueft {
                            Etikett(T("word.status.checked"))
                        }
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("catch.edit.hint"))
            Button {
                Aussprache.shared.sprich(word.display, sprache: language)
            } label: {
                Image(systemName: "speaker.wave.2")
                    .foregroundStyle(Stil.tinte)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("word.speak.a11y", word.display))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }
}

/// Gefangenes Wort vor dem Speichern ändern oder löschen; nach dem Ändern gilt es als geprüft.
struct CaughtEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft: CaughtWord
    let language: String
    let onSave: (CaughtWord) -> Void
    let onDelete: () -> Void

    init(word: CaughtWord, language: String, onSave: @escaping (CaughtWord) -> Void, onDelete: @escaping () -> Void) {
        _draft = State(initialValue: word)
        self.language = language
        self.onSave = onSave
        self.onDelete = onDelete
    }

    var body: some View {
        NavigationStack {
            Form {
                WordFields(lemma: $draft.lemma, article: $draft.article, plural: $draft.plural, example: $draft.example,
                           exampleTranslation: $draft.exampleTranslation, translation: $draft.translation)
                Section {
                    SpickzettelBox(article: draft.article, plural: draft.plural, language: language)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }
                Section {
                    Button(T("edit.delete"), role: .destructive) {
                        onDelete()
                        dismiss()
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
                        // Vom Nutzer geprüft: gilt als geprüft und darf in die Wiederholung.
                        word.geprueft = true
                        word.note = ""
                        onSave(word)
                        dismiss()
                    }
                    .disabled(draft.lemma.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
