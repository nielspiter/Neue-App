import SwiftUI
import UIKit

/// GP-0374 („Dein Tag auf einem Teller“): die eine große Zahl, darunter ein Satz und der Teller. Das Wort „Zielbereich“ steht
/// links oben am Teller, eine feine Linie führt zum Bogen; die Grenzen nennt der Satz oder, wo Platz ist, klein die
/// Zeile darunter. Bei Bedienungshilfen-Schriftgrößen stehen Zielbereich und Satz groß unter dem Teller, der dann keine Worte trägt. Regeln in `Z2Intake`; Farben und Maße nur aus `SurfaceStyle`.
/// Antippen öffnet die Tagesübersicht, ein Stück des Tellers seine Mahlzeit. Nur dort, wo `NewTodayView` Zahlen zeigt
/// (nie im Schutzfall).
struct Z2IntakeCard: View {
    let values: Z2Intake.Values
    /// GP-0371 (P18): mit dem Zielbereich; bis zu dessen Ende heißt es „im Zielbereich“, nicht „über dem Tagesziel“.
    private var shown: Z2Intake.Values { Z2Intake.values(values, range: range) }
    var plate: Z2PlateDay? = nil
    var range: Z2TargetRange.Range? = nil
    var photos: [UUID: UIImage] = [:]
    var planned: [(kcal: Double, kind: TodayTimeGroups.Kind)] = []
    /// Das Geplante bringt auch das Eiweiß ans Ziel (nur, wo Nährwerte gezeigt werden).
    var reachesProtein: Bool = false
    /// Erster Tag ohne Eintrag: Satz, was als Nächstes geschieht, und ein Kamerazeichen auf dem leeren Teller.
    var isFirstDay: Bool = false
    var onOpenMeal: ((UUID) -> Void)? = nil
    var onCamera: (() -> Void)? = nil
    var onOpenDay: (() -> Void)? = nil
    /// Neue Gestaltung (`LookVariant.bold`): der Teller breiter als der Bildschirm, die Zahl auf seiner freien Fläche. Ist er zu voll
    /// dafür oder die Schrift sehr groß, steht sie wie bisher darüber. Der erste Tag behält die bisherige Ansicht.
    var isBold: Bool = false
    /// Nur neue Gestaltung: Die Zeile reicht bis an den Bildschirmrand, alles außer dem Teller behält diesen Abstand.
    var sideMargin: CGFloat = 0
    /// Nur neue Gestaltung: die Nährwerte, zwischen Teller und Satz.
    var macros: AnyView? = nil
    @ScaledMetric(relativeTo: .body) private var wordSize: CGFloat = 17
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        if isBold, !isFirstDay, let plate, !typeSize.isAccessibilitySize, let fit = numberFit(plate) {
            boldCard(plate, fit: fit)
        } else {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                card
                if let macros { macros }
            }
            .padding(.horizontal, sideMargin)
        }
    }

    private var card: some View {
        // Enger als zwischen Abschnitten: Zahl, Satz und Teller sind eine Aussage, und darunter bleibt die Liste zu sehen.
        VStack(alignment: .leading, spacing: style.spacing.m) {
            VStack(alignment: .leading, spacing: 0) {
                Z2BigNumber(number: Z2Intake.secondNumber(shown).map { Z2Units.energyNumber($0) } ?? "–",
                            words: Z2Units.sentence(Z2Intake.plateLabelKey(shown)))
                if !typeSize.isAccessibilitySize { sentence }
            }
            .contentShape(Rectangle())
            .onTapGesture { onOpenDay?() }
            if let plate {
                Group {
                    if isFirstDay, let onCamera { firstPlate(plate, action: onCamera) } else { dayPlate(plate) }
                }
                .frame(maxWidth: .infinity)
                .overlay(alignment: .topLeading) { if !typeSize.isAccessibilitySize, !showsBoldPlate { rangeLabel(plate) } }
                .padding(.top, style.spacing.xs)
            }
            // Größte Schrift: Zahl, Teller und Zielbereich stehen im ersten Bild, der Satz darunter.
            if typeSize.isAccessibilitySize {
                // GP-0385: Der Teller ist dort kleiner, damit „Zielbereich“ mit seinen Grenzen noch im ersten Bild steht.
                if plate != nil { largeRange }
                sentence
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(spokenCard)
    }

    /// Zahl und Teller sind für VoiceOver ein Element, in beiden Gestaltungen dasselbe.
    private var spokenCard: SpokenCard {
        SpokenCard(text: spoken, meals: plate?.segments ?? [], onOpenDay: onOpenDay,
                   onCamera: isFirstDay ? onCamera : nil, onOpenMeal: { onOpenMeal?($0) })
    }

    private struct SpokenCard: ViewModifier {
        let text: String
        let meals: [Z2PlateDay.Segment]
        let onOpenDay: (() -> Void)?
        let onCamera: (() -> Void)?
        let onOpenMeal: (UUID) -> Void

        func body(content: Content) -> some View {
            content
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(text)
                .accessibilityAddTraits(onOpenDay == nil ? [] : .isButton)
                .accessibilityAction { onOpenDay?() }
                .accessibilityActions {
                    if let onCamera { Button(T("gp374.first.plate")) { onCamera() } }
                    ForEach(meals) { segment in
                        Button(T("gp370.plate.open", segment.name)) { onOpenMeal(segment.id) }
                    }
                }
        }
    }

    // MARK: Neue Gestaltung

    private var numberText: String { Z2Intake.secondNumber(shown).map { Z2Units.energyNumber($0) } ?? "–" }
    private var numberWords: String { Z2Units.sentence(Z2Intake.plateLabelKey(shown)) }

    private func numberFit(_ plate: Z2PlateDay) -> Z2BoldPlateLayout.NumberFit? {
        Z2BoldPlateLayout.number(numberText, words: numberWords, occupied: Z2BoldPlateLayout.occupied(plate),
                                 radius: Z2BoldPlateLayout.radius(screen: UIScreen.main.bounds.size), wordSize: wordSize)
    }

    private func boldCard(_ plate: Z2PlateDay, fit: Z2BoldPlateLayout.NumberFit) -> some View {
        let radius: CGFloat = Z2BoldPlateLayout.radius(screen: UIScreen.main.bounds.size)
        return VStack(alignment: .leading, spacing: 0) {
            boldPlate(plate, radius: radius, number: (text: numberText, words: numberWords, fit: fit))
                .modifier(spokenCard)
                // Platz für den Schatten unter dem Rand.
                .padding(.bottom, style.spacing.xl)
            VStack(alignment: .leading, spacing: style.spacing.m) {
                if let macros { macros }
                // Steht schon im Vorlesetext des Tellers.
                sentence.accessibilityHidden(true)
            }
            .padding(.horizontal, sideMargin)
        }
    }

    /// Mittig in der Zeile; was breiter ist, ragt links und rechts gleich weit hinaus.
    private func boldPlate(_ plate: Z2PlateDay, radius: CGFloat,
                           number: (text: String, words: String, fit: Z2BoldPlateLayout.NumberFit)?) -> some View {
        Z2BoldDayPlate(plate: plate, radius: radius, photos: photos, number: number,
                       onOpenMeal: { onOpenMeal?($0) }, onOpenDay: { onOpenDay?() })
            .frame(maxWidth: .infinity)
            .frame(height: radius * 2)
    }

    /// Mit der Zahl darüber; in Bedienungshilfen-Größen klein, dort gehört der Platz der Schrift.
    private var boldRadius: CGFloat {
        if typeSize.isAccessibilitySize { return typeSize >= .accessibility3 ? 100 : Z2BoldPlateLayout.smallestRadius }
        return Z2BoldPlateLayout.radius(screen: UIScreen.main.bounds.size, numberAbove: true)
    }

    // MARK: Zielbereich neben dem Teller

    /// „Zielbereich“ links oben, daneben die Linie bis an den Bogen. Ist das Wort in einer Sprache zu breit
    /// für ein sichtbares Stück Linie, steht es in zwei Zeilen.
    @ViewBuilder private func rangeLabel(_ plate: Z2PlateDay) -> some View {
        let side: CGFloat = Z2PlateDayView.side(isAccessibilitySize: false)
        if let point = Z2PlateDayView.bandPoint(plate: plate, side: side) {
            GeometryReader { geo in
                let left: CGFloat = (geo.size.width - side) / 2
                ViewThatFits(in: .horizontal) {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: style.spacing.s) {
                            rangeWord.fixedSize()
                            Rectangle().fill(Z2PlateTone.range.color).frame(minWidth: 24, maxWidth: .infinity).frame(height: 1.2)
                        }
                        if let limits = plateLimits(side: side, left: left, wordY: point.y) {
                            Text(verbatim: limits)
                                .font(.footnote)
                                .foregroundColor(style.secondaryText.color)
                                .fixedSize()
                        }
                    }
                    // Die Linie trifft den Bogen: halbe Zeilenhöhe des Worts über dem Punkt beginnen.
                    .offset(y: point.y - 10)
                    HStack(spacing: style.spacing.s) {
                        rangeWordStacked.fixedSize()
                        Rectangle().fill(Z2PlateTone.range.color).frame(minWidth: 0, maxWidth: .infinity).frame(height: 1.2)
                    }
                    .offset(y: point.y - 19)
                }
                .frame(width: max(left + point.x, 0), alignment: .leading)
            }
            .dynamicTypeSize(.large) // feste Größe neben dem Teller, der ebenfalls nicht mitwächst
            .allowsHitTesting(false)
        }
    }

    /// „2.740–3.000“ klein unter dem Wort; nur, wenn der Satz die Grenzen nicht schon nennt und der Teller Platz lässt.
    private func plateLimits(side: CGFloat, left: CGFloat, wordY: CGFloat) -> String? {
        guard let low = shown.rangeLow, let high = shown.rangeHigh else { return nil }
        if !isFirstDay, Z2Intake.namesLimits(Z2Intake.sentence(shown, planned: planned, reachesProtein: reachesProtein)) { return nil }
        let text: String = Z2Units.energyNumber(low) + "–" + Z2Units.energyNumber(high)
        // Unterkante der Zeile: halbe Höhe des Worts (10) und die Zeile selbst (18).
        let free: CGFloat = left + Self.plateEdge(side: side, y: wordY + 28)
        return Z2PlateRing.width(of: text) + 6 <= free ? text : nil
    }

    /// Linker Rand des Tellers in der Höhe `y` unter seiner Oberkante.
    static func plateEdge(side: CGFloat, y: CGFloat) -> CGFloat {
        let half: CGFloat = side / 2
        let up: CGFloat = min(max(half - y, 0), half)
        return half - (half * half - up * up).squareRoot()
    }

    private var rangeWord: some View {
        Text(T("gp376.range.title"))
            .font(.subheadline.weight(.semibold))
            .foregroundColor(style.balanceGood.color)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
    }

    /// „Zakres“ über „docelowy“.
    private var rangeWordStacked: some View {
        Text(T("gp376.range.title").replacingOccurrences(of: " ", with: "\n"))
            .font(.subheadline.weight(.semibold))
            .foregroundColor(style.balanceGood.color)
            .multilineTextAlignment(.leading)
    }

    /// Größte Schrift: dieselbe Angabe als eigene Zeilen.
    @ViewBuilder private var largeRange: some View {
        if let low = shown.rangeLow, let high = shown.rangeHigh {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("gp376.range.title")).fontWeight(.semibold).foregroundColor(style.balanceGood.color)
                Text(Self.limitsText(low, high)).foregroundColor(style.primaryText.color)
            }
            .font(.body)
            // Größer passten Wort und Grenzen nicht mehr unter den Teller.
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// „2.740 bis 3.000 kcal“
    private static func limitsText(_ low: Double, _ high: Double) -> String {
        Z2Units.sentence("gp376.range.limits", Z2Units.energyNumber(low), Z2Units.energyNumber(high))
    }

    private var showsBoldPlate: Bool { isBold && !isFirstDay }

    @ViewBuilder private func dayPlate(_ plate: Z2PlateDay) -> some View {
        if showsBoldPlate {
            boldPlate(plate, radius: boldRadius, number: nil).padding(.bottom, style.spacing.m)
        } else {
            Z2PlateDayView(plate: plate, photos: photos, onOpenMeal: { onOpenMeal?($0) }, onOpenDay: { onOpenDay?() })
        }
    }

    /// Leerer Teller, der ganz angetippt werden kann.
    private func firstPlate(_ plate: Z2PlateDay, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                Z2PlateRing(plate: plate, side: Z2PlateDayView.side(isAccessibilitySize: false), showsWords: true)
                VStack(spacing: style.spacing.s) {
                    Image(systemName: "camera")
                        .font(.largeTitle.weight(.light))
                        .imageScale(.large)
                        .dynamicTypeSize(.large) // feste Größe auf dem Teller, wie der Teller selbst
                        .frame(height: 44)
                    Text(T("gp374.first.plate"))
                        .font(.headline)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 200)
                }
                .foregroundColor(style.accentTint.color)
            }
        }
        .buttonStyle(.borderless)
    }

    @ViewBuilder private var sentence: some View {
        if isFirstDay {
            line(T("gp374.first.sentence"))
        } else {
            switch Z2Intake.sentence(shown, planned: planned, reachesProtein: reachesProtein) {
            case .reached(let key)?:
                VStack(alignment: .leading, spacing: 0) {
                    // Neben dem großen Teller stehen keine Grenzen, darum hier.
                    if plate == nil || (showsBoldPlate && !typeSize.isAccessibilitySize), let low = shown.rangeLow, let high = shown.rangeHigh { line(Self.bandText(low, high)) }
                    // Größte Schrift: dasselbe gestrichelte Stück wie auf dem Teller zeigt, wovon der Satz spricht.
                    if typeSize.isAccessibilitySize, plate != nil {
                        Z2PlatePiece(start: 0.9, end: 1.1, inset: 2)
                            .stroke(Z2PlateTone.dash.color, style: StrokeStyle(lineWidth: 2.4, lineJoin: .round, dash: [6, 5]))
                            .frame(width: 92, height: 92)
                            .frame(width: 60, height: 46, alignment: .top)
                            .accessibilityHidden(true)
                    }
                    line(T(key))
                }
            case .inside(let low, let high)?:
                // Größte Schrift: die Grenzen stehen schon als eigene Zeilen unter dem Teller.
                if plate != nil, typeSize.isAccessibilitySize {
                    line(T(Z2Intake.insideKey), isGood: true)
                } else {
                    line(Z2Units.sentence("gp374.range.inside", Z2Units.energyNumber(low), Z2Units.energyNumber(high)),
                         isGood: true)
                }
            case .band(let low, let high)?:
                // Größte Schrift: die Grenzen stehen schon als eigene Zeilen unter dem Teller.
                if plate == nil || !typeSize.isAccessibilitySize { line(Self.bandText(low, high)) }
            case .over?:
                line(T(Z2Intake.overSentenceKey))
            case nil: EmptyView()
            }
        }
    }

    /// „Dein Zielbereich: 2.740 bis 3.000 kcal.“
    private static func bandText(_ low: Double, _ high: Double) -> String {
        Z2Units.sentence("gp375.range.band", Z2Units.energyNumber(low), Z2Units.energyNumber(high))
    }

    private func line(_ text: String, isGood: Bool = false) -> some View {
        Text(text)
            .font(.callout.weight(isGood ? .semibold : .regular))
            .foregroundColor(isGood ? style.balanceGood.color : style.secondaryText.color)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Vorlesetext: Gegessenes und Rest, danach derselbe Satz wie auf dem Bild.
    private var spoken: String {
        let base: String = Z2Intake.accessibilityText(shown)
        if isFirstDay { return base + ". " + T("gp374.first.sentence") }
        switch Z2Intake.sentence(shown, planned: planned, reachesProtein: reachesProtein) {
        case .reached(let key)?:
            let band: String = shown.rangeLow.flatMap { low in shown.rangeHigh.map { Self.bandText(low, $0) + " " } } ?? ""
            return base + ". " + band + T(key)
        case .band(let low, let high)?: return base + ". " + Self.bandText(low, high)
        case .over?: return base + ". " + T(Z2Intake.overSentenceKey)
        default: return base
        }
    }
}
