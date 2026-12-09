import Foundation
import SwiftData

/// WW-0192 (Bewertung 11:07, 5b Nr. 2; Messlatte Nr. 40, F8): Nach „Sicherung einlesen“ legt `StackBackup.read` die Teile in
/// einem eigenen Hintergrund-Kontext an. Unter iOS 17 bemerkt die `@Query` des Stapels solche Änderungen nicht immer;
/// die Teile erschienen dann erst nach einem Neustart. Darum meldet das Einlesen, wenn es etwas angelegt hat, und nur die
/// Abfrage von Stapel und Einnahmen wird neu gestellt (anderer Zähler → andere Abfrage → frisch gelesen). Die Ansichten
/// selbst bleiben stehen: kein `.id`-Neuaufbau, denn der verlor offene Teile, Eingaben, Filter und Scroll-Stelle
/// (WW-0159, von WW-0161 zurückgenommen).
enum StackReload {
    static let notification = Notification.Name("wiederwert.stack.reload")

    /// Neu laden nur, wenn wirklich Teile dazugekommen sind (auch bei Teilerfolg); sonst bleibt die Ansicht, wie sie ist.
    static func needed(added: Int) -> Bool { added > 0 }

    static func postIfNeeded(added: Int, center: NotificationCenter = .default) {
        guard needed(added: added) else { return }
        center.post(name: notification, object: nil)
    }

    /// Obergrenze der Abfrage: praktisch unbegrenzt, aber je Zähler verschieden, damit SwiftData die Abfrage als neu sieht.
    static func fetchLimit(token: Int) -> Int { 1_000_000 - abs(token % 1_000) }

    /// Abfrage aller Teile nach Anlage-Zeit (wie bisher die feste `@Query`), abhängig vom Zähler.
    static func descriptor(token: Int, newestFirst: Bool) -> FetchDescriptor<ClosetItem> {
        var descriptor = FetchDescriptor<ClosetItem>(sortBy: [SortDescriptor(\.createdAt, order: newestFirst ? .reverse : .forward)])
        descriptor.fetchLimit = fetchLimit(token: token)
        return descriptor
    }
}
