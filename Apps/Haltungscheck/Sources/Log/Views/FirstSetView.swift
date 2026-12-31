import SwiftUI
import PhotoCore

/// Erster Satz einer Langhantel-Übung, zu der es noch kein altes Gewicht gibt (neue Gestaltung): Die Seite beginnt mit der leeren Stange,
/// und jede Scheibe kommt mit einem Tipp dazu. Reine Rechnung, testbar. Alle Werte in der gewählten Einheit.
enum FirstSetMath {
    /// Hier steckt die Stange mit einem Ende fest: Geladen wird nur eine Seite, „je Seite“ wäre falsch.
    static let oneSided: Set<String> = ["t_bar_row", "landmine_press"]

    /// `hasDone`: Von dieser Übung ist heute schon ein Satz erledigt. Dann gilt die gewohnte Seite, außer jemand hat eine andere Stange
    /// gewählt: Deren Gewicht kennt nur diese Seite, das gewohnte Bild zeigte falsche Scheiben.
    static func applies(_ lift: Lift, kind: SetKind, hasOldWeight: Bool, hasDone: Bool, barKg: Double?) -> Bool {
        guard lift.equipment == .barbell, lift.measure == .weightReps, !oneSided.contains(lift.id) else { return false }
        return kind.isWorking && !hasOldWeight && (!hasDone || barKg != nil)
    }

    /// Gewicht der Stange: die gewählte, sonst die übliche.
    static func bar(_ barKg: Double?, lift: Lift, unit: WeightUnit) -> Double {
        barKg.map(unit.value) ?? LiftLoad.bar(lift.equipment, unit: unit)
    }

    /// Scheiben zum Antippen, kleinste zuerst.
    static func choices(_ unit: WeightUnit) -> [Double] { unit == .kg ? [2.5, 5, 10, 20] : [5, 10, 25, 45] }

    /// Scheiben je Seite, schwerste innen. `placed` sind die angetippten; sie gelten, solange sie zum Gewicht passen, sonst wird üblich
    /// geladen. `nil`, wenn sich das Gewicht mit dieser Stange nicht laden lässt: Dann zeigt die Seite keine falsche Beladung.
    static func stack(load: Double, bar: Double, placed: [Double], unit: WeightUnit) -> [Double]? {
        let side: Double = (load - bar) / 2
        guard side > -0.01 else { return nil }
        if abs(placed.reduce(0, +) - side) < 0.02 { return placed.sorted(by: >) }
        let usual: [Double] = LoadBarMath.split(side, sizes: unit.plates)
        return abs(usual.reduce(0, +) - side) < 0.02 ? usual : nil
    }

    /// Ob noch eine Scheibe dazupasst.
    static func canAdd(_ plate: Double, load: Double, stack: [Double]?, unit: WeightUnit) -> Bool {
        if let stack { return stack.count < LoadBarMath.mostPlates }
        return load + 2 * plate <= unit.plateMax
    }

    /// „20 + 5“, ab vier Scheiben nur die Summe.
    static func sum(_ stack: [Double]) -> String {
        guard stack.count > SetLoad.mostNamed else { return stack.map(LogMath.kg).joined(separator: " + ") }
        return LogMath.kg(stack.reduce(0, +))
    }

    /// Das Hantelende rechts im Bild. Die leere Stange steht groß da; mit Scheiben wird sie so klein, dass die größte ganz zu sehen ist.
    /// Links bleibt die halbe Breite für die Zahl frei. `lift`: So weit liegt die Stange über der Mitte, auf Höhe der Zahl.
    static func place(size: CGSize, stack: [Double], unit: WeightUnit, lift: CGFloat) -> LoadPlace {
        var scale: CGFloat = min(max(size.height / 280, 0.83), 1.19)
        let largest: CGFloat = stack.map { LoadBarMath.diameter(unit.kgLookalike($0)) }.max() ?? 0
        if largest > 0 { scale = min(scale, max(size.height - 2 * lift - 8, 60) / largest) }
        return LoadPlace(size: size, diameter: 450 * scale, collar: size.width - 52 * scale, gap: 1.5, sleeve: stack.isEmpty ? 93 : 52, clear: 0.5)
    }
}

/// Gewicht, Stange und die Scheiben zum Auflegen. Überschrift und Wiederholungen stehen wie sonst in `ActiveWorkoutView`.
struct FirstSetView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.colorScheme) private var scheme
    let set: LoggedSet
    /// Gewicht, das gerade gilt (kg); ohne Eingabe die Stange.
    let kg: Double
    /// Gewicht der Stange in der gewählten Einheit.
    let bar: Double
    /// Höhe der ganzen Seite.
    let room: CGFloat
    let onChange: (LoggedSet) -> Void
    /// Andere Stange, in kg.
    let onBar: (Double) -> Void

    /// Angetippte Scheiben einer Seite.
    @State private var placed: [Double] = []

    private var unit: WeightUnit { .current }
    private var load: Double { unit.value(kg) }
    private var stack: [Double]? { FirstSetMath.stack(load: load, bar: bar, placed: placed, unit: unit) }

    var body: some View {
        if typeSize.isAccessibilitySize { large } else { normal }
    }

    private var normal: some View {
        let isSmall: Bool = room < 560
        let radii: [CGFloat] = isSmall ? [22, 26, 31, 36] : [31, 36, 43, 51]
        let choices: [Double] = FirstSetMath.choices(unit)
        return VStack(alignment: .leading, spacing: 0) {
            GeometryReader { geo in stage(geo.size) }
                .frame(minHeight: isSmall ? 156 : 184, maxHeight: .infinity)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 10) {
                    addTitle
                    Spacer(minLength: 0)
                    removeButton
                }
                .frame(minHeight: 44)
                HStack(spacing: 0) {
                    ForEach(choices.indices, id: \.self) { index in
                        if index > 0 { Spacer(minLength: 0) }
                        plateButton(choices[index], radius: radii[index])
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }

    /// Größte Schrift: alles untereinander, je zwei Scheiben in einer Reihe. Gewicht und Wiederholungen stehen schon darüber.
    private var large: some View {
        let choices: [Double] = FirstSetMath.choices(unit)
        let radii: [CGFloat] = [46, 54, 62, 72]
        return VStack(alignment: .leading, spacing: 14) {
            Hairline()
            status
            barMenu
            addTitle.padding(.top, 6)
            ForEach([0, 2], id: \.self) { start in
                HStack(spacing: 24) {
                    plateButton(choices[start], radius: radii[start])
                    plateButton(choices[start + 1], radius: radii[start + 1])
                }
            }
            removeButton
            if let stack {
                GeometryReader { geo in image(stack, size: geo.size, lift: 0) }
                    .frame(height: 180)
                    .padding(.horizontal, -20)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
    }

    // MARK: Zahl und Stange

    private func stage(_ size: CGSize) -> some View {
        let stack = self.stack
        let largest: CGFloat = min(max((size.height - 130) * 0.72, 76), 148)
        let lift: CGFloat = largest > 100 ? 40 : 28
        let edge: CGFloat = stack.map { end($0, size: size, lift: lift).leftEdge(in: size) } ?? size.width - 10
        let free: CGFloat = max(edge - 30, 90)
        let shown: String = NumberCell.format(load, decimals: true)
        let points: CGFloat = BoldNumber.fit(shown, unit: unit.symbol, room: free, largest: largest, unitShare: 0.26)
        return ZStack(alignment: .leading) {
            if let stack { image(stack, size: size, lift: lift) }
            VStack(alignment: .leading, spacing: 0) {
                FirstWeight(value: load, shown: shown, unit: unit, size: points, width: free) { value in
                    change(to: value)
                }
                .padding(.vertical, -points * 0.16)
                status
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: free, alignment: .leading)
                barMenu
                    .frame(maxWidth: free, alignment: .leading)
                    .padding(.top, 12)
            }
            .padding(.leading, 20)
        }
        .frame(width: size.width, height: size.height, alignment: .leading)
    }

    private func end(_ stack: [Double], size: CGSize, lift: CGFloat) -> LoadEnd {
        let plates: [LoadPlate] = stack.map { LoadPlate($0, size: unit.kgLookalike($0)) }
        return LoadEnd(plates: plates, place: FirstSetMath.place(size: size, stack: stack, unit: unit, lift: lift), unitText: unit.symbol.uppercased())
    }

    private func image(_ stack: [Double], size: CGSize, lift: CGFloat) -> some View {
        let end = self.end(stack, size: size, lift: lift)
        let colors = LoadColors.of(scheme)
        return Canvas { context, size in
            var raised = context
            raised.translateBy(x: 0, y: -lift)
            end.draw(in: raised, size: size, colors: colors)
        }
        .frame(width: size.width, height: size.height)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// „Nur die Stange“ oder „Je Seite: 20 + 5 kg“; leer, wenn sich das Gewicht nicht laden lässt.
    private var status: some View {
        Text(statusText)
            .font(Brand.font(.body))
            .foregroundStyle(Brand.muted)
            .accessibilityHidden(stack == nil)
    }

    private var statusText: String {
        guard let stack else { return "\u{00A0}" }
        if stack.isEmpty { return T("first.bar.only") }
        return T("plates.perside") + ": " + unit.label(FirstSetMath.sum(stack))
    }

    private var barMenu: some View {
        Menu {
            ForEach(unit.bars, id: \.self) { choice in
                Button { choose(choice) } label: {
                    let title: String = T("plates.bar.kg", unit.label(LogMath.kg(choice)))
                    if abs(choice - bar) < 0.02 { Label(title, systemImage: "checkmark") } else { Text(title) }
                }
            }
        } label: {
            Text(T("first.bar.other"))
                .font(Brand.font(.body, weight: .medium))
                .foregroundStyle(Brand.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 18)
                .frame(minHeight: 44)
                .background(Brand.surface2, in: Capsule())
                .contentShape(Capsule())
        }
        .accessibilityValue(T("plates.bar.kg", unit.label(LogMath.kg(bar))))
    }

    // MARK: Scheiben

    private var addTitle: some View {
        let first = Text(T("first.add")).font(Brand.font(.body, weight: .medium)).foregroundStyle(Brand.ink)
        let second = Text(", " + T("first.add.side")).font(Brand.font(.body)).foregroundStyle(Brand.muted)
        return (first + second)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder
    private var removeButton: some View {
        if let stack, !stack.isEmpty {
            Button(T("first.remove")) {
                let left: [Double] = Array(stack.dropLast())
                placed = left
                Haptics.tick()
                change(to: bar + 2 * left.reduce(0, +))
            }
            .buttonStyle(SoftButtonStyle())
            .accessibilityLabel(T("first.remove.a11y"))
        }
    }

    private func plateButton(_ plate: Double, radius: CGFloat) -> some View {
        let isFree: Bool = FirstSetMath.canAdd(plate, load: load, stack: stack, unit: unit)
        return Button { add(plate) } label: {
            PlateFace(label: LogMath.kg(plate), radius: radius)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Circle())
        }
        .buttonStyle(PlateButtonStyle())
        .disabled(!isFree)
        .opacity(isFree ? 1 : 0.4)
        .accessibilityLabel(T("first.plate.a11y", unit.label(LogMath.kg(plate))))
        .accessibilityValue(unit.format(kg))
    }

    private func add(_ plate: Double) {
        Haptics.tick()
        if let stack {
            let more: [Double] = stack + [plate]
            placed = more
            change(to: bar + 2 * more.reduce(0, +))
        } else {
            change(to: load + 2 * plate)
        }
    }

    /// Die Scheiben bleiben liegen, nur die Stange wird getauscht.
    private func choose(_ choice: Double) {
        let kept: [Double] = stack ?? []
        placed = kept
        Haptics.tick()
        onBar(unit.kilograms(from: choice))
        change(to: choice + 2 * kept.reduce(0, +))
    }

    private func change(to value: Double) {
        var changed = set
        changed.kg = unit.kilograms(from: value)
        onChange(changed)
    }
}

/// Die große Zahl links; Tippen öffnet die Tastatur für jedes andere Gewicht.
private struct FirstWeight: View {
    let value: Double
    let shown: String
    let unit: WeightUnit
    let size: CGFloat
    let width: CGFloat
    let onCommit: (Double) -> Void

    @State private var isEditing = false
    @State private var text = ""
    @FocusState private var fieldFocused: Bool

    var body: some View {
        if isEditing {
            TextField(shown, text: $text)
                .keyboardType(.decimalPad)
                .font(Brand.bigFixed(size))
                .foregroundStyle(Brand.ink)
                .minimumScaleFactor(0.45)
                .frame(width: width, alignment: .leading)
                .focused($fieldFocused)
                .onAppear { DispatchQueue.main.async { fieldFocused = true } }
                .onChange(of: text) { _, new in
                    if let parsed = NumberCell.parse(new) { onCommit(parsed) }
                }
                .onChange(of: fieldFocused) { _, now in
                    if !now { isEditing = false }
                }
                .accessibilityLabel(T("set.weight"))
        } else {
            BoldNumber(value: shown, unit: unit.symbol, size: size, unitShare: 0.26)
                .contentShape(Rectangle())
                .onTapGesture { startEditing() }
                .accessibilityElement()
                .accessibilityLabel(T("set.weight"))
                .accessibilityValue(shown + " " + unit.symbol)
                .accessibilityAddTraits(.isButton)
                .accessibilityHint(T("focus.type.hint"))
                .accessibilityAction { startEditing() }
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment: onCommit(value + unit.plateStep)
                    case .decrement: onCommit(max(value - unit.plateStep, 0))
                    @unknown default: break
                    }
                }
        }
    }

    private func startEditing() {
        text = ""
        isEditing = true
    }
}

/// Eine Scheibe genau von vorn, zum Antippen.
private struct PlateFace: View {
    @Environment(\.colorScheme) private var scheme
    let label: String
    let radius: CGFloat

    var body: some View {
        let colors = LoadColors.of(scheme)
        let radius = self.radius
        let label = self.label
        Canvas { context, size in
            let painter = LoadPainter(context: context, colors: colors, lean: 1, unit: 1)
            let x: CGFloat = size.width / 2
            let y: CGFloat = size.height / 2
            painter.disc(x, y, radius, colors.plate.faces)
            painter.ring(x, y, radius - 1, colors.plate.edges, width: 1.6)
            painter.disc(x, y, radius * 0.86, colors.plate.wells)
            let light = Gradient(colors: [Color.white.opacity(colors.glow), Color.white.opacity(0)])
            let center = CGPoint(x: x - 0.34 * radius, y: y - 0.58 * radius)
            context.fill(painter.ellipse(x, y, radius * 0.86), with: .radialGradient(light, center: center, startRadius: 0, endRadius: 1.07 * radius))
            context.fill(painter.ellipse(x, y, min(max(radius * 0.17, 4), 9)), with: .color(colors.onPlate))
            let points: CGFloat = radius > 51 ? radius * 0.4 : min(max(radius * 0.48, 12), 17)
            painter.text(label, x: x, y: y, offset: -radius * 0.3 - points * 0.45, size: points, color: colors.onPlate)
        }
        .frame(width: 2 * radius, height: 2 * radius)
        .accessibilityHidden(true)
    }
}

/// Gibt beim Drücken leicht nach.
private struct PlateButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.8 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.95 : 1)
    }
}
