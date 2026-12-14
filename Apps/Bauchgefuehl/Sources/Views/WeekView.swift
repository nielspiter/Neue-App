import SwiftUI
import PhotoCore

/// Reiter „Woche“: Zeitleiste 4–42 oben, darunter die gewählte Woche (Baby, Du, Tipp, Meilenstein). Blätterbar.
struct WeekView: View {
    @Environment(\.theme) private var theme
    @AppStorage(Pregnancy.dueKey) private var dueRaw: Double = 0
    @State private var selected: Int?

    private var current: Int {
        dueRaw > 0 ? Pregnancy.progress(due: Date(timeIntervalSince1970: dueRaw)).week : 12
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                timeline
                TabView(selection: Binding(get: { selected ?? max(current, WeekInfo.first) }, set: { selected = $0 })) {
                    ForEach(WeekInfo.all) { info in
                        ScrollView { WeekPage(info: info, isCurrent: info.week == current).padding(20).padding(.bottom, 90) }
                            .tag(info.week)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            .screenBackground()
            .navigationTitle(T("tab.week"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var timeline: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(WeekInfo.first...WeekInfo.last, id: \.self) { week in
                        let isSel = week == (selected ?? max(current, WeekInfo.first))
                        Button { withAnimation { selected = week } } label: {
                            VStack(spacing: 2) {
                                Text("\(week)").font(theme.font(.headline, weight: .bold))
                                Circle()
                                    .fill(WeekInfo.milestone(for: week) != nil ? theme.accentSecondary : .clear)
                                    .frame(width: 6, height: 6)
                            }
                            .frame(width: 44, height: 54)
                            .foregroundStyle(isSel ? theme.onAccent : (week < current ? theme.accent : Color.primary))
                            .background(isSel ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(week == current ? 0.18 : 0.07)),
                                        in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .id(week)
                        .accessibilityLabel(T("week.a11y", week))
                        .accessibilityAddTraits(isSel ? .isSelected : [])
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
            .scrollIndicators(.hidden)
            .onAppear { proxy.scrollTo(max(current, WeekInfo.first), anchor: .center) }
            .onChange(of: selected) { _, week in
                if let week { withAnimation { proxy.scrollTo(week, anchor: .center) } }
            }
        }
    }
}

/// Eine Wochenseite (auch auf „Heute“ in Kurzform).
struct WeekPage: View {
    @Environment(\.theme) private var theme
    let info: WeekInfo
    var isCurrent = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("week.title", info.week)).font(theme.heading(.largeTitle))
                if isCurrent {
                    Text(T("week.now")).font(theme.font(.caption, weight: .bold))
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .foregroundStyle(theme.onAccent)
                        .background(theme.accent, in: Capsule())
                }
                Spacer()
                Text(T("home.trimester.short", Pregnancy.trimester(week: info.week)))
                    .font(theme.font(.subheadline)).foregroundStyle(.secondary)
            }
            SizeCard(info: info)
            Card {
                VStack(alignment: .leading, spacing: 8) {
                    Label(T("week.baby"), systemImage: "heart.fill").font(theme.font(.headline)).foregroundStyle(theme.accent)
                    Text(info.baby).font(theme.font(.body))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Card {
                VStack(alignment: .leading, spacing: 8) {
                    Label(T("week.you"), systemImage: "person.fill").font(theme.font(.headline)).foregroundStyle(theme.accent)
                    Text(info.you).font(theme.font(.body))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Card {
                VStack(alignment: .leading, spacing: 8) {
                    Label(T("week.tip"), systemImage: "lightbulb.fill").font(theme.font(.headline)).foregroundStyle(theme.accentSecondary)
                    Text(info.tip).font(theme.font(.body))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            if let milestone = WeekInfo.milestone(for: info.week) {
                Label(milestone, systemImage: "flag.fill")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(theme.accentSecondary.opacity(0.18), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            Text(T("week.source")).font(theme.font(.caption)).foregroundStyle(.secondary)
        }
    }
}

/// Größenvergleich: eigener Kreis, der mit der Woche wächst (keine Obst-Bilder des Leitbilds).
struct SizeCard: View {
    @Environment(\.theme) private var theme
    let info: WeekInfo

    var body: some View {
        Card {
            HStack(spacing: 16) {
                ZStack {
                    Circle().fill(theme.accentSecondary.opacity(0.18)).frame(width: 84, height: 84)
                    Circle().fill(theme.gradient)
                        .frame(width: 18 + 60 * CGFloat(info.week - WeekInfo.first) / CGFloat(WeekInfo.last - WeekInfo.first),
                               height: 18 + 60 * CGFloat(info.week - WeekInfo.first) / CGFloat(WeekInfo.last - WeekInfo.first))
                }
                .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("size.like")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    Text(info.size).font(theme.heading(.title3))
                    Text(info.measures).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
