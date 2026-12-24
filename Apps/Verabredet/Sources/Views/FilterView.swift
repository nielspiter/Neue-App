import SwiftUI
import PhotoCore

/// Filter des Wochenblatts: wen, Alter, Stadtteil, Absicht. Jede Änderung wirkt sofort; der Knopf nennt die Zahl der Treffer.
struct FilterView: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    private var city: City { Cities.city(dating.me.cityID) }

    var body: some View {
        let filter = dating.filter
        let hits = dating.weekPlans(now: nav.now, cityID: city.id).count
        VStack(spacing: 0) {
            HStack {
                Text(T("filter.title")).font(Typo.head(28, .title)).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 12)
                if filter != PlanFilter() {
                    Button(T("filter.reset")) { dating.setFilter(PlanFilter()) }
                        .buttonStyle(.plain)
                        .font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    section(T("q.seeking.title")) {
                        row {
                            ForEach(Seeking.allCases) { value in
                                SegmentCell(title: T(value.titleKey), selected: filter.seeking == value) { change { $0.seeking = value } }
                            }
                        }
                    }
                    section(T("filter.age")) {
                        row {
                            agePicker(T("filter.age.from"), value: filter.minAge, range: PlanFilter.ages.lowerBound...filter.maxAge) { age in
                                change { $0.minAge = age }
                            }
                            agePicker(T("filter.age.to"), value: filter.maxAge, range: filter.minAge...PlanFilter.ages.upperBound) { age in
                                change { $0.maxAge = age }
                            }
                        }
                    }
                    section(T("me.intent")) {
                        row {
                            SegmentCell(title: T("filter.any"), selected: filter.intent == nil) { change { $0.intent = nil } }
                            ForEach(Intent.allCases) { value in
                                SegmentCell(title: T(value.titleKey), selected: filter.intent == value) { change { $0.intent = value } }
                            }
                        }
                    }
                    section(T("propose.district.kicker", city.name)) {
                        FlowLayout(spacing: 8) {
                            WordChip(title: T("filter.any"), selected: filter.districts(in: city.id).isEmpty) {
                                change { f in f.districts.removeAll { city.districts.contains($0) } }
                            }
                            ForEach(city.districts, id: \.self) { name in
                                WordChip(title: name, selected: filter.districts.contains(name)) {
                                    change { f in
                                        if f.districts.contains(name) { f.districts.removeAll { $0 == name } } else { f.districts.append(name) }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 20)
            }
            Button(T("filter.show", hits)) { dismiss() }
                .buttonStyle(.block)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
        }
        .paperBackground()
    }

    private func change(_ edit: (inout PlanFilter) -> Void) {
        var filter = dating.filter
        edit(&filter)
        dating.setFilter(filter)
        Haptics.tick()
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }

    /// Nebeneinander; bei sehr großer Schrift untereinander.
    private func row<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        return layout { content() }
    }

    private func agePicker(_ title: String, value: Int, range: ClosedRange<Int>, set: @escaping (Int) -> Void) -> some View {
        HStack {
            Text(title).font(Typo.body).foregroundStyle(Palette.ink)
            Spacer(minLength: 4)
            Picker(title, selection: Binding(get: { value }, set: set)) {
                ForEach(Array(range), id: \.self) { age in
                    Text(age == PlanFilter.ages.upperBound ? "\(age)+" : "\(age)").tag(age)
                }
            }
            .labelsHidden()
            .pickerStyle(.menu)
            .tint(Palette.accent)
        }
        .padding(.leading, 14)
        .frame(maxWidth: .infinity, minHeight: 48)
        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
    }
}
