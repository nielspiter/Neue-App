import SwiftUI
import PhotoCore

/// Seite nach dem Fragebogen: vier Schritte bis zur ersten Ansitz-Entscheidung, dann geht es auf die Karte.
/// Designprüfung D9: statt Karten mit Farbkreisen eine kleine Revierkarte mit Geruchsfahnen (das Markenzeichen der App)
/// und darunter die Schritte als schlichte nummerierte Zeilen.
struct PlanView: View {
    let onContinue: () -> Void

    private let steps = ["plan.s1", "plan.s2", "plan.s3", "plan.s4"]  // Unterzeile je Schritt: <Schlüssel>.d (Lauf 4, D23)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                Text(T("plan.title")).jkRole(.title)
                    .fixedSize(horizontal: false, vertical: true)
                PlanMap()
                    .frame(maxWidth: .infinity)
                    .frame(height: 260)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(Array(steps.enumerated()), id: \.offset) { item in
                        HStack(alignment: .firstTextBaseline, spacing: 14) {
                            Text("\(item.offset + 1)").font(JKFont.heading(20)).monospacedDigit()
                                .frame(minWidth: 18, alignment: .leading)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T(item.element)).font(JKFont.bodyStrong)
                                Text(T(item.element + ".d")).font(JKFont.sub).foregroundStyle(Color.readableSecondary)
                            }
                            .fixedSize(horizontal: false, vertical: true)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(PremiumMetrics.outer)
            .padding(.top, PremiumMetrics.section)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("plan.privacy")).font(JKFont.note).foregroundStyle(Color.readableSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("plan.go"), action: onContinue).buttonStyle(.jkPrimary)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(PremiumMetrics.outer)
            .background(Color(uiColor: .systemBackground))
        }
        // Text läuft beim Blättern nicht unter Uhr und Akku.
        .overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Color(uiColor: .systemBackground), ignoresSafeAreaEdges: .top)
        }
        .background(Color(uiColor: .systemBackground).ignoresSafeArea())
    }
}

/// Bild der Begrüßung: die Windscheibe eines Sitzes, wie sie im Reiter „Ansitz“ steht – Wind aus Südwest, Sitz passt.
struct WelcomeHero: View {
    var body: some View {
        VStack(spacing: 14) {
            WindCompass(good: [.sw, .s], wind: .sw, size: 176)
            HStack(spacing: 6) {
                Image(systemName: "checkmark").font(.footnote.weight(.bold))
                Text(T("q.hero"))
            }
            .font(JKFont.bodyStrong)
            .foregroundStyle(AppRecipe.good)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("q.hero"))
    }
}

/// Kleine gezeichnete Revierkarte: Grenze, drei Sitze, Wind aus Südwest, Fahnen grün/grün/rot wie auf der echten Karte.
private struct PlanMap: View {
    var body: some View {
        Canvas { ctx, size in
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
                ? UIColor(red: 0x1C / 255, green: 0x23 / 255, blue: 0x21 / 255, alpha: 1) : UIColor(red: 0xEE / 255, green: 0xF3 / 255, blue: 0xF1 / 255, alpha: 1) })))
            func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * size.width, y: y * size.height) }
            var border = Path()
            border.addLines([pt(0.18, 0.18), pt(0.62, 0.10), pt(0.84, 0.36), pt(0.78, 0.84), pt(0.34, 0.90), pt(0.12, 0.56)])
            border.closeSubpath()
            ctx.fill(border, with: .color(AppRecipe.revierFill))
            ctx.stroke(border, with: .color(AppRecipe.ink), lineWidth: 2.5)
            let seats: [(CGPoint, WindFit)] = [(pt(0.32, 0.36), .good), (pt(0.58, 0.62), .good), (pt(0.66, 0.28), .bad)]
            // Wind aus Südwest: Witterung zieht nach Nordosten (45°, Bildschirm: nach rechts oben).
            let a = Angle.degrees(45 - 90).radians, half = Angle.degrees(20).radians, len = min(size.width, size.height) * 0.34
            for (p, fit) in seats {
                for (inner, outer, alpha) in [(0.0, 0.6, 0.28), (0.6, 0.8, 0.17), (0.8, 1.0, 0.08)] {
                    var wedge = Path()
                    wedge.addArc(center: p, radius: len * outer, startAngle: .radians(a - half), endAngle: .radians(a + half), clockwise: false)
                    wedge.addArc(center: p, radius: len * inner, startAngle: .radians(a + half), endAngle: .radians(a - half), clockwise: true)
                    wedge.closeSubpath()
                    ctx.fill(wedge, with: .color(AppRecipe.flagColor(fit).opacity(alpha)))
                }
                let r: CGFloat = 11
                let dot = Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r))
                ctx.fill(dot, with: .color(.white))
                ctx.stroke(dot, with: .color(AppRecipe.color(fit)), lineWidth: 3)
            }
        }
    }
}
