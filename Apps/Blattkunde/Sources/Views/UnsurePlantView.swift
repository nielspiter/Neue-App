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

    /// Botanische Namen dieser Kandidaten; leer, wenn die Antwort keine nennt.
    static func otherBotanical(_ analysis: PlantID) -> String {
        let names: [String] = analysis.otherCandidates
        return analysis.lookalikes.filter { names.contains($0.commonName) }.map(\.botanicalName).filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// Unsicher, und keine Stufe warnt: Ein Feld sagt mehr als dreimal „unbekannt“. Ist etwas giftig oder leicht giftig, bleibt das
    /// Giftfeld mit allen Stufen stehen, ebenso bei sicherer Bestimmung.
    static func showsOneWarning(_ analysis: PlantID) -> Bool {
        let tox = analysis.toxicity
        return !analysis.isCertain && ![tox.humans, tox.dogs, tox.cats].contains { $0.isHarmful }
    }

    /// „Katze, Hund und Kinder“: immer alle drei, zuerst wer im Haushalt lebt. Nur Deutsch schreibt sie mitten in der Zeile groß.
    static func everyone(members: [String] = Household.members, language: String = PlantLanguage.effective) -> String {
        let all: [(id: String, name: String)] = [("cat", T("tox.cat.short")), ("dog", T("tox.dog.short")), ("kids", T("tox.kids"))]
        let sorted = all.filter { members.contains($0.id) } + all.filter { !members.contains($0.id) }
        let names: [String] = sorted.enumerated().map { index, item in
            index == 0 || language == "de" ? item.name : item.name.lowercased()
        }
        return PlantLanguage.list(names)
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

/// Ein Warnfeld: groß „fernhalten“, für wen sie giftig sein könnte, und „sofort Hilfe holen“ direkt über dem weißen Knopf
/// zum Anrufen. Nur „wie giftig behandeln“ klappt darunter auf, in sehr großer Schrift immer offen.
/// Weiß auf Orangerot, hell wie dunkel gleich. Steht nur da, wenn keine Stufe bekannt ist (`showsOneWarning`); sonst das Giftfeld.
struct UnsureWarning: View {
    /// Haushalt im Profil geändert: sofort neu zeichnen.
    @AppStorage(Household.revisionKey) private var householdRevision = 0
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showsMore = false

    /// Schutzsätze, die immer zu sehen sind, in dieser Reihenfolge zwischen Überschrift und Anruf-Knopf.
    static var alwaysShown: [String] { [T("unsure.who", UnsurePlant.everyone()), T("tox.band.help")] }
    /// Nur diese Erklärung darf zugeklappt sein.
    static var folded: String { T("tox.unsure") }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            headline
            ForEach(Self.alwaysShown, id: \.self) { line in
                Text(line)
                    .font(HerbFont.scaled(17, weight: .medium))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
            PoisonHelpRow(filled: true)
                .padding(.top, 12)
            if typeSize.isAccessibilitySize {
                treat.padding(.top, 14)
            } else {
                moreButton
                if showsMore { treat.padding(.bottom, 12) }
            }
        }
        .modifier(WholeWords(always: true))
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(.white)
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, typeSize.isAccessibilitySize ? 16 : 2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Herb.toxic)
        .id(householdRevision)
    }

    private var moreButton: some View {
        Button {
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { showsMore.toggle() }
        } label: {
            HStack(spacing: 8) {
                Text(T("unsure.what"))
                    .font(HerbFont.scaled(17, weight: .semibold))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.down")
                    .font(HerbFont.scaled(15, weight: .semibold))
                    .rotationEffect(.degrees(showsMore ? 180 : 0))
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 46)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(T(showsMore ? "a11y.open" : "a11y.closed"))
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

    /// Der strenge Satz in einer eigenen Zeile; auf dem SE etwas kleiner, damit „behandeln“ ganz bleibt.
    private var treat: some View {
        ViewThatFits(in: .horizontal) {
            treatText(17).lineLimit(1)
            treatText(16).lineLimit(1)
            treatText(15).lineLimit(1)
            treatText(17).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func treatText(_ size: CGFloat) -> some View {
        Text(Self.folded).font(HerbFont.scaled(size, weight: .semibold))
    }
}
