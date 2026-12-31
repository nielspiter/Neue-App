import Foundation
import PhotoCore

/// „Alle Daten löschen“: Buchungen, Fotos, Dateien zum Teilen, der Stand für das Widget, jede Einstellung und die geplanten Erinnerungen an Kündigungsfristen.
/// Es bleiben nur die zufällige Kennung im Schlüsselbund und die Erinnerung an einen laufenden Gratis-Test (`core.trial`);
/// beide nennt der Text der Rückfrage. Den Stand der Einrichtung und die Zustimmung löscht `CoreServices.resetOnboarding()`.
enum DataEraser {
    static let keys = [MRPrivacy.hideKey, MRPrivacy.lockKey, NoticeReminders.onKey, MRAppearance.key, MRLanguage.key, LookVariant.storageKey,
                       "core.positiveMoments", "core.reviewAskedVersion", "core.firstOfferShown"]

    @MainActor
    static func erase(_ store: BudgetStore, values: UserDefaults = .standard) {
        store.eraseAll()
        ExportFile.clear()
        WidgetSync.clear()
        for key in keys { values.removeObject(forKey: key) }
    }

    /// Nach dem Löschen gibt es keine Verträge mehr: Alles Geplante der App verschwindet.
    @MainActor
    static func cancelNotices(_ store: BudgetStore, center: NoticeCenter = SystemNoticeCenter()) async {
        await NoticeReminders.refresh(store, center: center)
    }
}
