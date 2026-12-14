import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis direkt nach dem Foto: große Ampel, Zutaten mit Entscheidungsfragen, Koffein, speichern.
struct FoodResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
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

    private var caffeineToday: Int { Caffeine.total(caffeine) }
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
                                .frame(width: 36, height: 36)
                                .background(.thinMaterial, in: Circle())
                        }
                        .accessibilityLabel(T("share.button"))
                    }
                    Button { onDone(false) } label: {
                        Image(systemName: "xmark")
                            .font(.headline)
                            .frame(width: 36, height: 36)
                            .background(.thinMaterial, in: Circle())
                    }
                    .accessibilityLabel(T("common.close"))
                }
                if needsConfirmation {
                    confirmCard
                } else if analysis.isUsable {
                    CheckDetailContent(analysis: analysis, verdict: verdict, photo: shownPhoto, answers: $answers)
                    if analysis.caffeineMg > 0 { caffeineCard }
                    Button(action: correct) {
                        Label(T("result.correct"), systemImage: "square.and.pencil")
                            .font(theme.font(.subheadline, weight: .semibold))
                    }
                    if verdict >= .avoid, let support = core.config.legal.support {
                        Link(destination: support) {
                            Label(T("result.report"), systemImage: "exclamationmark.bubble")
                                .font(theme.font(.subheadline, weight: .semibold))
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
        .screenBackground()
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
        VStack(alignment: .leading, spacing: 14) {
            if let photo = shownPhoto {
                Image(uiImage: photo).resizable().scaledToFill()
                    .frame(maxWidth: .infinity).frame(height: 170)
                    .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            }
            Text(T("confirm.title")).font(theme.font(.title2, weight: .bold))
            Text(T("confirm.sub", analysis.dishName)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 8) {
                ForEach(analysis.items) { item in
                    Label(item.name, systemImage: "checkmark.circle")
                        .font(theme.font(.body))
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardSurface()
            Label(T("confirm.why"), systemImage: "info.circle")
                .font(theme.font(.footnote))
                .foregroundStyle(.secondary)
        }
    }

    private var caffeineCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("result.caffeine.title"), systemImage: "cup.and.saucer.fill")
                    .font(theme.heading(.headline))
                Text(T("result.caffeine.body", analysis.caffeineMg, caffeineToday, Caffeine.dailyLimit))
                    .font(theme.font(.subheadline))
                    .foregroundStyle(.secondary)
                CaffeineBar(today: caffeineToday, adding: addCaffeine ? analysis.caffeineMg : 0)
                Toggle(T("result.caffeine.add"), isOn: $addCaffeine)
                    .font(theme.font(.subheadline))
            }
        }
    }

    private var unusable: some View {
        VStack(spacing: 14) {
            Image(systemName: "camera.metering.unknown")
                .font(.system(size: 52))
                .foregroundStyle(theme.accent)
            Text(T("result.unusable.title"))
                .font(theme.heading(.title2))
                .multilineTextAlignment(.center)
            Text(analysis.note.isEmpty ? T("result.unusable.body") : analysis.note)
                .font(theme.font(.body))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Text(T("result.unusable.free"))
                .font(theme.font(.footnote))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
    }

    private var actions: some View {
        VStack(spacing: 10) {
            if needsConfirmation {
                Button(T("confirm.yes")) { withAnimation { confirmed = true } }
                    .buttonStyle(.primary)
                Button(T("confirm.change")) { correct() }
                    .buttonStyle(.secondary)
            } else if analysis.isUsable {
                Button(T("result.save")) { save() }
                    .buttonStyle(.primary)
                Button(T("result.another")) { onRetake() }
                    .buttonStyle(.secondary)
            } else {
                Button(T("result.retake")) { onRetake() }
                    .buttonStyle(.primary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 6)
        .background(.bar)
    }

    private func save() {
        let week = Pregnancy.currentWeek ?? 0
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

/// Inhalt einer Prüfung (auch im Verlauf): Ampel-Kopf, Zutaten, sicher genießen, selbst prüfen, gut für dich.
struct CheckDetailContent: View {
    @Environment(\.theme) private var theme
    let analysis: FoodCheckAnalysis
    let verdict: Verdict
    let photo: UIImage?
    /// Antworten auf die Entscheidungsfragen; im Verlauf nur lesend (`.constant`).
    @Binding var answers: SafetyRules.Answers
    var editable = true

    /// Reihenfolge einmal ohne Antworten festlegen, damit Zeilen beim Antworten nicht springen.
    private var items: [FoodItem] { SafetyRules.sortedItems(analysis) }
    private var isMenu: Bool { analysis.photoKind == "menu" }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            header
            itemsCard
            if !analysis.labelText.isEmpty { labelCard }
            if !analysis.makeItSafe.isEmpty {
                listCard(title: T("result.safe.title"), symbol: "flame.fill", lines: analysis.makeItSafe)
            }
            if !analysis.checkYourself.isEmpty {
                listCard(title: T("result.check.title"), symbol: "text.magnifyingglass", lines: analysis.checkYourself)
            }
            if !analysis.goodForYou.isEmpty, verdict != .avoid { goodCard }
            if !analysis.note.isEmpty {
                Label(analysis.note, systemImage: "info.circle")
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
            }
        }
    }

    /// Grundstil „Mutterpass“: Foto randlos mit Urteil als Stempel, darunter Gericht als Feldname und Urteil als Schlagzeile (linksbündig).
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .bottomTrailing) {
                Group {
                    if let photo {
                        Image(uiImage: photo).resizable().scaledToFill()
                    } else {
                        Pass.ink.overlay(Image(systemName: "fork.knife").font(.system(size: 44)).foregroundStyle(Color.white.opacity(0.7)))
                    }
                }
                .frame(height: 200)
                .frame(maxWidth: .infinity)
                .clipped()
                VerdictStamp(verdict: verdict)
                    .padding(14)
            }
            .clipShape(RoundedRectangle(cornerRadius: Pass.corner))
            .accessibilityHidden(true)
            PassCaption(analysis.dishName + " · " + T("result.estimate")).padding(.top, 6)
            Text(verdict.title)
                .font(Pass.head(28, relativeTo: .largeTitle))
                .foregroundStyle(Pass.ink)
            // Astra Runde 1 (hoch): Unsicherheit direkt beim Urteil zeigen.
            Text(T("result.estimate.note"))
                .font(Pass.body(13, relativeTo: .footnote))
                .foregroundStyle(Pass.ink)
                .padding(.horizontal, 10).padding(.vertical, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Pass.paper)
                .overlay(alignment: .leading) { Rectangle().fill(Pass.blue).frame(width: 4) }
            Text(verdict == .ok && answers.isEmpty ? T("result.ok.sub") : analysis.verdictReason)
                .font(Pass.body(16))
                .foregroundStyle(Pass.ink)
            HStack(spacing: 8) {
                InfoPill(T("confidence.\(analysis.shownConfidence)"), systemImage: "gauge.with.dots.needle.33percent", tint: Pass.mute)
                if analysis.containsAlcohol {
                    InfoPill(T("result.alcohol"), systemImage: "wineglass", tint: Verdict.avoid.color)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var itemsCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                Text(T(isMenu ? "result.menu.title" : "result.items.title")).font(theme.heading(.headline))
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    itemRow(item)
                    if index < items.count - 1 { Divider() }
                }
            }
        }
    }

    private func itemRow(_ item: FoodItem) -> some View {
        let answer = answers[item.name]
        let level = SafetyRules.itemVerdict(item, answer: answer)
        let question = SafetyRules.decidingQuestion(item)
        let table = SafetyRules.fromTable(item)
        return HStack(alignment: .top, spacing: 12) {
            VerdictDot(verdict: level, size: 26)
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline) {
                    Text(item.name).font(theme.font(.body, weight: .semibold))
                    Spacer(minLength: 6)
                    VerdictTag(verdict: level, text: SafetyRules.isModerate(item, level: level) ? T("verdict.moderate") : nil)
                }
                if level != .ok, let risk = RiskName.text(item.risk) {
                    Label(risk, systemImage: "exclamationmark.shield")
                        .font(theme.font(.caption, weight: .semibold))
                        .foregroundStyle(level.color)
                }
                if !item.reason.isEmpty {
                    Text(item.reason).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                if !item.saferOption.isEmpty {
                    Label(isMenu ? T("result.menu.ask", item.saferOption) : item.saferOption, systemImage: "arrow.turn.down.right")
                        .font(theme.font(.subheadline))
                        .foregroundStyle(theme.accent)
                }
                if let question { questionBox(item: item, question: question.text, answer: answer) }
                Text(table.map { T("result.from.table", $0.sourceText) } ?? T("result.from.ai"))
                    .font(theme.font(.caption2))
                    .foregroundStyle(.secondary)
            }
        }
    }

    /// Gelb heißt „kommt darauf an“: die eine Frage, die Antwort entscheidet die Stufe auf dem Gerät.
    private func questionBox(item: FoodItem, question: String, answer: Bool?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(question, systemImage: "questionmark.bubble.fill")
                .font(theme.font(.subheadline, weight: .semibold))
            if editable {
                HStack(spacing: 8) {
                    answerButton(T("answer.yes"), selected: answer == true) { set(item, true) }
                    answerButton(T("answer.no"), selected: answer == false) { set(item, false) }
                    if answer == nil {
                        Text(T("answer.unknown")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                }
            } else if let answer {
                Text(answer ? T("answer.was.yes") : T("answer.was.no"))
                    .font(theme.font(.caption))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Verdict.caution.color.opacity(0.10), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func answerButton(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(theme.font(.subheadline, weight: .semibold))
                .padding(.horizontal, 16)
                .padding(.vertical, 7)
                .foregroundStyle(selected ? theme.onAccent : theme.accent)
                .background(selected ? AnyShapeStyle(theme.accent) : AnyShapeStyle(theme.accent.opacity(0.12)), in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func set(_ item: FoodItem, _ value: Bool) {
        Haptics.tick()
        withAnimation(.snappy) {
            if answers[item.name] == value { answers[item.name] = nil } else { answers[item.name] = value }
        }
    }

    private var labelCard: some View {
        Card {
            DisclosureGroup {
                Text(analysis.labelText)
                    .font(.system(.footnote, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 8)
                Text(T("result.label.hint"))
                    .font(theme.font(.caption))
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            } label: {
                Label(T("result.label.title"), systemImage: "text.viewfinder").font(theme.heading(.headline))
            }
            .tint(.primary)
        }
    }

    private func listCard(title: String, symbol: String, lines: [String]) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(title, systemImage: symbol).font(theme.heading(.headline))
                ForEach(lines, id: \.self) { line in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Circle().fill(theme.accent).frame(width: 6, height: 6)
                        Text(line).font(theme.font(.subheadline))
                    }
                }
            }
        }
    }

    private var goodCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("result.good.title"), systemImage: "heart.fill").font(theme.heading(.headline))
                ForEach(analysis.goodForYou) { note in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: NutrientStyle.symbol(note.nutrient))
                            .foregroundStyle(Verdict.ok.color)
                            .frame(width: 24)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(NutrientStyle.name(note.nutrient)).font(theme.font(.subheadline, weight: .semibold))
                            Text(note.note).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }
}
