import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung der Woche (`LookVariant.bold`): großer Teller, die Namen stehen waagerecht an ihren Feldern.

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
    /// Vor der ersten Mahlzeit: leere Felder als gestrichelte Umrisse, daneben nur die Namen. Essen liegt hier erst, wenn es eingetragen ist.
    let isNew: Bool
    let radius: CGFloat
    /// Halbe Breite, die neben der Tellermitte für die Namen frei ist.
    let half: CGFloat
    /// Satz unter dem Teller.
    let note: String?
    let onTap: (Nutrient) -> Void

    nonisolated static func measure(_ text: String, _ size: CGFloat, _ isBold: Bool) -> CGFloat {
        advance(text, size, isBold).rounded(.up)
    }

    /// Genaue Breite; aufgerundet wird erst der Umriss.
    nonisolated static func advance(_ text: String, _ size: CGFloat, _ isBold: Bool) -> CGFloat {
        let font = UIFont.systemFont(ofSize: size, weight: isBold ? .semibold : .regular)
        return (text as NSString).size(withAttributes: [.font: font]).width
    }

    private var needs: [PlateLabelNeed] {
        Nutrient.plateOrder.map { nutrient in
            let field: PlateField = plate.fields[nutrient] ?? .empty
            return PlateLabelNeed(nutrient: nutrient, level: field.level, name: nutrient.title, word: isNew ? "" : field.word,
                                  hasPlus: plus.contains(nutrient))
        }
    }

    var body: some View {
        // Ab sehr großer Schrift wächst nur die Liste mit; neben dem Teller bliebe die Schrift zu klein.
        let labels: [Nutrient: PlateLabel]? = typeSize > .xLarge ? nil : PlateLabels.plan(needs, radius: radius, half: half, measure: Self.advance)
        VStack(spacing: 0) {
            face(isLabelled: labels != nil)
                .overlay {
                    if let labels { marks(labels) }
                }
                .padding(.vertical, labels == nil ? 0 : PlateLabels.band)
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
                NutrientList(levels: plate.levels, words: plate.words, order: plate.order, onTap: onTap)
                    .padding(.top, 14)
                    .id("nutrients")
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func face(isLabelled: Bool) -> PlateView {
        // Das Pluszeichen im leeren Feld kommt mit seinem Wort aus `marks`. Über Essen steht es klein im freien Teil des Felds.
        let own: Set<Nutrient> = isLabelled ? plus.filter { (plate.fields[$0]?.level ?? 0) > 0 } : plus
        var view: PlateView = plate.view(radius: radius, gap: PlateLabels.gap, plus: own, plusRadius: isLabelled ? 14 : 17,
                                         plusAt: isLabelled ? 0.82 : 0.6, onTap: onTap)
        view.isSketched = isNew
        view.wellShare = PlateLabels.wellShare
        return view
    }

    private func marks(_ labels: [Nutrient: PlateLabel]) -> some View {
        ZStack {
            ForEach(Nutrient.plateOrder) { nutrient in
                if let label = labels[nutrient] {
                    beside(nutrient, label, field: plate.fields[nutrient] ?? .empty)
                    if let note = label.note { inside(note) }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func beside(_ nutrient: Nutrient, _ label: PlateLabel, field: PlateField) -> some View {
        let edge: Alignment = label.side < 0 ? .leading : label.side > 0 ? .trailing : .center
        return ZStack {
            Text(nutrient.title)
                .font(.system(size: label.nameSize, weight: .semibold))
                .fixedSize()
                .frame(width: label.name.width, height: label.name.height, alignment: edge)
                .offset(x: label.name.midX, y: label.name.midY)
            ForEach(Array(label.lines.enumerated()), id: \.offset) { place, line in
                HStack(spacing: 4) {
                    if place == 0 { LevelSign(field: field, size: label.wordSize) }
                    Text(line).font(.system(size: label.wordSize))
                }
                .fixedSize()
                .frame(width: label.rows[place].width, height: label.rows[place].height, alignment: edge)
                .offset(x: label.rows[place].midX, y: label.rows[place].midY)
            }
        }
        .lineLimit(1)
        .foregroundStyle(Gruen.ink)
    }

    private func inside(_ note: FieldNote) -> some View {
        ZStack {
            if let plus = note.plus {
                Image(systemName: "plus")
                    .font(.system(size: plus.width * 0.46, weight: .semibold))
                    .foregroundStyle(Gruen.onInk)
                    .frame(width: plus.width, height: plus.height)
                    .background(Gruen.ink, in: Circle())
                    .offset(x: plus.midX, y: plus.midY)
            }
            ForEach(Array(note.lines.enumerated()), id: \.offset) { place, line in
                Text(line)
                    .font(.system(size: note.size))
                    .foregroundStyle(Gruen.ink)
                    .lineLimit(1)
                    .fixedSize()
                    .offset(x: note.rows[place].midX, y: note.rows[place].midY)
            }
        }
    }
}

/// Der Stand als Zeichen: Haken = gut, halb voll = etwas, leerer Kreis = noch Platz, Fragezeichen = unklar. Ohne Farbe verständlich.
struct LevelSign: View {
    let field: PlateField
    let size: CGFloat

    nonisolated static func symbol(_ field: PlateField) -> String {
        if field.isUnclear { return "questionmark.circle" }
        return field.level == 2 ? "checkmark.circle.fill" : field.level == 1 ? "circle.lefthalf.filled" : "circle"
    }

    var body: some View {
        let image = Image(systemName: Self.symbol(field)).font(.system(size: size, weight: .medium))
        Group {
            if field.level == 2 {
                image.symbolRenderingMode(.palette).foregroundStyle(Gruen.onGreen, Gruen.green)
            } else {
                image.foregroundStyle(Gruen.ink)
            }
        }
        .accessibilityHidden(true)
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
        RowText(title: title, detail: detail)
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
            MiniPlate(nutrient: nutrient, level: level, size: side)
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
