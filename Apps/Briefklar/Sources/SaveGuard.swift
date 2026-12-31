import SwiftUI
import SwiftData
import PhotoCore

/// Sichert Briefe und verschweigt keinen Fehler. Voll ist der Speicher selten, dann aber darf nichts nach „gespeichert“ aussehen.
struct SaveAction {
    enum Problem { case change, deletion }
    typealias Save = @MainActor (ModelContext) throws -> Void

    var report: @MainActor (Problem) -> Void = { _ in }

    /// Scheitert es, bleibt die Änderung auf dem Schirm und im Arbeitsspeicher, damit ein neuer Versuch sie noch sichern kann.
    @MainActor
    @discardableResult
    func callAsFunction(_ context: ModelContext, save: Save = { try $0.save() }) -> Bool {
        do {
            try save(context)
            return true
        } catch {
            report(.change)
            return false
        }
    }

    /// Löscht den Brief und erst danach seine Mitteilungen. Scheitert es, bleibt beides.
    @MainActor
    func delete(_ item: LetterCase, in context: ModelContext) {
        let id = item.id
        if Self.remove([item], from: context) { ReminderPlan.remove(id) } else { report(.deletion) }
    }

    @MainActor
    static func remove(_ items: [LetterCase], from context: ModelContext, save: Save = { try $0.save() }) -> Bool {
        // Erst sichern, was noch offen ist: Das Zurückrollen nähme es sonst mit.
        guard (try? save(context)) != nil else { return false }
        for item in items { context.delete(item) }
        guard (try? save(context)) != nil else {
            context.rollback()
            return false
        }
        return true
    }
}

private struct KeepKey: EnvironmentKey {
    static var defaultValue: SaveAction { SaveAction() }
}

extension EnvironmentValues {
    /// Sichert Änderungen an Briefen; die Seite mit `tellsSaveProblems()` sagt es, wenn das nicht geht.
    var keep: SaveAction {
        get { self[KeepKey.self] }
        set { self[KeepKey.self] = newValue }
    }
}

extension View {
    func tellsSaveProblems() -> some View { modifier(SaveGuard()) }
}

private struct SaveGuard: ViewModifier {
    @Environment(\.modelContext) private var context
    @State private var changeFailed = false
    @State private var deleteFailed = false

    func body(content: Content) -> some View {
        content
            .environment(\.keep, action)
            .alert(T("result.notSaved"), isPresented: $changeFailed) {
                Button(T("result.retry")) { action(context) }
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("save.failed"))
            }
            .alert(T("delete.failed"), isPresented: $deleteFailed) {
                Button(T("common.ok"), role: .cancel) {}
            } message: {
                Text(T("delete.failed.body"))
            }
    }

    private var action: SaveAction {
        SaveAction(report: { problem in
            Task { @MainActor in
                // Oft schließt gerade ein Blatt; darüber erschiene der Hinweis nicht.
                try? await Task.sleep(for: .milliseconds(700))
                switch problem {
                case .change: changeFailed = true
                case .deletion: deleteFailed = true
                }
            }
        })
    }
}
