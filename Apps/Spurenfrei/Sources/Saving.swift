import SwiftUI
import SwiftData
import PhotoCore

/// Etwas ließ sich nicht sichern, löschen oder öffnen (meist ist der Speicher des iPhones voll). `RootView` sagt es auf
/// jeder Seite.
@MainActor
@Observable
final class SaveNotice {
    static let shared = SaveNotice()

    enum Kind: String, CaseIterable {
        case save, delete, store

        var title: String {
            switch self {
            case .save: return T("save.failed.title")
            case .delete: return T("delete.failed.title")
            case .store: return T("store.failed.title")
            }
        }

        var text: String {
            switch self {
            case .save: return T("save.failed.text")
            case .delete: return T("delete.failed.text")
            case .store: return T("store.failed.text")
            }
        }
    }

    var isShown = false
    private(set) var kind: Kind = .save

    func show(_ kind: Kind) {
        self.kind = kind
        isShown = true
    }
}

extension ModelContext {
    /// Der eine Weg zu sichern. Geht es nicht, steht alles wieder wie davor, und die App sagt es: Nichts sieht gesichert
    /// aus, das es nicht ist. `tells: false`: Der Prüfbericht und das Blatt „Text berichtigen“ liegen über `RootView` und
    /// sagen es selbst (`saveAlert`). `write` nur für Tests.
    @MainActor
    @discardableResult
    func keep(tells: Bool = true, by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        do {
            if let write { try write(self) } else { try save() }
            return true
        } catch {
            rollback()
            if tells { SaveNotice.shared.show(.save) }
            return false
        }
    }
}

extension View {
    /// „Nicht gesichert“ mit dem, was zu tun ist.
    @MainActor
    func saveAlert(_ isShown: Binding<Bool>, kind: SaveNotice.Kind = .save) -> some View {
        alert(kind.title, isPresented: isShown) {
            Button(CoreText.current("common.ok"), role: .cancel) {}
        } message: {
            Text(kind.text)
        }
    }
}

/// „Alle Daten löschen“: Geht es nicht (Speicher voll), bleibt der Auftrag mit seinem Zeitpunkt gemerkt und wird beim
/// nächsten Öffnen nachgeholt. Vorher scheiterte es still, und die Prüfungen mit Fotos blieben unbemerkt auf dem iPhone.
enum DataWipe {
    /// Zeitpunkt des Auftrags: Nachgeholt werden nur Prüfungen bis dahin, nie neuere.
    static let pendingKey = "spurenfrei.deletePending"

    @MainActor
    @discardableResult
    static func run(in context: ModelContext, defaults: UserDefaults = .standard, now: Date = .now,
                    temporaryStore: Bool = SpurenfreiStore.isTemporary,
                    by wipe: ((ModelContext) throws -> Void)? = nil) -> Bool {
        do {
            if let wipe { try wipe(context) } else { try Check.deleteAll(in: context) }
            if temporaryStore {
                // Nur die Notlösung im Speicher ist leer, die Datei auf dem iPhone ließ sich nicht öffnen: vormerken.
                defaults.set(now.timeIntervalSince1970, forKey: pendingKey)
            } else {
                defaults.removeObject(forKey: pendingKey)
            }
            return true
        } catch {
            context.rollback()
            defaults.set(now.timeIntervalSince1970, forKey: pendingKey)
            return false
        }
    }

    /// Beim Öffnen: einen offenen Auftrag nachholen. Klappt es wieder nicht, sagt es die App.
    @MainActor
    static func finishPending(in context: ModelContext, defaults: UserDefaults = .standard,
                              temporaryStore: Bool = SpurenfreiStore.isTemporary) {
        guard !temporaryStore, defaults.object(forKey: pendingKey) != nil else { return }
        let asked = Date(timeIntervalSince1970: defaults.double(forKey: pendingKey))
        let done: Bool = run(in: context, defaults: defaults, now: asked, temporaryStore: false) { context in
            let all: [Check] = try context.fetch(FetchDescriptor<Check>())
            for check in all where check.date <= asked {
                check.photo = nil
                context.delete(check)
            }
            try context.save()
        }
        if !done { SaveNotice.shared.show(.delete) }
    }
}
