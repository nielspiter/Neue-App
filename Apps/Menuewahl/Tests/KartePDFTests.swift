import PhotoCore
import UIKit
import XCTest
@testable import Menuewahl

/// Funktion FM1 und FM2 (28.12.2026): eine Seite sofort auswerten, mehrere Seiten auf Wunsch, Karte als PDF.
final class KartePDFTests: XCTestCase {
    private let sprachen = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
    private let a4 = CGRect(x: 0, y: 0, width: 595, height: 842)

    private func pdf(seiten: Int, kennwort: String? = nil, leer: Bool = false) -> Data {
        let format = UIGraphicsPDFRendererFormat()
        if let kennwort { format.documentInfo = [kCGPDFContextUserPassword as String: kennwort, kCGPDFContextOwnerPassword as String: kennwort] }
        return UIGraphicsPDFRenderer(bounds: a4, format: format).pdfData { context in
            for nummer in 1...seiten {
                context.beginPage()
                guard !leer else { continue }
                for zeile in 0..<12 {
                    ("Seite \(nummer): Pasta al pomodoro 9,50" as NSString)
                        .draw(at: CGPoint(x: 60, y: 60 + zeile * 50), withAttributes: [.font: UIFont.systemFont(ofSize: 24)])
                }
            }
        }
    }

    private func text(_ key: String, _ language: String) throws -> String {
        let url = try XCTUnwrap(AppLanguageChoice.bundle(for: language).url(forResource: "Localizable", withExtension: "strings"), language)
        let texte = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: String], language)
        return try XCTUnwrap(texte[key], "\(language) \(key)")
    }

    // MARK: FM1

    @MainActor
    func testOnePageIsAnalysedAtOnceAndThreeStayPossible() {
        var getippt = 0
        let eine = AppRecipe.scanConfig(answers: OnboardingAnswers(), hunger: .normal, onMehrereSeiten: { getippt += 1 })
        XCTAssertTrue(eine.autoAnalyzeAfterFirstShot, "eine Seite: Auslöser genügt")
        XCTAssertTrue(eine.checksPhotoQuality)
        XCTAssertEqual(eine.alternateEntries.map(\.title), [T("scan.pages")])
        XCTAssertTrue(eine.extraShots.isEmpty, "sonst stünde im Kern ein zweiter Schalter „Weitere Fotos“ daneben")
        eine.alternateEntries.first?.action()
        XCTAssertEqual(getippt, 1)
        let mehrere = AppRecipe.scanConfig(answers: OnboardingAnswers(), hunger: .normal, mehrereSeiten: true, onMehrereSeiten: {})
        XCTAssertFalse(mehrere.autoAnalyzeAfterFirstShot, "die Kamera wartet auf Seite 2 und 3")
        XCTAssertEqual(mehrere.extraShots.count, 2)
        XCTAssertEqual(mehrere.alternateEntries.map(\.title), [T("scan.pages.on")])
    }

    /// Der Tipp in der Kamera nennt den Schalter so, wie er heißt.
    func testTipNamesTheSwitch() throws {
        for language in sprachen {
            XCTAssertTrue(try text("scan.tip.3", language).contains(try text("scan.pages", language)), language)
        }
    }

    // MARK: FM2

    func testPDFBecomesUpToThreeReadablePages() throws {
        let kurz = try KartePDF.lesen(pdf(seiten: 2))
        XCTAssertEqual(kurz.seiten.count, 2)
        XCTAssertFalse(kurz.istGekuerzt)
        let lang = try KartePDF.lesen(pdf(seiten: 7))
        XCTAssertEqual(lang.seiten.count, KartePDF.maxSeiten)
        XCTAssertEqual(lang.seitenImPDF, 7)
        XCTAssertTrue(lang.istGekuerzt, "wird vorher gesagt")
        for seite in kurz.seiten {
            XCTAssertEqual(max(seite.size.width, seite.size.height), KartePDF.langeSeite, "groß genug für kleine Schrift")
            XCTAssertGreaterThan(seite.size.height, seite.size.width)
        }
    }

    func testLockedEmptyAndBrokenFilesAreNamed() throws {
        func fehler(_ data: Data) -> KartePDF.Fehler? {
            do { _ = try KartePDF.lesen(data); return nil } catch { return error as? KartePDF.Fehler }
        }
        XCTAssertEqual(fehler(pdf(seiten: 1, kennwort: "geheim")), .gesperrt)
        XCTAssertEqual(fehler(pdf(seiten: 2, leer: true)), .leer)
        XCTAssertEqual(fehler(Data("kein PDF".utf8)), .leer)
        XCTAssertEqual(fehler(Data()), .leer)
        for language in sprachen {
            for art in KartePDF.Fehler.allCases {
                XCTAssertGreaterThan(try text("pdf.\(art.rawValue).title", language).count, 10, language)
                XCTAssertGreaterThan(try text("pdf.\(art.rawValue).d", language).count, 40, language)
            }
        }
    }

    func testFileFromDiskIsRead() async throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("karte-\(UUID().uuidString).pdf")
        try pdf(seiten: 1).write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }
        let karte = try await KartePDF.laden(url)
        XCTAssertEqual(karte.seiten.count, 1)
        do {
            _ = try await KartePDF.laden(url.appendingPathExtension("fehlt"))
            XCTFail("fehlende Datei")
        } catch { XCTAssertEqual(error as? KartePDF.Fehler, .leer) }
    }

    /// Die Foto-Prüfung ruht nur für die PDF-Seiten; Angaben, Zustimmung und Zählung bleiben gleich.
    @MainActor
    func testPDFUsesTheSameAnalysisAsAPhoto() {
        let foto = AppRecipe.scanConfig(answers: OnboardingAnswers(values: ["goal": "lighter", "restrictions": "nuts"]), hunger: .big)
        var gestartet = 0
        let pdf = AppRecipe.ohneFotoPruefung(foto) { gestartet += 1 }
        XCTAssertFalse(pdf.checksPhotoQuality)
        XCTAssertEqual(pdf.context(), foto.context())
        XCTAssertEqual(gestartet, 1, "beim Start wird die Prüfung für das nächste Foto wieder eingeschaltet")
        XCTAssertEqual(pdf.consentNote, foto.consentNote)
        XCTAssertFalse(pdf.isFreeOfCharge)
        XCTAssertTrue(pdf.sendsFineDetail)
    }
}
