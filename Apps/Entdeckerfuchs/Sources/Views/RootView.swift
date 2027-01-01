import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich: drei Seiten für das Kind (Start, Bau, Quiz), dazu oben rechts das Schloss für die Eltern.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @AppStorage(Prefs.keepPhotos) private var keepPhotos = true
    @State private var tab = Tab.home
    @State private var cover: Cover?
    @State private var parentsUnlocked = false

    enum Tab: String, CaseIterable {
        case home, album, quiz
        var symbol: String {
            switch self {
            case .home: return "house"
            case .album: return "triangle"
            case .quiz: return "questionmark.circle"
            }
        }
        /// Gewählt = ausgefüllt, sonst Umriss.
        func icon(active: Bool) -> String { active ? symbol + ".fill" : symbol }
    }

    /// Was gerade über dem Hauptbereich liegt.
    enum Cover: Identifiable, Equatable {
        case discover(URL?), consent(URL?), sleeping, plan, parents
        var id: String {
            switch self {
            case .discover: return "discover"
            case .consent: return "consent"
            case .sleeping: return "sleeping"
            case .plan: return "plan"
            case .parents: return "parents"
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch tab {
                case .home:
                    HomeView(isCovered: cover != nil, onDiscover: discover, onParents: openParents)
                case .album:
                    AlbumView(onDiscover: { discover(nil) }, onParents: openParents)
                case .quiz:
                    QuizView(onDiscover: { discover(nil) }, onParents: openParents)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            FoxTabBar(selection: $tab)
        }
        .foxBackground()
        .badgeCelebration(store: badges)
        .tellsWhenNotSaved()
        .onAppear {
            if let start = ShotArgs.string("startTab").flatMap(Tab.init) { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            FindRules.applyOnce(context: context)
            if ShotArgs.string("startTab") == "parents" { cover = .parents }
            if ParentSession.takeResume() {
                parentsUnlocked = true
                Task {
                    // Erst muss die alte Ansicht ganz weg sein, sonst nimmt iOS die neue nicht an.
                    try? await Task.sleep(nanoseconds: 700_000_000)
                    cover = .parents
                }
            }
            if ShotArgs.flag("showPaywall") { cover = .plan }
            if ShotArgs.flag("shotSleeping") { cover = .sleeping }
        }
        .fullScreenCover(item: $cover) { which in
            switch which {
            case .discover(let waiting):
                DiscoverFlow(profile: FamilyProfile(answers: OnboardingStore.load()), keepPhotos: keepPhotos, waiting: waiting,
                             onSleep: { cover = .sleeping }) { saved in
                    cover = nil
                    if saved { tab = .album }
                }
            case .consent(let waiting):
                ParentGated(reason: T("gate.reason.consent"), onCancel: { cover = nil }) {
                    ConsentView(showsLater: false) {
                        // Das Foto, das gerade angeschaut werden sollte, geht dabei nicht verloren.
                        if ParentConsent.isGiven { discover(waiting) } else { cover = nil }
                    }
                }
            case .sleeping:
                SleepPage(title: T("sleep.title"), message: T("sleep.body", AppRecipe.freePerDay)) {
                    Button(T("common.ok")) { cover = nil }.buttonStyle(FoxButtonStyle())
                    Button(T("sleep.parents")) { cover = .plan }.buttonStyle(QuietButtonStyle(onScene: true))
                }
            case .plan:
                ParentGated(reason: T("gate.reason.paywall"), onCancel: { cover = nil }) {
                    FamilyPlanView { cover = nil }
                }
            case .parents:
                ParentGated(reason: T("gate.reason.parents"), onCancel: { cover = nil }, passedAtStart: parentsUnlocked) {
                    ParentsView(onClose: closeParents)
                }
            }
        }
        // Pflicht laut Kern-Anleitung: Startargument -shotScan YES öffnet den Ablauf für Bildschirmfotos.
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            cover = ShotArgs.flag("shotConsent") ? .consent(nil) : .discover(nil)
        }
    }

    private func openParents() {
        parentsUnlocked = false
        cover = .parents
    }

    private func closeParents() {
        parentsUnlocked = false
        cover = nil
    }

    /// Entdecken: erst Zustimmung der Eltern, dann Tageskontingent, dann der Ablauf.
    private func discover(_ waiting: URL?) {
        if !core.analysis.proxy.isConfigured, !ShotArgs.flag("seedDemo") {
            // Ohne KI auch keine Zustimmung einholen: Der Ablauf sagt gleich, dass es gerade nicht geht.
            cover = .discover(nil)
        } else if !ParentConsent.isGiven {
            cover = .consent(waiting)
        } else if DailyAllowance.isUsedUp(hasAccess: core.purchases.hasAccess) {
            cover = .sleeping
        } else {
            cover = .discover(waiting)
        }
    }
}

/// Nach einem Sprachwechsel baut sich die App neu auf. Damit der Erwachsene dabei nicht aus dem Elternbereich fliegt,
/// darf er sich genau einmal ohne neue Aufgabe wieder öffnen.
@MainActor
enum ParentSession {
    private static var resume = false

    static func resumeAfterLanguageChange() { resume = true }
    static func takeResume() -> Bool {
        defer { resume = false }
        return resume
    }
}

/// Flache Leiste mit drei großen Zielen. Ausgewählt = Aktionsfarbe und kräftige Schrift, nie nur an der Farbe erkennbar.
struct FoxTabBar: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var selection: RootView.Tab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(RootView.Tab.allCases, id: \.self) { tab in
                let active = selection == tab
                Button {
                    Haptics.tick()
                    selection = tab
                } label: {
                    VStack(spacing: 3) {
                        icon(tab, active: active).frame(height: 30)
                        Text(T("tab.\(tab.rawValue)"))
                            .font(.system(size: typeSize.isAccessibilitySize ? 17 : 13, weight: active ? .heavy : .semibold, design: .rounded))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .foregroundStyle(active ? Color.foxAccentText : Color.foxQuiet)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(active ? [.isSelected] : [])
                .accessibilityShowsLargeContentViewer {
                    Label(T("tab.\(tab.rawValue)"), systemImage: tab.symbol)
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 6)
        .background(Color.foxBar.ignoresSafeArea())
    }

    @ViewBuilder private func icon(_ tab: RootView.Tab, active: Bool) -> some View {
        if tab == .album {
            BurrowIcon(filled: active).frame(width: 28, height: 28)
        } else {
            Image(systemName: tab.icon(active: active)).font(.system(size: 25, weight: .semibold))
        }
    }
}

/// Zeichen für den Bau: ein Hügel mit Eingang. Ausgewählt ist der Hügel gefüllt.
struct BurrowIcon: View {
    let filled: Bool

    var body: some View {
        let line = StrokeStyle(lineWidth: 2.3, lineCap: .round, lineJoin: .round)
        ZStack {
            if filled {
                BurrowIconShape().fill(style: FillStyle(eoFill: true))
            } else {
                BurrowIconShape().stroke(style: line)
            }
        }
        .accessibilityHidden(true)
    }
}

private struct BurrowIconShape: Shape {
    func path(in rect: CGRect) -> Path {
        let k = rect.width / 28
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * k, y: rect.minY + y * k) }
        var path = Path()
        path.move(to: p(2.5, 24.5))
        path.addCurve(to: p(14, 5.5), control1: p(4, 12), control2: p(9, 5.5))
        path.addCurve(to: p(25.5, 24.5), control1: p(19, 5.5), control2: p(24, 12))
        path.closeSubpath()
        path.move(to: p(9.5, 24.5))
        path.addLine(to: p(9.5, 20))
        path.addCurve(to: p(14, 15.5), control1: p(9.5, 17.5), control2: p(11.5, 15.5))
        path.addCurve(to: p(18.5, 20), control1: p(16.5, 15.5), control2: p(18.5, 17.5))
        path.addLine(to: p(18.5, 24.5))
        path.closeSubpath()
        return path
    }
}

/// Kopf jeder Seite: Titel links, „Eltern“ mit Schloss rechts.
struct PageHeader: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var title: String?
    let onParents: () -> Void

    var body: some View {
        let layout = typeSize.isAccessibilitySize && title != nil
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            if let title {
                Text(title)
                    .font(.system(.largeTitle, design: .rounded, weight: .heavy))
                    .foregroundStyle(Color.foxInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button(action: onParents) {
                HStack(spacing: 6) {
                    Image(systemName: "lock")
                    Text(T("tab.parents")).lineLimit(1)
                }
                .font(.fox(.callout, .bold))
                .foregroundStyle(Color.foxQuiet)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .frame(maxWidth: title == nil ? .infinity : nil, alignment: .trailing)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 6)
    }
}

/// Erste Seite der App: Der Fuchs stellt sich vor, danach sind die Eltern dran.
struct WelcomePage: View {
    let onContinue: () -> Void

    var body: some View {
        MessagePage(title: T("q.welcome.title"), message: T("q.welcome.sub"), pose: .wave, stand: 0.43, carries: HeroStickers.image("ladybird"),
                    top: { EmptyView() }, extra: {
            Text(T("q.welcome.b3"))
                .font(.fox(.callout, .semibold))
                .foregroundStyle(Color.foxQuiet)
                .fixedSize(horizontal: false, vertical: true)
        }, buttons: {
            Button(T("q.welcome.next"), action: onContinue).buttonStyle(FoxButtonStyle())
        })
    }
}
