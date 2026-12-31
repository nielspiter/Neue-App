import SwiftUI
import UIKit

// Neue Gestaltung des Ergebnisses (`LookVariant.bold`): das eigene Foto mit Strichen und die Zeilen darunter.

/// Der Ausschnitt mit der Zutatenliste, Auffälliges angestrichen. Der farbige Rand mit dunkler Kante bleibt auf jeder Packung sichtbar,
/// auch auf dunkler oder gelber.
struct LabelPhotoView: View {
    let image: UIImage
    let plan: LabelPhotoPlan
    let results: [IngredientResult]

    var body: some View {
        let crop = plan.crop
        ZKStyle.soft
            .frame(width: crop.size.width, height: crop.size.height)
            .overlay(alignment: .topLeading) {
                ZStack(alignment: .topLeading) {
                    Image(uiImage: image).resizable()
                        .frame(width: image.size.width * crop.scale, height: image.size.height * crop.scale)
                        .offset(x: crop.origin.x, y: crop.origin.y)
                    ForEach(plan.found.marks) { mark in stroke(mark) }
                }
            }
            .clipped()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("result.photo.spoken", names))
            .accessibilityAddTraits(.isImage)
    }

    private var names: String {
        results.filter { $0.worst != .fits }.map(\.listLabel).joined(separator: ", ")
    }

    @ViewBuilder private func stroke(_ mark: LabelFinder.Mark) -> some View {
        let wide: CGFloat = image.size.width * plan.crop.scale
        let shape = LabelMarkShape(points: mark.corners.map { plan.crop.point($0, image: image.size) },
                                   left: LabelMarkShape.side(gap: mark.before.map { $0 * wide }),
                                   right: LabelMarkShape.side(gap: mark.after.map { $0 * wide }))
        let verdict: Verdict = results.first { $0.index == mark.owner }?.worst ?? .unclear
        if verdict == .fits {
            // Strittig ohne Folge (Aroma): umrandet, aber nicht in der Farbe von „fraglich“.
            shape.stroke(Color.white, lineWidth: 3)
            shape.stroke(ZKStyle.onMark, style: StrokeStyle(lineWidth: 1.5, dash: [3, 2.5]))
        } else {
            shape.fill(verdict.stroke).blendMode(.multiply)
            shape.stroke(ZKStyle.onMark.opacity(0.6), lineWidth: 3)
            shape.stroke(verdict.stroke, lineWidth: 1.8)
        }
    }
}

/// Viereck um ein Stück Text, mit etwas Überstand.
struct LabelMarkShape: Shape {
    /// Oben links, oben rechts, unten rechts, unten links.
    let points: [CGPoint]
    /// Überstand links und rechts.
    var left: CGFloat = LabelMarkShape.most
    var right: CGFloat = LabelMarkShape.most

    static let most: CGFloat = 3

    /// Neben einem Nachbarwort endet der Rahmen in der ersten Hälfte der Lücke; `nil` = frei.
    static func side(gap: CGFloat?) -> CGFloat {
        guard let gap else { return most }
        return min(most, max(0, gap / 2 - 1))
    }

    func path(in rect: CGRect) -> Path {
        guard points.count == 4 else { return Path() }
        let rise: CGFloat = 1
        var path = Path()
        path.move(to: CGPoint(x: points[0].x - left, y: points[0].y - rise))
        path.addLine(to: CGPoint(x: points[1].x + right, y: points[1].y - rise))
        path.addLine(to: CGPoint(x: points[2].x + right, y: points[2].y + rise))
        path.addLine(to: CGPoint(x: points[3].x - left, y: points[3].y + rise))
        path.closeSubpath()
        return path
    }
}

/// Je auffälliger Zutat eine Zeile, danach das Strittige ohne Folge für das Urteil. „woher?“ und „strittig“ stehen direkt daran; Tippen klappt
/// die Erklärung mit allen Wegen weiter darunter auf.
struct CauseRows: View {
    let results: [IngredientResult]
    let namesDiets: Bool
    @Binding var selected: Int?
    let detail: (IngredientResult) -> IngredientDetail

    @State private var showsAll = false

    var body: some View {
        let all = ResultWording.causeItems(results, namesDiets: namesDiets)
        let shown = showsAll ? all : Array(all.prefix(ResultWording.causeLimit))
        let hints = ResultWording.hintItems(results)
        let shownHints = showsAll ? hints : Array(hints.prefix(Self.hintLimit))
        let hidden: Int = all.count - shown.count + hints.count - shownHints.count
        VStack(alignment: .leading, spacing: 0) {
            ForEach(shown + shownHints) { entry in
                row(entry)
                if selected == entry.id { detail(entry.item).padding(.bottom, 10) }
            }
            if hidden > 0 {
                Button(T("mark.more", hidden)) { showsAll = true }.buttonStyle(ZKLinkButtonStyle())
            }
        }
    }

    private static let hintLimit = 2

    /// Das Zusatzwort, sofern es nicht schon im Satz steht.
    private func field(_ entry: ResultWording.CauseItem) -> String? {
        guard let field = entry.item.field, !entry.cause.text.contains(field) else { return nil }
        return field
    }

    private func row(_ entry: ResultWording.CauseItem) -> some View {
        let isOpen = selected == entry.id
        let isHint = entry.cause.verdict == .fits
        let note = field(entry)
        let spoken: [String] = [entry.cause.text, isHint ? nil : entry.cause.verdict.word, note].compactMap { $0 }
        return Button {
            withAnimation(.easeOut(duration: 0.2)) { selected = isOpen ? nil : entry.id }
        } label: {
            HStack(spacing: 9) {
                if isHint {
                    // Gestrichelt wie der Rahmen auf dem Foto, nicht in der Farbe eines Urteils.
                    Image(systemName: "circle.dashed").font(.system(size: ZKStyle.scaled(18) * 0.92)).foregroundStyle(ZKStyle.mute)
                        .accessibilityHidden(true)
                } else {
                    VerdictGlyph(verdict: entry.cause.verdict, size: 18)
                }
                Text(entry.cause.text).font(ZKStyle.text(17)).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                if let note { MarkerNote(text: note, em: ZKStyle.scaled(17)).fixedSize() }
                Image(systemName: isOpen ? "chevron.up" : "chevron.down").font(.system(size: 13, weight: .semibold))
                    .accessibilityHidden(true)
            }
            .foregroundStyle(ZKStyle.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(spoken.joined(separator: ", "))
        .accessibilityHint(T("result.tap.hint"))
        .accessibilityAddTraits(isOpen ? .isSelected : [])
    }
}
