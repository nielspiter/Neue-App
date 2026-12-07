import SwiftUI
import SwiftData
import PhotoCore

/// GP-0109 (D279, Stufe 2): „Schnell“ im Blatt „Eintragen“ als Karte. Großes Kalorienfeld, Eiweiß, Fett und Kohlenhydrate
/// zum Aufklappen, Mahlzeit als Chips, „Eintragen“ unten. Gebucht wird über dasselbe `onAdd` wie in Stufe 1; die Mahlzeit
/// ändert nur den Entwurf der Buchung (`BookingDraft`), wie der Kopf „Für: Heute · Mittag“. Tippflächen mindestens 44 pt,
/// wächst mit der Schrift, ohne Ziel und ohne Wertung. Die Logik steht in `Z2QuickEntry`.
struct Z2QuickEntryView: View {
    @Environment(BookingDraft.self) private var booking: BookingDraft?
    @Environment(\.dynamicTypeSize) private var typeSize
    let date: Date
    let onAdd: (Meal) -> Void

    @State private var name = ""
    @State private var kcal = ""
    @State private var protein = ""
    @State private var fat = ""
    @State private var carbs = ""
    @State private var alcohol = ""
    @State private var macrosOpen = false
    @AppStorage(NutrientPrefs.alcoholFieldKey) private var tracksAlcohol = false
    @ScaledMetric(relativeTo: .body) private var tapSide: CGFloat = 48
    @ScaledMetric(relativeTo: .largeTitle) private var bigSize: CGFloat = 44

    private var style: SurfaceStyle { SurfaceStyle.current }
    private var xxl: Bool { Z2XxlLayout.stacked(for: typeSize, stage2: SurfaceStyle.isStage2()) }
    private var minTap: CGFloat { max(tapSide, 44) }
    private var slots: [MealSlotDef] { MealSlots.load() }
    private var check: Z2QuickEntry.Check {
        Z2QuickEntry.check(kcal: kcal, protein: protein, fat: fat, carbs: carbs, alcohol: alcohol, tracksAlcohol: tracksAlcohol)
    }
    private var canSave: Bool { check == .ok }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                entryCard
                if let booking { mealCard(booking) }
                presetsCard
            }
            .padding(style.spacing.m)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(style.background.color)
        .safeAreaInset(edge: .bottom) {
            Button { save() } label: {
                Text(BookingLabel.confirm(booking, fallback: T("quick.add")))
            }
            .buttonStyle(SurfacePrimaryButtonStyle())
            .disabled(!canSave)
            .opacity(canSave ? 1 : 0.5)
            .accessibilityHint(T("z2.quick.save.hint"))
            .padding(.horizontal, style.spacing.m)
            .padding(.vertical, style.spacing.s)
            .background(style.background.color)
        }
    }

    // MARK: Karte mit Zahlen

    private var entryCard: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("z2.quick.title"))
                .font(.title3.weight(.bold))
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            TextField(T("result.name"), text: $name)
                .frame(minHeight: minTap)
                .accessibilityLabel(T("result.name"))
            HStack(alignment: .firstTextBaseline, spacing: style.spacing.s) {
                TextField("0", text: $kcal)
                    .keyboardType(.decimalPad)
                    .font(.system(size: bigSize, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundColor(style.primaryText.color)
                    .minimumScaleFactor(0.5)
                    .frame(minHeight: max(minTap, bigSize * 1.3))
                    .accessibilityLabel(T("macro.kcal"))
                Text(Units.energySymbol)
                    .font(.title3.weight(.semibold))
                    .foregroundColor(style.secondaryText.color)
                    .accessibilityHidden(true)
            }
            if let key = Z2QuickEntry.messageKey(check) {
                Text(T(key))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(T("log.quick.footer"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button {
                macrosOpen.toggle()
            } label: {
                HStack {
                    Text(T("z2.quick.macros"))
                        .font(.headline)
                        .foregroundColor(style.primaryText.color)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 8)
                    Image(systemName: macrosOpen ? "chevron.up" : "chevron.down")
                        .foregroundColor(style.secondaryText.color)
                }
                .frame(minHeight: minTap)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(macrosOpen ? T("z2.quick.macros.open") : T("z2.quick.macros.closed"))
            if macrosOpen {
                macroField(T("macro.protein"), text: $protein)
                macroField(T("macro.fat"), text: $fat)
                macroField(T("macro.carbs"), text: $carbs)
                if tracksAlcohol { macroField(T("nutr.alcohol"), text: $alcohol) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private func macroField(_ title: String, text: Binding<String>) -> some View {
        HStack {
            Text(title).foregroundColor(style.primaryText.color)
            Spacer(minLength: 8)
            TextField("0", text: text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(minWidth: 70, maxWidth: 110)
                .accessibilityLabel(title)
            Text("g").foregroundColor(style.secondaryText.color).accessibilityHidden(true)
        }
        .frame(minHeight: minTap)
    }

    // MARK: Mahlzeit

    private func mealCard(_ draft: BookingDraft) -> some View {
        let chips: [Z2QuickEntry.Chip] = Z2QuickEntry.chips(slots: slots, selectedID: draft.slotID)
        return VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("z2.quick.meal"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: xxl ? [GridItem(.flexible())] : [GridItem(.adaptive(minimum: 96), spacing: style.spacing.xs)],
                      spacing: style.spacing.xs) {
                ForEach(chips) { chip in
                    Button {
                        if Z2QuickEntry.choose(chip.id, in: draft, slots: slots) { Haptics.tick() }
                    } label: {
                        Text(chip.title)
                            .font(.subheadline.weight(.semibold))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity, minHeight: minTap)
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(chip.selected ? style.primaryButtonText.color : style.primaryText.color)
                    .background(chip.selected ? style.primaryButtonFill.color : style.secondaryButtonFill.color,
                                in: RoundedRectangle(cornerRadius: 12))
                    .accessibilityLabel(chip.title)
                    .accessibilityAddTraits(chip.selected ? .isSelected : [])
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    // MARK: Häufige Extras (wie in Stufe 1)

    private var presetsCard: some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Text(T("quick.presets"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            ForEach(QuickPresets.all, id: \.0) { preset in
                Button {
                    onAdd(Meal(date: date, name: preset.0, kcal: preset.1, protein: preset.2, origin: .list))
                } label: {
                    HStack {
                        Text(preset.0).multilineTextAlignment(.leading)
                        Spacer(minLength: 8)
                        Text(Units.energyText(preset.1) + " · \(preset.2.whole) g")
                            .font(.footnote).foregroundColor(style.secondaryText.color)
                    }
                    .frame(minHeight: minTap)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundColor(style.primaryText.color)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    // MARK: Speichern

    private func save() {
        guard canSave else { return }
        let meal: Meal = Z2QuickEntry.meal(date: date, name: name, kcal: kcal, protein: protein, fat: fat, carbs: carbs,
                                           alcohol: alcohol, tracksAlcohol: tracksAlcohol, defaultName: T("quick.defaultName"))
        onAdd(meal)
    }
}
