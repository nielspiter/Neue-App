import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis eines Checks: zuerst groß, wie dringend es ist, dann was zu sehen ist, worauf man achtet,
/// was man der Praxis sagt und wie es weitergeht.
struct CheckResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let images: [UIImage]
    let analysis: PetCheckAnalysis
    let session: CheckSession
    let pet: Pet?
    let previous: HealthCheck?
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; `true` = danach den Verlauf zeigen.
    let onDone: (Bool) -> Void

    @State private var saved: HealthCheck?
    @State private var appeared = false

    private var floor: Urgency {
        Triage.floor(session: session, species: pet?.species ?? Species(raw: analysis.speciesSeen), ageGroup: pet?.ageGroup ?? .adult)
    }
    private var level: Urgency { Triage.finalUrgency(analysis: analysis, floor: floor) }
    private var raisedByAnswers: Bool { level > Urgency(raw: analysis.urgency) }
    private var area: BodyArea { session.area == .other ? BodyArea(raw: analysis.areaSeen) : session.area }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable {
                    content
                } else {
                    EmptyStateView(systemImage: "pawprint", title: T("result.none.title"),
                                   message: analysis.note.isEmpty ? T("result.none.body") : analysis.note,
                                   actionTitle: T("result.retake"), action: onRetake)
                }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(false) }
                }
            }
        }
        .onAppear(perform: save)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if analysis.photoQuality == "poor" { poorPhotoBanner }
                hero
                if level == .emergency { EmergencyActions() }

                VStack(alignment: .leading, spacing: 8) {
                    Text(analysis.headline).font(theme.heading(.title3))
                    ForEach(analysis.observations, id: \.self) { line in
                        Label(line, systemImage: "eye")
                            .font(theme.font(.subheadline))
                            .labelStyle(BulletLabelStyle(color: theme.accent))
                    }
                }
                .reveal(appeared, delay: 0.3)

                if let previous { comparison(previous) }

                if analysis.bodyCondition.score > 0 { bodyCondition }

                if !analysis.possibleCauses.isEmpty {
                    SectionHeader(T("result.causes"))
                    Card(padding: 6) {
                        VStack(spacing: 0) {
                            ForEach(analysis.possibleCauses) { cause in causeRow(cause) }
                        }
                    }
                    Text(T("result.causes.note")).font(.caption).foregroundStyle(.secondary)
                }

                if !analysis.warningSigns.isEmpty {
                    listCard(T("result.warning"), items: analysis.warningSigns, symbol: "exclamationmark.triangle.fill", tint: Urgency.emergency.color)
                }
                if !analysis.untilVet.isEmpty {
                    listCard(level == .watch ? T("result.care") : T("result.untilVet"), items: analysis.untilVet, symbol: "hand.raised.fill", tint: theme.accent)
                }
                if !analysis.vetQuestions.isEmpty {
                    listCard(T("result.vet"), items: analysis.vetQuestions, symbol: "bubble.left.and.text.bubble.right.fill", tint: theme.accent)
                    ShareLink(item: shareText) {
                        Label(T("result.share"), systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.secondary)
                }

                SectionHeader(T("result.next"))
                RoadmapView(steps: CheckPlan.steps(level: level, followUp: saved?.followUpDate ?? Triage.followUpDate(from: .now, days: analysis.followUpDays, urgency: level), vetVisited: false, followUpDone: false))

                if !analysis.note.isEmpty || analysis.photoQuality != "good" {
                    Card {
                        Label(analysis.note.isEmpty ? T("result.photoLimited") : analysis.note, systemImage: "camera.metering.unknown")
                            .font(theme.font(.footnote))
                            .foregroundStyle(.secondary)
                    }
                }
                VetDisclaimer()
                if let support = AppRecipe.config.legal.support {
                    Link(destination: support) {
                        Label(T("result.reportError"), systemImage: "exclamationmark.bubble")
                            .font(theme.font(.footnote, weight: .medium))
                    }
                    .tint(theme.accent)
                }
                if isDemo { DemoPill() }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            Button(T("result.done")) { onDone(true) }
                .buttonStyle(.primary)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(.bar)
        }
        .onAppear { withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) { appeared = true } }
    }

    // MARK: Teile

    /// "Das tust du jetzt": im Notfall immer der Anruf, sonst der erste sichere Schritt der KI.
    private var nowLine: String? {
        level == .emergency ? T("result.line.now.emergency") : analysis.untilVet.first
    }

    /// Unbrauchbares Foto: Bitte um ein neues, ohne einen Gratis-Check zu verbrauchen. Die Dringlichkeit bleibt
    /// trotzdem sichtbar (nie "beobachten"), damit ein Warnzeichen nicht untergeht.
    private var poorPhotoBanner: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("result.poor.title"), systemImage: "camera.badge.ellipsis")
                    .font(theme.font(.headline, weight: .bold))
                    .foregroundStyle(theme.accent)
                Text(analysis.note.isEmpty ? T("result.poor.body") : analysis.note)
                    .font(theme.font(.subheadline))
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("result.poor.free")).font(theme.font(.caption)).foregroundStyle(.secondary)
                Button(T("result.retake"), action: onRetake).buttonStyle(.primary)
            }
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 14) {
                Image(uiImage: images[0])
                    .resizable().scaledToFill()
                    .frame(width: 84, height: 84)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(level.color, lineWidth: 4))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(heroCaption).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    Label(level.title, systemImage: level.symbol)
                        .font(theme.heading(.title3))
                        .foregroundStyle(level.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            UrgencyScale(level: level)
            Text(level.advice).font(theme.font(.subheadline, weight: .semibold))
            ConfidenceBadge(analysis.confidenceLevel,
                            reason: (analysis.confidenceReason ?? "").isEmpty
                                ? T("quality.\(["good", "limited", "poor"].contains(analysis.photoQuality) ? analysis.photoQuality : "limited")")
                                : (analysis.confidenceReason ?? ""))
            if !analysis.urgencyReason.isEmpty {
                Text(analysis.urgencyReason).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            }
            // Zwei feste Zeilen direkt unter dem Urteil: worauf achten, was jetzt tun.
            if let watch = analysis.warningSigns.first {
                Label(T("result.line.watch", watch), systemImage: "eye.trianglebadge.exclamationmark")
                    .font(theme.font(.footnote, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let now = nowLine {
                Label(T("result.line.now", now), systemImage: "hand.point.right.fill")
                    .font(theme.font(.footnote, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if raisedByAnswers {
                Label(T("result.raised"), systemImage: "arrow.up.circle.fill")
                    .font(theme.font(.footnote, weight: .semibold))
                    .foregroundStyle(level.color)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(level.color.opacity(0.10), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous).strokeBorder(level.color.opacity(0.35), lineWidth: 1.5))
        .scaleEffect(appeared ? 1 : 0.94)
        .opacity(appeared ? 1 : 0)
        .accessibilityElement(children: .combine)
    }

    private var heroCaption: String {
        let areaName = T("area.\(area.rawValue)")
        if let pet { return "\(pet.name) · \(areaName)" }
        return areaName
    }

    private func comparison(_ previous: HealthCheck) -> some View {
        let days = max(Calendar.current.dateComponents([.day], from: previous.date, to: .now).day ?? 0, 0)
        return Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("result.compare", days)).font(theme.font(.headline, weight: .bold))
                HStack(spacing: 12) {
                    VStack(spacing: 6) {
                        CheckThumb(check: previous, size: 96)
                        UrgencyBadge(level: previous.urgency)
                    }
                    Image(systemName: "arrow.right").foregroundStyle(.secondary)
                    VStack(spacing: 6) {
                        Image(uiImage: images[0]).resizable().scaledToFill()
                            .frame(width: 96, height: 96)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        UrgencyBadge(level: level)
                    }
                }
                .frame(maxWidth: .infinity)
                Text(trendText(previous.urgency)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            }
        }
    }

    private func trendText(_ before: Urgency) -> String {
        if level < before { return T("result.trend.better") }
        if level > before { return T("result.trend.worse") }
        return T("result.trend.same")
    }

    private var bodyCondition: some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("result.body")).font(theme.font(.headline, weight: .bold))
                ScoreGauge(score: Double(analysis.bodyCondition.score) / 9, label: "\(analysis.bodyCondition.score)", caption: T("result.body.caption"))
                    .frame(maxWidth: 240)
                    .frame(maxWidth: .infinity)
                Text(BodyScore.label(analysis.bodyCondition.score)).font(theme.font(.subheadline, weight: .semibold))
                if !analysis.bodyCondition.summary.isEmpty {
                    Text(analysis.bodyCondition.summary).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
            }
        }
    }

    private func causeRow(_ cause: PossibleCause) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(cause.name).font(theme.font(.subheadline, weight: .semibold))
                Spacer()
                Text(T("likelihood.\(cause.likelihood)"))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(cause.likelihood == "likely" ? theme.accent : .secondary)
            }
            Text(cause.explanation).font(theme.font(.footnote)).foregroundStyle(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    private func listCard(_ title: String, items: [String], symbol: String, tint: Color) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(title, systemImage: symbol)
                    .font(theme.font(.headline, weight: .bold))
                    .foregroundStyle(tint)
                ForEach(items, id: \.self) { item in
                    Label(item, systemImage: "circle.fill")
                        .font(theme.font(.subheadline))
                        .labelStyle(BulletLabelStyle(color: tint))
                }
            }
        }
    }

    private var shareText: String {
        var lines = [T("share.title", pet?.name ?? T("pet.yours"), T("area.\(area.rawValue)"), Date.now.formatted(date: .abbreviated, time: .omitted))]
        lines.append(analysis.headline)
        lines += analysis.observations.map { "– " + $0 }
        lines.append("")
        lines.append(T("result.vet") + ":")
        lines += analysis.vetQuestions.map { "– " + $0 }
        lines.append("")
        lines.append(T("report.footer"))
        return lines.joined(separator: "\n")
    }

    // MARK: Speichern

    /// Jeder brauchbare Check landet sofort in der Akte, damit nichts verloren geht.
    private func save() {
        guard saved == nil, analysis.isUsable else { return }
        let check = HealthCheck(pet: pet, area: area, urgency: level, analysis: analysis,
                                photo: ImagePrep.thumbnailJPEG(images[0]))
        check.sinceRaw = session.since
        check.generalRaw = session.general
        check.flagsRaw = session.flags.sorted().joined(separator: ",")
        context.insert(check)
        if let original = session.followUpOf,
           let earlier = try? context.fetch(FetchDescriptor<HealthCheck>(predicate: #Predicate { $0.id == original })).first {
            earlier.followUpDone = true
            FollowUpReminder.cancel(for: earlier)
            core.notePositiveMoment()
        }
        try? context.save()
        saved = check
        FollowUpReminder.schedule(for: check)
        Achievements.evaluate(context: context, badges: badges)
    }
}

/// Aufzählungspunkt in der Farbe des Abschnitts.
struct BulletLabelStyle: LabelStyle {
    let color: Color

    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Circle().fill(color).frame(width: 6, height: 6).alignmentGuide(.firstTextBaseline) { $0[.bottom] - 1 }
            configuration.title.fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Fahrplan nach einem Check.
enum CheckPlan {
    static func steps(level: Urgency, followUp: Date?, vetVisited: Bool, followUpDone: Bool,
                      onFollowUp: (() -> Void)? = nil, onVet: (() -> Void)? = nil) -> [RoadmapStep] {
        var steps = [RoadmapStep(id: "check", title: T("plan.check"), detail: T("plan.check.d"), state: .done)]
        let needsVet = level >= .soon
        if needsVet {
            steps.append(RoadmapStep(
                id: "vet", title: T("plan.vet.\(level.rawValue)"), detail: T("plan.vet.d"),
                state: vetVisited ? .done : .current,
                actionTitle: onVet == nil ? nil : T("plan.vet.action"), action: onVet
            ))
        }
        if let followUp {
            let date = followUp.formatted(.dateTime.weekday(.wide).day().month(.abbreviated))
            let followState: RoadmapStep.Status = followUpDone ? .done : (needsVet && !vetVisited ? .upcoming : .current)
            steps.append(RoadmapStep(
                id: "follow", title: T("plan.follow", date), detail: T("plan.follow.d"),
                state: followState,
                actionTitle: onFollowUp == nil ? nil : T("plan.follow.action"), action: onFollowUp
            ))
        }
        let allDone = steps.allSatisfy { $0.state == .done }
        steps.append(RoadmapStep(id: "done", title: T("plan.done"), detail: T("plan.done.d"), state: allDone ? .done : .upcoming))
        return steps
    }
}

enum BodyScore {
    static func label(_ score: Int) -> String {
        switch score {
        case ..<1: return ""
        case 1...3: return T("body.thin")
        case 4...5: return T("body.ideal")
        case 6...7: return T("body.over")
        default: return T("body.obese")
        }
    }
}

private extension View {
    func reveal(_ shown: Bool, delay: Double) -> some View {
        opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : 16)
            .animation(.spring(response: 0.5, dampingFraction: 0.85).delay(delay), value: shown)
    }
}
