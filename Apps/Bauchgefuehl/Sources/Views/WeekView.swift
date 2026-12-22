import SwiftUI
import PhotoCore

/// Reiter „Woche“: Leiste 4–42 oben, darunter die gewählte Woche mit der Frucht. Beim Wischen wächst sie stufenlos mit.
struct WeekView: View {
    @AppStorage(Pregnancy.dueDayKey) private var dueDay = ""
    @Environment(DayClock.self) private var day
    @State private var selected: Int?
    @State private var editsDue = false

    private var current: Int? { CalendarDay.date(dueDay).map { Pregnancy.progress(due: $0, now: day.now).week } }
    /// Ohne Termin beginnt die Leiste vorn; keine Woche gilt dann als „jetzt“.
    private var shown: Int { selected ?? min(max(current ?? WeekInfo.first, WeekInfo.first), WeekInfo.last) }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                timeline
                GeometryReader { outer in
                    TabView(selection: Binding(get: { shown }, set: { selected = $0 })) {
                        ForEach(WeekInfo.all) { info in
                            ScrollView {
                                WeekPage(info: info, isCurrent: info.week == current, pageWidth: outer.size.width,
                                         originX: outer.frame(in: .global).minX, onAddDue: current == nil ? { editsDue = true } : nil)
                                    .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 32)
                            }
                            .scrollIndicators(.hidden)
                            .tag(info.week)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                }
            }
            .background(Pass.background.ignoresSafeArea())
            .toolbarBackground(Pass.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .navigationTitle(T("tab.week"))
            .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(isPresented: $editsDue) { DueDateSheet() }
    }

    private var timeline: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ForEach(WeekInfo.first...WeekInfo.last, id: \.self) { week in
                        let isSelected = week == shown
                        Button { withAnimation(.snappy) { selected = week } } label: {
                            Text("\(week)")
                                .font(.system(size: 17, weight: isSelected || week == current ? .semibold : .regular))
                                .monospacedDigit()
                                .foregroundStyle(isSelected ? Color.white : (week == current ? Pass.stamp : Pass.mute))
                                .frame(width: 44, height: 44)
                                .background {
                                    if isSelected { RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Pass.fill) }
                                }
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .id(week)
                        .accessibilityLabel(T("week.title", week))
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                    }
                }
                .padding(.horizontal, 12)
            }
            .scrollIndicators(.hidden)
            .frame(height: 52)
            .background(Pass.background)
            .clipped()
            .onAppear { proxy.scrollTo(shown, anchor: .center) }
            .onChange(of: selected) { _, week in
                if let week { withAnimation(.snappy) { proxy.scrollTo(week, anchor: .center) } }
            }
            // Neue Woche begonnen, während die App offen war.
            .onChange(of: current) { _, _ in
                if selected == nil { withAnimation(.snappy) { proxy.scrollTo(shown, anchor: .center) } }
            }
            .onChange(of: dueDay) { _, _ in
                selected = nil
                proxy.scrollTo(shown, anchor: .center)
            }
        }
    }
}

/// Eine Wochenseite.
struct WeekPage: View {
    let info: WeekInfo
    var isCurrent = false
    var pageWidth: CGFloat = 0
    var originX: CGFloat = 0
    var onAddDue: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            fruit
            VStack(alignment: .leading, spacing: 4) {
                PassCaption(T("week.title", info.week) + " · " + T("home.trimester.short", Pregnancy.trimester(week: info.week))
                            + (isCurrent ? " · " + T("week.now") : ""))
                Text(info.headline).font(Pass.head(28, relativeTo: .title)).foregroundStyle(Pass.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(info.measures).font(Pass.body(16)).foregroundStyle(Pass.mute)
            }
            if let onAddDue {
                Button(T("home.nodue.button"), action: onAddDue).buttonStyle(PassLinkStyle())
            }
            part(T("week.baby"), info.baby)
            part(T("week.you"), info.you)
            part(T("week.tip"), info.tip)
            if let step = WeekInfo.milestone(for: info.week) {
                PassGroup {
                    NavigationLink { CarePlanView() } label: { PassRow(symbol: "list.bullet.rectangle", title: step.title, value: step.range) }
                        .buttonStyle(.plain)
                }
            }
            Text(T("week.source")).font(Pass.caption).foregroundStyle(Pass.mute)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Größe aus der Lage der Seite: Halb zwischen Woche 23 und 24 gewischt, ist die Frucht 23,5 Wochen groß.
    private var fruit: some View {
        GeometryReader { proxy in
            let offset = pageWidth > 0 ? (proxy.frame(in: .global).midX - originX - pageWidth / 2) / pageWidth : 0
            let side = 240 * FruitDrawing.growth(week: Double(info.week) - Double(min(max(offset, -1), 1)))
            HStack(alignment: .bottom, spacing: 18) {
                FruitDrawing(key: info.sizeKey).frame(width: side, height: side)
                MeasureLine(text: info.lengthText).frame(height: side)
            }
            .frame(width: proxy.size.width, height: 240, alignment: .center)
        }
        .frame(height: 240)
        .accessibilityHidden(true)
    }

    private func part(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(Pass.head(17, relativeTo: .headline)).foregroundStyle(Pass.ink).accessibilityAddTraits(.isHeader)
            Text(text).font(Pass.body(17)).lineSpacing(3).foregroundStyle(Pass.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
