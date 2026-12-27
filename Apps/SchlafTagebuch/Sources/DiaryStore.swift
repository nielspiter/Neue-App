import Foundation
import SwiftData
import SwiftUI
import Observation

/// Sichert das Tagebuch dort, wo gerade kein Eintrag offen ist (Stellen, Aufstehen, Verwerfen), und merkt sich, wenn es misslingt.
@MainActor
@Observable
final class DiaryStore {
    static let shared = DiaryStore()
    /// Das letzte Sichern ist misslungen. `SaveAlert` sagt es.
    var hasFailed = false

    /// Austauschbar für Tests.
    static var commit: (ModelContext) throws -> Void = { try $0.save() }

    /// `false` = nicht gesichert. Der Eintrag bleibt in der App stehen und wird beim nächsten Sichern mitgenommen.
    @discardableResult
    static func save(_ context: ModelContext) -> Bool {
        do {
            try commit(context)
            shared.hasFailed = false
            return true
        } catch {
            shared.hasFailed = true
            return false
        }
    }

    /// Löscht ganz oder gar nicht: Misslingt es, steht alles wieder da. Wer aufruft, sagt es.
    static func remove(_ nights: [Night], in context: ModelContext) -> Bool {
        for night in nights { context.delete(night) }
        do {
            try commit(context)
            return true
        } catch {
            context.rollback()
            return false
        }
    }
}

/// Meldet ein misslungenes Sichern. `isActive` = nur, wenn gerade nichts über dieser Ansicht liegt.
struct SaveAlert: ViewModifier {
    let isActive: Bool
    @State private var isShown = false

    private var isDue: Bool { isActive && DiaryStore.shared.hasFailed }

    func body(content: Content) -> some View {
        content
            .task(id: isDue) {
                guard isDue else { return }
                // Erst muss ein schließendes Blatt weg sein, sonst erscheint die Meldung nicht.
                try? await Task.sleep(nanoseconds: 700_000_000)
                guard !Task.isCancelled else { return }
                isShown = true
            }
            .alert(T("diary.savefailed"), isPresented: $isShown) {
                Button(T("common.done"), role: .cancel) { DiaryStore.shared.hasFailed = false }
            }
    }
}

extension View {
    func saveAlert(isActive: Bool = true) -> some View { modifier(SaveAlert(isActive: isActive)) }
}
