import SwiftUI
import PhotoCore

/// „Ringfarben erklärt“ (D33): was die Farben und Ringe auf Heute bedeuten. Eigene Texte, keine Wertung.
struct NewRingsExplainedView: View {
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                item(color: style.kcalAccent.color, title: T("macro.kcal"), text: T(Z2Plate.isOn() ? "s2.rings.plate" : "ns.rings.kcal"))
                item(color: style.accent(for: .protein).color, title: T("macro.protein"), text: T("ns.rings.macro"))
                item(color: style.accent(for: .carbs).color, title: T("macro.carbs"), text: T("ns.rings.macro"))
                item(color: style.accent(for: .fat).color, title: T("macro.fat"), text: T("ns.rings.macro"))
                VStack(alignment: .leading, spacing: style.spacing.xs) {
                    Text(T("ns.rings.week.title")).font(.headline).foregroundColor(style.primaryText.color)
                    Text(T("ns.rings.week")).font(.subheadline).foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .surfaceCard()
                Text(T("ns.rings.note"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(style.spacing.m)
        }
        .background(style.background.color)
        .navigationTitle(T("ns.rings.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func item(color: Color, title: String, text: String) -> some View {
        HStack(alignment: .top, spacing: style.spacing.s) {
            ZStack {
                Circle().stroke(color.opacity(0.2), lineWidth: 5)
                Circle().trim(from: 0, to: 0.7).stroke(color, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
            .frame(width: 32, height: 32)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                Text(title).font(.headline).foregroundColor(style.primaryText.color)
                Text(text).font(.subheadline).foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }
}
