import SwiftUI
import SwiftData
import PhotoCore

/// Sticker-Album: Jedes Thema ist eine kleine Landschaft, auf der die Sticker kleben. Dazu der Verlauf nach Tagen und die
/// Abzeichen.
struct AlbumView: View {
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Find.date, order: .reverse) private var finds: [Find]
    let onDiscover: () -> Void
    let onParents: () -> Void

    enum Mode: String, CaseIterable { case stickers, timeline, badges }
    @State private var mode = ShotArgs.string("albumMode").flatMap(Mode.init) ?? .stickers
    @State private var today = Date()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                PageHeader(title: T("tab.album"), onParents: onParents)
                ModePicker(mode: $mode)
                    .padding(.horizontal, 20)
                ScrollView {
                    Group {
                        switch mode {
                        case .stickers: stickers
                        case .timeline: timeline
                        case .badges: BadgePage(count: finds.count, badges: badges)
                        }
                    }
                    .padding(.horizontal, 16)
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
        .followsTheDay($today)
    }

    // MARK: Sticker

    private var stickers: some View {
        let filled = Set(finds.map(\.category))
        let empty = FindCategory.allCases.filter { !filled.contains($0) }
        return VStack(alignment: .leading, spacing: 14) {
            if finds.isEmpty {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("album.empty")).font(.fox(.title3, .medium)).foregroundStyle(Color.foxInk)
                    Button(T("home.go"), action: onDiscover).buttonStyle(FoxButtonStyle())
                }
                .padding(.horizontal, 4)
                .padding(.bottom, 10)
            } else {
                MonthTask(finds: finds, today: today)
                    .padding(.horizontal, 4)
                    .padding(.bottom, 6)
            }
            ForEach(FindCategory.allCases.filter { filled.contains($0) }) { theme in
                StickerPage(theme: theme, finds: finds.filter { $0.category == theme })
            }
            EmptyThemes(themes: empty)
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
                        Text(Self.dayTitle(day, today: today))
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

    private static func dayTitle(_ day: Date, today: Date) -> String {
        if Calendar.current.isDate(day, inSameDayAs: today) { return T("album.today") }
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today) ?? today
        if Calendar.current.isDate(day, inSameDayAs: yesterday) { return T("album.yesterday") }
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

/// Umschalter des Albums: drei Wörter, das gewählte mit einem Strich wie vom Wachsstift.
struct ModePicker: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var mode: AlbumView.Mode

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 24))
        layout {
            ForEach(AlbumView.Mode.allCases, id: \.self) { item in
                Button {
                    Haptics.tick()
                    mode = item
                } label: {
                    let active = mode == item
                    Text(T("album.mode.\(item.rawValue)"))
                        .font(.fox(.headline, active ? .heavy : .semibold))
                        .foregroundStyle(active ? Color.foxInk : Color.foxQuiet)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.vertical, 8)
                        .overlay(alignment: .bottom) {
                            if active {
                                CrayonLine()
                                    .stroke(Color.foxOrange, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                                    .frame(height: 6)
                            }
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(mode == item ? [.isSelected] : [])
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(T("album.mode"))
    }
}

private struct CrayonLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + 2, y: rect.midY + 1))
        path.addCurve(to: CGPoint(x: rect.maxX - 2, y: rect.midY),
                      control1: CGPoint(x: rect.minX + rect.width * 0.35, y: rect.minY - 2),
                      control2: CGPoint(x: rect.minX + rect.width * 0.6, y: rect.maxY + 2))
        return path
    }
}

/// Ein Thema mit Funden: die Landschaft, darauf je Reihe drei Sticker, die Namen auf dem Boden.
struct StickerPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let theme: FindCategory
    let finds: [Find]

    /// Freie Plätze: Die Reihe wird voll, und nach einer vollen Reihe wartet die nächste.
    static func freeSlots(for count: Int) -> Int { 3 - count % 3 }

    var body: some View {
        VStack(spacing: 0) {
            if typeSize.isAccessibilitySize {
                bigList
            } else {
                ForEach(0..<(finds.count + 2) / 3, id: \.self) { row in
                    stickerRow(row)
                }
                if finds.count % 3 == 0 { waitingRow }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private var title: some View {
        Text(theme.title)
            .font(.fox(.title2, .heavy))
            .foregroundStyle(Color.foxInk)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 18)
            .accessibilityAddTraits(.isHeader)
    }

    private func stickerRow(_ row: Int) -> some View {
        VStack(spacing: 6) {
            if row == 0 { title }
            HStack(alignment: .top, spacing: 4) {
                ForEach(0..<3, id: \.self) { column in
                    let index = row * 3 + column
                    Group {
                        if index < finds.count {
                            NavigationLink(value: finds[index]) { cell(finds[index]) }
                                .buttonStyle(.plain)
                        } else {
                            EmptySlot(size: 96, color: .slotOnScene).padding(.top, 4)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 6)
        }
        .padding(.top, 14)
        .padding(.bottom, 12)
        .background { ThemeScene(theme: theme, showsMotif: row == 0) }
    }

    private func cell(_ find: Find) -> some View {
        VStack(spacing: 6) {
            FindSticker(find: find, size: 102)
            Text(find.name)
                .font(.fox(.subheadline, .bold))
                .foregroundStyle(Color.foxInk)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Nach einer vollen Reihe: flach, damit das Album nicht vor lauter freien Plätzen gähnt.
    private var waitingRow: some View {
        HStack(spacing: 4) {
            ForEach(0..<Self.freeSlots(for: finds.count), id: \.self) { _ in
                EmptySlot(size: 64, color: .slotOnScene).frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 12)
        .background { ThemeScene(theme: theme, groundHeight: 30, showsMotif: false) }
    }

    /// Sehr große Schrift: ein Fund je Zeile, der Name daneben.
    private var bigList: some View {
        VStack(alignment: .leading, spacing: 12) {
            title
            ForEach(finds) { find in
                NavigationLink(value: find) {
                    HStack(spacing: 12) {
                        FindSticker(find: find, size: 96)
                        Text(find.name)
                            .font(.fox(.title3, .bold))
                            .foregroundStyle(Color.foxInk)
                            .lineLimit(2)
                            .minimumScaleFactor(0.5)
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
            }
            .padding(.horizontal, 12)
        }
        .padding(.vertical, 16)
        .background(theme.sky)
    }
}

/// Themen ohne Fund als kleine leere Landschaften, zwei nebeneinander.
struct EmptyThemes: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let themes: [FindCategory]

    var body: some View {
        let perRow = typeSize.isAccessibilitySize ? 1 : 2
        VStack(spacing: 14) {
            ForEach(Array(stride(from: 0, to: themes.count, by: perRow)), id: \.self) { start in
                HStack(spacing: 14) {
                    ForEach(themes[start..<min(start + perRow, themes.count)]) { tile($0) }
                }
            }
        }
    }

    private func tile(_ theme: FindCategory) -> some View {
        Text(theme.title)
            .font(.fox(.headline, .heavy))
            .foregroundStyle(Color.foxInk)
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 124, alignment: .topLeading)
            .background { ThemeScene(theme: theme, groundHeight: 34) }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

/// Monats-Aufgabe: ein Satz und Pfoten zum Mitzählen.
struct MonthTask: View {
    let finds: [Find]
    let today: Date

    var body: some View {
        let month = MonthChallenge.ofTheMonth(today)
        let done = month.progress(finds: finds, now: today)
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
    @Environment(\.dynamicTypeSize) private var typeSize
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
                            .font(.fox(.subheadline, .medium)).foregroundStyle(Color.foxInk)
                    } else {
                        Text(T("rank.top")).font(.fox(.subheadline, .medium)).foregroundStyle(Color.foxInk)
                    }
                }
            }
            .padding(18)
            .background { ThemeScene(theme: .animals, groundHeight: 40) }
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .accessibilityElement(children: .combine)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8, alignment: .top), count: typeSize.isAccessibilitySize ? 1 : 3), spacing: 24) {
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
