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
        let shape = LabelMarkShape(points: mark.corners.map { plan.crop.point($0, image: image.size) })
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
private struct LabelMarkShape: Shape {
    /// Oben links, oben rechts, unten rechts, unten links.
    let points: [CGPoint]

    func path(in rect: CGRect) -> Path {
        guard points.count == 4 else { return Path() }
        let side: CGFloat = 3
        let rise: CGFloat = 1
        var path = Path()
        path.move(to: CGPoint(x: points[0].x - side, y: points[0].y - rise))
        path.addLine(to: CGPoint(x: points[1].x + side, y: points[1].y - rise))
        path.addLine(to: CGPoint(x: points[2].x + side, y: points[2].y + rise))
        path.addLine(to: CGPoint(x: points[3].x - side, y: points[3].y + rise))
        path.closeSubpath()
        return path
    }
}

/// Je auffälliger Zutat eine Zeile; Tippen klappt ihre Erklärung darunter auf.
struct CauseRows: View {
    let results: [IngredientResult]
    let namesDiets: Bool
    @Binding var selected: Int?
    let detail: (IngredientResult) -> IngredientDetail

    @State private var showsAll = false

    var body: some View {
        let all = ResultWording.causeItems(results, namesDiets: namesDiets)
        let shown = showsAll ? all : Array(all.prefix(ResultWording.causeLimit))
        VStack(alignment: .leading, spacing: 0) {
            ForEach(shown) { entry in
                row(entry)
                if selected == entry.id { detail(entry.item).padding(.bottom, 10) }
            }
            if all.count > shown.count {
                Button(T("mark.more", all.count - shown.count)) { showsAll = true }.buttonStyle(ZKLinkButtonStyle())
            }
        }
    }

    private func row(_ entry: ResultWording.CauseItem) -> some View {
        let isOpen = selected == entry.id
        return Button {
            withAnimation(.easeOut(duration: 0.2)) { selected = isOpen ? nil : entry.id }
        } label: {
            HStack(spacing: 9) {
                VerdictGlyph(verdict: entry.cause.verdict, size: 18)
                Text(entry.cause.text).font(ZKStyle.text(17)).multilineTextAlignment(.leading)
                Spacer(minLength: 4)
                Image(systemName: isOpen ? "chevron.up" : "chevron.down").font(.system(size: 13, weight: .semibold))
                    .accessibilityHidden(true)
            }
            .foregroundStyle(ZKStyle.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(entry.cause.text + ", " + entry.cause.verdict.word)
        .accessibilityHint(T("result.tap.hint"))
        .accessibilityAddTraits(isOpen ? .isSelected : [])
    }
}
