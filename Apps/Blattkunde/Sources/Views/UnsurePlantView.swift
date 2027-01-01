import SwiftUI
import PhotoCore

/// Texte und Regel des Ergebnisses in der neuen Gestaltung. Bekommt immer die schon geprüfte Antwort (`PlantID.shown`).
enum UnsurePlant {
    /// Unsicher steht der Name nie allein: „Vielleicht“ oder „Wahrscheinlich“ gehört zur Überschrift.
    static func headline(_ analysis: PlantID) -> String {
        switch analysis.confidenceLevel {
        case 3: return analysis.commonName
        case 2: return T("unsure.likely", analysis.commonName)
        default: return T("unsure.maybe", analysis.commonName)
        }
    }

    /// „Auch möglich: Baumfreund“; `nil` = kein weiterer Kandidat.
    static func others(_ analysis: PlantID) -> String? {
        let names = analysis.otherCandidates
        return names.isEmpty ? nil : T("result.candidates", names.joined(separator: ", "))
    }

    /// Unsicher, und keine Stufe warnt: Ein Feld sagt mehr als dreimal „unbekannt“. Ist etwas giftig oder leicht giftig, bleibt das
    /// Giftfeld mit allen Stufen stehen, ebenso bei sicherer Bestimmung.
    static func showsOneWarning(_ analysis: PlantID) -> Bool {
        let tox = analysis.toxicity
        return !analysis.isCertain && ![tox.humans, tox.dogs, tox.cats].contains { $0.isHarmful }
    }

    /// Für wen nichts bekannt ist, zuerst wer im Haushalt lebt.
    static func unknownLine(_ toxicity: Toxicity, members: [String] = Household.members) -> String? {
        let all: [(id: String, name: String, level: ToxicLevel)] = [
            ("cat", T("tox.cat"), toxicity.cats), ("dog", T("tox.dog"), toxicity.dogs), ("kids", T("tox.humans"), toxicity.humans)
        ]
        let unknown = all.filter { $0.level == .unknown }
        guard !unknown.isEmpty else { return nil }
        let home: [String] = unknown.filter { members.contains($0.id) }.map { $0.name }
        let other: [String] = unknown.filter { !members.contains($0.id) }.map { $0.name }
        return T("unsure.unknown", PlantLanguage.list(home + other))
    }

    /// Der Hauptknopf nennt gleich den Teil, der fehlt; ohne Angabe hilft die ganze Pflanze.
    static func photoButton(_ part: String) -> String {
        switch part {
        case "flower": return T("unsure.photo.flower")
        case "leaf_underside": return T("unsure.photo.leaf_underside")
        case "bark": return T("unsure.photo.bark")
        case "fruit": return T("unsure.photo.fruit")
        default: return T("unsure.photo.whole_plant")
        }
    }
}

/// Ein Warnfeld über die ganze Breite: wie giftig behandeln, für wen nichts bekannt ist, fernhalten, und wo man anruft.
/// Weiß auf Orangerot, hell wie dunkel gleich, wie „giftig“ im Giftfeld.
struct UnsureWarning: View {
    let toxicity: Toxicity
    /// Haushalt im Profil geändert: sofort neu zeichnen.
    @AppStorage(Household.revisionKey) private var householdRevision = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Image(systemName: "exclamationmark.triangle").font(HerbFont.scaled(20, weight: .semibold)).accessibilityHidden(true)
                Text(T("unsure.treat")).font(HerbFont.scaled(24, weight: .semibold)).accessibilityAddTraits(.isHeader)
            }
            // Je Aussage eine Zeile; das Wichtigste, das Fernhalten, steht fett.
            VStack(alignment: .leading, spacing: 4) {
                if let unknown = UnsurePlant.unknownLine(toxicity) { Text(unknown).font(HerbFont.scaled(17)) }
                Text(T("unsure.away")).font(HerbFont.scaled(17, weight: .semibold))
                Text(T("tox.band.help")).font(HerbFont.scaled(17))
            }
            .accessibilityElement(children: .combine)
            PoisonHelpRow(color: .white)
        }
        .modifier(WholeWords(always: true))
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(.white)
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Herb.toxic)
        .id(householdRevision)
    }
}
