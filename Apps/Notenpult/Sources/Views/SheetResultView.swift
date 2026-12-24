import SwiftUI
import PhotoCore

/// Ergebnis der Foto-Auswertung: das eigene Blatt mit Klammern je Abschnitt, eine Zeile Angaben, der Vorschlag für die
/// Einteilung. „Ändern“ öffnet den Editor auf dem iPhone, ohne zweite Auswertung.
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
    @State private var editing = false
    @State private var showPaywall = false
    @State private var confirmReplace = false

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
            SheetHead(action: T("result.edit"), onClose: { scan.close() }) { editing = true }
            GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if isReady {
                        SheetCard(images: pictures, piece: piece, limit: max(240, geo.size.height * 0.56))
                    } else {
                        Color.clear.frame(height: max(240, geo.size.height * 0.5))
                    }
                    summary.padding(.top, 20).pultMargins()
                    sections.padding(.top, 24).pultMargins()
                    details.padding(.top, 6).pultMargins()
                }
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            }
            actions
        }
        .pultBackground()
        .onAppear(perform: prepare)
        .fullScreenCover(isPresented: $editing) {
            PieceEditor(piece: piece, isNew: false) { piece = $0 }
        }
        .fullScreenCover(isPresented: $showPaywall) { Bezahlseite { showPaywall = false } }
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
        // Bildschirmfotos (Startargument der CI): gleich fertig, damit kein Foto dazwischenkommt.
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            let ready = SheetStraightener.prepare(pages, piece: start)
            show(ready, ready.photos.map { SheetPicture($0) })
            return
        }
        Task {
            let ready = await Task.detached(priority: .userInitiated) { SheetStraightener.prepare(pages, piece: start) }.value
            show(ready, await SheetPicture.all(ready.photos))
        }
    }

    private func show(_ ready: (photos: [UIImage], piece: Piece), _ shown: [SheetPicture]) {
        photos = ready.photos
        pictures = shown
        // Nur die Lage übernehmen: Titel oder Takte kann der Nutzer inzwischen geändert haben.
        for section in ready.piece.sections {
            if let i = piece.sections.firstIndex(where: { $0.id == section.id }) { piece.sections[i].area = section.area }
        }
        isReady = true
    }

    // MARK: Kopf

    private var summary: some View {
        VStack(alignment: .leading, spacing: 4) {
            PultTitle(piece.headline)
            if !piece.composer.isEmpty { Text(piece.composer).font(Stil.text(.body)).foregroundStyle(Stil.muted) }
            Text(facts).font(Stil.text(.subheadline)).foregroundStyle(Stil.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
                .accessibilityIdentifier("facts")
            if scan.isDemo { hint(T("result.demo")) }
            if Confidence(analysis.confidence) != .high { hint(analysis.note.isEmpty ? T("result.unsure") : analysis.note) }
            if !analysis.missingPhoto.isEmpty { hint(analysis.missingPhoto) }
            if !analysis.answer.isEmpty {
                Text(analysis.answer).font(Stil.text(.body)).foregroundStyle(Stil.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
        }
    }

    /// „C-Dur · 4/4 · Allegro 120 · 38 Takte“.
    private var facts: String {
        var parts = [piece.key, piece.timeSignature].filter { !$0.isEmpty }
        let marking = piece.tempoMarking.trimmingCharacters(in: .whitespacesAndNewlines)
        let number = piece.printedBpm > 0 && !marking.contains("\(piece.printedBpm)") ? "\(piece.printedBpm)" : ""
        let tempo = [marking, number].filter { !$0.isEmpty }.joined(separator: " ")
        if !tempo.isEmpty { parts.append(tempo) }
        if piece.printedBpm > 0, let unit = piece.tempoUnit, unit == .dottedQuarter || unit == .dottedHalf { parts.append(unit.title) }
        if piece.totalBars > 0 { parts.append(T("piece.bars", piece.totalBars)) }
        return parts.joined(separator: " · ")
    }

    private func hint(_ text: String) -> some View {
        Text(text).font(Stil.text(.subheadline)).foregroundStyle(Stil.muted)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Abschnitte

    private var sections: some View {
        VStack(alignment: .leading, spacing: 0) {
            PultTitle(T("result.sections", piece.sections.count), style: .title2)
            Text(T("result.sections.hint")).font(Stil.text(.subheadline)).foregroundStyle(Stil.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
                .padding(.bottom, 8)
            ForEach(piece.sections) { section in
                PultRow(minHeight: 52) {
                    Text(section.title).font(Stil.text(.body)).foregroundStyle(section.difficulty >= SheetMarks.hardLevel ? Stil.accent : Stil.ink)
                        .fixedSize(horizontal: false, vertical: true)
                } value: {
                    Text(verbatim: "\(section.startBpm)").font(Stil.figure(.title3, weight: .regular)).foregroundStyle(Stil.ink)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(section.title + ", " + T("a11y.bpm", section.startBpm))
                Hairline()
            }
        }
    }

    @ViewBuilder
    private var details: some View {
        if !piece.hardSpots.isEmpty || !piece.firstStep.isEmpty {
            Expandable(title: T("result.spots"), count: piece.hardSpots.count) {
                VStack(alignment: .leading, spacing: 14) {
                    if !piece.firstStep.isEmpty {
                        Text(piece.firstStep).font(Stil.text(.body)).foregroundStyle(Stil.ink).fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(piece.hardSpots) { HardSpotRow(spot: $0) }
                }
            }
            Hairline()
        }
        Button(T("result.retake")) { scan.retake() }.buttonStyle(PultLinkStyle(color: Stil.muted)).padding(.top, 8)
    }

    // MARK: Übernehmen

    private var actions: some View {
        VStack(spacing: 8) {
            if limitReached {
                Text(T("result.limit", AppRecipe.freePieces)).font(Stil.text(.footnote)).foregroundStyle(Stil.muted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                Button(T("result.unlock")) { showPaywall = true }.buttonStyle(.pult)
                Button(T("result.replace")) { confirmReplace = true }.buttonStyle(.pultSecondary)
            } else {
                Button(T("result.adopt")) { adopt(replacing: nil) }
                    .buttonStyle(.pult)
                    .accessibilityIdentifier("adopt")
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .pultMargins()
        .padding(.vertical, 10)
        .pultFooter()
    }

    private func adopt(replacing old: Piece?) {
        var adopted = piece
        store.attachPhotos(photos, originals: scan.images, to: &adopted)
        if let old { store.replace(old.id, with: adopted) } else { store.add(adopted) }
        Haptics.success()
        onAdopted()
    }
}
