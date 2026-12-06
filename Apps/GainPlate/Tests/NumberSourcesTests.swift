import XCTest
import PhotoCore
@testable import GainPlate

/// Messlatte Nr. 38 (4.12.2026): Jede Ernährungs- oder Gesundheitszahl hat in „Quellen und Methoden“ eine prüfbare
/// Quelle (DOI oder Adresse) oder heißt ausdrücklich „eigene Festlegung“ („own choice“). Die Zahlen selbst bleiben,
/// wie sie sind; der Test hält fest, dass Text und Wert zusammenpassen.
final class NumberSourcesTests: XCTestCase {
    private static let sourcePattern: NSRegularExpression = {
        // swiftlint:disable:next force_try
        try! NSRegularExpression(pattern: "doi:10\\.\\d{4,9}/\\S+|https://\\S+|eigene Festlegung|own choice",
                                 options: [.caseInsensitive])
    }()

    private func table(_ lang: String) throws -> Bundle {
        let bundle = Bundle(for: PlanStore.self)
        let path: String = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
        return try XCTUnwrap(Bundle(path: path), lang)
    }

    func testEverySourceTextExistsInBothLanguagesAndNamesASourceOrOwnChoice() throws {
        for lang in ["de", "en"] {
            let strings: Bundle = try table(lang)
            for key in NumberSources.textKeys {
                let value: String = strings.localizedString(forKey: key, value: "__fehlt__", table: nil)
                XCTAssertNotEqual(value, "__fehlt__", "\(lang): \(key)")
                XCTAssertFalse(value.isEmpty, "\(lang): \(key)")
            }
            for key in NumberSources.bodyKeys {
                let value: String = strings.localizedString(forKey: key, value: "", table: nil)
                let range = NSRange(value.startIndex..., in: value)
                XCTAssertNotNil(Self.sourcePattern.firstMatch(in: value, range: range),
                                "\(lang): \(key) nennt weder DOI/Adresse noch „eigene Festlegung“")
            }
        }
    }

    func testNumbersWithoutAFullSourceSayOwnChoice() throws {
        let de: Bundle = try table("de")
        let en: Bundle = try table("en")
        for key in ["sources.n38.training.body", "sources.n38.fat.body"] {
            XCTAssertTrue(de.localizedString(forKey: key, value: "", table: nil).contains("eigene Festlegung innerhalb"), key)
            XCTAssertTrue(en.localizedString(forKey: key, value: "", table: nil).contains("own choice within"), key)
        }
        let deTraining: String = de.localizedString(forKey: "sources.n38.training.body", value: "", table: nil)
        XCTAssertTrue(deTraining.contains("eigene Festlegung innerhalb der Richtung aus Iraki u. a. 2019"))
        let deFat: String = de.localizedString(forKey: "sources.n38.fat.body", value: "", table: nil)
        XCTAssertTrue(deFat.contains("eigene Festlegung innerhalb von 20–35 % (EFSA 2010), knapp unter dem DGE-Richtwert 30 %"))
    }

    func testMaintainShowsACalmDoctorHintBelowBMI185() throws {
        let year = Calendar.current.component(.year, from: .now) - 30
        let maintaining: GainPlan = GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "maintain", "sex": "male", "birthYear": String(year), "height": "180",
            "weight": "58", "edHistory": "no"]))   // BMI 17,9
        XCTAssertTrue(maintaining.isMaintaining)
        XCTAssertNotNil(GoalModeText.maintainUnderweightHint(plan: maintaining, currentKg: 58))
        XCTAssertNil(GoalModeText.maintainUnderweightHint(plan: maintaining, currentKg: 70))
        for lang in ["de", "en"] {
            let value: String = try table(lang).localizedString(forKey: "g29.phase.maintain.underweight",
                                                                 value: "__fehlt__", table: nil)
            XCTAssertNotEqual(value, "__fehlt__", lang)
            for number in Self.thresholds { XCTAssertFalse(value.contains(number), "\(lang): \(number)") }
        }
    }

    func testProteinSourcesDoNotUseTheEFSAProteinArgument() throws {
        for lang in ["de", "en"] {
            let strings: Bundle = try table(lang)
            for key in ["sources.protein.body", "sources.n38.protein.body"] {
                let value: String = strings.localizedString(forKey: key, value: "", table: nil)
                XCTAssertFalse(value.contains("2557"), "\(lang): \(key)")
                XCTAssertFalse(value.contains("1,66") || value.contains("1.66"), "\(lang): \(key)")
                XCTAssertFalse(value.contains("0,83") || value.contains("0.83"), "\(lang): \(key)")
            }
        }
    }

    func testTextsMatchTheValuesInCode() throws {
        // Eiweiß je kg nach Trainingserfahrung.
        XCTAssertEqual(TrainingExperience.baseline.proteinPerKg, 1.8)
        XCTAssertEqual(TrainingExperience.effect(.noLifting, goal: .muscle).proteinPerKg, 1.6)
        XCTAssertEqual(TrainingExperience.effect(.experienced, goal: .muscle).proteinPerKg, 2.0)
        XCTAssertEqual(ProgramRules.defaultProteinPerKg, TrainingExperience.baseline.proteinPerKg)
        // ISSN 2017 (Jäger et al.): 1,4–2,0 g/kg/Tag.
        for experience in TrainingExperience.allCases {
            let perKg: Double = TrainingExperience.effect(experience, goal: .muscle).proteinPerKg
            XCTAssertGreaterThanOrEqual(perKg, 1.4, experience.rawValue)
            XCTAssertLessThanOrEqual(perKg, 2.0, experience.rawValue)
        }
        // Überschuss und Tempo: Richtung nach Iraki 2019 (Erfahrene vorsichtiger), Größe eigene Festlegung.
        let beginner = TrainingExperience.effect(.beginner, goal: .muscle)
        let experienced = TrainingExperience.effect(.experienced, goal: .muscle)
        XCTAssertEqual(beginner.surplusDelta, 50)
        XCTAssertEqual(experienced.surplusDelta, -75)
        XCTAssertEqual(beginner.paceDelta, 0.05, accuracy: 0.0001)
        XCTAssertEqual(experienced.paceDelta, -0.05, accuracy: 0.0001)
        // Fett: im EFSA-Bereich 20–35 % der Energie.
        for share in [P8Questionnaire.defaultFatShare, P8Questionnaire.enduranceFatShare] {
            XCTAssertGreaterThanOrEqual(share, 0.20)
            XCTAssertLessThanOrEqual(share, 0.35)
        }
        XCTAssertEqual(P8Questionnaire.defaultFatShare, 0.28)
        // BMI: Schutzfall unter 17,5 (ICD-10 F50.0), Zielgewichte nie unter 18,5 (WHO Untergewicht).
        XCTAssertEqual(EffectProtection.protectionBelowBMI, 17.5)
        XCTAssertEqual(LoseRules.minBMI, 18.5)

        let de: Bundle = try table("de")
        let en: Bundle = try table("en")
        let deProtein: String = de.localizedString(forKey: "sources.protein.body", value: "", table: nil)
        let enProtein: String = en.localizedString(forKey: "sources.protein.body", value: "", table: nil)
        for number in ["1,6 g", "1,8 g", "2,0 g", "28 %"] { XCTAssertTrue(deProtein.contains(number), number) }
        for number in ["1.6 g", "1.8 g", "2.0 g", "28%"] { XCTAssertTrue(enProtein.contains(number), number) }
        XCTAssertFalse(deProtein.contains("1,8 g je kg Startgewicht."), "alte Regel ohne Trainingserfahrung")
        XCTAssertTrue(de.localizedString(forKey: "sources.n38.bmi.body", value: "", table: nil).contains("17,5"))
        XCTAssertTrue(en.localizedString(forKey: "sources.n38.bmi.body", value: "", table: nil).contains("17.5"))
        // ICD-10 17,5, ICD-11 18,5, WHO Untergewicht unter 18,5 und der Grund für 17,5 im Schutzfall.
        let deBMI: String = de.localizedString(forKey: "sources.n38.bmi.body", value: "", table: nil)
        let enBMI: String = en.localizedString(forKey: "sources.n38.bmi.body", value: "", table: nil)
        for part in ["ICD-10", "F50.0", "ICD-11", "18,5", "Untergewicht", "zwischen 17,5 und 18,5"] {
            XCTAssertTrue(deBMI.contains(part), part)
        }
        for part in ["ICD-10", "F50.0", "ICD-11", "18.5", "underweight", "between 17.5 and 18.5"] {
            XCTAssertTrue(enBMI.contains(part), part)
        }
    }

    private static let thresholds: [String] = ["17,5", "17.5", "18,5", "18.5", "BMI"]

    func testProtectedVariantNamesNoWeightThreshold() throws {
        for lang in ["de", "en"] {
            let value: String = try table(lang).localizedString(forKey: "sources.n38.bmi.protected", value: "", table: nil)
            for number in Self.thresholds { XCTAssertFalse(value.contains(number), "\(lang): \(number)") }
        }
        for number in Self.thresholds { XCTAssertFalse(NumberSources.bmiProtected.contains(number), number) }
    }

    func testShortSourcesCarryTheDOIs() {
        XCTAssertTrue(NumberSources.protein.contains("10.1186/s12970-017-0177-8"))
        XCTAssertTrue(NumberSources.protein.contains("10.1136/bjsports-2017-097608"))
        XCTAssertFalse(NumberSources.protein.contains("efsa"))
        XCTAssertTrue(NumberSources.training.contains("10.3390/sports7070154"))
        XCTAssertTrue(NumberSources.fat.contains("10.2903/j.efsa.2010.1461"))
        XCTAssertTrue(NumberSources.bmi.contains("10.1016/j.wpsyc.2012.05.005"))
        XCTAssertTrue(NumberSources.bmi.contains("10.1186/s12916-019-1327-4"))
    }
}
