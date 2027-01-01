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

    /// Ein Feld der Dreierleiste.
    struct Group: Identifiable {
        let id: String
        let name: String
        let level: ToxicLevel
        let isHome: Bool
    }

    /// Immer alle drei, zuerst wer im Haushalt lebt: dieselbe Reihenfolge wie im Giftfeld.
    static func groups(_ toxicity: Toxicity, members: [String] = Household.members) -> [Group] {
        let all: [Group] = [
            Group(id: "cat", name: T("tox.cat.short"), level: toxicity.cats, isHome: members.contains("cat")),
            Group(id: "dog", name: T("tox.dog.short"), level: toxicity.dogs, isHome: members.contains("dog")),
            Group(id: "kids", name: T("tox.kids"), level: toxicity.humans, isHome: members.contains("kids"))
        ]
        return all.filter { $0.isHome } + all.filter { !$0.isHome }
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

/// Aufgebaut wie das Giftfeld beim sicheren Ergebnis: orangerot „fernhalten“ mit der Dreierleiste Katze, Hund, Kinder, darunter auf
/// ruhigem Grund der Rat und der Knopf zum Anrufen. Weiß auf Orangerot, hell wie dunkel gleich.
struct UnsureWarning: View {
    let toxicity: Toxicity
    /// Haushalt im Profil geändert: sofort neu zeichnen.
    @AppStorage(Household.revisionKey) private var householdRevision = 0
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                headline
                    .padding(.horizontal, 20)
                strip
            }
            .padding(.top, 12)
            .padding(.bottom, 4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(.white)
            .background(Herb.toxic)
            VStack(alignment: .leading, spacing: 8) {
                // Der strenge Satz bleibt im ersten Bild, auch wenn die Überschrift kurz ist.
                (Text(T("tox.unsure")).fontWeight(.semibold) + Text(" ") + Text(T("tox.band.help")))
                    .font(HerbFont.scaled(17))
                    .foregroundStyle(Herb.ink)
                PoisonHelpRow(filled: true)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
        }
        .modifier(WholeWords(always: true))
        .fixedSize(horizontal: false, vertical: true)
        .id(householdRevision)
    }

    /// Eine Zeile, wo es geht; sonst etwas kleiner, erst dann zwei Zeilen.
    private var headline: some View {
        ViewThatFits(in: .horizontal) {
            title(24).lineLimit(1)
            title(20).lineLimit(1)
            title(24).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func title(_ size: CGFloat) -> some View {
        // Bei sehr großer Schrift steht das Zeichen darüber: So bleibt das längste Wort ganz.
        Adaptive(alignment: .firstTextBaseline, spacing: 9) {
            Image(systemName: "exclamationmark.triangle.fill").font(HerbFont.scaled(20, weight: .semibold)).accessibilityHidden(true)
            Text(T("unsure.away")).font(HerbFont.scaled(size, weight: .bold)).accessibilityAddTraits(.isHeader)
        }
    }

    @ViewBuilder private var strip: some View {
        let groups: [UnsurePlant.Group] = UnsurePlant.groups(toxicity)
        if typeSize.isAccessibilitySize {
            lines(groups)
        } else {
            ViewThatFits(in: .horizontal) {
                row(groups, size: 20)
                row(groups, size: 17)
                row(groups, size: 15)
                lines(groups)
            }
        }
    }

    private func row(_ groups: [UnsurePlant.Group], size: CGFloat) -> some View {
        FairRow {
            ForEach(groups) { group in
                let isFirst: Bool = group.id == groups.first?.id
                VStack(alignment: .leading, spacing: 1) {
                    name(group)
                    Text(group.level.label).font(HerbFont.scaled(size, weight: .semibold))
                }
                .lineLimit(1)
                .fixedSize()
                .padding(.leading, isFirst ? 20 : 12)
                .padding(.trailing, 8)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .overlay(alignment: .leading) {
                    if !isFirst { Color.white.opacity(0.35).frame(width: 1).padding(.vertical, 8) }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    /// Sehr große Schrift: je Gruppe eine Zeile, Name links, Stufe rechts; passt auch das nicht, untereinander.
    private func lines(_ groups: [UnsurePlant.Group]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(groups) { group in
                let level: Text = Text(group.level.label).font(HerbFont.scaled(17, weight: .semibold))
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        name(group)
                        Spacer(minLength: 0)
                        level
                    }
                    .lineLimit(1)
                    VStack(alignment: .leading, spacing: 0) {
                        name(group)
                        level
                    }
                }
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .top) { Color.white.opacity(0.35).frame(height: 1) }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.horizontal, 20)
    }

    private func name(_ group: UnsurePlant.Group) -> some View {
        HStack(spacing: 5) {
            Text(group.name).font(HerbFont.scaled(15))
            if group.isHome {
                Image(systemName: "house").font(HerbFont.scaled(13, weight: .semibold)).accessibilityLabel(T("tox.household.mark"))
            }
        }
    }
}
