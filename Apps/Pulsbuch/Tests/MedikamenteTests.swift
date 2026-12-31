import XCTest
import SwiftData
import PDFKit
import PhotoCore
@testable import Pulsbuch

/// Medikamentenliste je Person: eigene Angaben, wörtlich im PDF der richtigen Person, sonst nirgends.
final class MedikamenteTests: XCTestCase {
    private let suite = "pulsbuch.tests.medikamente"

    override func tearDown() {
        UserDefaults.standard.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    private func freshDefaults() throws -> UserDefaults {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    @MainActor
    private func pdfText(_ person: Person, readings: [ReadingValue]? = nil) throws -> String {
        let now = try XCTUnwrap(AppClock.parse("2026-12-14T22:00:00"))
        let own = readings ?? [ReadingValue(date: now.addingTimeInterval(-3600), systolic: 130, diastolic: 80, pulse: 70)]
        let data = DoctorReport.pdf(readings: own, period: .week, target: person.target, name: person.name, born: person.birthDate,
                                    medications: person.medications ?? [], now: now)
        return try XCTUnwrap(PDFDocument(data: data)?.string)
    }

    @MainActor
    func testTwoMedicationsAppearInTheRightReport() throws {
        let defaults = try freshDefaults()
        let people = People(defaults: defaults)
        let helga = try XCTUnwrap(people.add(name: "Helga"))
        people.save(Medication(name: "Testamin", dose: "5 mg morgens", since: "2021-03-02"), for: helga.id)
        people.save(Medication(name: "Beispielol", dose: "12,5 mg"), for: helga.id)

        // Neu geladen: Es steht wirklich auf dem iPhone.
        let again = People(defaults: defaults)
        let hers = try XCTUnwrap(again.list.first { $0.id == helga.id })
        let text = try pdfText(hers)
        for part in ["Testamin", "5 mg morgens", "2021", "Beispielol", "12,5 mg", T("report.meds"), T("report.meds.note")] {
            XCTAssertTrue(text.contains(part), part)
        }
        let position = try XCTUnwrap(text.range(of: "Testamin")).lowerBound
        XCTAssertLessThan(position, try XCTUnwrap(text.range(of: T("report.list"))).lowerBound, "oben im Bericht")

        let main = try XCTUnwrap(again.list.first { $0.isMain })
        let other = try pdfText(main)
        XCTAssertFalse(other.contains("Testamin"))
        XCTAssertFalse(other.contains(T("report.meds.note")), "Ohne Liste kein leerer Abschnitt")
    }

    @MainActor
    func testChangeAndRemoveOne() throws {
        let defaults = try freshDefaults()
        let people = People(defaults: defaults)
        var entry = Medication(name: "  Testamin \n", dose: " 5 mg ")
        people.save(entry, for: Person.mainID)
        XCTAssertEqual(people.active.medications?.map(\.name), ["Testamin"])
        XCTAssertEqual(people.active.medications?.map(\.dose), ["5 mg"])
        entry.name = "Testamin"
        entry.dose = "10 mg"
        people.save(entry, for: Person.mainID)
        XCTAssertEqual(people.active.medications?.map(\.dose), ["10 mg"], "Geändert, nicht verdoppelt")
        people.save(Medication(name: "   ", dose: "3 mg"), for: Person.mainID)
        XCTAssertEqual(people.active.medications?.count, 1, "Ohne Namen kein Eintrag")
        people.removeMedication(entry.id, for: Person.mainID)
        XCTAssertEqual(People(defaults: defaults).active.medications ?? [], [])
    }

    /// „Alle Daten löschen“ und das Entfernen einer Person nehmen die Liste mit.
    @MainActor
    func testErasingRemovesMedications() throws {
        let defaults = try freshDefaults()
        let container = try ModelContainer(for: Reading.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let people = People(defaults: defaults)
        let notes = VeryHighNotes(defaults: defaults)
        let badges = BadgeStore(badges: AppRecipe.badges, storageKey: "pulsbuch.tests.medikamente.badges")
        let helga = try XCTUnwrap(people.add(name: "Helga"))
        people.save(Medication(name: "Beispielol"), for: helga.id)
        people.save(Medication(name: "Testamin"), for: Person.mainID)
        func stored() -> String { defaults.data(forKey: People.listKey).map { String(decoding: $0, as: UTF8.self) } ?? "" }
        XCTAssertTrue(stored().contains("Beispielol"))

        try ReadingStore.remove(helga, people: people, notes: notes, in: container.mainContext)
        XCTAssertFalse(stored().contains("Beispielol"))
        XCTAssertTrue(stored().contains("Testamin"))

        try ReadingStore.eraseEverything(people: people, badges: badges, notes: notes, in: container.mainContext, defaults: defaults)
        XCTAssertFalse(stored().contains("Testamin"))
        XCTAssertNil(people.active.medications)
        XCTAssertNil(People(defaults: defaults).active.medications)
    }

    /// Eine nicht lesbare Liste wird beiseitegelegt, bevor die nächste Änderung sie überschreibt.
    @MainActor
    func testDamagedPeopleAreSetAside() throws {
        let defaults = try freshDefaults(), broken = Data("kaputt".utf8)
        defaults.set(broken, forKey: People.listKey)
        let people = People(defaults: defaults)
        people.save(Medication(name: "Testamin"), for: Person.mainID)
        XCTAssertEqual(defaults.data(forKey: People.damagedKey), broken)
        XCTAssertEqual(People(defaults: defaults).active.medications?.map(\.name), ["Testamin"])
        people.reset()
        XCTAssertNil(defaults.data(forKey: People.damagedKey))
    }

    /// Gespeichertes aus älteren Fassungen lädt weiter, auch mit Ziel und Geburtsdatum.
    func testOldPeopleStillLoad() throws {
        let old = try JSONDecoder().decode([Person].self, from: Data(#"[{"id":"","name":"Helga","born":"1958-03-04"}]"#.utf8))
        XCTAssertEqual(old.first?.name, "Helga")
        XCTAssertEqual(old.first?.born, "1958-03-04")
        XCTAssertNil(old.first?.medications)
    }

    /// Die Seite sagt selbst, dass nichts geprüft, gedeutet oder empfohlen wird; die Tabelle (CSV) nennt keine Medikamente.
    func testTextsAndTable() {
        for key in ["meds.title", "meds.add", "meds.dose", "meds.since", "meds.footer", "report.meds", "report.meds.note"] { XCTAssertNotEqual(T(key), key) }
        let table = DoctorReport.medicationTable([Medication(name: "Testamin")])
        XCTAssertEqual(table.rows, [["Testamin", "–", "–"]])
    }

    /// Ein Medikament hat eine eigene Beschriftung: „Imię i nazwisko“ (Vor- und Nachname) gilt im Polnischen nur für Menschen.
    func testMedicationNameIsNotAPersonName() throws {
        XCTAssertEqual(DoctorReport.medicationTable([Medication(name: "Testamin")]).columns.first?.title, T("meds.name"))
        let path = try XCTUnwrap(Bundle.main.path(forResource: "pl", ofType: "lproj"))
        let polish = try XCTUnwrap(Bundle(path: path))
        XCTAssertEqual(polish.localizedString(forKey: "meds.name", value: nil, table: nil), "Nazwa leku")
        XCTAssertEqual(polish.localizedString(forKey: "report.name", value: nil, table: nil), "Imię i nazwisko")
    }
}
