import SwiftUI
import PhotoCore

/// Ergebnis nach dem Foto: erkannte Wörter mit Sicherheitsstufe, unsichere als „bitte prüfen“, ändern oder löschen,
/// mit einem Tipp als Szene speichern (SOLL P4: Foto → Szene in höchstens 3 Tipps: Fangen, Auslöser, Speichern).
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
    @State private var showLines = true

    init(image: UIImage, result: CaptureResult, isDemo: Bool, onRetake: @escaping () -> Void, onDone: @escaping (SceneEntry?) -> Void) {
        self.image = image
        self.result = result
        self.isDemo = isDemo
        self.onRetake = onRetake
        self.onDone = onDone
        _words = State(initialValue: result.items.filter { !$0.lemma.isEmpty })
        _title = State(initialValue: result.sceneTitle)
    }

    private var unsure: Int { words.filter { $0.trust != .high }.count }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(alignment: .top, spacing: Stil.abstand) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 96, height: 96)
                            .clipShape(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous))
                            .accessibilityLabel(T("scene.photo.a11y"))
                        VStack(alignment: .leading, spacing: 6) {
                            TextField(T("catch.title.placeholder"), text: $title)
                                .textRole(.bodyStrong)
                            Text(T("catch.count", words.count, Lernsprache.name(target)))
                                .textRole(.note)
                                .foregroundStyle(Stil.leise)
                            if isDemo { DemoPill() }
                        }
                    }
                    .padding(.vertical, 4)
                    if unsure > 0 {
                        Label(T("catch.unsure", unsure), systemImage: "exclamationmark.circle")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Stil.signal)
                    }
                }
                Section {
                    ForEach(words) { word in
                        CaughtRow(word: word, language: target, onEdit: { editing = word })
                    }
                    .onDelete { words.remove(atOffsets: $0) }
                } header: {
                    Text(T("catch.words"))
                } footer: {
                    Text(T("catch.words.footer"))
                }
                if result.isText && !result.lines.isEmpty {
                    Section {
                        DisclosureGroup(T("catch.lines", result.lines.count), isExpanded: $showLines) {
                            ForEach(Array(result.lines.enumerated()), id: \.offset) { _, line in
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(line.original).textRole(.body).foregroundStyle(Stil.tinte)
                                    Text(line.translation).textRole(.note).foregroundStyle(Stil.leise)
                                }
                            }
                        }
                    }
                }
                if !result.tip.isEmpty {
                    Section {
                        Text(result.tip).textRole(.note).foregroundStyle(Stil.leise)
                    }
                }
                Section {
                    SourceNote(.estimated, source: T("catch.source"))
                }
            }
            .scrollContentBackground(.hidden)
            .wortGrund()
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 8) {
                    Button(T("catch.save")) { save() }
                        .buttonStyle(WortTaste(aktiv: !words.isEmpty))
                        .disabled(words.isEmpty)
                    Button(T("catch.retake"), action: onRetake)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Stil.akzent)
                        .frame(minHeight: 44)
                }
                .padding(.horizontal, Stil.rand)
                .padding(.top, 8)
                .background(Stil.papier.ignoresSafeArea(edges: .bottom))
            }
            .navigationTitle(T("catch.nav"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(nil) }
                }
            }
            .sheet(item: $editing) { word in
                CaughtEditSheet(word: word) { changed in
                    if let index = words.firstIndex(where: { $0.id == changed.id }) { words[index] = changed }
                }
            }
        }
    }

    private func save() {
        let now = CoreClock.now
        let cards = words.map { $0.card(language: target, now: now) }
        let scene = store.addScene(title: title, language: target, words: cards, image: image, now: now)
        Haptics.success()
        onDone(scene)
    }
}

/// Zeile eines gefangenen Worts mit Sicherheitsstufe (Trust-Baustein) und „bitte prüfen“.
struct CaughtRow: View {
    let word: CaughtWord
    let language: String
    let onEdit: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Stil.abstand) {
            Button {
                Aussprache.shared.sprich(word.display, sprache: language)
            } label: {
                Image(systemName: "speaker.wave.2")
                    .foregroundStyle(Stil.akzent)
                    .frame(width: 36, height: 36)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(T("word.speak.a11y", word.display))
            VStack(alignment: .leading, spacing: 3) {
                Text(word.display).textRole(.bodyStrong).foregroundStyle(Stil.tinte)
                Text(word.translation).textRole(.note).foregroundStyle(Stil.leise)
                if !word.plural.isEmpty {
                    Text(T("catch.plural", word.plural)).textRole(.note).foregroundStyle(Stil.leise)
                }
                if !word.example.isEmpty {
                    Text(word.example).textRole(.note).italic().foregroundStyle(Stil.tinte)
                }
                ConfidenceBadge(word.trust, reason: word.note.isEmpty ? nil : word.note, style: .dots)
                if word.trust != .high {
                    Text(T("word.review")).font(.caption.weight(.semibold)).foregroundStyle(Stil.signal)
                }
            }
            Spacer(minLength: 0)
            Button(action: onEdit) {
                Image(systemName: "pencil").foregroundStyle(Stil.leise).frame(width: 36, height: 36)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(T("word.edit.a11y", word.display))
        }
        .padding(.vertical, 2)
    }
}

/// Gefangenes Wort vor dem Speichern ändern; danach gilt es als geprüft.
struct CaughtEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft: CaughtWord
    let onSave: (CaughtWord) -> Void

    init(word: CaughtWord, onSave: @escaping (CaughtWord) -> Void) {
        _draft = State(initialValue: word)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                WordFields(lemma: $draft.lemma, article: $draft.article, plural: $draft.plural, example: $draft.example,
                           exampleTranslation: $draft.exampleTranslation, translation: $draft.translation)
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
                        // Vom Nutzer geprüft: gilt als sicher.
                        word.confidence = "high"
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
