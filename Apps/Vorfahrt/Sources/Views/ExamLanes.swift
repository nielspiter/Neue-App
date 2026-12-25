import SwiftUI

/// Übungsprüfungen als Fahrspuren: Jeder Fehlerpunkt schiebt das Auto weiter, die Haltelinie ist die erlaubte Grenze.
/// Bestanden = gelbes Auto vor der Linie. Nicht bestanden = graues Auto, auch wenn es vor der Linie steht
/// (zwei falsche Fragen mit 5 Punkten).
struct ExamLanes: View {
    struct Lane: Identifiable {
        let id: UUID
        var date: Date?
        let points: Int
        let limit: Int
        let passed: Bool

        init(_ r: ExamRecord, showsDate: Bool = true) {
            id = r.id
            date = showsDate ? r.date : nil
            points = r.errorPoints
            limit = r.rules.maxPoints
            passed = r.passed
        }
    }

    let lanes: [Lane]
    /// Leere Spuren füllen das Bild auf.
    var slots = 3
    var laneHeight: CGFloat = 54
    var onTap: ((UUID) -> Void)?

    /// Alle Stellen auf einer Breite von 393 pt. Die Linie liegt immer am selben Ort, egal ob 10 oder 6 Punkte erlaubt sind.
    static let stopLine: CGFloat = 208
    /// Vordere Kante des Autos bei so vielen Fehlerpunkten.
    static func nose(points: Int, limit: Int) -> CGFloat {
        let x = stopLine - 6 + CGFloat(points - limit) * 12.8
        // Über der Grenze steht das ganze Auto hinter der Linie, nie darauf. Links bleibt Platz für das Datum.
        return points > limit ? min(324, max(stopLine + 45, x)) : max(130, x)
    }

    var body: some View {
        let rows = max(slots, lanes.count)
        VStack(spacing: 0) {
            ForEach(0..<rows, id: \.self) { i in
                if i < lanes.count {
                    lane(lanes[i])
                } else {
                    Color.clear.frame(height: laneHeight).accessibilityHidden(true)
                }
            }
        }
        .background { street(rows: rows) }
        .frame(maxWidth: .infinity)
        .dynamicTypeSize(...DynamicTypeSize.large)
    }

    private func street(rows: Int) -> some View {
        Canvas { base, size in
            var ctx = base
            ctx.scaleBy(x: size.width / 393, y: 1)
            let h = size.height
            ctx.fill(Path(CGRect(x: 0, y: 0, width: 393, height: h)), with: .color(Palette.asphalt))
            for y in [4, h - 4] {
                ctx.fill(Path(CGRect(x: 0, y: y - 0.9, width: 393, height: 1.8)), with: .color(.white.opacity(0.85)))
            }
            for i in 1..<max(2, rows) where i < rows {
                var p = Path()
                p.move(to: CGPoint(x: 0, y: laneHeight * CGFloat(i))); p.addLine(to: CGPoint(x: 393, y: laneHeight * CGFloat(i)))
                ctx.stroke(p, with: .color(.white), style: StrokeStyle(lineWidth: 2.4, dash: [16, 13], dashPhase: 6))
            }
            ctx.fill(Path(CGRect(x: Self.stopLine - 4, y: 5, width: 8, height: h - 10)), with: .color(.white))
            for (i, l) in lanes.enumerated() {
                let x = Self.nose(points: l.points, limit: l.limit), y = laneHeight * (CGFloat(i) + 0.5)
                CarArt.draw(ctx, at: CGPoint(x: x - 19.5, y: y), angle: 0, scale: 0.72, color: l.passed ? Palette.marker : CarArt.grey)
            }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder private func lane(_ l: Lane) -> some View {
        if let onTap {
            Button { onTap(l.id) } label: { texts(l) }
                .buttonStyle(QuietPress())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(label(l))
                .accessibilityAddTraits(.isButton)
        } else {
            texts(l).accessibilityElement(children: .ignore).accessibilityLabel(label(l))
        }
    }

    private func texts(_ l: Lane) -> some View {
        GeometryReader { geo in
            let k = geo.size.width / 393
            let x = Self.nose(points: l.points, limit: l.limit)
            // Vor der Linie ist rechts vom Auto nur Platz, wenn es weit genug weg steht.
            let right = l.points > l.limit || x < Self.stopLine - 34
            ZStack(alignment: .leading) {
                if let date = l.date {
                    Text(date.formatted(.dateTime.day().month(.abbreviated).locale(AppLang.locale)))
                        .font(AppFont.text(15)).padding(.leading, 24)
                }
                Text(verbatim: "\(l.points)").font(AppFont.text(17, weight: .semibold))
                    .frame(width: 40, alignment: right ? .leading : .trailing)
                    .offset(x: k * (right ? x + 9 : x - 54) - (right ? 0 : 40))
                if onTap != nil {
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold))
                        .frame(maxWidth: .infinity, alignment: .trailing).padding(.trailing, 24)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
        .frame(height: laneHeight)
        .contentShape(Rectangle())
    }

    private func label(_ l: Lane) -> String {
        let day = l.date.map { $0.formatted(.dateTime.day().month(.wide).locale(AppLang.locale)) + ": " } ?? ""
        return day + (l.passed ? T("exam.passedShort") : T("exam.failedShort")) + ", " + T("result.ruler.a11y", l.points, l.limit)
    }
}

/// Überschrift „Grenze 10“ genau über der Haltelinie.
struct LimitLabel: View {
    /// nil = die gezeigten Prüfungen haben verschiedene Grenzen, dann steht keine Zahl da.
    let limit: Int?
    var title: String?

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            if let title {
                Text(title).font(AppFont.section).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader).padding(.leading, 24)
                    .frame(maxWidth: 176, alignment: .leading).lineLimit(1).minimumScaleFactor(0.7)
            }
            GeometryReader { geo in
                Text(limit.map { T("result.limit", $0) } ?? "").font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted).fixedSize()
                    .position(x: geo.size.width * ExamLanes.stopLine / 393, y: geo.size.height / 2)
            }
            .frame(height: 22)
        }
        .dynamicTypeSize(...DynamicTypeSize.large)
        .padding(.bottom, 6)
    }
}
