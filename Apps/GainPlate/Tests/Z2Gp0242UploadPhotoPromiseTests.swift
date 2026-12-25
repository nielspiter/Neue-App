import ImageIO
import UniformTypeIdentifiers
import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0242 (SOLL.md 3a „Datenblatt am gebauten Stand prüfen“, Abfang-Test): Der Kamera-Satz verspricht „höchstens 1280
/// bzw. 2048 Pixel, ohne Ort und Kameradaten“ (`gp201.capture.privacy`, `.fine`). Geprüft wird die Funktion, die vor dem
/// Senden läuft (`ImagePrep.uploadJPEG`), mit einem Foto, das Ort und Kameradaten trägt. Der Kern bleibt unverändert.
final class Z2Gp0242UploadPhotoPromiseTests: XCTestCase {
    /// Großes JPEG mit Ort (GPS), Kamera-Hersteller und Aufnahmedaten, wie es aus einer iPhone-Kamera käme.
    private func photoWithMetadata(width: Int = 4000, height: Int = 3000) throws -> Data {
        let image = ImagePrep.placeholder(color: .systemGreen, size: CGSize(width: width, height: height))
        let cg = try XCTUnwrap(image.cgImage)
        let data = NSMutableData()
        let dest = try XCTUnwrap(CGImageDestinationCreateWithData(data, UTType.jpeg.identifier as CFString, 1, nil))
        let props: [CFString: Any] = [
            kCGImagePropertyGPSDictionary: [kCGImagePropertyGPSLatitude: 52.52, kCGImagePropertyGPSLatitudeRef: "N",
                                            kCGImagePropertyGPSLongitude: 13.40, kCGImagePropertyGPSLongitudeRef: "E"],
            kCGImagePropertyTIFFDictionary: [kCGImagePropertyTIFFMake: "Apple", kCGImagePropertyTIFFModel: "iPhone"],
            kCGImagePropertyExifDictionary: [kCGImagePropertyExifDateTimeOriginal: "2026:12:08 12:00:00",
                                             kCGImagePropertyExifLensModel: "Testlinse"]
        ]
        CGImageDestinationAddImage(dest, cg, props as CFDictionary)
        XCTAssertTrue(CGImageDestinationFinalize(dest))
        return data as Data
    }

    private func properties(_ jpeg: Data) throws -> [CFString: Any] {
        let source = try XCTUnwrap(CGImageSourceCreateWithData(jpeg as CFData, nil))
        return (CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]) ?? [:]
    }

    private func longSide(_ jpeg: Data) throws -> Int {
        let p = try properties(jpeg)
        let w = (p[kCGImagePropertyPixelWidth] as? Int) ?? 0
        let h = (p[kCGImagePropertyPixelHeight] as? Int) ?? 0
        return max(w, h)
    }

    func testFixtureReallyCarriesLocationAndCamera() throws {
        let p = try properties(try photoWithMetadata())
        XCTAssertNotNil(p[kCGImagePropertyGPSDictionary], "Testfoto muss einen Ort tragen, sonst prüft der Test nichts")
        XCTAssertNotNil(p[kCGImagePropertyTIFFDictionary])
    }

    func testPlatePhotoHasNoLocationNoCameraDataAndAtMost1280() throws {
        let original = try XCTUnwrap(UIImage(data: try photoWithMetadata()))
        let sent = try XCTUnwrap(ImagePrep.uploadJPEG(original, fine: false))
        let p = try properties(sent)
        XCTAssertNil(p[kCGImagePropertyGPSDictionary], "Ort darf nicht mitgehen")
        let tiff = p[kCGImagePropertyTIFFDictionary] as? [CFString: Any]
        XCTAssertNil(tiff?[kCGImagePropertyTIFFMake], "Kamera-Hersteller darf nicht mitgehen")
        XCTAssertNil(tiff?[kCGImagePropertyTIFFModel], "Kamera-Modell darf nicht mitgehen")
        let exif = p[kCGImagePropertyExifDictionary] as? [CFString: Any]
        XCTAssertNil(exif?[kCGImagePropertyExifDateTimeOriginal], "Aufnahmezeit darf nicht mitgehen")
        XCTAssertNil(exif?[kCGImagePropertyExifLensModel])
        XCTAssertLessThanOrEqual(try longSide(sent), 1280)
        XCTAssertGreaterThan(try longSide(sent), 0)
    }

    func testFineDetailPhotoHasNoLocationAndAtMost2048() throws {
        let original = try XCTUnwrap(UIImage(data: try photoWithMetadata()))
        let sent = try XCTUnwrap(ImagePrep.uploadJPEG(original, fine: true))
        let p = try properties(sent)
        XCTAssertNil(p[kCGImagePropertyGPSDictionary])
        XCTAssertNil((p[kCGImagePropertyTIFFDictionary] as? [CFString: Any])?[kCGImagePropertyTIFFModel])
        XCTAssertLessThanOrEqual(try longSide(sent), 2048)
        XCTAssertGreaterThan(try longSide(sent), 1280, "fein heißt größer als das Teller-Foto")
    }

    /// Der Satz an der Kamera nennt genau diese Grenzen (GP-0201/0228); ändert jemand die Zahlen, fällt der Test.
    func testCameraSentenceNamesTheseLimits() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let de = try String(contentsOf: app.appendingPathComponent("Resources/de.lproj/Localizable.strings"), encoding: .utf8)
        func value(_ key: String) -> String? {
            de.split(separator: "\n").first { $0.hasPrefix("\"\(key)\" = ") }.map(String.init)
        }
        XCTAssertTrue(try XCTUnwrap(value("gp201.capture.privacy")).contains("1280 Pixel"))
        XCTAssertTrue(try XCTUnwrap(value("gp201.capture.privacy.fine")).contains("2048 Pixel"))
        XCTAssertTrue(try XCTUnwrap(value("gp201.capture.privacy")).contains("ohne Ort und Kameradaten"))
    }
}
