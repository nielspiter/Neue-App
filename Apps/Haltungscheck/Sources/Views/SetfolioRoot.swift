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

    /// `-shotQuestion n` (nur Bildschirmfotos) springt über die Begrüßung.
    static func showsWelcome(welcomed: Bool, shotQuestion: Int) -> Bool {
        !welcomed && shotQuestion == 0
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
                    OnboardingFlow(questions: AppRecipe.questions, minimumAge: core.config.minimumAge,
                                   initial: answers, finishTitle: T("q.finish")) { result in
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
        .onChange(of: stage) { _, new in
            // „Fragebogen neu starten“ und „Alle Daten löschen“ beginnen wieder ganz vorn.
            guard new == 0 else { return }
            answers = OnboardingStore.load()
            welcomed = false
        }
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            SetPaywall { core.isPaywallPresented = false }
                .environment(core)
                .environment(\.theme, core.config.theme)
                .environment(\.locale, AppLanguage.locale)
                .tint(Brand.accentText)
        }
    }
}

/// Begrüßung: vier Trainings als Stufen, jede Stange etwas schwerer, ein Satz, ein Knopf.
struct WelcomeView: View {
    let onStart: () -> Void

    /// Beispiel in runden Zahlen der eigenen Einheit (Kreuzheben mit 20-kg- bzw. 45-lb-Stange).
    static func steps(unit: WeightUnit = .current) -> [LiftLoad.Step] {
        let loads: [Double] = unit == .kg ? [55, 60, 65, 70] : [115, 125, 135, 145]
        return loads.enumerated().map { index, value in
            LiftLoad.Step(id: index, date: .now, kg: unit.kilograms(from: value),
                          before: index > 0 ? unit.kilograms(from: loads[index - 1]) : nil)
        }
    }

    var body: some View {
        let steps = Self.steps()
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Setfolio")
                    .font(Brand.heading(.headline))
                    .foregroundStyle(Brand.ink)
                    .padding(.top, 16)
                    .padding(.bottom, 32)
                LoadLadder(steps: steps, equipment: .barbell, height: 250, barHeight: 78)
                HStack(alignment: .firstTextBaseline) {
                    if let first = steps.first {
                        Text(WeightUnit.current.format(first.kg)).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 8)
                    if let last = steps.last {
                        Text(WeightUnit.current.format(last.kg)).foregroundStyle(Brand.accentText)
                    }
                }
                .font(Brand.number(.title2))
                .monospacedDigit()
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .accessibilityHidden(true)
                .padding(.top, 10)
                .padding(.bottom, 32)
                Text(T("welcome.title"))
                    .font(Brand.headingBig(38))
                    .foregroundStyle(Brand.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .accessibilityAddTraits(.isHeader)
                Text(T("welcome.sub"))
                    .font(Brand.font(.body))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .scrollBounceBehavior(.basedOnSize)
        .screenBackground()
        .statusBarGuard()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 10) {
                Button(T("welcome.start"), action: onStart)
                    .buttonStyle(AccentButtonStyle(fullWidth: true))
                Text(T("welcome.free"))
                    .font(Brand.font(.footnote))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .thumbPanel()
        }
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

/// Menüleiste mit eigenen Zeichen: Stufen, Stange, Scheibe.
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
                            .frame(width: 42, height: 26)
                        Text(tab.title)
                            .font(.custom(Brand.typeface.regular, fixedSize: 13))
                            .foregroundStyle(isOn ? Brand.ink : Color.secondary)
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
        .padding(.horizontal, 12)
        .padding(.top, 4)
        .background(Brand.page, ignoresSafeAreaEdges: .bottom)
        .overlay(alignment: .top) { Rectangle().fill(Brand.line).frame(height: 0.5) }
    }
}

/// Zeichen eines Reiters. Offen: Tinte mit einem orangen Teil; sonst grau.
struct TabGlyph: View {
    let tab: DiaryTab
    let isOn: Bool

    var body: some View {
        let ink = isOn ? Brand.ink : Color.secondary
        let mark = isOn ? Brand.accent : Color.secondary
        Group {
            switch tab {
            case .history:
                Canvas { context, size in
                    // Drei Trainings, jedes eine Stufe höher.
                    let width: CGFloat = 9
                    for index in 0..<3 {
                        let x = size.width / 2 - 17 + CGFloat(index) * 12.5
                        let y = size.height - 6 - CGFloat(index) * 7
                        let rung = Path(roundedRect: CGRect(x: x, y: y, width: width, height: 3.5), cornerRadius: 1.75)
                        context.fill(rung, with: .color(index == 2 ? mark : ink))
                    }
                }
            case .training:
                LoadBar(plates: [LoadPlate(kg: 20), LoadPlate(kg: 10, tone: .added)], bend: 0.7, style: .tiny,
                        colors: LoadBarColors(ink: ink, added: mark, open: ink))
            case .me:
                ZStack {
                    Circle().strokeBorder(ink, lineWidth: 3)
                    Circle().fill(mark).frame(width: 6, height: 6)
                }
                .frame(width: 24, height: 24)
            }
        }
        .accessibilityHidden(true)
    }
}
