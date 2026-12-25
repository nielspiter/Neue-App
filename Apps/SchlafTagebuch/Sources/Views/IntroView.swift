import SwiftUI
import StoreKit
import PhotoCore

/// Einstieg in drei Seiten: Begrüßung mit der Weckrampe, Weckzeit, Schlafbedarf. Jede Antwort stellt etwas in der App ein.
struct IntroView: View {
    let onDone: () -> Void

    @Environment(CoreServices.self) private var core
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(SleepPlan.needKey) private var need = 450
    @State private var page: Int

    static let pages = 3
    static let needs = [420, 450, 480, 540]

    static func needTitle(_ minutes: Int) -> String {
        switch minutes {
        case 420: return T("q.need.7")
        case 450: return T("q.need.7h30")
        case 480: return T("q.need.8")
        default: return T("q.need.9")
        }
    }

    init(onDone: @escaping () -> Void) {
        self.onDone = onDone
        _page = State(initialValue: min(Self.pages - 1, max(0, UserDefaults.standard.integer(forKey: "shotQuestion"))))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                switch page {
                case 0: welcome
                case 1: wakeTime
                default: sleepNeed
                }
                InlineAction { forward.padding(.top, 28) }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .top, spacing: 0) { if page > 0 { topBar } }
        .bottomAction {
            forward
        }
        .coversStatusBar()
        .nachtBackground()
    }

    private var forward: some View {
        VStack(spacing: 10) {
            if page == Self.pages - 1 {
                Text(priceLine).font(Typo.text(13)).foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(T("intro.next"), action: next).buttonStyle(MainButtonStyle())
        }
    }

    private var topBar: some View {
        HStack {
            Button { withAnimation(.easeInOut(duration: 0.2)) { page -= 1 } } label: {
                Image(systemName: "chevron.left").font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                    .frame(width: 44, height: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(T("intro.back"))
            Spacer()
            Text("\(page) / \(Self.pages - 1)").font(Typo.text(15)).monospacedDigit().foregroundStyle(Palette.muted)
        }
        .padding(.horizontal, Metrics.side)
        .background(Palette.ground)
    }

    /// Ein Bild auf einer Linie: Der Ton wird lauter, dann steht die Sonne auf.
    private var welcome: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Tintono").font(Typo.title(24)).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 12)
            RisingSun().padding(.top, 116)
            Text(T("intro.welcome"))
                .font(Typo.scaled(36, weight: .semibold, limit: 42)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 56)
            Text(T("intro.welcome.sub")).font(Typo.text(17)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
        }
    }

    private var wakeTime: some View {
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(T("q.wake.title")).padding(.top, 8)
            TimeWheel(hour: $hour, minute: $minute).padding(.top, 8)
            PageTitle(T("q.window.title"), size: 21).padding(.top, 16)
            Text(T("intro.window.sub")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            RampEditor(alarmMinutes: hour * 60 + minute, window: $window)
                .padding(.top, 20)
        }
    }

    private var sleepNeed: some View {
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(T("q.need.title")).padding(.top, 8)
            Text(T("q.need.sub")).font(Typo.text(16)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
            VStack(spacing: 0) {
                ForEach(Self.needs, id: \.self) { value in
                    let on = need == value
                    Button { need = value } label: { OptionRow(title: Self.needTitle(value), on: on) }
                        .buttonStyle(.plain)
                }
            }
            .padding(.top, 14)
            Text(T("plan.bed")).font(Typo.text(15)).foregroundStyle(Palette.muted).padding(.top, 32)
            Text(SleepMath.clockLabel(minutesOfDay: SleepPlan.bedtime(wakeMinutes: hour * 60 + minute, needMinutes: need)))
                .font(.system(size: 56, weight: .light)).monospacedDigit().foregroundStyle(Palette.ink)
                .contentTransition(.numericText())
                .animation(.easeOut(duration: 0.2), value: need)
        }
    }

    /// Preis schon im Einstieg, aber nur, wenn Apple ihn geliefert hat; „gratis testen“ nur bei Anspruch.
    private var priceLine: String {
        guard let yearly = core.purchases.yearly else { return T("intro.price.unknown") }
        let trial = core.purchases.trialDays(for: yearly)
        return trial > 0 ? T("intro.price.trial", trial, yearly.displayPrice) : T("intro.price", yearly.displayPrice)
    }

    private func next() {
        if page + 1 < Self.pages {
            withAnimation(.easeInOut(duration: 0.2)) { page += 1 }
        } else {
            SleepPlan.apply(hour: hour, minute: minute, window: window, need: need)
            onDone()
        }
    }
}

/// Begrüßungsbild: 13 Striche wachsen nacheinander, dann steigt die Sonne bis zur Höhe des letzten Strichs.
struct RisingSun: View {
    @State private var shown = 0
    @State private var sun = 0.0
    private static let strokes = 13

    var body: some View {
        GeometryReader { proxy in
            let scale = min(1.2, proxy.size.width / 353)
            ZStack(alignment: .bottomLeading) {
                Color.clear
                HStack(alignment: .bottom, spacing: 7.5 * scale) {
                    ForEach(0..<Self.strokes, id: \.self) { index in
                        let tall = 12 + 142 * pow(Double(index) / 12, 1.15)
                        Capsule().fill(Palette.accent)
                            .frame(width: 6 * scale, height: index < shown ? CGFloat(tall) * scale : 0)
                    }
                }
                .padding(.bottom, 7.5)
                HStack {
                    Spacer(minLength: 0)
                    SunShape(visible: sun).fill(Palette.accent).frame(width: 166 * scale, height: 166 * scale)
                }
                .padding(.bottom, 7.5)
                Capsule().fill(Palette.ink).frame(height: 2.5)
            }
        }
        .frame(height: 176)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
        .task {
            guard !UIAccessibility.isReduceMotionEnabled else {
                shown = Self.strokes
                sun = 0.86
                return
            }
            while shown < Self.strokes, !Task.isCancelled {
                withAnimation(.easeOut(duration: 0.15)) { shown += 1 }
                try? await Task.sleep(nanoseconds: 55_000_000)
            }
            withAnimation(.easeOut(duration: 0.5)) { sun = 0.86 }
        }
    }
}
