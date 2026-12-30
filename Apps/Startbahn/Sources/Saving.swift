import SwiftUI
import SwiftData
import PhotoCore

/// Etwas ließ sich nicht sichern (meist ist der Speicher des iPhones voll). `RootView` sagt es, gleich auf welcher Seite.
@MainActor
@Observable
final class SaveNotice {
    static let shared = SaveNotice()
    var isShown = false
}

extension ModelContext {
    /// Der eine Weg zu sichern. Geht es nicht, steht alles wieder wie davor, und die App sagt es: Nichts sieht gesichert aus, das es nicht ist.
    /// `tells`: Das Eingabeblatt sagt es selbst (`saveAlert`) und bleibt mit dem Getippten offen. `write` nur für Tests.
    @MainActor
    @discardableResult
    func keep(tells: Bool = true, by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        do {
            if let write { try write(self) } else { try save() }
            return true
        } catch {
            rollback()
            if tells { SaveNotice.shared.isShown = true }
            return false
        }
    }
}

private struct SaveNoticeAlert: ViewModifier {
    @Bindable var notice: SaveNotice

    func body(content: Content) -> some View { content.saveAlert($notice.isShown) }
}

extension View {
    /// „Nicht gespeichert“ mit dem, was zu tun ist.
    @MainActor
    func saveAlert(_ isShown: Binding<Bool>) -> some View {
        alert(T("save.failed.title"), isPresented: isShown) {
            Button(role: .cancel) {} label: { Text(verbatim: "OK") }
        } message: {
            Text(T("save.failed.text"))
        }
    }

    @MainActor
    func tellsWhenNotSaved() -> some View { modifier(SaveNoticeAlert(notice: SaveNotice.shared)) }
}

/// Was gerade eingetragen wird, auch die noch offenen Strecken einer Bordkarte. Liegt nur auf diesem iPhone, bis der Flug gespeichert oder die
/// Eingabe abgebrochen ist: Ein Anruf oder eine von iOS beendete App kostet keine getippte Zeile.
struct HeldEntry: Codable, Equatable {
    static let key = "flug.entry"

    var draft: FlightDraft
    var queue: [FlightDraft] = []
    var total = 1

    static func load(_ defaults: UserDefaults = .standard) -> HeldEntry? {
        guard let data = defaults.data(forKey: key), var held = try? JSONDecoder().decode(HeldEntry.self, from: data) else { return nil }
        // Sonst gälte das Zurückgeholte als unberührt, und ein Wisch nähme es weg.
        held.draft.isRestored = true
        return held
    }

    func store(_ defaults: UserDefaults = .standard) {
        // Bildschirmfotos beginnen immer leer.
        guard !ShotTime.isShot, let data = try? JSONEncoder().encode(self) else { return }
        defaults.set(data, forKey: Self.key)
    }

    static func clear(_ defaults: UserDefaults = .standard) { defaults.removeObject(forKey: key) }
}
