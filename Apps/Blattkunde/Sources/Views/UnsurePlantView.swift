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

    /// Die drei Felder des Balkens: immer alle drei, zuerst wer im Haushalt lebt.
    static func everyone(members: [String] = Household.members) -> [(id: String, name: String)] {
        let all: [(id: String, name: String)] = [("cat", T("tox.cat.short")), ("dog", T("tox.dog.short")), ("kids", T("tox.kids"))]
        return all.filter { members.contains($0.id) } + all.filter { !members.contains($0.id) }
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

/// Unsicher bestimmt, in derselben Form wie das Giftfeld einer sicher bestimmten Pflanze: Katze, Hund und Kinder je „vielleicht giftig“, alle
/// drei im vollen Orangerot von „giftig“, damit die Warnung nicht schwächer wirkt. Darunter „fernhalten“, „sofort Hilfe holen“ und der
/// umrandete Anruf-Knopf. „Wie giftig behandeln“ beginnt offen den Text darunter, in sehr großer Schrift steht es hier.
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

    /// Das Urteil im Balken: erst in einer Zeile, sonst ein Wort je Zeile. Ein geschütztes Leerzeichen hält zusammen.
    static func lines(splitsWords: Bool) -> [String] {
        let label: String = T("tox.level.maybe")
        return splitsWords ? label.split(separator: " ").map { String($0) } : [label]
    }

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

    @ViewBuilder private var band: some View {
        if typeSize.isAccessibilitySize {
            stacked
        } else {
            ViewThatFits(in: .horizontal) {
                row(splitsWords: false)
                row(splitsWords: true)
                stacked
            }
        }
    }

    private var stacked: some View {
        VStack(spacing: 2) {
            ForEach(UnsurePlant.everyone(), id: \.id) { item in
                VStack(alignment: .leading, spacing: 2) {
                    name(item)
                    Text(T("tox.level.maybe"))
                        .font(HerbFont.scaled(20, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Herb.toxic)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func row(splitsWords: Bool) -> some View {
        let shown = UnsurePlant.everyone()
        let first: String? = shown.first?.id
        return FairRow {
            ForEach(shown, id: \.id) { item in
                cell(item, isFirst: item.id == first, lines: Self.lines(splitsWords: splitsWords))
            }
        }
    }

    /// Gleiche Maße wie im Giftfeld; eine feine Linie trennt die drei gleichfarbigen Felder.
    private func cell(_ item: (id: String, name: String), isFirst: Bool, lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            name(item)
            ForEach(lines, id: \.self) { Text($0).font(HerbFont.scaled(20, weight: .semibold)) }
        }
        .lineLimit(1)
        .fixedSize()
        .foregroundStyle(.white)
        .padding(.leading, isFirst ? 20 : 12)
        .padding(.trailing, 8)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Herb.toxic)
        .overlay(alignment: .leading) {
            Color.white.opacity(isFirst ? 0 : 0.4).frame(width: 1).padding(.vertical, 10).accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }

    private func name(_ item: (id: String, name: String)) -> some View {
        let isHome: Bool = Household.members.contains(item.id)
        return Text(item.name)
            .font(HerbFont.scaled(15, weight: .medium))
            .accessibilityLabel(isHome ? item.name + ", " + T("tox.household.mark") : item.name)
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
