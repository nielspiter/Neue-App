import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis direkt nach dem Foto: große Ampel, Zutaten, Koffein, sichere Zubereitung, speichern.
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

    @State private var addCaffeine = true

    private var caffeineToday: Int { Caffeine.total(caffeine) }
    private var verdict: Verdict { SafetyRules.finalVerdict(analysis, caffeineToday: caffeineToday) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    if isDemo { DemoPill() }
                    Spacer()
                    Button { onDone(false) } label: {
                        Image(systemName: "xmark")
                            .font(.headline)
                            .frame(width: 36, height: 36)
                            .background(.thinMaterial, in: Circle())
                    }
                    .accessibilityLabel(T("common.close"))
                }
                if analysis.isUsable {
                    CheckDetailContent(analysis: analysis, verdict: verdict, photo: images.first, caffeineToday: caffeineToday)
                    if analysis.caffeineMg > 0 { caffeineCard }
                    Button(action: onRetake) {
                        Label(T("result.correct"), systemImage: "square.and.pencil")
                            .font(theme.font(.subheadline, weight: .semibold))
                    }
                    SourceNote()
                } else {
                    unusable
                }
            }
            .padding(20)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom) { actions }
        .screenBackground()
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
            if analysis.isUsable {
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
    var caffeineToday: Int = 0

    private var items: [FoodItem] { SafetyRules.sortedItems(analysis) }
    private var aiVerdict: Verdict { Verdict(raw: analysis.verdict) }
    private var confidenceKey: String { ["high", "medium", "low"].contains(analysis.confidence) ? analysis.confidence : "low" }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            header
            if verdict > aiVerdict, verdict != .unclear {
                Label(T("result.stricter"), systemImage: "shield.lefthalf.filled")
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
            }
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

    private var header: some View {
        VStack(spacing: 14) {
            ZStack(alignment: .bottom) {
                Group {
                    if let photo {
                        Image(uiImage: photo).resizable().scaledToFill()
                    } else {
                        LinearGradient(colors: [verdict.color.opacity(0.5), verdict.color.opacity(0.15)], startPoint: .top, endPoint: .bottom)
                            .overlay(Image(systemName: "fork.knife").font(.system(size: 44)).foregroundStyle(.white.opacity(0.8)))
                    }
                }
                .frame(height: 190)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                TrafficLight(verdict: verdict, size: 24)
                    .offset(y: 22)
            }
            .padding(.bottom, 18)
            .accessibilityHidden(true)
            Text(verdict.title)
                .font(.system(.largeTitle, design: theme.fontDesign, weight: .bold))
                .foregroundStyle(verdict.color)
                .multilineTextAlignment(.center)
            Text(analysis.dishName)
                .font(theme.heading(.title3))
                .multilineTextAlignment(.center)
            Text(analysis.verdictReason)
                .font(theme.font(.body))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            HStack(spacing: 8) {
                InfoPill(T("confidence.\(confidenceKey)"), systemImage: "gauge.with.dots.needle.33percent", tint: .secondary)
                if analysis.containsAlcohol {
                    InfoPill(T("result.alcohol"), systemImage: "wineglass", tint: Verdict.avoid.color)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private var itemsCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("result.items.title")).font(theme.heading(.headline))
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    let level = SafetyRules.itemVerdict(item)
                    HStack(alignment: .top, spacing: 12) {
                        VerdictDot(verdict: level, size: 26)
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(item.name).font(theme.font(.body, weight: .semibold))
                                Spacer(minLength: 6)
                                VerdictTag(verdict: level)
                            }
                            if !item.reason.isEmpty {
                                Text(item.reason).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            }
                            if !item.saferOption.isEmpty {
                                Label(item.saferOption, systemImage: "arrow.turn.down.right")
                                    .font(theme.font(.subheadline))
                                    .foregroundStyle(theme.accent)
                            }
                        }
                    }
                    if index < items.count - 1 { Divider() }
                }
            }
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
