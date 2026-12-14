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
                    photos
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
                    DeskEdge().padding(.top, 12)

                    facts
                        .padding(.top, 8)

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

                    VStack(alignment: .leading, spacing: 10) {
                        PultLabel(T("result.sections"))
                        StaffStrip(sections: piece.sections, height: 40)
                        ForEach(piece.sections) { section in
                            sectionRow(section, ladder: piece.ladder(for: section))
                        }
                    }
                    .padding(.top, Stil.gap)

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

                    actions(piece)
                        .padding(.top, Stil.gap)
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
                    store.replace(old.id, with: piece)
                    onAdopted(piece)
                }
            }
        } message: {
            Text(T("result.replace.message", store.ownPieces.first?.displayTitle ?? ""))
        }
    }

    private var photos: some View {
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
                Button(T("result.adopt")) {
                    store.add(piece)
                    onAdopted(piece)
                }
                .buttonStyle(.pult)
            }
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
