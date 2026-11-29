import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis direkt nach dem Foto. Speichert den Befund (je Stelle) und zeigt den Bericht.
struct CheckResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]

    let image: UIImage
    let analysis: LawnAnalysis
    let mode: CheckMode
    /// Vorgewählte Stelle (Nachkontrolle), leer = ganzer Rasen.
    let initialSpot: String
    let previous: LawnCheck?
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; optional danach einen Bereich zeigen ("calendar", "weeds").
    let onDone: (String?) -> Void

    @State private var saved: LawnCheck?
    @State private var spot = ""
    @State private var askNewSpot = false
    @State private var newSpot = ""

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            if isDemo { DemoPill() }
                            if mode == .lawn && !analysis.isWeedPhoto { spotRow }
                            LawnReport(analysis: analysis, mode: mode, photo: image, previous: previous?.analysis)
                            nextButtons
                        }
                        .padding(.horizontal, 18)
                        .padding(.bottom, 30)
                    }
                } else {
                    EmptyStateView(systemImage: "leaf", title: T("result.none.title"),
                                   message: rejectText,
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
            .alert(T("spot.new.title"), isPresented: $askNewSpot) {
                TextField(T("spot.new.placeholder"), text: $newSpot)
                Button(T("common.save")) {
                    let name = newSpot.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !name.isEmpty { setSpot(name) }
                    newSpot = ""
                }
                Button(T("common.cancel"), role: .cancel) { newSpot = "" }
            }
        }
        .onAppear(perform: save)
    }

    private var rejectText: String {
        let key = "reject.\(analysis.rejectReason)"
        let text = T(key)
        if analysis.rejectReason != "none", text != key { return text + " " + T("result.none.free") }
        return (analysis.note.isEmpty ? T("result.none.body") : analysis.note) + " " + T("result.none.free")
    }

    /// Stelle wählen: ganzer Rasen, eine gespeicherte Stelle oder eine neue.
    private var spotRow: some View {
        HStack(spacing: 10) {
            Image(systemName: "mappin.and.ellipse").foregroundStyle(theme.accent)
            Text(T("spot.label")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            Spacer()
            Menu {
                Button(T("spot.whole")) { setSpot("") }
                ForEach(Spots.names(checks), id: \.self) { name in
                    Button(name) { setSpot(name) }
                }
                Divider()
                Button { askNewSpot = true } label: { Label(T("spot.new"), systemImage: "plus") }
            } label: {
                HStack(spacing: 4) {
                    Text(spot.isEmpty ? T("spot.whole") : spot).font(theme.font(.subheadline, weight: .semibold))
                    Image(systemName: "chevron.up.chevron.down").font(.caption)
                }
            }
        }
        .padding(12)
        .cardSurface()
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
            ShareLink(item: FindingText.make(analysis, date: saved?.date ?? .now, spot: spot)) {
                Label(T("share.finding.button"), systemImage: "square.and.arrow.up").frame(maxWidth: .infinity)
            }
            .buttonStyle(.secondary)
            Button(T("result.again"), action: onRetake)
                .font(theme.font(.subheadline, weight: .semibold))
                .padding(.top, 4)
        }
    }

    private func setSpot(_ name: String) {
        spot = name
        saved?.spot = name
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }

    private func save() {
        guard saved == nil, analysis.isUsable else { return }
        spot = initialSpot
        let check = LawnCheck(analysis: analysis, mode: mode, spot: initialSpot, photo: ImagePrep.thumbnailJPEG(image))
        context.insert(check)
        try? context.save()
        saved = check
        Achievements.evaluate(context: context, badges: badges)
        if analysis.traits.allGood { core.notePositiveMoment() }
        Haptics.success()
    }
}

/// Der Bericht zu einem Befund: Hauptschritt, Merkmale, mögliche Ursachen, Unkräuter, Grenzen des Fotos.
struct LawnReport: View {
    @Environment(\.theme) private var theme
    let analysis: LawnAnalysis
    let mode: CheckMode
    let photo: UIImage?
    /// Früherer Befund derselben Stelle, für den Vergleich.
    let previous: LawnAnalysis?

    @State private var appeared = false

    private var profile: LawnProfile { LawnProfile(answers: OnboardingStore.load()) }
    private var showsTraits: Bool { mode == .lawn && !analysis.isWeedPhoto }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            header.rise(appeared)
            if let step = MainStep.make(analysis: analysis, profile: profile,
                                        month: Calendar.current.component(.month, from: .now), southern: Hemisphere.isSouthern()) {
                MainStepCard(step: step, area: Int(profile.area)).rise(appeared, delay: 0.05)
            }
            if showsTraits {
                Card { TraitBoard(traits: analysis.traits) }.rise(appeared, delay: 0.1)
                if let previous { comparison(previous.traits) }
            }
            if !analysis.problems.isEmpty {
                SectionHeader(T("result.problems"))
                ForEach(analysis.problems) { problem in problemCard(problem) }
            }
            if !analysis.weeds.isEmpty {
                SectionHeader(T("result.weeds"), trailing: "\(analysis.weeds.count)")
                ForEach(analysis.weeds) { weed in WeedCard(weed: weed) }
            }
            if !analysis.notFromPhoto.isEmpty {
                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        Label(T("result.notFromPhoto"), systemImage: "eye.slash").font(theme.heading(.headline))
                        ForEach(analysis.notFromPhoto, id: \.self) { line in
                            BulletRow(text: line, symbol: "magnifyingglass", tint: theme.accentSecondary)
                        }
                    }
                }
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
                if showsTraits && analysis.shareAffected != "none" {
                    InfoPill(T("share.\(analysis.shareAffected)"), systemImage: "square.split.diagonal.2x2",
                             tint: theme.accentSecondary)
                }
                if analysis.photoQuality != "good" {
                    InfoPill(T("result.limitedPhoto"), systemImage: "camera.metering.unknown", tint: .orange)
                }
            }
        }
    }

    /// Vergleich mit dem letzten Befund derselben Stelle: besser, gleich, schlechter je Merkmal.
    private func comparison(_ before: LawnTraits) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("result.compare")).font(theme.heading(.headline))
                ForEach(analysis.traits.all.indices, id: \.self) { index in
                    let now = analysis.traits.all[index]
                    let old = before.all[index].trait.level
                    if now.trait.level != .notVisible && old != .notVisible {
                        let delta = now.trait.level.rank - old.rank
                        HStack {
                            Text(T("trait.\(now.key)")).font(theme.font(.subheadline))
                            Spacer()
                            Label(T(delta > 0 ? "compare.better" : (delta < 0 ? "compare.worse" : "compare.same")),
                                  systemImage: delta > 0 ? "arrow.up.right" : (delta < 0 ? "arrow.down.right" : "equal"))
                                .font(theme.font(.subheadline, weight: .semibold))
                                .foregroundStyle(delta > 0 ? TraitLevel.good.color : (delta < 0 ? TraitLevel.weak.color : Color.secondary))
                        }
                    }
                }
            }
        }
    }

    private func problemCard(_ problem: LawnProblem) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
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
                Text(T("result.causes")).font(theme.font(.caption, weight: .bold)).foregroundStyle(.secondary).textCase(.uppercase)
                ForEach(Array(problem.causes.enumerated()), id: \.offset) { _, cause in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(cause.name).font(theme.font(.subheadline, weight: .bold))
                            Spacer()
                            Text(T("likelihood.\(cause.level.rawValue)"))
                                .font(theme.font(.caption, weight: .semibold))
                                .foregroundStyle(cause.level == .likely ? theme.accent : Color.secondary)
                        }
                        if !cause.seen.isEmpty {
                            Label(cause.seen, systemImage: "eye").font(theme.font(.footnote)).foregroundStyle(.secondary)
                        }
                        if !cause.check.isEmpty {
                            Label(cause.check, systemImage: "magnifyingglass").font(theme.font(.footnote))
                        }
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.secondary.opacity(0.07), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
        }
    }

    private func severityColor(_ level: Severity) -> Color {
        switch level {
        case .high: return TraitLevel.weak.color
        case .medium: return TraitLevel.fair.color
        case .low: return Color(hex: 0x6E9F1F)
        }
    }
}

/// Der eine Hauptschritt: was, wann (Zeitfenster), wie viel, gerechnet auf dem Gerät.
struct MainStepCard: View {
    @Environment(\.theme) private var theme
    let step: MainStep
    let area: Int

    private var window: String {
        let months = step.task.months.map(MonthName.long)
        let span = months.count > 1 ? "\(months.first ?? "") – \(months.last ?? "")" : (months.first ?? "")
        return step.monthsAway == 0 ? T("step.window.now", span) : T("step.window.later", span)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(T("step.title"), systemImage: "flag.fill")
                .font(theme.font(.caption, weight: .bold)).textCase(.uppercase)
                .foregroundStyle(theme.onAccent.opacity(0.85))
            Text(T(step.task.titleKey)).font(theme.heading(.title2)).foregroundStyle(theme.onAccent)
            Label(window, systemImage: "calendar").font(theme.font(.subheadline, weight: .semibold))
                .foregroundStyle(theme.onAccent)
            if let amount = step.amount, let per = step.perSquareMeter {
                Label(step.task.material?.isWater == true ? T("step.amount.water", Int(per), amount, area) : T("step.amount", Int(per), amount, area),
                      systemImage: "scalemass.fill")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(theme.onAccent)
            }
            Text(T(step.task.detailKey)).font(theme.font(.footnote)).foregroundStyle(theme.onAccent.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.accent, in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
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
