import SwiftUI
import PhotoCore

/// „Fotos“: die eigenen Fotos in ihrem Format, zwei Spalten, mit einem roten Punkt an jedem Wort, das heute fehlt.
/// Wie es sonst um das Foto steht, sagt der Text darunter („3 fehlen“, „4 von 6 sitzen“).
/// Das Startpaket steht daneben, nach Anlass gegliedert. Die Suche findet Fotos und Wörter in beiden.
struct ScenesView: View {
    @Environment(WortSpeicher.self) private var store
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @AppStorage(AppRecipe.minutesKey) private var minuten = 10
    @AppStorage(AppRecipe.levelKey) private var niveau = "beginner"
    /// Leer = von selbst: eigene Fotos, wenn es welche gibt.
    @State private var wahl = ""
    @State private var sucht = false
    @State private var suche = ""
    @FocusState private var fokus: Bool
    let onCatch: () -> Void

    var body: some View {
        let alle = store.sceneList(language: target)
        let eigene = alle.filter { !$0.isStarter }
        let start = alle.filter(\.isStarter)
        let reiter = wahl.isEmpty ? (eigene.isEmpty && !start.isEmpty ? "starter" : "own") : wahl
        let stand = store.stand(language: target, minuten: minuten)
        let frage = Eingabe.normal(suche)
        return NavigationStack {
            ScrollView {
                // Erst laden, was zu sehen ist: Das Startpaket hat viele große Fotos.
                LazyVStack(alignment: .leading, spacing: 0) {
                    SeitenKopf(titel: T("scenes.title"), symbol: sucht ? "xmark" : "magnifyingglass",
                               ansage: sucht ? T("common.close") : T("scenes.search")) {
                        sucht.toggle()
                        suche = ""
                        fokus = sucht
                    }
                    if sucht {
                        SuchFeld(hinweis: T("scenes.search"), text: $suche, fokus: $fokus).padding(.vertical, 6)
                    } else {
                        TextReiter(reiter: [(id: "own", titel: T("scenes.filter.own")), (id: "starter", titel: T("scenes.filter.starter"))],
                                   wahl: Binding(get: { reiter }, set: { wahl = $0 }))
                            .padding(.top, -6)
                            .padding(.bottom, 4)
                    }
                    if !frage.isEmpty {
                        let treffer = alle.filter { passt($0, frage: frage) }
                        if treffer.isEmpty { leer(T("scenes.search.none")) } else { raster(treffer, stand: stand) }
                    } else if reiter == "own" {
                        if eigene.isEmpty { ohneEigene } else { raster(eigene, stand: stand) }
                    } else if start.isEmpty {
                        leer(T("scenes.starter.missing", Lernsprache.name(target)))
                    } else {
                        ForEach(Anlass.gruppen(start, startszenen: start)) { gruppe in
                            Text(Anlass.name(gruppe.code)).schrift(.zwischen).foregroundStyle(Stil.tinte)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.top, gruppe.nummer == 1 ? 4 : 12)
                                .padding(.bottom, 10)
                                .accessibilityAddTraits(.isHeader)
                            raster(gruppe.szenen, stand: stand)
                        }
                        weitere
                    }
                }
                .padding(.horizontal, Stil.rand)
                .padding(.top, 1)
                .padding(.bottom, 20)
            }
            .scrollDismissesKeyboard(.interactively)
            .wortGrund()
            .unterUhr()
            .navigationDestination(for: UUID.self) { id in SceneDetailView(sceneID: id) }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    /// Titel, Wort oder Übersetzung enthält die Frage.
    private func passt(_ scene: SceneEntry, frage: String) -> Bool {
        if Eingabe.normal(scene.displayTitle).contains(frage) { return true }
        return scene.words.contains { Eingabe.normal($0.display).contains(frage) || Eingabe.normal($0.translation).contains(frage) }
    }

    // MARK: Zwei Spalten

    private func seite(_ scene: SceneEntry) -> CGFloat {
        guard let bild = store.bild(for: scene), bild.size.width > 0, bild.size.height > 0 else { return 1 }
        // Sehr schmale oder breite Fotos etwas beschneiden, damit keines die Seite beherrscht.
        return min(max(bild.size.width / bild.size.height, 0.7), 1.6)
    }

    /// Jedes Foto kommt in die gerade kürzere Spalte.
    private func spalten(_ szenen: [SceneEntry]) -> [[SceneEntry]] {
        var listen: [[SceneEntry]] = [[], []]
        var hoehen: [CGFloat] = [0, 0]
        for scene in szenen {
            let spalte = hoehen[0] <= hoehen[1] ? 0 : 1
            listen[spalte].append(scene)
            hoehen[spalte] += 1 / seite(scene) + 0.28
        }
        return listen
    }

    @ViewBuilder
    private func raster(_ szenen: [SceneEntry], stand: Tagesstand) -> some View {
        if schriftgroesse.isAccessibilitySize {
            VStack(spacing: 22) { ForEach(szenen) { karte($0, stand: stand) } }
        } else {
            HStack(alignment: .top, spacing: 11) {
                ForEach(Array(spalten(szenen).enumerated()), id: \.offset) { _, spalte in
                    VStack(spacing: 18) { ForEach(spalte) { karte($0, stand: stand) } }
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private func karte(_ scene: SceneEntry, stand: Tagesstand) -> some View {
        let luecken = Schild.aus(scene.words.filter { stand.fehlt.contains($0.id) }) { _ in .luecke }
        return NavigationLink(value: scene.id) {
            VStack(alignment: .leading, spacing: 7) {
                SzenenFoto(bild: store.bild(for: scene), schilder: luecken, punkt: 12, nurPunkte: true)
                    .aspectRatio(seite(scene), contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: Stil.radiusFoto, style: .continuous))
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        name(scene).lineLimit(1).fixedSize()
                        Spacer(minLength: 0)
                        zahl(scene, stand: stand).fixedSize()
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        name(scene)
                        zahl(scene, stand: stand)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private func name(_ scene: SceneEntry) -> some View {
        Text(scene.displayTitle).schrift(.notizStark).foregroundStyle(Stil.tinte)
    }

    private func zahl(_ scene: SceneEntry, stand: Tagesstand) -> some View {
        Text(stand.text(zu: scene)).schrift(.klein).foregroundStyle(stand.fehlen(in: scene) > 0 ? Stil.fehltText : Stil.leise).lineLimit(1)
    }

    // MARK: Nachschub

    /// Die übrigen Szenen des Startpakets: Sie kommen nach und nach dazu, auf Wunsch auch gleich.
    @ViewBuilder
    private var weitere: some View {
        let offen = store.ausstehend(language: target)
        if offen > 0 {
            VStack(alignment: .leading, spacing: 12) {
                Text(TN("scenes.starter.rest", offen)).schrift(.klein).foregroundStyle(Stil.leise)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("scenes.starter.more")) {
                    Haptics.tick()
                    store.holeWeitere(language: target, native: Erklaersprache.code(fuer: target), niveau: niveau)
                }
                .buttonStyle(WortRandTaste())
            }
            .padding(.top, 24)
        }
    }

    // MARK: Leer

    private var ohneEigene: some View {
        VStack(alignment: .leading, spacing: 16) {
            leer(T("scenes.mine.empty"))
            Button(T("scenes.mine.catch"), action: onCatch).buttonStyle(WortTaste())
        }
    }

    private func leer(_ text: String) -> some View {
        Text(text).schrift(.text).foregroundStyle(Stil.leise)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 12)
    }
}

/// Eine Szene: Foto mit Schildern, Wörter mit Aussprache und Spickzettel; Wörter ändern oder löschen,
/// eigene Szene umbenennen, für die Reise vormerken oder löschen.
struct SceneDetailView: View {
    @Environment(WortSpeicher.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    let sceneID: UUID
    /// Als eigenes Blatt geöffnet (von „Heute“): Knopf „Fertig“ zum Schließen.
    var onFertig: (() -> Void)?
    @State private var editing: WordCard?
    @State private var renaming = false
    @State private var titleDraft = ""
    @State private var confirmDelete = false
    /// Zuletzt am Bild angetipptes Wort: Darunter lässt es sich ändern oder löschen.
    @State private var angetippt: UUID?
    @State private var loeschen: WordCard?
    /// Weggewischte Wörter, das letzte zuerst zurück. Die Leiste läuft nicht von selbst ab.
    @State private var geloeschte: [WortSpeicher.GeloeschtesWort] = []

    var body: some View {
        Group {
            if let scene = store.scene(id: sceneID) {
                content(scene)
            } else {
                Text(T("scene.gone")).schrift(.text).foregroundStyle(Stil.leise)
            }
        }
        .wortGrund()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let letztes = geloeschte.last { rueckgaengig(letztes) }
        }
        .toolbar {
            if let onFertig {
                ToolbarItem(placement: .confirmationAction) { Button(T("round.done.close"), action: onFertig) }
            }
        }
        .sheet(item: $editing) { word in
            WordEditSheet(word: word, kopien: store.kopien(von: word.id).count, onSave: { store.update($0) },
                          onDelete: { store.deleteWord(word.id, ueberall: $0) })
        }
    }

    private var gross: Bool { schriftgroesse.isAccessibilitySize }

    /// „„la tazza“ gelöscht“ mit „Rückgängig“ und Schließen.
    private func rueckgaengig(_ weg: WortSpeicher.GeloeschtesWort) -> some View {
        let text = Text(T("undo.deleted", weg.wort.display.gesetzt)).schrift(.text).foregroundStyle(Stil.tinte)
            .fixedSize(horizontal: false, vertical: true)
        let zurueck = Button(T("undo.action")) {
            Haptics.tick()
            store.holeZurueck(weg)
            geloeschte.removeLast()
        }
        .buttonStyle(WortLinkTaste(rolle: .textStark))
        let zu = RundKnopf(symbol: "xmark", ansage: T("common.close")) { geloeschte = [] }
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 16) {
                text.lineLimit(1)
                Spacer(minLength: 0)
                zurueck
                zu
            }
            VStack(alignment: .leading, spacing: 0) {
                text
                HStack(spacing: 16) {
                    zurueck
                    Spacer(minLength: 0)
                    zu
                }
            }
        }
        .padding(.horizontal, Stil.rand)
        .padding(.vertical, 8)
        .background(Stil.papier.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Haarlinie() }
    }

    /// Das am Bild angetippte Wort mit den zwei Handgriffen dazu.
    private func amBild(_ word: WordCard) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            WortZeile(display: word.display, kurz: word.geschlechtKurz, translation: word.translation)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 24) {
                Button(T("words.edit")) { editing = word }.buttonStyle(WortLinkTaste())
                Button(T("edit.delete")) { loeschen = word }.buttonStyle(WortLinkTaste())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .listRowSeparator(.hidden)
        .listRowBackground(Stil.papier)
        .confirmationDialog(T("word.delete.title", word.display.gesetzt),
                            isPresented: Binding(get: { loeschen != nil }, set: { if !$0 { loeschen = nil } }),
                            titleVisibility: .visible, presenting: loeschen) { ziel in
            let kopien: Int = store.kopien(von: ziel.id).count
            if kopien > 1 {
                Button(TN("word.delete.all", kopien), role: .destructive) { store.deleteWord(ziel.id, ueberall: true) }
                Button(T("word.delete.here"), role: .destructive) { store.deleteWord(ziel.id, ueberall: false) }
            } else {
                Button(T("edit.delete"), role: .destructive) { store.deleteWord(ziel.id, ueberall: true) }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    private func content(_ scene: SceneEntry) -> some View {
        List {
            if let bild = store.bild(for: scene) {
                // Schild antippen: das Wort hören; darunter erscheint es mit „Bearbeiten“ und „Wort löschen“.
                SzenenFoto(bild: bild, schilder: Schild.aus(scene.words) { _ in gross ? .punkt : .wort },
                           ausschnitt: .alle, schrift: Schildschrift.groesse(schriftgroesse), frei: scene.freieStellen, aussen: .alle,
                           ohneDing: scene.words.filter { $0.lage == nil }.count, onTipp: { id in
                    guard let word = scene.words.first(where: { $0.id == id }) else { return }
                    angetippt = id
                    Aussprache.shared.sprich(word.display, sprache: word.language)
                })
                .aspectRatio(min(max(bild.size.width / max(bild.size.height, 1), 0.8), 1.6), contentMode: .fit)
                .listRowInsets(EdgeInsets())
                .listRowSeparator(.hidden)
                .listRowBackground(Stil.papier)
                if let word = scene.words.first(where: { $0.id == angetippt }) { amBild(word) }
            }
            Section {
                ForEach(scene.words) { word in
                    WordRow(word: word, onEdit: { editing = word })
                }
                .onDelete { offsets in
                    // Wischen in einem Foto meint dieses Foto; erst sammeln, denn das Löschen verschiebt die Stellen.
                    for id in offsets.map({ scene.words[$0].id }) {
                        guard let weg = store.loescheMitRueckweg(id) else { continue }
                        geloeschte.append(weg)
                        AccessibilityNotification.Announcement(T("undo.deleted", weg.wort.display.gesetzt)).post()
                    }
                }
            } header: {
                Text(TN("scene.words", scene.words.count)).schrift(.notizStark).foregroundStyle(Stil.tinte)
            } footer: {
                Text(scene.isStarter ? T("scene.starter.footer") : T("scene.own.footer", scene.date.local(date: .abbreviated, time: .omitted)))
                    .schrift(.klein)
                    .foregroundStyle(Stil.leise)
            }
            if let zeilen = scene.zeilen, !zeilen.isEmpty {
                Section { TextZeilen(zeilen: zeilen).padding(.vertical, 6) }
            }
            Section {
                SpickzettelBox(article: "", plural: "", language: scene.language).padding(.vertical, 6)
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
                .tint(Stil.richtig)
                if !scene.isStarter {
                    Button(T("scene.rename")) {
                        titleDraft = scene.title
                        renaming = true
                    }
                    Button(T("scene.delete"), role: .destructive) { confirmDelete = true }
                }
            }
        }
        .listStyle(.plain)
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

/// Zeile eines Worts: Wort mit Artikel, Übersetzung, Beispielsatz, „bitte prüfen“, Aussprache, Ändern.
struct WordRow: View {
    let word: WordCard
    let onEdit: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                WortZeile(display: word.display, kurz: word.geschlechtKurz, translation: word.translation)
                if !word.example.isEmpty { Text(word.example.gesetzt).schrift(.klein).foregroundStyle(Stil.leise) }
                if word.needsReview { Text(T("word.review")).schrift(.kleinStark).foregroundStyle(Stil.tinte) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            TonKnopf(text: word.display, sprache: word.language)
            RundKnopf(symbol: "pencil", ansage: T("word.edit.a11y", word.display.gesetzt), action: onEdit)
        }
        .padding(.vertical, 4)
        .listRowBackground(Stil.papier)
    }
}
