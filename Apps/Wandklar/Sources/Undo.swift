import Foundation
import Observation
import SwiftData
import UIKit
import PhotoCore

/// Nach dem Löschen steht „Zurücknehmen“ da, statt vorher zu fragen. Das Angebot läuft nicht von selbst ab: Es bleibt, bis man es nutzt,
/// schließt oder an einer Stelle weiterarbeitet. Nur im Arbeitsspeicher.
@MainActor @Observable
final class UndoCenter {
    static let shared = UndoCenter()

    struct Offer: Identifiable {
        let id = UUID()
        /// Was gerade weg ist: „Bad · Fuge gelöscht.“
        let text: String
        /// Holt es zurück und sagt, ob das geklappt hat.
        let restore: @MainActor () -> Bool
    }

    private(set) var offer: Offer?
    @ObservationIgnored private var announced: UUID?

    func propose(_ text: String, restore: @escaping @MainActor () -> Bool) { offer = Offer(text: text, restore: restore) }

    /// Klappt es nicht, bleibt das Angebot stehen; die Meldung dazu kommt vom Speichern.
    func undo() {
        guard let current = offer, current.restore() else { return }
        offer = nil
    }

    func clear() { offer = nil }

    /// Steht die Zeile auf zwei Seiten übereinander, sagt VoiceOver sie nur einmal.
    func shouldAnnounce(_ id: UUID) -> Bool {
        defer { announced = id }
        return announced != id
    }
}

extension ModelContext {
    /// Der eine Weg zu speichern. Geht es nicht (meist ist das iPhone voll), steht alles wieder wie davor, und die App sagt es.
    /// Gibt zurück, ob wirklich gespeichert ist.
    /// `keepsEdits`: für Getipptes. Es bleibt dann stehen und wird beim nächsten Speichern noch einmal versucht.
    @MainActor
    @discardableResult
    func keep(tells: Bool = true, keepsEdits: Bool = false, by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        do {
            if let write { try write(self) } else { try save() }
            return true
        } catch {
            if !keepsEdits { rollback() }
            if tells { SaveNotice.show(keepsEdits: keepsEdits) }
            return false
        }
    }
}

/// „Nicht gespeichert“ über der Seite, die gerade zu sehen ist, auch über Blättern und Vollbildern.
@MainActor
enum SaveNotice {
    /// Kurz warten: Viele Blätter schließen sich gleich nach dem Speichern und nähmen die Meldung sonst mit.
    static func show(keepsEdits: Bool = false) {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(700))
            present(keepsEdits: keepsEdits)
        }
    }

    private static func present(keepsEdits: Bool) {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let window = scenes.flatMap(\.windows).first(where: \.isKeyWindow), var top = window.rootViewController else { return }
        while let next = top.presentedViewController, !next.isBeingDismissed { top = next }
        guard !(top is UIAlertController) else { return }
        let alert = UIAlertController(title: T("save.failed.title"), message: T(keepsEdits ? "save.failed.kept" : "save.failed.body"), preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: T("common.ok"), style: .cancel))
        top.present(alert, animated: true)
    }
}

// MARK: - Kopien zum Zurückholen

/// Alles, was ein Foto im Verlauf ausmacht.
struct CheckCopy {
    private let id: UUID
    private let date: Date
    private let photo: Data?
    private let analysisData: Data?
    private let areaCm2: Double
    private let outlineRaw: String?
    private let dateSourceRaw: String?

    init(_ check: SpotCheck) {
        id = check.id
        date = check.date
        photo = check.photo
        analysisData = check.analysisData
        areaCm2 = check.areaCm2
        outlineRaw = check.outlineRaw
        dateSourceRaw = check.dateSourceRaw
    }

    @MainActor
    func insert(into spot: Spot, context: ModelContext) {
        let check = SpotCheck(unrated: photo, date: PhotoDate(date: date, source: .user))
        check.id = id
        check.dateSourceRaw = dateSourceRaw
        check.analysisData = analysisData
        check.areaCm2 = areaCm2
        check.outlineRaw = outlineRaw
        context.insert(check)
        check.spot = spot
    }
}

/// Eine ganze Stelle mit allen Fotos, Antworten, Haken und dem Entwurf der Mängelanzeige.
struct SpotCopy {
    private let id: UUID
    private let createdAt: Date
    private let room: Room
    private let label: String
    private let kindRaw: String
    private let causeAnswersRaw: String
    private let doneStepsRaw: String
    private let landlordNotifiedAt: Date?
    private let nextCheckAt: Date?
    private let resolvedAt: Date?
    private let remindsMe: Bool
    private let letterDraft: String
    private let letterDays: Int
    private let letterDeadline: String
    private let letterLanguage: String
    private let returnedAt: Date?
    private let visitReasonsRaw: String?
    private let visitCheckID: UUID?
    private let notedAnswersRaw: String
    private let causeFixesData: Data?
    private let checks: [CheckCopy]

    init(_ spot: Spot) {
        id = spot.id
        createdAt = spot.createdAt
        room = spot.room
        label = spot.label
        kindRaw = spot.kindRaw
        causeAnswersRaw = spot.causeAnswersRaw
        doneStepsRaw = spot.doneStepsRaw
        landlordNotifiedAt = spot.landlordNotifiedAt
        nextCheckAt = spot.nextCheckAt
        resolvedAt = spot.resolvedAt
        remindsMe = spot.remindsMe
        letterDraft = spot.letterDraft
        letterDays = spot.letterDays
        letterDeadline = spot.letterDeadline
        letterLanguage = spot.letterLanguage
        returnedAt = spot.returnedAt
        visitReasonsRaw = spot.visitReasonsRaw
        visitCheckID = spot.visitCheckID
        notedAnswersRaw = spot.notedAnswersRaw
        causeFixesData = spot.causeFixesData
        checks = spot.timeline.map { CheckCopy($0) }
    }

    @MainActor
    @discardableResult
    func insert(into context: ModelContext) -> Spot {
        let spot = Spot(room: room, label: label, kind: .other)
        spot.id = id
        spot.createdAt = createdAt
        context.insert(spot)
        for check in checks { check.insert(into: spot, context: context) }
        applyState(to: spot)
        spot.causeAnswersRaw = causeAnswersRaw
        spot.landlordNotifiedAt = landlordNotifiedAt
        spot.nextCheckAt = nextCheckAt
        spot.resolvedAt = resolvedAt
        spot.remindsMe = remindsMe
        spot.letterDraft = letterDraft
        spot.letterDays = letterDays
        spot.letterDeadline = letterDeadline
        spot.letterLanguage = letterLanguage
        spot.returnedAt = returnedAt
        spot.notedAnswersRaw = notedAnswersRaw
        spot.causeFixesData = causeFixesData
        return spot
    }

    /// Was sich ändert, wenn nur ein Foto geht: Art der Stelle und der Haken „Fachleute waren da“.
    @MainActor
    func applyState(to spot: Spot) {
        spot.kindRaw = kindRaw
        spot.doneStepsRaw = doneStepsRaw
        spot.visitReasonsRaw = visitReasonsRaw
        spot.visitCheckID = visitCheckID
    }
}

// MARK: - Löschen mit Rückweg

@MainActor
extension SpotStore {
    static func spot(_ id: UUID, in context: ModelContext) -> Spot? {
        ((try? context.fetch(FetchDescriptor<Spot>())) ?? []).first { $0.id == id }
    }

    /// Stelle mit allen Fotos löschen. Danach steht „Zurücknehmen“ da.
    static func delete(_ spot: Spot, context: ModelContext, reminders: ReminderCenter) {
        let copy = SpotCopy(spot), title = spot.title, id = spot.id
        context.delete(spot)
        guard context.keep() else { return }
        reminders.cancel(spot: id)
        replan(context, reminders)
        UndoCenter.shared.propose(T("undo.spot", title)) {
            copy.insert(into: context)
            guard context.keep() else { return false }
            replan(context, reminders)
            return true
        }
    }

    /// Ein Foto aus dem Verlauf löschen; das letzte bleibt immer. Danach steht „Zurücknehmen“ da.
    @discardableResult
    static func delete(_ check: SpotCheck, of spot: Spot, context: ModelContext) -> Bool {
        guard spot.checks.count >= 2 else { return false }
        let photo = CheckCopy(check), before = SpotCopy(spot), id = spot.id, day = check.date.mediumDay
        spot.remove(check, from: context)
        spot.dropOutdatedVisit()
        guard context.keep() else { return false }
        UndoCenter.shared.propose(T("undo.photo", day)) {
            guard let spot = Self.spot(id, in: context) else { return true }
            photo.insert(into: spot, context: context)
            before.applyState(to: spot)
            return context.keep()
        }
        return true
    }

    /// Einen Messwert löschen. Danach steht „Zurücknehmen“ da.
    static func delete(_ reading: ClimateReading, context: ModelContext) {
        let room = reading.room, humidity = reading.humidity, temperature = reading.temperature, date = reading.date
        context.delete(reading)
        guard context.keep() else { return }
        UndoCenter.shared.propose(T("undo.reading")) {
            context.insert(ClimateReading(room: room, humidity: humidity, temperature: temperature, date: date))
            return context.keep()
        }
    }

    private static func replan(_ context: ModelContext, _ reminders: ReminderCenter) {
        let all = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
        Task { await reminders.sync(spots: all) }
    }
}
