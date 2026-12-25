import SwiftUI
import PhotoCore

/// Die Linie, die sich teilt, von oben nach unten: Koralle = Periode, Blau = fruchtbar geschätzt, Punkt = heute, danach
/// je möglichem Ende ein Arm. Links stehen die Tage, rechts die Worte dazu. Ein Tipp wählt den Tag auf dieser Höhe.
/// Bei sehr großer Schrift steht das Bild ohne Worte da und die Daten in voller Größe als Liste darunter.
struct BranchPicture: View {
    let model: BranchModel
    var selected: Binding<Int?>? = nil
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 12) {
                BranchCanvas(model: model, selected: selected, showsLabels: false)
                endList
            }
        } else {
            BranchCanvas(model: model, selected: selected, showsLabels: true)
                // Worte und Tage stehen dicht nebeneinander; größer überdeckten sie sich.
                .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
    }

    private var endList: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach([model.span.first, model.span.expected, model.span.last], id: \.self) { day in
                VStack(alignment: .leading, spacing: 0) {
                    Text(BranchWords.end(day, model))
                        .font(Typo.label)
                        .foregroundStyle(Palette.mute)
                    Text(NoBreak.all(model.date(day).shortDay))
                        .font(Typo.body)
                        .foregroundStyle(Palette.ink)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Worte zur Linie.
enum BranchWords {
    /// „kürzester Zyklus“, „im Schnitt“, „längster Zyklus“. Nur was belegt ist, heißt auch so.
    static func end(_ day: Int, _ model: BranchModel) -> String {
        let span = model.span
        if day == span.expected {
            return span.firstIsMeasured || span.lastIsMeasured ? T("branch.average") : T("branch.expected")
        }
        if day < span.expected { return span.firstIsMeasured ? T("branch.shortest") : T("branch.earlier") }
        return span.lastIsMeasured ? T("branch.longest") : T("branch.later")
    }

    /// „Do., 24. Dez.: Beginn möglich“.
    static func day(_ day: Int, _ model: BranchModel) -> String {
        let date = NoBreak.all(model.date(day).shortDay)
        if day == model.today { return date + ": " + T("today.title") }
        switch model.tone(day) {
        case .period: return date + ": " + T("legend.period")
        case .fertile: return date + ": " + T("flower.fertile")
        case .possible: return date + ": " + T("legend.maybe")
        case .plain: return date
        }
    }

    /// „Sa 19“ für die Spalte links.
    static func short(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = AppLanguageChoice.locale
        f.calendar = CycleMath.calendar
        f.timeZone = CycleMath.calendar.timeZone
        f.dateFormat = "ccc"
        let name = f.string(from: date).trimmingCharacters(in: CharacterSet(charactersIn: "."))
        return name + NoBreak.space + "\(CycleMath.calendar.component(.day, from: date))"
    }
}

/// Zeichnung der Linie.
private struct BranchCanvas: View {
    let model: BranchModel
    let selected: Binding<Int?>?
    let showsLabels: Bool

    private struct Label {
        var day: Int
        var text: String
        var isStrong: Bool
        var x: CGFloat
    }

    private var trunkX: CGFloat { showsLabels ? 100 : 24 }

    var body: some View {
        let layout = BranchLayout(model)
        let picture = Canvas { context, _ in
            draw(context, layout)
        }
        .frame(height: layout.height)
        .frame(maxWidth: .infinity)
        if let selected {
            picture
                .contentShape(Rectangle())
                .gesture(SpatialTapGesture().onEnded { value in
                    let day = layout.day(atY: value.location.y)
                    let next: Int? = day == model.today || day == selected.wrappedValue ? nil : day
                    guard next != selected.wrappedValue else { return }
                    selected.wrappedValue = next
                    Haptics.tick()
                })
        } else {
            picture
        }
    }

    // MARK: Zeichnen

    private func draw(_ context: GraphicsContext, _ layout: BranchLayout) {
        let arms = layout.armLines(trunkX: trunkX)
        if let chosen = selected?.wrappedValue { drawChosen(context, layout, chosen, arms) }
        drawArms(context, layout, arms)
        drawPassed(context, layout)
        drawTrunk(context, layout)
        drawToday(context, layout)
        guard showsLabels else { return }
        drawLeftLabels(context, layout)
        drawRightLabels(context, layout, arms)
    }

    private func armPath(_ arm: BranchLayout.ArmLine) -> Path {
        var path = Path()
        let height = arm.to - arm.from
        path.move(to: CGPoint(x: arm.fromX, y: arm.from - 6))
        path.addLine(to: CGPoint(x: arm.fromX, y: arm.from))
        path.addCurve(to: CGPoint(x: arm.toX, y: arm.to),
                      control1: CGPoint(x: arm.fromX, y: arm.from + height * 0.62),
                      control2: CGPoint(x: arm.toX, y: arm.from + height * 0.3))
        return path
    }

    private func drawArms(_ context: GraphicsContext, _ layout: BranchLayout, _ arms: [BranchLayout.ArmLine]) {
        guard let nearest = arms.map(\.to).min(), let from = arms.first?.from else { return }
        // Grau, solange nichts zu erwarten ist, Koralle dort, wo die Periode beginnen könnte.
        let warm = max(from, nearest - 70)
        let shading = GraphicsContext.Shading.linearGradient(
            Gradient(colors: [Palette.trunk, Palette.coral]),
            startPoint: CGPoint(x: 0, y: warm), endPoint: CGPoint(x: 0, y: max(nearest, warm + 1)))
        for arm in arms {
            context.stroke(armPath(arm), with: shading, style: StrokeStyle(lineWidth: arm.width, lineCap: .round))
        }
        if let fertile = model.fertile, fertile.upperBound > model.today {
            let y0 = layout.y(max(fertile.lowerBound, model.today)) - 3, y1 = layout.y(fertile.upperBound) + 3
            context.drawLayer { layer in
                layer.clip(to: Path(CGRect(x: 0, y: y0, width: 1000, height: max(0, y1 - y0))))
                for arm in arms {
                    layer.stroke(armPath(arm), with: .color(Palette.fertile),
                                 style: StrokeStyle(lineWidth: arm.width, lineCap: .round))
                }
            }
        }
    }

    /// Mögliche Anfänge, an denen nichts begonnen hat: kurze graue Striche neben der Linie.
    private func drawPassed(_ context: GraphicsContext, _ layout: BranchLayout) {
        for arm in model.arms where arm.day < model.today {
            var stub = Path()
            stub.move(to: CGPoint(x: trunkX, y: layout.y(arm.day)))
            stub.addLine(to: CGPoint(x: trunkX + 22, y: layout.y(arm.day)))
            context.stroke(stub, with: .color(Palette.trunk), style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
        }
    }

    private func drawTrunk(_ context: GraphicsContext, _ layout: BranchLayout) {
        let half = BranchLayout.trunk / 2
        let top = layout.y(1) - half, bottom = layout.y(model.today) + half
        let shape = Path(roundedRect: CGRect(x: trunkX - half, y: top, width: half * 2, height: bottom - top),
                         cornerRadius: half)
        context.drawLayer { layer in
            layer.clip(to: shape)
            func band(_ from: CGFloat, _ to: CGFloat, _ color: Color) {
                guard to > from else { return }
                layer.fill(Path(CGRect(x: trunkX - half, y: from, width: half * 2, height: to - from)), with: .color(color))
            }
            band(top, bottom, Palette.trunk)
            if let fertile = model.fertile, fertile.lowerBound <= model.today {
                band(layout.y(fertile.lowerBound) - 3, layout.y(min(fertile.upperBound, model.today)) + 3, Palette.fertile)
            }
            band(top, layout.y(min(model.periodDays, model.today)) + 4, Palette.coral)
        }
    }

    private func drawToday(_ context: GraphicsContext, _ layout: BranchLayout) {
        let center = CGPoint(x: trunkX, y: layout.y(model.today))
        context.fill(circle(center, 15), with: .color(Palette.bg))
        context.fill(circle(center, 11), with: .color(Palette.ink))
    }

    private func circle(_ center: CGPoint, _ radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    }

    /// Feine Linie auf der Höhe des angetippten Tages.
    private func drawChosen(_ context: GraphicsContext, _ layout: BranchLayout, _ day: Int, _ arms: [BranchLayout.ArmLine]) {
        let y = layout.y(day)
        let end = max(trunkX + 20, (arms.map(\.toX).max() ?? 0) + 10)
        var line = Path()
        line.move(to: CGPoint(x: trunkX - 20, y: y))
        line.addLine(to: CGPoint(x: end, y: y))
        context.stroke(line, with: .color(Palette.ink), lineWidth: 1.5)
    }

    // MARK: Worte

    private func text(_ context: GraphicsContext, _ label: Label) -> GraphicsContext.ResolvedText {
        context.resolve(Text(label.text)
            .font(label.isStrong ? Typo.label.weight(.semibold) : Typo.label)
            .foregroundColor(label.isStrong ? Palette.ink : Palette.mute))
    }

    private func drawLeftLabels(_ context: GraphicsContext, _ layout: BranchLayout) {
        let span = model.span
        let ends = [span.expected, span.first, span.last]
        // Die Tage bis zur Spanne einzeln, wenn dafür Platz ist.
        let between = model.today + 1 < span.first ? Array((model.today + 1)..<span.first) : []
        for day in layout.fitting([model.today] + ends + [1] + between, minDistance: 20) {
            let isStrong = day == model.today || (ends.contains(day) && day > model.today)
            let text = day == 1 && day != model.today ? NoBreak.all(model.date(1).dayMonthColumn)
                                                       : BranchWords.short(model.date(day))
            let label = Label(day: day, text: text, isStrong: isStrong, x: trunkX - 24)
            context.draw(self.text(context, label), at: CGPoint(x: label.x, y: layout.y(day)), anchor: .trailing)
        }
    }

    private func drawRightLabels(_ context: GraphicsContext, _ layout: BranchLayout, _ arms: [BranchLayout.ArmLine]) {
        let span = model.span
        let side = trunkX + 24
        var labels = [Label(day: model.today, text: T("branch.today", model.today), isStrong: true, x: side)]
        for day in [span.expected, span.first, span.last] where day != model.today {
            let arm = arms.first { $0.day == day }
            let x = arm.map { $0.toX + $0.width / 2 + 12 } ?? trunkX + 34
            labels.append(Label(day: day, text: BranchWords.end(day, model), isStrong: false, x: x))
        }
        labels.append(Label(day: max(1, (model.periodDays + 1) / 2), text: T("legend.period"), isStrong: false, x: side))
        if let fertile = model.fertile {
            let middle = (fertile.lowerBound + fertile.upperBound) / 2
            // Liegt die Mitte schon in den Armen, stünde das Wort auf der Linie: dann dahinter.
            let x = middle > model.today ? (arms.map(\.toX).max() ?? trunkX) + 18 : side
            labels.append(Label(day: middle, text: T("flower.fertile"), isStrong: false, x: x))
        }
        let shown = layout.fitting(labels.map(\.day), minDistance: 20)
        for day in shown {
            guard let label = labels.first(where: { $0.day == day }) else { continue }
            context.draw(text(context, label), at: CGPoint(x: label.x, y: layout.y(day)), anchor: .leading)
        }
    }
}

/// Bild der Begrüßung: dieselbe Linie wie auf „Heute“ mit einem erfundenen Zyklus, darunter die Grenzen.
struct WelcomePicture: View {
    @State private var today = CycleMath.day(.now)

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            BranchPicture(model: .example(today: today))
                .accessibilityHidden(true)
            Text(T("pay.example"))
                .font(Typo.label)
                .foregroundStyle(Palette.mute)
            Text(T("q.welcome.b4"))
                .font(Typo.label)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .limitsLargestType()
    }
}
