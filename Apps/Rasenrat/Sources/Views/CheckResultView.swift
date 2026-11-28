import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis direkt nach dem Foto. Speichert die Prüfung und zeigt den Bericht.
struct CheckResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let image: UIImage
    let analysis: LawnAnalysis
    let mode: CheckMode
    let previous: LawnCheck?
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; optional danach einen Bereich zeigen ("calendar", "weeds").
    let onDone: (String?) -> Void

    @State private var saved = false

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            if isDemo { DemoPill() }
                            LawnReport(analysis: analysis, mode: mode, photo: image,
                                       previousScore: mode == .lawn && !analysis.isWeedPhoto ? previous?.score : nil)
                            nextButtons
                        }
                        .padding(.horizontal, 18)
                        .padding(.bottom, 30)
                    }
                } else {
                    EmptyStateView(systemImage: "leaf", title: T("result.none.title"),
                                   message: analysis.note.isEmpty ? T("result.none.body") : analysis.note,
                                   actionTitle: T("result.retake"), action: onRetake)
                }
            }
            .screenBackground()
            .navigationTitle(mode == .weed ? T("result.title.weed") : T("result.title.lawn"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(nil) }
                }
            }
        }
        .onAppear(perform: save)
    }

    private var nextButtons: some View {
        VStack(spacing: 10) {
            Button { onDone("calendar") } label: {
                Label(T("result.toCalendar"), systemImage: "calendar").frame(maxWidth: .infinity)
            }
            .buttonStyle(.primary)
            if !analysis.weeds.isEmpty {
                Button { onDone("weeds") } label: {
                    Label(T("result.toWeeds"), systemImage: "leaf").frame(maxWidth: .infinity)
                }
                .buttonStyle(.secondary)
            }
            Button(T("result.again"), action: onRetake)
                .font(theme.font(.subheadline, weight: .semibold))
                .padding(.top, 4)
        }
    }

    private func save() {
        guard !saved, analysis.isUsable else { return }
        saved = true
        let photo = ImagePrep.thumbnailJPEG(image)
        let check = LawnCheck(analysis: analysis, mode: mode, photo: photo)
        context.insert(check)
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        if check.countsForGrade && check.score >= 70 { core.notePositiveMoment() }
        Haptics.success()
    }
}

/// Der Bericht zu einer Prüfung: Note, Probleme, Unkräuter, nächste Schritte.
struct LawnReport: View {
    @Environment(\.theme) private var theme
    let analysis: LawnAnalysis
    let mode: CheckMode
    let photo: UIImage?
    let previousScore: Int?

    @State private var appeared = false

    private var score: Int { LawnGrade.score(analysis.scores) }
    private var showsGrade: Bool { mode == .lawn && !analysis.isWeedPhoto }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            header.rise(appeared)
            if showsGrade {
                Card { GradePlaque(score: score, scores: analysis.scores, trend: previousScore.map { score - $0 }) }
                    .rise(appeared, delay: 0.1)
                weakest.rise(appeared, delay: 0.15)
            }
            if !analysis.weeds.isEmpty {
                SectionHeader(T("result.weeds"), trailing: "\(analysis.weeds.count)")
                ForEach(analysis.weeds) { weed in WeedCard(weed: weed) }
            }
            if !analysis.problems.isEmpty {
                SectionHeader(T("result.problems"))
                ForEach(analysis.problems) { problem in problemCard(problem) }
            }
            if !analysis.nextSteps.isEmpty {
                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(T("result.next")).font(theme.heading(.headline))
                        ForEach(Array(analysis.nextSteps.enumerated()), id: \.offset) { index, step in
                            BulletRow(text: step, symbol: "\(index + 1).square.fill")
                        }
                    }
                }
            }
            if !analysis.seasonTip.isEmpty {
                Label(analysis.seasonTip, systemImage: "calendar.badge.clock")
                    .font(theme.font(.subheadline))
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(theme.accentSecondary.opacity(0.16), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            }
            if !analysis.note.isEmpty {
                Label(analysis.note, systemImage: "info.circle").font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            Text(T("result.estimate")).font(theme.font(.caption)).foregroundStyle(.secondary)
        }
        .onAppear { appeared = true }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            if let photo {
                Image(uiImage: photo).resizable().scaledToFill()
                    .frame(width: 96, height: 128)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            VStack(alignment: .leading, spacing: 8) {
                Text(analysis.headline).font(theme.heading(.title3)).fixedSize(horizontal: false, vertical: true)
                if analysis.grassHeight != "unknown" {
                    InfoPill(T("height.\(analysis.grassHeight)"), systemImage: "ruler",
                             tint: analysis.grassHeight == "good" ? Color(hex: 0x2F7D1E) : Color(hex: 0xC99A1A))
                }
                InfoPill(T("certainty.\(analysis.confidence)"), systemImage: "scope",
                         tint: analysis.confidence == "sure" ? Color(hex: 0x2F7D1E) : Color(hex: 0xC99A1A))
                if analysis.photoQuality == "poor" {
                    InfoPill(T("result.poorPhoto"), systemImage: "camera.metering.unknown", tint: .orange)
                }
            }
        }
    }

    private var weakest: some View {
        let key = LawnGrade.weakest(analysis.scores)
        return HStack(alignment: .top, spacing: 12) {
            Image(systemName: "target").font(.title3).foregroundStyle(theme.accentSecondary)
            VStack(alignment: .leading, spacing: 3) {
                Text(T("result.lever")).font(theme.font(.caption, weight: .bold)).foregroundStyle(.secondary).textCase(.uppercase)
                Text(T("lever.\(key)")).font(theme.font(.subheadline))
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }

    private func problemCard(_ problem: LawnProblem) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    Image(systemName: problem.problemKind.symbol).foregroundStyle(theme.accent).frame(width: 26)
                    Text(problem.title).font(theme.heading(.headline))
                    Spacer()
                    Text(T("severity.\(problem.level.rawValue)"))
                        .font(theme.font(.caption2, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 7).padding(.vertical, 3)
                        .background(severityColor(problem.level), in: RoundedRectangle(cornerRadius: 4))
                }
                Text(problem.cause).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                if !problem.otherCauses.isEmpty {
                    Text(T("result.otherCauses", problem.otherCauses.joined(separator: ", ")))
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                ForEach(Array(problem.fix.enumerated()), id: \.offset) { _, step in
                    BulletRow(text: step, symbol: "checkmark")
                }
            }
        }
    }

    private func severityColor(_ level: Severity) -> Color {
        switch level {
        case .high: return Color(hex: 0xB5562A)
        case .medium: return Color(hex: 0xC99A1A)
        case .low: return Color(hex: 0x6E9F1F)
        }
    }
}

/// Ein bestimmtes Unkraut mit Zeigerwert und Lösungsweg.
struct WeedCard: View {
    @Environment(\.theme) private var theme
    let weed: Weed

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(weed.name).font(theme.heading(.title3))
                        if !weed.botanical.isEmpty {
                            Text(weed.botanical).font(theme.font(.footnote)).italic().foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(T("confidence.\(weed.confidence)")).font(theme.font(.caption, weight: .semibold))
                            .foregroundStyle(weed.confidence == "unsure" ? Color.orange : theme.accent)
                        Text(T("spread.\(weed.spread)")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                }
                if !weed.indicator.isEmpty {
                    Label(weed.indicator, systemImage: "lightbulb.fill")
                        .font(theme.font(.subheadline))
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(theme.accentSecondary.opacity(0.14), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                SolutionLadder(solutions: weed.solutions)
            }
        }
    }
}
