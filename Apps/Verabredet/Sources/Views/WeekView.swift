import SwiftUI
import PhotoCore

/// Start „Wochenblatt“ (SOLL.md V1, V2; Verabredet-D2): Pläne der kommenden Tage nach Tag, links die Uhrzeit, rechts zwei
/// Kreise mit dem Stand. Oben steht unübersehbar, dass alle Personen Beispiele sind.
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
                        empty
                    } else {
                        StateLegend().padding(.top, 16)
                        ForEach(days) { entry in
                            dayBlock(entry.day, entry.plans)
                        }
                        // Die eigene Verabredung bleibt immer stehen; passt sonst kein Plan zum Filter, steht das hier.
                        if filterHidesAll { empty }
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
        let last = Calendar.current.date(byAdding: .day, value: 7, to: now) ?? now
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
                .padding(.top, 14)
            Text("\(city.name) · \(Dates.range(from: now, to: last))")
                .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                .padding(.top, 4)
            Text(T("stamp.a11y", left))
                .font(Typo.text(15, .medium, .subheadline)).foregroundStyle(left == 0 ? Palette.warn : Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
            NoteLine(text: T("sample.note")).padding(.top, 10)
        }
    }

    /// Leer aus zwei Gründen, mit je einem passenden Weg: Der Filter lässt nichts übrig, oder es gibt keine Pläne.
    @ViewBuilder
    private var empty: some View {
        let unfiltered = dating.weekPlans(now: now, cityID: city.id, filtered: false)
        VStack(alignment: .leading, spacing: 12) {
            if unfiltered.isEmpty {
                Text(T("week.empty.title", city.name)).font(Typo.head(24, .title2)).foregroundStyle(Palette.ink)
                Text(T("week.empty.body")).font(Typo.body).foregroundStyle(Palette.sub)
                Button(T("week.empty.action")) { nav.showPropose = true }.buttonStyle(.block)
            } else {
                Text(T("filter.empty.title")).font(Typo.head(24, .title2)).foregroundStyle(Palette.ink)
                Text(T("filter.empty.body", unfiltered.count)).font(Typo.body).foregroundStyle(Palette.sub)
                Button(T("filter.reset")) { dating.setFilter(PlanFilter()) }.buttonStyle(.block)
                Button(T("filter.change")) { nav.showFilter = true }.buttonStyle(.blockOutline)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 32)
    }

    private func dayBlock(_ day: Date, _ list: [DatePlan]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionLine(text: day.longDay).padding(.top, 22)
            ForEach(list) { plan in
                NavigationLink(value: plan.id) {
                    PlanRow(plan: plan)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Eine Zeile im Wochenblatt: Uhrzeit in fester Spalte, Aktivität, Stadtteil, Person; rechts die zwei Kreise.
/// Bei sehr großer Schrift stehen Uhrzeit und Kreise über dem Text.
struct PlanRow: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    let plan: DatePlan

    var body: some View {
        let state = dating.state(of: plan, now: nav.now)
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .center) {
                        time
                        Spacer(minLength: 8)
                        StateDots(state: state)
                    }
                    details
                }
            } else {
                HStack(alignment: .top, spacing: 12) {
                    time.frame(width: 74, alignment: .leading)
                    details
                    StateDots(state: state).padding(.top, 2)
                }
            }
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("plan.open.hint"))
    }

    private var time: some View {
        Text(plan.start.timeText).font(Typo.mono(26, .title2)).foregroundStyle(Palette.ink)
            .lineLimit(1).minimumScaleFactor(0.7)
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(plan.what).font(Typo.text(18, .medium, .headline)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Text("\(plan.district) · \(Durations.text(plan.durationMinutes))")
                .font(Typo.text(15, .regular, .subheadline))
                .foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
            if let person = dating.person(plan.ownerID) {
                PersonLine(person: person).padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
