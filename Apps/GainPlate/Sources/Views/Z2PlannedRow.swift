import SwiftUI
import SwiftData

/// GP-0370 (P3): Geplantes auf „Heute“. „Feste Mahlzeiten“ und „Mahlzeit einplanen“ legten Einträge an, die nur die alte
/// Oberfläche zeigte; hier stehen sie am gewählten Tag vor den Mahlzeiten. Geplant zählt nie als gegessen.
struct Z2PlannedRow: View {
    let occurrence: PlanOccurrence
    let showsNumbers: Bool
    let onEat: () -> Void
    let onSkip: () -> Void
    let onReopen: () -> Void
    let onEdit: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        Z2XxlStack(alignment: .center, spacing: style.spacing.s) {
            Z2XxlStack(spacing: style.spacing.m) {
            // Noch nicht gegessen: blasser als die Zeilen unter „Gegessen“.
            Z2FoodImage(data: occurrence.item.photo, name: occurrence.item.name, side: typeSize.isAccessibilitySize ? 120 : 44)
                .opacity(0.5)
            VStack(alignment: .leading, spacing: 2) {
                Text(occurrence.item.name)
                    .font(.body.weight(.medium))
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                Text(detail)
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            if Z2PlannedToday.canEat(occurrence.state) {
                Button(action: onEat) {
                    Text(T("gp370.planned.eat"))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(style.accentTint.color)
                        .padding(.horizontal, style.spacing.m)
                        .frame(minWidth: 44, minHeight: 44)
                        .background(Z2PlateTone.accentSoft.color, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.borderless)
                .accessibilityLabel(T("gp370.planned.eat.a11y", occurrence.item.name))
            }
            Menu {
                if Z2PlannedToday.canEat(occurrence.state) {
                    Button(T("book4.planned.skip"), action: onSkip)
                }
                if occurrence.state == .skipped {
                    Button(T("book4.planned.reopen"), action: onReopen)
                }
                Button(T("gp370.planned.edit"), action: onEdit)
            } label: {
                Image(systemName: "ellipsis")
                    .font(.body.weight(.semibold))
                    .foregroundColor(style.secondaryText.color)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(T("book4.planned.edit", occurrence.item.name))
        }
        .surfaceListSegment(isFirst: true, isLast: true)
        .opacity(occurrence.state == .skipped ? 0.6 : 1)
    }

    private var detail: String {
        let item: PlannedMeal = occurrence.item
        var parts: [String] = [T(Z2PlannedToday.stateKey(occurrence.state))]
        if showsNumbers, item.hasValues { parts.append(item.preview().kcalText) }
        return parts.joined(separator: " · ")
    }
}

/// Reine Regeln dazu (prüfbar).
enum Z2PlannedToday {
    /// „Gegessen“ erst an seinem Tag oder danach.
    static func canEat(_ state: PlanItemState) -> Bool { state == .due || state == .missed }

    static func stateKey(_ state: PlanItemState) -> String {
        switch state {
        case .upcoming: return "book4.planned.upcoming"
        case .due: return "book4.planned.due"
        case .missed: return "book4.planned.missed"
        case .skipped: return "book4.planned.skipped"
        case .done: return "book4.planned.done"
        }
    }
}
