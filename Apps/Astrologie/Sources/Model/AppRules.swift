import Foundation
import SwiftData
import PhotoCore
import Security
import UserNotifications

/// Altersgrenze 16 (SOLL P10): geprüft am eingegebenen Geburtsdatum.
enum AgeRule {
    static let minimum = 16
    /// Vergleicht Kalendertage, nicht Uhrzeiten: Am 16. Geburtstag gilt es ab Mitternacht.
    static func isOldEnough(day: Date, now: Date = .now, calendar: Calendar = .gregorianHere) -> Bool {
        let born = calendar.dateComponents([.year, .month, .day], from: day), today = calendar.dateComponents([.year, .month, .day], from: now)
        guard let y = born.year, let m = born.month, let d = born.day, let ty = today.year, let tm = today.month, let td = today.day else { return false }
        return ty - y - ((tm, td) < (m, d) ? 1 : 0) >= minimum
    }
}

/// Startseite der App: „Heute“, im Profil änderbar.
enum StartPage {
    static let key = "aspekta.startPage"
    static let options = ["today", "chart", "diary", "sky"]
    static func current(defaults: UserDefaults = .standard) -> String {
        let saved = defaults.string(forKey: key) ?? "today"
        return options.contains(saved) ? saved : "today"
    }
}

/// Tägliche Mitteilung mit dem echten Tagessatz: Die nächsten Tage werden einzeln geplant, weil jeder Tag einen eigenen Satz hat.
enum DailyReminder {
    static let enabledKey = "aspekta.reminder", hourKey = "aspekta.reminderHour"
    static let days = 30

    struct Note: Equatable {
        let id: String
        let date: Date
        let title: String
        let body: String
    }

    static func ids() -> [String] { (0..<days).map { "aspekta.day.\($0)" } + ["aspekta.daily"] }

    /// Welche Mitteilungen kommen (nur Zukunft). Der Text ist derselbe, den „Heute“ an diesem Tag zeigt.
    static func plan(birth: BirthData, hour: Int, from now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Note] {
        let natal = NatalChart(birth: birth).reliable
        return (0..<days).compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: now),
                  let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day), date > now else { return nil }
            let reading = DailyReading(natal: natal, date: date, calendar: calendar)
            let body = T(reading.headlineKey) + "\n" + TransitText.because(reading)
            return Note(id: "aspekta.day.\(offset)", date: date, title: T("reminder.title"), body: body)
        }
    }

    enum State: Equatable {
        case off
        /// Eingeschaltet, aber iOS lässt keine Mitteilungen zu.
        case blocked
        case planned(next: Date)
    }

    /// Plant neu (nach dem Einschalten, bei jedem Öffnen, nach Änderung von Uhrzeit, Sprache oder Geburtsdaten) und sagt, was wirklich gilt.
    static func refresh(birth: BirthData?, defaults: UserDefaults = .standard) async -> State {
        Reminders.cancel(ids())
        guard defaults.bool(forKey: enabledKey), let birth else { return .off }
        guard await Reminders.isAuthorized() else { return .blocked }
        let hour = defaults.object(forKey: hourKey) as? Int ?? 8
        for note in plan(birth: birth, hour: hour) {
            await Reminders.scheduleOnce(id: note.id, at: note.date, title: note.title, body: note.body)
        }
        // Während des Planens abgeschaltet? Dann bleibt nichts zurück.
        guard defaults.bool(forKey: enabledKey) else { Reminders.cancel(ids()); return .off }
        let known = Set(ids())
        let pending = await UNUserNotificationCenter.current().pendingNotificationRequests()
        let next = pending.filter { known.contains($0.identifier) }
            .compactMap { ($0.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate() }
            .min()
        guard let next else { return .blocked }
        return .planned(next: next)
    }
}

/// „Alle Daten löschen“: alles, was Aspekta auf dem iPhone abgelegt hat. Die Sprache bleibt (Einstellung, keine Angabe zur Person).
enum AppData {
    /// `false`: Es ließ sich nicht löschen. Dann ist alles noch da, und die App sagt es (`SaveNotice`). `write` nur für Tests.
    @discardableResult
    @MainActor static func wipe(context: ModelContext, defaults: UserDefaults = .standard,
                                by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        do {
            for entry in try context.fetch(FetchDescriptor<DiaryEntry>()) { context.delete(entry) }
            for person in try context.fetch(FetchDescriptor<Companion>()) { context.delete(person) }
            if let write { try write(context) } else { try context.save() }
        } catch {
            context.rollback()
            SaveNotice.shared.isShown = true
            return false
        }
        Reminders.cancel(DailyReminder.ids())
        for key in SkyPlace.keys + [BirthStore.key, DailyReminder.enabledKey, DailyReminder.hourKey,
                    StartPage.key, HouseChoice.key, LookVariant.storageKey] {
            defaults.removeObject(forKey: key)
        }
        DiaryExport.removeFile()
        Thumbnails.clear()
        AnalysisCache.clear()
        forgetDeviceID()
        return true
    }

    /// Die zufällige Geräte-Kennung des Kerns (`DeviceID`) liegt im Schlüsselbund und überlebt dort sogar das Löschen der App.
    /// Beim nächsten Auswerten entsteht eine neue. Der Zähler der Gratis-Auswertungen bleibt; das steht in der Rückfrage.
    static let deviceIDQuery: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: Bundle.main.bundleIdentifier ?? "photocore",
        kSecAttrAccount as String: "device-id"
    ]

    @discardableResult
    static func forgetDeviceID() -> OSStatus { SecItemDelete(deviceIDQuery as CFDictionary) }
}

/// Häuser-System (SOLL P1): Placidus oder ganze Zeichen.
enum HouseChoice {
    static let key = "aspekta.houses"
    static func current(defaults: UserDefaults = .standard) -> Ephemeris.HouseSystem {
        defaults.string(forKey: key).flatMap(Ephemeris.HouseSystem.init(rawValue:)) ?? .placidus
    }
}

/// Tagebuch als Tabelle (CSV), ohne Fotos. Die Datei liegt nur, bis sie geteilt ist; beim nächsten Start wird sie gelöscht.
enum DiaryExport {
    static var url: URL { FileManager.default.temporaryDirectory.appendingPathComponent("aspekta-tagebuch.csv") }

    static func field(_ text: String) -> String {
        // Führende Rechenzeichen entschärfen, damit eine Tabellen-App daraus keine Formel macht.
        let safe = text.first.map { "=+-@".contains($0) } == true ? "'" + text : text
        return "\"" + safe.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    static func text(_ entries: [DiaryEntry], birth: BirthData?) -> String {
        let formatter = ISO8601DateFormatter()
        var lines = ["date;mood;text;keywords;photo_sentence;transits;photo;fits"]
        for e in entries {
            formatter.timeZone = e.zone
            lines.append([field(formatter.string(from: e.createdAt)), String(e.mood), field(e.text), field(e.keywords.joined(separator: ", ")),
                          field(e.reflection), field(DiaryStore.transitKeys(of: e, birth: birth).joined(separator: " ")), e.photo == nil ? "0" : "1", e.fits.map { $0 ? "1" : "0" } ?? ""].joined(separator: ";"))
        }
        return lines.joined(separator: "\n") + "\n"
    }

    static func write(_ entries: [DiaryEntry], birth: BirthData?) -> URL? {
        do {
            // BOM: Excel erkennt so die Umlaute.
            try ("\u{FEFF}" + TableRegion.adapted(text(entries, birth: birth))).write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }

    static func removeFile() { try? FileManager.default.removeItem(at: url) }
}

/// Datum und Uhrzeit immer in der Sprache der App (nicht des iPhones) und in der Zeitzone des gemeinten Orts.
enum DateText {
    /// Jede Datumsanzeige läuft hier durch: immer gregorianisch. Ohne Vorgabe nimmt iOS den Kalender des iPhones, und bei Region
    /// Saudi-Arabien stünde ein islamisches Datum da.
    static func styled(_ style: Date.FormatStyle, zone: TimeZone = .current) -> Date.FormatStyle {
        var style = style.locale(AspektaLanguage.locale)
        style.calendar = TextLanguage.calendar
        style.timeZone = zone
        return style
    }

    static func time(_ date: Date, zone: TimeZone = .current) -> String {
        date.formatted(styled(Date.FormatStyle(date: .omitted, time: .shortened), zone: zone))
    }

    /// „14:05“, oder „Sa 00:41“, wenn es nicht am selben Tag ist wie `reference`.
    static func nearTime(_ date: Date, reference: Date, zone: TimeZone) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let text = time(date, zone: zone)
        if calendar.isDate(date, inSameDayAs: reference) { return text }
        return date.formatted(styled(Date.FormatStyle().weekday(.abbreviated), zone: zone)) + " " + text
    }

    static func day(_ date: Date, zone: TimeZone = .current) -> String {
        date.formatted(styled(Date.FormatStyle().weekday(.wide).day().month(.wide), zone: zone))
    }

    /// „Di., 22. Dezember“, für große Schrift.
    static func dayShort(_ date: Date) -> String {
        date.formatted(styled(Date.FormatStyle().weekday(.abbreviated).day().month(.wide)))
    }

    /// „Mo., 21.“, in der Tagesliste unter der Monatsüberschrift.
    static func weekday(_ date: Date) -> String {
        date.formatted(styled(Date.FormatStyle().weekday(.abbreviated).day()))
    }

    /// „22. Dezember“, Tag und Monat bleiben in einer Zeile.
    static func dayMonth(_ date: Date) -> String {
        date.formatted(styled(Date.FormatStyle().day().month(.wide))).replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// Geburtsjahr am Geburtsort.
    static func year(_ birth: BirthData) -> String {
        String(Calendar.gregorian(in: TimeZone(identifier: birth.timeZoneID) ?? .gmt).component(.year, from: birth.instant))
    }

    /// „20. September 1992, 16:40, Wien“, nur so genau wie eingegeben.
    static func birth(_ birth: BirthData) -> String {
        let zone = TimeZone(identifier: birth.timeZoneID) ?? .gmt
        return [long(birth.instant, withTime: false, zone: zone), birth.timeKnown ? time(birth.instant, zone: zone) : "", birth.placeName]
            .filter { !$0.isEmpty }.joined(separator: ", ")
    }

    static func shortDay(_ date: Date) -> String {
        date.formatted(styled(Date.FormatStyle().day().month(.abbreviated)))
    }

    static func month(_ date: Date) -> String {
        date.formatted(styled(Date.FormatStyle().month(.wide).year()))
    }

    static func long(_ date: Date, withTime: Bool, zone: TimeZone) -> String {
        date.formatted(styled(Date.FormatStyle(date: .long, time: withTime ? .shortened : .omitted), zone: zone))
    }

    /// Dauer eines Transits: „3. Apr. bis 15. Juni“; unter drei Tagen mit Wochentag und Uhrzeit, über den Jahreswechsel mit Jahr.
    static func window(_ interval: DateInterval) -> String {
        let short = interval.duration < 3 * 86_400
        let calendar = TextLanguage.calendar
        let sameYear = calendar.component(.year, from: interval.start) == calendar.component(.year, from: interval.end)
        func text(_ d: Date) -> String {
            if short { return nearTime(d, reference: .distantPast, zone: .current) }
            return sameYear ? shortDay(d) : d.formatted(styled(Date.FormatStyle().day().month(.abbreviated).year()))
        }
        return T("today.window", text(interval.start), text(interval.end))
    }
}
