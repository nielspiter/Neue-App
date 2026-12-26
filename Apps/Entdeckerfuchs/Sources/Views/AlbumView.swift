import SwiftUI
import SwiftData
import PhotoCore

/// Der Bau: Jedes Thema ist eine Kammer, in der die Funde liegen. Dazu der Verlauf nach Tagen und die Abzeichen.
struct AlbumView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Find.date, order: .reverse) private var finds: [Find]
    let onDiscover: () -> Void
    let onParents: () -> Void

    enum Mode: String, CaseIterable { case stickers, timeline, badges }
    @State private var mode = ShotArgs.string("albumMode").flatMap(Mode.init) ?? .stickers
    @State private var today = Date()

    var body: some View {
        NavigationStack {
            BurrowPage(header: {
                VStack(spacing: 0) {
                    PageHeader(title: T("album.title"), onParents: onParents)
                    ModePicker(mode: $mode)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 8)
                }
            }, content: {
                switch mode {
                case .stickers: rooms
                case .timeline: timeline
                case .badges: BadgePage(finds: finds, today: today, badges: badges)
                }
            })
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Find.self) { find in
                FindDetailView(find: find).toolbar(.visible, for: .navigationBar).navigationBarTitleDisplayMode(.inline)
            }
        }
        .followsTheDay($today)
    }

    // MARK: Kammern

    private var rooms: some View {
        VStack(spacing: 20) {
            if finds.isEmpty {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("album.empty"))
                        .font(.fox(.title3, .bold))
                        .foregroundStyle(Color.foxInk)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("home.go"), action: onDiscover).buttonStyle(FoxButtonStyle())
                }
                .padding(.horizontal, 30)
                .padding(.top, 32)
                .padding(.bottom, 26)
                .chamber(seed: 3)
            }
            Rooms(finds: finds, startsBelowMeadow: !finds.isEmpty)
        }
    }

    // MARK: Verlauf

    /// Alle Funde nach Tagen, neueste oben: je Tag eine Kammer.
    @ViewBuilder private var timeline: some View {
        if finds.isEmpty {
            Text(T("album.empty"))
                .font(.fox(.title3, .bold))
                .foregroundStyle(Color.foxInk)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 30)
                .padding(.vertical, 34)
                .chamber(seed: 3)
        } else {
            let days = Dictionary(grouping: finds) { Calendar.current.startOfDay(for: $0.date) }
            LazyVStack(spacing: 16) {
                ForEach(Array(days.keys.sorted(by: >).enumerated()), id: \.element) { index, day in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(Self.dayTitle(day, today: today))
                            .font(.fox(.title3, .heavy))
                            .foregroundStyle(Color.foxInk)
                            .accessibilityAddTraits(.isHeader)
                        ForEach(Array((days[day] ?? []).enumerated()), id: \.element.id) { place, find in
                            NavigationLink(value: find) { row(find, hasThing: place == 0) }.buttonStyle(.plain)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 30)
                    .padding(.top, 26)
                    .padding(.bottom, 16)
                    .chamber(seed: 4 + index % 7)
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

    /// Der Fund steht auf dem Boden seiner Kammer; beim ersten des Tages steht ein Ding des Fuchses daneben.
    private func row(_ find: Find, hasThing: Bool) -> some View {
        HStack(alignment: .bottom, spacing: 16) {
            FindSticker(find: find, size: 68, standing: true)
            VStack(alignment: .leading, spacing: 2) {
                Text(find.name).font(.fox(.title3, .bold)).foregroundStyle(Color.foxInk)
                Text(find.category.title).font(.fox(.subheadline)).foregroundStyle(Color.foxQuiet)
            }
            .padding(.bottom, 10)
            Spacer(minLength: 0)
            if hasThing, !typeSize.isAccessibilitySize {
                DenDrawing(parts: DenArt.parts(for: find.category), width: 46)
            }
        }
        .padding(.top, 8)
        .padding(.bottom, DenFloor.height)
        .overlay(alignment: .bottom) { DenFloor() }
        .padding(.bottom, 6)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Umschalter: drei Wörter, das gewählte ist kräftig und unterstrichen.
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
                                Capsule().fill(Color.foxOrange).frame(height: 3)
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

/// Was in welcher Kammer liegt: volle Themen zuerst, dann die leeren. Drei oder mehr Funde bekommen die ganze Breite.
struct RoomPlan: Equatable {
    struct Row: Equatable, Identifiable {
        let themes: [FindCategory]
        /// Eine Kammer über die ganze Breite.
        let isWide: Bool
        var id: String { themes.map(\.rawValue).joined(separator: "-") }
    }

    let rows: [Row]
    /// Vor dieser Zeile liegt die eigene Kammer des Fuchses: unter der vollsten, im leeren Bau ganz oben.
    let foxRow: Int

    /// - Parameter singleColumn: sehr große Schrift, eine Kammer je Zeile.
    static func make(counts: [FindCategory: Int], singleColumn: Bool = false) -> RoomPlan {
        let all = FindCategory.allCases
        let wide = all.filter { (counts[$0] ?? 0) >= 3 }
        let small = all.filter { (1...2).contains(counts[$0] ?? 0) }
        let empty = all.filter { (counts[$0] ?? 0) == 0 }
        var rows = wide.map { Row(themes: [$0], isWide: true) }
        let rest = small + empty
        let perRow = singleColumn ? 1 : 2
        for start in stride(from: 0, to: rest.count, by: perRow) {
            let themes = Array(rest[start..<min(start + perRow, rest.count)])
            rows.append(Row(themes: themes, isWide: themes.count == 1))
        }
        return RoomPlan(rows: rows, foxRow: empty.count == all.count ? 0 : 1)
    }
}

/// Alle Kammern untereinander, durch Gänge verbunden.
struct Rooms: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let finds: [Find]
    /// Liegt über der ersten Reihe die Wiese (sonst eine Kammer mit dem Hinweis)?
    var startsBelowMeadow = true

    private static let gap: CGFloat = 20

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let grouped = Dictionary(grouping: finds, by: \.category)
        let plan = RoomPlan.make(counts: grouped.mapValues(\.count), singleColumn: big)
        VStack(spacing: Self.gap) {
            ForEach(Array(plan.rows.enumerated()), id: \.element.id) { index, row in
                if index == plan.foxRow { foxChamber(isFirst: index == 0 && startsBelowMeadow) }
                roomRow(row, grouped: grouped, isFirst: index == 0 && startsBelowMeadow && plan.foxRow > 0)
            }
        }
    }

    private func foxChamber(isFirst: Bool) -> some View {
        FoxChamber().overlay { tunnel(isFirst: isFirst, isWide: true) }
    }

    private func roomRow(_ row: RoomPlan.Row, grouped: [FindCategory: [Find]], isFirst: Bool) -> some View {
        let isEmpty = row.themes.allSatisfy { (grouped[$0] ?? []).isEmpty }
        return HStack(alignment: .top, spacing: 14) {
            ForEach(row.themes) { theme in
                Room(theme: theme, finds: grouped[theme] ?? [], isWide: row.isWide, isLow: isEmpty,
                     seed: 4 + (FindCategory.allCases.firstIndex(of: theme) ?? 0))
                    .overlay { tunnel(isFirst: isFirst, isWide: row.isWide) }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Der Gang nach oben; über einer breiten Kammer links, damit er nie zwischen zwei Kammern mündet.
    private func tunnel(isFirst: Bool, isWide: Bool) -> some View {
        GeometryReader { place in
            Tunnel(width: isFirst ? 50 : 42, gap: Self.gap + 8, mouthTop: !isFirst)
                .position(x: place.size.width * (isFirst ? 0.6 : isWide ? 0.25 : 0.5), y: -Self.gap / 2 + 2)
        }
        .allowsHitTesting(false)
    }
}

/// Die Kammer des Fuchses: Hier schläft er, hier liegt nie ein Fund.
struct FoxChamber: View {
    var body: some View {
        VStack(spacing: 6) {
            Text(T("album.fox"))
                .font(.fox(.headline, .heavy))
                .foregroundStyle(Color.foxInk)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, 30)
            VStack(spacing: 0) {
                FoxBed()
                    .frame(maxWidth: .infinity)
                    .overlay(alignment: .bottomLeading) {
                        DenDrawing(parts: DenArt.lantern, width: 52).padding(.leading, 14)
                    }
                DenFloor()
            }
            .padding(.horizontal, 24)
        }
        .padding(.top, 22)
        .padding(.bottom, 20)
        .frame(maxWidth: .infinity)
        .chamber(seed: 9)
    }
}

/// Eine Kammer: Thema, darunter stehen die Funde mit Namen auf einem gemeinsamen Boden, daneben ein Ding des Fuchses.
/// Leer zeigt sie blasse Umrisse.
struct Room: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let theme: FindCategory
    let finds: [Find]
    let isWide: Bool
    /// Die ganze Reihe ist leer: niedriger Raum, damit der Boden nicht weit unter dem Thema liegt.
    let isLow: Bool
    let seed: Int

    /// Höhe der Funde über dem Boden. Nebeneinander liegende Kammern haben denselben Boden.
    private var stage: CGFloat { isLow ? 40 : 90 }

    var body: some View {
        VStack(spacing: 8) {
            Text(theme.title)
                .font(.fox(.headline, .heavy))
                .foregroundStyle(Color.foxInk)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, 24)
            if typeSize.isAccessibilitySize {
                bigList
            } else if finds.isEmpty {
                empty
            } else {
                grid
            }
        }
        .padding(.top, 22)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .chamber(seed: seed)
    }

    private var empty: some View {
        VStack(spacing: 0) {
            HStack(alignment: .bottom, spacing: 8) {
                DenDrawing(parts: DenArt.parts(for: theme), width: 36)
                OutlineRow(theme: theme, size: isWide ? 34 : 24)
            }
            .frame(height: stage, alignment: .bottom)
            DenFloor()
        }
        .padding(.horizontal, 18)
    }

    /// Je Reihe bis zu drei Funde (schmale Kammer: zwei).
    private var grid: some View {
        let perRow = min(finds.count, isWide ? 3 : 2)
        return VStack(spacing: 14) {
            ForEach(Array(stride(from: 0, to: finds.count, by: perRow)), id: \.self) { start in
                shelf(Array(finds[start..<min(start + perRow, finds.count)]), perRow: perRow, hasThing: start == 0)
            }
        }
        .padding(.horizontal, isWide ? 16 : 12)
    }

    /// Eine Reihe: Funde und Ding stehen auf derselben Linie, die Namen darunter.
    private func shelf(_ row: [Find], perRow: Int, hasThing: Bool) -> some View {
        HStack(alignment: .top, spacing: 4) {
            if hasThing {
                DenDrawing(parts: DenArt.parts(for: theme), width: isWide ? 44 : perRow == 1 ? 38 : 24)
                    .frame(height: stage, alignment: .bottom)
            }
            ForEach(row) { find in
                NavigationLink(value: find) { cell(find, perRow: perRow) }
                    .buttonStyle(.plain)
            }
        }
        .background(alignment: .top) { DenFloor().offset(y: stage) }
    }

    private func cell(_ find: Find, perRow: Int) -> some View {
        VStack(spacing: 10) {
            FindSticker(find: find, size: isWide ? 90 : perRow == 1 ? 84 : 62, standing: true)
                .frame(height: stage, alignment: .bottom)
            Text(find.name)
                .font(.fox(.callout, .bold))
                .foregroundStyle(Color.foxInk)
                .multilineTextAlignment(.center)
                // Ein einzelnes Wort bricht nie mittendrin um, es wird kleiner.
                .lineLimit(find.name.contains(" ") ? 2 : 1)
                .minimumScaleFactor(0.65)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Sehr große Schrift: ein Fund je Zeile, der Name daneben.
    @ViewBuilder private var bigList: some View {
        if finds.isEmpty {
            empty
        } else {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(finds) { find in
                    NavigationLink(value: find) {
                        HStack(spacing: 12) {
                            FindSticker(find: find, size: 96, standing: true)
                            Text(find.name)
                                .font(.fox(.title3, .bold))
                                .foregroundStyle(Color.foxInk)
                                .multilineTextAlignment(.leading)
                                .lineLimit(2)
                                .minimumScaleFactor(0.5)
                            Spacer(minLength: 0)
                        }
                        .padding(.bottom, DenFloor.height)
                        .overlay(alignment: .bottom) { DenFloor() }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.horizontal, 24)
        }
    }
}

/// Leere Plätze einer Kammer: blasse Umrisse von Dingen, die hierher passen, auf dem Boden der Kammer. Kein Ersatz für ein Foto, deshalb nur zarte Linien.
struct OutlineRow: View {
    let theme: FindCategory
    var size: CGFloat = 30

    var body: some View {
        HStack(alignment: .bottom, spacing: size * 0.4) {
            ForEach(theme.outlines, id: \.self) { symbol in
                Image(systemName: symbol)
                    .resizable()
                    .scaledToFit()
                    .fontWeight(.light)
                    .foregroundStyle(Color.stone)
                    .frame(width: size, height: size, alignment: .bottom)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }
}

/// Monats-Aufgabe: ein Satz und Haken zum Mitzählen.
struct MonthTask: View {
    let finds: [Find]
    let today: Date

    var body: some View {
        let month = MonthChallenge.ofTheMonth(today)
        let done = month.progress(finds: finds, now: today)
        VStack(alignment: .leading, spacing: 10) {
            Text(month.title)
                .font(.fox(.title3, .heavy))
                .foregroundStyle(Color.foxInk)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                ForEach(0..<month.target, id: \.self) { index in
                    Image(systemName: index < done ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundStyle(index < done ? Color.foxAccentText : Color.foxOutline)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(month.title + ". " + T("home.month.progress", done, month.target))
    }
}

/// Rang, Monats-Aufgabe und Abzeichen. Erreichte Abzeichen sind farbig, die anderen blass mit dem, was zu tun ist.
struct BadgePage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let finds: [Find]
    let today: Date
    let badges: BadgeStore

    private static let colors: [UInt32] = [0xF0672A, 0x2F6BFF, 0x2E9E4F, 0x8A4FD8, 0xD6337C, 0x0E9BB8]

    var body: some View {
        VStack(spacing: 16) {
            rank
                .padding(.horizontal, 30)
                .padding(.top, 30)
                .padding(.bottom, 26)
                .chamber(seed: 3)
            MonthTask(finds: finds, today: today)
                .padding(.horizontal, 30)
                .padding(.top, 28)
                .padding(.bottom, 24)
                .chamber(seed: 7)
            LazyVGrid(columns: columns, spacing: 24) {
                ForEach(Array(badges.all.enumerated()), id: \.element.id) { index, badge in
                    cell(badge, unlocked: badges.isUnlocked(badge.id), color: Self.colors[index % Self.colors.count], tilt: StickerMaker.tilt(seed: index))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 36)
            .padding(.bottom, 30)
            .chamber(seed: 9)
        }
    }

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 8, alignment: .top), count: typeSize.isAccessibilitySize ? 1 : 3)
    }

    private var rank: some View {
        let count = finds.count
        let rank = ExplorerRank.of(finds: count)
        return HStack(spacing: 16) {
            StickerImage(image: StickerCache.drawn(symbol: rank.symbol, color: UIColor(rgb: 0xF0672A)), size: 72, tilt: -4)
            VStack(alignment: .leading, spacing: 8) {
                Text(rank.title).font(.fox(.title2, .heavy)).minimumScaleFactor(0.6)
                if let next = rank.nextAt {
                    ProgressView(value: rank.progress(finds: count)).tint(Color.foxOrange)
                    Text(T("rank.next", next - count, ExplorerRank.of(finds: next).title)).font(.fox(.subheadline, .medium))
                } else {
                    Text(T("rank.top")).font(.fox(.subheadline, .medium))
                }
            }
            .foregroundStyle(Color.foxInk)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    private func cell(_ badge: Badge, unlocked: Bool, color: UInt32, tilt: Double) -> some View {
        VStack(spacing: 4) {
            if unlocked {
                StickerImage(image: StickerCache.drawn(symbol: badge.systemImage, color: UIColor(rgb: color)), size: 60, tilt: tilt)
                    .padding(6)
            } else {
                Image(systemName: badge.systemImage)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(Color.foxOutline)
                    .frame(width: 72, height: 72)
                    .background(Color.foxLine.opacity(0.7), in: Circle())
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
