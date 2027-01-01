import SwiftUI
import PhotoCore

/// Ergebnis der Foto-Auswertung: was gelesen wurde, das eigene Blatt mit Klammern je Abschnitt und der Vorschlag für die Einteilung.
/// Eingetragen wird erst mit „Übeplan übernehmen“. „Ändern“ öffnet den Editor auf dem iPhone, ohne zweite Auswertung.
struct SheetResultView: View {
    @Environment(PieceStore.self) private var store
    @Environment(CoreServices.self) private var core
    let scan: ScanResult<SheetMusicAnalysis>
    let onAdopted: () -> Void

    @State private var piece: Piece
    /// Die Fotos, gerade gerichtet, sobald die Lage sicher erkannt ist.
    @State private var photos: [UIImage]
    /// Dieselben Seiten für die Anzeige, mit weißem Papier.
    @State private var pictures: [SheetPicture] = []
    @State private var isPrepared = false
    /// Erst zeigen, wenn gerichtet ist: Sonst springt das Blatt vor den Augen gerade.
    @State private var isReady = false
    /// Das aufgenommene Foto statt des Blatts mit Klammern.
    @State private var showsPhoto = false
    @State private var editing = false
    /// Das Stück mit den gerichteten Lagen, sobald sie da sind.
    @State private var straightened: Piece?
    /// „Ändern“ wurde geöffnet, bevor das Blatt gerichtet war.
    @State private var editsEarly = false
    @State private var showPaywall = false
    @State private var confirmReplace = false
    /// Schließen oder neues Foto: Der Vorschlag wäre weg, und ohne Plus war es die Gratis-Auswertung.
    @State private var isLeaving = false
    @State private var leave: () -> Void = {}
    @State private var isAdopted = false
    @State private var saveFailed = false

    init(scan: ScanResult<SheetMusicAnalysis>, onAdopted: @escaping () -> Void) {
        self.scan = scan
        self.onAdopted = onAdopted
        _piece = State(initialValue: Piece.from(scan.output, now: CoreClock.now))
        _photos = State(initialValue: scan.images)
    }

    private var analysis: SheetMusicAnalysis { scan.output }
    private var limitReached: Bool { PieceLimit.isReached(own: store.ownPieces.count, plus: core.purchases.hasAccess) }

    var body: some View {
        VStack(spacing: 0) {
            PultPage(showsEnd: UserDefaults.standard.bool(forKey: "shotScroll")) {
                SheetHead(action: T("result.edit"), onClose: { ask { scan.close() } }) {
                    editsEarly = !isReady
                    editing = true
                }
            } content: {
                VStack(alignment: .leading, spacing: 0) {
                    summary.pultMargins()
                    sheet.padding(.top, 16)
                    sections.padding(.top, 8).pultMargins()
                    details.pultMargins()
                }
                .padding(.top, Stil.underHead)
                .padding(.bottom, 16)
            }
            actions
        }
        .pultBackground()
        .onAppear(perform: prepare)
        .fullScreenCover(isPresented: $editing) {
            PieceEditor(piece: piece, isNew: false) { piece = Self.edited($0, straightened: editsEarly ? straightened : nil) }
        }
        .fullScreenCover(isPresented: $showPaywall) { Bezahlseite { showPaywall = false } }
        .asksToDiscard($isLeaving, title: T("result.leave.title"), text: T("result.leave.text")) { leave() }
        .confirmationDialog(T("result.replace.title"), isPresented: $confirmReplace, titleVisibility: .visible) {
            Button(T("result.replace.confirm"), role: .destructive) { adopt(replacing: store.ownPieces.first) }
        } message: {
            Text(T("result.replace.message", store.ownPieces.first?.displayTitle ?? ""))
        }
    }

    /// Einmal beim Erscheinen: Blatt gerade richten, Klammern mitnehmen. Nur auf dem iPhone, das Foto ist da schon ausgewertet.
    private func prepare() {
        guard !isPrepared else { return }
        isPrepared = true
        let pages = photos, start = piece
        #if DEBUG
        if let done = Self.rehearsed {
            var known = piece
            for (i, area) in done.areas.enumerated() where known.sections.indices.contains(i) { known.sections[i].area = area }
            show((photos: done.photos, piece: known), done.pictures)
            return
        }
        #endif
        Task {
            let ready = await Task.detached(priority: .userInitiated) { SheetStraightener.prepare(pages, piece: start) }.value
            show(ready, await SheetPicture.all(ready.photos))
        }
    }

    private func show(_ ready: (photos: [UIImage], piece: Piece), _ shown: [SheetPicture]) {
        photos = ready.photos
        pictures = shown
        piece.takeAreas(from: ready.piece)
        straightened = ready.piece
        isReady = true
    }

    /// Wurde das Blatt gerichtet, während „Ändern“ offen war, kennt das geänderte Stück die neuen Lagen noch nicht.
    nonisolated static func edited(_ piece: Piece, straightened: Piece?) -> Piece {
        guard let straightened else { return piece }
        var out = piece
        out.takeAreas(from: straightened)
        return out
    }

    #if DEBUG
    /// Nur für Bildschirmfotos: Blatt und Klammern des Beispiels, schon gerechnet. Gerechnet wie sonst im Hintergrund, damit die Oberfläche
    /// nicht stehen bleibt.
    private static var rehearsed: (photos: [UIImage], pictures: [SheetPicture], areas: [PhotoArea?])?

    static func rehearse() async {
        guard let photo = DemoContent.photo, let url = Bundle.main.url(forResource: "DemoSheetMusic", withExtension: "json"),
              let data = try? Data(contentsOf: url), let answer = try? JSONDecoder().decode(SheetMusicAnalysis.self, from: data) else { return }
        let piece = Piece.from(answer)
        let ready = await Task.detached(priority: .userInitiated) { SheetStraightener.prepare([photo], piece: piece) }.value
        rehearsed = (ready.photos, await SheetPicture.all(ready.photos), ready.piece.sections.map(\.area))
    }
    #endif

    // MARK: Gelesen

    private var summary: some View {
        VStack(alignment: .leading, spacing: 8) {
            TitleBlock(title: piece.headline, sub: T("result.read", facts)).accessibilityIdentifier("facts")
            if Confidence(analysis.confidence) != .high { Text(analysis.note.isEmpty ? T("result.unsure") : analysis.note).stil(.subheadline) }
            if !analysis.missingPhoto.isEmpty { Text(analysis.missingPhoto).stil(.subheadline) }
            if !analysis.answer.isEmpty { Text(analysis.answer).stil() }
        }
    }

    /// „C-Dur · 4/4 · Allegro 120 · 32 Takte“, davor der Komponist, falls gelesen. Jede Angabe bleibt beim Umbruch zusammen.
    private var facts: String {
        var parts = [piece.composer, piece.key, piece.timeSignature].filter { !$0.isEmpty }
        let marking = piece.tempoMarking.trimmingCharacters(in: .whitespacesAndNewlines)
        let number = piece.printedBpm > 0 && !marking.contains("\(piece.printedBpm)") ? "\(piece.printedBpm)" : ""
        let tempo = [marking, number].filter { !$0.isEmpty }.joined(separator: " ")
        if !tempo.isEmpty { parts.append(tempo) }
        if piece.printedBpm > 0, let unit = piece.tempoUnit, unit == .dottedQuarter || unit == .dottedHalf { parts.append(unit.title) }
        if piece.totalBars > 0 { parts.append(T("piece.bars", piece.totalBars)) }
        return parts.map { $0.replacingOccurrences(of: " ", with: "\u{00A0}") }.joined(separator: " · ")
    }

    @ViewBuilder
    private var sheet: some View {
        if isReady {
            VStack(alignment: .leading, spacing: 4) {
                SheetCard(images: pictures, piece: piece, limit: 360, photos: showsPhoto ? scan.images : [])
                Button(T(showsPhoto ? "sheet.photo.hide" : "sheet.photo.show")) { showsPhoto.toggle() }.buttonStyle(.pultLink).pultMargins()
            }
        } else {
            Color.clear.frame(height: 390)
        }
    }

    // MARK: Vorgeschlagen

    private var sections: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionsHead
            ForEach(piece.sections) { section in
                PultRow {
                    VStack(alignment: .leading, spacing: 2) {
                        SectionName(section.title)
                        if section.difficulty >= SheetMarks.hardLevel { Text(T("result.hard")).stil(.subheadline, .regular, Stil.accent) }
                    }
                } value: {
                    Text(verbatim: "\(section.startBpm)").stil()
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel([section.title, section.difficulty >= SheetMarks.hardLevel ? T("result.hard") : "", T("result.start"), T("a11y.bpm", section.startBpm)]
                    .filter { !$0.isEmpty }.joined(separator: ", "))
                Hairline()
            }
        }
    }

    /// „Vorschlag: 4 Abschnitte“, rechts der Spaltenkopf. Wird es eng, bricht die Überschrift nach dem Doppelpunkt um.
    private var sectionsHead: some View {
        let title = T("result.sections", piece.sections.count)
        return ViewThatFits(in: .horizontal) {
            sectionsHead(title.replacingOccurrences(of: " ", with: "\u{00A0}"))
            sectionsHead(title.replacingOccurrences(of: ": ", with: ":\n"))
        }
    }

    private func sectionsHead(_ title: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            PultTitle(title, style: .title2)
            Spacer(minLength: 6)
            Text(T("result.start")).stil(.subheadline, .regular, Stil.muted).lineLimit(1).dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !piece.hardSpots.isEmpty || !piece.firstStep.isEmpty {
                Expandable(title: T("result.spots"), count: piece.hardSpots.count) {
                    VStack(alignment: .leading, spacing: 20) {
                        if !piece.firstStep.isEmpty { Text(piece.firstStep).stil() }
                        ForEach(piece.hardSpots) { HardSpotRow(spot: $0) }
                    }
                }
                Hairline()
            }
            Button(T("result.retake")) { ask { scan.retake() } }.buttonStyle(.pultLink).padding(.top, 4)
            if scan.isDemo { Text(T("result.demo")).stil(.footnote, .regular, Stil.muted).padding(.top, 4) }
        }
    }

    // MARK: Übernehmen

    private var actions: some View {
        VStack(spacing: 8) {
            if limitReached {
                Text(T("result.limit", AppRecipe.freePieces)).stil(.footnote, .regular, Stil.muted)
                    .multilineTextAlignment(.center)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .padding(.bottom, 4)
                Button(T("result.unlock")) { showPaywall = true }.buttonStyle(.pult)
                Button(T("result.replace")) { confirmReplace = true }.buttonStyle(.pultSecondary)
            } else {
                Button(T("result.adopt")) { adopt(replacing: nil) }
                    .buttonStyle(.pult)
                    .accessibilityIdentifier("adopt")
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .pultMargins()
        .padding(.top, 12)
        .padding(.bottom, Stil.isSmall ? 12 : 4)
        .pultFooter()
        .alert(T("save.failed"), isPresented: $saveFailed) { Button(T("common.done"), role: .cancel) {} }
    }

    private func ask(_ next: @escaping () -> Void) {
        leave = next
        isLeaving = true
    }

    private func adopt(replacing old: Piece?) {
        guard !isAdopted else { return }
        var adopted = piece
        guard store.attachPhotos(photos, originals: scan.images, to: &adopted) else {
            // Kein Platz: Der Vorschlag bleibt offen, und das alte Stück bleibt, bis das neue ganz da ist.
            store.removePhotos(of: adopted)
            saveFailed = true
            return
        }
        isAdopted = true
        if let old { store.replace(old.id, with: adopted) } else { store.add(adopted) }
        Haptics.success()
        onAdopted()
    }
}

/// Zeile, die ihren Inhalt aufklappt.
struct Expandable<Content: View>: View {
    let title: String
    let count: Int
    @ViewBuilder let content: () -> Content
    @State private var isOpen = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { isOpen.toggle() }
            } label: {
                PultRow {
                    Text(title).stil().multilineTextAlignment(.leading)
                } value: {
                    HStack(spacing: 8) {
                        if count > 0 { Text(verbatim: "\(count)").stil() }
                        Pfeil(art: .menu).rotationEffect(.degrees(isOpen ? 180 : 0))
                    }
                }
            }
            .buttonStyle(.plain)
            .accessibilityValue(T(isOpen ? "a11y.open" : "a11y.closed"))
            if isOpen { content().padding(.bottom, 18) }
        }
    }
}
