import XCTest
import SwiftData
import PhotoCore
@testable import Haltungscheck

/// Freigabe-Befund A12 (16.12.2026): Die Video-Prüfung darf nie eine Entwarnung geben und nie „Sicher gesehen“ zeigen.
/// Das Video schätzt nur Winkel aus einem Blickwinkel; einen runden Rücken sieht es nicht.
@MainActor
final class VideoHonestyTests: XCTestCase {
    private lazy var container: ModelContainer = {
        try! ModelContainer(for: TechniqueCheck.self, DrillLog.self, Workout.self, Routine.self, CustomLift.self, BodyMeasure.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }()

    /// Speichert eine Aufnahme so, wie `VideoReportView.save` es für Video-Ergebnisse tut.
    private func check(_ exercise: String, daysAgo: Int, faults: [String], source: String,
                       confidence: String = VideoHonesty.estimateConfidence) -> TechniqueCheck {
        let analysis = TechniqueAnalysis(
            usable: true, issue: "none", exercise: exercise, view: "side", phase: "video",
            confidence: confidence, summary: "", angles: [],
            faults: faults.map { TechniqueFault(code: $0, title: $0, severity: "medium", bodyPart: "", why: "", cue: "", drill: "", confidence: confidence) },
            strengths: [], mainCue: "", changeVsPrevious: "", painFlag: false, safetyNote: ""
        )
        let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now)!
        let check = TechniqueCheck(date: date, exercise: exercise, photo: nil, analysis: analysis)
        check.source = source
        container.mainContext.insert(check)
        return check
    }

    private func state(_ checks: [TechniqueCheck]) -> VideoHonesty.OpenState {
        VideoHonesty.openState(openCount: ProgressMath.openFaults(checks).count,
                               latestSources: ProgressMath.latestPerExercise(checks).map(\.source))
    }

    func testVideoWithoutDeviationGivesNoAllClear() {
        let checks = [check("squat", daysAgo: 1, faults: [], source: "video")]
        XCTAssertTrue(ProgressMath.openFaults(checks).isEmpty)
        XCTAssertEqual(state(checks), .videoNoDeviation)
        XCTAssertFalse(VideoHonesty.showsAllClear(state(checks)))
    }

    func testMixedSourcesWithVideoGiveNoAllClear() {
        let checks = [
            check("squat", daysAgo: 1, faults: [], source: "video"),
            check("pushup", daysAgo: 2, faults: [], source: "photo", confidence: "high")
        ]
        XCTAssertEqual(state(checks), .videoNoDeviation)
        XCTAssertFalse(VideoHonesty.showsAllClear(state(checks)))
    }

    func testOnlyPhotoResultsMayShowNothingOpen() {
        // Gilt erst ab 1.1 mit der Foto-Prüfung.
        let checks = [check("squat", daysAgo: 1, faults: [], source: "photo", confidence: "high")]
        XCTAssertEqual(state(checks), .photoNothingOpen)
        XCTAssertTrue(VideoHonesty.showsAllClear(.photoNothingOpen))
        XCTAssertEqual(VideoHonesty.openState(openCount: 0, latestSources: []), .videoNoDeviation, "ohne Daten keine Entwarnung")
        XCTAssertEqual(VideoHonesty.openState(openCount: 2, latestSources: ["video"]), .hasOpenFaults)
    }

    func testVideoFaultsAreNeverFixedOrSure() {
        let checks = [
            check("squat", daysAgo: 10, faults: ["knee_low"], source: "video"),
            check("squat", daysAgo: 1, faults: [], source: "video")
        ]
        let fixed = ProgressMath.fixedFaults(checks)
        XCTAssertEqual(fixed.map(\.fault.code), ["knee_low"])
        XCTAssertTrue(fixed.allSatisfy(\.fromVideo))
        XCTAssertFalse(VideoHonesty.mayShowAsFixed(source: "video"))
        XCTAssertTrue(VideoHonesty.mayShowAsFixed(source: "photo"))

        let open = ProgressMath.openFaults([check("pushup", daysAgo: 1, faults: ["hip_low"], source: "video")])
        XCTAssertEqual(open.first?.source, "video")
    }

    func testCertaintyOfVideoIsAlwaysEstimate() {
        XCTAssertEqual(VideoHonesty.certainty(confidence: "estimate", fromVideo: false), .estimate)
        // Ältere Video-Ergebnisse wurden mit "high" gespeichert: trotzdem nur geschätzt.
        XCTAssertEqual(VideoHonesty.certainty(confidence: "high", fromVideo: true), .estimate)
        XCTAssertEqual(VideoHonesty.certainty(confidence: "high", fromVideo: false), .sure)
        XCTAssertEqual(VideoHonesty.certainty(confidence: "medium", fromVideo: false), .check)

        let fault = TechniqueFault(code: "x", title: "Knie", severity: "medium", bodyPart: "", why: "", cue: "", drill: "", confidence: "high")
        XCTAssertEqual(ExportFile.label(fault, fromVideo: true), T("fault.estimate.label", "Knie"))
        XCTAssertNotEqual(ExportFile.label(fault, fromVideo: true), T("fault.conf.high"))
    }

    /// Vierte Runde, Foto `4h`: Vorbehalt und Grenze stehen in der Kopf-Karte ganz oben, nicht erst unter „Winkel“.
    func testReportHeadCarriesCaveatAndLimits() {
        let clean = VideoHonesty.reportHeadNoteKeys(hasFindings: false)
        XCTAssertEqual(clean.first, "video.noDeviation", "ohne Abweichung zuerst „keine Bestätigung sauberer Technik“")
        XCTAssertTrue(clean.contains("video.limits"))
        let deviation = VideoHonesty.reportHeadNoteKeys(hasFindings: true)
        XCTAssertTrue(deviation.contains("video.limits"), "Grenze auch mit Abweichung oben")
        XCTAssertFalse(deviation.contains("video.noDeviation"))
    }

    /// Neue Gestaltung: Die Grenze steht immer offen da, hinter „Mehr“ nur ihr voller Wortlaut.
    func testNewLookKeepsTheLimitsInSight() {
        XCTAssertEqual(VideoHonesty.openNoteKeys(hasFindings: true), ["video.limits.short"])
        XCTAssertEqual(VideoHonesty.openNoteKeys(hasFindings: false), ["video.noDeviation", "video.limits.short"])
        for key in VideoHonesty.reportHeadNoteKeys(hasFindings: true) + ["disclaimer"] {
            XCTAssertTrue(VideoHonesty.moreNoteKeys.contains(key), key)
        }
        for key in ["video.limits.short", "video.pain"] { XCTAssertNotEqual(T(key), key) }
    }

    func testHonestVideoTextsInAllLanguages() throws {
        for code in ["de", "en", "es", "fr", "it", "nl", "pl", "pt"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"), "fehlt: \(code).lproj")
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in ["video.limits", "video.noDeviation", "video.head.noDeviation", "fault.conf.estimate", "faults.fixed.video",
                        "verdict.depth.yes", "verdict.depth.almost", "verdict.depth.no", "video.retake"] {
                let text = bundle.localizedString(forKey: key, value: "#fehlt#", table: nil)
                XCTAssertNotEqual(text, "#fehlt#", "\(code): \(key)")
            }
            // „Geschätzt“ steht direkt an der Tiefe und an den Winkeln im Ziel, nicht nur im Satz darunter.
            let word = try XCTUnwrap(["de": "geschätzt", "en": "estimated", "es": "estimad", "fr": "estimé", "it": "stimat", "nl": "geschat",
                                      "pl": "szacunkowo", "pt": "estimad"][code])
            for key in ["verdict.depth.yes", "verdict.depth.almost", "verdict.depth.no", "angle.fine"] {
                XCTAssertTrue(bundle.localizedString(forKey: key, value: nil, table: nil).contains(word), "\(code): \(key)")
            }
            for key in ["video.fail.unclear", "video.fail.unclear.d", "video.first20"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "#fehlt#", table: nil), "#fehlt#", "\(code): \(key)")
            }
        }
        // Der neutrale Satz sagt ausdrücklich, dass er keine Bestätigung ist.
        let path = try XCTUnwrap(Bundle.main.path(forResource: "de", ofType: "lproj"))
        let de = try XCTUnwrap(Bundle(path: path))
        XCTAssertTrue(de.localizedString(forKey: "video.noDeviation", value: nil, table: nil).contains("keine Bestätigung"))
        XCTAssertTrue(de.localizedString(forKey: "video.limits", value: nil, table: nil).contains("runden Rücken"))
        // Der Satz unter jedem Video-Ergebnis sagt, dass alles geschätzt ist.
        XCTAssertTrue(de.localizedString(forKey: "video.limits", value: nil, table: nil).contains("geschätzt"))
    }

    /// Der Schätz-Zusatz wird nur anders gesetzt, nie gestrichen.
    func testEstimateNoteStaysVerbatim() {
        let parts = AngleVerdict.estimateParts("Fast tief genug (geschätzt)")
        XCTAssertEqual(parts.verdict, "Fast tief genug")
        XCTAssertEqual(parts.note, "(geschätzt)")
        XCTAssertNil(AngleVerdict.estimateParts("Knie weiter beugen").note)
    }
}
