import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung der Woche (`LookVariant.bold`): großer Teller mit der Schrift in den Feldern, daneben das Schälchen mit Jodsalz.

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
    /// Der Vorschlag darunter ist Jodsalz: Nur dann liegt das Schälchen daneben.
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
        // Teller und Schälchen stehen zusammen in der Mitte, der Teller nie über dem linken Rand.
        let whole: CGFloat = hasBowl ? radius * 2.207 : radius * 2
        let left: CGFloat = max((width - whole) / 2, 0)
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
                if label.hasBars && !label.isBadge { LevelMark(level: field.level).padding(.leading, 4) }
            }
            .frame(height: nameHeight)
            HStack(spacing: 0) {
                Text(field.word).font(.system(size: label.wordSize))
                if label.isBadge { LevelMark(level: field.level).padding(.leading, 4) }
            }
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
        let radius: CGFloat = viewport > 0 && viewport < 560 ? 112 : 132
        return VStack(alignment: .leading, spacing: 4) {
            NamedPlate(plate: plate.view(radius: radius, plus: plus, onTap: onTap), words: plate.words)
            EstimateNote()
        }
    }
}
