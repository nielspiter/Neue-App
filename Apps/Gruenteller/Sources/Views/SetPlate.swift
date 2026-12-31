import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung der Woche (`LookVariant.bold`): großer Teller mit der Schrift in den Feldern, am Rand das Schälchen mit Jodsalz.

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
    /// Der Vorschlag darunter ist Jodsalz: Nur dann steht das Schälchen am Rand.
    let hasBowl: Bool
    let width: CGFloat
    let viewport: CGFloat
    let onTap: (Nutrient) -> Void

    nonisolated static func measure(_ text: String, _ size: CGFloat, _ isBold: Bool) -> CGFloat {
        let font = UIFont.systemFont(ofSize: size, weight: isBold ? .semibold : .regular)
        return (text as NSString).size(withAttributes: [.font: font]).width.rounded(.up)
    }

    /// Was in welchem Feld liegt, für die Anordnung der Schrift.
    @MainActor
    static func needs(_ plate: WeekPlate, plus: Set<Nutrient>) -> [PlateLabelNeed] {
        Nutrient.plateOrder.map { nutrient in
            let field: PlateField = plate.fields[nutrient] ?? .empty
            var content: PlateLabelNeed.Content = .empty
            var note: String?
            if field.level > 0 {
                if field.source != .own {
                    content = plate.pictures[nutrient] == nil ? .plain : .food
                } else if case .picture(let picture)? = plate.motifs[nutrient] {
                    content = picture.isSingle ? .single : .food
                } else {
                    content = .plain
                    if case .name(let name)? = plate.motifs[nutrient] { note = name }
                }
            }
            return PlateLabelNeed(nutrient: nutrient, level: field.level, content: content, name: nutrient.title, word: field.word,
                                  note: note, hasPlus: plus.contains(nutrient))
        }
    }

    var body: some View {
        let radius: CGFloat = PlateLabels.radius(width: width, viewport: viewport)
        // Ab sehr großer Schrift stehen die Namen außen, dort wachsen sie mit.
        let labels: [Nutrient: PlateLabel]? = typeSize > .xLarge ? nil
            : PlateLabels.plan(Self.needs(plate, plus: plus), radius: radius, hasBowl: hasBowl, measure: Self.measure)
        if let labels {
            inside(radius, labels)
        } else {
            outside
        }
    }

    // MARK: Schrift im Teller

    private func inside(_ radius: CGFloat, _ labels: [Nutrient: PlateLabel]) -> some View {
        // Der Teller steht in der Mitte; das Schälchen bleibt in seiner Breite.
        let left: CGFloat = max((width - radius * 2) / 2, 0)
        let center = CGPoint(x: left + radius, y: radius)
        let height: CGFloat = max(radius * 2.14, radius * 2 + 22)
        let noteRoom: CGFloat = hasBowl ? left + radius * 1.5 : width
        return ZStack(alignment: .topLeading) {
            face(radius)
                .overlay {
                    ZStack {
                        ForEach(Nutrient.plateOrder) { nutrient in
                            if let label = labels[nutrient] { mark(nutrient, label) }
                        }
                    }
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                }
                .offset(x: left)
            if hasBowl { bowl(radius, center: center) }
            EstimateNote()
                .frame(width: noteRoom, alignment: .leading)
                .offset(y: height - 18)
        }
        .frame(width: width, height: height, alignment: .topLeading)
    }

    private func face(_ radius: CGFloat) -> PlateView {
        var view = plate.view(radius: radius, gap: PlateLabels.gap, onTap: onTap)
        view.leavesRoom = true
        return view
    }

    @ViewBuilder
    private func bowl(_ radius: CGFloat, center: CGPoint) -> some View {
        if let image = PlatePhotos.ingredient(.salt) {
            let box: CGRect = PlateLabels.bowlImage(radius: radius)
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(width: box.width, height: box.height)
                .shadow(color: Color.black.opacity(0.22), radius: 7, y: 5)
                .offset(x: center.x + box.minX, y: center.y + box.minY)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    private func mark(_ nutrient: Nutrient, _ label: PlateLabel) -> some View {
        let field: PlateField = plate.fields[nutrient] ?? .empty
        let nameHeight: CGFloat = label.plus == .beside ? PlateLabels.smallPlus + 2 : (label.nameSize * 1.2).rounded()
        let wordHeight: CGFloat = (label.wordSize * 1.2).rounded()
        return VStack(spacing: 0) {
            if label.plus == .above {
                plusSign(PlateLabels.bigPlus).padding(.bottom, 3)
            }
            HStack(spacing: 0) {
                if label.plus == .beside {
                    plusSign(PlateLabels.smallPlus).padding(.trailing, PlateLabels.smallPlusRoom - PlateLabels.smallPlus)
                }
                Text(nutrient.title).font(.system(size: label.nameSize, weight: .semibold))
                if label.hasBars { LevelMark(level: field.level).padding(.leading, 4) }
            }
            .frame(height: nameHeight)
            Text(field.word)
                .font(.system(size: label.wordSize))
                .frame(height: wordHeight)
            if label.hasNote, case .name(let name)? = plate.motifs[nutrient] {
                Text(name).font(.system(size: 12)).frame(height: 15)
            }
        }
        .foregroundStyle(Gruen.ink)
        .lineLimit(1)
        .fixedSize()
        .frame(width: label.box.width, height: label.box.height)
        .background {
            if label.isBadge { RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Gruen.page) }
        }
        .offset(x: label.box.midX, y: label.box.midY)
    }

    private func plusSign(_ size: CGFloat) -> some View {
        Image(systemName: "plus")
            .font(.system(size: size * 0.5, weight: .semibold))
            .foregroundStyle(Gruen.onInk)
            .frame(width: size, height: size)
            .background(Gruen.ink, in: Circle())
    }

    // MARK: Schrift außen (lange Wörter, sehr kleine Teller)

    private var outside: some View {
        // Auf dem kleinen iPhone etwas kleiner, damit Vorschlag und Hinweis noch ins erste Bild passen.
        let radius: CGFloat = viewport > 0 && viewport < 560 ? 100 : 132
        return VStack(alignment: .leading, spacing: 4) {
            NamedPlate(plate: plate.view(radius: radius, plus: plus, onTap: onTap), words: plate.words)
            EstimateNote()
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
