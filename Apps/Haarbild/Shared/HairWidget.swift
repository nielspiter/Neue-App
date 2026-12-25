import Foundation
import PhotoCoreShared

/// Was App und Startbildschirm-Widget teilen: Termin des nächsten Checks und die Routine von heute.
/// Liegt nur in der App-Gruppe auf dem iPhone, keine Fotos, keine Einschätzungen, wird nirgends hin gesendet.
/// Diese Datei gehört zu beiden Zielen (App und Widget).
enum HairWidget {
    static let appGroup = "group.com.nielspiter.haarbild"
    static let kind = "HaarbildNextCheck"
    static var store: SharedSnapshot { SharedSnapshot(appGroup: appGroup) }

    /// Sprachwahl der App ("" = wie das iPhone), damit das Widget dieselbe Sprache spricht. Schreibt nur bei Änderung.
    static func shareLanguage(_ code: String) {
        guard (store.string(Key.language) ?? "") != code else { return }
        store.update { $0.set(code, for: Key.language) }
    }

    enum Key {
        static let nextCheck = "hair.nextCheck"
        static let routineDone = "hair.routineDone"
        static let routineTotal = "hair.routineTotal"
        static let language = "hair.language"
    }
}

struct HairWidgetValues: Equatable {
    var nextCheck: Date
    /// Heute abgehakte Routine-Schritte (gilt nur für den Tag, an dem die App sie geschrieben hat).
    var routineDone: Int
    var routineTotal: Int

    /// Ganze Tage bis zum nächsten Check; 0 oder weniger = heute fällig.
    func daysLeft(now: Date = Date(), calendar: Calendar = .current) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: nextCheck)).day ?? 0
    }

    func write(to store: SharedSnapshot) {
        store.update { s in
            s.set(nextCheck, for: HairWidget.Key.nextCheck)
            s.set(routineDone, for: HairWidget.Key.routineDone)
            s.set(routineTotal, for: HairWidget.Key.routineTotal)
        }
    }

    /// Nach „Alle Daten löschen“: Das Widget zeigt wieder „Haarbild einrichten“.
    static func clear(_ store: SharedSnapshot) {
        store.update { s in
            s.set(Date?.none, for: HairWidget.Key.nextCheck)
            s.set(Int?.none, for: HairWidget.Key.routineDone)
            s.set(Int?.none, for: HairWidget.Key.routineTotal)
        }
    }

    /// `nil`, solange die App noch keinen Plan geschrieben hat. Abgehakte Schritte von gestern zählen heute nicht.
    static func read(from store: SharedSnapshot, now: Date = Date(), calendar: Calendar = .current) -> HairWidgetValues? {
        guard let next = store.date(HairWidget.Key.nextCheck) else { return nil }
        let done = store.isFromToday(now: now, calendar: calendar) ? (store.int(HairWidget.Key.routineDone) ?? 0) : 0
        return HairWidgetValues(nextCheck: next, routineDone: done, routineTotal: store.int(HairWidget.Key.routineTotal) ?? 0)
    }
}
