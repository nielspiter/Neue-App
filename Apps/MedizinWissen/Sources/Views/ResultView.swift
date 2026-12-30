import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: die eigene Seite, auf der die Antworten schon verdeckt sind. Streifen antippen prüft eine Karte, eine freie Zeile
/// antippen macht daraus eine neue. Darunter stehen alle Karten als Liste; gespeichert wird nur, was nicht verworfen ist.
struct ResultView: View {
    let images: [UIImage]
    let analysis: StudyAnalysis
    let isDemo: Bool
    /// Seitennummer im PDF je Foto, leer bei Kamerafotos.
    let pdfPages: [Int]
    let onRetake: () -> Void
    let onDone: (Bool) -> Void

    @Environment(\.modelContext) private var context
    @State private var saved = false
    /// Verworfen: Ab jetzt wird der Vorschlag nicht mehr abgelegt.
    @State private var isLeaving = false
    @State private var draft: StudyAnalysis
    @State private var dropped: Set<String>
    @State private var sheet: SheetTarget?
    @State private var confirmLeave: Leave?
    @State private var saveFailed = false
    /// Verkleinerte Fotos und die darauf erkannten Zeilen, je Seite.
    @State private var photos: [Data] = []
    @State private var lines: [[SourceFinder.Line]] = []
    @State private var isSearching = true
    @State private var pageKey = UUID().uuidString
    /// `nil` = neues Skript.
    @State private var targetID: UUID?
    @Query(sort: \Deck.created, order: .reverse) private var decks: [Deck]

    private let restoredPhotos: [Data]?

    /// `restored` = Ergebnis, das beim Beenden der App noch nicht gespeichert war: verworfene Karten und die verkleinerten Fotos.
    init(images: [UIImage], analysis: StudyAnalysis, isDemo: Bool, pdfPages: [Int] = [], restored: (dropped: Set<String>, photos: [Data])? = nil,
         onRetake: @escaping () -> Void, onDone: @escaping (Bool) -> Void) {
        restoredPhotos = restored?.photos
        _dropped = State(initialValue: restored?.dropped ?? [])
        self.images = images
        self.analysis = analysis
        self.isDemo = isDemo
        self.pdfPages = pdfPages
        self.onRetake = onRetake
        self.onDone = onDone
        _draft = State(initialValue: analysis.shufflingOptions())
    }

    /// Eine Karte oder Fallfrage des Vorschlags.
    private struct Entry: Identifiable {
        let id: String
        let index: Int
        let isQuestion: Bool
        let photo: Int
        let place: Place?
        let needsCheck: Bool
    }

    private var entries: [Entry] {
        let cards = draft.cards.indices.map { i -> Entry in
            let card = draft.cards[i]
            return Entry(id: "c\(i)", index: i, isQuestion: false, photo: card.sourcePhoto, place: card.place,
                         needsCheck: card.needsCheck)
        }
        let questions = draft.questions.indices.filter { draft.questions[$0].isValid }.map { i -> Entry in
            let question = draft.questions[i]
            return Entry(id: "q\(i)", index: i, isQuestion: true, photo: question.sourcePhoto, place: question.place,
                         needsCheck: question.needsCheck)
        }
        return cards + questions
    }

    private var kept: [Entry] { entries.filter { !dropped.contains($0.id) } }
    private var keptCards: Int { kept.filter { !$0.isQuestion }.count }
    private var keptQuestions: Int { kept.filter(\.isQuestion).count }
    private var checkCount: Int { kept.filter(\.needsCheck).count }

    private enum SheetTarget: Identifiable {
        /// Die Karten an einer Stelle.
        case spot([String])
        case edit(String)
        case new(quote: String, photo: Int, place: Place)

        var id: String {
            switch self {
            case .spot(let ids): return "s" + ids.joined()
            case .edit(let id): return "e" + id
            case .new(let quote, let photo, _): return "n\(photo)" + quote
            }
        }
    }

    private enum Leave { case close, retake }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                intro.padding(.top, 14)
                ForEach(photos.indices, id: \.self) { i in page(i) }
                target.padding(.top, 28)
                list.padding(.top, 28)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Palette.margin)
        }
        .bogenHintergrund()
        .topCover()
        .safeAreaInset(edge: .top, spacing: 0) { header }
        .bottomArea { saveBar }
        .task { await search() }
        .onChange(of: pending) { _, pending in keep(pending) }
        .sheet(item: $sheet) { target in content(target) }
        .confirmationDialog(T("result.leave"), isPresented: Binding(
            get: { confirmLeave != nil }, set: { if !$0 { confirmLeave = nil } }
        ), titleVisibility: .visible, presenting: confirmLeave) { way in
            Button(T("result.leave.confirm"), role: .destructive) { go(way) }
        }
        .alert(T("result.saveFailed"), isPresented: $saveFailed) { Button(T("common.done"), role: .cancel) {} }
    }

    // MARK: Kopf

    private var header: some View {
        HStack {
            RoundButton(symbol: "xmark", label: T("common.close")) { leave(.close) }
            Spacer(minLength: 12)
            Button { leave(.retake) } label: {
                Text(T("result.retake"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Palette.ink)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 44)
                    .background(Palette.card, in: Capsule())
                    .overlay(Capsule().stroke(Palette.line, lineWidth: 1))
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, Palette.margin)
        .padding(.vertical, 6)
        .background(Palette.paper)
    }

    private var intro: some View {
        VStack(alignment: .leading, spacing: 6) {
            PageTitle(photos.count > 1 ? T("result.title.pages") : T("result.title"))
            if isDemo { Text(T("result.demo")).font(.subheadline).foregroundStyle(Palette.muted) }
            Text(hint).foregroundStyle(Palette.muted)
            if checkCount > 0 { Text(TN("result.check", checkCount)).foregroundStyle(Palette.redText) }
            if unplacedCount > 0 { Text(TN("result.unplaced", unplacedCount)).foregroundStyle(Palette.ink) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Abgewählte Vorschläge ohne Stelle; 0, solange gesucht wird oder gar keine Stelle gefunden wurde.
    private var unplacedCount: Int {
        guard !isSearching, entries.contains(where: { $0.place != nil }) else { return 0 }
        return entries.filter { $0.place == nil && dropped.contains($0.id) }.count
    }

    private var hint: String {
        if isSearching { return T("result.searching") }
        return entries.contains { $0.place != nil } ? T("result.hint") : T("result.noplace")
    }

    // MARK: Seite

    private func page(_ i: Int) -> some View {
        let photo = photos[i]
        let spots = groups(on: i + 1)
        return SheetView(page: PageRef(key: "\(pageKey)-\(i)", load: { photo }), marks: spots.map { mark($0) },
                         onMark: { id in open(id, spots) }, onPaper: { point in tapPaper(point, page: i) })
            .padding(.top, 28)
    }

    private typealias SpotGroup = (place: Place, members: [Entry])

    private func groups(on photo: Int) -> [SpotGroup] {
        let here = kept.filter { $0.photo == photo && $0.place != nil }
        return Place.groups(here.map(\.place)).map { group in (place: group.place, members: group.members.map { here[$0] }) }
    }

    private func mark(_ group: SpotGroup) -> PageMark {
        PageMark(id: group.members.map(\.id).joined(separator: "+"), rects: group.place.answer, look: .covered(lifted: false),
                 label: T("result.spot.a11y", group.members.map { front($0) }.joined(separator: ". ")))
    }

    private func open(_ id: String, _ groups: [SpotGroup]) {
        guard let group = groups.first(where: { mark($0).id == id }) else { return }
        sheet = .spot(group.members.map(\.id))
    }

    /// Tipp auf eine freie Zeile: neue Karte mit dieser Zeile als Antwort.
    private func tapPaper(_ point: CGPoint, page: Int) {
        guard lines.indices.contains(page),
              let hit = lines[page].first(where: { $0.box.insetBy(dx: -0.03, dy: -$0.box.height * 0.3).contains(point) }) else { return }
        sheet = .new(quote: hit.text, photo: page + 1, place: Place(line: hit.box, answer: [hit.box]))
    }

    /// Seiten verkleinern und die Zeilen erkennen; im Beispiel steht ihre Lage schon fest.
    @MainActor
    private func search() async {
        guard photos.isEmpty else { return }
        if isDemo, let sample = SampleDeck.page(), let photo = SampleDeck.pageJPEG() {
            photos = [photo]
            lines = [sample.lines]
        } else if let restoredPhotos {
            photos = restoredPhotos
            lines = await Task.detached(priority: .userInitiated) { restoredPhotos.map { SourceFinder.lines(in: $0) } }.value
        } else {
            let originals = images
            let small = await Task.detached(priority: .userInitiated) { originals.compactMap { PhotoStore.jpeg($0) } }.value
            guard !Task.isCancelled else { return }
            photos = small
            // Die Auswertung ist gezählt: Beendet iOS die App vor dem Speichern, steht das Ergebnis beim nächsten Start wieder da.
            PendingResult.savePhotos(small)
            keep(pending)
            lines = await Task.detached(priority: .userInitiated) { small.map { SourceFinder.lines(in: $0) } }.value
        }
        guard !Task.isCancelled else { return }
        withAnimation(.easeOut(duration: 0.25)) {
            draft = draft.located(in: lines)
            // Ohne Stelle im Skript wird nichts von selbst übernommen. Ein wiederhergestellter Vorschlag behält seine Wahl.
            if restoredPhotos == nil, !isDemo { dropped.formUnion(draft.idsWithoutPlace()) }
            isSearching = false
        }
    }

    private var pending: PendingResult { PendingResult(analysis: draft, dropped: dropped, pdfPages: pdfPages) }

    private func keep(_ pending: PendingResult) {
        if !isDemo, !saved, !isLeaving, !photos.isEmpty { pending.save() }
    }

    private var targetName: String { decks.first { $0.id == targetID }?.title ?? T("result.target.new") }

    /// In welches Skript gespeichert wird; steht im Text, damit unten nur der eine Knopf bleibt.
    @ViewBuilder private var target: some View {
        if !decks.isEmpty {
            PairRow {
                Text(T("result.target")).foregroundStyle(Palette.ink)
            } trailing: {
                ValueMenu(title: T("result.target"), value: targetName, selection: $targetID) {
                    Text(T("result.target.new")).tag(UUID?.none)
                    ForEach(decks) { Text($0.title).tag(UUID?.some($0.id)) }
                }
            }
            .frame(minHeight: 44)
        }
    }

    // MARK: Liste

    private var list: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("result.list")).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink)
            ForEach(entries) { entry in item(entry) }
            if !draft.keyTerms.isEmpty {
                Text(T("result.terms")).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink).padding(.top, 14)
                Text(T("result.terms.note")).font(.footnote).foregroundStyle(Palette.muted)
                ForEach(draft.keyTerms, id: \.term) { term in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(term.term).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                        Text(term.short).foregroundStyle(Palette.muted)
                    }
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                if !draft.note.isEmpty { Text(draft.note) }
                Text(T("disclaimer.short"))
            }
            .font(.footnote)
            .foregroundStyle(Palette.muted)
            .padding(.top, 14)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func item(_ entry: Entry) -> some View {
        let isDropped = dropped.contains(entry.id)
        return VStack(alignment: .leading, spacing: 6) {
            EntryText(vignette: vignette(entry), front: front(entry), answer: answer(entry), source: sourceLine(entry), check: entry.needsCheck && !isDropped)
                .opacity(isDropped ? 0.4 : 1)
            HStack(spacing: 22) {
                if !isDropped {
                    Button { sheet = .edit(entry.id) } label: { Text(T("result.edit")).frame(minHeight: 44).contentShape(Rectangle()) }
                }
                Button { toggle(entry.id) } label: {
                    Text(isDropped ? T("result.restore") : T("result.discard")).frame(minHeight: 44).contentShape(Rectangle())
                }
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Palette.ink)
            .buttonStyle(.plain)
        }
        .padding(.bottom, -8)
        .bogenFeld(padding: 16)
        .overlay {
            if entry.needsCheck, !isDropped {
                RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.red, lineWidth: 1.5).allowsHitTesting(false)
            }
        }
    }

    private func toggle(_ id: String) {
        Haptics.tap()
        withAnimation(.easeOut(duration: 0.2)) {
            if dropped.contains(id) { dropped.remove(id) } else { dropped.insert(id) }
        }
    }

    private func vignette(_ entry: Entry) -> String { entry.isQuestion ? draft.questions[entry.index].vignette : "" }

    private func front(_ entry: Entry) -> String { entry.isQuestion ? draft.questions[entry.index].question : draft.cards[entry.index].front }

    private func answer(_ entry: Entry) -> String {
        guard entry.isQuestion else { return draft.cards[entry.index].back }
        let question = draft.questions[entry.index]
        return question.options[question.correctIndex]
    }

    private func sourceLine(_ entry: Entry) -> String {
        let fromMaterial = entry.isQuestion ? draft.questions[entry.index].fromMaterial : draft.cards[entry.index].fromMaterial
        let hint = entry.isQuestion ? draft.questions[entry.index].sourceHint : draft.cards[entry.index].sourceHint
        guard fromMaterial else { return T("learn.source.general") }
        // Vor der Suche und ohne Treffer wird keine Fundstelle behauptet.
        if entry.place != nil {
            if pdfPages.indices.contains(entry.photo - 1) { return T("learn.source.pdf", pdfPages[entry.photo - 1], hint) }
            return T("learn.source", entry.photo, hint)
        }
        return isSearching ? "" : T("source.missing")
    }

    // MARK: Blätter

    @ViewBuilder
    private func content(_ target: SheetTarget) -> some View {
        switch target {
        case .spot(let ids):
            SpotSheet(entries: entries.filter { ids.contains($0.id) }.map { entry in
                SpotSheet.Item(id: entry.id, vignette: vignette(entry), front: front(entry), answer: answer(entry), source: sourceLine(entry), check: entry.needsCheck)
            }, onEdit: { id in
                sheet = nil
                afterDismissal { sheet = .edit(id) }
            }, onDrop: { id in
                sheet = nil
                toggle(id)
            })
        case .edit(let id):
            if let entry = entries.first(where: { $0.id == id }) {
                CardEditor(title: T("result.edit"), fields: fields(entry)) { write($0, to: entry) }
            }
        case .new(let quote, let photo, let place):
            CardEditor(title: T("card.new"), fields: CardFields(answer: quote)) { fields in add(fields, quote: quote, photo: photo, place: place) }
        }
    }

    private func fields(_ entry: Entry) -> CardFields {
        entry.isQuestion ? CardFields(draft.questions[entry.index]) : CardFields(draft.cards[entry.index])
    }

    private func write(_ fields: CardFields, to entry: Entry) {
        if entry.isQuestion {
            fields.write(to: &draft.questions[entry.index], pages: lines)
        } else {
            fields.write(to: &draft.cards[entry.index], pages: lines)
        }
    }

    private func add(_ fields: CardFields, quote: String, photo: Int, place: Place) {
        var card = StudyAnalysis.CardDraft(front: fields.front, back: fields.back, sourcePhoto: photo, sourceHint: "", sourceQuote: quote,
                                           fromMaterial: true, certainty: "sure")
        card.place = place
        draft.cards.append(card)
        Haptics.success()
    }

    // MARK: Speichern

    private var saveBar: some View {
        Button(saveTitle, action: save)
            .buttonStyle(.ink)
            .disabled(saved || isSearching || kept.isEmpty || photos.isEmpty)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var saveTitle: String {
        if saved { return T("result.saved") }
        if keptQuestions == 0 { return TN("result.save.cards", keptCards) }
        if keptCards == 0 { return TN("result.save.questions", keptQuestions) }
        return T("result.save.both", TN("decks.count", keptCards), TN("result.questions.n", keptQuestions))
    }

    /// Erst fragen: Die Auswertung ist gezählt, und ohne Speichern sind die Karten weg.
    private func leave(_ way: Leave) {
        if saved { go(way) } else { confirmLeave = way }
    }

    private func go(_ way: Leave) {
        isLeaving = true
        PendingResult.remove()
        switch way {
        case .close: onDone(saved)
        case .retake: onRetake()
        }
    }

    private func save() {
        guard !saved else { return }
        var kept = draft
        kept.cards = draft.cards.indices.filter { !dropped.contains("c\($0)") }.map { draft.cards[$0] }
        kept.questions = draft.questions.indices.filter { !dropped.contains("q\($0)") }.map { draft.questions[$0] }
        if let deck = decks.first(where: { $0.id == targetID }) {
            kept.append(to: deck, photos: photos, pdfPages: pdfPages)
        } else {
            context.insert(kept.makeDeck(photos: photos, pdfPages: pdfPages))
        }
        do {
            try context.save()
        } catch {
            context.rollback()
            saveFailed = true
            return
        }
        saved = true
        PendingResult.remove()
        Haptics.success()
        onDone(true)
    }
}

/// Frage, Antwort und Herkunft eines Vorschlags.
private struct EntryText: View {
    let vignette: String
    let front: String
    let answer: String
    let source: String
    let check: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !vignette.isEmpty { Text(vignette.glued).font(.subheadline).foregroundStyle(Palette.muted) }
            Text(front.glued).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
            Text(answer.glued).foregroundStyle(Palette.ink)
            if !source.isEmpty { Text(source).font(.footnote).foregroundStyle(Palette.muted) }
            if check { Text(T("learn.check")).font(.subheadline).foregroundStyle(Palette.redText) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Alles, was an einer Stelle abgefragt wird: ansehen, ändern, verwerfen.
private struct SpotSheet: View {
    struct Item: Identifiable {
        let id: String
        let vignette: String
        let front: String
        let answer: String
        let source: String
        let check: Bool
    }

    let entries: [Item]
    let onEdit: (String) -> Void
    let onDrop: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                ForEach(entries) { entry in
                    VStack(alignment: .leading, spacing: 14) {
                        EntryText(vignette: entry.vignette, front: entry.front, answer: entry.answer, source: entry.source, check: entry.check)
                        HStack(spacing: 8) {
                            Button(T("result.edit")) { onEdit(entry.id) }.buttonStyle(.pill)
                            Button(T("result.discard")) { onDrop(entry.id) }.buttonStyle(.pill)
                        }
                    }
                }
            }
            .padding(Palette.margin)
            .padding(.top, 16)
        }
        .bogenHintergrund()
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}
