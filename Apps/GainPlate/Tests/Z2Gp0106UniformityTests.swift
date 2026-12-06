import XCTest
@testable import GainPlate

/// GP-0106 (D276): Einheitlichkeitstest Stufe 2. Alle Quelldateien `Z2*.swift` und `New*.swift` unter `Sources/` nehmen
/// Farben, Abstände, Radien und Schriften aus `SurfaceStyle` (z. B. `style.spacing.m`, `style.cardRadius`,
/// `style.primaryText.color`), keine festen Werte im Code. Der Test liest den Quelltext, findet also auch neue Dateien
/// aus anderen Paketen von selbst; ein Verstoß nennt `Datei:Zeile`, die Regel und die Zeile.
///
/// Erlaubt ohne Eintrag: Abstände 0 bis 2 (Haarlinien, Innenabstand eines Rings), Radius 0, Text-Stile (`.title`, `.body`).
/// Alles andere Feste braucht einen Eintrag in `exceptions` mit Begründung, oder besser den Wert aus `SurfaceStyle`.
final class Z2Gp0106UniformityTests: XCTestCase {
    struct Finding: Equatable, CustomStringConvertible {
        let file: String
        let line: Int
        let rule: String
        let code: String
        var description: String { "\(file):\(line) [\(rule)] \(code)" }
    }

    struct Exception {
        let file: String
        /// Teil der Zeile, der die Ausnahme trifft (unabhängig von der Zeilennummer, damit Umbauten sie nicht lösen).
        let snippet: String
        let reason: String
    }

    private static let colorNames = "red|orange|yellow|green|blue|pink|purple|gray|black|white|cyan|mint|teal|indigo|brown"

    /// Regel, Muster, Hinweis (was stattdessen zu nehmen ist).
    static let rules: [(name: String, pattern: NSRegularExpression, hint: String)] = [
        ("Farbe",
         try! NSRegularExpression(pattern: #"Color\((red|white|hue|uiColor|_)\s*:|UIColor\(|\bColor\(""#
            + #"|0x[0-9A-Fa-f]{6,8}\b|Color\.("# + colorNames + #")\b"#
            + #"|\.(foregroundStyle|foregroundColor|fill|tint|background|stroke)\(\.("# + colorNames + #")\)"#),
         "Farbe aus SurfaceStyle nehmen (z. B. style.primaryText.color, style.cardBorder.color)"),
        ("Abstand",
         try! NSRegularExpression(pattern: #"\.padding\((?:[^)]*?,\s*)?(?![0-2](?:\.\d+)?\s*\))\d"#),
         "Abstand aus style.spacing nehmen (xs, s, m, l, xl)"),
        ("Abstand",
         try! NSRegularExpression(pattern: #"spacing:\s*(?![0-2](?:\.\d+)?\s*[,)])\d"#),
         "Abstand aus style.spacing nehmen (xs, s, m, l, xl)"),
        ("Radius",
         try! NSRegularExpression(pattern: #"cornerRadius:\s*(?!0\s*[,)])\d"#),
         "Radius aus style.cardRadius oder style.buttonRadius nehmen"),
        ("Schrift",
         try! NSRegularExpression(pattern: #"\.system\(size:\s*\d"#),
         "Text-Stil nehmen (.title, .body, theme.font) statt fester Größe"),
    ]

    /// Begründete Ausnahmen. Neue Einträge nur, wenn `SurfaceStyle` den Wert (noch) nicht hat; dann im PR vermerken.
    static let exceptions: [Exception] = [
        // Anzeigezahlen und große Symbole: SurfaceStyle hat noch keine Schriftgrößen (nur `numberDesign`).
        Exception(file: "NewBarcodeFlowView.swift", snippet: ".system(size: 44", reason: "Anzeigezahl, kein Größenwert in SurfaceStyle"),
        Exception(file: "NewMealSummaryHeader.swift", snippet: ".system(size: 40", reason: "Anzeigezahl, kein Größenwert in SurfaceStyle"),
        Exception(file: "NewTodayView.swift", snippet: ".system(size: 44", reason: "Anzeigezahl, kein Größenwert in SurfaceStyle"),
        Exception(file: "NewProgressView.swift", snippet: ".system(size: 40", reason: "Anzeigezahl, kein Größenwert in SurfaceStyle"),
        Exception(file: "NewQuickSheets.swift", snippet: ".system(size: 40", reason: "Anzeigezahl, kein Größenwert in SurfaceStyle"),
        Exception(file: "NewQuickSheets.swift", snippet: ".system(size: 60", reason: "Anzeigezahl, kein Größenwert in SurfaceStyle"),
        Exception(file: "NewSearchSheet.swift", snippet: ".system(size: 36", reason: "Symbolgröße, kein Größenwert in SurfaceStyle"),
        Exception(file: "NewPhotoIntroView.swift", snippet: ".system(size: 56", reason: "Symbolgröße, kein Größenwert in SurfaceStyle"),
        Exception(file: "Z2PhotoPrivacyPage.swift", snippet: ".system(size: 44", reason: "Symbolgröße, kein Größenwert in SurfaceStyle"),
        // Kleiner Innenradius und Zwischenabstände, die Stufe 1 und 2 teilen (Stufe 1 bleibt unverändert; SurfaceStyle hat
        // weder einen kleinen Radius noch Abstände zwischen den Stufen der Leiste).
        Exception(file: "NewTodayView.swift", snippet: "cornerRadius: 10", reason: "kleiner Innenradius, Stufe 1 unverändert, kein Wert in SurfaceStyle"),
        Exception(file: "NewProgressView.swift", snippet: "cornerRadius: 10", reason: "kleiner Innenradius, Stufe 1 unverändert, kein Wert in SurfaceStyle"),
        Exception(file: "NewTodayView.swift", snippet: "HStack(spacing: 3)", reason: "Stufe-1-Maß, nicht auf der Leiste"),
        Exception(file: "NewProgressView.swift", snippet: "HStack(spacing: 3)", reason: "Stufe-1-Maß, nicht auf der Leiste"),
        Exception(file: "NewTodayPages.swift", snippet: "HStack(spacing: 6)", reason: "Stufe-1-Maß, nicht auf der Leiste"),
        Exception(file: "NewQuickSheets.swift", snippet: "firstTextBaseline, spacing: 6", reason: "Stufe-1-Maß, nicht auf der Leiste"),
        // Kleine Maße der Tageswertung und des Schnell-Eintrags (GP-0118, GP-0109): kein Wert in SurfaceStyle, Aussehen unverändert.
        Exception(file: "NewDayScoreViews.swift", snippet: "HStack(spacing: 3)", reason: "Zwischenraum der Wertungs-Striche, kein Wert in SurfaceStyle"),
        Exception(file: "NewDayScoreViews.swift", snippet: "cornerRadius: 2", reason: "Radius eines schmalen Wertungs-Strichs, kein Wert in SurfaceStyle"),
        Exception(file: "Z2QuickEntryView.swift", snippet: "firstTextBaseline, spacing: 8", reason: "Zwischenraum Zahl und Einheit, kein Wert in SurfaceStyle"),
        Exception(file: "Z2QuickEntryView.swift", snippet: "cornerRadius: 12", reason: "Radius der Auswahl-Chips, kein Wert in SurfaceStyle"),
        // Farben ohne Platz in SurfaceStyle.
        Exception(file: "Z2MicroRings.swift", snippet: "SurfaceColor(light: 0x", reason: "Zusatzfarben der Mikro-Ringe (Ballaststoffe, Zucker, Rest), SurfaceStyle hat nur drei Nährwert-Farben; Kontrast in Z2MicroRingsTests"),
        Exception(file: "NewProfileView.swift", snippet: "Color.red", reason: "Systemfarbe für Löschen (Warnfarbe), SurfaceStyle hat keine Fehlerfarbe"),
        Exception(file: "NewNutritionGoalsSection.swift", snippet: ".foregroundStyle(.orange)", reason: "Hinweisfarbe bei begrenztem Wert, SurfaceStyle hat keine Hinweisfarbe"),
    ]

    // MARK: Prüflogik

    /// Verstöße in einem Text. Kommentarzeilen und Zeilenenden nach „ // “ zählen nicht.
    static func findings(in text: String, file: String, exceptions: [Exception] = Z2Gp0106UniformityTests.exceptions) -> [Finding] {
        var result: [Finding] = []
        for (index, raw) in text.components(separatedBy: .newlines).enumerated() {
            let trimmed = raw.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("//") { continue }
            let code = raw.components(separatedBy: " // ").first ?? raw
            let range = NSRange(code.startIndex..., in: code)
            guard let rule = rules.first(where: { $0.pattern.firstMatch(in: code, range: range) != nil }) else { continue }
            if exceptions.contains(where: { $0.file == file && code.contains($0.snippet) }) { continue }
            result.append(Finding(file: file, line: index + 1, rule: "\(rule.name): \(rule.hint)", code: trimmed))
        }
        return result
    }

    static func isChecked(_ name: String) -> Bool {
        name.hasSuffix(".swift") && (name.hasPrefix("Z2") || name.hasPrefix("New"))
    }

    private var sourcesURL: URL {
        // …/Apps/GainPlate/Tests/<Datei> -> …/Apps/GainPlate/Sources
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
    }

    // MARK: Der eigentliche Test

    func testZ2AndNewFilesUseOnlySurfaceStyleValues() throws {
        guard let walker = FileManager.default.enumerator(at: sourcesURL, includingPropertiesForKeys: nil) else {
            return XCTFail("Sources-Ordner nicht lesbar: \(sourcesURL.path)")
        }
        var checked = 0
        var found: [Finding] = []
        for case let url as URL in walker where Self.isChecked(url.lastPathComponent) {
            checked += 1
            let text = try String(contentsOf: url, encoding: .utf8)
            found += Self.findings(in: text, file: url.lastPathComponent)
        }
        XCTAssertGreaterThan(checked, 40, "Zu wenige Z2*/New*-Dateien gefunden; Pfad stimmt nicht?")
        let list = found.map { $0.description }.joined(separator: "\n")
        XCTAssertTrue(found.isEmpty,
                      "Feste Werte in Stufe-2-Seiten (nehmt sie aus SurfaceStyle, oder tragt eine begründete Ausnahme in Z2Gp0106UniformityTests.exceptions ein):\n\(list)")
    }

    func testEveryExceptionHasReason() {
        for item in Self.exceptions {
            XCTAssertFalse(item.reason.isEmpty, "Ausnahme ohne Begründung: \(item.file) \(item.snippet)")
            XCTAssertTrue(Self.isChecked(item.file), "Ausnahme für eine Datei, die gar nicht geprüft wird: \(item.file)")
        }
    }

    func testCheckedFilesIncludeViewsFolder() throws {
        let views = sourcesURL.appendingPathComponent("Views")
        let names = try FileManager.default.contentsOfDirectory(atPath: views.path).filter { Self.isChecked($0) }
        XCTAssertTrue(names.contains("NewTodayView.swift"))
        XCTAssertFalse(names.isEmpty)
    }

    // MARK: Beweis, dass die Prüfung greift

    private func hits(_ code: String) -> [Int] { Self.findings(in: code, file: "X.swift", exceptions: []).map(\.line) }

    func testFlagsFixedColors() {
        XCTAssertEqual(hits("a\n.foregroundStyle(Color(red: 0.1, green: 0.2, blue: 0.3))"), [2])
        XCTAssertEqual(hits("let c = SurfaceColor(light: 0x1E4D3A, dark: 0x8FD1AE)"), [1])
        XCTAssertEqual(hits(".background(Color(uiColor: .tertiarySystemFill), in: Circle())"), [1])
        XCTAssertEqual(hits(".foregroundStyle(destructive ? Color.red : x)"), [1])
        XCTAssertEqual(hits(".foregroundStyle(.orange)"), [1])
    }

    func testFlagsFixedSpacingRadiusAndFont() {
        XCTAssertEqual(hits(".padding(13)"), [1])
        XCTAssertEqual(hits(".padding(.horizontal, 10)"), [1])
        XCTAssertEqual(hits("VStack(alignment: .leading, spacing: 12) {"), [1])
        XCTAssertEqual(hits("RoundedRectangle(cornerRadius: 10)"), [1])
        XCTAssertEqual(hits(".font(.system(size: 17, weight: .bold))"), [1])
    }

    func testAllowsTokensHairlinesAndComments() {
        XCTAssertEqual(hits(".padding(style.spacing.m)"), [])
        XCTAssertEqual(hits(".padding(.horizontal, style.spacing.s)"), [])
        XCTAssertEqual(hits(".padding(.vertical, 2)"), [])
        XCTAssertEqual(hits(".padding(1.5)"), [])
        XCTAssertEqual(hits(".padding(0)"), [])
        XCTAssertEqual(hits("VStack(spacing: 0) {"), [])
        XCTAssertEqual(hits("HStack(alignment: .firstTextBaseline, spacing: 2) {"), [])
        XCTAssertEqual(hits("RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous)"), [])
        XCTAssertEqual(hits(".font(.system(size: numberSize, weight: .bold))"), [])
        XCTAssertEqual(hits(".font(.title2.weight(.bold))"), [])
        XCTAssertEqual(hits("// früher .padding(13) und 0x112233"), [])
        XCTAssertEqual(hits("let x = 1 // .padding(13)"), [])
        XCTAssertEqual(hits(".background(Color.clear)"), [])
    }

    func testExceptionSilencesOnlyItsFileAndSnippet() {
        let code = ".font(.system(size: 44, weight: .bold))"
        let rule = [Exception(file: "A.swift", snippet: ".system(size: 44", reason: "Test")]
        XCTAssertEqual(Self.findings(in: code, file: "A.swift", exceptions: rule), [])
        XCTAssertEqual(Self.findings(in: code, file: "B.swift", exceptions: rule).count, 1)
        XCTAssertEqual(Self.findings(in: ".font(.system(size: 20))", file: "A.swift", exceptions: rule).count, 1)
    }

    func testMessageNamesFileAndLine() {
        let found = Self.findings(in: "ok\n.padding(13)", file: "Z2Neu.swift", exceptions: [])
        XCTAssertEqual(found.count, 1)
        XCTAssertTrue(found[0].description.hasPrefix("Z2Neu.swift:2 [Abstand"))
    }
}
