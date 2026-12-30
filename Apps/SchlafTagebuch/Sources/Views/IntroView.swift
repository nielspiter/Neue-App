import SwiftUI
import StoreKit
import PhotoCore

/// Einstieg in drei Seiten: Begrüßung mit Sonne und Tonringen, Weckzeit, Schlafbedarf. Jede Antwort stellt etwas in der App ein.
struct IntroView: View {
    let onDone: () -> Void

    @Environment(CoreServices.self) private var core
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(SleepPlan.needKey) private var need = 450
    @State private var page: Int
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static let pages = 3
    static let needs = [420, 450, 480, 540]

    /// Kurz für die Leiste, in allen Sprachen gleich; VoiceOver liest `needTitle`.
    static func needShort(_ minutes: Int) -> String {
        switch minutes {
        case 420: return "7"
        case 450: return "7½"
        case 480: return "8"
        default: return "9+"
        }
    }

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
        Group {
            if page == 0 { welcome } else { question }
        }
        .nachtBackground()
    }

    private var question: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if page == 1 { wakeTime } else { sleepNeed }
                // Bei sehr großer Schrift steht nur der Knopf fest, die Preiszeile rollt mit.
                InlineAction { if isLast { priceText.multilineTextAlignment(.leading).padding(.top, 28) } }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .top, spacing: 0) { topBar }
        .bottomAction(staysFixed: true) { forward }
        .coversStatusBar()
    }

    private var forward: some View {
        VStack(spacing: 10) {
            if isLast, !typeSize.isAccessibilitySize { priceText.multilineTextAlignment(.center) }
            Button(T("intro.next"), action: next).buttonStyle(MainButtonStyle())
        }
    }

    private var isLast: Bool { page == Self.pages - 1 }

    private var priceText: some View {
        Text(priceLine).font(Typo.text(13)).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var topBar: some View {
        HStack {
            RoundHeadButton(symbol: "chevron.left", label: T("intro.back")) {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { page -= 1 }
            }
            Spacer()
            Text("\(page) / \(Self.pages - 1)").font(Typo.text(15)).monospacedDigit().foregroundStyle(Palette.muted)
        }
        .padding(.horizontal, Metrics.side)
        .background(Palette.ground)
    }

    /// Das eine Bild der App: Über dem Tal wird es Morgen, die Sonne geht auf, dann klingt der Ton in Ringen. Der Satz steht im leeren Himmel.
    private var welcome: some View {
        GeometryReader { proxy in
            let below: CGFloat = proxy.size.height < 700 ? 150 : 208
            let horizon = max(0, proxy.size.height - below)
            // Große Schrift braucht den Himmel: Dann bleibt nur die Sonne.
            let hasRings = typeSize <= .xLarge
            VStack(spacing: 0) {
                ScrollView {
                    welcomeText
                        .padding(.horizontal, Metrics.side)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .scrollBounceBehavior(.basedOnSize)
                .frame(height: max(0, horizon - RisingSun.height(rings: hasRings) - 12))
                Spacer(minLength: 0)
                Button(T("intro.next"), action: next)
                    .buttonStyle(MainButtonStyle(fill: Palette.dynamic(0xFFFFFF, 0xF3F4F6), ink: Palette.dayInk))
                    .padding(.horizontal, Metrics.side)
                    .padding(.bottom, proxy.safeAreaInsets.bottom > 0 ? 18 : 24)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .lightBehind(proxy, horizon: horizon) { RisingSun(hasRings: hasRings) }
        }
    }

    private var welcomeText: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Tintono").font(Typo.title(24)).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 8)
            Text(T("intro.welcome"))
                .font(Typo.scaled(39, weight: .semibold, limit: 46)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 16)
            Text(T("intro.welcome.sub")).font(Typo.text(18)).foregroundStyle(Palette.onSky)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
        }
    }

    private var wakeTime: some View {
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(T("q.wake.title"), size: 27).padding(.top, 10)
            TimeWheel(hour: $hour, minute: $minute).padding(.top, 10)
            LouderEditor(alarmMinutes: hour * 60 + minute, window: $window).padding(.top, 14)
            Text(T("intro.window.sub")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
        }
    }

    /// Die Antwort sieht man sofort als Nacht: Die Linie wächst mit der Wahl, die Zubettgehzeit steht darunter.
    private var sleepNeed: some View {
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(T("q.need.title"), size: 27).padding(.top, 10)
            Text(T("q.need.sub")).font(Typo.text(16)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
            if typeSize.isAccessibilitySize {
                needList.padding(.top, 14)
            } else {
                PageTitle(Self.needTitle(need), size: 28)
                    .padding(.top, UIScreen.main.bounds.height < 700 ? 28 : 76)
                NeedLine(need: need, wake: hour * 60 + minute).padding(.top, 34)
                needBar.padding(.top, 24)
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.3), value: need)
    }

    private var needBar: some View {
        HStack(spacing: 0) {
            ForEach(Self.needs, id: \.self) { value in
                let on = need == value
                Button { need = value } label: {
                    Text(Self.needShort(value)).font(Typo.text(21, bold: on)).lineLimit(1).minimumScaleFactor(0.6)
                        .foregroundStyle(on ? Palette.onPick : Palette.ink)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(on ? Palette.pick : .clear, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Self.needTitle(value))
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .background(Palette.card, in: Capsule())
    }

    /// Sehr große Schrift: als Liste, darunter die Zubettgehzeit.
    private var needList: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Self.needs, id: \.self) { value in
                Button { need = value } label: { OptionRow(title: Self.needTitle(value), on: need == value) }
                    .buttonStyle(.plain)
            }
            Text(T("plan.bed")).font(Typo.text(15)).foregroundStyle(Palette.muted).padding(.top, 32)
            Text(SleepMath.clockLabel(minutesOfDay: SleepPlan.bedtime(wakeMinutes: hour * 60 + minute, needMinutes: need)))
                .font(.system(size: 56, weight: .light)).monospacedDigit().foregroundStyle(Palette.ink)
                .contentTransition(.numericText())
        }
    }

    /// Preis schon im Einstieg, aber nur, wenn Apple ihn geliefert hat; „gratis testen“ nur bei Anspruch.
    private var priceLine: String {
        guard let yearly = core.purchases.yearly else { return T("intro.price.unknown") }
        let trial = core.purchases.trialDays(for: yearly)
        return trial > 0 ? T("intro.price.trial", trial, yearly.textPrice) : T("intro.price", yearly.textPrice)
    }

    private func next() {
        if page + 1 < Self.pages {
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { page += 1 }
        } else {
            SleepPlan.apply(hour: hour, minute: minute, window: window, need: need)
            onDone()
        }
    }
}

/// Begrüßungsbild: Die Sonne steigt hinter den Hügeln auf, dann erscheinen die Ringe von innen nach außen.
struct RisingSun: View {
    let hasRings: Bool
    @Environment(\.colorScheme) private var colorScheme
    @State private var sun = 0.0
    @State private var rings = 0
    /// Die Mitte der Sonne steht knapp über dem Horizont.
    private static let risen = 0.61
    private static let radius: CGFloat = 74

    /// So hoch steht das Bild über dem Horizont.
    static func height(rings: Bool) -> CGFloat { rings ? 206 : 92 }

    var body: some View {
        // Im Dunkelmodus dasselbe Tal kurz vor Sonnenaufgang.
        LightScene(layers: [.init(photo: colorScheme == .dark ? .first : .morning)], visible: sun, radius: Self.radius,
                   rings: hasRings ? rings : 0, top: Palette.sunLight, height: Self.height(rings: true))
            .task {
                guard !UIAccessibility.isReduceMotionEnabled else {
                    sun = Self.risen
                    rings = SunScene.ringSteps.count
                    return
                }
                withAnimation(.easeOut(duration: 0.6)) { sun = Self.risen }
                try? await Task.sleep(nanoseconds: 500_000_000)
                while rings < SunScene.ringSteps.count, !Task.isCancelled {
                    withAnimation(.easeOut(duration: 0.2)) { rings += 1 }
                    try? await Task.sleep(nanoseconds: 120_000_000)
                }
            }
    }
}
