import SwiftUI
import UIKit
import PhotoCore

/// Hauptbereich (SOLL.md P1): Woche · Anfragen · [Vorschlagen] · Treffen · Ich. Eigene Leiste, weil `TabShell` des Kerns mit dem
/// Mittelknopf die Kamera öffnet. Die Leiste steht unter dem Inhalt (nicht darüber), damit nie eine Zeile halb verdeckt ist; bei
/// offener Tastatur, in einem Plan und im Gespräch ist sie ausgeblendet.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @AppStorage(Prefs.circlesKey) private var circlesSeen = false
    @State private var keyboard = false
    @MainActor private static var didStart = false

    var body: some View {
        @Bindable var nav = nav
        VStack(spacing: 0) {
            Group {
                switch nav.tab {
                case .plans: WeekView()
                case .mine: RequestsView()
                case .meetings: MeetingsView()
                case .me: ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if !keyboard, !fillsScreen { TabBar() }
        }
        .paperBackground()
        .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in keyboard = true }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in keyboard = false }
        .fullScreenCover(isPresented: $nav.showPropose) {
            ProposeView()
                .environment(core)
                .environment(dating)
                .environment(nav)
        }
        .fullScreenCover(isPresented: $nav.showCircles, onDismiss: { circlesSeen = true }) {
            CirclesView()
                .environment(dating)
                .environment(nav)
        }
        .fullScreenCover(item: $nav.agreed) { moment in
            AgreedView(meetingID: moment.id)
                .environment(dating)
                .environment(nav)
        }
        .paywallCover($nav.showPlus)
        .reviewPrompt(core: core, isBusy: nav.showPropose || nav.showCircles || nav.agreed != nil)
        .onAppear(perform: start)
        // „Begrüßung neu starten“ zeigt die heutigen Werte (`OnboardingSync`).
        .onChange(of: OnboardingSync.values(me: dating.me, filter: dating.filter), initial: true) { _, values in
            OnboardingSync.save(values)
        }
    }

    /// Ein geöffneter Plan und ein Gespräch nehmen die ganze Seite ein: Ihr Knopf oder Feld steht ganz unten.
    private var fillsScreen: Bool {
        (nav.tab == .plans && nav.showsPlan) || (nav.tab == .meetings && !nav.meetPath.isEmpty)
    }

    private func start() {
        firstStart()
        // Einmal, beim ersten Blick auf die Woche.
        if !UserDefaults.standard.bool(forKey: Prefs.circlesKey), nav.tab == .plans { nav.showCircles = true }
    }

    /// Nur einmal je Start: Ein Sprachwechsel zeichnet die App neu und darf nichts zurücksetzen.
    private func firstStart() {
        guard !Self.didStart else { return }
        Self.didStart = true
        #if DEBUG
        startForScreenshots()
        #endif
        if core.wantsImmediateScan { nav.tab = .me }
    }

    #if DEBUG
    /// Startargumente der Bildschirmfotos (`screenshots.txt`), nur in der Entwickler-Fassung. Jeder Aufruf ersetzt, was vorher da war.
    private func startForScreenshots() {
        let defaults = UserDefaults.standard
        let empty = defaults.bool(forKey: "shotEmpty"), noMatch = defaults.bool(forKey: "shotNoMatch")
        if defaults.bool(forKey: "seedDemo") || empty {
            let now = SampleContent.screenshotNow
            nav.clock = { now }
            nav.tick()
            if empty {
                dating.deleteAll(now: now)
            } else {
                dating.seedForScreenshots(now: now, withMeeting: !noMatch && !defaults.bool(forKey: "shotNoMeeting"),
                                          withApplication: defaults.bool(forKey: "shotApplied"))
            }
            // `-shotMeetingDay YES`: derselbe Stand am Tag des Treffens, 79 Minuten vorher (Samstag, 9:41).
            if defaults.bool(forKey: "shotMeetingDay"), let meeting = dating.visibleMeetings(now: now).first {
                let later = meeting.start.addingTimeInterval(-79 * 60)
                nav.clock = { later }
                nav.tick()
            }
            defaults.set(true, forKey: Prefs.rulesKey)
            circlesSeen = true
        }
        if defaults.bool(forKey: "shotPhotos") {
            var me = dating.me
            me.photoFiles = SampleContent.photoNames.compactMap { UIImage(named: $0)?.pngData() }.compactMap(PhotoStore.save)
            dating.saveProfile(me)
        }
        // `-shotNoPlans YES`: niemand sonst hat einen Plan. Mit `-seedDemo YES` bleibt der eigene stehen, mit `-shotEmpty YES` nichts.
        if defaults.bool(forKey: "shotNoPlans") {
            for person in dating.people { dating.block(personID: person.id) }
        }
        // `-shotLater <Stunden>`: dieselbe Woche später, damit ein anderer Plan der nächste ist.
        let laterHours = defaults.integer(forKey: "shotLater")
        if laterHours > 0 {
            let later = nav.now.addingTimeInterval(TimeInterval(laterHours * 3_600))
            nav.clock = { later }
            nav.tick()
        }
        if defaults.bool(forKey: "shotWeekList") { nav.weekPath = [.all] }
        if defaults.bool(forKey: "shotFreeSlot") {
            for plan in dating.myPlans where plan.status == .open { dating.withdraw(planID: plan.id) }
        }
        // `-shotDeclined YES`: eine Anfrage an mich steht auf „abgesagt“ mit „Rückgängig“.
        if defaults.bool(forKey: "shotDeclined"),
           let first = dating.myPlans(now: nav.now).flatMap({ dating.incoming(for: $0.id) }).first(where: { $0.status == .pending }) {
            dating.decline(applicationID: first.id)
        }
        if noMatch { dating.setFilter(PlanFilter(minAge: 30, maxAge: 40, districts: ["Josefstadt"])) }
        if defaults.bool(forKey: "shotRules") { defaults.set(false, forKey: Prefs.rulesKey) }
        if let raw = defaults.string(forKey: "startTab"), let tab = AppNav.Tab(rawValue: raw) { nav.tab = tab }
        openPlanForScreenshots(defaults.string(forKey: "openPlan"))
        if defaults.bool(forKey: "shotChat"), let meeting = dating.visibleMeetings(now: nav.now).first {
            nav.tab = .meetings
            nav.meetPath = [meeting.id]
        }
        // `-shotCancelled YES`: Das nächste Treffen ist abgesagt.
        if defaults.bool(forKey: "shotCancelled"), let meeting = dating.visibleMeetings(now: nav.now).first {
            dating.cancel(meetingID: meeting.id, now: nav.now)
        }
        if defaults.bool(forKey: "shotAgreed"), let meeting = dating.visibleMeetings(now: nav.now).first {
            nav.agreed = AppNav.Agreed(id: meeting.id)
        }
        if defaults.bool(forKey: "showPaywall") { nav.showPlus = true }
        if defaults.bool(forKey: "shotCircles") { nav.showCircles = true }
        if defaults.bool(forKey: "showPropose") { nav.showPropose = true }
        if defaults.bool(forKey: "shotFilter") { nav.showFilter = true }
        if defaults.bool(forKey: "shotSettings") { nav.showSettings = true }
    }

    /// `free` öffnet den Plan von Sophie (wie im Entwurf), `night` den von Jonas am Abend, `applied` die eigene offene Anfrage
    /// (mit `-shotApplied YES`).
    private func openPlanForScreenshots(_ which: String?) {
        let plans = dating.weekPlans(now: nav.now, cityID: dating.me.cityID)
        switch which {
        case "free":
            if let plan = plans.first(where: { $0.ownerID == SampleContent.sophie }) { nav.open(planID: plan.id) }
        case "night":
            if let plan = plans.first(where: { $0.ownerID == SampleContent.jonas }) { nav.open(planID: plan.id) }
        case "applied":
            if let plan = plans.first(where: { dating.state(of: $0, now: nav.now) == .applied }) { nav.open(planID: plan.id) }
        default: break
        }
    }
    #endif
}

/// Untere Leiste mit fünf Plätzen, in der Mitte die Jade-Kapsel „Vorschlagen“.
struct TabBar: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav

    private static let iconHeight: CGFloat = 30

    var body: some View {
        HStack(spacing: 0) {
            tab(.plans, "tab.plans") { icon("calendar", $0) }
            tab(.mine, "tab.mine", badge: dating.waitingApplicationCount(now: nav.now)) { icon("tray", $0) }
            propose
            tab(.meetings, "tab.meetings") { DuoIcon(weight: $0 ? 2.2 : 1.7) }
            tab(.me, "tab.me") { icon("person", $0) }
        }
        .padding(.horizontal, 8)
        .padding(.top, 7)
        .padding(.bottom, 2)
        .frame(maxWidth: .infinity)
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Hair() }
    }

    private var propose: some View {
        Button {
            Haptics.tap()
            nav.showPropose = true
        } label: {
            VStack(spacing: 3) {
                Image(systemName: "plus").font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Palette.onAccent)
                    .frame(width: 52, height: Self.iconHeight)
                    .background(Palette.accent, in: Capsule())
                label("tab.propose", on: false).foregroundStyle(Palette.ink)
            }
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("tab.propose"))
        .accessibilityIdentifier("proposeButton")
        .accessibilityShowsLargeContentViewer { Label(T("tab.propose"), systemImage: "plus") }
    }

    private func icon(_ symbol: String, _ on: Bool) -> some View {
        Image(systemName: symbol).font(.system(size: 20, weight: on ? .semibold : .regular)).frame(width: 25, height: 25)
    }

    /// Wie bei Apples eigener Leiste wächst die Schrift hier nicht mit; langes Drücken zeigt sie groß.
    private func label(_ key: String, on: Bool) -> some View {
        Text(T(key)).font(Typo.inter(11, on ? .semibold : .medium)).lineLimit(1).minimumScaleFactor(0.7)
    }

    private func tab<Icon: View>(_ tab: AppNav.Tab, _ key: String, badge: Int = 0, @ViewBuilder icon: (Bool) -> Icon) -> some View {
        let on = nav.tab == tab
        return Button {
            // Noch ein Tipp auf den offenen Reiter führt an den Anfang (wie bei Apples Leiste).
            if on {
                nav.weekPath = []
                nav.meetPath = []
                nav.showSettings = false
            } else {
                Haptics.tick()
            }
            nav.tab = tab
        } label: {
            VStack(spacing: 3) {
                icon(on)
                    .overlay(alignment: .topTrailing) {
                        if badge > 0 { badgeMark(badge) }
                    }
                    // So hoch wie die Kapsel „Vorschlagen“: Alle fünf Beschriftungen stehen auf einer Linie.
                    .frame(height: Self.iconHeight)
                label(key, on: on)
            }
            .foregroundStyle(on ? Palette.accent : Palette.sub)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(badge > 0 ? P("tab.badge.a11y", badge, T(key)) : T(key))
        .accessibilityAddTraits(on ? .isSelected : [])
        .accessibilityShowsLargeContentViewer { Text(T(key)) }
    }

    private func badgeMark(_ count: Int) -> some View {
        Text("\(count)").font(Typo.inter(11, .semibold)).foregroundStyle(Palette.onAccent)
            .padding(.horizontal, 5)
            .frame(minWidth: 17, minHeight: 17)
            .background(Palette.accent, in: Capsule())
            .background { Capsule().fill(Palette.paper).padding(-2) }
            .offset(x: 10, y: -5)
    }
}

/// Erklärt einmal, was die zwei Kreise bedeuten, mit den echten Kreisen. Sagt zugleich, dass alle Personen Beispiele sind und
/// noch nichts jemanden erreicht. Danach jederzeit über die Marke „Beispiele“ in der Woche.
struct CirclesView: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.dismiss) private var dismiss

    /// Je eine Person aus der eigenen Stadt für die drei Stände.
    private var people: [Person] {
        let order = dating.me.cityID == Cities.berlin.id ? [SampleContent.tarek, SampleContent.lena, SampleContent.paula]
            : [SampleContent.jonas, SampleContent.sophie, SampleContent.mara]
        return order.compactMap { dating.person($0) }
    }

    var body: some View {
        let people = self.people
        VStack(spacing: 0) {
            SheetTop { dismiss() }
            FootPage {
                Txt(T("circles.title"), .first)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 8)
                Txt(T("circles.lead")).padding(.top, 12).padding(.bottom, 14)
                if people.count == 3 {
                    row(people[0], .free, T("circles.free"), T("circles.free.body"))
                    Hair()
                    row(people[1], .applied, T("circles.applied"), T("circles.applied.body", people[1].firstName))
                    Hair()
                    row(people[2], .agreed, T("circles.agreed"), T("circles.agreed.body"))
                }
                Txt(T("week.samples") + ". " + T("circles.nobody"), .note, Palette.sub).padding(.top, 14)
            } foot: {
                Pill(T("circles.start", Cities.city(dating.me.cityID).name)) { dismiss() }
                    .accessibilityIdentifier("circlesDone")
            }
        }
        .paperBackground()
    }

    private func row(_ person: Person, _ state: PlanState, _ title: String, _ text: String) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 14))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 18))
        return layout {
            DuoCircles(left: .person(person), right: .me, state: state, size: 96, spoken: false)
                // Feste Spalte: Auch wenn die Kreise bei einer Zusage näher rücken, beginnt der Text an derselben Kante.
                .frame(width: DuoCircles.width(96, state: .free), alignment: .leading)
            VStack(alignment: .leading, spacing: 3) {
                Txt(title, .heading)
                Txt(text, .note, Palette.sub)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 16)
        .accessibilityElement(children: .combine)
    }
}
