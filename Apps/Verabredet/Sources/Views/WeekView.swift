import SwiftUI
import PhotoCore

/// Start „Wochenblatt“ (SOLL.md V1, V2): Pläne der kommenden sieben Tage nach Tag, Uhrzeit groß, Person klein;
/// oben rechts der Kontingent-Stempel „noch n Bewerbungen“.
struct WeekView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav

    private var now: Date { .now }
    private var plus: Bool { core.purchases.hasAccess }
    private var city: City { Cities.city(dating.me.cityID) }
    private var plans: [DatePlan] { dating.weekPlans(now: now, cityID: city.id) }

    private struct DayGroup: Identifiable {
        let day: Date
        let plans: [DatePlan]
        var id: Date { day }
    }

    private var days: [DayGroup] {
        let cal = Calendar.current
        let start = cal.startOfDay(for: now)
        let all = plans
        return (0..<7).compactMap { offset -> DayGroup? in
            guard let day = cal.date(byAdding: .day, value: offset, to: start) else { return nil }
            let list = all.filter { cal.isDate($0.start, inSameDayAs: day) }
            return list.isEmpty ? nil : DayGroup(day: day, plans: list)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    PausedBanner()
                    DoubleRule().padding(.top, 8)
                    HStack {
                        Text(T("week.filter", city.name)).font(Typo.text(13, .semibold, .footnote)).foregroundStyle(Palette.ink)
                        Spacer()
                        Text(T("week.count", plans.count)).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
                    }
                    .padding(.vertical, 8)
                    Hair()
                    if days.isEmpty {
                        empty
                    } else {
                        ForEach(days) { entry in
                            dayBlock(entry.day, entry.plans)
                            Hair()
                        }
                    }
                    Text(T("sample.note")).font(Typo.small).foregroundStyle(Palette.sub)
                        .padding(.top, 14)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                PlanDetailView(planID: id)
            }
        }
    }

    private var header: some View {
        let week = Quota.week(containing: now)
        let last = week.end.addingTimeInterval(-1)
        let left = dating.applicationsLeft(plus: plus, now: now)
        return HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Kicker(text: T("week.kicker", Quota.weekNumber(now), "\(week.start.dayNumber)–\(last.dayMonth)", city.name))
                Text(T("week.title")).font(Typo.head(40, .largeTitle)).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength: 0)
            Button {
                if left == 0 && !plus { core.isPaywallPresented = true }
            } label: {
                Stamp(top: T("stamp.left"), big: "\(left)", bottom: T("stamp.applications"),
                      color: left == 0 ? Palette.warn : Palette.ink)
                    .fixedSize()
                    .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("stamp.a11y", left))
        }
        .padding(.top, 12)
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("week.empty.title", city.name)).font(Typo.head(24)).foregroundStyle(Palette.ink)
            Text(T("week.empty.body")).font(Typo.body).foregroundStyle(Palette.sub)
            Button(T("week.empty.action")) { nav.showPropose = true }.buttonStyle(.block)
        }
        .padding(.vertical, 24)
    }

    private func dayBlock(_ day: Date, _ list: [DatePlan]) -> some View {
        let applied = list.contains { dating.myApplication(for: $0.id) != nil }
        return HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 0) {
                Group {
                    if applied {
                        Text(day.weekdayShort).font(Typo.head(24)).foregroundStyle(Palette.onMarker)
                            .padding(.horizontal, 2).background(Palette.marker, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    } else {
                        Text(day.weekdayShort).font(Typo.head(24)).foregroundStyle(Palette.ink)
                    }
                }
                Text(day.dayNumber).font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.sub)
            }
            .frame(width: 44, alignment: .leading)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(day.longDay)
            .accessibilityAddTraits(.isHeader)

            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(list.enumerated()), id: \.element.id) { index, plan in
                    if index > 0 { Hair() }
                    NavigationLink(value: plan.id) {
                        PlanRow(plan: plan)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.vertical, 10)
    }
}

/// Eine Zeile im Wochenblatt: Uhrzeit groß in Festbreite, Titel, Stadtteil und Dauer, Person klein darunter.
struct PlanRow: View {
    @Environment(ActiveDatingService.self) private var dating
    let plan: DatePlan

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(plan.start.timeText).font(Typo.mono(22, .title2)).foregroundStyle(Palette.ink)
                .fixedSize()
            VStack(alignment: .leading, spacing: 5) {
                Text(plan.what).font(Typo.text(17, .bold, .headline)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 4) {
                    Image(systemName: "mappin").font(.system(size: 12)).accessibilityHidden(true)
                    Text("\(plan.district) · \(Durations.text(plan.durationMinutes))")
                }
                .font(Typo.text(13, .regular, .footnote))
                .foregroundStyle(Palette.sub)
                HStack {
                    if let person = dating.person(plan.ownerID) { PersonLine(person: person) }
                    Spacer(minLength: 4)
                    if let mine = dating.myApplication(for: plan.id) {
                        Label(T(mine.status == .pending ? "plan.applied" : "plan.answered"), systemImage: "checkmark")
                            .font(Typo.text(13, .bold, .footnote))
                            .foregroundStyle(Palette.accent)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("plan.open.hint"))
    }
}

enum Durations {
    static func text(_ minutes: Int) -> String {
        if minutes % 60 == 0 { return T("duration.hours", minutes / 60) }
        if minutes == 90 { return T("duration.ninety") }
        return T("duration.minutes", minutes)
    }
}
