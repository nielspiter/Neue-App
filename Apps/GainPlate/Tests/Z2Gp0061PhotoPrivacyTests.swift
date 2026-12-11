import XCTest
@testable import GainPlate

/// GP-0061 (D231): Seite vor dem ersten Fortschrittsfoto – nur Stufe 2, nur vor dem ersten Foto, nur einmal; Texte DE + EN.
final class Z2Gp0061PhotoPrivacyTests: XCTestCase {
    private func defaults(_ name: String, newSurface: Bool?, stage2: Bool?) -> UserDefaults {
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        if let newSurface { d.set(newSurface, forKey: NewSurface.defaultsKey) }
        if let stage2 { d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey) }
        return d
    }

    func testOnlyStage2OfNewSurface() {
        let on = defaults("gp0061.on", newSurface: true, stage2: true)
        XCTAssertTrue(Z2PhotoPrivacy.shows(photoCount: 0, defaults: on))
        XCTAssertFalse(Z2PhotoPrivacy.shows(photoCount: 0, defaults: defaults("gp0061.s1", newSurface: true, stage2: false)),
                       "Stufe 1 fügt Fotos wie bisher direkt hinzu")
        XCTAssertFalse(Z2PhotoPrivacy.shows(photoCount: 0, defaults: defaults("gp0061.old", newSurface: false, stage2: true)),
                       "alte Oberfläche bleibt unverändert")
    }

    func testStage2FollowsSurfaceStyleDefault() {
        // Ohne gespeicherte Wahl gilt der Ab-Werk-Wert aus `SurfaceStyle.isStage2` (Befund B), nie der Schlüssel roh.
        let unset = defaults("gp0061.unset", newSurface: true, stage2: nil)
        XCTAssertEqual(Z2PhotoPrivacy.isStage2(defaults: unset), SurfaceStyle.isStage2(defaults: unset))
        XCTAssertEqual(Z2PhotoPrivacy.shows(photoCount: 0, defaults: unset), SurfaceStyle.isStage2(defaults: unset))
    }

    func testOnlyBeforeTheFirstPhoto() {
        let on = defaults("gp0061.first", newSurface: true, stage2: true)
        XCTAssertTrue(Z2PhotoPrivacy.shows(photoCount: 0, defaults: on))
        XCTAssertFalse(Z2PhotoPrivacy.shows(photoCount: 1, defaults: on))
        XCTAssertFalse(Z2PhotoPrivacy.shows(photoCount: 5, defaults: on))
    }

    func testOnlyOnceAfterConfirming() {
        let on = defaults("gp0061.once", newSurface: true, stage2: true)
        XCTAssertTrue(Z2PhotoPrivacy.shows(photoCount: 0, defaults: on), "Schließen ohne Bestätigen merkt nichts")
        Z2PhotoPrivacy.markSeen(defaults: on)
        XCTAssertFalse(Z2PhotoPrivacy.shows(photoCount: 0, defaults: on))
        XCTAssertTrue(on.bool(forKey: Z2PhotoPrivacy.seenKey))
    }

    private func table(_ lang: String) throws -> Bundle {
        let bundle = Bundle(for: PlanStore.self)
        let path: String = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
        return try XCTUnwrap(Bundle(path: path), lang)
    }

    func testTextsExistInGermanAndEnglish() throws {
        XCTAssertEqual(Z2PhotoPrivacy.sections.count, 3)
        for lang in ["de", "en"] {
            let strings: Bundle = try table(lang)
            for key in Z2PhotoPrivacy.textKeys + ["photos.private.s2"] {
                let value: String = strings.localizedString(forKey: key, value: "__fehlt__", table: nil)
                XCTAssertNotEqual(value, "__fehlt__", "\(lang): \(key)")
                XCTAssertFalse(value.isEmpty, "\(lang): \(key)")
            }
        }
    }

    func testNoBlanketPrivacySentence() throws {
        // MESSLATTE A17: kein Pauschalsatz („Deine Daten sind sicher“, „bleibt auf dem iPhone“, „niemand außer dir“).
        let banned: [String] = ["sind sicher", "ist sicher", "in Sicherheit", "bleibt auf dem iPhone", "bleiben auf dem iPhone", "niemand", "nur du",
                                "safe", "secure", "stays on your iPhone", "stay on your iPhone", "no one", "only you",
                                "nur in GainPlate", "only in GainPlate", "nur in Kalorama", "only in Kalorama", "verlassen sie nur", "only leave", "außerhalb", "outside"]
        for lang in ["de", "en"] {
            let strings: Bundle = try table(lang)
            for key in Z2PhotoPrivacy.textKeys + ["photos.private.s2"] {
                let value: String = strings.localizedString(forKey: key, value: "", table: nil)
                for word in banned {
                    XCTAssertFalse(value.localizedCaseInsensitiveContains(word), "\(lang): \(key) enthält „\(word)“")
                }
            }
        }
        // Die Einschränkungen stehen ausdrücklich da: iPhone-Sicherung und keine eigene Sperre.
        let de: Bundle = try table("de"), en: Bundle = try table("en")
        func text(_ b: Bundle, _ key: String) -> String { b.localizedString(forKey: key, value: "", table: nil) }
        XCTAssertTrue(text(de, "photos.privacyPage.who.text").contains("iCloud"))
        XCTAssertTrue(text(de, "photos.privacyPage.who.text").contains("automatisch"))
        XCTAssertTrue(text(de, "photos.privacyPage.who.text").contains("keine eigene Sperre"))
        XCTAssertTrue(text(en, "photos.privacyPage.who.text").contains("automatically"))
        // Dateischutz nur mit Gerätecode.
        XCTAssertTrue(text(de, "photos.privacyPage.where.text").contains("Code eingerichtet"))
        XCTAssertTrue(text(en, "photos.privacyPage.where.text").contains("passcode"))
        XCTAssertTrue(text(de, "photos.privacyPage.delete.text").contains("Sicherungsdateien"))
        // Stufe-2-Satz unter der Karte nennt den Löschweg im Profil, nicht „Plan › App und Daten“.
        XCTAssertTrue(text(de, "photos.private.s2").contains("Profil"))
        XCTAssertFalse(text(de, "photos.private.s2").contains("Plan ›"))
        XCTAssertTrue(text(en, "photos.private.s2").contains("Profile"))
    }

    func testCaptionOnlyChangesInStage2() {
        let on = defaults("gp0061.cap.on", newSurface: true, stage2: true)
        XCTAssertEqual(Z2PhotoPrivacy.caption(defaults: on), T("photos.private.s2"))
        XCTAssertEqual(Z2PhotoPrivacy.caption(defaults: defaults("gp0061.cap.s1", newSurface: true, stage2: false)),
                       T("photos.private"), "Stufe 1 bleibt beim alten Satz")
        XCTAssertEqual(Z2PhotoPrivacy.caption(defaults: defaults("gp0061.cap.old", newSurface: false, stage2: true)),
                       T("photos.private"), "alte Oberfläche bleibt beim alten Satz")
    }

    func testDeleteAllResetsSeenSoThePageComesBack() {
        // `AppDataScreen.deleteAllData` entfernt jeden Schlüssel aus `Z2PhotoPrivacy.deleteAllKeys`.
        XCTAssertTrue(Z2PhotoPrivacy.deleteAllKeys.contains(Z2PhotoPrivacy.seenKey))
        let on = defaults("gp0061.delete", newSurface: true, stage2: true)
        Z2PhotoPrivacy.markSeen(defaults: on)
        XCTAssertFalse(Z2PhotoPrivacy.shows(photoCount: 0, defaults: on))
        Z2PhotoPrivacy.deleteAllKeys.forEach { on.removeObject(forKey: $0) }
        XCTAssertTrue(Z2PhotoPrivacy.shows(photoCount: 0, defaults: on), "nach dem Löschen kommt die Seite wieder")
    }
}
