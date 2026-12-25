import SwiftUI
import PhotoCore

/// Start „Wochenblatt“ (SOLL.md V1, V2; Verabredet-D2): Pläne der kommenden Tage nach Tag. Der nächste steht groß mit Ortsbild,
/// die anderen als Zeilen mit Uhrzeit, Stand in Worten und kleinem Bild. Dass alle Personen Beispiele sind, steht fest über
/// der Menüleiste (`PreviewStrip`).
struct WeekView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav

    private var now: Date { nav.now }
    private var plus: Bool { core.purchases.hasAccess }
    private var city: City { Cities.city(dating.me.cityID) }

    private struct DayGroup: Identifiable {
        let day: Date
        let plans: [DatePlan]
        var id: Date { day }
    }

    private var days: [DayGroup] {
        let cal = Calendar.current
        let grouped = Dictionary(grouping: dating.weekPlans(now: now, cityID: city.id)) { cal.startOfDay(for: $0.start) }
        return grouped.keys.sorted().map { DayGroup(day: $0, plans: grouped[$0] ?? []) }
    }

    private var filterHidesAll: Bool {
        !dating.weekPlans(now: now, cityID: city.id).contains { $0.status == .open }
            && dating.weekPlans(now: now, cityID: city.id, filtered: false).contains { $0.status == .open }
    }

    var body: some View {
        @Bindable var nav = nav
        let days = self.days
        NavigationStack(path: $nav.weekPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    if dating.recoveredFromDamage { DamageNotice().padding(.top, 14) }
                    PausedBanner()
                    if days.isEmpty {
                        empty(besideAgreed: false)
                    } else {
                        let lead = days.first?.plans.first?.id
                        ForEach(days) { entry in
                            dayBlock(entry.day, entry.plans, lead: lead)
                        }
                        // Die eigene Verabredung bleibt immer stehen; passt sonst kein Plan zum Filter, steht das hier.
                        if filterHidesAll { empty(besideAgreed: true) }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .clearStatusBar()
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                PlanDetailView(planID: id)
            }
        }
        .sheet(isPresented: $nav.showFilter) {
            FilterView()
                .environment(dating)
                .environment(nav)
        }
    }

    private var header: some View {
        let left = dating.applicationsLeft(plus: plus, now: now)
        let active = dating.filter.activeCount(cityID: city.id)
        return VStack(alignment: .leading, spacing: 0) {
            BrandBar {
                Button { nav.showFilter = true } label: {
                    Label(active > 0 ? T("filter.active", active) : T("filter.title"), systemImage: "line.3.horizontal.decrease")
                        .font(Typo.text(15, .semibold, .subheadline))
                        .lineLimit(1).fixedSize()
                        .foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("filterButton")
            }
            Text(T("week.title")).font(Typo.head(34, .largeTitle)).foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 4)
            Text("\(city.name) · \(T("stamp.a11y", left))")
                .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(left == 0 ? Palette.warn : Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 3)
        }
    }

    /// Leer aus zwei Gründen, mit je einem passenden Weg: Der Filter lässt nichts übrig, oder es gibt keine Pläne.
    @ViewBuilder
    private func empty(besideAgreed: Bool) -> some View {
        let hidden = dating.hiddenByFilter(now: now, cityID: city.id)
        VStack(alignment: .leading, spacing: 12) {
            if hidden == 0 {
                MoodPicture(motif: .cafe, light: .dusk).padding(.bottom, 8)
                Text(T("week.empty.title", city.name)).font(Typo.head(24, .title2)).foregroundStyle(Palette.ink)
                Text(T("week.empty.body")).font(Typo.body).foregroundStyle(Palette.sub)
                Button(T("week.empty.action")) { nav.showPropose = true }.buttonStyle(.block)
            } else {
                Text(T(besideAgreed ? "filter.empty.other" : "filter.empty.title")).font(Typo.head(24, .title2)).foregroundStyle(Palette.ink)
                Text(T("filter.empty.body", hidden)).font(Typo.body).foregroundStyle(Palette.sub)
                Button(T("filter.reset")) { dating.setFilter(PlanFilter()) }.buttonStyle(.block)
                Button(T("filter.change")) { nav.showFilter = true }.buttonStyle(.blockOutline)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 28)
    }

    /// Der nächste Plan der Woche steht groß, alle weiteren klein mit Bild rechts.
    private func dayBlock(_ day: Date, _ list: [DatePlan], lead: UUID?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(day.longDay).font(Typo.text(14, .semibold, .subheadline)).foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 20)
            ForEach(list) { plan in
                NavigationLink(value: plan.id) {
                    if plan.id == lead { LeadPlan(plan: plan) } else { PlanRow(plan: plan) }
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Der nächste Plan, wie der Aufmacher einer Zeitung: Ortsbild mit Uhrzeit, darunter Titel, Person und Stand.
struct LeadPlan: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    let plan: DatePlan

    var body: some View {
        let state = dating.state(of: plan, now: nav.now)
        let colors = dating.colors(for: plan)
        VStack(alignment: .leading, spacing: 0) {
            PlanPicture(what: plan.what, start: plan.start, state: state, colors: colors)
            Text(plan.what).font(Typo.head(21, .title3)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
            Text(PlanText.line(plan, person: dating.person(plan.ownerID)))
                .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            StateLabel(state: state, colors: colors).padding(.top, 8)
        }
        .padding(.top, 10)
        .padding(.bottom, 6)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("plan.open.hint"))
    }
}

/// „Jonas, 36 · Neubau · 2 Std.“
enum PlanText {
    static func line(_ plan: DatePlan, person: Person?) -> String {
        [person?.nameAge, plan.district, Durations.text(plan.durationMinutes)].compactMap { $0 }.joined(separator: " · ")
    }
}

/// Eine Zeile im Wochenblatt: Uhrzeit, Aktivität, Person, Stand; rechts das Ortsbild. Bei sehr großer Schrift ohne Bild,
/// damit die Wörter ganz bleiben.
struct PlanRow: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    let plan: DatePlan

    var body: some View {
        let state = dating.state(of: plan, now: nav.now)
        let colors = dating.colors(for: plan)
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 0) {
                Text(plan.start.timeText).font(Typo.mono(26, .title2)).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
                Text(plan.what).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
                    .padding(.top, 4)
                Text(PlanText.line(plan, person: dating.person(plan.ownerID)))
                    .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    .padding(.top, 3)
                StateLabel(state: state, colors: colors).padding(.top, 8)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            if !typeSize.isAccessibilitySize {
                PlaceScene(motif: .of(plan.what), light: .of(plan.start), state: state, colors: colors)
                    .frame(width: 108, height: 108)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("plan.open.hint"))
    }
}

enum Durations {
    static let choices = [60, 90, 120, 180]

    static func text(_ minutes: Int) -> String {
        if minutes % 60 == 0 { return T("duration.hours", minutes / 60) }
        if minutes == 90 { return T("duration.ninety") }
        return T("duration.minutes", minutes)
    }
}
