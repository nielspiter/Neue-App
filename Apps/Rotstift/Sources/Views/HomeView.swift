import SwiftUI
import SwiftData
import PhotoCore

/// Heute: das letzte eigene Blatt groß mit den Zeichen, am Rand, was jetzt dran ist, ein Knopf fürs nächste Foto.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core
    @AppStorage(GradingScale.storageKey) private var scaleRaw = ""
    @AppStorage(GradingScale.passMarkKey) private var passMark = 0.0
    @Query(sort: \Correction.createdAt, order: .reverse) private var corrections: [Correction]
    let onScan: () -> Void
    let onShowAll: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let latest = corrections.first {
                        hero(latest)
                        VStack(alignment: .leading, spacing: 22) {
                            todo
                            scanButton
                            if corrections.count > 1 { recent }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 14)
                    } else {
                        firstTime
                    }
                }
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle("Margino")
            // Die Fotoaktion steht im Inhalt; ein schwebender Knopf würde sie nur verdoppeln.
            .hidesShellScanButton()
            .toolbar {
                if !core.purchases.hasAccess {
                    ToolbarItem(placement: .topBarTrailing) {
                        // Beschriftet statt nur ein Zeichen: wie viele Korrekturen noch gratis sind.
                        Text(T("home.free", core.gate.freeScansLeft))
                            .font(.system(.footnote, weight: .semibold))
                            .foregroundStyle(Color.subtleText)
                            .fixedSize()
                    }
                }
            }
        }
    }

    private var scanButton: some View {
        Button(T("home.scan"), action: onScan).buttonStyle(.primary)
    }

    // MARK: Noch nichts korrigiert

    /// Vor dem ersten Foto: dasselbe Beispielblatt wie in der Begrüßung, ein Satz und der Knopf.
    private var firstTime: some View {
        VStack(alignment: .leading, spacing: 18) {
            ExampleWithNote(maxRatio: 0.6)
            Text(T("home.first.body")).font(theme.font(.body)).foregroundStyle(Color.primary)
                .fixedSize(horizontal: false, vertical: true)
            scanButton
            Text(T("home.privacy"))
                .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 20)
    }

    // MARK: Letzte Arbeit

    /// Das neueste Blatt über die volle Breite; darunter Thema, Stand und – wenn fest – die Note im Handkreis.
    private func hero(_ correction: Correction) -> some View {
        NavigationLink { CorrectionDetailView(correction: correction) } label: {
            VStack(alignment: .leading, spacing: 14) {
                WorkSheetImage(correction: correction, maxRatio: 0.86)
                    .overlay(alignment: .top) { Rectangle().fill(Color.sheetEdge).frame(height: 1) }
                    .overlay(alignment: .bottom) { Rectangle().fill(Color.sheetEdge).frame(height: 1) }
                let layout = typeSize >= .accessibility1
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(alignment: .top, spacing: 14))
                layout {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(correction.displayTitle.keepingSlashTogether)
                            .font(.system(.title2, weight: .semibold))
                            .foregroundStyle(Color.primary)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(correction.subject.title + " · " + correction.metaLine)
                            .font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                            .fixedSize(horizontal: false, vertical: true)
                        if let trend = HomeView.trend(of: correction, in: corrections), abs(trend.rounded()) >= 1 {
                            let amount = abs(trend.rounded()).points
                            Text(trend > 0 ? T("progress.trend.up", amount) : T("progress.trend.down", amount))
                                .font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if correction.isSettled { ScoreRing(correction: correction, size: 60) }
                }
                .padding(.horizontal, 20)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("source.open"))
    }

    /// Unterschied in Prozentpunkten zur vorigen fest bewerteten Arbeit im selben Fach für dasselbe Kind; ohne vorige nil.
    static func trend(of correction: Correction, in corrections: [Correction]) -> Double? {
        guard correction.countsForProgress else { return nil }
        let previous = corrections
            .filter { $0.countsForProgress && $0.subject == correction.subject && $0.learner == correction.learner
                && $0.createdAt < correction.createdAt }
            .max { $0.createdAt < $1.createdAt }
        guard let previous else { return nil }
        return correction.percent - previous.percent
    }

    // MARK: Zu tun

    /// „Lesung in Aufgabe 3 prüfen“; ohne lesbare Nummer die Stelle in der Reihenfolge des Blatts.
    static func openTitle(_ analysis: CorrectionAnalysis, _ index: Int) -> String {
        let number = analysis.tasks[index].number
        return T("home.open.task", number.isEmpty ? String(index + 1) : number)
    }

    /// Offene Lesung und Lernziel am Rand; ohne beides der nächste Schritt der Nachbereitung.
    @ViewBuilder
    private var todo: some View {
        let open = corrections.first { !$0.isSettled }
        let openAnalysis = open?.analysis
        let openIndex = openAnalysis?.tasksToCheck.first
        let goal = Insights.goals(corrections).first
        let next = (open == nil && goal == nil) ? FollowUp.nextUp(corrections) : nil
        if openIndex != nil || goal != nil || next != nil {
            VStack(alignment: .leading, spacing: 0) {
                if let open, let analysis = openAnalysis, let openIndex {
                    MarginRow(divider: goal != nil) {
                        MarkGlyph(kind: .question, variant: openIndex % 3, size: 22).accessibilityHidden(true)
                    } content: {
                        NavigationLink { CorrectionDetailView(correction: open) } label: {
                            MarginLinkLabel(title: HomeView.openTitle(analysis, openIndex),
                                            detail: openDetail(open, analysis.tasks[openIndex]))
                        }
                        .buttonStyle(.plain)
                    }
                }
                if let goal {
                    MarginRow(divider: false) {
                        MarkGlyph(kind: .cross, size: 22, gentle: true).accessibilityHidden(true)
                    } content: {
                        NavigationLink {
                            MistakeCollectionView(corrections: corrections.filter { $0.learner == goal.learner },
                                                  initialSubject: goal.subject)
                        } label: {
                            MarginLinkLabel(title: T("home.todo.goal", goal.text),
                                            detail: goal.works == 1 ? T("goal.works.one") : T("goal.works", goal.works))
                        }
                        .buttonStyle(.plain)
                    }
                }
                if let next, let step = FollowUp.nextStep(next) {
                    MarginRow(divider: false) {
                        MarkGlyph(kind: .cross, size: 22, gentle: true).accessibilityHidden(true)
                    } content: {
                        NavigationLink { CorrectionDetailView(correction: next) } label: {
                            MarginLinkLabel(title: T("next.\(step.key)"), detail: next.subject.title + " · " + next.displayTitle)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    /// Gehört die offene Stelle zum Blatt oben, steht der Zweifel selbst da („124 oder 144?“), sonst die Arbeit dazu.
    private func openDetail(_ correction: Correction, _ task: TaskResult) -> String {
        let reading = OpenCheckCard.reading(task).title
        return correction.id == corrections.first?.id ? reading : correction.displayTitle + " · " + reading
    }

    // MARK: Zuletzt korrigiert

    /// Die Arbeiten davor als kleine Blätter zum Weiterschieben.
    private var recent: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                SectionHeader(T("home.recent"))
                Button(T("home.all"), action: onShowAll)
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(Color.primary)
                    .frame(minHeight: 44)
            }
            if typeSize >= .accessibility1 {
                VStack(alignment: .leading, spacing: 20) { shelf(width: nil) }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 14) { shelf(width: 164) }
                }
                .scrollClipDisabled()
            }
        }
    }

    private func shelf(width: CGFloat?) -> some View {
        ForEach(Array(corrections.dropFirst().prefix(4))) { correction in
            NavigationLink { CorrectionDetailView(correction: correction) } label: {
                WorkTile(correction: correction)
            }
            .buttonStyle(.plain)
            .frame(width: width)
        }
    }
}

extension Correction {
    /// Thema, ohne Thema das Fach.
    var displayTitle: String { topic.isEmpty ? subject.title : topic }
}

/// Eine Arbeit als kleines Blatt mit ihren Zeichen; darunter Thema, Datum und das Ergebnis im Handkreis.
struct WorkTile: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let correction: Correction
    var showLearner = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            WorkSheetImage(correction: correction, mini: true, maxRatio: 0.7)
                .overlay(Rectangle().strokeBorder(Color.sheetEdge, lineWidth: 1))
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(correction.displayTitle.keepingSlashTogether)
                        .font(.system(.subheadline, weight: .semibold))
                        .foregroundStyle(Color.primary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(caption)
                        .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                    if showLearner {
                        Label(correction.learner.title, systemImage: correction.learner.symbol)
                            .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                    }
                    if let note = excludedNote {
                        Text(note).font(.system(.footnote)).foregroundStyle(Color.subtleText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                ScoreRing(correction: correction, size: typeSize >= .accessibility1 ? 56 : 36)
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var caption: String {
        let day = correction.createdAt.shortDay
        if !correction.isSettled { return day + " · " + T("state.open.read") }
        return FollowUp.isComplete(correction) ? day + " · " + T("row.done") : day
    }

    private var excludedNote: String? {
        guard correction.excludedTasks > 0 else { return nil }
        return correction.excludedTasks == 1 ? T("excluded.one") : T("excluded.many", correction.excludedTasks)
    }
}

/// Ergebnis einer Arbeit als eingekreiste Zahl (Markenzeichen „Rotstift-Note“, Rotstift-D8): Note oder Prozent,
/// handgezogen in Koralle umkreist wie vom Lehrer (statt Prozentring); noch offen (unsicher gelesen): „?“ in Koralle
/// im selben Handkreis – das einzige Offen-Zeichen der Zeile (Rotstift-D15).
/// Ab 56 pt groß und leicht.
/// Name bleibt `ScoreRing`, damit alle Aufrufer gleich bleiben.
struct ScoreRing: View {
    let correction: Correction
    var size: CGFloat = 40

    private var large: Bool { size >= 56 }

    var body: some View {
        ZStack {
            HandCircle(variant: Int(correction.createdAt.timeIntervalSinceReferenceDate.rounded()) % 3)
                .stroke(AppRecipe.coral, style: StrokeStyle(lineWidth: large ? 2.5 : 2, lineCap: .round, lineJoin: .round))
                .rotationEffect(.degrees(-6))
                .padding(large ? 2 : 1)
            if correction.isSettled && !correction.countsForProgress {
                // Aufsatz oder freier Text: Hinweise statt Note, also auch kein Prozentwert im Kreis.
                Image(systemName: "text.quote")
                    .font(.system(size: large ? 24 : 14, weight: .medium))
                    .foregroundStyle(Color.primary)
            } else if correction.isSettled {
                Text(label)
                    .font(.system(size: large ? size * 0.46 : 16, weight: large ? .regular : .semibold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .padding(large ? 8 : 6)
            } else {
                Text(verbatim: "?")
                    .font(.system(size: large ? 26 : 16, weight: .semibold))
                    .foregroundStyle(Color.verdictOpen)
            }
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var label: String {
        if let grade = correction.grade { return grade.short }
        return correction.percent.percentText
    }

    private var accessibilityText: String {
        guard correction.isSettled else { return T("state.open") }
        guard correction.countsForProgress else { return T("row.hints") }
        if let grade = correction.grade { return grade.spoken }
        return correction.percent.percentText
    }
}

/// Haarlinie zwischen Zeilen.
struct HomeDivider: View {
    var body: some View {
        Rectangle().fill(Color.hairline).frame(height: 1).accessibilityHidden(true)
    }
}

extension FollowUpStep {
    var key: String {
        switch self {
        case .discuss: return "discuss"
        case .understand: return "understand"
        case .practice: return "practice"
        case .repeatLater: return "repeat"
        }
    }
}
