import XCTest
import PhotoCore
import UIKit
@testable import GainPlate

/// GP-0093 (D263): Hilfe-Artikel zu Wochenstreifen, Ursprungswerten, Tempo, BMI und Fotos-Datenschutz.
/// Nur Stufe 2 der neuen Oberfläche, nur wo es die Funktion gibt, im Schutzfall nur der Fotos-Artikel, DE + EN,
/// höchstens vier Sätze, keine Zusagen, Aussagen zu den Fotos stimmen mit dem Code überein.
final class Z2Gp0093HelpArticlesTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func answers(_ goal: String, ed: String = "no") -> OnboardingAnswers {
        let year = Calendar.current.component(.year, from: .now) - 30
        return OnboardingAnswers(values: [
            "goal": goal, "sex": "male", "birthYear": String(year), "height": "180", "weight": "70",
            "activity": "medium", "trainingDays": "4", "edHistory": ed, "target": "75"
        ])
    }

    private func plan(ed: String = "no") -> GainPlan {
        let input = answers(NewQuestionnaire.buildRaw, ed: ed)
        let normalized: OnboardingAnswers = NewQuestionnaire.planAnswers(input)
        return P8Questionnaire.adjust(GainPlan.make(from: normalized, now: now), answers: input)
    }

    private func defaults(newSurface: Bool?, stage2: Bool?, pace: Bool = false) -> UserDefaults {
        let d = UserDefaults(suiteName: "gp0093-" + UUID().uuidString)!
        if let newSurface { d.set(newSurface, forKey: NewSurface.defaultsKey) }
        if let stage2 { d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey) }
        if pace { d.set("YES", forKey: Z2Pace.defaultsKey) }
        return d
    }

    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    private let all: [HelpCenter.Article] = [.weekStrip, .originValues, .pace, .bmi, .photoPrivacy]

    // MARK: Sichtbarkeit

    func testOnlyStage2OfNewSurface() {
        let p = plan()
        let on = defaults(newSurface: true, stage2: true, pace: true)
        for article in all { XCTAssertTrue(Z2Help.isVisible(article, plan: p, defaults: on), article.rawValue) }
        let stage1 = defaults(newSurface: true, stage2: false, pace: true)
        let oldSurface = defaults(newSurface: false, stage2: true, pace: true)
        for article in all {
            XCTAssertFalse(Z2Help.isVisible(article, plan: p, defaults: stage1), "Stufe 1: \(article.rawValue)")
            XCTAssertFalse(Z2Help.isVisible(article, plan: p, defaults: oldSurface), "alte Oberfläche: \(article.rawValue)")
        }
    }

    func testStage2FollowsSurfaceStyleDefault() {
        let unset = defaults(newSurface: true, stage2: nil)
        XCTAssertEqual(Z2Help.isStage2(defaults: unset), SurfaceStyle.isStage2(defaults: unset))
    }

    func testPaceArticleOnlyWhereThePaceCardExists() {
        let p = plan()
        XCTAssertFalse(Z2Help.isVisible(.pace, plan: p, defaults: defaults(newSurface: true, stage2: true, pace: false)),
                       "ohne Tempo-Karte kein Tempo-Artikel")
        XCTAssertFalse(Z2Help.isVisible(.pace, plan: nil, defaults: defaults(newSurface: true, stage2: true, pace: true)))
        // Halten: kein Tempo.
        var holding = p
        holding.currentPhase = .maintain
        XCTAssertFalse(Z2Help.isVisible(.pace, plan: holding, defaults: defaults(newSurface: true, stage2: true, pace: true)))
    }

    func testProtectionKeepsOnlyThePhotoArticle() {
        let protected = plan(ed: "yes")
        let on = defaults(newSurface: true, stage2: true, pace: true)
        XCTAssertTrue(Protection(plan: protected).isActive)
        for article in [HelpCenter.Article.weekStrip, .originValues, .pace, .bmi] {
            XCTAssertFalse(Z2Help.isVisible(article, plan: protected, defaults: on), article.rawValue)
        }
        XCTAssertTrue(Z2Help.isVisible(.photoPrivacy, plan: protected, defaults: on))
    }

    func testFewNumbersViewHidesNumberArticles() {
        let p = plan()
        let on = defaults(newSurface: true, stage2: true, pace: true)
        on.set(true, forKey: ProtectionDefaults.fewNumbersKey)
        for article in [HelpCenter.Article.weekStrip, .originValues, .pace, .bmi] {
            XCTAssertFalse(Z2Help.isVisible(article, plan: p, defaults: on), article.rawValue)
        }
        XCTAssertTrue(Z2Help.isVisible(.photoPrivacy, plan: p, defaults: on))
    }

    func testOtherArticlesAreNotAffected() {
        let off = defaults(newSurface: false, stage2: false)
        for article in HelpCenter.Article.allCases where !all.contains(article) {
            XCTAssertTrue(Z2Help.isVisible(article, plan: plan(), defaults: off), article.rawValue)
        }
    }

    // MARK: Texte

    func testEveryTextExistsInGermanAndEnglishAndIsHonest() throws {
        for language in ["de", "en"] {
            let strings = try table(language)
            for article in all {
                for part in ["title", "body", "where"] {
                    let key = Z2Help.key(article, part)
                    let value = try XCTUnwrap(strings[key], "\(language) \(key)")
                    XCTAssertFalse(value.isEmpty, "\(language) \(key)")
                }
                let body = try XCTUnwrap(strings[Z2Help.key(article, "body")])
                let n = Z2CoverageHelpLengthTests.sentenceCount(body)
                XCTAssertLessThanOrEqual(n, 4, "\(language) \(article.rawValue): \(n) Sätze")
                for part in ["title", "body", "where"] {
                    let text = try XCTUnwrap(strings[Z2Help.key(article, part)]).lowercased()
                    for word in ["garantiert", "guaranteed", "ca.", "wirst erreichen", "you will reach"] {
                        XCTAssertFalse(text.contains(word), "\(language) \(article.rawValue) \(part): \(word)")
                    }
                }
            }
        }
    }

    func testArticlesResolveToRealTextsOnStage2() {
        for article in all {
            XCTAssertFalse(article.title.isEmpty, article.rawValue)
            XCTAssertFalse(article.title.hasPrefix("ns."), article.rawValue)
            XCTAssertFalse(article.body.hasPrefix("ns."), article.rawValue)
            XCTAssertFalse(article.whereToFind.hasPrefix("ns."), article.rawValue)
            XCTAssertFalse(article.symbol == "questionmark.circle", article.rawValue)
        }
    }

    func testPaceAndBmiArticlesStateTheLimits() throws {
        let de = try table("de")
        let pace = try XCTUnwrap(de[Z2Help.key(.pace, "body")])
        XCTAssertTrue(pace.contains("keine Zusage"))
        let bmi = try XCTUnwrap(de[Z2Help.key(.bmi, "body")])
        XCTAssertTrue(bmi.contains("keine Diagnose"))
        XCTAssertTrue(bmi.contains("Ärztin oder deinem Arzt"))
    }

    // MARK: Fotos-Datenschutz: Aussagen am Code

    func testPhotoArticleMentionsConsentAndWhatLeaves() throws {
        let de = try table("de")
        let body = try XCTUnwrap(de[Z2Help.key(.photoPrivacy, "body")])
        for part in ["zugestimmt", "bis zu vier Fotos", "2048 Pixel", "ohne Ort und Kameradaten", "gerundete offene Tageswerte",
                     "Tiefensensor (Test)", "Region, App-Schlüssel und eine zufällige Geräte-Kennung bleiben beim Vermittler",
                     "Beim KI-Dienst", "Vorschaubild", "640 Pixel", "Sicherung", "14 Tage", "nicht zur Auswertung gesendet"] {
            XCTAssertTrue(body.contains(part), part)
        }
        XCTAssertFalse(body.contains("1280"), "1280 gilt nur fürs Teller-Foto, der Artikel nennt die Obergrenze 2048")
        let en = try table("en")
        let bodyEN = try XCTUnwrap(en[Z2Help.key(.photoPrivacy, "body")])
        for part in ["up to four photos", "2048 pixels", "depth sensor (test)", "640 pixels", "14 days", "intermediary"] {
            XCTAssertTrue(bodyEN.contains(part), part)
        }
        // Keine Pauschalsätze (MESSLATTE A17).
        for word in ["niemand", "bleibt auf dem iPhone", "vollständig privat", "no one else", "nobody"] {
            XCTAssertFalse(body.contains(word) || bodyEN.contains(word), word)
        }
    }

    /// Schutzfall: Fortschrittsfotos sind ausgeblendet; „Wo“ nennt nur das Essensfoto, der Text beginnt mit „Falls …“.
    func testProtectionVariantOfPhotoArticle() throws {
        let on = defaults(newSurface: true, stage2: true)
        let normal = plan()
        let protected = plan(ed: "yes")
        XCTAssertTrue(Z2Help.isProtected(plan: protected, defaults: on))
        XCTAssertFalse(Z2Help.isProtected(plan: normal, defaults: on))
        for language in ["de", "en"] {
            let strings = try table(language)
            let body = try XCTUnwrap(strings[Z2Help.key(.photoPrivacy, "body.protected")])
            let whereLine = try XCTUnwrap(strings[Z2Help.key(.photoPrivacy, "where.protected")])
            XCTAssertLessThanOrEqual(Z2CoverageHelpLengthTests.sentenceCount(body), 4, language)
            XCTAssertTrue(body.hasPrefix(language == "de" ? "Falls du Fortschrittsfotos gemacht hast, " : "If you have taken progress photos, "), language)
            XCTAssertEqual(whereLine, language == "de" ? "Foto: Essen schätzen" : "Photo: estimate a meal")
            XCTAssertFalse(whereLine.contains(language == "de" ? "Fortschritt" : "Progress"), language)
        }
        XCTAssertEqual(HelpCenter.Article.photoPrivacy.whereText(plan: protected, defaults: on), T(Z2Help.key(.photoPrivacy, "where.protected")))
        XCTAssertEqual(HelpCenter.Article.photoPrivacy.bodyText(plan: protected, defaults: on), T(Z2Help.key(.photoPrivacy, "body.protected")))
        XCTAssertEqual(HelpCenter.Article.photoPrivacy.whereText(plan: normal, defaults: on), HelpCenter.Article.photoPrivacy.whereToFind)
        XCTAssertEqual(HelpCenter.Article.photoPrivacy.bodyText(plan: normal, defaults: on), HelpCenter.Article.photoPrivacy.body)
        XCTAssertEqual(HelpCenter.Article.bmi.bodyText(plan: protected, defaults: on), HelpCenter.Article.bmi.body)
    }

    /// „höchstens 2048 Pixel“: Speisekarte, Packung, Rezept und eigenes Lebensmittel senden mit `fine: true`
    /// (`PhotoModes.swift:60`, `P2OwnFoodPhoto.swift:27`); das Teller-Foto mit 1280.
    func testUploadImagesAreAtMost2048Pixels() throws {
        let image = ImagePrep.placeholder(color: .orange, size: CGSize(width: 4000, height: 3000))
        for (fine, limit) in [(false, 1280.0), (true, 2048.0)] {
            let jpeg = try XCTUnwrap(ImagePrep.uploadJPEG(image, fine: fine))
            let small = try XCTUnwrap(UIImage(data: jpeg))
            XCTAssertLessThanOrEqual(max(small.size.width * small.scale, small.size.height * small.scale), limit, "fine=\(fine)")
        }
        XCTAssertTrue(Recipe.scanConfig(mode: .menu).sendsFineDetail)
        XCTAssertTrue(OwnFoodPhoto.scanConfig().sendsFineDetail)
        XCTAssertFalse(Recipe.scanConfig(remainingKcal: 1, remainingProtein: 1).sendsFineDetail)
        // Vorschaubild beim Eintrag: bis 640 Pixel.
        let thumb = try XCTUnwrap(UIImage(data: try XCTUnwrap(ImagePrep.thumbnailJPEG(image))))
        XCTAssertLessThanOrEqual(max(thumb.size.width * thumb.scale, thumb.size.height * thumb.scale), 640)
    }

    /// „gerundete offene Tageswerte“, nur diese Felder von GainPlate selbst (Gewicht, Alter, Ziel nicht).
    func testAnalysisContextHasOnlyRoundedOpenValues() {
        let context = Recipe.analysisContext(remainingKcal: 812.7, remainingProtein: 41.9)
        XCTAssertEqual(context, ["remaining_kcal": "812", "remaining_protein": "41"])
        XCTAssertEqual(Recipe.analysisContext(remainingKcal: -50, remainingProtein: -3)["remaining_kcal"], "0")
        XCTAssertEqual(Set(Recipe.analysisContext(remainingKcal: 1, remainingProtein: 1, isText: true).keys),
                       ["remaining_kcal", "remaining_protein", "input"])
    }
}
