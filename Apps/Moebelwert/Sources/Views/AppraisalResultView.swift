import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach den Fotos, aufgebaut wie ein Gutachten-Blatt:
/// Stempel (Original / Nachbau / im Stil von), Bestimmung mit Gründen, die Entscheidung mit Rechnung,
/// Spurensuche, Zustand, Verkaufswege.
struct AppraisalResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(ScanRequest.self) private var request

    let images: [UIImage]
    let analysis: FurnitureAppraisal
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; `true`, wenn das Stück gespeichert wurde.
    let onDone: (Bool) -> Void

    @State private var diy: Bool
    @State private var saved: Piece?
    @State private var showDetail = false
    @State private var showKnowMore = false
    @State private var knownFacts = ""

    private let answers = OnboardingStore.load()
    private var skill: Skill { Skill(answers: answers) }
    private var goal: Goal { Goal(rawValue: answers["goal"] ?? "") ?? .decide }
    private var photoCount: Int { images.count }

    init(images: [UIImage], analysis: FurnitureAppraisal, isDemo: Bool, onRetake: @escaping () -> Void, onDone: @escaping (Bool) -> Void) {
        self.images = images
        self.analysis = analysis
        self.isDemo = isDemo
        self.onRetake = onRetake
        self.onDone = onDone
        _diy = State(initialValue: Skill(answers: OnboardingStore.load()) != .noTools)
    }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable { content } else { notUsable }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(saved != nil) }
                }
            }
            .navigationDestination(isPresented: $showDetail) {
                if let saved { PieceDetailView(piece: saved) }
            }
            .sheet(isPresented: $showKnowMore) { knowMoreSheet }
        }
    }

    // MARK: Nicht auswertbar

    private var notUsable: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(uiImage: images[0]).resizable().scaledToFill()
                .frame(width: 160, height: 200)
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            Text(analysis.isFurniture ? T("result.poor.title") : T("result.none.title"))
                .font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(analysis.note.isEmpty ? (analysis.isFurniture ? T("result.poor.body") : T("result.none.body")) : analysis.note)
                .font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("result.none.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.primary)
        }
        .padding(28)
    }

    // MARK: Gutachten

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                identification
                DecisionCard(analysis: analysis, skill: skill, goal: goal, diy: $diy)
                dealerLine
                if Selling.needsAppraiser(analysis) { AppraiserNote() }
                clues
                conditionCard
                if goal != .buy {
                    SectionHeader(T("result.channels"))
                    ChannelList(analysis: analysis)
                }
                sourceLine
                if isDemo { DemoPill() }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { actions }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack(alignment: .bottomLeading) {
                Image(uiImage: images[0]).resizable().scaledToFill()
                    .frame(maxWidth: .infinity).frame(height: 230)
                    .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                    .accessibilityHidden(true)
                AttributionStamp(attribution: analysis.attribution).padding(14)
            }
            Text(analysis.piece.title).font(theme.heading(.title)).fixedSize(horizontal: false, vertical: true)
            FlowLayout(spacing: 8) {
                if !analysis.piece.era.isEmpty { Chip(analysis.piece.era, systemImage: "calendar") }
                if !analysis.piece.style.isEmpty { Chip(analysis.piece.style, systemImage: "paintpalette") }
                Chip(photoCount == 1 ? T("result.photos.one") : T("result.photos", photoCount), systemImage: "camera")
            }
        }
    }

    private var identification: some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("result.ident")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                FactRow(label: T("result.origin"), value: makerLine, confidence: analysis.attributionConfidence,
                        reason: analysis.attributionReason, photoCount: photoCount)
                Divider()
                FactRow(label: T("result.era"), value: analysis.piece.era.isEmpty ? T("result.unknown") : analysis.piece.era,
                        confidence: analysis.piece.eraConfidence, reason: analysis.piece.eraReason, photoCount: photoCount)
                if !analysis.piece.style.isEmpty {
                    Divider()
                    FactRow(label: T("result.style"), value: analysis.piece.style,
                            confidence: analysis.piece.styleConfidence, reason: "", photoCount: photoCount)
                }
                if !analysis.piece.materials.isEmpty {
                    Divider()
                    FactRow(label: T("result.material"), value: analysis.piece.materials.joined(separator: ", "),
                            confidence: nil, reason: "", photoCount: photoCount)
                }
                if photoCount < 2 {
                    Label(T("result.onePhoto"), systemImage: "camera.badge.ellipsis")
                        .font(theme.font(.footnote, weight: .semibold)).foregroundStyle(.orange)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button { showKnowMore = true } label: {
                    Label(T("result.knowMore"), systemImage: "pencil.and.list.clipboard")
                }
                .buttonStyle(.secondary)
                .padding(.top, 4)
            }
        }
    }

    /// Hersteller nur mit Beleg; sonst "im Stil von".
    private var makerLine: String {
        let name = [analysis.piece.designer, analysis.piece.maker].filter { !$0.isEmpty }.joined(separator: " · ")
        switch analysis.attribution {
        case "original", "licensed_reissue":
            return name.isEmpty ? T("attribution.\(analysis.attribution)") : name
        case "later_copy":
            return name.isEmpty ? T("attribution.later_copy") : T("result.copyOf", name)
        case "in_the_style_of":
            return analysis.piece.style.isEmpty ? T("attribution.in_the_style_of") : T("result.styleOf", analysis.piece.style)
        default:
            return T("result.noMaker")
        }
    }

    private var dealerLine: some View {
        let dealer = analysis.value.dealerAsking.normalized
        return Group {
            if !dealer.isZero {
                Label(T("result.dealer", Money.range(dealer)), systemImage: "storefront")
                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var clues: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(T("result.clues"))
            Card {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(analysis.clues) { ClueRow(clue: $0) }
                    if !analysis.missingChecks.isEmpty {
                        Divider()
                        Text(T("result.missing")).font(theme.font(.subheadline, weight: .bold))
                        ForEach(analysis.missingChecks) { check in
                            VStack(alignment: .leading, spacing: 2) {
                                Label(check.check, systemImage: "viewfinder").font(theme.font(.subheadline, weight: .semibold))
                                Text(check.why).font(theme.font(.footnote)).foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        Button(T("result.addPhoto"), action: onRetake).buttonStyle(.secondary)
                    }
                }
            }
        }
    }

    private var conditionCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(T("result.condition")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    Spacer()
                    Text(analysis.condition.finishTitle).font(theme.font(.caption, weight: .semibold)).foregroundStyle(theme.accent)
                }
                Text(analysis.condition.title).font(theme.font(.headline, weight: .bold))
                if !analysis.condition.summary.isEmpty {
                    Text(analysis.condition.summary).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ForEach(analysis.condition.issues, id: \.self) { issue in
                    Label(issue, systemImage: "smallcircle.filled.circle").font(theme.font(.footnote))
                }
            }
        }
    }

    private var sourceLine: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(T("result.source", T("certainty.\(analysis.valueConfidence)")), systemImage: "info.circle")
                .font(theme.font(.footnote)).foregroundStyle(.secondary)
            if !analysis.valueReason.isEmpty {
                Text(analysis.valueReason).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !analysis.note.isEmpty {
                Text(analysis.note).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(T("result.disclaimer")).font(theme.font(.caption)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var actions: some View {
        VStack(spacing: 8) {
            Button(saved == nil ? T("result.save") : T("result.open")) {
                if saved == nil { save() }
                showDetail = true
            }
            .buttonStyle(.primary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }

    // MARK: Eigenes Wissen

    private var knowMoreSheet: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("know.placeholder"), text: $knownFacts, axis: .vertical)
                        .lineLimit(3...6)
                } footer: {
                    Text(T("know.footer"))
                }
            }
            .navigationTitle(T("know.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { showKnowMore = false } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("know.rerun")) {
                        request.knownFacts = knownFacts
                        showKnowMore = false
                        onRetake()
                    }
                    .disabled(knownFacts.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func save() {
        let piece = Piece(analysis: analysis, photo: ImagePrep.uploadJPEG(images[0]), photoCount: photoCount)
        piece.doItYourself = diy
        piece.plan = RestoreMath.recommendation(analysis, diy: diy, skill: skill)
        context.insert(piece)
        try? context.save()
        saved = piece
        let all = (try? context.fetch(FetchDescriptor<Piece>())) ?? []
        Achievements.evaluate(pieces: all, badges: badges)
    }
}
