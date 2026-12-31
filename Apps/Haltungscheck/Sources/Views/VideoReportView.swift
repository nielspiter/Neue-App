import SwiftUI
import SwiftData
import PhotoCore

/// Auswertung eines Videos auf dem iPhone: nur die Wiederholungen selbst (`MotionRules.part`), Winkel im entscheidenden Moment,
/// Wiederholungen. Nichts davon verlässt das Gerät.
struct VideoReportView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \TechniqueCheck.date, order: .reverse) private var checks: [TechniqueCheck]

    let movie: URL
    let exercise: Exercise
    let onClose: () -> Void
    let onPhoto: (Exercise) -> Void
    /// Das Standbild des entscheidenden Moments an die KI geben (nur dieses eine Bild verlässt das iPhone).
    var onAnalyzeStill: ((Exercise, UIImage) -> Void)?
    /// „Noch mal aufnehmen“: schließt den Bericht und öffnet die Aufnahme derselben Übung wieder.
    var onRetake: (() -> Void)?
    /// Nur für Bildschirmfotos (`-shotVideo`): fertiges Beispiel-Ergebnis statt der Auswertung eines echten Videos.
    var preset: Phase? = nil

    enum Phase {
        case working
        case failed(VideoAnalyzer.Failure)
        case done(VideoAnalyzer.Output)
    }

    @State private var phase: Phase = .working
    @State private var saved = false
    @State private var saveFailed = false
    @State private var confirmClose = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Neue Gestaltung: Der Bericht ist gerollt, ab dann bleibt der Streifen unter der Uhr frei.
    @State private var isMoved = false
    /// Neue Gestaltung: Das Kleingedruckte ist ganz aufgeklappt.
    @State private var showsAllNotes = false

    /// Neue Gestaltung des fertigen Ergebnisses; ein Fehlschlag hat seine eigene Seite (`FilmGuidePage`), das Auswerten sieht aus wie bisher.
    private var isBold: Bool {
        guard case .done = phase else { return false }
        return LookVariant.shown(lookRaw) == .bold
    }

    /// Fertiges Ergebnis, das noch nicht im Verlauf steht; mit dem Schließen wäre es samt Aufnahme weg.
    private var isUnsaved: Bool {
        if case .done = phase { return !saved }
        return false
    }

    var body: some View {
        NavigationStack {
            Group {
                switch phase {
                case .working: working
                case .failed(let failure):
                    // Eine Datei, die sich nicht öffnen lässt, wird durch besseres Filmen nicht lesbar: dort bleibt die bisherige Seite.
                    if LookVariant.shown(lookRaw) == .bold, failure != .unreadable { boldFailed(failure) } else { failed(failure) }
                case .done(let output):
                    if isBold { boldReport(output) } else { report(output) }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .top, spacing: 0) {
                if !isBold {
                    PageBar(title: exercise.title) {
                        Button(action: askClose) { HeadIcon("xmark") }
                            .accessibilityLabel(T("common.close"))
                    } trailing: {
                        EmptyView()
                    }
                    .background(Brand.page, ignoresSafeAreaEdges: .top)
                }
            }
            .overlay(alignment: .top) {
                if isBold, isMoved { Color.clear.frame(height: 1).background(Brand.page, ignoresSafeAreaEdges: .top) }
            }
            .overlay(alignment: .topTrailing) {
                if isBold { floatingClose }
            }
            .screenBackground()
            .toolbar(.hidden, for: .navigationBar)
            .confirmationDialog(T("video.close.q"), isPresented: $confirmClose, titleVisibility: .visible) {
                Button(T("result.save")) {
                    if case let .done(output) = phase, saveResult(output) { close() }
                }
                Button(T("edit.close.drop"), role: .destructive, action: close)
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("video.close.msg"))
            }
            .saveFailedAlert($saveFailed)
        }
        .task {
            if let preset {
                phase = preset
                return
            }
            do {
                let output = try await VideoAnalyzer.analyze(url: movie, exercise: exercise)
                withAnimation { phase = .done(output) }
                Haptics.success()
            } catch let failure as VideoAnalyzer.Failure {
                phase = .failed(failure)
                Haptics.warning()
            } catch {
                phase = .failed(.unreadable)
            }
        }
    }

    private func askClose() {
        if isUnsaved { confirmClose = true } else { close() }
    }

    /// Schließen über dem Bild, auf eigenem Grund.
    private var floatingClose: some View {
        Button(action: askClose) {
            Image(systemName: "xmark")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Brand.ink)
                .frame(width: 44, height: 44)
                .background(Brand.page, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
        .padding(.trailing, 16)
        .padding(.top, 6)
    }

    // MARK: Ablauf

    private var working: some View {
        VStack(spacing: 18) {
            ProgressView().controlSize(.large)
            Text(T("video.working")).font(Brand.heading(.title2)).foregroundStyle(Brand.ink)
            Text(T("video.working.d")).font(Brand.font(.body)).foregroundStyle(Brand.muted).multilineTextAlignment(.center)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func failed(_ failure: VideoAnalyzer.Failure) -> some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 8) {
                    BodyFigureView(figure: .standard(exercise), quiet: true)
                        .frame(height: 220)
                        .padding(.bottom, 16)
                    Text(Self.failTitle(failure))
                        .font(Brand.heading(.title2))
                        .foregroundStyle(Brand.ink)
                    Text(Self.failText(failure, exercise: exercise))
                        .font(Brand.font(.body))
                        .foregroundStyle(Brand.muted)
                    Spacer(minLength: 24)
                    if onRetake != nil {
                        Button(T("video.retake"), action: retake).buttonStyle(MainButtonStyle())
                    }
                    if Features.aiPhotoCheck {
                        Button(T("video.photoInstead")) { onPhoto(exercise) }.buttonStyle(SoftButtonStyle())
                    }
                    Button(T("common.close"), action: close).buttonStyle(SoftButtonStyle())
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
                .frame(minHeight: geo.size.height)
            }
        }
    }

    private func boldFailed(_ failure: VideoAnalyzer.Failure) -> some View {
        let photo: (() -> Void)? = Features.aiPhotoCheck ? { onPhoto(exercise) } : nil
        let again: (() -> Void)? = onRetake == nil ? nil : { retake() }
        return FilmGuidePage(exercise: exercise, title: failure == .unclear ? Self.failTitle(failure) : T("video.fail.pose.you"),
                             reason: Self.failReason(failure, exercise: exercise), onPhoto: photo, onRetake: again, onClose: close)
    }

    /// Was außer dem Filmen noch zählt: wie viele Wiederholungen nötig sind und welcher Teil des Videos ausgewertet wird.
    static func failReason(_ failure: VideoAnalyzer.Failure, exercise: Exercise) -> String? {
        guard failure == .unclear else { return nil }
        let limits: [String] = exercise == .pushup ? [T("video.fail.pushup")] : []
        let all: [String] = [T("video.fail.unclear.d")] + limits + [T("video.first20")]
        return all.joined(separator: " ")
    }

    static func failTitle(_ failure: VideoAnalyzer.Failure) -> String {
        switch failure {
        case .unreadable: return T("video.fail.read")
        case .tooFewFrames: return T("video.fail.pose")
        case .unclear: return T("video.fail.unclear")
        }
    }

    /// Bei zu wenig klaren Wiederholungen zusätzlich, was dafür nötig ist und welcher Teil des Videos zählt.
    static func failText(_ failure: VideoAnalyzer.Failure, exercise: Exercise) -> String {
        // Eine Datei, die sich nicht öffnen lässt, wird durch besseres Filmen nicht lesbar.
        if failure == .unreadable { return T("video.fail.read.d") }
        guard failure == .unclear else { return T("video.fail.tip") }
        // Auf den Knien oder mit den Händen auf einer Bank passen die Zielwinkel nicht; das muss dastehen, sonst hilft auch das nächste Video nicht.
        let limits = exercise == .pushup ? [T("video.fail.pushup")] : []
        return ([T("video.fail.unclear.d")] + limits + [T("video.fail.tip"), T("video.first20")]).joined(separator: " ")
    }

    private func retake() {
        try? FileManager.default.removeItem(at: movie)
        onRetake?()
    }

    // MARK: Bericht

    private func results(_ output: VideoAnalyzer.Output) -> [AngleResult] {
        exercise.checks.compactMap { check in
            output.part.angles[check.joint].map {
                AngleResult(joint: check.joint, degrees: $0.rounded(), measured: true, check: check, comment: "")
            }
        }
    }

    private func report(_ output: VideoAnalyzer.Output) -> some View {
        let results = results(output)
        let findings = output.part.findings
        let scales = AngleVerdict.split(results).open.count
        return GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {
                        TechniqueStage(image: output.keyImage, pose: output.part.shown.pose, exercise: exercise, results: results,
                                       drawn: preset != nil,
                                       height: typeSize.isAccessibilitySize ? 228 : TechniqueStage.height(room: geo.size.height, scales: scales))
                        head(output, results: results, findings: findings)
                            .padding(.horizontal, 20)
                    }
                    // Bild, Urteil, Winkel und die Grenze der Prüfung füllen genau eine Seite; alles Weitere beginnt darunter.
                    .frame(minHeight: typeSize.isAccessibilitySize ? nil : geo.size.height, alignment: .top)
                    VStack(alignment: .leading, spacing: 0) {
                        if !typeSize.isAccessibilitySize {
                            Button(T("video.retake"), action: retake)
                                .buttonStyle(SoftButtonStyle())
                                .padding(.top, 20)
                        }
                        details(output)
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 24)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !typeSize.isAccessibilitySize {
                saveButton(output, findings: findings, results: results).thumbPanel()
            }
        }
    }

    // MARK: Bericht, neue Gestaltung

    /// Das Bild randlos bis unter die Uhr, darunter Urteil, Handlung, Schmerz-Hinweis und die Grenze der Prüfung. Das Bild nimmt, was
    /// der Text übrig lässt.
    private func boldReport(_ output: VideoAnalyzer.Output) -> some View {
        let results = results(output)
        let findings = output.part.findings
        let isLarge = typeSize.isAccessibilitySize
        return GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {
                        boldStage(output, results: results, top: geo.safeAreaInsets.top)
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: isLarge ? 260 : 300, maxHeight: isLarge ? 260 : .infinity)
                        boldHead(results: results, findings: findings)
                            .padding(.horizontal, 20)
                    }
                    .frame(minHeight: isLarge ? nil : geo.size.height, alignment: .top)
                    VStack(alignment: .leading, spacing: 0) {
                        if !isLarge {
                            Button(T("video.retake"), action: retake)
                                .buttonStyle(SoftButtonStyle())
                                .padding(.top, 20)
                        }
                        details(output)
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 24)
                .background { ScrollMark(isMoved: $isMoved) }
            }
            .coordinateSpace(name: ScrollMark.space)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            saveButton(output, findings: findings, results: results).thumbPanel(hasLine: isMoved || isLarge)
        }
    }

    private func boldStage(_ output: VideoAnalyzer.Output, results: [AngleResult], top: CGFloat) -> some View {
        // Nur im Beispiel für Bildschirmfotos: die Figur freigestellt, mit den am Bild gemessenen Gelenken.
        let figure = BodyFigure.example()
        let isExample = preset != nil && !output.part.findings.isEmpty
        let art: String? = isExample && figure.joints != nil ? figure.art : nil
        let shown: BodyPose = output.part.shown.pose
        let pose: BodyPose = art == nil ? shown : figure.joints ?? shown
        return BoldStage(image: output.keyImage, art: art, pose: pose, exercise: exercise, results: results, top: top)
    }

    /// Drei Schriftgrößen: das Urteil, was zu tun ist (17) und Nebentext (15). Der abweichende Winkel und sein Ziel stehen im Bild, die
    /// Skala dazu hinter „Mehr“. Liegt nichts daneben, nennt das Bild keine Zahl; dann stehen alle Winkel offen hier.
    private func boldHead(results: [AngleResult], findings: [MotionFinding]) -> some View {
        let isOutside = (AngleVerdict.mostImportant(results)?.status ?? .ok) != .ok
        return VStack(alignment: .leading, spacing: 0) {
            boldTitle(titleText(results: results, findings: findings))
            if let advice = AngleVerdict.advice(exercise: exercise, results: results) {
                Text(advice)
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
            }
            painNote.padding(.top, 16)
            // Die Grenze steht vor den Winkeln, damit auch „im Zielbereich“ nie wie eine Entwarnung dasteht.
            boldNotes(hasFindings: !findings.isEmpty, hidden: isOutside ? results : []).padding(.top, 14)
            if !isOutside { boldAngles(results).padding(.top, 10).padding(.bottom, 14) }
            if typeSize.isAccessibilitySize {
                Button(T("video.retake"), action: retake)
                    .buttonStyle(SoftButtonStyle())
            }
        }
    }

    /// „Bei Schmerzen sofort aufhören.“ auf eigenem Grund, immer offen und direkt unter dem, was zu tun ist.
    private var painNote: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "exclamationmark.triangle")
                .accessibilityHidden(true)
            Text(T("video.pain"))
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(Brand.font(.body, weight: .medium))
        .foregroundStyle(Brand.ink)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Brand.surface2, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    /// Die Winkel mit ihrem Zielbereich, darunter, welche schon passen.
    private func boldAngles(_ results: [AngleResult]) -> some View {
        let parts = AngleVerdict.split(results)
        return VStack(alignment: .leading, spacing: 10) {
            ForEach(parts.open) { AngleSpanScale(result: $0, goalStyle: .subheadline) }
            if !parts.fine.isEmpty {
                Text(T("angle.fine", parts.fine.map(\.joint.title).joined(separator: ", ")))
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Die Grenze der Prüfung steht immer da, hinter „Mehr“ die Winkel aus `hidden` und der volle Wortlaut.
    private func boldNotes(hasFindings: Bool, hidden: [AngleResult]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            AdaptiveStack(spacing: 10, vertical: .center) {
                noteText(VideoHonesty.openNoteKeys(hasFindings: hasFindings))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button {
                    ListMotion.run { showsAllNotes.toggle() }
                } label: {
                    HStack(spacing: 5) {
                        Text(showsAllNotes ? T("lifts.less") : T("routine.more"))
                            .font(Brand.font(.subheadline, weight: .medium))
                        Image(systemName: showsAllNotes ? "chevron.up" : "chevron.down")
                            .font(.system(size: 11, weight: .semibold))
                            .accessibilityHidden(true)
                    }
                    .foregroundStyle(Brand.ink)
                    .fixedSize()
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            if showsAllNotes {
                if !hidden.isEmpty { boldAngles(hidden).padding(.top, 6).padding(.bottom, 14) }
                noteText(VideoHonesty.moreNoteKeys).padding(.bottom, 8)
            }
        }
    }

    private func noteText(_ keys: [String]) -> some View {
        Text(keys.map { T($0) }.joined(separator: " "))
            .font(Brand.font(.subheadline))
            .foregroundStyle(Brand.muted)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func boldTitle(_ full: String) -> some View {
        let parts = AngleVerdict.estimateParts(full)
        var text = Text(parts.verdict).foregroundStyle(Brand.ink)
        if let note = parts.note {
            text = text + Text(" " + note.replacingOccurrences(of: " ", with: "\u{00A0}")).font(Brand.font(.body)).kerning(0).foregroundStyle(Brand.muted)
        }
        return text
            .font(Brand.headingBig(typeSize.isAccessibilitySize ? 34 : 33))
            .kerning(-0.6)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private func titleText(results: [AngleResult], findings: [MotionFinding]) -> String {
        let count = findings.count == 1 ? T("video.head.count.one") : T("video.head.count", findings.count)
        return AngleVerdict.title(exercise: exercise, results: results) ?? (findings.isEmpty ? T("video.head.noDeviation") : count)
    }

    private func head(_ output: VideoAnalyzer.Output, results: [AngleResult], findings: [MotionFinding]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            verdict(results: results, findings: findings)
            if typeSize.isAccessibilitySize {
                saveButton(output, findings: findings, results: results).padding(.top, 20)
                Button(T("video.retake"), action: retake)
                    .buttonStyle(SoftButtonStyle())
                    .padding(.top, 10)
            }
            angles(results).padding(.top, 14)
            // Die Grenze der Video-Prüfung steht auf der ersten Seite, über den Einzelheiten (Freigabe-Befund A12).
            // Kein grünes Gesamturteil, keine Entwarnung.
            Text(VideoHonesty.reportHeadNoteKeys(hasFindings: !findings.isEmpty).map { T($0) }.joined(separator: " "))
            .font(Brand.font(.footnote))
            .foregroundStyle(Brand.muted)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 14)
        }
    }

    /// Offen steht nur, was neben dem Ziel liegt; die übrigen Winkel nennt eine Zeile. Liegt nichts daneben, stehen alle offen.
    private func angles(_ results: [AngleResult]) -> some View {
        let parts = AngleVerdict.split(results)
        // Nur der eine Winkel, um den es im Urteil geht, steht groß.
        let main = AngleVerdict.mostImportant(results).flatMap { ($0.status ?? .ok) != .ok ? $0.joint : nil }
        return VStack(alignment: .leading, spacing: 12) {
            ForEach(parts.open) { AngleSpanScale(result: $0, isProminent: $0.joint == main) }
            if !parts.fine.isEmpty {
                Text(T("angle.fine", parts.fine.map(\.joint.title).joined(separator: ", ")))
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(Brand.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func verdict(results: [AngleResult], findings: [MotionFinding]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            title(titleText(results: results, findings: findings))
            if let advice = AngleVerdict.advice(exercise: exercise, results: results) {
                // Die Handlung ist das, was man nach dem Bild liest: groß und dunkel.
                Text(advice)
                    .font(Brand.font(.title3))
                    .foregroundStyle(Brand.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
        }
        .padding(.top, 14)
    }

    /// Seitentitel; der Zusatz „(geschätzt)“ bleibt gleich groß, tritt aber grau und in normaler Stärke zurück.
    private func title(_ full: String) -> some View {
        let parts = AngleVerdict.estimateParts(full)
        var text = Text(parts.verdict).foregroundStyle(Brand.ink)
        if let note = parts.note {
            text = text + Text(" " + note).font(Brand.font(.largeTitle)).foregroundStyle(Brand.muted)
        }
        return text
            .font(Brand.heading(.largeTitle))
            .kerning(-0.6)
            .typesettingLanguage(Locale.Language(identifier: "und"))
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .accessibilityAddTraits(.isHeader)
    }

    private func saveButton(_ output: VideoAnalyzer.Output, findings: [MotionFinding], results: [AngleResult]) -> some View {
        Button(saved ? T("result.saved") : T("result.save")) {
            save(output, findings: findings, results: results)
        }
        .buttonStyle(MainButtonStyle())
        .disabled(saved)
    }

    /// Alles Weitere unter dem Urteil: Standbild, Startposition, Spannen, Datenschutz, medizinischer Hinweis.
    @ViewBuilder
    private func details(_ output: VideoAnalyzer.Output) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(T("video.more"))
            Text(facts(output))
                .font(Brand.font(.body))
                .foregroundStyle(Brand.muted)
                .fixedSize(horizontal: false, vertical: true)
            if let startImage = output.startImage, let start = output.part.start {
                AdaptiveStack(spacing: 14, vertical: .center) {
                    PoseOverlayImage(image: startImage, pose: start.pose, results: [])
                        .frame(width: 110)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("video.start")).font(Brand.font(.body, weight: .medium)).foregroundStyle(Brand.ink)
                        Text(T("video.start.d", start.time.oneDecimal)).font(Brand.font(.subheadline)).foregroundStyle(Brand.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(.top, 32)
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("video.range")).padding(.bottom, 4)
            ForEach(exercise.checks, id: \.joint) { check in
                if let range = MotionRules.range(output.part.samples, joint: check.joint) {
                    rangeRow(check.joint.title, low: range.lowerBound, high: range.upperBound)
                    Hairline()
                }
            }
        }
        .padding(.top, 28)
        // Die Fehlerliste mit Merksätzen kommt von der KI und braucht ein Foto.
        // Version 1.0 ohne KI-Foto-Prüfung (`Features`): samt Knöpfen ausgeblendet.
        if Features.aiPhotoCheck { aiPart(output) }
        VStack(alignment: .leading, spacing: 12) {
            Text(T("video.privacy")).font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
                .fixedSize(horizontal: false, vertical: true)
            MedicalDisclaimer(text: T("disclaimer"))
        }
        .padding(.top, 24)
    }

    private func facts(_ output: VideoAnalyzer.Output) -> String {
        var facts: [String] = [T("video.keyframe", output.part.shown.time.oneDecimal), T("video.frames", output.part.samples.count)]
        if let reps = MotionRules.shownReps(output.part, exercise: exercise) { facts.append(reps == 1 ? T("video.reps.one") : T("video.reps", reps)) }
        return facts.joined(separator: ", ") + ". " + T("video.first20")
    }

    private func rangeRow(_ name: String, low: Double, high: Double) -> some View {
        AdaptiveStack(spacing: 4, vertical: .firstTextBaseline) {
            Text(name).foregroundStyle(Brand.ink)
            Spacer(minLength: 4)
            Text(T("video.range.value", AngleText.rounded(low), AngleText.rounded(high))).foregroundStyle(Brand.muted)
        }
        .font(Brand.font(.body))
        .frame(minHeight: 48)
        .accessibilityElement(children: .combine)
    }

    private func aiPart(_ output: VideoAnalyzer.Output) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(T("video.ai.title"))
            Text(T("video.ai.body", exercise.checkpoint)).font(Brand.font(.body)).foregroundStyle(Brand.muted)
            if let onAnalyzeStill {
                Button(T("video.analyzeStill")) { onAnalyzeStill(exercise, output.keyImage) }.buttonStyle(SoftButtonStyle())
                Text(T("privacy.photo")).font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
            }
            Button(T("video.photoInstead")) { onPhoto(exercise) }.buttonStyle(SoftButtonStyle())
        }
        .padding(.top, 28)
    }

    private func findingTitle(_ finding: MotionFinding) -> String {
        T(finding.above ? "video.finding.high" : "video.finding.low", finding.joint.title)
    }

    private func findingDetail(_ finding: MotionFinding) -> String {
        guard let check = finding.check else { return "" }
        let range = TechniqueMath.displayRange(finding.degrees)
        return T("video.finding.d", range.low, range.high, Int(check.target.lowerBound), Int(min(check.target.upperBound, 180)))
    }

    private func saveResult(_ output: VideoAnalyzer.Output) -> Bool {
        save(output, findings: output.part.findings, results: results(output))
        return saved
    }

    private func save(_ output: VideoAnalyzer.Output, findings: [MotionFinding], results: [AngleResult]) {
        guard !saved else { return }
        let analysis = TechniqueAnalysis(
            usable: true, issue: "none", exercise: exercise.rawValue, view: "side", phase: "video",
            // Video-Werte sind Schätzungen: nie als „Sicher gesehen“ speichern (Freigabe-Befund A7/A12).
            confidence: VideoHonesty.estimateConfidence, summary: T("video.summary"),
            angles: results.map { AngleReading(joint: $0.joint.rawValue, degrees: $0.degrees, comment: "") },
            faults: findings.map { finding in
                TechniqueFault(code: finding.code, title: findingTitle(finding),
                               severity: finding.status == .fix ? "medium" : "low", bodyPart: "",
                               why: findingDetail(finding), cue: "", drill: "", confidence: VideoHonesty.estimateConfidence)
            },
            strengths: [], mainCue: "", changeVsPrevious: "", painFlag: false, safetyNote: ""
        )
        let photo = ImagePrep.resized(output.keyImage, maxSide: 1200).jpegData(compressionQuality: 0.8)
        let check = TechniqueCheck(exercise: exercise.rawValue, photo: photo, analysis: analysis, pose: output.part.shown.pose,
                                   poseAspect: output.aspect, hits: TechniqueMath.hits(results))
        check.source = "video"
        context.insert(check)
        guard context.saveOrRestore() else {
            saveFailed = true
            return
        }
        Achievements.evaluate(context: context, badges: badges)
        saved = true
        Haptics.success()
    }

    private func close() {
        try? FileManager.default.removeItem(at: movie)
        onClose()
    }
}
