import SwiftUI
import SwiftData
import PhotoCore

/// Alles, was eine gelöschte Arbeit ausmachte, samt den Einträgen zu ihren Lernzielen.
struct WorkBackup {
    let id: UUID
    let createdAt: Date
    let subjectRaw: String
    let topic: String
    let learnerRaw: String
    let analysisData: Data?
    let photo: Data?
    let pagesData: Data?
    let asksUsed: Int
    let lastQuestion: String
    let pointsAwarded: Double
    let pointsMax: Double
    let openTasks: Int
    let excludedTasks: Int
    let practiceDoneRaw: String
    let discussedAt: Date?
    let understoodAt: Date?
    let repeatedAt: Date?
    /// Name für die Zeile „… gelöscht“.
    let title: String
    let goals: [[String: Double]]

    init(_ work: Correction) {
        id = work.id
        createdAt = work.createdAt
        subjectRaw = work.subjectRaw
        topic = work.topic
        learnerRaw = work.learnerRaw
        analysisData = work.analysisData
        photo = work.photo
        pagesData = work.pagesData
        asksUsed = work.asksUsed
        lastQuestion = work.lastQuestion
        pointsAwarded = work.pointsAwarded
        pointsMax = work.pointsMax
        openTasks = work.openTasks
        excludedTasks = work.excludedTasks
        practiceDoneRaw = work.practiceDoneRaw
        discussedAt = work.discussedAt
        understoodAt = work.understoodAt
        repeatedAt = work.repeatedAt
        title = work.displayTitle
        goals = GoalLog.snapshot()
    }
}

/// Nach dem Löschen steht „Rückgängig“ da, statt vorher zu fragen. Die Zeile läuft nicht von selbst ab.
/// Die gelöschte Arbeit liegt nur im Arbeitsspeicher, bis jemand sie zurückholt, die Zeile schließt oder woanders weitermacht.
@MainActor
@Observable
final class UndoCenter {
    static let shared = UndoCenter()

    private(set) var offer: WorkBackup?
    /// Das Zurückholen hat nicht geklappt; das Angebot bleibt stehen.
    private(set) var hasFailed = false

    /// Lässt sich das Löschen nicht sichern, bleibt die Arbeit da, und die App sagt es.
    func delete(_ work: Correction, in context: ModelContext, offers: Bool = true) {
        let backup = offers ? WorkBackup(work) : nil
        guard FollowUp.delete([work], in: context) else {
            Sicherungsfehler.zeigenNichtGeloescht()
            return
        }
        offer = backup
        hasFailed = false
    }

    func undo(in context: ModelContext) {
        guard let backup = offer else { return }
        let work = Correction(backup)
        context.insert(work)
        guard ResultDraft.persist(context) else {
            context.delete(work)
            hasFailed = true
            return
        }
        GoalLog.restore(backup.goals)
        FollowUp.restoreRepeatReminder(for: work)
        clear()
    }

    func clear() {
        offer = nil
        hasFailed = false
    }
}

private struct ShowsUndoKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// Auf diesen Seiten steht über dem Hauptknopf „Rückgängig“, wenn gerade etwas gelöscht wurde.
    var showsUndo: Bool {
        get { self[ShowsUndoKey.self] }
        set { self[ShowsUndoKey.self] = newValue }
    }
}

/// Was gerade gelöscht wurde und „Rückgängig“; das Kreuz nimmt die Zeile weg.
struct UndoBar: View {
    @Environment(\.modelContext) private var context
    private let center = UndoCenter.shared

    var body: some View {
        if let offer = center.offer {
            bar(T("undo.deleted", offer.title))
        }
    }

    private func bar(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    label(text).lineLimit(1)
                    Spacer(minLength: 0)
                    undoButton
                    close
                }
                VStack(alignment: .leading, spacing: 4) {
                    label(text)
                    HStack(spacing: 12) {
                        undoButton
                        Spacer(minLength: 0)
                        close
                    }
                }
            }
            if center.hasFailed {
                Text(T("undo.failed")).sized(15).foregroundStyle(Color.ink).wraps()
            }
        }
        .padding(.horizontal, Raster.side)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.ground)
        .overlay(alignment: .top) { HairLine() }
        .onAppear {
            AccessibilityNotification.Announcement(text + ". " + T("undo.action")).post()
        }
    }

    private func label(_ text: String) -> some View {
        Text(text).sized(17).foregroundStyle(Color.ink).wraps()
    }

    private var undoButton: some View {
        Button(T("undo.action")) {
            Haptics.tick()
            center.undo(in: context)
        }
        .buttonStyle(QuietButtonStyle())
    }

    private var close: some View {
        Button { center.clear() } label: {
            Image(systemName: "xmark")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.subtleText)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
    }
}
