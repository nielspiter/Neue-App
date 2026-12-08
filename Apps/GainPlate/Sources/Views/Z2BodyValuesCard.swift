import SwiftUI
import SwiftData
import PhotoCore

/// GP-0171: Karte „Körper“ auf „Fortschritt“ der Stufe 2 (Regel in `Z2BodyValues`). Antippen von „Alle Körperwerte“
/// öffnet den vorhandenen Bereich „Körper“ (`ProgressArea.body`, Ziel über `progressDestinations()` der Seite).
/// Farben und Maße nur über `SurfaceStyle.current`.
struct Z2BodyValuesCard: View {
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \BodyMeasure.date) private var measures: [BodyMeasure]
    @Query(sort: \BodyFatEntry.date) private var fats: [BodyFatEntry]
    let gate: GateState
    private var style: SurfaceStyle { SurfaceStyle.current }

    private var model: Z2BodyValues.Model {
        Z2BodyValues.model(waists: measures.map { (date: $0.date, cm: $0.waist) },
                           fats: fats.map { (date: $0.date, percent: $0.percent, method: $0.method, source: $0.source) },
                           gate: gate, showsChanges: Protection.showsMeasureProgress(plan: planStore.plan),
                           heightCm: planStore.plan?.heightCm)
    }

    var body: some View {
        let m: Z2BodyValues.Model = model
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp171.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            if !m.showsNumbers {
                note(T("gp171.quiet"))
            } else if m.isEmpty {
                note(T("gp171.empty"))
            } else {
                if let waist = m.waistCm {
                    row(title: T("gp171.waist"), value: Units.lengthText(waist),
                        detail: m.waistChangeCm.map { Z2BodyValues.changeText($0) })
                }
                // GP-0176: Taille geteilt durch Größe, nur Zahl mit Erklärung (keine Grenzwerte, keine Wertung).
                if let ratio = m.waistToHeight {
                    row(title: T("gp176.ratio"), value: Z2BodyValues.ratioText(ratio), detail: T("gp176.ratio.d"))
                }
                if let fat = m.fat {
                    row(title: T("gp171.fat"), value: Z2BodyValues.fatText(fat.percent), detail: Z2BodyValues.methodText(fat))
                }
            }
            NavigationLink(value: ProgressArea.body) {
                HStack(spacing: style.spacing.xs) {
                    Text(T("gp171.all"))
                        .font(.subheadline.weight(.semibold))
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .accessibilityHidden(true)
                }
                .foregroundColor(style.primaryText.color)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("gp171.all.hint"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(.subheadline)
            .foregroundColor(style.secondaryText.color)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func row(title: String, value: String, detail: String?) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            HStack(alignment: .firstTextBaseline, spacing: style.spacing.s) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                Spacer(minLength: 0)
                Text(value)
                    .font(.title3.weight(.semibold))
                    .fontDesign(style.numberDesign)
                    .monospacedDigit()
                    .foregroundColor(style.primaryText.color)
            }
            if let detail {
                Text(detail)
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
