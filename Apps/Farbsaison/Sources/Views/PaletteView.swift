import SwiftUI
import SwiftData
import PhotoCore

/// „Farben“: der Fächer, alle zwölf Farben mit Namen, Farben zum Meiden, gemerkte Teile, Nachbartyp,
/// Schmuck, Make-up und Haar in Kurzform und der Farbpass zum Teilen.
struct PaletteView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    @Query(sort: \CheckedItem.date, order: .reverse) private var items: [CheckedItem]
    @AppStorage(FavoriteColors.key) private var favorites = ""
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
                VStack(alignment: .leading, spacing: 10) {
                    Text(type.title).heroText()
                    Text(type.season.rules).bodyText(Ink.quiet)
                }
                grid(type)
                avoid(type)
                checkedItems(type)
                if let other = ColorInsights.latestAnalysis(readings)?.runnerUpType, other != type {
                    compare(type, other)
                }
                style(type)
                Button(T("palette.pass.share")) { share(type) }.buttonStyle(InkButtonStyle())
            }
            .padding(.horizontal, Ink.margin)
            .padding(.top, 20)
            .padding(.bottom, Ink.gap)
        }
        .clockGuard()
        .inkGround()
        .fullScreenCover(item: $shown) { ColorShowView(colors: type.palette, start: $0) }
        .sheet(item: $payload) { payload in
            ShareSheet(items: payload.items) { completed in
                if completed { Achievements.mark(Achievements.sharedKey, context: context, badges: badges) }
                self.payload = nil
            }
            .presentationDetents([.medium, .large])
        }
    }

    private func grid(_ type: SeasonType) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10, alignment: .top), count: 3), spacing: 18) {
            ForEach(FavoriteColors.sorted(type.palette, stored: favorites)) { color in
                NamedSwatch(color: color) { shown = color }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func avoid(_ type: SeasonType) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("palette.avoid")).sectionText()
            AvoidStrips(colors: type.avoid, height: 64, showsNames: true)
            Text(T("palette.avoid.sub")).bodyText(Ink.quiet)
        }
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
                        ColorFan(colors: item.palette, opens: false)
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
        let card = ColorPassCard(type: type, status: ColorInsights.status(readings))
        guard let image = ShareImage.render(card, width: 380) else { return }
        payload = SharePayload(items: [image])
    }
}
