import SwiftUI
import PhotoCore

/// Ergebnis der Foto-Auswertung: erkannte Angaben und vorgeschlagene Abschnitte, dann „Übeplan übernehmen“.
struct SheetResultView: View {
    @Environment(PieceStore.self) private var store
    @Environment(CoreServices.self) private var core
    let scan: ScanResult<SheetMusicAnalysis>
    let onAdopted: (Piece) -> Void

    @State private var showCorrection = false
    @State private var showPaywall = false
    @State private var confirmReplace = false

    private var analysis: SheetMusicAnalysis { scan.output }
    private var preview: Piece { Piece.from(analysis, now: CoreClock.now) }
    /// Ohne Abo ist ein eigenes Stück frei; ein weiteres ersetzt es oder braucht Plus.
    private var limitReached: Bool { !core.purchases.hasAccess && store.ownPieces.count >= AppRecipe.freePieces }

    var body: some View {
        let piece = preview
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    sheet(piece)
                    HStack(alignment: .firstTextBaseline) {
                        PultLabel(T("result.label"))
                        if scan.isDemo { DemoPill() }
                    }
                    .padding(.top, 16)
                    PultTitle(piece.displayTitle)
                        .padding(.top, 4)
                    if !analysis.composer.isEmpty {
                        Text(analysis.composer)
                            .font(Stil.text(.body))
                            .foregroundStyle(Stil.muted)
                    }

                    FactChips(values: chipValues)
                        .padding(.top, 12)

                    proposal(piece)
                        .padding(.top, 12)

                    VStack(alignment: .leading, spacing: 6) {
                        ConfidenceBadge(Confidence(analysis.confidence), reason: analysis.note.isEmpty ? nil : analysis.note, style: .dots)
                        if !analysis.missingPhoto.isEmpty {
                            Text(analysis.missingPhoto)
                                .font(Stil.text(.subheadline))
                                .foregroundStyle(Stil.accent)
                        }
                        SourceNote(.estimated)
                    }
                    .padding(.top, 14)

                    if let answer = scan.question.flatMap({ _ in analysis.answer.isEmpty ? nil : analysis.answer }) {
                        Text(answer)
                            .font(Stil.text(.body))
                            .foregroundStyle(Stil.ink)
                            .padding(.top, 14)
                    }

                    actions(piece)
                        .padding(.top, Stil.gap)

                    DeskEdge().padding(.top, Stil.gap)

                    VStack(alignment: .leading, spacing: 10) {
                        PultLabel(T("result.sections"))
                        StaffStrip(sections: piece.sections, height: 40)
                        ForEach(piece.sections) { section in
                            sectionRow(section, ladder: piece.ladder(for: section))
                        }
                    }
                    .padding(.top, 16)

                    if !piece.hardSpots.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            PultLabel(T("result.spots"))
                            ForEach(piece.hardSpots) { spot in HardSpotRow(spot: spot) }
                        }
                        .padding(.top, Stil.gap)
                    }

                    if !analysis.firstStep.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            PultLabel(T("result.first"))
                            Text(analysis.firstStep)
                                .font(Stil.title(.title3))
                                .foregroundStyle(Stil.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.top, Stil.gap)
                    }

                    facts
                        .padding(.top, Stil.gap)
                    links
                        .padding(.top, 16)
                }
                .pultMargins()
                .padding(.vertical, 16)
            }
            .pultBackground()
            .navigationTitle(T("result.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { scan.close() }
                }
            }
        }
        .sheet(isPresented: $showCorrection) {
            CorrectionSheet(fields: [
                CorrectionField(label: T("result.title.field"), value: analysis.title),
                CorrectionField(label: T("result.composer"), value: analysis.composer),
                CorrectionField(label: T("result.bars"), value: analysis.totalBars > 0 ? "\(analysis.totalBars)" : ""),
                CorrectionField(label: T("result.tempo"), value: analysis.tempoBpm > 0 ? "\(analysis.tempoBpm)" : "")
            ]) { changes in
                scan.reanalyze(changes)
            }
        }
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallView(content: core.paywall) { showPaywall = false }
        }
        .confirmationDialog(T("result.replace.title"), isPresented: $confirmReplace, titleVisibility: .visible) {
            Button(T("result.replace.confirm"), role: .destructive) {
                if let old = store.ownPieces.first {
                    var adopted = piece
                    store.attachPhotos(scan.images, to: &adopted)
                    store.replace(old.id, with: adopted)
                    onAdopted(adopted)
                }
            }
        } message: {
            Text(T("result.replace.message", store.ownPieces.first?.displayTitle ?? ""))
        }
    }

    /// Oben das eigene Notenfoto mit den Abschnitten als Rahmen (Platz 1); ohne Lage nur die kleinen Fotos.
    @ViewBuilder
    private func sheet(_ piece: Piece) -> some View {
        if SheetMarks.canMark(piece.sections), !scan.images.isEmpty {
            if scan.images.count == 1 {
                SheetMarks(image: scan.images[0], pageIndex: 0, sections: piece.sections)
            } else {
                TabView {
                    ForEach(Array(scan.images.enumerated()), id: \.offset) { index, image in
                        SheetMarks(image: image, pageIndex: index, sections: piece.sections)
                            .padding(.bottom, 28)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))
                .frame(height: 460)
            }
        } else {
            photoStrip
        }
    }

    private var photoStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(scan.images.enumerated()), id: \.offset) { _, image in
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 84, height: 112)
                        .clipped()
                        .overlay(Rectangle().stroke(Stil.hairline, lineWidth: 1))
                        .accessibilityLabel(T("a11y.photo"))
                }
            }
        }
    }

    /// Kästchen unter dem Titel: Tonart, Takt, Tempo, Taktzahl.
    private var chipValues: [String] {
        var values: [String] = []
        if !analysis.key.isEmpty { values.append(analysis.key) }
        if !analysis.timeSignature.isEmpty { values.append(analysis.timeSignature) }
        if analysis.tempoBpm > 0 || !analysis.tempoMarking.isEmpty { values.append(tempoText) }
        if analysis.totalBars > 0 { values.append(T("result.chip.bars", analysis.totalBars)) }
        return values
    }

    /// „Wir schlagen 5 Abschnitte vor. Gestrichelt: schwere Stelle, dort startest du langsamer, bei 56.“
    private func proposal(_ piece: Piece) -> some View {
        let hard = piece.sections.filter { $0.difficulty >= SheetMarks.hardLevel }
        var text = Text(T("result.proposal.lead")) + Text(T("result.proposal.count", piece.sections.count)).foregroundColor(Stil.accent)
            + Text(T("result.proposal.tail"))
        if let slowest = hard.map(\.startBpm).min() {
            text = text + Text(" ") + Text(SheetMarks.canMark(piece.sections) ? T("result.proposal.hard", slowest) : T("result.proposal.hard.list", slowest))
        }
        return text
            .font(Stil.text(.body))
            .foregroundStyle(Stil.muted)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var facts: some View {
        VStack(spacing: 0) {
            if !analysis.instrument.isEmpty { FactLine(label: T("result.instrument"), value: analysis.instrument) }
            if !analysis.key.isEmpty { FactLine(label: T("result.key"), value: analysis.key) }
            if !analysis.timeSignature.isEmpty { FactLine(label: T("result.time"), value: analysis.timeSignature) }
            FactLine(label: T("result.tempo"), value: tempoText)
            if analysis.totalBars > 0 { FactLine(label: T("result.bars"), value: "\(analysis.totalBars)") }
            FactLine(label: T("result.level"), value: Level.title(analysis.level))
        }
    }

    private var tempoText: String {
        let marking = analysis.tempoMarking.trimmingCharacters(in: .whitespacesAndNewlines)
        if analysis.tempoBpm > 0 && !marking.contains("\(analysis.tempoBpm)") {
            return marking.isEmpty ? "♩ = \(analysis.tempoBpm)" : "\(marking) · ♩ = \(analysis.tempoBpm)"
        }
        return marking.isEmpty ? T("result.tempo.none") : marking
    }

    private func sectionRow(_ section: PieceSection, ladder: TempoLadder) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(section.title)
                    .font(Stil.text(.body, weight: .semibold))
                    .foregroundStyle(Stil.ink)
                Spacer()
                DifficultyMarks(value: section.difficulty)
            }
            Text(T("result.section.tempo", ladder.startBpm, ladder.targetBpm, ladder.steps.count))
                .font(Stil.text(.footnote))
                .monospacedDigit()
                .foregroundStyle(Stil.muted)
            if !section.tip.isEmpty {
                Text(section.tip)
                    .font(Stil.text(.subheadline))
                    .foregroundStyle(Stil.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Hairline().padding(.top, 6)
        }
    }

    @ViewBuilder
    private func actions(_ piece: Piece) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if limitReached {
                Text(T("result.limit", AppRecipe.freePieces))
                    .font(Stil.text(.subheadline))
                    .foregroundStyle(Stil.muted)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("result.unlock")) { showPaywall = true }
                    .buttonStyle(.pult)
                Button(T("result.replace")) { confirmReplace = true }
                    .buttonStyle(.pultSecondary)
            } else {
                Button {
                    var adopted = piece
                    store.attachPhotos(scan.images, to: &adopted)
                    store.add(adopted)
                    onAdopted(adopted)
                } label: {
                    Label(T("result.adopt"), systemImage: "arrow.right")
                        .labelStyle(TrailingIconLabel())
                }
                .buttonStyle(.pult)
            }
        }
    }

    private var links: some View {
        HStack(spacing: 16) {
            if scan.canReanalyze {
                Button(T("result.correct")) { showCorrection = true }
                    .buttonStyle(.pultLink)
            }
            Button(T("result.retake")) { scan.retake() }
                .buttonStyle(.pultLink)
        }
    }
}

/// Niveau aus der Auswertung.
enum Level {
    static func title(_ raw: String) -> String {
        switch raw {
        case "beginner": return T("q.level.beginner")
        case "elementary": return T("q.level.elementary")
        case "intermediate": return T("q.level.intermediate")
        case "advanced": return T("q.level.advanced")
        default: return T("level.unknown")
        }
    }
}

/// Text vor dem Symbol (Pfeil am Ende des Knopfs).
struct TrailingIconLabel: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            configuration.title
            configuration.icon
        }
    }
}

/// Eckige Kästchen mit Haarlinie, umbrechend (Tonart, Takt, Tempo, Takte).
struct FactChips: View {
    let values: [String]

    var body: some View {
        ChipFlow(spacing: 8) {
            ForEach(values, id: \.self) { value in
                Text(value)
                    .font(Stil.text(.subheadline, weight: .medium))
                    .foregroundStyle(Stil.ink)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .overlay(Rectangle().stroke(Stil.ink, lineWidth: Stil.staffLineWidth))
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Einfache umbrechende Zeile.
struct ChipFlow: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, row: CGFloat = 0, widest: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0 && x + size.width > width { y += row + spacing; x = 0; row = 0 }
            x += size.width + spacing
            row = max(row, size.height)
            widest = max(widest, x - spacing)
        }
        return CGSize(width: min(widest, width), height: y + row)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, row: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > bounds.minX && x + size.width > bounds.maxX { y += row + spacing; x = bounds.minX; row = 0 }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            row = max(row, size.height)
        }
    }
}
