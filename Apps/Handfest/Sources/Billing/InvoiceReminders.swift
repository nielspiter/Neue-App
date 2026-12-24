import Foundation
import PhotoCore

/// Mitteilung am Fälligkeitstag offener, gesendeter Rechnungen (Abgleich mit 46 Videos, Verbesserung Nr. 7).
/// Lokal geplant über den Kern-Baustein `DueReminders`; der Text nennt nur die Rechnungsnummer, keinen Betrag und keinen
/// Kundennamen (Sperrbildschirm). Abschaltbar in „Mehr“, standardmäßig aus.
enum InvoiceReminders {
    static let settingKey = "handfest.dueReminders"
    static let group = "handfest.invoices"

    static var isOn: Bool { UserDefaults.standard.bool(forKey: settingKey) }

    static func items(from documents: [BillingDocument]) -> [DueItem] {
        documents
            // Storniert ist erledigt: weder die aufgehobene Rechnung noch die Stornorechnung selbst wird angemahnt.
            .filter { $0.kind.isInvoice && $0.sentAt != nil && $0.totals.dueCents > 0
                && $0.cancelledByNumber == nil && $0.cancelsNumber == nil }
            .compactMap { doc in
                doc.dueDate.map { DueItem(id: doc.id.uuidString, date: Day.noon($0), text: T("due.notice", doc.number)) }
            }
    }

    /// Alles, wovon die Mitteilungen abhängen: Fälligkeit, Versand, offener Betrag, Storno und die Sprache des Textes.
    static func signature(_ documents: [BillingDocument], language: String) -> String {
        language + items(from: documents).map { "\($0.id)\($0.date.timeIntervalSince1970)\($0.text)" }.joined()
    }

    /// Plant alle Mitteilungen neu (oder löscht sie, wenn ausgeschaltet).
    static func refresh(_ documents: [BillingDocument]) async {
        if isOn {
            await DueReminders.schedule(items(from: documents), group: group, title: T("due.title"), leadDays: 0, hour: 9)
        } else {
            await DueReminders.cancelAll(group: group)
        }
    }
}
