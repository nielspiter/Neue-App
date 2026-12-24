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
    @State private var shown = 0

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
            Group {
                switch page {
                case 0: welcome
                case 1: wakeTime
                default: sleepNeed
                }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .top, spacing: 0) { if page > 0 { topBar } }
        .bottomAction {
            VStack(spacing: 10) {
                if page == Self.pages - 1 {
                    Text(priceLine).font(Typo.text(13)).foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button(T("intro.next"), action: next).buttonStyle(MainButtonStyle())
            }
        }
        .coversStatusBar()
        .nachtBackground()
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

    private var welcome: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Tintono").font(Typo.title(22)).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 24)
            Text(SleepMath.clockLabel(minutesOfDay: 420))
                .font(Typo.book(92)).monospacedDigit().foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.5)
                .padding(.top, 72)
                .accessibilityHidden(true)
            StepRamp(levels: StepRamp.full, filled: shown, barWidth: 6)
                .frame(height: 200)
                .padding(.top, 20)
            Text(T("intro.welcome"))
                .font(Typo.title(28)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 36)
        }
        .task {
            guard !UIAccessibility.isReduceMotionEnabled else {
                shown = RampScale.bars
                return
            }
            while shown < RampScale.bars, !Task.isCancelled {
                withAnimation(.easeOut(duration: 0.12)) { shown += 1 }
                try? await Task.sleep(nanoseconds: 45_000_000)
            }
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
            RampEditor(alarmMinutes: Binding(get: { hour * 60 + minute }, set: { hour = $0 / 60; minute = $0 % 60 }),
                       window: $window, height: 130)
                .padding(.top, 20)
            Text(window > 0 ? T("home.ramp.caption", window) : T("window.off"))
                .font(Typo.text(15)).foregroundStyle(Palette.muted)
                .padding(.top, 10)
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
                    Button { need = value } label: {
                        HStack {
                            Text(Self.needTitle(value)).font(Typo.text(18, bold: on))
                            Spacer()
                            if on { Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Palette.link) }
                        }
                        .foregroundStyle(Palette.ink)
                        .frame(minHeight: 58)
                        .contentShape(Rectangle())
                        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .padding(.top, 14)
            Text(T("plan.bed")).font(Typo.text(15)).foregroundStyle(Palette.muted).padding(.top, 32)
            Text(SleepMath.clockLabel(minutesOfDay: SleepPlan.bedtime(wakeMinutes: hour * 60 + minute, needMinutes: need)))
                .font(Typo.book(56)).monospacedDigit().foregroundStyle(Palette.ink)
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
