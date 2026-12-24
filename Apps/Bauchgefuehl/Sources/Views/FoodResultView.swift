import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis direkt nach dem Foto: große Ampel, Zutaten mit Entscheidungsfragen, Koffein, speichern.
struct FoodResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Environment(DayClock.self) private var day
    @Query private var caffeine: [CaffeineEntry]

    let images: [UIImage]
    let analysis: FoodCheckAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    let onDone: (_ saved: Bool) -> Void
    /// Dieselben Fotos mit Berichtigungen neu auswerten (kostet keine Gratis-Prüfung); `nil` = nicht mehr möglich.
    var reanalyze: (([String: String]) -> Void)?
    /// Schon berichtigt: Zutaten gelten als bestätigt.
    var corrected = false

    @State private var addCaffeine = true
    @State private var answers: SafetyRules.Answers = [:]
    @State private var confirmed = false
    @State private var showCorrection = false

    /// Beim Foto vom Gericht erst die erkannten Zutaten bestätigen, dann das Urteil (Vorbild PregnancyPlate).
    /// Im Beispiel-Modus für Bildschirmfotos ein echtes, gemeinfreies Foto statt des Platzhalters.
    private var shownPhoto: UIImage? {
        (ScreenshotSupport.isActive && isDemo ? ScreenshotSupport.photo("demo-pasta") : nil) ?? images.first
    }

    private var needsConfirmation: Bool {
        guard analysis.isUsable, analysis.photoKind == "dish", !corrected, !confirmed else { return false }
        return !(ScreenshotSupport.isActive && !UserDefaults.standard.bool(forKey: "shotConfirm"))
    }

    private var caffeineToday: Int { Caffeine.total(caffeine, on: day.now) }
    private var verdict: Verdict { SafetyRules.finalVerdict(analysis, caffeineToday: caffeineToday, answers: answers) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    if isDemo { DemoPill() }
                    Spacer()
                    if analysis.isUsable && !needsConfirmation {
                        ShareLink(item: ShareSummary.text(analysis, verdict: verdict, answers: answers)) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.headline)
                                .frame(width: 44, height: 44)
                                .foregroundStyle(Pass.ink)
                        }
                        .accessibilityLabel(T("share.button"))
                    }
                    Button { onDone(false) } label: {
                        Image(systemName: "xmark")
                            .font(.headline)
                            .frame(width: 44, height: 44)
                            .foregroundStyle(Pass.ink)
                    }
                    .accessibilityLabel(T("common.close"))
                }
                if needsConfirmation {
                    confirmCard
                } else if analysis.isUsable {
                    CheckDetailContent(analysis: analysis, verdict: verdict, photo: shownPhoto, answers: $answers)
                    if analysis.caffeineMg > 0 { caffeineCard }
                    VStack(alignment: .leading, spacing: 0) {
                        Button(T("result.correct"), action: correct).buttonStyle(PassLinkStyle())
                        Button(T("result.another")) { onRetake() }.buttonStyle(PassLinkStyle())
                        if verdict >= .avoid, let support = core.config.legal.support {
                            Link(T("result.report"), destination: support).buttonStyle(PassLinkStyle())
                        }
                    }
                    BauchSourceNote()
                } else {
                    unusable
                }
            }
            .padding(20)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom) { actions }
        .background(Pass.background.ignoresSafeArea())
        .coversStatusBar()
        .sheet(isPresented: $showCorrection) {
            CorrectionSheet(title: T("correct.title"), fields: correctionFields) { changes in
                reanalyze?(changes)
            }
        }
    }

    private var correctionFields: [CorrectionField] {
        var fields = [CorrectionField(label: T("correct.dish"), value: analysis.dishName),
                      CorrectionField(label: T("correct.ingredients"), placeholder: T("correct.ingredients.hint"),
                                      value: analysis.items.map(\.name).joined(separator: ", "))]
        if analysis.photoKind == "label" || analysis.photoKind == "packaged" {
            fields.append(CorrectionField(label: T("correct.label"), value: analysis.labelText))
        }
        return fields
    }

    /// Berichtigen: dasselbe Foto mit den Angaben neu auswerten, sonst neues Foto.
    private func correct() {
        if reanalyze != nil { showCorrection = true } else { onRetake() }
    }

    private var confirmCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let photo = shownPhoto { ResultPhoto(image: photo) }
            VStack(alignment: .leading, spacing: 4) {
                Text(T("confirm.title")).font(Pass.head(30, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
                Text(T("confirm.sub", analysis.dishName)).font(Pass.body(16)).foregroundStyle(Pass.mute)
            }
            PassGroup {
                ForEach(Array(analysis.items.enumerated()), id: \.offset) { index, item in
                    if index > 0 { PassRule() }
                    Text(item.name).font(Pass.body(17)).foregroundStyle(Pass.ink)
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                }
            }
            Text(T("confirm.why")).font(Pass.caption).foregroundStyle(Pass.mute)
        }
    }

    private var caffeineCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("result.caffeine.title")).font(Pass.head(17, relativeTo: .headline)).foregroundStyle(Pass.ink)
            Text(T("result.caffeine.body", analysis.caffeineMg, caffeineToday, Caffeine.dailyLimit))
                .font(Pass.body(16)).foregroundStyle(Pass.mute)
            CaffeineBar(today: caffeineToday, adding: addCaffeine ? analysis.caffeineMg : 0)
            if canSave { Toggle(T("result.caffeine.add"), isOn: $addCaffeine).font(Pass.body(16)).tint(Pass.fill) }
        }
    }

    private var unusable: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("result.unusable.title")).font(Pass.head(30, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
            Text(analysis.note.isEmpty ? T("result.unusable.body") : analysis.note).font(Pass.body(17)).foregroundStyle(Pass.ink)
            Text(T("result.unusable.free")).font(Pass.caption).foregroundStyle(Pass.mute)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 24)
    }

    /// Ein Beispiel ist keine Prüfung: Es kommt nicht in den Verlauf und zählt kein Koffein.
    static func canSave(isDemo: Bool, isScreenshot: Bool = ScreenshotSupport.isActive) -> Bool { !isDemo || isScreenshot }
    private var canSave: Bool { Self.canSave(isDemo: isDemo) }

    private var actions: some View {
        VStack(spacing: 0) {
            if needsConfirmation {
                Button(T("confirm.yes")) { withAnimation { confirmed = true } }.buttonStyle(PassButtonStyle())
                Button(T("confirm.change")) { correct() }.buttonStyle(PassLinkStyle())
            } else if analysis.isUsable {
                Button(canSave ? T("result.save") : T("common.close")) { canSave ? save() : onDone(false) }.buttonStyle(PassButtonStyle())
            } else {
                Button(T("result.retake")) { onRetake() }.buttonStyle(PassButtonStyle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 6)
        .background(Pass.background)
    }

    private func save() {
        guard canSave else { return }
        let week = Pregnancy.currentWeek() ?? 0
        let check = FoodCheck(analysis: analysis, verdict: verdict, week: week,
                              photo: images.first.flatMap { ImagePrep.thumbnailJPEG($0) })
        check.answers = answers
        context.insert(check)
        if analysis.caffeineMg > 0, addCaffeine {
            context.insert(CaffeineEntry(mg: analysis.caffeineMg, kind: "photo"))
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        if verdict == .ok { core.notePositiveMoment() }
        Haptics.success()
        onDone(true)
    }
}

/// Foto des Gerichts, ohne Marke darauf.
struct ResultPhoto: View {
    let image: UIImage

    var body: some View {
        // Das Bild als Überlagerung: So bestimmt es nie die Breite der Seite.
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: 200)
            .overlay { Image(uiImage: image).resizable().scaledToFill() }
            .clipShape(RoundedRectangle(cornerRadius: Pass.corner, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// Inhalt einer Prüfung (auch im Verlauf): worauf es ankommt, die eine Frage, dann Zutaten und Hinweise.
struct CheckDetailContent: View {
    let analysis: FoodCheckAnalysis
    let verdict: Verdict
    let photo: UIImage?
    /// Antworten auf die Entscheidungsfragen; im Verlauf nur lesend (`.constant`).
    @Binding var answers: SafetyRules.Answers
    var editable = true

    /// Reihenfolge einmal ohne Antworten festlegen, damit Zeilen beim Antworten nicht springen.
    private var items: [FoodItem] { SafetyRules.sortedItems(analysis) }
    private var isMenu: Bool { analysis.photoKind == "menu" }
    private var open: FoodQuestion? {
        verdict == .avoid ? nil : SafetyRules.openQuestion(analysis, answers: answers)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            header
            itemList
            if !analysis.labelText.isEmpty { labelText }
            if !analysis.makeItSafe.isEmpty { lines(T("result.safe.title"), analysis.makeItSafe) }
            if !analysis.checkYourself.isEmpty { lines(T("result.check.title"), analysis.checkYourself) }
            if !analysis.goodForYou.isEmpty, verdict != .avoid {
                lines(T("result.good.title"), goodLines)
            }
            Text(estimateNote)
                .font(Pass.caption)
                .foregroundStyle(Pass.mute)
        }
    }

    /// Texte einzeln zusammengesetzt: Verschachtelt in der Ansicht braucht der Übersetzer dafür zu lange.
    private var goodLines: [String] {
        analysis.goodForYou.map { entry -> String in
            let name: String = NutrientStyle.name(entry.nutrient)
            return "\(name): \(entry.note)"
        }
    }

    private var estimateNote: String {
        let confidence: String = T("confidence.\(analysis.shownConfidence)")
        let base: String = "\(T("result.estimate.note")) \(confidence)."
        return analysis.note.isEmpty ? base : "\(base) \(analysis.note)"
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let photo { ResultPhoto(image: photo) }
            VStack(alignment: .leading, spacing: 4) {
                PassCaption(analysis.dishName)
                Text(T(ResultHeadline.key(analysis, verdict: verdict, answers: answers)))
                    .font(Pass.head(30, relativeTo: .largeTitle))
                    .foregroundStyle(Pass.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            if let open {
                symbolLine(.caution, ResultHeadline.line(name: open.item.name, question: open.text))
                if editable { answerButtons(open) }
            } else {
                symbolLine(verdict, reason)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var reason: String {
        if verdict == .ok { return answers.isEmpty ? T("result.ok.sub") : T("result.ok.answered") }
        // Nichts Einzelnes mehr offen, aber die Liste war nicht ganz zu lesen: das sagen, statt den alten Grund zu wiederholen.
        if verdict == .caution, analysis.isListIncomplete, ResultHeadline.yellowItem(analysis, answers: answers) == nil { return T("result.incomplete") }
        let why = SafetyRules.reason(analysis, verdict: verdict, answers: answers)
        return analysis.containsAlcohol ? "\(T("result.alcohol")). \(why)" : why
    }

    private func symbolLine(_ level: Verdict, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VerdictDot(verdict: level, size: 24)
            Text(text).font(Pass.body(17)).foregroundStyle(Pass.ink).fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private func answerButtons(_ question: FoodQuestion) -> some View {
        HStack(spacing: 10) {
            answerButton(T("answer.yes"), selected: answers[question.key] == true) { set(question.key, true) }
            answerButton(T("answer.no"), selected: answers[question.key] == false) { set(question.key, false) }
        }
    }

    private func answerButton(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Pass.body(16, bold: true))
                .foregroundStyle(selected ? Color.white : Pass.stamp)
                .frame(minWidth: 84, minHeight: 44)
                .background(selected ? Pass.fill : Pass.tint, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func set(_ key: String, _ value: Bool) {
        Haptics.tick()
        withAnimation(.snappy) {
            if answers[key] == value { answers[key] = nil } else { answers[key] = value }
        }
    }

    // MARK: Zutaten

    private var itemList: some View {
        VStack(alignment: .leading, spacing: 8) {
            title(T(isMenu ? "result.menu.title" : "result.items.title"))
            PassGroup {
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    if index > 0 { PassRule() }
                    itemRow(item).padding(.vertical, 14)
                }
            }
        }
    }

    private func itemRow(_ item: FoodItem) -> some View {
        let level = SafetyRules.itemVerdict(item, answers: answers)
        // Die oberste offene Frage steht schon im Kopf.
        let questions = SafetyRules.questions(item).filter { $0.key != open?.key }
        let table = SafetyRules.fromTable(item)
        let why = SafetyRules.reason(item, level: level)
        return HStack(alignment: .top, spacing: 12) {
            VerdictDot(verdict: level, size: 18)
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink)
                if level != .ok, let risk = RiskName.text(item.risk) {
                    Text(risk).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(level.color)
                }
                if !why.isEmpty { Text(why).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.ink) }
                if !item.saferOption.isEmpty {
                    Text(isMenu ? T("result.menu.ask", item.saferOption) : item.saferOption)
                        .font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute)
                }
                ForEach(questions, id: \.key) { question in questionRow(question) }
                Text(table.map { T("result.from.table", $0.sourceText) } ?? T("result.from.ai")).font(Pass.caption).foregroundStyle(Pass.mute)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func questionRow(_ question: FoodQuestion) -> some View {
        Text(question.text).font(Pass.body(15, bold: true, relativeTo: .subheadline)).foregroundStyle(Pass.ink).padding(.top, 4)
        if editable {
            answerButtons(question)
        } else if let answer = answers[question.key] {
            Text(answer ? T("answer.was.yes") : T("answer.was.no")).font(Pass.caption).foregroundStyle(Pass.mute)
        }
    }

    // MARK: Weitere Abschnitte

    private func title(_ text: String) -> some View {
        Text(text).font(Pass.head(17, relativeTo: .headline)).foregroundStyle(Pass.ink).accessibilityAddTraits(.isHeader)
    }

    private func lines(_ heading: String, _ lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            title(heading)
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                Text(line).font(Pass.body(16)).foregroundStyle(Pass.ink).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var labelText: some View {
        DisclosureGroup {
            VStack(alignment: .leading, spacing: 6) {
                Text(analysis.labelText).font(Pass.body(15, relativeTo: .subheadline)).textSelection(.enabled)
                Text(T("result.label.hint")).font(Pass.caption).foregroundStyle(Pass.mute)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 8)
        } label: {
            title(T("result.label.title"))
        }
        .tint(Pass.stamp)
    }
}
