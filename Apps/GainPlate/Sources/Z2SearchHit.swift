import SwiftUI
import PhotoCore

/// GP-0124 (D286, Stufe 2): Suchtreffer als Zeile mit Portion und kcal. Antippen öffnet das Lebensmittel-Detail (D268,
/// `PortionSheet` mit `Z2FoodDetailHeader`), der Plus-Knopf trägt die übliche Portion direkt ein; Rückgängig steht in der
/// einen Leiste (`UndoBar`, über `Booking.commit` und `MealUndo`). Gebucht wird über den vorhandenen Weg, keine zweite
/// Buchungslogik. Nur neue Oberfläche und Stufe 2 (`SurfaceStyle.isStage2`, nie der rohe Schlüssel); Stufe 1 bleibt.
enum Z2SearchHit {
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// kcal in der Zeile nur, wo der Schutz Zahlen zeigt (Schutzfall und „wenige Zahlen“ wie in Stufe 1: ohne kcal).
    static func showsKcal(_ gate: GateState) -> Bool { ProtectionGate.showsNumbers(.entryValues, gate) }

    /// Die übliche Portion, mit der der Plus-Knopf einträgt (wie der Vorschlag und das Lesezeichen).
    static func quickGrams(_ product: FoodProduct) -> Double { product.defaultGrams }

    /// Zeile unter dem Namen: Marke (falls vorhanden), Portion und, wo erlaubt, kcal dafür.
    static func detail(_ product: FoodProduct, showsKcal: Bool) -> String {
        let grams = quickGrams(product)
        let core: String = showsKcal
            ? T("gp131.suggest.detail", product.amountText(grams), Int(product.amount(grams: grams).kcal))
            : product.amountText(grams)
        return product.brand.isEmpty ? core : "\(product.brand) · \(core)"
    }

    /// Eintrag für den Plus-Knopf: die übliche Portion am gewählten Tag.
    static func quickMeal(_ product: FoodProduct, date: Date) -> Meal {
        product.diaryMeal(amount: quickGrams(product), date: date)
    }
}

/// Eine Trefferzeile der Stufe 2: Name und Portion (Tipp öffnet das Detail), optional Lesezeichen, rechts Plus.
struct Z2SearchHitRow: View {
    let product: FoodProduct
    /// nil = ohne Lesezeichen.
    let isSaved: Bool?
    let onOpen: () -> Void
    let onAdd: () -> Void
    let onBookmark: () -> Void

    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    private var style: SurfaceStyle { SurfaceStyle.current }

    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
    }

    var body: some View {
        let detail: String = Z2SearchHit.detail(product, showsKcal: Z2SearchHit.showsKcal(gate))
        HStack(spacing: style.spacing.xs) {
            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: style.spacing.xs) {
                    Text(product.name)
                        .font(.body.weight(.semibold))
                        .foregroundColor(style.primaryText.color)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(detail)
                        .font(.footnote.monospacedDigit())
                        .foregroundColor(style.secondaryText.color)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, minHeight: Z2SearchExtras.minTap, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(product.name + ", " + detail)
            .accessibilityHint(T("gp124.hit.open.a11y"))
            if let isSaved {
                Button(action: onBookmark) {
                    Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                        .font(.title3)
                        .foregroundColor(isSaved ? style.kcalAccent.color : style.secondaryText.color)
                        .frame(minWidth: Z2SearchExtras.minTap, minHeight: Z2SearchExtras.minTap)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isSaved ? T(Stage2Wording.key("ns.search.unsave")) : T(Stage2Wording.key("ns.search.save")))
            }
            Button(action: onAdd) {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                    .foregroundColor(style.kcalAccent.color)
                    .frame(minWidth: Z2SearchExtras.minTap, minHeight: Z2SearchExtras.minTap)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("gp124.hit.add.a11y", product.name))
            .accessibilityHint(T("gp124.hit.add.hint", product.amountText(Z2SearchHit.quickGrams(product))))
        }
        .padding(.vertical, style.spacing.xs)
    }
}
