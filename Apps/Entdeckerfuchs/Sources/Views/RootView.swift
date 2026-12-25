import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich: drei Seiten für das Kind (Start, Album, Quiz), dazu oben rechts das Schloss für die Eltern.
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
            case .home: return "house.fill"
            case .album: return "book.fill"
            case .quiz: return "questionmark.circle.fill"
            }
        }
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
                    HomeView(onDiscover: discover, onParents: openParents)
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
        .onAppear {
            if let start = ShotArgs.string("startTab").flatMap(Tab.init) { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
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
                DiscoverFlow(profile: FamilyProfile(answers: OnboardingStore.load()), keepPhotos: keepPhotos, waiting: waiting) { saved in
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
                RefusalView(
                    title: T("sleep.title"), message: T("sleep.body", AppRecipe.freePerDay), sleeping: true,
                    mainTitle: T("common.ok"), main: { cover = nil },
                    secondTitle: T("sleep.parents"), second: { cover = .plan }
                )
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
        if !ParentConsent.isGiven {
            cover = .consent(waiting)
        } else if !core.purchases.hasAccess && DailyAllowance.left() == 0 {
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

/// Flache Leiste mit drei großen Zielen. Ausgewählt = Aktionsfarbe, sonst dunkel, nie nur an der Farbe erkennbar (Schriftstärke).
struct FoxTabBar: View {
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
                        Image(systemName: tab.symbol).font(.system(size: 28, weight: .semibold)).frame(height: 32)
                        Text(T("tab.\(tab.rawValue)"))
                            .font(.system(size: 13, weight: active ? .bold : .medium, design: .rounded))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundStyle(active ? Color.foxAccentText : Color.foxQuiet)
                    .frame(maxWidth: .infinity, minHeight: 58)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(active ? [.isSelected] : [])
                .accessibilityShowsLargeContentViewer {
                    Label(T("tab.\(tab.rawValue)"), systemImage: tab.symbol)
                }
            }
        }
        .padding(.top, 6)
        .background(Color.foxPaper.ignoresSafeArea())
        .overlay(alignment: .top) { Rectangle().fill(Color.foxLine.opacity(0.6)).frame(height: 0.5) }
    }
}

/// Kopf jeder Seite: Titel links, Schloss für Eltern rechts.
struct PageHeader: View {
    var title: String?
    let onParents: () -> Void

    var body: some View {
        HStack(alignment: .center) {
            if let title {
                Text(title)
                    .font(.fox(.largeTitle, .heavy))
                    .foregroundStyle(Color.foxInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength: 12)
            Button(action: onParents) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.foxQuiet)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("tab.parents"))
        }
        .padding(.leading, 20)
        .padding(.trailing, 12)
        .padding(.top, 6)
    }
}
