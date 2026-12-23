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
    @State private var editing = false
    @State private var showPaywall = false
    @State private var confirmReplace = false

    init(scan: ScanResult<SheetMusicAnalysis>, onAdopted: @escaping () -> Void) {
        self.scan = scan
        self.onAdopted = onAdopted
        _piece = State(initialValue: Piece.from(scan.output, now: CoreClock.now))
    }

    private var analysis: SheetMusicAnalysis { scan.output }
    private var limitReached: Bool { PieceLimit.isReached(own: store.ownPieces.count, plus: core.purchases.hasAccess) }

    var body: some View {
        VStack(spacing: 0) {
            SheetHead(action: T("result.edit"), onClose: { scan.close() }) { editing = true }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    SheetWindow(images: scan.images, sections: piece.sections)
                    summary.padding(.top, 20).pultMargins()
                    sections.padding(.top, 24).pultMargins()
                    details.padding(.top, 6).pultMargins()
                }
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            actions
        }
        .pultBackground()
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

    // MARK: Kopf

    private var summary: some View {
        VStack(alignment: .leading, spacing: 4) {
            PultTitle(piece.displayTitle)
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
        .background(Stil.paper.ignoresSafeArea(edges: .bottom))
    }

    private func adopt(replacing old: Piece?) {
        var adopted = piece
        store.attachPhotos(scan.images, to: &adopted)
        if let old { store.replace(old.id, with: adopted) } else { store.add(adopted) }
        Haptics.success()
        onAdopted()
    }
}

/// Notenfoto über die volle Breite, zuerst nur die ersten Zeilen; Antippen zeigt das ganze Blatt. Mehrere Seiten zum Wischen.
private struct SheetWindow: View {
    let images: [UIImage]
    let sections: [PieceSection]
    @State private var isOpen = false
    @State private var width: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let closed: CGFloat = 220

    var body: some View {
        let height = isOpen ? max(Self.closed, images.map(tall).max() ?? 0) : Self.closed
        Group {
            if images.count > 1 {
                TabView {
                    ForEach(Array(images.enumerated()), id: \.offset) { index, image in page(image, index) }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
            } else if let image = images.first {
                page(image, 0)
            }
        }
        .frame(height: images.isEmpty ? 0 : height, alignment: .top)
        .frame(maxWidth: .infinity)
        .clipped()
        .background(GeometryReader { geo in
            Color.clear.onAppear { width = geo.size.width }.onChange(of: geo.size.width) { _, new in width = new }
        })
        .contentShape(Rectangle())
        .onTapGesture {
            if reduceMotion { isOpen.toggle() } else { withAnimation(.easeInOut(duration: 0.25)) { isOpen.toggle() } }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("a11y.photo"))
        .accessibilityAddTraits(.isButton)
        .accessibilityValue(T(isOpen ? "a11y.open" : "a11y.closed"))
    }

    private func tall(_ image: UIImage) -> CGFloat { width * image.size.height / max(image.size.width, 1) }

    private func page(_ image: UIImage, _ index: Int) -> some View {
        let first = sections.compactMap { $0.area }.first { $0.pageIndex == index }?.top ?? 0
        let hidden = max(0, min(CGFloat(first - 0.03) * tall(image), tall(image) - Self.closed))
        return SheetPhoto(image: image, pageIndex: index, sections: sections)
            .frame(width: max(width, 1))
            .fixedSize(horizontal: false, vertical: true)
            .offset(y: isOpen ? 0 : -hidden)
            .frame(maxHeight: .infinity, alignment: .top)
    }
}
