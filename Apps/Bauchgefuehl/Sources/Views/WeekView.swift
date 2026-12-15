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
            .background(Pass.background.ignoresSafeArea())
            .navigationTitle(T("tab.week"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var timeline: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ForEach(WeekInfo.first...WeekInfo.last, id: \.self) { week in
                        let isSel = week == (selected ?? max(current, WeekInfo.first))
                        Button { withAnimation { selected = week } } label: {
                            VStack(spacing: 3) {
                                Text("\(week)").font(isSel ? Pass.head(18, relativeTo: .headline) : Pass.body(15, bold: true))
                                Rectangle()
                                    .fill(WeekInfo.milestone(for: week) != nil ? Pass.stamp : (week == current ? Pass.ink : .clear))
                                    .frame(width: 14, height: 3)
                            }
                            .frame(width: isSel ? 52 : 40, height: 46)
                            .foregroundStyle(isSel ? Color.white : (week <= current ? Pass.ink : Pass.mute))
                            .background(isSel ? Pass.stamp : Color.clear, in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .id(week)
                        .accessibilityLabel(T("week.a11y", week))
                        .accessibilityAddTraits(isSel ? .isSelected : [])
                    }
                }
                .padding(.horizontal, 12)
            }
            .overlay(alignment: .bottom) { PassRule() }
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
    @State private var part = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center) {
                PassCaption(T("week.title", info.week) + " · " + T("home.trimester.short", Pregnancy.trimester(week: info.week)))
                Spacer()
                if isCurrent { PassStamp(T("week.now")) }
            }
            Text(info.size.isEmpty ? T("week.title", info.week) : T("week.headline", info.size))
                .font(Pass.head(34, relativeTo: .largeTitle))
                .foregroundStyle(Pass.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 22) {
                partTab(T("week.baby"), 0)
                partTab(T("week.you"), 1)
                partTab(T("week.tip"), 2)
            }
            .accessibilityElement(children: .contain)
            PassRule(strong: false).padding(.top, -10)
            Text(part == 0 ? info.baby : (part == 1 ? info.you : info.tip))
                .font(Pass.body(16))
                .lineSpacing(4)
                .foregroundStyle(Pass.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            VStack(spacing: 0) {
                PassRule()
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        PassCaption(T("size.like"))
                        Text(info.size).font(Pass.body(16, bold: true)).foregroundStyle(Pass.ink)
                    }
                    Spacer(minLength: 12)
                    Text(info.measures).font(Pass.head(18, relativeTo: .headline)).foregroundStyle(Pass.ink).multilineTextAlignment(.trailing)
                }
                .padding(.vertical, 10)
                PassRule(strong: false)
            }
            if let milestone = WeekInfo.milestone(for: info.week) {
                NavigationLink { CarePlanView() } label: {
                    HStack(alignment: .top, spacing: 10) {
                        Rectangle().fill(Pass.stamp).frame(width: 4)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(milestone).font(Pass.body(15, bold: true)).foregroundStyle(Pass.ink)
                            Text(T("tool.care")).font(Pass.body(13, relativeTo: .footnote)).foregroundStyle(Pass.mute)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Pass.rule)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .buttonStyle(.plain)
            }
            Text(T("week.source")).font(Pass.body(12, relativeTo: .caption)).foregroundStyle(Pass.mute)
        }
    }

    private func partTab(_ title: String, _ tag: Int) -> some View {
        Button { part = tag } label: {
            Text(title)
                .font(Pass.body(15, bold: true))
                .foregroundStyle(part == tag ? Pass.ink : Pass.mute)
                .padding(.bottom, 6)
                .overlay(alignment: .bottom) { Rectangle().fill(part == tag ? Pass.stamp : .clear).frame(height: 3) }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(part == tag ? .isSelected : [])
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
