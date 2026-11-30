import SwiftUI
import SwiftData
import PhotoCore

/// "Palette": die 12 Farben des Typs (antippen = bildschirmfüllend zeigen), Farben zum Meiden,
/// Schmuck, Make-up und Haar in Kurzform, Farbpass zum Teilen und der Weg zum sicheren Typ.
struct PaletteView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    @State private var shown: ShownColor?
    @State private var showCheck = false
    let onScan: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let reading = readings.first {
                        paletteCard(reading.type)
                        checkCard
                        avoidCard(reading.type)
                        if let other = ColorInsights.latestAnalysis(readings)?.runnerUpType, other != reading.type {
                            compareCard(reading.type, other)
                        }
                        styleCard(reading.type)
                        passCard(reading.type)
                        SectionHeader(T("palette.path"))
                        RoadmapView(steps: milestones(reading.type))
                    } else {
                        EmptyStateView(systemImage: "swatchpalette", title: T("palette.empty.title"),
                                       message: T("palette.empty.body"), actionTitle: T("welcome.start"), action: onScan)
                            .padding(.top, 40)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.palette"))
            .fullScreenCover(item: $shown) { color in
                ColorShowView(color: color.value) { shown = nil }
            }
            .sheet(isPresented: $showCheck) {
                if let type = readings.first?.type { ColorCheckView(type: type) }
            }
        }
    }

    /// Kleidung, Stoff oder Lippenstift gegen die Palette prüfen (gerechnet, ohne KI).
    private var checkCard: some View {
        Button { showCheck = true } label: {
            Card(padding: 16) {
                HStack(spacing: 14) {
                    Image(systemName: "eyedropper.halffull")
                        .font(.title2)
                        .foregroundStyle(theme.onAccent)
                        .frame(width: 46, height: 46)
                        .background(Circle().fill(theme.gradient))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(T("check.title")).font(theme.font(.headline, weight: .semibold)).foregroundStyle(.primary)
                        Text(T("check.card")).font(theme.font(.subheadline)).foregroundStyle(.secondary).multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").foregroundStyle(.secondary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func paletteCard(_ type: SeasonType) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(type.title).font(theme.heading(.title2))
                        Text(T("palette.colors")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(T("palette.tap")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                    ForEach(Array(type.palette.enumerated()), id: \.offset) { _, color in
                        Button {
                            Haptics.tick()
                            shown = ShownColor(value: color)
                        } label: {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color(hex: color))
                                .aspectRatio(1, contentMode: .fit)
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Color.primary.opacity(0.1)))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(ColorMath.word(color))
                        .accessibilityHint(T("swatch.hint"))
                    }
                }
                Text(type.season.rules).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
    }

    private func avoidCard(_ type: SeasonType) -> some View {
        Card {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("palette.avoid")).font(theme.font(.headline, weight: .semibold))
                    Text(T("palette.avoid.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                HStack(spacing: 6) {
                    ForEach(Array(type.avoid.enumerated()), id: \.offset) { _, color in
                        SwatchView(color: color, size: 30)
                            .overlay(Rectangle().fill(Color.red.opacity(0.8)).frame(width: 2).rotationEffect(.degrees(45)))
                    }
                }
            }
        }
    }

    /// Haupttyp und Nachbartyp nebeneinander: Wo liegen die Unterschiede?
    private func compareCard(_ type: SeasonType, _ other: SeasonType) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("palette.compare")).font(theme.font(.headline, weight: .semibold))
                HStack(alignment: .top, spacing: 14) {
                    compareColumn(type)
                    Divider()
                    compareColumn(other)
                }
                if let difference = ColorInsights.latestAnalysis(readings)?.runnerUpDifference, !difference.isEmpty {
                    Text(difference).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            }
        }
    }

    private func compareColumn(_ type: SeasonType) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(type.title).font(theme.font(.subheadline, weight: .semibold)).lineLimit(2)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 4), spacing: 4) {
                ForEach(Array(type.palette.enumerated()), id: \.offset) { _, color in
                    Button {
                        shown = ShownColor(value: color)
                    } label: {
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(Color(hex: color))
                            .aspectRatio(1, contentMode: .fit)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(ColorMath.word(color))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Schmuck, Make-up und Haar als kurze, feste Hinweise je Jahreszeit (keine KI).
    private func styleCard(_ type: SeasonType) -> some View {
        let metal = ColorInsights.latestAnalysis(readings).map { T("metal.\($0.metal)") } ?? T("season.\(type.season.rawValue).metal")
        return Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("palette.style")).font(theme.font(.headline, weight: .semibold))
                styleRow("sparkle", T("reading.metal"), metal)
                styleRow("paintbrush.pointed.fill", T("palette.makeup"), T("season.\(type.season.rawValue).makeup"))
                styleRow("scissors", T("palette.hair"), T("season.\(type.season.rawValue).hair"))
            }
        }
    }

    private func styleRow(_ symbol: String, _ title: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol).foregroundStyle(theme.accent).frame(width: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(theme.font(.subheadline, weight: .semibold))
                Text(text).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func passCard(_ type: SeasonType) -> some View {
        let image = ShareImage.render(ColorPassCard(type: type, status: ColorInsights.status(readings)), width: 340)
        return Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("palette.pass")).font(theme.font(.headline, weight: .semibold))
                Text(T("palette.pass.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                if let image {
                    ShareLink(item: Image(uiImage: image), preview: SharePreview(type.title, image: Image(uiImage: image))) {
                        Label(T("palette.pass.share"), systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.secondary)
                    .simultaneousGesture(TapGesture().onEnded {
                        Achievements.mark(Achievements.sharedKey, context: context, badges: badges)
                    })
                }
            }
        }
    }

    // MARK: Weg zum sicheren Typ

    private func milestones(_ type: SeasonType) -> [RoadmapStep] {
        let defaults = UserDefaults.standard
        let confirmations = ColorInsights.confirmations(readings, for: type)
        let goals: [(String, Bool)] = [
            ("type", !readings.isEmpty),
            ("confirm", confirmations >= 2),
            ("drape", defaults.bool(forKey: Achievements.drapeKey)),
            ("neighbour", defaults.bool(forKey: Achievements.neighbourKey)),
            ("pass", defaults.bool(forKey: Achievements.sharedKey))
        ]
        let current = goals.firstIndex { !$0.1 }
        return goals.enumerated().map { index, goal in
            let state: RoadmapStep.Status = goal.1 ? .done : index == current ? .current : .upcoming
            var title: String?
            var action: (() -> Void)?
            if state == .current, goal.0 == "confirm" {
                title = T("next.confirm.go")
                action = onScan
            }
            return RoadmapStep(id: goal.0, title: T("path.\(goal.0)"), detail: T("path.\(goal.0).d"),
                               state: state, actionTitle: title, action: action)
        }
    }
}
