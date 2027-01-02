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

    /// Wen die Warnung nennt: immer alle drei, zuerst wer im Haushalt lebt. `word` = Form im Satz („dla kotów“), `name` = allein stehend.
    static func everyone(members: [String] = Household.members) -> [(id: String, name: String, word: String)] {
        let all: [(id: String, name: String, word: String)] = [
            ("cat", T("tox.cat.short"), T("tox.cat")), ("dog", T("tox.dog.short"), T("tox.dog")), ("kids", T("tox.kids"), T("tox.humans"))
        ]
        return all.filter { members.contains($0.id) } + all.filter { !members.contains($0.id) }
    }

    /// „Vielleicht giftig für Katze, Hund und Kinder“: Alle drei Stufen sind hier gleich, also ein Satz statt dreimal dasselbe Wort.
    static func warning(members: [String] = Household.members) -> String {
        let words: [String] = everyone(members: members).map { $0.word }
        return T("tox.band.maybe", PlantLanguage.list(words))
    }

    /// Nur vorgelesen: wer davon im Haushalt lebt; leer = niemand angegeben.
    static func homeNote(members: [String] = Household.members) -> String {
        let names: [String] = everyone(members: members).filter { members.contains($0.id) }.map { $0.name }
        return names.isEmpty ? "" : T("tox.household.mark") + ": " + names.joined(separator: ", ")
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

/// Unsicher bestimmt: ein Satz für Katze, Hund und Kinder im vollen Orangerot von „giftig“, damit die Warnung nicht schwächer wirkt. Darunter
/// „fernhalten“, „sofort Hilfe holen“ und der Anruf-Knopf. „Wie giftig behandeln“ beginnt offen den Text darunter, in sehr großer Schrift steht es hier.
/// Steht nur da, wenn keine Stufe bekannt ist (`showsOneWarning`); sonst das Giftfeld.
struct UnsureWarning: View {
    /// Haushalt im Profil geändert: sofort neu zeichnen.
    @AppStorage(Household.revisionKey) private var householdRevision = 0
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Schutzsätze, die immer zu sehen sind, in dieser Reihenfolge zwischen Balken und Anruf-Knopf.
    static var alwaysShown: [String] { [away, help] }
    private static var away: String { T("unsure.away") }
    private static var help: String { T("tox.band.help") }
    /// Steht offen unter dem Warnfeld, nie zugeklappt.
    static var below: String { T("tox.unsure") }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            band
            VStack(alignment: .leading, spacing: 4) {
                headline
                Text(Self.help)
                    .font(HerbFont.scaled(17, weight: .medium))
                    .fixedSize(horizontal: false, vertical: true)
                PoisonHelpRow(outlined: true)
                    .padding(.top, 6)
                if typeSize.isAccessibilitySize {
                    Text(Self.below)
                        .font(HerbFont.scaled(17, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 10)
                }
            }
            .foregroundStyle(Herb.ink)
            .padding(.horizontal, 20)
            .padding(.top, 12)
        }
        .modifier(WholeWords(always: true))
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .id(householdRevision)
    }

    private var band: some View {
        Text(UnsurePlant.warning())
            .font(HerbFont.scaled(22, weight: .bold))
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Herb.toxic)
            .accessibilityValue(UnsurePlant.homeNote())
    }

    /// Eine Zeile, wo es geht; sonst etwas kleiner, erst dann zwei Zeilen.
    private var headline: some View {
        ViewThatFits(in: .horizontal) {
            title(24).lineLimit(1)
            title(22).lineLimit(1)
            title(20).lineLimit(1)
            title(20).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func title(_ size: CGFloat) -> some View {
        // Bei sehr großer Schrift steht das Zeichen darüber: So bleibt das längste Wort ganz.
        Adaptive(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(HerbFont.scaled(20, weight: .semibold))
                .accessibilityHidden(true)
            Text(Self.away)
                .font(HerbFont.scaled(size, weight: .bold))
                .accessibilityAddTraits(.isHeader)
        }
        .foregroundStyle(Herb.warn)
    }
}
