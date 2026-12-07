import SwiftUI

/// GP-0154 (D306): Inhalt der Seite „Widgets“ in Stufe 2 (siehe `Z2WidgetsPage`). Liegt in `SimpleSettingsPage`, wie die
/// Export-Karte. Reiner Text und Zeichnung, keine Tippflächen; wächst mit der Schrift. Farben, Abstände und Radien nur
/// aus `SurfaceStyle`, keine Bewegung.
struct Z2WidgetsPageView: View {
    @Environment(PlanStore.self) private var planStore
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let gate: GateState = GateState.current(plan: planStore.plan)
        let numbers: Bool = Z2WidgetsPage.showsNumbers(gate: gate)
        Section {
            previewCard(numbers: numbers)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
        }
        Section {
            howCard
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
        }
    }

    // MARK: Vorschau

    private func previewCard(numbers: Bool) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            Text(T("gp154.preview.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            if numbers {
                Text(T("gp154.preview.sample"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(Z2WidgetsPage.Kind.allCases) { kind in
                tile(kind, numbers: numbers)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private func tile(_ kind: Z2WidgetsPage.Kind, numbers: Bool) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            mini(kind, numbers: numbers)
            Text(T(kind.nameKey))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(style.primaryText.color)
            Text(T(kind.descriptionKey))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Gezeichnete Vorschau, ähnlich dem echten Widget (`Widget/GainPlateWidget.swift`, `Widget/WidgetIntents.swift`).
    @ViewBuilder
    private func mini(_ kind: Z2WidgetsPage.Kind, numbers: Bool) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Label(AppName.display, systemImage: kind.symbol)
                .font(.caption.weight(.semibold))
                .foregroundColor(style.kcalAccent.color)
            switch kind {
            case .day:
                if numbers {
                    let span = Z2WidgetsPage.remainingSpanTexts()
                    Text(T("widgets.preview.span", span.low, span.high))
                        .font(.title3.weight(.bold))
                        .foregroundColor(style.primaryText.color)
                    Text(T("widgets.preview.kcalLeft"))
                        .font(.caption)
                        .foregroundColor(style.secondaryText.color)
                } else {
                    Text(T("prot4.widget.calm"))
                        .font(.title3.weight(.bold))
                        .foregroundColor(style.primaryText.color)
                }
            case .photo:
                Text(T("gp154.photo.cta"))
                    .font(.title3.weight(.bold))
                    .foregroundColor(style.primaryText.color)
            case .quick:
                pill(T("gp154.quick.repeat"))
                pill(T("gp154.quick.water"))
            }
        }
        .padding(style.spacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(style.background.color, in: RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous))
    }

    private func pill(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundColor(style.secondaryButtonText.color)
            .padding(.horizontal, style.spacing.m)
            .padding(.vertical, style.spacing.xs)
            .background(style.secondaryButtonFill.color, in: Capsule())
    }

    // MARK: Wie hinzufügen?

    private var howCard: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            Text(T("gp154.how.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            ForEach(Array(Z2WidgetsPage.stepKeys.enumerated()), id: \.offset) { item in
                HStack(alignment: .firstTextBaseline, spacing: style.spacing.s) {
                    Text("\(item.offset + 1)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(style.kcalAccent.color)
                        .frame(minWidth: style.spacing.l)
                        .accessibilityHidden(true)
                    Text(T(item.element))
                        .font(.subheadline)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("gp154.step.a11y", item.offset + 1, T(item.element)))
            }
            Text(T("widgets.lock"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("gp154.note"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }
}
