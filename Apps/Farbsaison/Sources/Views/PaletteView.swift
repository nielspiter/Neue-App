import SwiftUI
import SwiftData
import PhotoCore

/// „Farben“: zwölf liegende Bänder mit Namen, an denen die gemerkten Teile liegen, Farben zum Meiden, Nachbartyp,
/// Schmuck, Make-up und Haar in Kurzform und die Palette zum Teilen.
struct PaletteView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    @Query(sort: \CheckedItem.date, order: .reverse) private var items: [CheckedItem]
    @AppStorage(FavoriteColors.key) private var favorites = ""
    @ScaledMetric(relativeTo: .subheadline) private var labelSize: CGFloat = 15
    @State private var shown: NamedColor?
    @State private var payload: SharePayload?
    let onScan: () -> Void
    let onCheck: () -> Void
    let onTest: () -> Void

    var body: some View {
        if let type = readings.first?.type {
            NavigationStack { content(type).toolbar(.hidden, for: .navigationBar) }.tint(Ink.text)
        } else {
            StartScreen(title: T("palette.empty.title"), text: T("palette.empty.body"), onScan: onScan, onTest: onTest)
        }
    }

    private func content(_ type: SeasonType) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Ink.gap) {
                // Dicht genug, dass auch das Teil unter den Meide-Farben ganz über der Menüleiste liegt.
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 14) {
                        title(type)
                        bands(type)
                    }
                    avoid(type)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text(type.title).sectionText()
                    Text(type.season.rules).bodyText(Ink.quiet)
                }
                checkedItems(type)
                if let other = ColorInsights.latestAnalysis(readings)?.runnerUpType, other != type {
                    compare(type, other)
                }
                style(type)
            }
            .padding(.horizontal, Ink.margin)
            .padding(.top, 3)
            .padding(.bottom, Ink.gap)
        }
        .clockGuard()
        .inkGround()
        .fullScreenCover(item: $shown) { ColorShowView(colors: type.railOrder, start: $0) }
        .sheet(item: $payload) { payload in
            ShareSheet(items: payload.items) { completed in
                if completed { Achievements.mark(Achievements.sharedKey, context: context, badges: badges) }
                self.payload = nil
            }
            .presentationDetents([.medium, .large])
        }
    }

    private func title(_ type: SeasonType) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(T("tab.palette")).heroText().lineLimit(1)
            Spacer(minLength: 12)
            Button(T("palette.share")) { share(type) }.linkText().dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }

    // MARK: Bänder mit Teilen

    private static let row: CGFloat = 38
    private static let bandWidth: CGFloat = 188
    private static let photoLeft: CGFloat = 208
    private static let photoSize = CGSize(width: 76, height: 60)
    private static let photoGap: CGFloat = 8

    @ViewBuilder
    private func bands(_ type: SeasonType) -> some View {
        if typeSize.isAccessibilitySize {
            BandList(colors: type.railOrder, favorites: favorites) { shown = $0 }
        } else {
            pinnedBands(type).edgeToEdge()
        }
    }

    /// Jedes Teil liegt an seiner Farbe: passt = das Band reicht auf das Foto, knapp daneben = dazwischen bleibt eine Lücke.
    private func pinnedBands(_ type: SeasonType) -> some View {
        let colors = type.railOrder
        let total = Self.row * CGFloat(colors.count)
        let newest = PinnedItems.newestPerColor(items, type: type)
        let rows = PinLayout.fitting(newest.map(\.strip), rowHeight: Self.row, photo: Self.photoSize.height, gap: Self.photoGap, total: total)
        let tops = PinLayout.tops(rows: rows, rowHeight: Self.row, photo: Self.photoSize.height, gap: Self.photoGap, total: total)
        let pins = rows.compactMap { row in newest.first { $0.strip == row } }
        let touching = Set(pins.filter { $0.verdict.stage == .near }.map(\.strip))
        return ZStack(alignment: .topLeading) {
            ForEach(Array(zip(pins, tops)), id: \.0.id) { pin, top in
                pinned(pin).offset(x: Self.photoLeft, y: top)
            }
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(colors.enumerated()), id: \.offset) { index, color in
                    band(color, isLong: touching.contains(index)).zIndex(touching.contains(index) ? 1 : 0)
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: total, alignment: .topLeading)
    }

    private func band(_ color: NamedColor, isLong: Bool) -> some View {
        let isFavorite = FavoriteColors.contains(color, in: favorites)
        return Button {
            Haptics.tick()
            shown = color
        } label: {
            ColorBand(color: color, isFavorite: isFavorite)
                .frame(width: isLong ? Self.photoLeft + 16 : Self.bandWidth, height: Self.row)
        }
        .buttonStyle(.plain)
        .accessibilityElement()
        .accessibilityLabel(isFavorite ? "\(color.name), \(T("favorite.on"))" : color.name)
        .accessibilityHint(T("swatch.hint"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { shown = color }
    }

    private func pinned(_ pin: PinnedItem) -> some View {
        let text = pin.verdict.stage == .near ? T("items.fit") : T("items.near", pin.verdict.nearest.name)
        let width: CGFloat = 86
        return HStack(spacing: 10) {
            ItemPhoto(item: pin.item).frame(width: Self.photoSize.width, height: Self.photoSize.height)
            Text(text)
                .font(Face.fixed(Face.size(min(labelSize, 19), fitting: text, in: width, weight: .regular)))
                .foregroundStyle(Ink.text)
                .lineLimit(4)
                .minimumScaleFactor(0.6)
                .frame(width: width, height: Self.photoSize.height, alignment: .leading)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(ColorMath.word(pin.item.color)), \(pin.item.date.dayMonth), \(text)")
    }

    // MARK: Farben zum Meiden

    private func avoid(_ type: SeasonType) -> some View {
        let near = PinnedItems.nearAvoided(items, type: type)
        return VStack(alignment: .leading, spacing: 8) {
            Text(T("palette.avoid")).bodyText(weight: .medium).accessibilityAddTraits(.isHeader)
            if let near, !typeSize.isAccessibilitySize {
                avoidWithItem(type, near: near)
            } else {
                AvoidStrips(colors: type.avoid)
                if let near { Text(T("items.avoid", near.color.name)).bodyText(weight: .medium) }
                Text(T("palette.avoid.sub")).quietText()
            }
        }
    }

    /// Das neueste Teil nah an einer Meide-Farbe hängt an deren Streifen; der Text steht auf der freien Seite.
    private func avoidWithItem(_ type: SeasonType, near: (item: CheckedItem, color: NamedColor, index: Int)) -> some View {
        let isLeft = near.index < type.avoid.count / 2
        return VStack(alignment: .leading, spacing: 0) {
            AvoidStrips(colors: type.avoid, dropped: near.index).zIndex(1)
            HStack(alignment: .top, spacing: AvoidStrips.gap) {
                ForEach(0..<near.index, id: \.self) { _ in Color.clear.frame(maxWidth: .infinity).frame(height: 1) }
                ItemPhoto(item: near.item).frame(maxWidth: .infinity).frame(height: 58)
                    .accessibilityElement()
                    .accessibilityLabel("\(ColorMath.word(near.item.color)). \(T("items.avoid", near.color.name))")
                ForEach((near.index + 1)..<max(type.avoid.count, near.index + 1), id: \.self) { _ in
                    Color.clear.frame(maxWidth: .infinity).frame(height: 1)
                }
            }
            .padding(.top, -10)
            .overlay(alignment: isLeft ? .topTrailing : .topLeading) {
                GeometryReader { proxy in
                    let step = (proxy.size.width + AvoidStrips.gap) / CGFloat(max(type.avoid.count, 1))
                    let free = CGFloat(isLeft ? type.avoid.count - near.index - 1 : near.index) * step - 10
                    // Dass ein Teil nah an der Farbe liegt, zeigt der Streifen auf seinem Foto.
                    Text(T("palette.avoid.sub"))
                        .quietText()
                        .minimumScaleFactor(0.7)
                        .frame(width: max(0, free), height: 72, alignment: .topLeading)
                        .offset(x: isLeft ? proxy.size.width - free : 0, y: -6)
                }
            }
        }
        .padding(.bottom, 8)
    }

    private func checkedItems(_ type: SeasonType) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("items.title")).sectionText()
            if items.isEmpty {
                Text(T("items.empty")).bodyText(Ink.quiet)
            } else {
                ForEach(items.prefix(3)) { CheckedRow(item: $0, type: type) }
                NavigationLink { CheckedItemsView(type: type) } label: { Text(T("items.all", items.count)).linkText() }
            }
            Button(T("check.title"), action: onCheck).linkText()
        }
    }

    private func compare(_ type: SeasonType, _ other: SeasonType) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("reading.neighbour", other.title)).sectionText()
            HStack(alignment: .top, spacing: 16) {
                ForEach([type, other]) { item in
                    VStack(spacing: 6) {
                        StripRail(colors: item.railOrder, height: 110, showsNames: false)
                        Text(item.title).quietText(14).multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            if let difference = ColorInsights.latestAnalysis(readings)?.runnerUpDifference, !difference.isEmpty {
                Text(SeasonType.localized(difference)).bodyText(Ink.quiet)
            }
        }
    }

    /// Schmuck, Make-up und Haar als kurze, feste Hinweise je Jahreszeit (keine KI).
    private func style(_ type: SeasonType) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("palette.style")).sectionText()
            TextBlock(title: T("reading.metal"), text: T("season.\(type.season.rawValue).metal"))
            TextBlock(title: T("palette.makeup"), text: T("season.\(type.season.rawValue).makeup"))
            TextBlock(title: T("palette.hair"), text: T("season.\(type.season.rawValue).hair"))
        }
    }

    private func share(_ type: SeasonType) {
        let card = ColorPassCard(type: type, status: ColorInsights.shortStatus(readings))
        guard let image = ShareImage.render(card, width: 393) else { return }
        payload = SharePayload(items: [image])
    }
}
