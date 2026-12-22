import SwiftUI
import SwiftData
import PhotoCore

/// Sticker-Album: je Thema eine Reihe Plätze, drei Sticker nebeneinander, freie Plätze gestrichelt.
/// Dazu der Verlauf nach Tagen und die Abzeichen.
struct AlbumView: View {
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Find.date, order: .reverse) private var finds: [Find]
    let onDiscover: () -> Void
    let onParents: () -> Void

    enum Mode: String, CaseIterable { case stickers, timeline, badges }
    @State private var mode = ShotArgs.string("albumMode").flatMap(Mode.init) ?? .stickers

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                PageHeader(title: T("tab.album"), onParents: onParents)
                Picker(T("album.mode"), selection: $mode) {
                    ForEach(Mode.allCases, id: \.self) { Text(T("album.mode.\($0.rawValue)")).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                ScrollView {
                    Group {
                        switch mode {
                        case .stickers: stickers
                        case .timeline: timeline
                        case .badges: BadgePage(count: finds.count, badges: badges)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 32)
                }
                .scrollIndicators(.hidden)
            }
            .foxBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Find.self) { find in
                FindDetailView(find: find).toolbar(.visible, for: .navigationBar).navigationBarTitleDisplayMode(.inline)
            }
        }
    }

    // MARK: Sticker

    /// Themen mit Stickern zuerst, damit das Album nie mit leeren Seiten beginnt.
    private var themes: [FindCategory] {
        let filled = Set(finds.map(\.category))
        return FindCategory.allCases.filter { filled.contains($0) } + FindCategory.allCases.filter { !filled.contains($0) }
    }

    private var stickers: some View {
        VStack(alignment: .leading, spacing: 32) {
            if finds.isEmpty {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("album.empty")).font(.fox(.title3)).foregroundStyle(Color.foxQuiet)
                    Button(T("home.go"), action: onDiscover).buttonStyle(FoxButtonStyle())
                }
            } else {
                MonthTask(finds: finds)
            }
            ForEach(themes) { theme in
                StickerPage(theme: theme, finds: finds.filter { $0.category == theme })
            }
        }
    }

    // MARK: Verlauf

    /// Alle Funde nach Tagen, neueste oben (wie ein Entdecker-Tagebuch).
    @ViewBuilder private var timeline: some View {
        if finds.isEmpty {
            Text(T("album.empty")).font(.fox(.title3)).foregroundStyle(Color.foxQuiet).frame(maxWidth: .infinity, alignment: .leading)
        } else {
            let days = Dictionary(grouping: finds) { Calendar.current.startOfDay(for: $0.date) }
            LazyVStack(alignment: .leading, spacing: 24) {
                ForEach(days.keys.sorted(by: >), id: \.self) { day in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(Self.dayTitle(day))
                            .font(.fox(.title3, .heavy))
                            .foregroundStyle(Color.foxInk)
                            .accessibilityAddTraits(.isHeader)
                        ForEach(days[day] ?? []) { find in
                            NavigationLink(value: find) { row(find) }.buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private static func dayTitle(_ day: Date) -> String {
        if Calendar.current.isDateInToday(day) { return T("album.today") }
        if Calendar.current.isDateInYesterday(day) { return T("album.yesterday") }
        return day.formatted(Date.FormatStyle(locale: AppLang.locale).weekday(.wide).day().month(.wide))
    }

    private func row(_ find: Find) -> some View {
        HStack(spacing: 16) {
            FindSticker(find: find, size: 72)
            VStack(alignment: .leading, spacing: 2) {
                Text(find.name).font(.fox(.title3, .bold)).foregroundStyle(Color.foxInk)
                Text(find.category.title).font(.fox(.subheadline)).foregroundStyle(Color.foxQuiet)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Eine Album-Seite: Überschrift und Plätze in Dreierreihen, immer bis zur vollen Reihe aufgefüllt.
struct StickerPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let theme: FindCategory
    let finds: [Find]

    /// Freie Plätze: Die Reihe wird voll, und nach einer vollen Reihe wartet die nächste.
    static func freeSlots(for count: Int) -> Int { 3 - count % 3 }

    private var columns: [GridItem] { Array(repeating: GridItem(.flexible(), spacing: 8, alignment: .top), count: 3) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(theme.title)
                .font(.fox(.title2, .heavy))
                .foregroundStyle(Color.foxInk)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(finds) { find in
                    NavigationLink(value: find) {
                        VStack(spacing: 4) {
                            FindSticker(find: find, size: 104)
                            Text(find.name)
                                .font(.fox(.subheadline, .semibold))
                                .foregroundStyle(Color.foxInk)
                                .lineLimit(typeSize.isAccessibilitySize ? 2 : 1)
                                .minimumScaleFactor(0.65)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                }
                ForEach(0..<Self.freeSlots(for: finds.count), id: \.self) { _ in EmptySlot() }
            }
        }
    }
}

/// Monats-Aufgabe: ein Satz und Pfoten zum Mitzählen.
struct MonthTask: View {
    let finds: [Find]

    var body: some View {
        let month = MonthChallenge.ofTheMonth()
        let done = month.progress(finds: finds)
        VStack(alignment: .leading, spacing: 8) {
            Text(month.title).font(.fox(.title3, .bold)).foregroundStyle(Color.foxInk)
            HStack(spacing: 8) {
                ForEach(0..<month.target, id: \.self) { index in
                    Image(systemName: index < done ? "pawprint.fill" : "pawprint")
                        .font(.fox(.title2, .semibold))
                        .foregroundStyle(index < done ? Color.foxAccentText : Color.foxLine)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(month.title + ". " + T("home.month.progress", done, month.target))
    }
}

/// Rang und Abzeichen. Erreichte Abzeichen sind Sticker, die anderen gestrichelte Plätze mit dem, was zu tun ist.
struct BadgePage: View {
    let count: Int
    let badges: BadgeStore

    private static let colors: [UInt32] = [0xF0672A, 0x2F6BFF, 0x2E9E4F, 0x8A4FD8, 0xD6337C, 0x0E9BB8]

    var body: some View {
        let rank = ExplorerRank.of(finds: count)
        VStack(alignment: .leading, spacing: 32) {
            HStack(spacing: 16) {
                StickerImage(image: StickerCache.drawn(symbol: rank.symbol, color: UIColor(rgb: 0xF0672A)), size: 96, tilt: -4)
                VStack(alignment: .leading, spacing: 8) {
                    Text(rank.title).font(.fox(.title2, .heavy)).foregroundStyle(Color.foxInk)
                    if let next = rank.nextAt {
                        ProgressView(value: rank.progress(finds: count)).tint(Color.foxOrange)
                        Text(T("rank.next", next - count, ExplorerRank.of(finds: next).title))
                            .font(.fox(.subheadline)).foregroundStyle(Color.foxQuiet)
                    } else {
                        Text(T("rank.top")).font(.fox(.subheadline)).foregroundStyle(Color.foxQuiet)
                    }
                }
            }
            .accessibilityElement(children: .combine)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8, alignment: .top), count: 3), spacing: 24) {
                ForEach(Array(badges.all.enumerated()), id: \.element.id) { index, badge in
                    cell(badge, unlocked: badges.isUnlocked(badge.id), color: Self.colors[index % Self.colors.count], tilt: StickerMaker.tilt(seed: index))
                }
            }
        }
    }

    private func cell(_ badge: Badge, unlocked: Bool, color: UInt32, tilt: Double) -> some View {
        VStack(spacing: 4) {
            if unlocked {
                StickerImage(image: StickerCache.drawn(symbol: badge.systemImage, color: UIColor(rgb: color)), size: 84, tilt: tilt)
            } else {
                EmptySlot(size: 84).overlay {
                    Image(systemName: badge.systemImage).font(.system(size: 26, weight: .semibold)).foregroundStyle(Color.foxLine)
                }
            }
            Text(badge.title)
                .font(.fox(.footnote, .bold))
                .foregroundStyle(Color.foxInk)
            Text(badge.detail)
                .font(.fox(.caption))
                .foregroundStyle(Color.foxQuiet)
        }
        .multilineTextAlignment(.center)
        .accessibilityElement(children: .combine)
        .accessibilityValue(T(unlocked ? "badge.done" : "badge.open"))
    }
}
