import SwiftData
import SwiftUI
import UIKit
import UserNotifications
import PhotoCore

/// Sichern mit Rückmeldung: Geht es nicht (etwa voller Speicher), erfährt es der Nutzer, statt dass die Änderung still verschwindet.
@MainActor
enum Speicher {
    private static var isReporting = false

    @discardableResult
    static func sichern(_ context: ModelContext) -> Bool { sichern({ try context.save() }, melden: { showFailure() }) }

    @discardableResult
    static func sichern(_ save: () throws -> Void, melden: () -> Void) -> Bool {
        do {
            try save()
            return true
        } catch {
            melden()
            return false
        }
    }

    /// Über dem, was gerade offen ist. Kurz warten, weil sich oft gleichzeitig ein Blatt schließt.
    private static func showFailure() {
        guard !isReporting else { return }
        isReporting = true
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(700))
            isReporting = false
            let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first { $0.activationState == .foregroundActive }
            var top = scene?.windows.first(where: \.isKeyWindow)?.rootViewController
            while let next = top?.presentedViewController, !next.isBeingDismissed { top = next }
            let alert = UIAlertController(title: T("save.failed"), message: T("save.failed.d"), preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: coreText("common.ok"), style: .default))
            top?.present(alert, animated: true)
        }
    }
}

/// Ein fertiger Vorschlag, den der Nutzer noch nicht bestätigt hat. Er liegt schon gesichert als Raum da, bevor er zählt: Wird die App
/// beendet, steht er danach unter „Räume“. Nur „Verwerfen“ und ein bestätigtes „Neues Foto“ löschen ihn.
@MainActor
@Observable
final class VorschlagEntwurf {
    private(set) var room: SavedRoom?

    /// Sichert einen neuen Vorschlag oder ersetzt ihn nach einer Korrektur. `false`: nicht gesichert, dann zählt er auch nicht.
    func keep(_ proposal: InteriorProposal, request: ScanRequest, in context: ModelContext) -> Bool {
        let others = ((try? context.fetch(FetchDescriptor<SavedRoom>())) ?? []).filter { $0.id != room?.id }
        let name = RaumName.free(RoomKind.title(proposal.room.kind), taken: others.map(\.name))
        if let room {
            room.proposal = proposal
            room.name = name
        } else {
            let new = SavedRoom(name: name, tool: request.tool, style: request.style, budget: request.budget,
                                photo: request.photo.flatMap { PhotoData.jpeg($0) }, proposal: proposal)
            new.layoutData = request.layoutData
            context.insert(new)
            room = new
        }
        return Speicher.sichern(context)
    }

    /// Das Foto kennt erst die Ergebnisseite.
    func add(photo: UIImage, in context: ModelContext) {
        guard let room, room.photo == nil else { return }
        room.photo = PhotoData.jpeg(photo)
        Speicher.sichern(context)
    }

    /// „Sichern“: Farbprobe dazu, ab jetzt ein gewöhnlicher Raum. `nil`, wenn das Speichern nicht ging; dann bleibt die Seite offen.
    func finish(paint: PaintDraft?, preview: UIImage?, adds: Bool = false, in context: ModelContext) -> SavedRoom? {
        guard let room else { return nil }
        if let paint { room.applyPaint(paint, preview: preview.flatMap { PhotoData.jpeg($0) }, adds: adds) }
        guard Speicher.sichern(context) else { return nil }
        self.room = nil
        return room
    }

    func discard(in context: ModelContext) {
        guard let room else { return }
        self.room = nil
        context.delete(room)
        Speicher.sichern(context)
    }

    /// Ansicht zu, ohne dass verworfen wurde: Der Raum bleibt.
    func release() { room = nil }
}

/// „Alle Daten löschen“ an einer Stelle. Es bleiben bewusst: Zahl der genutzten Gratisvorschläge und zufällige Gerätekennung
/// (Schlüsselbund, gegen Missbrauch), Abo und die geplante Erinnerung an das Ende des Gratis-Tests. Die Rückfrage sagt das.
@MainActor
enum AllesLoeschen {
    static let keys = [ProposalView.stripKey, EinstiegView.storageKey, "core.positiveMoments", "core.reviewAskedVersion", "core.firstOfferShown",
                       LookVariant.storageKey]

    @discardableResult
    static func run(context: ModelContext, badges: BadgeStore, core: CoreServices) -> Bool {
        for room in (try? context.fetch(FetchDescriptor<SavedRoom>())) ?? [] { context.delete(room) }
        guard Speicher.sichern(context) else {
            context.rollback()
            return false
        }
        SchrittPapierkorb.shared.clear()
        badges.reset()
        PhotoCache.clear()
        for key in keys { UserDefaults.standard.removeObject(forKey: key) }
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        core.resetOnboarding()
        AppLanguage.select("")
        return true
    }
}
