import SwiftUI
import PhotoCore

/// Texte und Regel der Seite „Noch nicht sicher“ (neue Gestaltung). Bekommt immer die schon geprüfte Antwort (`PlantID.shown`).
enum UnsurePlant {
    /// Unsicher: nie ein Name als Überschrift. Bei „wahrscheinlich“ steht dieses Wort vor dem Namen.
    static func headline(_ analysis: PlantID) -> String {
        analysis.confidenceLevel >= 2 ? T("unsure.likely", analysis.commonName) : T("unsure.title")
    }

    /// „Vielleicht: Fensterblatt, Baumfreund“; bei „wahrscheinlich“ der botanische Name.
    static func guesses(_ analysis: PlantID) -> String? {
        if analysis.confidenceLevel >= 2 { return analysis.botanicalName.isEmpty ? nil : analysis.botanicalName }
        return T("unsure.maybe", ([analysis.commonName] + analysis.otherCandidates).joined(separator: ", "))
    }

    /// Warnt keine Stufe, sagt ein Satz mehr als dreimal „unbekannt“. Ist etwas giftig oder leicht giftig, bleibt das Giftfeld stehen.
    static func showsOneWarning(_ toxicity: Toxicity) -> Bool {
        ![toxicity.humans, toxicity.dogs, toxicity.cats].contains { $0.isHarmful }
    }
}

/// Der leere Platz neben dem eigenen Foto: welcher Teil der Pflanze noch fehlt. Bei sehr großer Schrift nur die Kamera, der Teil steht
/// dann als Überschrift darunter.
struct MissingPhotoTile: View {
    let part: String
    /// Platz für Uhr und Schließen-Knopf.
    let top: CGFloat
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: "camera").font(.system(size: 26, weight: .medium)).padding(.bottom, 2)
                if !typeSize.isAccessibilitySize {
                    Text(T("unsure.missing")).font(HerbFont.scaled(13))
                    Text(part).font(HerbFont.scaled(15, weight: .semibold)).lineLimit(3)
                }
            }
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.65)
            .foregroundStyle(Herb.jade)
            .padding(6)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Herb.jade.opacity(0.75), style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
            }
            .padding(.top, top)
            .padding([.horizontal, .bottom], 10)
            .background(Herb.tint)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("more.title", part))
        .accessibilityAddTraits(.isButton)
    }
}

/// Ein Warnfeld über die ganze Breite: behandeln wie giftig, fernhalten, und wo man anruft.
struct UnsureWarning: View {
    let toxicity: Toxicity
    /// Haushalt im Profil geändert: sofort neu zeichnen.
    @AppStorage(Household.revisionKey) private var householdRevision = 0

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle").font(HerbFont.scaled(20, weight: .semibold)).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(T("tox.unsure")).font(HerbFont.scaled(17, weight: .semibold))
                Text(T("unsure.keepAway") + " " + T("tox.band.help")).font(HerbFont.scaled(17))
                if let line = Household.householdLine(toxicity) { Text(line).font(HerbFont.scaled(17)).padding(.top, 3) }
                PoisonHelpRow()
            }
            .modifier(WholeWords(always: true))
            .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Herb.onMildField)
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Herb.mildField)
        .id(householdRevision)
    }
}
