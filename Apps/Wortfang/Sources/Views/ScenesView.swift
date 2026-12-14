import SwiftUI
import PhotoCore

/// „Szenen“ (Entwurf Szenen V2, Platz 1): Reiter „Meine“, „Startpaket“, „Reise“; jede Szene als Zeile mit Foto-Ausschnitt,
/// Name, Wortzahl, fällig und Datum, rechts ein Mini-Stapel. Das Startpaket zusätzlich als schlichte zweispaltige Liste.
struct ScenesView: View {
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @State private var reiter = "mine"
    let onCatch: () -> Void

    private var all: [SceneEntry] { store.sceneList(language: target) }
    private var mine: [SceneEntry] { all.filter { !$0.isStarter } }
    private var starter: [SceneEntry] { all.filter(\.isStarter) }
    private var trip: [SceneEntry] { all.filter { $0.trip == true } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    SeitenKopf(titel: T("scenes.title"))
                    VStack(alignment: .leading, spacing: 0) {
                        reiterLeiste
                        inhalt
                            .background(Stil.karte)
                            .overlay(Rectangle().stroke(Stil.linie, lineWidth: Stil.strich))
                    }
                    if reiter == "mine" && !starter.isEmpty {
                        startpaketTabelle
                    }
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
    }

    private var reiterLeiste: some View {
        HStack(spacing: 6) {
            reiterKnopf("mine", T("scenes.tab.mine") + " · \(mine.count)")
            reiterKnopf("starter", T("scenes.tab.starter") + " · \(starter.count)")
            reiterKnopf("trip", T("scenes.tab.trip"))
            Spacer(minLength: 0)
        }
    }

    private func reiterKnopf(_ id: String, _ titel: String) -> some View {
        let aktiv = reiter == id
        return Button {
            if !aktiv { Haptics.tick() }
            reiter = id
        } label: {
            Text(titel)
                .schrift(.notizStark)
                .foregroundStyle(aktiv ? Stil.aufAkzent : Stil.tinte)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 10)
                .frame(minHeight: 36)
                .background(aktiv ? Stil.akzent : Stil.karte)
                .overlay(Rectangle().stroke(Stil.linie, lineWidth: Stil.strich))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(aktiv ? .isSelected : [])
    }

    @ViewBuilder
    private var inhalt: some View {
        switch reiter {
        case "starter":
            if starter.isEmpty {
                leer(T("scenes.starter.missing", Lernsprache.name(target)), knopf: nil)
            } else {
                zeilen(starter)
            }
        case "trip":
            if trip.isEmpty {
                leer(T("scenes.trip.empty"), knopf: nil)
            } else {
                zeilen(trip)
            }
        default:
            if mine.isEmpty {
                leer(T("scenes.mine.empty"), knopf: T("scenes.mine.catch"))
            } else {
                zeilen(mine)
            }
        }
    }

    private func zeilen(_ liste: [SceneEntry]) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(liste.enumerated()), id: \.element.id) { index, scene in
                NavigationLink(value: scene.id) { SceneRow(scene: scene, now: CoreClock.now) }
                    .buttonStyle(.plain)
                if index < liste.count - 1 {
                    Rectangle().fill(Stil.regel).frame(height: Stil.haar)
                }
            }
        }
    }

    private func leer(_ text: String, knopf: String?) -> some View {
        VStack(alignment: .leading, spacing: Stil.abstand) {
            Text(text).schrift(.text).foregroundStyle(Stil.leise)
                .fixedSize(horizontal: false, vertical: true)
            if let knopf {
                Button(knopf, action: onCatch).buttonStyle(WortRandTaste())
            }
        }
        .padding(Stil.abstand)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Startpaket als zweispaltige Textliste: Name und Wortzahl.
    private var startpaketTabelle: some View {
        VStack(alignment: .leading, spacing: 6) {
            Etikett(T("scenes.starter.label", Lernsprache.name(target)))
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)], spacing: 0) {
                ForEach(starter) { scene in
                    NavigationLink(value: scene.id) {
                        HStack {
                            Text(scene.displayTitle).schrift(.text).foregroundStyle(Stil.tinte).lineLimit(1)
                            Spacer(minLength: 4)
                            Text("\(scene.words.count)").schrift(.textStark).foregroundStyle(Stil.tinte)
                        }
                        .padding(.vertical, 8)
                        .overlay(alignment: .bottom) { Rectangle().fill(Stil.linie).frame(height: Stil.haar) }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

/// Eine Szene: Foto mit Wort-Etiketten, Wörter mit Aussprache und Spickzettel; Wörter ändern oder löschen,
/// eigene Szene umbenennen, für die Reise vormerken oder löschen.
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
                Text(T("scene.gone")).schrift(.text).foregroundStyle(Stil.leise)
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
                    SzenenFoto(bild: photo, woerter: scene.words.map { (text: $0.display, lage: $0.lage) },
                               nummern: true, hoehe: 260, ganz: true)
                        .overlay(Rectangle().stroke(Stil.linie, lineWidth: Stil.strich))
                        .accessibilityLabel(T("scene.photo.a11y"))
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }
            Section {
                ForEach(Array(scene.words.enumerated()), id: \.element.id) { index, word in
                    WordRow(word: word, nummer: scene.photoFile == nil ? nil : index + 1, onEdit: { editing = word })
                }
                .onDelete { offsets in
                    for index in offsets { store.deleteWord(scene.words[index].id) }
                }
            } header: {
                Etikett(T("scene.words", scene.words.count))
            } footer: {
                Text(scene.isStarter ? T("scene.starter.footer") : T("scene.own.footer", scene.date.local(date: .abbreviated, time: .omitted)))
                    .schrift(.notiz)
            }
            Section {
                SpickzettelBox(article: "", plural: "", language: scene.language)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
            }
            Section {
                Toggle(isOn: Binding(get: { scene.trip == true }, set: { store.setTrip(scene.id, $0) })) {
                    Text(T("scene.trip")).schrift(.text)
                }
                .tint(Stil.akzent)
                if !scene.isStarter {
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

/// Zeile eines Worts: Wort mit Artikel groß, Übersetzung, Beispielsatz, „bitte prüfen“, Aussprache.
struct WordRow: View {
    let word: WordCard
    var nummer: Int?
    let onEdit: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Stil.abstand) {
            if let nummer {
                Text("\(nummer)")
                    .schrift(.notizStark)
                    .foregroundStyle(Stil.leise)
                    .frame(width: 18, alignment: .leading)
                    .padding(.top, 4)
            }
            VStack(alignment: .leading, spacing: 3) {
                (Text(word.display).font(SchriftRolle.wort.font).foregroundColor(Stil.tinte)
                    + Text("  " + word.translation).font(SchriftRolle.text.font).foregroundColor(Stil.leise))
                    .fixedSize(horizontal: false, vertical: true)
                if !word.example.isEmpty {
                    Text(word.example).schrift(.notiz).italic().foregroundStyle(Stil.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if word.needsReview {
                    PruefStempel()
                }
            }
            Spacer(minLength: 0)
            Button {
                Aussprache.shared.sprich(word.display, sprache: word.language)
            } label: {
                Image(systemName: "speaker.wave.2")
                    .foregroundStyle(Stil.tinte)
                    .frame(width: 36, height: 36)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(T("word.speak.a11y", word.display))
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
