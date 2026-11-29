import SwiftUI
import SwiftData
import PhotoCore

/// Sammelalbum: neun Seiten (Tiere, Pflanzen, Fahrzeuge ...), jede mit ihren Stickern. Abzeichen darunter.
struct AlbumView: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Find.date, order: .reverse) private var finds: [Find]
    let onDiscover: () -> Void

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 14)]
    enum Mode: Hashable { case pages, timeline }
    @State private var mode: Mode = UserDefaults.standard.string(forKey: "albumMode") == "timeline" ? .timeline : .pages

    /// Verlauf: alle Funde nach Tagen, neueste oben (wie ein Entdecker-Tagebuch).
    @ViewBuilder private var timeline: some View {
        if finds.isEmpty {
            EmptyStateView(systemImage: "calendar", title: T("album.empty.title"), message: T("album.empty.body"),
                           actionTitle: T("home.discover"), action: onDiscover)
        } else {
            let days = Dictionary(grouping: finds) { Calendar.current.startOfDay(for: $0.date) }
            ForEach(days.keys.sorted(by: >), id: \.self) { day in
                VStack(alignment: .leading, spacing: 10) {
                    Text(day.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                        .font(theme.font(.subheadline, weight: .bold))
                        .foregroundStyle(.secondary)
                    ForEach(days[day] ?? []) { find in
                        NavigationLink {
                            FindDetailView(find: find)
                        } label: {
                            HStack(spacing: 14) {
                                FindThumb(find: find, size: 52)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(find.listName).font(theme.font(.headline, weight: .semibold))
                                    Text([find.category.title, find.certaintyNote].compactMap { $0 }.joined(separator: " · "))
                                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
                            }
                            .padding(12)
                            .cardSurface()
                            .accessibilityElement(children: .combine)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    RankCard(count: finds.count)
                    Picker(T("album.mode"), selection: $mode) {
                        Text(T("album.mode.pages")).tag(Mode.pages)
                        Text(T("album.mode.timeline")).tag(Mode.timeline)
                    }
                    .pickerStyle(.segmented)
                    if mode == .pages {
                        Text(T("album.count", finds.count, FindCategory.allCases.filter { c in finds.contains { $0.category == c } }.count))
                            .font(theme.font(.subheadline, weight: .semibold))
                            .foregroundStyle(.secondary)
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(FindCategory.allCases) { category in
                                NavigationLink(value: category) {
                                    pageTile(category)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        SectionHeader(T("album.badges"))
                        BadgeGrid(store: badges)
                    } else {
                        timeline
                    }
                }
                .padding(20)
            }
            .screenBackground()
            .onChange(of: mode) { _, new in UserDefaults.standard.set(new == .timeline ? "timeline" : "pages", forKey: "albumMode") }
            .navigationTitle(T("tab.album"))
            .navigationDestination(for: FindCategory.self) { category in
                AlbumPageView(category: category, finds: finds.filter { $0.category == category }, onDiscover: onDiscover)
            }
        }
    }

    private func pageTile(_ category: FindCategory) -> some View {
        let count = finds.filter { $0.category == category }.count
        return VStack(alignment: .leading, spacing: 10) {
            StickerView(category: category, size: 52)
                .saturation(count == 0 ? 0 : 1)
                .opacity(count == 0 ? 0.5 : 1)
            Text(category.title).font(theme.heading(.headline))
            Text(count == 0 ? T("album.page.empty") : T("album.page.count", count))
                .font(theme.font(.footnote))
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
        .accessibilityElement(children: .combine)
    }
}

/// Eine Album-Seite mit allen Funden dieser Art.
struct AlbumPageView: View {
    @Environment(\.theme) private var theme
    let category: FindCategory
    let finds: [Find]
    let onDiscover: () -> Void

    var body: some View {
        ScrollView {
            if finds.isEmpty {
                EmptyStateView(systemImage: category.symbol, title: T("album.empty.title"), message: T("album.empty.body"),
                               actionTitle: T("home.discover"), action: onDiscover)
                    .padding(.top, 40)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 16)], spacing: 18) {
                    ForEach(finds) { find in
                        NavigationLink {
                            FindDetailView(find: find)
                        } label: {
                            VStack(spacing: 6) {
                                FindThumb(find: find, size: 84)
                                Text(find.listName).font(theme.font(.subheadline, weight: .semibold)).lineLimit(2).multilineTextAlignment(.center)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(20)
            }
        }
        .screenBackground()
        .navigationTitle(category.title)
    }
}

/// Ein Fund im Album: Erklärung zum erneuten Vorlesen, Wusstest du, Schutzsatz.
struct FindDetailView: View {
    @Environment(\.theme) private var theme
    @State private var reader = ReadAloud()
    let find: Find

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 14) {
                    FindThumb(find: find, size: 96)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(find.listName).font(theme.heading(.title))
                        if let note = find.certaintyNote {
                            Label(note, systemImage: find.certainty.symbol)
                                .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                        }
                        Text(find.date.formatted(date: .abbreviated, time: .omitted))
                            .font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                }
                if let analysis = find.analysis {
                    if let note = SafetyRules.note(for: analysis.effectiveSafety, aiNote: analysis.safetyNote) {
                        Label(note, systemImage: analysis.effectiveSafety.symbol)
                            .font(theme.font(.body, weight: .semibold))
                            .foregroundStyle(Color(hex: 0x7A3300))
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(hex: 0xFFE2B8), in: RoundedRectangle(cornerRadius: 16))
                    }
                    FoxBubble {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(Array(analysis.explanation.enumerated()), id: \.offset) { _, s in Text(s).font(theme.font(.body)) }
                            Button { reader.toggle([find.listName, find.certaintyNote ?? ""] + analysis.explanation) } label: {
                                Label(reader.isSpeaking ? T("read.stop") : T("read.start"), systemImage: "speaker.wave.2.circle.fill")
                                    .font(theme.font(.headline, weight: .bold))
                            }
                        }
                    }
                    if !analysis.funFact.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Label(T("result.fact"), systemImage: "lightbulb.max.fill").font(theme.heading(.headline))
                            Text(analysis.funFact).font(theme.font(.body))
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .cardSurface()
                    }
                    if !analysis.followUps.isEmpty {
                        FollowUpBlock(followUps: analysis.followUps, reader: reader)
                    }
                }
            }
            .padding(20)
        }
        .screenBackground()
        .onDisappear { reader.stop() }
    }
}
