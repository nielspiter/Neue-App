import SwiftUI
import SwiftData
import PhotoCore

/// Wohin es von „Heute“ aus geht.
enum HomeRoute: Hashable {
    case week, urgent
    /// Eine andere Woche als heute, auf der Zeitleiste gewählt.
    case chosenWeek(Int)
    case tool(Tool)
}

/// Heute: der Bauch der Woche, nächster Termin, Warnzeichen und die eine Frage („Darf ich das essen?“).
/// Antippen des Bauchs öffnet die Woche; alles Weitere liegt in den anderen Reitern.
struct HomeView: View {
    @Query(sort: \Appointment.date) private var appointments: [Appointment]
    @Query(sort: \Contraction.start, order: .reverse) private var contractions: [Contraction]
    @AppStorage(Pregnancy.dueDayKey) private var dueDay = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Environment(DayClock.self) private var day
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var path = ScreenshotSupport.homePath
    @State private var editsDue = false
    @State private var asksEnd = false

    let onScan: () -> Void
    let onOpenCheck: (FoodCheck) -> Void

    private var due: Date? { CalendarDay.date(dueDay) }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        // Außen gemessen: So ist die Höhe schon um die Menüleiste kleiner.
        GeometryReader { proxy in
            NavigationStack(path: $path) {
                ScrollView {
                    if isLarge {
                        largePage(top: proxy.safeAreaInsets.top)
                    } else {
                        chosenPage(size: proxy.size, top: proxy.safeAreaInsets.top)
                    }
                }
                .scrollIndicators(.hidden)
                .clearTop()
                .ignoresSafeArea(edges: .top)
                .background(Pass.background.ignoresSafeArea())
                .toolbar(.hidden, for: .navigationBar)
                .navigationTitle(T("tab.home"))
                .navigationDestination(for: HomeRoute.self) { destination($0) }
            }
        }
        .sheet(isPresented: $editsDue) { DueDateSheet() }
        .sheet(isPresented: $asksEnd) { EndPregnancySheet() }
    }

    @ViewBuilder
    private func destination(_ route: HomeRoute) -> some View {
        switch route {
        case .week: WeekView()
        case .chosenWeek(let week): WeekView(start: week)
        case .urgent: UrgentView()
        case .tool(let tool): ToolDestination(tool: tool, onScan: onScan, onOpenCheck: onOpenCheck)
        }
    }

    private var progress: (week: Int, day: Int)? {
        due.map { date in
            let found = Pregnancy.progress(due: date, now: day.now)
            return (week: found.week, day: found.day)
        }
    }

    private var girth: CGFloat { progress.map { Growing.share(week: $0.week, day: $0.day) } ?? 0 }
    /// Vor Woche 4 gibt es noch nichts zu vergleichen.
    private var comparison: String? {
        guard let progress, progress.week >= WeekInfo.first else { return nil }
        return WeekInfo.info(for: progress.week).headline
    }

    private var fruit: String? {
        guard let progress, progress.week >= WeekInfo.first else { return nil }
        return WeekInfo.info(for: progress.week).sizeKey
    }

    // MARK: Übliche Schrift

    /// Zeilen und Knopf unter dem Bild.
    private static let below: CGFloat = 180

    /// Neue Gestaltung nur in Testversionen und mit eingetragenem Termin; sonst der bisherige Aufbau.
    @ViewBuilder
    private func chosenPage(size: CGSize, top: CGFloat) -> some View {
        if LookVariant.shown(lookRaw) == .bold, let due {
            if isEarly(due, at: max(day.now, .now)) {
                // Nach einer Stunde gilt der Hinweis nicht mehr; darum jede Minute neu geprüft.
                TimelineView(.everyMinute) { _ in
                    let now: Date = max(day.now, .now)
                    if isEarly(due, at: now) {
                        earlyPage(due, size: size, top: top, now: now)
                    } else {
                        page(size: size, top: top, timeline: due)
                    }
                }
            } else {
                page(size: size, top: top, timeline: due)
            }
        } else {
            page(size: size, top: top)
        }
    }

    private func isEarly(_ due: Date, at now: Date) -> Bool {
        FruehHinweis.applies(contractions, week: Pregnancy.progress(due: due, now: now).week, now: now)
    }

    private func earlyPage(_ due: Date, size: CGSize, top: CGFloat, now: Date) -> some View {
        FrueheWehenView(width: size.width, height: size.height, top: top, due: due, now: now, contractions: contractions,
                        onOpenTimer: { path.append(HomeRoute.tool(.contractions)) }) {
            PassRule()
            urgentLink
            PassRule()
            Button(action: onScan) { PassRow(title: T("home.scan.title"), minHeight: 46) }.buttonStyle(.plain)
            PassRule()
            appointmentLink
            PassRule()
            NavigationLink(value: HomeRoute.week) { PassRow(title: T("week.title", Pregnancy.progress(due: due, now: now).week), minHeight: 46) }
                .buttonStyle(.plain)
            PassRule()
        }
    }

    private func timelinePicture(_ due: Date, width: CGFloat, height: CGFloat, top: CGFloat) -> some View {
        BauchzeitBild(width: width, height: height, top: top, due: due, now: day.now,
                      onOpenWeek: { week in path.append(week.map { HomeRoute.chosenWeek($0) } ?? HomeRoute.week) },
                      onEditDue: { editsDue = true },
                      onOpenCare: { path.append(HomeRoute.tool(.care)) })
    }

    /// - Parameter timeline: Termin, wenn der Bauch als Zeitleiste steht.
    private func page(size: CGSize, top: CGFloat, timeline: Date? = nil) -> some View {
        let asks = due.map { Pregnancy.asksHowToContinue(due: $0, now: day.now) } ?? false
        let room: CGFloat = size.height + top - Self.below
        let height: CGFloat = min(max(room, 400), 700)
        return VStack(alignment: .leading, spacing: 0) {
            if let timeline {
                timelinePicture(timeline, width: size.width, height: height, top: top)
                PassRule().padding(.horizontal, Pass.side)
            } else {
                picture(width: size.width, height: height, top: top)
            }
            VStack(alignment: .leading, spacing: 0) {
                if asks {
                    continueHint.padding(.top, 14)
                    PassRule()
                }
                if showsAppointment {
                    appointmentLink
                    PassRule()
                }
                urgentLink
                scanButton.padding(.top, 12)
            }
            .padding(.horizontal, Pass.side)
            .padding(.bottom, 10)
        }
    }

    private func picture(width: CGFloat, height: CGFloat, top: CGFloat) -> some View {
        let unit: CGFloat = height * 430 / 590 / 100
        let unitX: CGFloat = 4.3 * width / 393
        let apexY: CGFloat = height * 180 / 590 + (62 + 3 * girth) * unit
        let isEarly: Bool = (progress?.week ?? 0) < 39
        return ZStack(alignment: .topLeading) {
            Button { path.append(HomeRoute.week) } label: {
                BellyPicture(girth: girth, apexY: apexY, unit: unit, unitX: unitX, fruit: fruit, showsWeek40: due != nil && isEarly)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("tab.week"))
            if due != nil, isEarly {
                Text(T("week.title", 40)).font(Pass.caption).foregroundStyle(Pass.mute)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    .padding(.trailing, Pass.side).padding(.bottom, 10)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 0) {
                if let due, let progress {
                    dateBlock(due, progress: progress)
                    // Auf dem kleinsten iPhone höher, sonst liefe die Linie von Woche 40 durch die Schrift.
                    if let comparison { comparisonLink(comparison).padding(.top, height < 480 ? 8 : 30) }
                } else {
                    noDue
                }
            }
            .padding(.leading, width * 200 / 393)
            .padding(.trailing, Pass.side)
            .padding(.top, top + 2)
        }
        .frame(width: width, height: height)
        .clipped()
    }

    private func dateBlock(_ due: Date, progress: (week: Int, day: Int)) -> some View {
        Button { editsDue = true } label: {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("tab.week")).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute)
                Text(verbatim: "\(progress.week)+\(progress.day)")
                    .font(Pass.number(72)).tracking(-3)
                    .foregroundStyle(Pass.ink)
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .padding(.vertical, -6)
                Text(Pregnancy.countdown(due, now: day.now)).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink)
                Text(dueLine(due)).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute).padding(.top, 2)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Pregnancy.label(week: progress.week, day: progress.day) + ", " + Pregnancy.countdown(due, now: day.now) + ", " + dueLine(due))
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(T("home.editdue"))
    }

    private func dueLine(_ due: Date) -> String {
        T("home.duedate", due.formatted(.dateTime.day().month(.wide).locale(AppLanguage.locale).gregorian))
    }

    private func comparisonLink(_ text: String) -> some View {
        Button { path.append(HomeRoute.week) } label: {
            Text(text)
                .font(Pass.head(20, relativeTo: .title3)).foregroundStyle(Pass.ink)
                .multilineTextAlignment(.leading)
                .minimumScaleFactor(0.8)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 44, alignment: .topLeading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("home.week.hint"))
    }

    private var noDue: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("home.nodue.title")).font(Pass.head(26, relativeTo: .title)).foregroundStyle(Pass.ink)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Text(T("home.nodue.sub")).font(Pass.body(16)).foregroundStyle(Pass.mute)
            Button(T("home.nodue.button")) { editsDue = true }.buttonStyle(PassLinkStyle())
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 6)
    }

    // MARK: Größte Schriften: der Bauch klein daneben, Knopf und Warnzeichen vor allem anderen

    private func largePage(top: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            largeHeader(top: top)
            VStack(alignment: .leading, spacing: 0) {
                scanButton.padding(.top, 14)
                urgentLink.padding(.top, 8)
                PassRule()
                if showsAppointment {
                    appointmentLink
                    PassRule()
                }
                if let due, Pregnancy.asksHowToContinue(due: due, now: day.now) {
                    continueHint.padding(.vertical, 14)
                    PassRule()
                }
                if let due {
                    if let comparison {
                        NavigationLink(value: HomeRoute.week) { PassRow(title: comparison) }.buttonStyle(.plain)
                        PassRule()
                    }
                    Button { editsDue = true } label: { PassRow(title: dueLine(due)) }.buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Pass.side)
            .padding(.bottom, 32)
        }
    }

    @ViewBuilder
    private func largeHeader(top: CGFloat) -> some View {
        if let due, let progress {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("tab.week")).font(Pass.capped(17, upTo: .accessibilityMedium)).foregroundStyle(Pass.mute)
                Text(verbatim: "\(progress.week)+\(progress.day)")
                    .font(Pass.number(80)).tracking(-3).foregroundStyle(Pass.ink)
                    .lineLimit(1).minimumScaleFactor(0.4)
                    .accessibilityLabel(Pregnancy.label(week: progress.week, day: progress.day))
                Text(Pregnancy.countdown(due, now: day.now)).font(Pass.head(26, relativeTo: .title2)).foregroundStyle(Pass.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 140).padding(.trailing, Pass.side)
            .padding(.top, top + 2).padding(.bottom, 116)
            .background {
                GeometryReader { box in
                    BellyPicture(girth: girth, apexY: box.size.height - 72, unit: 2.26, fruit: fruit)
                }
                .clipped()
            }
        } else {
            noDue.padding(.horizontal, Pass.side).padding(.top, top + 12)
        }
    }

    // MARK: Zeilen

    private var scanButton: some View {
        Button(action: onScan) { Label(T("home.scan.title"), systemImage: "camera") }
            .buttonStyle(PassButtonStyle(height: 54))
    }

    private var urgentLink: some View {
        NavigationLink(value: HomeRoute.urgent) { PassRow(title: T("urgent.title"), isBold: true, minHeight: 46) }
            .buttonStyle(.plain)
    }

    private var next: Appointment? { appointments.first { $0.date >= max(day.now, .now) } }
    /// Solange der Geburtstermin fehlt, steht oben schon „Termin eintragen“; Arzttermine liegen unter „Werkzeuge“.
    private var showsAppointment: Bool { due != nil || next != nil }

    private var appointmentLink: some View {
        let next = self.next
        return NavigationLink(value: HomeRoute.tool(.appointments)) {
            PassRow(title: next?.title ?? T("home.next.none"),
                    detail: next.map { $0.date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute().locale(AppLanguage.locale).gregorian) } ?? "",
                    value: next.map { AppointmentText.days(until: $0.date, now: day.now) } ?? "")
        }
        .buttonStyle(.plain)
    }

    private var continueHint: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("home.after.title")).font(Pass.head(17, relativeTo: .headline)).foregroundStyle(Pass.ink)
            Text(T("home.after.body")).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute)
            Button(T("home.after.button")) { asksEnd = true }.buttonStyle(PassLinkStyle())
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
