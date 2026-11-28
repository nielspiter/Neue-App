import SwiftUI
import SwiftData
import PhotoCore

/// Start: der Fuchs, die Aufgabe des Tages und die letzten Funde. Ein großer Knopf: Entdecken.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Query(sort: \Find.date, order: .reverse) private var finds: [Find]
    let onDiscover: () -> Void
    let onOpenAlbum: () -> Void

    private var mission: Mission { Mission.ofTheDay() }
    private var missionDone: Bool { Mission.isDone(mission, finds: finds) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    greeting
                    missionCard
                    monthCard
                    Button(action: onDiscover) {
                        Label(T("home.discover"), systemImage: "binoculars.fill")
                    }
                    .buttonStyle(.primary)
                    if !core.purchases.hasAccess {
                        Text(T("home.left", DailyAllowance.left()))
                            .font(theme.font(.footnote))
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                    }
                    recent
                }
                .padding(20)
            }
            .safeAreaPadding(.bottom, 72)
            .screenBackground()
            .navigationTitle(T("tab.home"))
        }
    }

    private var greeting: some View {
        HStack(alignment: .top, spacing: 12) {
            FoxView(size: 92)
            FoxBubble {
                Text(finds.isEmpty ? T("home.hello.first") : T("home.hello.back", finds.count))
                    .font(theme.font(.title3, weight: .semibold))
            }
            .padding(.top, 14)
        }
    }

    private var missionCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("home.mission")).font(theme.font(.subheadline, weight: .bold)).foregroundStyle(.secondary)
            HStack(spacing: 14) {
                Image(systemName: missionDone ? "checkmark.seal.fill" : mission.symbol)
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 64, height: 64)
                    .background(missionDone ? AnyShapeStyle(Color.green) : AnyShapeStyle(theme.gradient), in: RoundedRectangle(cornerRadius: 16))
                VStack(alignment: .leading, spacing: 4) {
                    Text(mission.title).font(theme.heading(.title3))
                    Text(missionDone ? T("home.mission.done") : T("home.mission.hint"))
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
        .accessibilityElement(children: .combine)
    }

    private var monthCard: some View {
        let month = MonthChallenge.ofTheMonth()
        let done = month.progress(finds: finds)
        return VStack(alignment: .leading, spacing: 10) {
            Text(T("home.month")).font(theme.font(.subheadline, weight: .bold)).foregroundStyle(.secondary)
            Text(month.title).font(theme.heading(.headline))
            HStack(spacing: 6) {
                ForEach(0..<month.target, id: \.self) { i in
                    Image(systemName: i < done ? "pawprint.fill" : "pawprint")
                        .foregroundStyle(i < done ? theme.accent : Color.secondary)
                        .font(.title3)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("home.month.progress", done, month.target))
            Text(T("home.month.hint")).font(theme.font(.footnote)).foregroundStyle(.secondary)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }

    @ViewBuilder private var recent: some View {
        if finds.isEmpty {
            VStack(spacing: 10) {
                Image(systemName: "sparkle.magnifyingglass").font(.largeTitle).foregroundStyle(theme.accent)
                Text(T("home.empty")).font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
        } else {
            HStack {
                Text(T("home.recent")).font(theme.heading(.title3))
                Spacer()
                Button(T("home.album"), action: onOpenAlbum).font(theme.font(.subheadline, weight: .semibold))
            }
            ScrollView(.horizontal) {
                HStack(spacing: 14) {
                    ForEach(finds.prefix(8)) { find in
                        VStack(spacing: 6) {
                            FindThumb(find: find, size: 76)
                            Text(find.name)
                                .font(theme.font(.caption, weight: .semibold))
                                .lineLimit(2)
                                .multilineTextAlignment(.center)
                                .frame(width: 86)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
            .scrollIndicators(.hidden)
        }
    }
}
