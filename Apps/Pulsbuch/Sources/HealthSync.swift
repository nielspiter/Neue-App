import Foundation
import HealthKit
import Observation
import SwiftData
import PhotoCore

/// Reine Regeln für den Abgleich mit Apple Health, ohne HealthKit (für Tests).
enum HealthMerge {
    /// Eine Blutdruckmessung aus Apple Health.
    struct Candidate: Equatable, Sendable {
        var id: String
        var date: Date
        var systolic: Int
        var diastolic: Int
        var pulse: Int
        var utcOffset: Int?

        /// Gleiche Werte im selben Augenblick: dieselbe Messung.
        func isSame(_ upper: Int, _ lower: Int, at moment: Date) -> Bool {
            systolic == upper && diastolic == lower && abs(date.timeIntervalSince(moment)) < 1
        }
    }

    /// Schon vorhandene Messung, gegen die geprüft wird.
    struct Known: Equatable, Sendable {
        var healthID: String
        var date: Date
        var systolic: Int
        var diastolic: Int
    }

    /// Ergebnis eines Abgleichs.
    struct Plan: Equatable, Sendable {
        /// Neu zu übernehmen.
        var fresh: [Candidate] = []
        /// Kennungen, die zu einem Eintrag von Hand gehören.
        var matched: Set<String> = []
    }

    /// Von Hand eingetragen und vom Gerät gemeldet: höchstens so weit auseinander ist es dieselbe Messung.
    static let handGap: TimeInterval = 600

    static func toImport(_ candidates: [Candidate], known: [Known], ignored: Set<String>) -> [Candidate] {
        plan(candidates, known: known, ignored: ignored, matched: []).fresh
    }

    /// Was neu übernommen wird: mögliche Werte, noch nicht vorhanden, nicht vom Nutzer gelöscht und nicht schon von Hand eingetragen.
    ///
    /// - Zwei gleiche Messungen kurz nacheinander sind zwei. Ein Eintrag von Hand steht deshalb für genau eine Messung aus Apple Health,
    ///   und eine schon übernommene hält eine zweite nicht auf.
    /// - Gleiche Werte im selben Augenblick sind eine einzige: Eine andere App hat sie doppelt oder unter neuer Kennung abgelegt.
    static func plan(_ candidates: [Candidate], known: [Known], ignored: Set<String>, matched: Set<String>) -> Plan {
        let knownIDs = Set(known.map(\.healthID))
        // Steht dieselbe Messung zweimal in Apple Health und ist eine davon übernommen, gelöscht oder zugeordnet, ist die andere es auch.
        // So bleibt Gelöschtes gelöscht, auch wenn die Messung in der App vorher berichtigt wurde.
        let settled = candidates.filter { knownIDs.contains($0.id) || ignored.contains($0.id) || matched.contains($0.id) }
        let imported = known.filter { !$0.healthID.isEmpty }
        let byHand = known.filter(\.healthID.isEmpty)
        var seen = Set<String>()
        var open: [Candidate] = []
        for item in candidates {
            guard !knownIDs.contains(item.id), !ignored.contains(item.id), seen.insert(item.id).inserted else { continue }
            let pulse = item.pulse > 0 ? item.pulse : nil
            guard Insights.check(systolic: item.systolic, diastolic: item.diastolic, pulse: pulse) == .ok else { continue }
            let isTwin = imported.contains { item.isSame($0.systolic, $0.diastolic, at: $0.date) }
                || open.contains { item.isSame($0.systolic, $0.diastolic, at: $0.date) }
                || (!matched.contains(item.id) && settled.contains { item.isSame($0.systolic, $0.diastolic, at: $0.date) })
            if !isTwin { open.append(item) }
        }
        // Jeder Eintrag von Hand bekommt höchstens eine Messung. Eine früher zugeordnete geht vor, sonst fiele nun die andere weg.
        var pairs: [(hand: Int, item: Int, isOld: Bool, gap: TimeInterval)] = []
        for (hand, entry) in byHand.enumerated() {
            for (index, item) in open.enumerated() where entry.systolic == item.systolic && entry.diastolic == item.diastolic {
                let gap = abs(entry.date.timeIntervalSince(item.date))
                if gap < handGap { pairs.append((hand, index, matched.contains(item.id), gap)) }
            }
        }
        pairs.sort { $0.isOld == $1.isOld ? $0.gap < $1.gap : $0.isOld }
        var usedHands = Set<Int>()
        var result = Plan()
        for pair in pairs where !usedHands.contains(pair.hand) && !result.matched.contains(open[pair.item].id) {
            usedHands.insert(pair.hand)
            result.matched.insert(open[pair.item].id)
        }
        result.fresh = open.filter { !result.matched.contains($0.id) && !matched.contains($0.id) }
        return result
    }
}

/// Was aus Apple Health tatsächlich angekommen ist: Anzahl, erster und neuester Zeitpunkt (Uhrzeit am Ort der Messung).
struct HealthImportSummary: Equatable {
    var count: Int
    var first: Date
    var last: Date

    /// Nur übernommene Messungen der Hauptperson; `nil`, wenn keine da ist.
    init?(_ readings: [Reading]) {
        let imported = readings.filter { $0.person == Person.mainID && !$0.healthID.isEmpty }.map(\.wallDate)
        guard let first = imported.min(), let last = imported.max() else { return nil }
        count = imported.count
        self.first = first
        self.last = last
    }

    /// Ein Satz für die Einstellungen; alle Daten mit Jahr.
    func text(calendar: Calendar = TextLanguage.calendar) -> String {
        let number = TN("count.readings", count)
        let day = last.shown(date: .abbreviated, time: .omitted)
        let time = last.shown(date: .omitted, time: .shortened)
        if calendar.isDate(first, inSameDayAs: last) { return T("health.status.day", number, day, time) }
        return T("health.status", number, first.shown(date: .abbreviated, time: .omitted), day, time)
    }
}

/// Was der Abgleich gerade tut, damit die Einstellungen nicht zu früh „nichts gefunden“ sagen.
@MainActor
@Observable
final class HealthActivity {
    enum Problem { case unread, unsaved }

    fileprivate(set) var isReading = false
    /// Warum beim letzten Abgleich nichts ankam. `nil`: Er lief durch.
    fileprivate(set) var problem: Problem?
}

/// Apple Health in beide Richtungen, beides ab Werk aus und einzeln schaltbar. Alles geschieht auf dem iPhone.
///
/// - Lesen: Blutdruck (und der Puls derselben Quelle dazu) des letzten Jahres, z. B. von einem Messgerät mit eigener App.
/// - Schreiben: Messungen, die in TensiNote eingetragen wurden; Ändern und Löschen ziehen mit.
/// - Nur für die Hauptperson: Apple Health gehört dem Menschen, dem das iPhone gehört.
/// - Was TensiNote selbst geschrieben hat, wird nie zurückgelesen.
@MainActor
enum HealthSync {
    static let readKey = "pulsbuch.health.read"
    static let writeKey = "pulsbuch.health.write"
    /// Gelöschte übernommene Messungen, damit sie nicht wiederkommen.
    static let ignoredKey = "pulsbuch.health.ignored"
    /// Messungen aus Apple Health, die schon von Hand eingetragen waren. Sie kommen auch dann nicht wieder, wenn der Eintrag später
    /// berichtigt oder gelöscht wird.
    static let matchedKey = "pulsbuch.health.matched"

    private static let store = HKHealthStore()
    static let activity = HealthActivity()
    static let outbox = HealthOutbox()
    private static var importing: Task<Int, Never>?

    static var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }
    static var reads: Bool { UserDefaults.standard.bool(forKey: readKey) }
    static var writes: Bool { UserDefaults.standard.bool(forKey: writeKey) }

    private static let systolicType = HKQuantityType(.bloodPressureSystolic)
    private static let diastolicType = HKQuantityType(.bloodPressureDiastolic)
    private static let pulseType = HKQuantityType(.heartRate)
    private static let pressureType = HKCorrelationType(.bloodPressure)
    private static var beats: HKUnit { HKUnit.count().unitDivided(by: .minute()) }
    private static var parts: [HKSampleType] { [systolicType, diastolicType, pulseType] }

    /// Fragt die Lese-Erlaubnis ab. Apple verrät nicht, ob sie erteilt wurde.
    static func askToRead() async -> Bool {
        guard isAvailable else { return false }
        do {
            try await store.requestAuthorization(toShare: [], read: Set(parts.map { $0 as HKObjectType }))
            return true
        } catch {
            return false
        }
    }

    /// Fragt die Schreib-Erlaubnis ab und sagt, ob Blutdruck geschrieben werden darf.
    static func askToWrite() async -> Bool {
        guard isAvailable else { return false }
        do {
            try await store.requestAuthorization(toShare: Set(parts), read: [])
        } catch {
            return false
        }
        return mayWrite
    }

    /// Darf TensiNote Blutdruck ablegen? Das lässt sich in Apple Health jederzeit ändern.
    static var mayWrite: Bool {
        isAvailable && store.authorizationStatus(for: systolicType) == .sharingAuthorized
            && store.authorizationStatus(for: diastolicType) == .sharingAuthorized
    }

    // MARK: Lesen

    /// Übernimmt neue Messungen. Gibt die Anzahl zurück.
    /// - Parameter waits: Läuft schon ein Abgleich, wartet dieser und liest danach selbst: Der laufende kann vor der Erlaubnis begonnen
    ///   haben. Gezählt wird, was beide übernommen haben. Sonst geschieht dann nichts.
    @discardableResult
    static func importNew(into context: ModelContext, waits: Bool = false) async -> Int {
        guard reads, isAvailable, waits || importing == nil else { return 0 }
        var earlier = 0
        while let running = importing { earlier += await running.value }
        let own = Task { () -> Int in
            let count = await readNew(into: context, now: .now)
            // Vor dem Ende, damit Wartende hier nie einen fertigen Abgleich vorfinden.
            importing = nil
            activity.isReading = false
            return count
        }
        importing = own
        activity.isReading = true
        return earlier + (await own.value)
    }

    private static func readNew(into context: ModelContext, now: Date) async -> Int {
        guard reads, isAvailable else { return 0 }
        activity.problem = nil
        let since = Calendar.current.date(byAdding: .year, value: -1, to: now) ?? now
        guard let samples = await readPressure(since: since, until: now) else {
            activity.problem = .unread
            return 0
        }
        // Während des Lesens ausgeschaltet oder alles gelöscht: nichts mehr anlegen.
        guard reads, !samples.isEmpty else { return 0 }
        // Erst Bekanntes aussortieren, dann nur zu neuen Messungen den Puls suchen: Sonst wären es bei jedem Öffnen Hunderte Abfragen.
        let fresh = Set(plan(samples.map(\.candidate), in: context).fresh.map(\.id))
        var candidates = samples.map(\.candidate)
        for (index, sample) in samples.enumerated() where fresh.contains(sample.candidate.id) {
            candidates[index].pulse = await pulse(near: sample.pair)
        }
        guard reads else { return 0 }
        return merge(candidates, into: context)
    }

    private static func plan(_ candidates: [HealthMerge.Candidate], in context: ModelContext, defaults: UserDefaults = .standard) -> HealthMerge.Plan {
        let main = Person.mainID
        let stored = (try? context.fetch(FetchDescriptor<Reading>(predicate: #Predicate<Reading> { $0.person == main }))) ?? []
        let known = stored.map { HealthMerge.Known(healthID: $0.healthID, date: $0.date, systolic: $0.systolic, diastolic: $0.diastolic) }
        return HealthMerge.plan(candidates, known: known, ignored: Set(defaults.stringArray(forKey: ignoredKey) ?? []),
                                matched: Set(defaults.stringArray(forKey: matchedKey) ?? []))
    }

    /// Legt an, was neu ist, und merkt sich, was schon von Hand eingetragen war. Gibt die Anzahl zurück.
    static func merge(_ candidates: [HealthMerge.Candidate], into context: ModelContext, defaults: UserDefaults = .standard,
                      commit: ReadingStore.Commit = ReadingStore.commit) -> Int {
        let found = plan(candidates, in: context, defaults: defaults)
        for item in found.fresh {
            context.insert(Reading(date: item.date, systolic: item.systolic, diastolic: item.diastolic, pulse: item.pulse,
                                   utcOffset: item.utcOffset, healthID: item.id))
        }
        if !found.fresh.isEmpty {
            do {
                try commit(context)
            } catch {
                context.rollback()
                activity.problem = .unsaved
                return 0
            }
        }
        let old = Set(defaults.stringArray(forKey: matchedKey) ?? [])
        if !found.matched.isSubset(of: old) { defaults.set(old.union(found.matched).sorted(), forKey: matchedKey) }
        return found.fresh.count
    }

    /// Merkt sich eine gelöschte übernommene Messung.
    static func ignore(_ healthID: String, defaults: UserDefaults = .standard) {
        guard !healthID.isEmpty else { return }
        var ids = defaults.stringArray(forKey: ignoredKey) ?? []
        ids.append(healthID)
        defaults.set(ids, forKey: ignoredKey)
    }

    /// Die gelöschte Messung wurde zurückgeholt.
    static func unignore(_ healthID: String, defaults: UserDefaults = .standard) {
        guard !healthID.isEmpty else { return }
        let ids = defaults.stringArray(forKey: ignoredKey) ?? []
        defaults.set(ids.filter { $0 != healthID }, forKey: ignoredKey)
    }

    /// Eine Messung aus Apple Health, noch ohne Puls, mit ihrem Eintrag dort.
    private struct Sample {
        let candidate: HealthMerge.Candidate
        let pair: HKCorrelation
    }

    /// `nil`: Apple Health hat nicht geantwortet.
    private static func readPressure(since: Date, until: Date) async -> [Sample]? {
        let period = HKQuery.predicateForSamples(withStart: since, end: until, options: .strictStartDate)
        guard let samples = await query(pressureType, predicate: period, limit: 2000) else { return nil }
        var result: [Sample] = []
        for sample in samples {
            guard let pair = sample as? HKCorrelation, pair.sourceRevision.source != HKSource.default(),
                  let upper = pair.objects(for: systolicType).first as? HKQuantitySample,
                  let lower = pair.objects(for: diastolicType).first as? HKQuantitySample else { continue }
            let unit = HKUnit.millimeterOfMercury()
            let zone = (pair.metadata?[HKMetadataKeyTimeZone] as? String).flatMap(TimeZone.init(identifier:))
            result.append(Sample(candidate: HealthMerge.Candidate(
                id: pair.uuid.uuidString, date: pair.startDate,
                systolic: Int(upper.quantity.doubleValue(for: unit).rounded()),
                diastolic: Int(lower.quantity.doubleValue(for: unit).rounded()),
                pulse: 0, utcOffset: zone?.secondsFromGMT(for: pair.startDate)), pair: pair))
        }
        return result
    }

    /// Puls desselben Geräts bis zwei Minuten vor oder nach der Messung, sonst 0.
    private static func pulse(near pair: HKCorrelation) async -> Int {
        let time = HKQuery.predicateForSamples(withStart: pair.startDate.addingTimeInterval(-120),
                                               end: pair.startDate.addingTimeInterval(120), options: [])
        let source = HKQuery.predicateForObjects(from: pair.sourceRevision.source)
        let both = NSCompoundPredicate(andPredicateWithSubpredicates: [time, source])
        guard let sample = await query(pulseType, predicate: both, limit: 1)?.first as? HKQuantitySample else { return 0 }
        let value = Int(sample.quantity.doubleValue(for: beats).rounded())
        return Insights.pulseRange.contains(value) ? value : 0
    }

    private static func query(_ type: HKSampleType, predicate: NSPredicate, limit: Int) async -> [HKSample]? {
        await withCheckedContinuation { (continuation: CheckedContinuation<[HKSample]?, Never>) in
            let newestFirst = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
            let query = HKSampleQuery(sampleType: type, predicate: predicate, limit: limit, sortDescriptors: [newestFirst]) { @Sendable _, samples, _ in
                continuation.resume(returning: samples)
            }
            store.execute(query)
        }
    }

    // MARK: Schreiben

    /// Was in Apple Health landen soll (unabhängig vom Datenbank-Objekt, das inzwischen gelöscht sein kann).
    struct Export: Equatable, Sendable {
        var id: String
        var date: Date
        var systolic: Int
        var diastolic: Int
        var pulse: Int
    }

    /// Nach dem Speichern, Löschen oder Zurückholen: gleicht diese eine Messung mit Apple Health ab.
    static func push(_ exportID: String, from context: ModelContext) {
        guard !exportID.isEmpty else { return }
        outbox.add(exportID)
        Task { await flush(from: context) }
    }

    /// Schickt alles, was noch aussteht, auch von früher.
    static func flush(from context: ModelContext) async {
        guard isAvailable else { return }
        await outbox.run(current: { try stored($0, in: context) }, send: { await send($0, $1) })
    }

    /// Der gespeicherte Stand einer Messung. `nil`: Es gibt sie nicht mehr.
    static func stored(_ exportID: String, in context: ModelContext) throws -> Export? {
        var request = FetchDescriptor<Reading>(predicate: #Predicate<Reading> { $0.exportID == exportID })
        request.fetchLimit = 1
        return try context.fetch(request).first.map {
            Export(id: exportID, date: $0.date, systolic: $0.systolic, diastolic: $0.diastolic, pulse: $0.pulse)
        }
    }

    private static func send(_ id: String, _ item: Export?) async -> Bool {
        // Ablegen inzwischen ausgeschaltet: Es bleibt, was in Apple Health steht.
        if item != nil, !writes { return true }
        guard mayWrite else { return false }
        do {
            // Eine frühere Fassung zuerst weg, sonst stünden beide dort.
            try await remove(id)
            if let item { try await write(item) }
            return true
        } catch {
            return false
        }
    }

    private static func write(_ item: Export) async throws {
        let mark: [String: Any] = [HKMetadataKeyExternalUUID: item.id, HKMetadataKeyWasUserEntered: true]
        let mmHg = HKUnit.millimeterOfMercury()
        let upper = HKQuantitySample(type: systolicType, quantity: HKQuantity(unit: mmHg, doubleValue: Double(item.systolic)),
                                     start: item.date, end: item.date, metadata: mark)
        let lower = HKQuantitySample(type: diastolicType, quantity: HKQuantity(unit: mmHg, doubleValue: Double(item.diastolic)),
                                     start: item.date, end: item.date, metadata: mark)
        let pair = HKCorrelation(type: pressureType, start: item.date, end: item.date, objects: [upper, lower], metadata: mark)
        try await store.save(pair)
        // Der Puls ist einzeln erlaubt. Fehlt die Erlaubnis, bleibt es beim Blutdruck.
        guard item.pulse > 0, mayWritePulse else { return }
        let pulse = HKQuantitySample(type: pulseType, quantity: HKQuantity(unit: beats, doubleValue: Double(item.pulse)),
                                     start: item.date, end: item.date, metadata: mark)
        try await store.save(pulse)
    }

    private static var mayWritePulse: Bool { store.authorizationStatus(for: pulseType) == .sharingAuthorized }

    /// Nimmt eine Messung, die TensiNote abgelegt hat, wieder aus Apple Health.
    private static func remove(_ exportID: String) async throws {
        let own = HKQuery.predicateForObjects(withMetadataKey: HKMetadataKeyExternalUUID, allowedValues: [exportID])
        // Paar und Einzelwerte sind für Apple Health getrennte Einträge.
        var types: [HKObjectType] = [pressureType, systolicType, diastolicType]
        if mayWritePulse { types.append(pulseType) }
        for type in types {
            do {
                _ = try await store.deleteObjects(of: type, predicate: own)
            } catch let error as HKError where error.code == .errorNoData {
                // Dort lag nichts: schon erledigt.
            }
        }
    }
}
