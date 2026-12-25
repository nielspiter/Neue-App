import XCTest
@testable import Wiederwert

/// WW-0226: „Alle der Reihe nach auswerten“ – jede Sache einzeln durch den Ablauf des Kerns, nach jedem Ergebnis die
/// nächste; Abbruch beendet die Folge, der Rest bleibt. Dazu WW-0225: „Fotos ausgetauscht“ beendet „nur Fotos neu“.
final class WW0226PhotoSequenceTests: XCTestCase {
    func testFolge() {
        let start = PhotoSequence(done: 0, total: 3)
        XCTAssertEqual(start.next, 1)
        let second = PhotoSequence.after(start, finished: true, remaining: 2)
        XCTAssertEqual(second, PhotoSequence(done: 1, total: 3))
        XCTAssertEqual(second?.next, 2)
        XCTAssertNil(PhotoSequence.after(second, finished: false, remaining: 2), "Abbruch oder Fehler: Folge endet, Rest bleibt")
        XCTAssertNil(PhotoSequence.after(PhotoSequence(done: 2, total: 3), finished: true, remaining: 0), "fertig")
        XCTAssertNil(PhotoSequence.after(nil, finished: true, remaining: 5), "ohne Folge nichts")
        XCTAssertTrue(PhotoSequence.autoContinues(voiceOver: false))
        XCTAssertFalse(PhotoSequence.autoContinues(voiceOver: true), "mit VoiceOver nur auf Tipp")
    }

    func testOhneNeuenWegAmKern() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let root = try? String(contentsOf: app.appendingPathComponent("Sources/Views/RootView.swift"), encoding: .utf8),
              let assist = try? String(contentsOf: app.appendingPathComponent("Sources/Views/BoerseAssistantView.swift"), encoding: .utf8)
        else { throw XCTSkip("Quelltext nicht lesbar") }
        XCTAssertTrue(root.contains("presetImages: scanPreset"), "weiter über den normalen Ablauf")
        // WW-0277 (Video 10.12., C10): auch in der Werks-Ansicht (neue Oberfläche), weiter nur über den Ablauf des Kerns.
        XCTAssertTrue(root.contains("onAnalyzeAll: NewFlow.isOn || Video12Offer.isOn ? { startSequence() } : nil"),
                      "im neuen Ablauf und in der Werks-Ansicht")
        XCTAssertTrue(root.contains("if FairCap.start(core) == .allowed, !paysFirst {"), "Grenze gilt je Sache")
        XCTAssertTrue(assist.contains("Button(T(\"assist.photosSwapped\")) { recordPhotosSwapped() }"))
        for key in ["photoStack.all", "photoStack.all.confirm", "photoStack.all.note", "photoStack.all.start",
                    "photoStack.seq.progress", "photoStack.seq.next", "photoStack.seq.later",
                    "assist.photosSwapped", "assist.photosSwapped.done", "assist.photosToo"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }
}
