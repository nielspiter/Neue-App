import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis eines Technik-Checks: Foto mit Skelett und Winkeln, Punkte, Merksatz, Winkel mit Zielbereich, Fehlerliste.
struct TechniqueResultView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \TechniqueCheck.date, order: .reverse) private var checks: [TechniqueCheck]

    let images: [UIImage]
    let analysis: TechniqueAnalysis
    let chosen: Exercise
    let isDemo: Bool
    let onDone: () -> Void
    let onRetake: () -> Void
    /// Rückfrage zum Ergebnis (aus dem Kern): gestellte Frage und Weg, eine neue zu stellen.
    var question: String? = nil
    var onAsk: ((String) -> Void)?
    /// Falsche Übung erkannt oder gewählt: Ablauf schließen und Übung neu wählen.
    var onOtherExercise: (() -> Void)?
    /// Nur für Bildschirmfotos: gleich mit „Nur Figur“ öffnen.
    var startsWithFigureOnly = false

    @State private var shownImage: UIImage?
    @State private var detection: PoseDetector.Detection?
    @State private var detecting = true
    @State private var saved = false
    @State private var saveFailed = false
    @State private var celebrate = false
    @State private var reminderSet = false
    /// Mitteilungen sind in iOS aus.
    @State private var reminderBlocked = false
    @State private var draftQuestion = ""
    /// Fehlerbilder der vorherigen Foto-Aufnahme, beim Öffnen festgehalten (nach dem Speichern wäre es sonst diese).
    @State private var previousFaults: Int?
    /// Eigenes Foto unter der Strichfigur zeigen (umschaltbar: nur Figur).
    @State private var showsPhoto = true

    private var exercise: Exercise { Exercise(rawValue: analysis.exercise) ?? chosen }
    private var results: [AngleResult] {
        TechniqueMath.combine(analysis: analysis, measured: detection.map { AngleMath.measure($0.pose, aspect: $0.aspect) } ?? [:],
                              exercise: exercise)
    }
    private var previous: TechniqueCheck? { checks.first { $0.exercise == exercise.rawValue } }
    /// Vorherige Foto-Aufnahme derselben Übung (Video-Messungen benennen Fehler anders).
    private var previousPhoto: TechniqueCheck? { checks.first { $0.exercise == exercise.rawValue && $0.source == "photo" } }

    var body: some View {
        ZStack {
            if analysis.countsAsCheck {
                content
            } else if let reason = analysis.notJudgeableReason {
                notJudgeable(reason)
            } else {
                unusable
            }
            if celebrate { ConfettiView() }
        }
        .screenBackground()
        .saveFailedAlert($saveFailed)
        .alert(T("profile.reminders"), isPresented: $reminderBlocked) {
            Button(T("rest.denied.open")) {
                if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
            }
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("profile.rem.blocked"))
        }
        .task {
            if startsWithFigureOnly { showsPhoto = false }
            previousFaults = previousPhoto?.faultCount
            if isDemo {
                let figure = BodyFigure.standard(exercise)
                let pose = DemoArt.pose(figure)
                shownImage = DemoArt.image(figure: figure)
                detection = PoseDetector.Detection(pose: pose, aspect: DemoArt.aspect)
            } else {
                shownImage = images[0]
                detection = await PoseDetector.detect(images[0])
            }
            detecting = false
        }
    }

    // MARK: Nicht beurteilbar

    /// Eigenes Ergebnis: keine Fehler, keine Haken, sondern wie man es neu fotografiert (Urteil Runde 1, Nr. 2).
    private func notJudgeable(_ reason: String) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 14) {
                    Image(uiImage: images[0]).resizable().scaledToFill()
                        .frame(width: 96, height: 128)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("notjudge.title"))
                            .font(Brand.font(.footnote, weight: .medium))
                            .foregroundStyle(Brand.muted)
                        Text(localized("notjudge.\(reason)")).font(Brand.heading(.title3))
                        Text(T("result.notCounted")).font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
                    }
                }
                .padding(.top, 20)
                SectionHeader(T("notjudge.how"))
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Spacer()
                            BodyFigureView(figure: .standard(exercise)).frame(width: 170, height: 180)
                            Spacer()
                        }
                        ForEach(Array(retakeTips(reason).enumerated()), id: \.offset) { index, tip in
                            Label {
                                Text(tip).font(Brand.font(.subheadline))
                            } icon: {
                                Image(systemName: "\(index + 1).circle.fill").foregroundStyle(Brand.ink)
                            }
                        }
                    }
                }
                if !analysis.safetyNote.isEmpty {
                    Text(analysis.safetyNote).font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
                }
                PainLine()
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                Button(T("result.retake"), action: onRetake).buttonStyle(MainButtonStyle())
                Button(T("common.close"), action: onDone).buttonStyle(SoftButtonStyle())
            }
            .thumbPanel()
        }
    }

    /// Erst der Tipp zum Grund, dann die zwei Grundregeln (seitlich, ganzer Körper), dann Selbstauslöser.
    private func retakeTips(_ reason: String) -> [String] {
        var tips = [localized("notjudge.\(reason).tip")]
        if reason != "wrong_angle" { tips.append(T("notjudge.tip.side")) }
        if reason != "body_cut_off" { tips.append(T("notjudge.tip.whole")) }
        tips.append(T("notjudge.tip.timer"))
        return tips
    }

    // MARK: Unbrauchbares Foto

    private var unusable: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(uiImage: images[0]).resizable().scaledToFill()
                .frame(width: 150, height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            Text(issueTitle).font(Brand.heading(.title2)).multilineTextAlignment(.center)
            Text(analysis.issue == "looks_underage" ? T("issue.underage.d") : T("issue.generic.d"))
                .font(Brand.font(.body)).foregroundStyle(Brand.muted).multilineTextAlignment(.center)
            if !analysis.safetyNote.isEmpty {
                Text(analysis.safetyNote).font(Brand.font(.footnote)).foregroundStyle(Brand.muted).multilineTextAlignment(.center)
            }
            Text(T("result.notCounted")).font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
            Spacer()
            if analysis.issue != "looks_underage" {
                Button(T("result.retake"), action: onRetake).buttonStyle(MainButtonStyle())
            }
            Button(T("common.close"), action: onDone).buttonStyle(SoftButtonStyle())
        }
        .padding(28)
    }

    private var issueTitle: String {
        switch analysis.issue {
        case "no_person": return T("issue.no_person")
        case "several_people": return T("issue.several")
        case "looks_underage": return T("issue.underage")
        case "too_dark": return T("issue.dark")
        case "body_cut_off": return T("issue.cut")
        case "no_exercise": return T("issue.no_exercise")
        default: return T("issue.view")
        }
    }

    // MARK: Ergebnis

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                topBar
                photo
                    .padding(.horizontal, -20)
                if let verdict = AngleVerdict.text(exercise: exercise, results: results) {
                    Text(verdict)
                        .font(Brand.heading(.title2))
                        .foregroundStyle(Brand.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !results.isEmpty {
                    Label(T("angle.origin"), systemImage: "iphone")
                        .font(Brand.font(.caption))
                        .foregroundStyle(Brand.muted)
                }
                if !isDemo, images.count > 1 { extraPhotos }
                if analysis.painFlag {
                    PainCard(text: analysis.safetyNote.isEmpty ? T("pain.result") : analysis.safetyNote)
                }
                hero
                if !analysis.mainCue.isEmpty { cueCard }
                if exercise.rawValue != chosen.rawValue {
                    InfoPill(T("result.otherExercise", exercise.title), systemImage: "arrow.triangle.swap")
                }
                if !results.isEmpty {
                    SectionHeader(T("result.angles"), trailing: hitsText)
                    Card {
                        VStack(alignment: .leading, spacing: 18) {
                            ForEach(results) { AngleSpanScale(result: $0) }
                        }
                    }
                } else if !detecting {
                    // Keine sichere Messung: keine Gradzahlen, nur die Einschätzung in Worten (Bauvorgabe F3).
                    Label(analysis.view == "side" ? T("result.noPose") : T("result.notSide"), systemImage: "angle")
                        .font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
                }
                if !analysis.sortedFaults.isEmpty, !analysis.painFlag {
                    SectionHeader(T("result.faults"), trailing: T("result.faults.kind"))
                    ForEach(Array(analysis.sortedFaults.enumerated()), id: \.offset) { index, fault in
                        FaultCard(fault: fault, index: index + 1)
                    }
                } else if analysis.sortedFaults.isEmpty {
                    Card {
                        Label(T("result.noFaults"), systemImage: "eye")
                            .font(Brand.font(.subheadline))
                            .foregroundStyle(Brand.muted)
                    }
                }
                askCard
                if !analysis.strengths.isEmpty {
                    SectionHeader(T("result.strengths"))
                    FlowLayout(spacing: 8) {
                        ForEach(analysis.strengths, id: \.self) { Chip($0, systemImage: "hand.thumbsup.fill") }
                    }
                }
                if !analysis.changeVsPrevious.isEmpty, previous != nil {
                    Card {
                        Label {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(T("result.change")).font(Brand.font(.caption, weight: .semibold)).foregroundStyle(Brand.ink)
                                Text(analysis.changeVsPrevious).font(Brand.font(.subheadline))
                            }
                        } icon: {
                            Image(systemName: "arrow.left.arrow.right").foregroundStyle(Brand.ink)
                        }
                    }
                }
                if isDemo { DemoPill() }
                Text(T("result.estimate")).font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
                MedicalDisclaimer(text: T("disclaimer"))
                // Bei sehr großer Schrift stehen die Knöpfe am Ende statt fest unten, damit sie nicht ein Drittel verdecken.
                if typeSize.isAccessibilitySize { actions }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            if !typeSize.isAccessibilitySize {
                actions
                    .thumbPanel(hasLine: false)
                    // Der Text läuft weich aus, statt mitten in der Zeile abgeschnitten zu sein.
                    .background(alignment: .top) {
                        LinearGradient(colors: [Brand.page.opacity(0), Brand.page], startPoint: .top, endPoint: .bottom)
                            .frame(height: 40)
                            .offset(y: -40)
                            .allowsHitTesting(false)
                    }
            }
        }
    }

    private var hitsText: String? {
        let hits = TechniqueMath.hits(results)
        return hits.total > 0 ? T("result.hits", hits.inside, hits.total) : nil
    }

    /// Übung links, alles Weitere (Teilen, andere Übung, Erinnerung, Schließen) im Menü rechts.
    private var topBar: some View {
        HStack {
            Label(exercise.title, systemImage: exercise.symbol)
                .font(Brand.font(.headline))
                .foregroundStyle(Brand.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Spacer()
            Menu {
                ShareLink(item: ExportFile.summary(exercise: exercise, analysis: analysis, hits: TechniqueMath.hits(results))) {
                    Label(T("result.share"), systemImage: "square.and.arrow.up")
                }
                if let onOtherExercise {
                    Button(action: onOtherExercise) {
                        Label(T("result.otherExercise.change"), systemImage: "arrow.triangle.swap")
                    }
                }
                if !analysis.painFlag {
                    Button {
                        Task { await scheduleRecheck() }
                    } label: {
                        Label(reminderSet ? T("result.remind.set") : T("result.remind"), systemImage: "bell")
                    }
                    .disabled(reminderSet)
                }
                Button(role: saved ? nil : .destructive, action: onDone) {
                    Label(saved ? T("common.done") : T("result.closeWithoutSave"), systemImage: "xmark")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(Brand.font(.title2))
                    .foregroundStyle(Brand.ink)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("result.more.menu"))
        }
        .padding(.top, 8)
    }

    private var photo: some View {
        ZStack(alignment: .bottom) {
            if let shownImage {
                PhotoBand(image: shownImage) {
                    PoseOverlayImage(image: shownImage, pose: detection?.pose,
                                     results: AngleVerdict.mostImportant(results).map { [$0] } ?? [], showsPhoto: showsPhoto)
                }
            } else {
                Brand.surface2.frame(height: 320)
            }
            if detecting {
                ProgressView().frame(maxHeight: .infinity)
            }
            if shownImage != nil, detection?.pose != nil {
                // Umschalter mit beiden Wörtern: man sieht immer, was gerade gezeigt wird.
                Picker(T("result.view.a11y"), selection: $showsPhoto.animation(.easeInOut(duration: 0.2))) {
                    Text(T("result.withPhoto")).tag(true)
                    Text(T("result.figureOnly")).tag(false)
                }
                .pickerStyle(.segmented)
                .frame(width: 210)
                .padding(4)
                .background(Brand.page, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .padding(12)
            }
        }
    }

    /// Rückfrage zum Ergebnis, z. B. „Warum ist das ein Problem?“. Dieselben Fotos, keine weitere Gratis-Auswertung.
    @ViewBuilder private var askCard: some View {
        if let question, let answer = analysis.answer, !answer.isEmpty {
            Card {
                VStack(alignment: .leading, spacing: 6) {
                    Label(question, systemImage: "questionmark.bubble.fill")
                        .font(Brand.font(.subheadline, weight: .semibold)).foregroundStyle(Brand.ink)
                    Text(answer).font(Brand.font(.subheadline))
                }
            }
        }
        if let onAsk, !isDemo, !analysis.painFlag {
            HStack(spacing: 8) {
                TextField(T("result.ask.placeholder"), text: $draftQuestion)
                    .textFieldStyle(.roundedBorder)
                    .submitLabel(.send)
                    .onSubmit { send(onAsk) }
                Button { send(onAsk) } label: {
                    Image(systemName: "arrow.up.circle.fill").font(Brand.font(.title2)).foregroundStyle(Brand.ink)
                }
                .disabled(draftQuestion.trimmingCharacters(in: .whitespaces).isEmpty)
                .accessibilityLabel(T("result.ask.send"))
            }
        }
    }

    private func send(_ onAsk: (String) -> Void) {
        let text = draftQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        draftQuestion = ""
        onAsk(text)
    }

    /// Startposition und Blick von vorn klein unter dem Hauptfoto (Messlatte V4: Start und tiefster Punkt getrennt).
    private var extraPhotos: some View {
        HStack(spacing: 10) {
            ForEach(Array(images.dropFirst().enumerated()), id: \.offset) { index, image in
                VStack(alignment: .leading, spacing: 4) {
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(width: 96, height: 128)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    Text(index == 0 ? T("scan.extra.start") : T("scan.extra.front"))
                        .font(Brand.font(.caption2, weight: .semibold)).foregroundStyle(Brand.muted)
                }
            }
            Spacer(minLength: 0)
        }
    }

    private var hero: some View {
        Card {
            HStack(alignment: .top, spacing: 16) {
                FaultCountBadge(count: analysis.sortedFaults.count, size: 64)
                VStack(alignment: .leading, spacing: 6) {
                    // Nie ein grünes Gesamturteil aus einem Foto: höchstens „in diesem Moment nichts Auffälliges“.
                    Text(analysis.sortedFaults.isEmpty ? T("result.clean") : T("result.toImprove", analysis.sortedFaults.count))
                        .font(Brand.heading(.title2))
                    if analysis.sortedFaults.isEmpty {
                        Text(T("result.clean.d")).font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
                    }
                    if !analysis.summary.isEmpty {
                        Text(analysis.summary).font(Brand.font(.subheadline)).foregroundStyle(Brand.muted)
                    }
                    FlowLayout(spacing: 6) {
                        InfoPill(T("result.judged", phaseText), systemImage: "camera.metering.spot")
                        InfoPill(confidenceText, systemImage: "scope")
                        if let plan = planStore.plan {
                            // Die Erfahrung aus dem Fragebogen steuert, wie die KI erklärt (Messlatte A18).
                            InfoPill(T("result.forLevel", plan.experienceTitle), systemImage: "person.fill.checkmark")
                        }
                        if let previousFaults {
                            let fewer = previousFaults - analysis.sortedFaults.count
                            if fewer != 0 {
                                InfoPill(fewer > 0 ? T("result.fewer", fewer) : T("result.more", -fewer),
                                         systemImage: fewer > 0 ? "arrow.down.right" : "arrow.up.right",
                                         tint: Brand.ink)
                            }
                        }
                    }
                    if !analysis.painFlag { PainLine() }
                }
            }
        }
    }

    /// Welcher Moment beurteilt wurde (ein Foto zeigt nie die ganze Bewegung).
    private var phaseText: String {
        switch analysis.phase {
        case "start": return T("phase.start")
        case "bottom": return T("phase.bottom")
        case "middle": return T("phase.middle")
        case "top": return T("phase.top")
        case "hold": return T("phase.hold")
        default: return T("phase.unclear")
        }
    }

    /// Zwei klare Stufen: „Sicher gesehen“ oder „Bitte neu prüfen“.
    private var confidenceText: String {
        analysis.confidence == "high" ? T("confidence.high") : T("confidence.check")
    }

    private var cueCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("result.cue")).font(Brand.font(.caption, weight: .bold)).foregroundStyle(Brand.onInk.opacity(0.85))
            HStack(alignment: .top) {
                Text(analysis.mainCue).font(Brand.heading(.title3)).foregroundStyle(Brand.onInk)
                Spacer(minLength: 8)
                Button {
                    CueSpeaker.shared.speak(analysis.mainCue)
                } label: {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(Brand.font(.body, weight: .semibold))
                        .foregroundStyle(Brand.onInk)
                        .frame(width: 36, height: 36)
                        .background(.white.opacity(0.2), in: Circle())
                }
                .accessibilityLabel(T("result.speak"))
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Brand.ink, in: RoundedRectangle(cornerRadius: Brand.corner, style: .continuous))
    }

    /// Zwei Aktionen: Speichern (danach Fertig) und Neues Foto. Alles Weitere steht im Menü oben.
    private var actions: some View {
        VStack(spacing: 8) {
            if saved {
                Button(T("common.done"), action: onDone).buttonStyle(MainButtonStyle())
            } else {
                Button(T("result.save"), action: save).buttonStyle(MainButtonStyle())
            }
            Button(T("result.retake"), action: onRetake).buttonStyle(SoftButtonStyle())
        }

    }

    private func save() {
        guard !saved else { return }
        let thumb = shownImage.flatMap { ImagePrep.resized($0, maxSide: 1200).jpegData(compressionQuality: 0.8) }
        let check = TechniqueCheck(exercise: exercise.rawValue, photo: thumb, analysis: analysis,
                                   pose: detection?.pose, poseAspect: detection?.aspect ?? 0, hits: TechniqueMath.hits(results))
        let isNewBest = previousFaults.map { analysis.sortedFaults.count < $0 } ?? false
        context.insert(check)
        guard context.saveOrRestore() else {
            saveFailed = true
            return
        }
        Achievements.evaluate(context: context, badges: badges)
        saved = true
        Haptics.success()
        if isNewBest {
            core.notePositiveMoment()
            celebrate = true
        }
    }

    /// Erinnerung in einer Woche: dieselbe Übung neu prüfen (Messlatte A14).
    private func scheduleRecheck() async {
        guard await Reminders.requestPermission() else {
            reminderBlocked = true
            return
        }
        await Reminders.scheduleOnce(id: "haltungscheck.recheck.\(exercise.rawValue)", afterDays: 7,
                                     title: AppRecipe.config.displayName, body: T("rem.recheckOne", exercise.title))
        reminderSet = true
        Haptics.success()
    }
}
