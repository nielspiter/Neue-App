import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: Was ist es, was kostet der Profi, kann ich es selbst, was tue ich jetzt.
struct ProblemResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let image: UIImage
    let analysis: RepairAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; mit dem gespeicherten Schaden, wenn einer angelegt wurde.
    let onDone: (RepairCase?) -> Void

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable { content } else { notRecognised }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(nil) }
                }
            }
        }
    }

    private var notRecognised: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: 160, height: 160)
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            Text(T("result.none.title")).font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note)
                .font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("result.none.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.primary)
        }
        .padding(28)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                if !analysis.safety.immediateActions.isEmpty {
                    ImmediateActionsCard(safety: analysis.safety)
                }
                costCard
                if !analysis.assumptions.isEmpty {
                    TitledCard(title: T("result.assumptions"), systemImage: "list.bullet.clipboard") {
                        BulletList(items: analysis.assumptions, symbol: "checkmark", tint: theme.accent)
                        Text(T("result.assumptions.sub")).font(theme.font(.caption)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                decisionCard
                if !analysis.whoPays.isEmpty {
                    TitledCard(title: T("result.whoPays"), systemImage: "person.2.badge.key.fill") {
                        Text(analysis.whoPays).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                        Text(T("result.whoPays.legal")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                }
                if !analysis.ifYouWait.isEmpty {
                    TitledCard(title: T("result.wait"), systemImage: "clock.badge.exclamationmark.fill", tint: analysis.severityLevel.tint) {
                        Text(analysis.ifYouWait).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                    }
                }
                if !analysis.note.isEmpty {
                    Label(analysis.note, systemImage: "info.circle")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                if isDemo { DemoPill() }
                Text(T("result.disclaimer")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { actions }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(uiImage: image)
                .resizable().scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 190)
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                .overlay(alignment: .topLeading) {
                    SeverityPill(severity: analysis.severityLevel).padding(12)
                }
                .accessibilityHidden(true)
            Text(analysis.issue.title)
                .font(theme.heading(.title2))
                .fixedSize(horizontal: false, vertical: true)
            if !analysis.issue.summary.isEmpty {
                Text(analysis.issue.summary).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            FlowLayout(spacing: 6) {
                Chip(analysis.issue.categoryTitle, systemImage: analysis.issue.symbol)
                if !analysis.trade.isEmpty { Chip(analysis.trade, systemImage: "person.crop.circle.badge.checkmark") }
                Chip(T("conf.\(["low", "medium", "high"].contains(analysis.confidence) ? analysis.confidence : "medium")"), systemImage: "scope")
            }
            if !analysis.issue.likelyCause.isEmpty {
                Label(T("result.cause", analysis.issue.likelyCause), systemImage: "magnifyingglass")
                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
        .padding(.top, 4)
    }

    private var costCard: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 16) {
                PriceHero(estimate: analysis.proCost, caption: T("result.proCost"))
                PriceRangeBar(estimate: analysis.proCost)
                if analysis.proHours > 0 {
                    KeyValueRow(T("result.hours"), value: T("time.h", analysis.proHours.oneDecimal), systemImage: "clock.fill")
                }
                if !analysis.costParts.isEmpty {
                    Divider()
                    ForEach(analysis.costParts, id: \.self) { part in
                        KeyValueRow(part.label, value: Euro.range(part.low, part.high, currency: analysis.proCost.currency))
                    }
                }
                Label(PriceBasis.text(), systemImage: "mappin.and.ellipse")
                    .font(theme.font(.caption))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private var decisionCard: some View {
        if analysis.diyAllowed {
            DIYComparison(analysis: analysis)
        } else {
            ProOnlyCard(safety: analysis.safety)
        }
    }

    private var actions: some View {
        VStack(spacing: 8) {
            if analysis.diyAllowed {
                Button { save(.diy) } label: { Label(T("result.cta.diy"), systemImage: "hammer.fill") }
                    .buttonStyle(.primary)
                Button { save(.pro) } label: { Text(T("result.cta.pro")) }
                    .buttonStyle(.secondary)
            } else {
                Button { save(.pro) } label: { Label(T("result.cta.proOnly"), systemImage: "person.crop.circle.badge.checkmark") }
                    .buttonStyle(.primary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }

    /// Speichert den Schaden mit dem gewählten Weg und öffnet seinen Fahrplan.
    private func save(_ path: RepairPath) {
        Haptics.success()
        let item = RepairCase(analysis: analysis, photo: ImagePrep.thumbnailJPEG(image))
        item.path = analysis.diyAllowed ? path : .pro
        context.insert(item)
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<RepairCase>())) ?? []
        Achievements.evaluate(cases: all, badges: badges)
        core.notePositiveMoment()
        onDone(item)
    }
}

/// Für welche Lage und welchen Stand die Preise gelten (aus dem Fragebogen und dem Datum der Einschätzung).
enum PriceBasis {
    static func text(answers: OnboardingAnswers = OnboardingStore.load(), date: Date = .now) -> String {
        let area = ["city", "town", "rural"].contains(answers["area"] ?? "") ? T("q.area.\(answers["area"] ?? "")") : T("basis.area.unknown")
        let region = Locale.current.region.flatMap { Locale.current.localizedString(forRegionCode: $0.identifier) } ?? ""
        let month = date.formatted(.dateTime.month(.wide).year())
        return region.isEmpty ? T("basis.text.noRegion", area, month) : T("basis.text", area, region, month)
    }
}

/// Profi oder selbst: Kosten, Zeit, Schwierigkeit und Ersparnis nebeneinander.
struct DIYComparison: View {
    @Environment(\.theme) private var theme
    let analysis: RepairAnalysis

    private var currency: String { analysis.proCost.currency }

    var body: some View {
        Card(padding: 18) {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("result.compare")).font(theme.heading(.headline))
                HStack(alignment: .top, spacing: 12) {
                    column(
                        title: T("result.compare.pro"), symbol: "person.crop.circle.badge.checkmark",
                        cost: Money.range(analysis.proCost), time: T("result.compare.appointment"), highlight: false
                    )
                    column(
                        title: T("result.compare.diy"), symbol: "hammer.fill",
                        cost: Euro.range(analysis.diy.costLow, analysis.diy.costHigh, currency: currency),
                        time: Euro.duration(minutes: analysis.diy.minutes), highlight: true
                    )
                }
                HStack(spacing: 10) {
                    DifficultyBars(level: analysis.diy.difficulty)
                    Text(T("diy.\(["easy", "moderate", "hard"].contains(analysis.diy.verdict) ? analysis.diy.verdict : "hard")"))
                        .font(theme.font(.subheadline, weight: .semibold))
                    Spacer()
                    if let savings = analysis.savingsRange {
                        Text(T("result.savings", Euro.range(savings.low, savings.high, currency: currency)))
                            .font(theme.font(.subheadline, weight: .bold))
                            .foregroundStyle(theme.accent)
                    }
                }
                if !analysis.diy.stopIf.isEmpty {
                    Divider()
                    Text(T("result.stopIf")).font(theme.font(.caption, weight: .bold)).foregroundStyle(.secondary)
                    BulletList(items: analysis.diy.stopIf, symbol: "hand.raised.fill", tint: .red)
                }
            }
        }
    }

    private func column(title: String, symbol: String, cost: String, time: String, highlight: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: symbol)
                .font(theme.font(.caption, weight: .bold))
                .foregroundStyle(highlight ? theme.accent : .secondary)
            Text(cost)
                .font(theme.font(.title3, weight: .bold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(time).font(theme.font(.caption)).foregroundStyle(.secondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: theme.cornerRadius - 2, style: .continuous)
                .fill(highlight ? theme.accent.opacity(0.1) : Color.secondary.opacity(0.08))
        )
    }
}
