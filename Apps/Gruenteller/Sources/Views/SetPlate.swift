import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung der Woche (`LookVariant.bold`): großer Teller, die Namen stehen waagerecht daneben.

/// Kurzer Hinweis, der immer im ersten Bild steht.
struct EstimateNote: View {
    var body: some View {
        Text(T("week.estimate"))
            .font(.footnote)
            .foregroundStyle(Gruen.mute)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
    }
}

struct SetPlate: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let plate: WeekPlate
    let plus: Set<Nutrient>
    /// Vor der ersten Mahlzeit: Beispielfotos, daneben nur die Namen.
    let isExample: Bool
    let radius: CGFloat
    /// Halbe Breite für Teller und Namen.
    let half: CGFloat
    /// Satz unter dem Teller.
    let note: String?
    let onTap: (Nutrient) -> Void

    nonisolated static func measure(_ text: String, _ size: CGFloat, _ isBold: Bool) -> CGFloat {
        let font = UIFont.systemFont(ofSize: size, weight: isBold ? .semibold : .regular)
        return (text as NSString).size(withAttributes: [.font: font]).width.rounded(.up)
    }

    private var needs: [PlateLabelNeed] {
        Nutrient.plateOrder.map { nutrient in
            let field: PlateField = plate.fields[nutrient] ?? .empty
            return PlateLabelNeed(nutrient: nutrient, name: nutrient.title, word: isExample ? "" : field.word)
        }
    }

    var body: some View {
        // Ab sehr großer Schrift wächst nur die Liste mit; neben dem Teller bliebe die Schrift zu klein.
        let labels: [Nutrient: PlateLabel]? = typeSize > .xLarge ? nil
            : PlateLabels.plan(needs, radius: radius, half: half, measure: Self.measure)
        VStack(spacing: 0) {
            face
                .padding(.vertical, labels == nil ? 0 : PlateLabels.cap)
                .overlay {
                    if let labels { names(labels) }
                }
            if let note {
                Text(note)
                    .font(.footnote)
                    .foregroundStyle(Gruen.mute)
                    .multilineTextAlignment(.center)
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                    .minimumScaleFactor(typeSize.isAccessibilitySize ? 1 : 0.8)
                    .padding(.top, labels == nil ? radius * 0.06 + 4 : 6)
            }
            if labels == nil {
                NutrientList(levels: plate.levels, words: plate.words, order: plate.order, part: PlateLabels.partReach, onTap: onTap)
                    .padding(.top, 14)
                    .id("nutrients")
            }
        }
        .frame(maxWidth: .infinity)
    }

    /// Für alle sechs Stücke dieselbe Regel: voll bis zur Kante = gut, halb gefüllt = etwas, leer = noch Platz. Solange etwas fehlt, zeigt
    /// eine gestrichelte Linie, wie weit ein volles Stück reicht.
    private var face: PlateView {
        // Das Pluszeichen steht im freien Teil des Felds: im leeren in der Mitte, sonst über der Füllung.
        let isPart: Bool = plus.contains { (plate.fields[$0]?.level ?? 0) > 0 }
        let size: CGFloat = min(max(radius * 0.13, 14), 20)
        var view: PlateView = isExample
            ? SamplePlate.pale(radius: radius, words: plate.words, onTap: onTap)
            : plate.view(radius: radius, gap: PlateLabels.gap, plus: plus, plusRadius: isPart ? 14 : size, plusAt: isPart ? 0.75 : 0.62, onTap: onTap)
        view.wellShare = PlateLabels.wellShare
        view.partReach = PlateLabels.partReach
        view.showsGoal = true
        view.ownGround = Gruen.leaf
        return view
    }

    private func names(_ labels: [Nutrient: PlateLabel]) -> some View {
        ZStack {
            ForEach(Nutrient.plateOrder) { nutrient in
                if let label = labels[nutrient] {
                    PlateName(label: label)
                        .contentShape(Rectangle())
                        .onTapGesture { onTap(nutrient) }
                        .offset(x: label.box.midX, y: label.box.midY)
                }
            }
        }
        // Für VoiceOver tragen die Felder selbst Name und Stufe.
        .accessibilityHidden(true)
    }
}

/// Name und Stufe waagerecht neben einem Stück.
private struct PlateName: View {
    let label: PlateLabel

    var body: some View {
        Group {
            if label.side == .middle {
                HStack(alignment: .firstTextBaseline, spacing: PlateLabels.space) {
                    name
                    words
                }
            } else {
                // Zum Teller hin bündig: So gehört die Schrift sichtbar zu ihrem Stück.
                VStack(alignment: label.side == .left ? .trailing : .leading, spacing: 0) {
                    name.frame(height: PlateLabels.lineHeight(label.nameSize))
                    words
                }
            }
        }
        .foregroundStyle(Gruen.ink)
        .lineLimit(1)
        .fixedSize()
        .frame(width: label.box.width, height: label.box.height)
    }

    private var name: some View {
        Text(label.name).font(.system(size: label.nameSize, weight: .semibold))
    }

    private var words: some View {
        ForEach(Array(label.lines.enumerated()), id: \.offset) { _, line in
            Text(line)
                .font(.system(size: label.wordSize))
                .frame(height: PlateLabels.lineHeight(label.wordSize))
        }
    }
}

/// Zeile unter dem Teller: Bild, Text, rechts ein Knopf oder Haken. Bei sehr großer Schrift steht alles untereinander.
struct PictureRow<Trailing: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Eintrag aus `GapFoods`, dessen Bild links steht.
    let food: String
    let nutrient: Nutrient
    let level: Int
    let title: String
    var detail: String = ""
    var isLow = false
    /// Text und Bild als erledigt vorlesen (laufende Wochendosis).
    var isDone = false
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) {
                    text
                    trailing()
                }
                .padding(.vertical, 12)
            } else {
                HStack(spacing: isLow ? 10 : 12) {
                    picture
                    text
                    Spacer(minLength: 0)
                    trailing().fixedSize()
                }
                .padding(.vertical, isLow ? 4 : 6)
            }
        }
        .frame(maxWidth: .infinity, minHeight: isLow ? 52 : 64, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var text: some View {
        RowText(title: title, detail: detail, isStrong: true)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(isDone ? .isSelected : [])
    }

    private var side: CGFloat { isLow ? 36 : 44 }

    @ViewBuilder
    private var picture: some View {
        if let image = PlatePhotos.food(food) {
            // Freigestellte Dinge stehen frei, Ausschnitte aus Fotos als Kreis.
            let isPart: Bool = FoodPhoto.of(food)?.part != nil
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(width: side, height: side)
                .clipShape(RoundedRectangle(cornerRadius: isPart ? side / 2 : 0))
                .accessibilityHidden(true)
        } else {
            // Kein Bild genau dieses Lebensmittels: der kleine Teller zeigt, für welches Feld es ist.
            MiniPlate(nutrient: nutrient, level: level, size: side, part: PlateLabels.partReach)
        }
    }
}

// MARK: Leere Seiten

/// Beispielteller für leere Seiten: Jeder Name sitzt als gleich großes Schild auf seinem Feld, in der Mitte steht „Beispiel“.
struct ExamplePlate: View {
    let radius: CGFloat
    var words: [Nutrient: String] = [:]
    var onTap: ((Nutrient) -> Void)?

    nonisolated static let nameSize: CGFloat = 14

    /// Lage des Schilds von der Tellermitte aus.
    nonisolated static func tag(_ name: String, index: Int, radius: CGFloat, measure: (String, CGFloat, Bool) -> CGFloat = SetPlate.measure) -> CGRect? {
        let size = CGSize(width: measure(name, nameSize, true) + 16, height: 26)
        return PlateLabels.badge(size, index: index, radius: radius)
    }

    var body: some View {
        SamplePlate.pale(radius: radius, words: words, onTap: onTap)
            .overlay {
                ZStack {
                    ForEach(Array(Nutrient.plateOrder.enumerated()), id: \.element) { index, nutrient in
                        if let box = Self.tag(nutrient.title, index: index, radius: radius) { name(nutrient, box) }
                    }
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity)
    }

    private func name(_ nutrient: Nutrient, _ box: CGRect) -> some View {
        Text(nutrient.title)
            .font(.system(size: Self.nameSize, weight: .semibold))
            .foregroundStyle(Gruen.ink)
            .lineLimit(1)
            .fixedSize()
            .frame(width: box.width, height: box.height)
            .background(Gruen.page, in: Capsule())
            .offset(x: box.midX, y: box.midY)
    }
}
