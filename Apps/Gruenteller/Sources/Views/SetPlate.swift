import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung der Woche (`LookVariant.bold`): großer Teller, die Namen laufen auf dem Tellerrand.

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
    /// Vor der ersten Mahlzeit: Beispielfotos, auf dem Rand nur die Namen.
    let isExample: Bool
    let radius: CGFloat
    /// Satz unter dem Teller.
    let note: String?
    let onTap: (Nutrient) -> Void

    nonisolated static func measure(_ text: String, _ size: CGFloat, _ isBold: Bool) -> CGFloat {
        advance(text, size, isBold).rounded(.up)
    }

    /// Genaue Breite: Auf dem Rand summierten sich gerundete Werte zu Lücken.
    nonisolated static func advance(_ text: String, _ size: CGFloat, _ isBold: Bool) -> CGFloat {
        let font = UIFont.systemFont(ofSize: size, weight: isBold ? .semibold : .regular)
        return (text as NSString).size(withAttributes: [.font: font]).width
    }

    private var needs: [PlateLabelNeed] {
        Nutrient.plateOrder.map { nutrient in
            let field: PlateField = (isExample ? SamplePlate.fields : plate.fields)[nutrient] ?? .empty
            return PlateLabelNeed(nutrient: nutrient, level: field.level, name: nutrient.title, word: isExample ? "" : field.word,
                                  hasPlus: plus.contains(nutrient))
        }
    }

    var body: some View {
        // Ab sehr großer Schrift wächst nur die Liste mit; gebogene Schrift bliebe zu klein.
        let labels: [Nutrient: PlateLabel]? = typeSize > .xLarge ? nil : PlateLabels.plan(needs, radius: radius, measure: Self.advance)
        VStack(spacing: 0) {
            face(isLabelled: labels != nil)
                .overlay {
                    if let labels { marks(labels) }
                }
            if let note {
                Text(note)
                    .font(.footnote)
                    .foregroundStyle(Gruen.mute)
                    .multilineTextAlignment(.center)
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                    .minimumScaleFactor(typeSize.isAccessibilitySize ? 1 : 0.8)
                    .padding(.top, radius * 0.06 + 4)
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
        var view: PlateView = isExample
            ? SamplePlate.pale(radius: radius, words: plate.words, onTap: onTap)
            : plate.view(radius: radius, gap: PlateLabels.gap, plus: own, plusRadius: isLabelled ? 14 : 17, plusAt: isLabelled ? 0.82 : 0.6,
                         onTap: onTap)
        view.wellShare = PlateLabels.wellShare
        return view
    }

    private func marks(_ labels: [Nutrient: PlateLabel]) -> some View {
        ZStack {
            rim(labels)
            ForEach(Nutrient.plateOrder) { nutrient in
                if let note = labels[nutrient]?.note { inside(note) }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Jedes Zeichen einzeln auf den Rand gedreht.
    private func rim(_ labels: [Nutrient: PlateLabel]) -> some View {
        let distance: CGFloat = radius * PlateLabels.rimShare
        let middle: CGFloat = radius
        return Canvas { context, _ in
            for nutrient in Nutrient.plateOrder {
                guard let label = labels[nutrient] else { continue }
                for glyph in label.glyphs {
                    let font: Font = glyph.isName ? .system(size: label.nameSize, weight: .semibold) : .system(size: label.wordSize)
                    let text: Text = Text(verbatim: glyph.text).font(font).foregroundColor(Gruen.ink)
                    var spot: GraphicsContext = context
                    spot.translateBy(x: middle + sin(glyph.angle) * distance, y: middle - cos(glyph.angle) * distance)
                    spot.rotate(by: .radians(Double(glyph.turn)))
                    spot.draw(text, at: .zero, anchor: .center)
                }
            }
        }
        .frame(width: radius * 2, height: radius * 2)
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
