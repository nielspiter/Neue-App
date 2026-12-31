import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis für Möbel im selben Aufbau wie bei Fundstücken: Wert, das Möbel auf seinem Brett und die Wege im Vergleich, darunter aufklappbare Zeilen.
struct AppraisalResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(ScanRequest.self) private var request
    @Environment(\.dynamicTypeSize) private var typeSize

    let images: [UIImage]
    let analysis: FurnitureAppraisal
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; `true`, wenn das Stück gespeichert wurde.
    let onDone: (Bool) -> Void

    @State private var diy: Bool
    @State private var gemerkt: UUID?
    @State private var nichtGesichert = false
    @State private var showDetail = false
    @State private var showKnowMore = false
    @State private var knownFacts = ""
    @State private var limitMessage: String?
    @State private var freigabe = ""

    private let answers = OnboardingStore.load()
    private var skill: Skill { Skill(answers: answers) }
    private var goal: Goal { Goal(rawValue: answers["goal"] ?? "") ?? .decide }
    private var photoCount: Int { images.count }
    /// Das hier gesicherte Möbel; `nil`, wenn es inzwischen auf seiner Seite gelöscht wurde.
    private var saved: Piece? { Piece.mit(gemerkt, in: context) }
    private var gefunden: [Klaerung.Befund] { saved.map { Klaerung.gefunden($0) } ?? Klaerung.gefunden(analysis) }
    private var klaerung: [Klaerung] { Klaerung.offen(gefunden, saved?.klaerungRaw ?? freigabe) }
    /// Aufheben geht schon vor dem Sichern; beim Sichern wandert die Antwort mit.
    private var aufheben: Binding<String> {
        Binding(get: { saved?.klaerungRaw ?? freigabe }, set: { neu in
            freigabe = neu
            if let saved {
                saved.klaerungRaw = neu
                context.sichernOderMelden()
            }
        })
    }

    init(images: [UIImage], analysis: FurnitureAppraisal, isDemo: Bool, onRetake: @escaping () -> Void, onDone: @escaping (Bool) -> Void) {
        #if DEBUG
        // Nur Bildschirmfotos: Zum Möbel-Beispiel gehört das Stuhlfoto, nicht die Vase der Demo-Kamera.
        if ScreenshotSupport.furnitureShot, let chair = ScreenshotSupport.demoPhoto("demo-stuhl").flatMap(UIImage.init(data:)) {
            var sample = analysis
            sample.piece.title = T("mw.seed.chair")
            self.images = [chair]
            self.analysis = sample
        } else {
            self.images = images
            self.analysis = analysis
        }
        #else
        self.images = images
        self.analysis = analysis
        #endif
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
            .safeAreaInset(edge: .top, spacing: 0) { Kopfzeile(onClose: { onDone(saved != nil) }) { EmptyView() } }
            .background(Inv.paper.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $showDetail) {
                if let saved { PieceDetailView(piece: saved) }
            }
            .sheet(isPresented: $showKnowMore) { knowMoreSheet }
            .alert(T("save.failed.title"), isPresented: $nichtGesichert) {
                Button(T("common.ok")) {}
            } message: {
                Text(T("save.failed.text"))
            }
            .alert(T("fair.title"), isPresented: Binding(get: { limitMessage != nil }, set: { if !$0 { limitMessage = nil } })) {
                Button(T("fair.ok"), role: .cancel) {}
            } message: {
                Text(limitMessage ?? "")
            }
        }
    }

    /// Neues Foto; mit Abo gilt auch hier die faire Grenze.
    private func retake() {
        if let message = FairUse.blockedMessage(core) { limitMessage = message } else { onRetake() }
    }

    // MARK: Nicht auswertbar

    private var gross: Bool { typeSize.isAccessibilitySize }

    private var notUsable: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                StueckAufBrett(foto: StueckFoto(image: images[0]), hoehe: 260)
                Text(analysis.isFurniture ? T("mw.result.poor.title") : T("mw.result.none.title"))
                    .font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                    .accessibilityAddTraits(.isHeader).padding(.top, 8)
                Text(analysis.note.isEmpty ? (analysis.isFurniture ? T("mw.result.poor.body") : T("mw.result.none.body")) : analysis.note)
                    .font(InvFont.text(17)).foregroundStyle(Inv.blue)
                Text(T("mw.result.none.free")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                if gross { Button(T("mw.result.none.retake"), action: retake).buttonStyle(.haupt).padding(.top, 12) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Inv.edge)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !gross { KnopfLeiste(linie: false) { Button(T("mw.result.none.retake"), action: retake).buttonStyle(.haupt) } }
        }
    }

    // MARK: Einschätzung

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                DecisionCard(foto: StueckFoto(image: images[0]), titel: analysis.piece.title, analysis: analysis, photoCount: photoCount,
                             skill: skill, goal: goal, diy: $diy, waechst: true)
                if gross { speichern.padding(.top, 8) }
                if !gefunden.isEmpty { KlaerungBlock(gefunden: gefunden, freigabe: aufheben) }
                VStack(spacing: 0) {
                    Rectangle().fill(Inv.line).frame(height: 1)
                    InvAbschnitt(title: T("short.why")) { identification }
                    InvAbschnitt(title: T("short.missing")) { missing }
                    if goal != .buy, klaerung.isEmpty { InvAbschnitt(title: T("short.sell")) { ChannelList(analysis: analysis) } }
                }
                Text(T("mw.result.disclaimer")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
                if isDemo {
                    Text(CoreText.current("demo.pill")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                }
            }
            .padding(.horizontal, Inv.edge)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { if !gross { KnopfLeiste(linie: false) { speichern } } }
    }

    private var speichern: some View {
        Button(saved == nil ? T("mw.result.save") : T("mw.result.open")) {
            if saved != nil || save() { showDetail = true }
        }
        .buttonStyle(.haupt)
    }

    /// Bestimmung mit Gründen, Spuren und Zustand.
    private var identification: some View {
        VStack(alignment: .leading, spacing: 16) {
            FactRow(label: T("mw.result.origin"), value: makerLine, confidence: analysis.attributionConfidence,
                    reason: analysis.attributionReason, photoCount: photoCount)
            FactRow(label: T("mw.result.era"), value: analysis.piece.era.isEmpty ? T("mw.result.unknown") : analysis.piece.era,
                    confidence: analysis.piece.eraConfidence, reason: analysis.piece.eraReason, photoCount: photoCount)
            if !analysis.piece.style.isEmpty {
                FactRow(label: T("mw.result.style"), value: analysis.piece.style,
                        confidence: analysis.piece.styleConfidence, reason: "", photoCount: photoCount)
            }
            if let wood = analysis.wood, !wood.name.isEmpty {
                FactRow(label: T("mw.result.wood"), value: wood.name, confidence: wood.confidence, reason: wood.reason, photoCount: photoCount)
            }
            if !analysis.piece.materials.isEmpty {
                FactRow(label: T("mw.result.material"), value: analysis.piece.materials.joined(separator: ", "),
                        confidence: nil, reason: "", photoCount: photoCount)
            }
            ForEach(analysis.clues) { ClueRow(clue: $0) }
            FactRow(label: T("mw.result.condition"), value: analysis.condition.title, confidence: nil, reason: "", photoCount: photoCount)
            if !analysis.condition.summary.isEmpty { paragraph(analysis.condition.summary) }
            ForEach(analysis.condition.issues, id: \.self) { StatusPunkt(text: $0, color: Inv.warn) }
        }
    }

    private var missing: some View {
        VStack(alignment: .leading, spacing: 12) {
            if photoCount < 2 { StatusPunkt(text: T("mw.result.onePhoto"), color: Inv.offen) }
            ForEach(analysis.missingChecks) { check in
                VStack(alignment: .leading, spacing: 2) {
                    Text(check.check).font(InvFont.text(15, relativeTo: .subheadline, weight: .semibold)).foregroundStyle(Inv.ink)
                    paragraph(check.why)
                }
            }
            paragraph(T("mw.result.source", T("mw.certainty.\(analysis.valueConfidence)")))
            if !analysis.valueReason.isEmpty { paragraph(analysis.valueReason) }
            let dealer = analysis.value.dealerAsking.normalized
            if !dealer.isZero { paragraph(T("mw.result.dealer", Geld.range(dealer))) }
            if !analysis.note.isEmpty { paragraph(analysis.note) }
            if klaerung.isEmpty, Selling.needsAppraiser(analysis) { AppraiserNote() }
            InvLink(title: T("mw.result.knowMore")) { showKnowMore = true }
            InvLink(title: T("mw.result.addPhoto"), action: retake)
        }
    }

    private func paragraph(_ text: String) -> some View {
        Text(text).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Hersteller nur mit Beleg; sonst "im Stil von".
    private var makerLine: String {
        let name = [analysis.piece.designer, analysis.piece.maker].filter { !$0.isEmpty }.joined(separator: " · ")
        switch analysis.attribution {
        case "original", "licensed_reissue":
            return name.isEmpty ? T("mw.attribution.\(analysis.attribution)") : name
        case "later_copy":
            return name.isEmpty ? T("mw.attribution.later_copy") : T("mw.result.copyOf", name)
        case "in_the_style_of":
            return analysis.piece.style.isEmpty ? T("mw.attribution.in_the_style_of") : T("mw.result.styleOf", analysis.piece.style)
        default:
            return T("mw.result.noMaker")
        }
    }

    // MARK: Eigenes Wissen

    private var knowMoreSheet: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("mw.know.placeholder"), text: $knownFacts, axis: .vertical)
                        .lineLimit(3...6)
                } footer: {
                    Text(T("mw.know.footer"))
                }
            }
            .navigationTitle(T("mw.know.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("mw.common.cancel")) { showKnowMore = false } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("mw.know.rerun")) {
                        request.knownFacts = knownFacts
                        showKnowMore = false
                        // Erst das Blatt schließen, dann Kamera oder Hinweis zeigen.
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { retake() }
                    }
                    .disabled(knownFacts.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func save() -> Bool {
        let piece = Piece(analysis: analysis, photo: ImagePrep.uploadJPEG(images[0]), photoCount: photoCount)
        piece.morePhotos = images.dropFirst().compactMap { ImagePrep.uploadJPEG($0) }
        piece.beispiel = isDemo
        piece.klaerungRaw = freigabe
        piece.doItYourself = diy
        piece.plan = RestoreMath.recommendation(analysis, diy: diy, skill: skill)
        context.insert(piece)
        guard context.sichern() else {
            nichtGesichert = true
            return false
        }
        gemerkt = piece.id
        let all = (try? context.fetch(FetchDescriptor<Piece>())) ?? []
        FurnitureAchievements.evaluate(pieces: all, badges: badges)
        return true
    }
}
