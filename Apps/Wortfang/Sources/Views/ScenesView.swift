import SwiftUI
import PhotoCore

/// „Szenen“ (Astra 4-b „Anlassindex“, im Prägeband-Stil gebaut): Suche oben, Filter „Alle · Eigene Fotos · Startpaket“,
/// darunter die Szenen nach Anlass gegliedert (Essen & Trinken, Unterwegs, Zu Hause …).
/// Eigene Fotos und Startpaket stehen gemischt; je Szene Bild, Zahl der Wörter und was fällig ist.
struct ScenesView: View {
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @State private var filter = "all"
    @State private var suche = ""
    let onCatch: () -> Void

    private var all: [SceneEntry] { store.sceneList(language: target) }
    private var starter: [SceneEntry] { all.filter(\.isStarter) }

    /// Szenen nach Filter und Suche (Titel, Wort oder Übersetzung).
    private var gefiltert: [SceneEntry] {
        let nachArt: [SceneEntry]
        switch filter {
        case "own": nachArt = all.filter { !$0.isStarter }
        case "starter": nachArt = starter
        default: nachArt = all
        }
        let frage = Eingabe.normal(suche)
        guard !frage.isEmpty else { return nachArt }
        return nachArt.filter { scene in
            if Eingabe.normal(scene.displayTitle).contains(frage) { return true }
            return scene.words.contains {
                Eingabe.normal($0.display).contains(frage) || Eingabe.normal($0.translation).contains(frage)
            }
        }
    }

    var body: some View {
        let gruppen = Anlass.gruppen(gefiltert, startszenen: starter)
        return NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    SeitenKopf(titel: T("scenes.title"), zusatz: TN("scenes.count", all.count))
                    suchfeld
                    filterLeiste
                    if gruppen.isEmpty {
                        leer
                    } else {
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(gruppen) { gruppe in
                                gruppenBlock(gruppe, letzte: gruppe.id == gruppen.last?.id)
                            }
                        }
                    }
                    if filter != "starter" && all.allSatisfy(\.isStarter) {
                        Button(T("scenes.mine.catch"), action: onCatch).buttonStyle(WortRandTaste())
                    }
                }
                .padding(.horizontal, Stil.rand)
                .padding(.vertical, 12)
            }
            .wortGrund()
            .unterUhr()
            .navigationDestination(for: UUID.self) { id in
                SceneDetailView(sceneID: id)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var suchfeld: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(Stil.leise).accessibilityHidden(true)
            TextField(T("scenes.search"), text: $suche)
                .schrift(.text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
        }
        .padding(.horizontal, 10)
        .frame(minHeight: 44)
        .wortFlaeche()
    }

    private var filterLeiste: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 6) { filterKnoepfe }
            VStack(alignment: .leading, spacing: 6) { filterKnoepfe }
        }
    }

    @ViewBuilder
    private var filterKnoepfe: some View {
        filterKnopf("all", T("scenes.filter.all"))
        filterKnopf("own", T("scenes.filter.own"))
        filterKnopf("starter", T("scenes.filter.starter"))
    }

    private func filterKnopf(_ id: String, _ titel: String) -> some View {
        let aktiv = filter == id
        return Button {
            if !aktiv { Haptics.tick() }
            filter = id
        } label: {
            Text(titel)
                .schrift(.notizStark)
                .foregroundStyle(aktiv ? Stil.aufKnopf : Stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .frame(minHeight: 36)
                .background(Capsule(style: .continuous).fill(aktiv ? Stil.knopf : Stil.karte))
                .overlay(Capsule(style: .continuous).stroke(aktiv ? Color.clear : Stil.linie, lineWidth: Stil.strich))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(aktiv ? .isSelected : [])
    }

    /// Ein Anlass: Name und darunter seine Szenen.
    private func gruppenBlock(_ gruppe: AnlassGruppe, letzte: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(Anlass.name(gruppe.code))
                .schrift(.titel)
                .foregroundStyle(Stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 4)
                .accessibilityAddTraits(.isHeader)
            ForEach(gruppe.szenen) { scene in
                NavigationLink(value: scene.id) { SceneRow(scene: scene, now: store.jetzt) }
                    .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) {
            if !letzte { Rectangle().fill(Stil.regel).frame(height: Stil.haar) }
        }
    }

    private var leer: some View {
        VStack(alignment: .leading, spacing: Stil.abstand) {
            Text(leerText).schrift(.text).foregroundStyle(Stil.leise)
                .fixedSize(horizontal: false, vertical: true)
            if filter == "own" && suche.isEmpty {
                Button(T("scenes.mine.catch"), action: onCatch).buttonStyle(WortRandTaste())
            }
        }
        .padding(.vertical, Stil.abstand)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var leerText: String {
        if !suche.trimmingCharacters(in: .whitespaces).isEmpty { return T("scenes.search.none") }
        switch filter {
        case "own": return T("scenes.mine.empty")
        case "starter": return T("scenes.starter.missing", Lernsprache.name(target))
        default: return T("scenes.mine.empty")
        }
    }
}

/// Eine Szene: Foto mit Wort-Etiketten, Wörter mit Aussprache und Spickzettel; Wörter ändern oder löschen,
/// eigene Szene umbenennen, für die Reise vormerken oder löschen.
struct SceneDetailView: View {
    @Environment(WortSpeicher.self) private var store
    @Environment(\.dismiss) private var dismiss
    let sceneID: UUID
    /// Als eigenes Blatt geöffnet (von „Heute“): Knopf „Fertig“ zum Schließen.
    var onFertig: (() -> Void)?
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
        .toolbar {
            if let onFertig {
                ToolbarItem(placement: .confirmationAction) { Button(T("round.done.close"), action: onFertig) }
            }
        }
        .sheet(item: $editing) { word in
            WordEditSheet(word: word, onSave: { store.update($0) }, onDelete: { store.deleteWord(word.id) })
        }
    }

    private func content(_ scene: SceneEntry) -> some View {
        List {
            if let bild = store.bild(for: scene) {
                Section {
                    // Schild antippen: das Wort hören. Dieselben Wörter stehen mit Lautsprecher in der Liste darunter.
                    SzenenFoto(bild: bild, schilder: Schild.aus(scene.words), hoehe: 420, ganz: true) { id in
                        guard let word = scene.words.first(where: { $0.id == id }) else { return }
                        Aussprache.shared.sprich(word.display, sprache: word.language)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous))
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }
            Section {
                ForEach(scene.words) { word in
                    WordRow(word: word, onEdit: { editing = word })
                }
                .onDelete { offsets in
                    for index in offsets { store.deleteWord(scene.words[index].id) }
                }
            } header: {
                Etikett(TN("scene.words", scene.words.count))
            } footer: {
                Text(scene.isStarter ? T("scene.starter.footer") : T("scene.own.footer", scene.date.local(date: .abbreviated, time: .omitted)))
                    .schrift(.notiz)
            }
            if let zeilen = scene.zeilen, !zeilen.isEmpty {
                Section {
                    ForEach(Array(zeilen.enumerated()), id: \.offset) { _, zeile in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(zeile.original).schrift(.textStark).foregroundStyle(Stil.tinte)
                            Text(zeile.translation).schrift(.notiz).foregroundStyle(Stil.leise)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityElement(children: .combine)
                    }
                } header: {
                    Etikett(TN("catch.lines", zeilen.count))
                }
            }
            Section {
                SpickzettelBox(article: "", plural: "", language: scene.language)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
            }
            Section {
                Picker(selection: Binding(
                    get: { Anlass.fuer(scene, startszenen: store.sceneList(language: scene.language).filter(\.isStarter)) },
                    set: { store.setAnlass(scene.id, $0) }
                )) {
                    ForEach(Anlass.reihenfolge, id: \.self) { code in
                        Text(Anlass.name(code)).tag(code)
                    }
                } label: {
                    Text(T("scene.occasion")).schrift(.text)
                }
                .disabled(scene.isStarter)
                Toggle(isOn: Binding(get: { Reise.gehoert(scene) }, set: { store.setTrip(scene.id, $0) })) {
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
    let onEdit: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Stil.abstand) {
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
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(T("word.speak.a11y", word.display))
            Button(action: onEdit) {
                Image(systemName: "pencil")
                    .foregroundStyle(Stil.leise)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(T("word.edit.a11y", word.display))
        }
        .padding(.vertical, 2)
    }
}
