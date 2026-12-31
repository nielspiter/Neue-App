import SwiftUI
import PhotoCore

/// Einstieg: Begrüßung → Fragebogen → erste Trainings → App. Die Bezahlseite kommt nie davor.
struct SetfolioRoot: View {
    /// Dieselbe Stufe wie im Kern: 0 Fragebogen, 1 Plan, 2 fertig.
    static let stageKey = "core.stage"
    static let welcomedKey = "setfolio.welcomed"

    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @AppStorage(SetfolioRoot.stageKey) private var stage = 0
    @AppStorage(SetfolioRoot.welcomedKey) private var welcomed = false
    @State private var answers = OnboardingStore.load()
    @State private var deleteFailure = DeleteFailure.shared

    /// `-shotQuestion n` (nur Bildschirmfotos) springt über die Begrüßung.
    static func showsWelcome(welcomed: Bool, shotQuestion: Int) -> Bool {
        !welcomed && shotQuestion == 0
    }

    /// Von der ersten Frage zurück zur Begrüßung; schon Beantwortetes bleibt.
    private func goBack() {
        answers = OnboardingStore.load()
        withAnimation { welcomed = false }
    }

    var body: some View {
        @Bindable var core = core
        Group {
            switch stage {
            case 2:
                RootView()
            case 1:
                DiaryPlanView { withAnimation { stage = 2 } }
            default:
                if Self.showsWelcome(welcomed: welcomed, shotQuestion: UserDefaults.standard.integer(forKey: "shotQuestion")) {
                    WelcomeView { withAnimation { welcomed = true } }
                } else {
                    QuestionsView(questions: AppRecipe.questions, minimumAge: core.config.minimumAge, initial: answers,
                                  onBack: goBack) { result in
                        answers = result
                        OnboardingStore.save(result)
                        planStore.plan = TechniquePlan.make(from: result)
                        core.paywall = AppRecipe.paywall()
                        withAnimation { stage = 1 }
                    }
                }
            }
        }
        .transition(.opacity)
        .environment(\.theme, core.config.theme)
        .saveFailedAlert($deleteFailure.isShown)
        .onChange(of: stage) { _, new in
            // „Fragebogen neu starten“ und „Alle Daten löschen“ beginnen wieder ganz vorn.
            guard new == 0 else { return }
            UserDefaults.standard.removeObject(forKey: QuestionsView.indexKey)
            answers = OnboardingStore.load()
            welcomed = false
        }
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            SetPaywall { core.isPaywallPresented = false }
                .environment(core)
                .environment(\.theme, core.config.theme)
                .environment(\.locale, AppLanguage.locale)
                .tint(Brand.ink)
        }
        // Bis zur dritten Stufe der Bedienungshilfen (Fließtext 40 pt). Darüber wüchse der Text über die Überschriften hinaus,
        // und lange Wörter zerbrächen.
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }
}

/// Begrüßung: das Ende einer Hantel mit der Scheibe vom letzten Mal und der von heute, ein Satz, ein Knopf.
struct WelcomeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onStart: () -> Void

    /// Beispiel in runden Zahlen der eigenen Einheit: genau eine Scheibe vom letzten Mal und eine neue, damit jede
    /// Beschriftung eine Scheibe meint.
    static func example(unit: WeightUnit = .current) -> (kg: Double, before: Double) {
        let loads: (now: Double, before: Double) = unit == .kg ? (65, 60) : (145, 135)
        return (kg: unit.kilograms(from: loads.now), before: unit.kilograms(from: loads.before))
    }

    var body: some View {
        GeometryReader { geo in
            // Das Bild nimmt, was Titel, Text und Knopf übrig lassen.
            let image = min(max(geo.size.height - 361, 220), 432)
            FootedPage {
                column(image: typeSize.isAccessibilitySize ? 220 : image)
            } action: {
                Button(T("welcome.start"), action: onStart)
                    .buttonStyle(MainButtonStyle())
            } note: {
                Text(T("welcome.free"))
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(Brand.muted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .screenBackground()
        .statusBarGuard()
    }

    private func column(image: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: "Setfolio")
                .font(Brand.font(.title3, weight: .semibold))
                .foregroundStyle(Brand.ink)
                .padding(.horizontal, 20)
                .padding(.top, 14)
            WelcomeImage(showsLabels: !typeSize.isAccessibilitySize)
                .frame(height: image)
            VStack(alignment: .leading, spacing: 12) {
                Text(T("welcome.title"))
                    .font(Brand.headingBig(36))
                    .kerning(-0.8)
                    .foregroundStyle(Brand.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .accessibilityAddTraits(.isHeader)
                Text(T("welcome.sub"))
                    .font(Brand.font(.title3))
                    .foregroundStyle(Brand.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 20)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Das Bild der Begrüßung mit seinen zwei Beschriftungen, jede mit einer Linie zu ihrer Scheibe.
struct WelcomeImage: View {
    var showsLabels = true

    var body: some View {
        let example = WelcomeView.example()
        let lift = LiftLibrary.lift("squat")
        GeometryReader { geo in
            let spots = LiftDrawing(lift: lift, kg: example.kg, previous: example.before).end(place: .welcome).spots(in: geo.size)
            ZStack(alignment: .topLeading) {
                ArrivingImage(lift: lift, kg: example.kg, previous: example.before, place: .welcome)
                if showsLabels, let old = spots.first, let new = spots.last, spots.count == 2 {
                    label(T("focus.last"), color: Brand.ink, line: Brand.steel, to: Self.end(of: old, at: -0.78))
                    label(T("welcome.today"), color: Brand.accent, line: Brand.accent, to: Self.end(of: new, at: 0.72))
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("focus.last") + " " + WeightUnit.current.format(example.before) + ", "
                            + T("welcome.today") + " " + LoadText.difference(from: example.before, to: example.kg))
    }

    /// Punkt knapp innerhalb der linken Kante einer Scheibe, `height` in Radien über oder unter ihrer Mitte.
    static func end(of spot: LoadEnd.Spot, at height: CGFloat) -> CGPoint {
        let half = spot.radius * LoadEnd.lean * (1 - height * height).squareRoot()
        return CGPoint(x: spot.front.x - half * 0.8, y: spot.front.y + spot.radius * height)
    }

    private func label(_ text: String, color: Color, line: Color, to end: CGPoint) -> some View {
        HStack(spacing: 10) {
            Text(text)
                .font(Brand.font(.title3, weight: .medium))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .layoutPriority(1)
            Rectangle().fill(line).frame(height: 1.5).frame(minWidth: 12)
        }
        .overlay(alignment: .trailing) {
            Circle().fill(Color.white).frame(width: 7, height: 7).offset(x: 3.5)
        }
        // Die Linie trifft ihre Scheibe nur, wenn die Beschriftung nicht beliebig wächst.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .frame(width: max(end.x - 20, 40), height: 32)
        .offset(x: 20, y: end.y - 16)
    }
}

extension View {
    /// Beim Scrollen läuft nichts unter die Uhr (Seiten ohne Navigationsleiste).
    func statusBarGuard() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Brand.page, ignoresSafeAreaEdges: .top)
        }
    }
}

/// Die drei Reiter von Setfolio.
enum DiaryTab: String, CaseIterable, Identifiable {
    case history, training, me
    var id: String { rawValue }
    var title: String { T("tab.\(rawValue)") }
}

/// Menüleiste mit eigenen Zeichen: Trainings als Zeilen, Stange, Person.
struct DiaryTabBar: View {
    @Binding var selection: DiaryTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(DiaryTab.allCases) { tab in
                let isOn = tab == selection
                Button {
                    if !isOn { Haptics.tick() }
                    selection = tab
                } label: {
                    VStack(spacing: 3) {
                        TabGlyph(tab: tab, isOn: isOn)
                            .frame(width: 28, height: 24)
                        Text(tab.title)
                            .font(Brand.fixed(13, medium: isOn))
                            .foregroundStyle(isOn ? Brand.ink : Brand.muted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity, minHeight: 54)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(isOn ? [.isSelected] : [])
                .accessibilityShowsLargeContentViewer { Text(tab.title) }
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 2)
        .background(Brand.page, ignoresSafeAreaEdges: .bottom)
        .overlay(alignment: .top) { Hairline() }
    }
}

/// Zeichen eines Reiters (28 × 24). Offen in Tinte, sonst grau; Orange bleibt dem Zuwachs vorbehalten.
struct TabGlyph: View {
    let tab: DiaryTab
    let isOn: Bool

    var body: some View {
        let ink = isOn ? Brand.ink : Brand.muted
        Canvas { context, _ in
            switch tab {
            case .history: Self.history(context, ink: ink)
            case .training: Self.training(context, ink: ink)
            case .me: Self.person(context, ink: ink)
            }
        }
        .accessibilityHidden(true)
    }

    private static func line(_ context: GraphicsContext, _ points: [(CGFloat, CGFloat)], width: CGFloat, color: Color) {
        var path = Path()
        for (index, point) in points.enumerated() {
            let place = CGPoint(x: point.0, y: point.1)
            if index == 0 { path.move(to: place) } else { path.addLine(to: place) }
        }
        context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }

    /// Drei Trainings, jedes ein Stück weiter.
    private static func history(_ context: GraphicsContext, ink: Color) {
        line(context, [(3, 20), (14, 20)], width: 3.2, color: ink)
        line(context, [(9, 12), (20, 12)], width: 3.2, color: ink)
        line(context, [(15, 4), (26, 4)], width: 3.2, color: ink)
    }

    private static func training(_ context: GraphicsContext, ink: Color) {
        line(context, [(1.5, 12), (26.5, 12)], width: 2.4, color: ink)
        line(context, [(8, 4.5), (8, 19.5)], width: 4.2, color: ink)
        line(context, [(20, 4.5), (20, 19.5)], width: 4.2, color: ink)
    }

    private static func person(_ context: GraphicsContext, ink: Color) {
        let style = StrokeStyle(lineWidth: 2.3, lineCap: .round)
        context.stroke(Path(ellipseIn: CGRect(x: 9.3, y: 2.8, width: 9.4, height: 9.4)), with: .color(ink), style: style)
        var shoulders = Path()
        shoulders.move(to: CGPoint(x: 4.5, y: 21.5))
        shoulders.addCurve(to: CGPoint(x: 14, y: 15.2), control1: CGPoint(x: 5.7, y: 17.2), control2: CGPoint(x: 9.5, y: 15.2))
        shoulders.addCurve(to: CGPoint(x: 23.5, y: 21.5), control1: CGPoint(x: 18.5, y: 15.2), control2: CGPoint(x: 22.3, y: 17.2))
        context.stroke(shoulders, with: .color(ink), style: style)
    }
}
