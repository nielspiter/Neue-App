import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: Farbstufe groß, Spanne auf der Leiste, wie vergleichbar das Foto ist,
/// Veränderung zum letzten Mal, Pflegetipps, ggf. Hinweis auf Zahnarzt, dann genau ein nächster Schritt.
struct ShadeResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \StainEntry.date, order: .reverse) private var diary: [StainEntry]
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]

    let scan: ScanResult<SmileAnalysis>
    let onDone: () -> Void

    @State private var saved = false
    @State private var showCorrection = false
    @State private var light: LightCheck.Result?

    private var analysis: SmileAnalysis { scan.output }
    private var conditions: PhotoConditions { analysis.conditions }
    private var comparability: Comparability { conditions.adjustedComparability(light: light) }
    private var previous: SmileCheck? { TrendSet.comparable(checks).first }
    private var trend: ShadeTrend? {
        guard let previous, !saved else { return nil }
        return ShadeTrend.between(previous: previous.stage, previousQuality: previous.comparability,
                                  current: analysis.stage, currentQuality: comparability)
    }
    private var tips: [String] {
        CareTips.merged(diary: StainLoad.topKinds(diary), habits: AppRecipe.habits, ai: analysis.careTips)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    hero
                    conditionsCard
                    if let trend { trendCard(trend) }
                    if analysis.checkWithDentist.suggested { dentistCard }
                    if !analysis.visibleStains.isEmpty || !analysis.shade.even { observationsCard }
                    if !tips.isEmpty { tipsCard }
                    if WhiteningPlan.method != .none { whiteningCard }
                    nextStep
                    if scan.canReanalyze {
                        Button { showCorrection = true } label: {
                            Label(T("result.correct"), systemImage: "pencil.line")
                        }
                        .buttonStyle(.secondary)
                    }
                    if isDemoVisible { DemoPill() }
                    MedicalDisclaimer(text: T("result.disclaimer"))
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 28)
            }
            .screenBackground()
            .task { light = scan.isDemo ? nil : LightCheck.measure(scan.image) }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close"), action: onDone)
                }
            }
            .sheet(isPresented: $showCorrection) {
                CorrectionSheet(
                    title: T("correct.title"),
                    fields: [
                        CorrectionField(label: T("correct.light"), placeholder: T("correct.light.ph")),
                        CorrectionField(label: T("correct.paper"), placeholder: T("correct.paper.ph")),
                        CorrectionField(label: T("correct.restorations"), placeholder: T("correct.restorations.ph"))
                    ]
                ) { changes in
                    showCorrection = false
                    scan.reanalyze(changes)
                }
            }
        }
    }

    private var isDemoVisible: Bool { scan.isDemo }

    // MARK: Teile

    private var hero: some View {
        Card {
            VStack(spacing: 14) {
                Image(uiImage: scan.image)
                    .resizable().scaledToFill()
                    .frame(width: 132, height: 132)
                    .clipShape(Circle())
                    .overlay(Circle().strokeBorder(Color.shade(analysis.stage), lineWidth: 6))
                    .accessibilityHidden(true)
                VStack(spacing: 2) {
                    Text(T("result.stage.caption")).font(theme.font(.footnote, weight: .semibold)).foregroundStyle(.secondary)
                    Text(T("group.\(ShadeScale.group(of: analysis.stage))"))
                        .font(theme.heading(.largeTitle)).multilineTextAlignment(.center)
                    Text(T("result.range", analysis.stageRange.lowerBound, analysis.stageRange.upperBound))
                        .font(theme.font(.subheadline)).foregroundStyle(.secondary).multilineTextAlignment(.center)
                }
                ShadeLadder(stage: analysis.stage, range: analysis.stageRange)
                HStack {
                    ComparabilityMeter(value: comparability)
                    Spacer()
                    ConfidenceBadge(analysis.trustLevel, style: .dots)
                }
                SourceNote(.estimated, source: T("source.scale"))
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.top, 8)
    }

    private var conditionsCard: some View {
        SmileCard(title: T("result.conditions"), systemImage: "camera.metering.center.weighted") {
            ConditionRow(ok: conditions.daylight, title: T("cond.light.\(conditions.daylight ? "ok" : "no")"),
                         detail: T("cond.lighting.\(conditions.lighting)"))
            ConditionRow(ok: conditions.paper, title: T("cond.paper.\(conditions.paper ? "ok" : "no")"),
                         detail: T("cond.paper.\(conditions.paper ? "ok" : "no").d"))
            ConditionRow(ok: conditions.straight && conditions.fullView, title: T("cond.view.\(conditions.straight && conditions.fullView ? "ok" : "no")"),
                         detail: T("cond.view.d"))
            if conditions.paper, let light {
                ConditionRow(ok: light.cast == .neutral, title: T("cond.cast.\(light.cast.rawValue)"),
                             detail: T("cond.cast.d"))
                SourceNote(.calculated, source: T("source.light"))
            }
            if !analysis.photo.tip.isEmpty {
                Label(analysis.photo.tip, systemImage: "lightbulb.fill")
                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func trendCard(_ trend: ShadeTrend) -> some View {
        SmileCard(title: T("result.trend"), systemImage: "arrow.left.arrow.right") {
            HStack(spacing: 12) {
                if let previous { CheckPhoto(data: previous.photo, height: 72).frame(width: 72) }
                Image(systemName: trend.symbol).font(.title2).foregroundStyle(theme.accent).accessibilityHidden(true)
                Image(uiImage: scan.image).resizable().scaledToFill().frame(width: 72, height: 72)
                    .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                    .accessibilityHidden(true)
            }
            if let previous {
                Text(T("result.trend.values", previous.stage, analysis.stage))
                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            ReasonRow(trend.title, because: trend.detail, systemImage: trend.symbol)
            SourceNote(.calculated, source: T("source.trend"))
        }
    }

    private var dentistCard: some View {
        SmileCard(title: T("result.dentist"), systemImage: "cross.case.fill") {
            Text(analysis.checkWithDentist.reason).font(theme.font(.subheadline))
                .fixedSize(horizontal: false, vertical: true)
            Text(T("result.dentist.body")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var observationsCard: some View {
        SmileCard(title: T("result.seen"), systemImage: "eye.fill") {
            ForEach(analysis.visibleStains, id: \.self) { stain in
                InfoRow(title: T("seen.\(stain.kind)"), detail: stain.location.isEmpty ? T("seen.surface") : stain.location,
                        systemImage: "drop.fill")
            }
            if !analysis.shade.even && !analysis.shade.evenNote.isEmpty {
                InfoRow(title: T("seen.uneven"), detail: analysis.shade.evenNote, systemImage: "circle.lefthalf.filled")
            }
            Text(T("seen.footer")).font(theme.font(.caption)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var tipsCard: some View {
        SmileCard(title: T("result.tips"), systemImage: "sparkles") {
            ForEach(Array(tips.enumerated()), id: \.offset) { index, tip in
                HStack(alignment: .top, spacing: 10) {
                    Text("\(index + 1)")
                        .font(theme.font(.caption, weight: .heavy))
                        .foregroundStyle(theme.onAccent)
                        .frame(width: 22, height: 22)
                        .background(Circle().fill(theme.accent))
                        .accessibilityHidden(true)
                    Text(tip).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var whiteningCard: some View {
        SmileCard(title: T("result.whitening"), systemImage: WhiteningPlan.method.symbol) {
            Text(WhiteningPlan.method.title).font(theme.font(.subheadline, weight: .semibold))
            Text(WhiteningPlan.method.expectation).font(theme.font(.footnote)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("whitening.restorations")).font(theme.font(.caption)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var nextStep: some View {
        let next = PhotoRhythm.nextPhoto(after: .now) ?? .now
        return Group {
            if saved {
                NextStepCard(title: T("next.saved.title"),
                             detail: T("next.saved.detail", next.formatted(.dateTime.weekday(.wide).day().month(.wide))),
                             systemImage: "checkmark.circle.fill",
                             actionTitle: T("common.done"), action: onDone)
            } else {
                NextStepCard(title: T("next.save.title"),
                             detail: T("next.save.detail", PhotoRhythm.intervalDays, next.formatted(.dateTime.day().month(.wide))),
                             systemImage: "calendar.badge.plus",
                             actionTitle: T("next.save.action"), action: save)
            }
        }
    }

    private func save() {
        let photo = scan.image.jpegData(compressionQuality: 0.7)
        let check = SmileCheck(analysis: analysis, photo: photo, whitening: WhiteningPlan.method, comparability: comparability)
        context.insert(check)
        try? context.save()
        withAnimation { saved = true }
        let all = (try? context.fetch(FetchDescriptor<SmileCheck>())) ?? []
        Achievements.evaluate(checks: all, diary: diary, badges: badges)
        core.notePositiveMoment()
        Task {
            if await Reminders.requestPermission() { await PhotoRhythm.schedule(after: .now) }
        }
    }
}
