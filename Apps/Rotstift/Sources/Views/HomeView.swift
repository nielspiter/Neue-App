import SwiftUI
import SwiftData
import PhotoCore

/// Heute: das letzte eigene Blatt mit den Zeichen am Rand, der Stand und ein Hauptknopf. Ist an der letzten Arbeit noch etwas
/// zu klären, führt er dorthin und das nächste Foto steht klein daneben; sonst ist das Foto der Hauptknopf.
struct HomeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(GradingScale.storageKey) private var scaleRaw = ""
    @AppStorage(GradingScale.passMarkKey) private var passMark = 0.0
    @Query(sort: \Correction.createdAt, order: .reverse) private var corrections: [Correction]
    /// Arbeit, deren Denkfragen gerade offen sind.
    @State private var thinking: Correction?
    @State private var path: [Correction] = []
    let onScan: () -> Void

    var body: some View {
        NavigationStack(path: $path) {
            MarginPage {
                PageTitle(T("tab.home")) {
                    if !core.purchases.hasAccess {
                        Text(T("home.free", core.gate.freeScansLeft)).sized(15).foregroundStyle(Color.subtleText).wraps()
                    }
                }
            } lined: {
                if let latest = corrections.first { latestWork(latest) } else { firstTime }
            } foot: {
                foot
            }
            .rootPage()
            .navigationDestination(for: Correction.self) { CorrectionDetailView(correction: $0) }
        }
        .fullScreenCover(item: $thinking) { work in
            if let analysis = work.analysis {
                ThinkFlow(analysis: analysis, source: HomeView.source(of: work, analysis)) { markUnderstood(work) }
            }
        }
    }

    static func source(of correction: Correction, _ analysis: CorrectionAnalysis) -> SheetSource {
        let images = SheetImages.all(of: correction)
        return SheetSource(images: images, marks: PhotoMark.from(analysis.tasks, pageCount: images.count))
    }

    private func markUnderstood(_ work: Correction) {
        guard work.understoodAt == nil else { return }
        work.understoodAt = .now
        try? context.save()
        Achievements.evaluate(corrections: corrections, badges: badges)
    }

    // MARK: Noch nichts korrigiert

    /// Vor dem ersten Foto: dasselbe Beispielblatt wie in der Begrüßung, ein Satz und was mit dem Foto geschieht.
    private var firstTime: some View {
        VStack(alignment: .leading, spacing: 0) {
            ExampleWithNote()
            MarginRow(vertical: 6) {
                VStack(alignment: .leading, spacing: 12) {
                    Text(T("home.first.body")).sized(17).wraps()
                    Text(T("home.privacy", core.config.aiService.name)).sized(15).foregroundStyle(Color.subtleText).wraps()
                }
            }
        }
    }

    // MARK: Letzte Arbeit

    @ViewBuilder private func latestWork(_ work: Correction) -> some View {
        if let analysis = work.analysis {
            SheetPhotoStrip(source: HomeView.source(of: work, analysis), review: analysis.shownTextReview, onMarkTap: { tapped($0, work: work, analysis: analysis) }) {
                path = [work]
            }
            NavigationLink(value: work) {
                MarginRow(vertical: 14) { ScoreHead(analysis: analysis, showsGrade: false) }
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("home.work.a11y"))
        }
        todo(work)
    }

    /// Gelbe Zeile auf dem Foto: gleich zur Denkfrage; alles andere öffnet die Arbeit.
    private func tapped(_ index: Int, work: Correction, analysis: CorrectionAnalysis) {
        if let task = analysis.tasks[safe: index], !task.needsCheck, task.verdict != .correct, !analysis.isOpenWork {
            thinking = work
        } else {
            path = [work]
        }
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

    /// Was an der letzten Arbeit noch offen ist: zuerst der nächste Fehler, dann eine unsicher gelesene Stelle.
    enum Job: Equatable { case clarify(Int), decide(Int) }

    static func job(_ analysis: CorrectionAnalysis?, understood: Bool) -> Job? {
        guard let analysis else { return nil }
        if !understood, !analysis.isOpenWork, let mistake = ThinkFlow.order(analysis.tasks).first { return .clarify(mistake) }
        return analysis.tasksToCheck.first.map { Job.decide($0) }
    }

    private var job: Job? { HomeView.job(corrections.first?.analysis, understood: corrections.first?.understoodAt != nil) }

    @ViewBuilder private var foot: some View {
        if let latest = corrections.first, let analysis = latest.analysis, let job {
            let layout = typeSize.isLarge ? AnyLayout(VStackLayout(spacing: 12)) : AnyLayout(HStackLayout(spacing: 10))
            layout {
                switch job {
                case .clarify(let index):
                    Button(HomeView.clarifyTitle(analysis, index)) { Haptics.tick(); thinking = latest }
                        .buttonStyle(InkButtonStyle())
                case .decide(let index):
                    Button(HomeView.decideTitle(analysis, index)) { Haptics.tick(); path = [latest] }
                        .buttonStyle(InkButtonStyle())
                }
                ScanSideButton(action: onScan)
            }
        } else {
            ScanButton(action: onScan)
        }
    }

    /// „Aufgabe a gemeinsam klären“; ohne lesbare Nummer die Stelle in der Reihenfolge des Blatts.
    static func clarifyTitle(_ analysis: CorrectionAnalysis, _ index: Int) -> String {
        T("home.clarify", number(analysis, index))
    }

    /// „Aufgabe e prüfen“
    static func decideTitle(_ analysis: CorrectionAnalysis, _ index: Int) -> String {
        T("home.decide", number(analysis, index))
    }

    /// „Aufgabe e: 124 oder 144?“
    static func openTitle(_ analysis: CorrectionAnalysis, _ index: Int) -> String {
        T("home.open.task", number(analysis, index), OpenCheckCard.reading(analysis.tasks[index]).title)
    }

    private static func number(_ analysis: CorrectionAnalysis, _ index: Int) -> String {
        let number = analysis.tasks[index].number.trimmingCharacters(in: .whitespaces)
        return number.isEmpty ? String(index + 1) : number
    }

    /// Höchstens eine Zeile, und nie dasselbe wie der Hauptknopf: eine offene Stelle; ist gar nichts offen, der nächste
    /// Schritt der Nachbereitung.
    @ViewBuilder private func todo(_ latest: Correction) -> some View {
        let open = corrections.first { !$0.isSettled && !isOnButton($0) }
        if let open, let openAnalysis = open.analysis, let index = openAnalysis.tasksToCheck.first {
            MarginRow(.open, vertical: 10, signOffset: 4) {
                NavigationLink(value: open) {
                    MarginLinkLabel(title: HomeView.openTitle(openAnalysis, index), detail: openDetail(open, openAnalysis.tasks[index]))
                }
                .buttonStyle(.plain)
            }
        }
        if job == nil && open == nil, let next = FollowUp.nextUp(corrections), let step = FollowUp.nextStep(next) {
            MarginRow(.practise, vertical: 10, signOffset: 4) {
                NavigationLink(value: next) {
                    MarginLinkLabel(title: T("next.\(step.key)"), detail: next.displayTitle)
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Steht die offene Stelle dieser Arbeit schon auf dem Hauptknopf?
    private func isOnButton(_ correction: Correction) -> Bool {
        guard correction.id == corrections.first?.id, case .decide? = job else { return false }
        return true
    }

    /// Welche Stelle gemeint ist; gehört sie zu einer älteren Arbeit, deren Name.
    private func openDetail(_ correction: Correction, _ task: TaskResult) -> String {
        correction.id == corrections.first?.id ? task.question.withoutEquals : correction.displayTitle
    }
}

extension Correction {
    /// Thema, ohne Thema das Fach.
    var displayTitle: String { topic.isEmpty ? subject.title : topic }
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
