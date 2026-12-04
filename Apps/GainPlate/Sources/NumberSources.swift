import Foundation

// Messlatte Nr. 38 (4.12.2026): Jede Ernährungs- oder Gesundheitszahl braucht eine prüfbare Quelle am Wert (Kommentar
// im Code) und in „Quellen und Methoden“ (`SourcesMethodsView`). Wo keine Quelle die Zahl trägt, steht dort
// „eigene Festlegung“ mit Grund und einer vorsichtigen Wahl. Hier nur die Kurzangaben (in beiden Sprachen gleich, wie
// `RecompGoal.proteinSources`) und die Text-Schlüssel, damit `NumberSourcesTests` sie festhält. Kein Wert wird hier
// festgelegt; die Zahlen stehen unverändert an ihren Orten (`TrainingExperience.effect`, `GainPlan.make`,
// `P8Questionnaire`, `EffectProtection`).
//
// Gelesene Quellen (4.12.2026):
// - Jäger R, Kerksick CM, Campbell BI et al. International Society of Sports Nutrition Position Stand: protein and
//   exercise. J Int Soc Sports Nutr. 2017;14:20. doi:10.1186/s12970-017-0177-8, https://pmc.ncbi.nlm.nih.gov/articles/PMC5477153
//   Position 2: „1.4–2.0 g protein/kg body weight/day“ … „sufficient for most exercising individuals“.
// - Morton RW, Murphy KT, McKellar SR et al. A systematic review, meta-analysis and meta-regression of the effect of
//   protein supplementation on resistance training-induced gains in muscle mass and strength in healthy adults.
//   Br J Sports Med. 2018;52(6):376–384. doi:10.1136/bjsports-2017-097608, https://pmc.ncbi.nlm.nih.gov/articles/PMC5867436
//   „beyond total protein intakes of 1.62 g/kg/day … no further“ gains; 95-%-KI 1,03–2,20.
// - EFSA NDA Panel. Scientific Opinion on Dietary Reference Values for protein. EFSA Journal 2012;10(2):2557.
//   doi:10.2903/j.efsa.2012.2557: PRI Erwachsene 0,83 g/kg/Tag; „In adults an intake of twice the PRI is considered safe.“
// - Iraki J, Fitschen P, Espinar S, Helms E. Nutrition Recommendations for Bodybuilders in the Off-Season: A Narrative
//   Review. Sports (Basel). 2019;7(7):154. doi:10.3390/sports7070154, https://pmc.ncbi.nlm.nih.gov/articles/PMC6680710
//   „Advanced bodybuilders should be more conservative with the caloric surplus and weekly weight gain.“
// - EFSA NDA Panel. Scientific Opinion on Dietary Reference Values for fats. EFSA Journal 2010;8(3):1461.
//   doi:10.2903/j.efsa.2010.1461, https://www.efsa.europa.eu/en/press/news/nda100326:
//   „fats should range between 20 to 35% of the total energy intake“.
// - DGE. DGE-Position: Richtwerte für die Energiezufuhr aus Kohlenhydraten und Fett. Bonn 2011.
//   https://www.dge.de/fileadmin/dok/wissenschaft/positionen/DGE-Positionspapier-Richtwerte-Energiezufuhr-KH-und-Fett.pdf
//   „Richtwert für die Fettzufuhr (30 EN %, bei körperlich aktiven Personen 35 EN %)“.
// - WHO. Nutrition Landscape Information System, „Malnutrition in women“:
//   https://www.who.int/data/nutrition/nlis/info/malnutrition-in-women — „BMI <18.5: underweight“.
// - WHO. The ICD-10 Classification of Mental and Behavioural Disorders: Diagnostic criteria for research. Genf 1993.
//   https://www.who.int/publications/i/item/9241544554 (PDF dort war aus der Arbeitsumgebung nicht abrufbar). Kriterium
//   F50.0 gelesen in der Wiedergabe von NICE CG9 (National Collaborating Centre for Mental Health, 2004),
//   https://www.ncbi.nlm.nih.gov/books/NBK49317: „Quetelet's body-mass index is 17.5 or less“, und bei
//   Uher R, Rutter M. Classification of feeding and eating disorders: review of evidence and proposals for ICD-11.
//   World Psychiatry. 2012;11(2):80–92. doi:10.1016/j.wpsyc.2012.05.005, https://pmc.ncbi.nlm.nih.gov/articles/PMC3363377
// - Claudino AM, Pike KM, Hay P et al. The classification of feeding and eating disorders in the ICD-11: results of a
//   field study comparing proposed ICD-11 guidelines with existing ICD-10 guidelines. BMC Med. 2019;17:93.
//   doi:10.1186/s12916-019-1327-4, https://pmc.ncbi.nlm.nih.gov/articles/PMC6515596 — ICD-11: „body mass index (BMI)
//   less than 18.5 kg/m2 in adults“.

enum NumberSources {
    /// Eiweiß je kg nach Trainingserfahrung (1,6 / 1,8 / 2,0 g/kg).
    static let protein: String =
        "Jäger et al., J Int Soc Sports Nutr 2017;14:20, doi:10.1186/s12970-017-0177-8 · "
        + "Morton et al., Br J Sports Med 2018;52:376–384, doi:10.1136/bjsports-2017-097608 · "
        + "EFSA Journal 2012;10(2):2557, doi:10.2903/j.efsa.2012.2557"

    /// Überschuss und Tempo nach Trainingserfahrung (Richtung belegt, Größe eigene Festlegung).
    static let training: String = "Iraki et al., Sports (Basel) 2019;7(7):154, doi:10.3390/sports7070154"

    /// Fettanteil 28 % (Ausdauer 25 %).
    static let fat: String = "EFSA Journal 2010;8(3):1461, doi:10.2903/j.efsa.2010.1461 · DGE 2011 (Richtwerte Fett)"

    /// Schutzschwelle BMI 17,5 und Untergrenze BMI 18,5.
    static let bmi: String =
        "WHO (BMI < 18,5) · WHO ICD-10 F50.0 (1993) · Uher & Rutter, World Psychiatry 2012, doi:10.1016/j.wpsyc.2012.05.005 · "
        + "Claudino et al., BMC Med 2019;17:93, doi:10.1186/s12916-019-1327-4"

    /// Kurzangabe im Schutzfall: ohne Zahlen zu Gewichtsgrenzen.
    static let bmiProtected: String = "WHO · Claudino et al., BMC Med 2019;17:93, doi:10.1186/s12916-019-1327-4"

    /// Texte in „Quellen und Methoden“ (Block „Quellen Nr. 38 (4.12.)“ in beiden Sprachen). Jeder Text nennt eine DOI
    /// oder Adresse, oder sagt „eigene Festlegung“ („own choice“).
    static let textKeys: [String] = [
        "sources.protein.body",
        "sources.n38.protein.title", "sources.n38.protein.body",
        "sources.n38.training.title", "sources.n38.training.body",
        "sources.n38.fat.title", "sources.n38.fat.body",
        "sources.n38.bmi.title", "sources.n38.bmi.body", "sources.n38.bmi.protected"
    ]

    /// Die Texte (ohne Titel), die eine Quelle oder „eigene Festlegung“ nennen müssen.
    /// `sources.protein.body` nennt nur die Regel und verweist auf diese Abschnitte.
    static var bodyKeys: [String] { textKeys.filter { $0.hasPrefix("sources.n38.") && !$0.hasSuffix(".title") } }
}
