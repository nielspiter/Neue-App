import Foundation
import HealthKit

/// Puls einer Einheit, wie Apple Health ihn hat: Schnitt und Höchstwert. Lapio zeigt nur die beiden Zahlen, deutet sie nicht und speichert sie nicht.
struct Pulse: Equatable, Sendable {
    let average: Int
    let highest: Int

    /// nil, wenn Health keine brauchbaren Werte nennt.
    init?(average: Double, highest: Double) {
        guard average.isFinite, highest.isFinite, average >= 1, highest >= average, highest < 1000 else { return nil }
        self.average = Int(average.rounded())
        self.highest = Int(highest.rounded())
    }

    var text: String { T("sum.pulse", average, highest) }
}

/// Woher die Werte kommen. In der App Apple Health, in Tests eine Attrappe.
protocol PulseSource: Sendable {
    /// Hat iOS die Frage, ob Lapio den Puls lesen darf, noch nie gestellt?
    func mustAsk() async -> Bool
    func ask() async
    func values(of place: PulseLink.Place) async -> (average: Double, highest: Double)?
}

enum PulseLink {
    /// Wo in Apple Health der Puls einer Einheit steht: bei einem übernommenen Training oder in einem Zeitraum.
    enum Place: Equatable, Sendable {
        case workout(UUID)
        case span(DateInterval)
    }

    enum State: Equatable {
        case nothing
        /// iOS hat noch nicht nach dem Puls gefragt, etwa weil „Apple Health“ schon vor dieser Fassung eingeschaltet war: Dann steht der Knopf da,
        /// bei übernommenen Trainings wie bei eigenen Aufnahmen.
        case ask
        case pulse(Pulse)
    }

    static func place(of activity: Activity) -> Place? {
        if activity.source == .health { return activity.healthID.map { .workout($0) } }
        return activity.ended.flatMap { span(start: activity.start, end: $0, moving: activity.moving) }.map { .span($0) }
    }

    /// Lag eine lange Pause dazwischen, wäre der Schnitt nicht der des Laufs: Dann lieber keiner.
    static func span(start: Date, end: Date, moving: TimeInterval) -> DateInterval? {
        let elapsed = end.timeIntervalSince(start)
        guard moving > 0, elapsed > 0, elapsed <= moving * 1.1 + 60 else { return nil }
        return DateInterval(start: start, end: end)
    }

    /// Liest nur, wenn „Apple Health“ in „Ich“ eingeschaltet ist und iOS schon gefragt hat. Ob der Mensch dort abgelehnt hat, verrät iOS nicht:
    /// Dann kommen einfach keine Werte.
    static func read(_ place: Place?, isOn: Bool = HealthLink.isOn, source: PulseSource = HealthPulse()) async -> State {
        guard isOn, let place else { return .nothing }
        if await source.mustAsk() { return .ask }
        guard let found = await source.values(of: place), let pulse = Pulse(average: found.average, highest: found.highest) else { return .nothing }
        return .pulse(pulse)
    }
}

/// Der Puls aus Apple Health. Es wird nur gelesen, nie geschrieben.
struct HealthPulse: PulseSource {
    private var type: HKQuantityType { HKQuantityType(.heartRate) }

    func mustAsk() async -> Bool {
        guard HealthLink.isAvailable else { return false }
        return (try? await HealthLink.store.statusForAuthorizationRequest(toShare: [], read: [type])) == .shouldRequest
    }

    func ask() async {
        guard HealthLink.isAvailable else { return }
        try? await HealthLink.store.requestAuthorization(toShare: [], read: [type])
    }

    func values(of place: PulseLink.Place) async -> (average: Double, highest: Double)? {
        guard HealthLink.isAvailable else { return nil }
        switch place {
        case .span(let span):
            return await values(during: span)
        case .workout(let id):
            let query = HKSampleQueryDescriptor(predicates: [.workout(HKQuery.predicateForObject(with: id))], sortDescriptors: [], limit: 1)
            guard let workout = (try? await query.result(for: HealthLink.store))?.first else { return nil }
            // Dieselben Zahlen, die auch Apple bei diesem Training nennt.
            if let own = numbers(workout.statistics(for: type)) { return own }
            guard let span = PulseLink.span(start: workout.startDate, end: workout.endDate, moving: workout.duration) else { return nil }
            return await values(during: span)
        }
    }

    private func values(during span: DateInterval) async -> (average: Double, highest: Double)? {
        let inside = HKQuery.predicateForSamples(withStart: span.start, end: span.end)
        let query = HKStatisticsQueryDescriptor(predicate: .quantitySample(type: type, predicate: inside), options: [.discreteAverage, .discreteMax])
        return numbers(try? await query.result(for: HealthLink.store))
    }

    private func numbers(_ statistics: HKStatistics?) -> (average: Double, highest: Double)? {
        let perMinute = HKUnit.count().unitDivided(by: .minute())
        guard let average = statistics?.averageQuantity(), let highest = statistics?.maximumQuantity() else { return nil }
        return (average: average.doubleValue(for: perMinute), highest: highest.doubleValue(for: perMinute))
    }
}
