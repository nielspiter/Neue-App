import SwiftUI
import PhotoCore

/// GP-0059 (D229, Inventar Nr. 48, Stufe 2): kleines Blatt „Wasser eintragen“ mit Glasgröße, Anzahl Gläser und heutiger
/// Summe, zusätzlich zu den Schnellknöpfen auf der Wasser-Karte. Es gibt kein neues Datenmodell: gespeichert wird wie bei
/// den Schnellknöpfen in ganzen Gläsern (`EverydayLog`), die Glasgröße ist die vorhandene Einstellung (`glassMlKey`).
/// Nur Anzeige und Eintragen: kein Ziel, keine Wertung, nichts wird gesendet. Das Blatt hängt an der Wasser-Karte; die
/// erscheint nur, wenn der Schutz Wasser zeigt und der Nutzer „Wasser erfassen“ eingeschaltet hat.
enum Z2WaterSheet {
    /// Eigenes Test-Startargument `-z2WaterSheet YES`: öffnet das Blatt beim Zeigen der Karte (nur für private Bildpaare).
    /// Ab Werk AUS, kein Umschalten für Nutzer.
    static let screenshotKey = "z2WaterSheet"

    /// Nur neue Oberfläche und Stufe 2; Stufe 2 kommt aus `SurfaceStyle.current(defaults:)`, nicht aus dem rohen Schalter.
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.current(defaults: defaults, fallback: fallback) == .stage2
    }

    /// Nur mit Startargument UND Stufe 2.
    static func opensAtStart(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        isOn(defaults: defaults, fallback: fallback) && defaults.bool(forKey: screenshotKey)
    }

    /// Glasgrößen zur Auswahl in ml (alle innerhalb von `EverydaySettings.glassRange`).
    static let glassChoices: [Int] = [150, 200, 250, 330, 500]

    /// Glasgröße immer im erlaubten Bereich der Einstellung.
    static func clampedGlassMl(_ ml: Int) -> Int {
        min(max(ml, EverydaySettings.glassRange.lowerBound), EverydaySettings.glassRange.upperBound)
    }

    /// Wie viele Gläser heute noch dazukommen dürfen (Obergrenze `EverydaySettings.maxGlasses`).
    static func room(currentGlasses: Int) -> Int { max(EverydaySettings.maxGlasses - max(currentGlasses, 0), 0) }

    /// Anzahl der Gläser im Blatt: mindestens 1, höchstens das, was heute noch Platz hat (0, wenn keiner mehr passt).
    static func clampedCount(_ count: Int, currentGlasses: Int) -> Int {
        min(max(count, 1), room(currentGlasses: currentGlasses))
    }

    /// Menge in ml für `count` Gläser: Glasgröße mal Anzahl (wie bei den Schnellknöpfen).
    static func milliliters(count: Int, glassMl: Int) -> Int {
        EverydayRules.milliliters(glasses: count, glassMl: clampedGlassMl(glassMl))
    }

    /// Heutige Summe in ml, wenn `count` Gläser eingetragen wären (begrenzt wie die Speicherung).
    static func totalMl(currentGlasses: Int, adding count: Int, glassMl: Int) -> Int {
        let glasses: Int = min(max(currentGlasses, 0) + max(count, 0), EverydaySettings.maxGlasses)
        return EverydayRules.milliliters(glasses: glasses, glassMl: clampedGlassMl(glassMl))
    }

    // MARK: Zahlfeld (GP-0134, Inventar Nr. 48)

    /// Größte Menge, die das Zahlfeld annimmt (ml). Mehr passt ohnehin nicht in die Obergrenze der Gläser.
    static let maxTypedMl: Int = 5000

    /// Eingabe im Zahlfeld als ml: nur Ziffern (Leerzeichen und Tausenderpunkte werden übergangen), 1 bis `maxTypedMl`.
    /// Leer oder ungültig: `nil`.
    static func typedMl(_ text: String) -> Int? {
        let digits: String = text.filter { $0.isNumber && $0.isASCII }
        guard !digits.isEmpty, digits.count <= 6, let value = Int(digits), value >= 1, value <= maxTypedMl else { return nil }
        return value
    }

    /// Gläser für eine getippte Menge: gespeichert wird weiter in ganzen Gläsern der gewählten Größe (kein neues
    /// Datenmodell), also gerundet auf ganze Gläser, mindestens eins. Das Blatt zeigt die tatsächlich gebuchte Menge an.
    static func count(forMl ml: Int, glassMl: Int) -> Int {
        let size: Int = clampedGlassMl(glassMl)
        guard ml > 0, size > 0 else { return 1 }
        return max(Int((Double(ml) / Double(size)).rounded()), 1)
    }

    /// Weicht die gebuchte Menge von der getippten ab? Dann sagt das Blatt, was wirklich gespeichert wird.
    static func differs(typedMl: Int, count: Int, glassMl: Int) -> Bool {
        milliliters(count: count, glassMl: glassMl) != typedMl
    }

    /// Eintragen: bucht `count` Gläser auf den Tag und gibt die neue Gläserzahl zurück.
    @discardableResult
    static func add(count: Int, on date: Date, log: EverydayLog = .standard) -> Int {
        let n: Int = clampedCount(count, currentGlasses: log.glasses(on: date))
        if n > 0, room(currentGlasses: log.glasses(on: date)) > 0 { log.addGlass(n, on: date) }
        return log.glasses(on: date)
    }
}

/// Das Blatt selbst. Große Tippflächen (mindestens 44 pt), wächst mit der Schrift, ohne Ziel und ohne Wertung.
struct Z2WaterSheetView: View {
    let day: Date
    @Environment(\.dismiss) private var dismiss
    @AppStorage(EverydaySettings.glassMlKey) private var glassMl = EverydaySettings.glassMl
    @State private var glasses = 0
    @State private var count = 1
    /// GP-0134 (Nr. 48): Text im Zahlfeld (ml); leer = nur Anzahl und Glasgröße zählen.
    @State private var typed = ""
    @FocusState private var typing: Bool
    @ScaledMetric(relativeTo: .body) private var tapSide: CGFloat = 48
    @Environment(\.dynamicTypeSize) private var typeSize
    /// GP-0080 (D250): größte Schrift in Stufe 2: eine Spalte, Zahl über den Knöpfen.
    private var xxl: Bool { Z2XxlLayout.stacked(for: typeSize, stage2: SurfaceStyle.isStage2()) }
    /// Tippfläche der Knöpfe: wächst mit der Schrift, bei größter Schrift höchstens 88 pt, damit beide Knöpfe nebeneinander passen.
    private var side: CGFloat { xxl ? min(tapSide, 88) : tapSide }

    private var style: SurfaceStyle { SurfaceStyle.current }
    private var room: Int { Z2WaterSheet.room(currentGlasses: glasses) }
    private var addMl: Int { Z2WaterSheet.milliliters(count: count, glassMl: glassMl) }
    private var todayMl: Int { Z2WaterSheet.totalMl(currentGlasses: glasses, adding: 0, glassMl: glassMl) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                Text(T("z2.water.sheet.title"))
                    .font(.title2.weight(.bold))
                    .foregroundColor(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("z2.water.sheet.today"))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                    Text(T("alltag.water.ml", todayMl))
                        .font(.largeTitle.weight(.bold)).monospacedDigit()
                        .foregroundColor(style.primaryText.color)
                    Text(T("alltag.water.glasses", glasses))
                        .font(.subheadline)
                        .foregroundColor(style.secondaryText.color)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .surfaceCard()
                .accessibilityElement(children: .combine)
                .accessibilityLabel(T("z2.water.sheet.today.a11y", todayMl, glasses))

                VStack(alignment: .leading, spacing: style.spacing.s) {
                    Text(T("z2.water.sheet.size"))
                        .font(.headline)
                        .foregroundColor(style.primaryText.color)
                    LazyVGrid(columns: xxl ? [GridItem(.flexible())] : [GridItem(.adaptive(minimum: 84), spacing: style.spacing.xs)],
                              spacing: style.spacing.xs) {
                        ForEach(Z2WaterSheet.glassChoices, id: \.self) { ml in
                            Button { glassMl = ml } label: {
                                Text(T("alltag.water.ml", ml)).font(.subheadline.weight(.semibold)).monospacedDigit()
                                    .frame(maxWidth: .infinity, minHeight: tapSide)
                            }
                            .buttonStyle(.plain)
                            .foregroundColor(glassMl == ml ? style.primaryButtonText.color : style.primaryText.color)
                            .background(glassMl == ml ? style.primaryButtonFill.color : style.secondaryButtonFill.color,
                                        in: RoundedRectangle(cornerRadius: style.buttonRadius))
                            .accessibilityLabel(T("z2.water.sheet.size.a11y", ml))
                            .accessibilityAddTraits(glassMl == ml ? .isSelected : [])
                        }
                    }
                }
                .surfaceCard()

                VStack(alignment: .leading, spacing: style.spacing.s) {
                    Text(T("z2.water.sheet.count"))
                        .font(.headline)
                        .foregroundColor(style.primaryText.color)
                    if xxl {
                        VStack(spacing: style.spacing.s) {
                            countLabel
                            HStack(spacing: style.spacing.m) {
                                minusButton
                                plusButton
                            }
                        }
                    } else {
                        HStack(spacing: style.spacing.m) {
                            minusButton
                            countLabel
                            plusButton
                        }
                    }
                    typedField
                    if room == 0 {
                        Text(T("z2.water.sheet.full"))
                            .font(.footnote)
                            .foregroundColor(style.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .surfaceCard()

                Button { save() } label: {
                    Text(T("z2.water.sheet.add", addMl)).monospacedDigit()
                }
                .buttonStyle(SurfacePrimaryButtonStyle())
                .disabled(room == 0)
                .accessibilityLabel(T("ns.water.add.a11y", addMl))
                Button(T("z2.water.sheet.close")) { dismiss() }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
                Text(T("z2.water.sheet.note"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(style.spacing.m)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(style.background.color)
        .presentationDetents([.large])
        .onAppear { reload() }
        .onChange(of: typed) { _, _ in applyTyped() }
        .onChange(of: glassMl) { _, _ in applyTyped() }
    }

    /// GP-0134 (Nr. 48): Zahlfeld für eine freie Menge in ml. Die Menge wird in ganze Gläser der gewählten Größe
    /// umgerechnet (so wird gespeichert); weicht das ab, steht darunter, was wirklich eingetragen wird.
    private var typedField: some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Text(T("z2.water.sheet.typed"))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: style.spacing.s) {
                TextField(T("z2.water.sheet.typed.placeholder"), text: $typed)
                    .keyboardType(.numberPad)
                    .focused($typing)
                    .font(.title3.weight(.semibold)).monospacedDigit()
                    .foregroundColor(style.primaryText.color)
                    .padding(.horizontal, style.spacing.s)
                    .frame(minHeight: tapSide)
                    .background(style.secondaryButtonFill.color, in: RoundedRectangle(cornerRadius: style.buttonRadius))
                    .accessibilityLabel(T("z2.water.sheet.typed.a11y"))
                Text(T("z2.water.sheet.typed.unit"))
                    .font(.body)
                    .foregroundColor(style.secondaryText.color)
                    .accessibilityHidden(true)
            }
            if let note = typedNote {
                Text(note)
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Satz unter dem Zahlfeld: ungültige Eingabe oder gerundete Menge; sonst nichts.
    private var typedNote: String? {
        guard !typed.isEmpty else { return nil }
        guard let ml = Z2WaterSheet.typedMl(typed) else { return T("z2.water.sheet.typed.invalid", Z2WaterSheet.maxTypedMl) }
        guard room > 0, Z2WaterSheet.differs(typedMl: ml, count: count, glassMl: glassMl) else { return nil }
        return T("z2.water.sheet.typed.rounded", count, Z2WaterSheet.clampedGlassMl(glassMl), addMl)
    }

    private func applyTyped() {
        guard let ml = Z2WaterSheet.typedMl(typed) else { return }
        count = Z2WaterSheet.clampedCount(Z2WaterSheet.count(forMl: ml, glassMl: glassMl), currentGlasses: glasses)
    }

    private var minusButton: some View {
        Button { step(-1) } label: {
            Image(systemName: "minus").frame(width: side, height: side)
        }
        .buttonStyle(.plain)
        .background(style.secondaryButtonFill.color, in: Circle())
        .foregroundColor(style.primaryText.color)
        .disabled(count <= 1)
        .accessibilityLabel(T("z2.water.sheet.less"))
    }

    private var plusButton: some View {
        Button { step(1) } label: {
            Image(systemName: "plus").frame(width: side, height: side)
        }
        .buttonStyle(.plain)
        .background(style.secondaryButtonFill.color, in: Circle())
        .foregroundColor(style.primaryText.color)
        .disabled(count >= room)
        .accessibilityLabel(T("z2.water.sheet.more"))
    }

    private var countLabel: some View {
        VStack(spacing: 2) {
            Text("\(count)").font(.title.weight(.bold)).monospacedDigit()
                .foregroundColor(style.primaryText.color)
            Text(T("alltag.water.ml", addMl)).font(.footnote).monospacedDigit()
                .foregroundColor(style.secondaryText.color)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(T("z2.water.sheet.count.a11y", count, addMl))
    }

    private func reload() {
        glasses = EverydayLog.standard.glasses(on: day)
        glassMl = Z2WaterSheet.clampedGlassMl(glassMl)
        count = Z2WaterSheet.clampedCount(count, currentGlasses: glasses)
    }

    private func step(_ delta: Int) {
        typed = ""
        count = Z2WaterSheet.clampedCount(count + delta, currentGlasses: glasses)
    }

    private func save() {
        glasses = Z2WaterSheet.add(count: count, on: day)
        typed = ""
        typing = false
        count = Z2WaterSheet.clampedCount(1, currentGlasses: glasses)
        Haptics.success()
    }
}
