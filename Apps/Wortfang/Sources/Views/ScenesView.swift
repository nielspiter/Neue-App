import SwiftUI
import PhotoCore

/// „Szenen“: eigene Foto-Szenen oben, darunter das Startpaket der Lernsprache.
struct ScenesView: View {
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    let onCatch: () -> Void

    private var all: [SceneEntry] { store.sceneList(language: target) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Stil.abstand) {
                    Text(T("scenes.title"))
                        .textRole(.title)
                        .foregroundStyle(Stil.tinte)
                        .padding(.bottom, 4)
                    let mine = all.filter { !$0.isStarter }
                    Text(T("scenes.mine")).textRole(.bodyStrong).foregroundStyle(Stil.tinte)
                    if mine.isEmpty {
                        VStack(alignment: .leading, spacing: Stil.abstand) {
                            Text(T("scenes.mine.empty")).textRole(.body).foregroundStyle(Stil.leise)
                                .fixedSize(horizontal: false, vertical: true)
                            Button(T("scenes.mine.catch"), action: onCatch).buttonStyle(WortRandTaste())
                        }
                        .padding(Stil.rand)
                        .wortFlaeche()
                    } else {
                        ForEach(mine) { scene in
                            NavigationLink(value: scene.id) { SceneRow(scene: scene, now: CoreClock.now) }
                                .buttonStyle(.plain)
                        }
                    }
                    let starter = all.filter(\.isStarter)
                    Text(T("scenes.starter")).textRole(.bodyStrong).foregroundStyle(Stil.tinte).padding(.top, Stil.abstand)
                    if starter.isEmpty {
                        Text(T("scenes.starter.missing", Lernsprache.name(target)))
                            .textRole(.body)
                            .foregroundStyle(Stil.leise)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(starter) { scene in
                        NavigationLink(value: scene.id) { SceneRow(scene: scene, now: CoreClock.now) }
                            .buttonStyle(.plain)
                    }
                }
                .padding(Stil.rand)
            }
            .wortGrund()
            .navigationDestination(for: UUID.self) { id in
                SceneDetailView(sceneID: id)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

/// Eine Szene: Foto, Wörter mit Aussprache; Wörter ändern oder löschen, eigene Szene umbenennen oder löschen.
struct SceneDetailView: View {
    @Environment(WortSpeicher.self) private var store
    @Environment(\.dismiss) private var dismiss
    let sceneID: UUID
    @State private var editing: WordCard?
    @State private var renaming = false
    @State private var titleDraft = ""
    @State private var confirmDelete = false

    var body: some View {
        Group {
            if let scene = store.scene(id: sceneID) {
                content(scene)
            } else {
                Text(T("scene.gone")).textRole(.body).foregroundStyle(Stil.leise)
            }
        }
        .wortGrund()
        .sheet(item: $editing) { word in
            WordEditSheet(word: word, onSave: { store.update($0) }, onDelete: { store.deleteWord(word.id) })
        }
    }

    private func content(_ scene: SceneEntry) -> some View {
        List {
            if let photo = store.photo(for: scene) {
                Section {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 260)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous))
                        .accessibilityLabel(T("scene.photo.a11y"))
                }
                .listRowBackground(Color.clear)
            }
            Section {
                ForEach(scene.words) { word in
                    WordRow(word: word, onEdit: { editing = word })
                }
                .onDelete { offsets in
                    for index in offsets { store.deleteWord(scene.words[index].id) }
                }
            } header: {
                Text(T("scene.words", scene.words.count))
            } footer: {
                Text(scene.isStarter ? T("scene.starter.footer") : T("scene.own.footer", scene.date.local(date: .abbreviated, time: .omitted)))
            }
            if !scene.isStarter {
                Section {
                    Button(T("scene.rename")) {
                        titleDraft = scene.title
                        renaming = true
                    }
                    Button(T("scene.delete"), role: .destructive) { confirmDelete = true }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .navigationTitle(scene.displayTitle)
        .navigationBarTitleDisplayMode(.inline)
        .alert(T("scene.rename"), isPresented: $renaming) {
            TextField(T("scene.rename.placeholder"), text: $titleDraft)
            Button(T("common.save")) { store.renameScene(scene.id, title: titleDraft) }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .confirmationDialog(T("scene.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("scene.delete"), role: .destructive) {
                store.deleteScene(scene.id)
                dismiss()
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }
}

/// Zeile eines Worts: Wort mit Artikel, Übersetzung, Fach, „bitte prüfen“, Aussprache.
struct WordRow: View {
    let word: WordCard
    let onEdit: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Stil.abstand) {
            Button {
                Aussprache.shared.sprich(word.display, sprache: word.language)
            } label: {
                Image(systemName: "speaker.wave.2")
                    .font(.body)
                    .foregroundStyle(Stil.akzent)
                    .frame(width: 36, height: 36)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(T("word.speak.a11y", word.display))
            VStack(alignment: .leading, spacing: 3) {
                Text(word.display).textRole(.bodyStrong).foregroundStyle(Stil.tinte)
                Text(word.translation).textRole(.note).foregroundStyle(Stil.leise)
                if !word.example.isEmpty {
                    Text(word.example).textRole(.note).italic().foregroundStyle(Stil.tinte)
                }
                if word.needsReview {
                    Label(T("word.review"), systemImage: "exclamationmark.circle")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Stil.signal)
                }
            }
            Spacer(minLength: 0)
            Button(action: onEdit) {
                Image(systemName: "pencil")
                    .foregroundStyle(Stil.leise)
                    .frame(width: 36, height: 36)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(T("word.edit.a11y", word.display))
        }
        .padding(.vertical, 2)
    }
}
