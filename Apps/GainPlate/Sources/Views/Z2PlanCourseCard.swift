import SwiftUI
import Charts
import PhotoCore

/// GP-0182: Karte „Soll und Ist“ auf „Fortschritt“ der Stufe 2 (Regel `Z2PlanCourse`). Soll als ruhige Linie (nach heute
/// gestrichelt bis zum Ziel), Ist als kräftige Linie, der Abstand dazwischen schraffiert (senkrechte feine Striche).
/// Farben und Maße nur über `SurfaceStyle.current`; das Diagramm ist für VoiceOver ausgeblendet, ein Satz beschreibt es.
struct Z2PlanCourseCard: View {
    let model: Z2PlanCourse.Model
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp182.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            chart
                .frame(height: NewTypeScaling.chartHeight(base: 170, size: typeSize))
                .accessibilityHidden(true)
            HStack(spacing: style.spacing.m) {
                legend(T("gp182.legend.ist"), color: style.kcalAccent.color, dashed: false)
                legend(T("gp182.legend.soll"), color: style.secondaryText.color, dashed: true)
            }
            .font(.caption)
            .accessibilityHidden(true)
            if let line = Z2PlanCourse.gapLine(model.gapToday) {
                Text(line)
                    .font(.subheadline)
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(T("gp182.goal", Units.massText(model.goalKg), model.goalDate.formatted(.dateTime.month(.wide).year())))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        // GP-0216: eigener Satz für VoiceOver statt der sichtbaren Zeilen („gestrichelte Linie …“ hilft dort nicht).
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("gp182.title"))
        .accessibilityHint(T("gp182.a11y"))
        .accessibilityValue(Z2PlanCourse.spokenSummary(model))
    }

    private var chart: some View {
        Chart {
            // Schraffur: feine senkrechte Striche zwischen Soll und Ist.
            ForEach(Array(model.gaps.enumerated()), id: \.offset) { _, gap in
                RuleMark(x: .value("Tag", gap.date),
                         yStart: .value("Soll", Units.displayMass(gap.soll)),
                         yEnd: .value("Ist", Units.displayMass(gap.ist)))
                    .foregroundStyle(style.kcalAccent.color.opacity(0.35))
                    .lineStyle(StrokeStyle(lineWidth: 1))
            }
            ForEach(Array(model.sollPast.enumerated()), id: \.offset) { _, p in
                LineMark(x: .value("Tag", p.date), y: .value("kg", Units.displayMass(p.kg)), series: .value("Linie", "Soll"))
                    .foregroundStyle(style.secondaryText.color)
                    .lineStyle(StrokeStyle(lineWidth: 2))
            }
            ForEach(Array(model.sollFuture.enumerated()), id: \.offset) { _, p in
                LineMark(x: .value("Tag", p.date), y: .value("kg", Units.displayMass(p.kg)), series: .value("Linie", "Plan"))
                    .foregroundStyle(style.secondaryText.color)
                    .lineStyle(StrokeStyle(lineWidth: 2, dash: [4, 3]))
            }
            ForEach(Array(model.ist.enumerated()), id: \.offset) { _, p in
                LineMark(x: .value("Tag", p.date), y: .value("kg", Units.displayMass(p.kg)), series: .value("Linie", "Ist"))
                    .foregroundStyle(style.kcalAccent.color)
                    .lineStyle(StrokeStyle(lineWidth: 3))
                    .interpolationMethod(.monotone)
            }
            RuleMark(x: .value("Heute", model.today))
                .foregroundStyle(style.cardBorder.color)
                .lineStyle(StrokeStyle(lineWidth: 1))
            // GP-0210: dünner Strich, wo die laufende Phase (Halten, Definieren) begann; ohne Wertung, ohne Farbe.
            if let phaseStart = model.phaseStart {
                RuleMark(x: .value("Phase", phaseStart))
                    .foregroundStyle(style.secondaryText.color)
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [2, 3]))
            }
        }
        .chartYScale(domain: .automatic(includesZero: false))
    }

    private func legend(_ title: String, color: Color, dashed: Bool) -> some View {
        HStack(spacing: style.spacing.xs) {
            Capsule()
                .stroke(color, style: StrokeStyle(lineWidth: 3, dash: dashed ? [4, 3] : []))
                .frame(width: 18, height: 3)
            Text(title)
                .foregroundColor(style.secondaryText.color)
        }
    }
}
