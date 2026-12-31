import SwiftUI
import SwiftData
import UIKit

/// Etwas ließ sich nicht sichern (meist ist der Speicher des iPhones voll). `SaveBar` sagt es, bis es klappt.
@MainActor
@Observable
final class SaveState {
    static let shared = SaveState()
    private(set) var failed = false
    /// Dasselbe für die Warteschlange von „Fotos sortieren“; sie liegt in einer eigenen Datei.
    private(set) var queueFailed = false
    /// Zählt mit jedem Tipp auf „Noch einmal“: Die Warteschlange wird dann erneut geschrieben.
    private(set) var queueAttempt = 0

    func note(queueFailed new: Bool) {
        if queueFailed != new { queueFailed = new }
    }

    func retryQueue() {
        if queueFailed { queueAttempt += 1 }
    }

    func note(failed new: Bool) {
        if failed != new { failed = new }
    }
}

extension ModelContext {
    /// Der eine Weg zu sichern. Geht es nicht, bleibt alles im Speicher der App, wie es auf dem Bildschirm steht, und die App sagt es.
    /// Jedes spätere Sichern nimmt den offenen Rest mit. `write`: nur für Tests.
    @discardableResult
    func keep(by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        var saved = true
        do {
            if let write { try write(self) } else { try save() }
        } catch {
            saved = false
        }
        let failed = !saved
        if Thread.isMainThread {
            MainActor.assumeIsolated { SaveState.shared.note(failed: failed) }
        } else {
            Task { @MainActor in SaveState.shared.note(failed: failed) }
        }
        return saved
    }
}

/// „Nicht gesichert“ mit dem, was zu tun ist, und dem Knopf dazu.
private struct SaveBar: View {
    @Environment(\.modelContext) private var context

    var body: some View {
        let style = SurfaceStyle.current
        VStack(alignment: .leading, spacing: 0) {
            Text(T("save.failed")).font(.subheadline).foregroundStyle(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                context.keep()
                SaveState.shared.retryQueue()
            } label: {
                Text(T("core.common.retry")).font(.subheadline.weight(.semibold)).foregroundStyle(style.primaryText.color).underline()
                    .frame(minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("saveAgain")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .background(style.card.color.ignoresSafeArea(edges: .top))
        .onAppear { Announce.say(T("save.failed")) }
    }
}

private struct SaveBarHost: ViewModifier {
    private let state = SaveState.shared

    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .top, spacing: 0) {
            if state.failed || state.queueFailed { SaveBar().dynamicTypeSize(...DynamicTypeSize.accessibility2) }
        }
    }
}

extension View {
    /// Für die Wurzel und für Seiten, die sie verdecken.
    func tellsWhenNotSaved() -> some View { modifier(SaveBarHost()) }
}
