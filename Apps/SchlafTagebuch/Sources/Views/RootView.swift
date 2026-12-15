import SwiftUI
import SwiftData
import PhotoCore

/// Menü Nachtdruck (Abstimmung Claude + Astra, Runde 2): vier Text-Reiter Nacht · Tagebuch · Verlauf · Ich,
/// „Gute Nacht“ ist eine getrennte Hauptaktion auf der Seite Nacht (kein Mittelknopf).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AlarmEngine.self) private var engine
    @Environment(\.modelContext) private var context
    @State private var tab = "night"
    @State private var showNight = false
    @State private var morning: Night?
    @MainActor private static var didSeed = false

    var body: some View {
        NachtShell(selection: $tab, tabs: [
            ("night", T("tab.night")), ("diary", T("tab.diary")), ("trend", T("tab.trend")), ("me", T("tab.me"))
        ]) { id in
            switch id {
            case "diary": DiaryView(onOpen: { morning = $0 })
            case "trend": TrendView()
            case "me": ProfileScreen()
            default: NightHomeView(onSleep: { showNight = true }, onOpenNight: { morning = $0 })
            }
        }
        .fullScreenCover(isPresented: $showNight) {
            NightFlowView(onFinish: { night in
                showNight = false
                if let night { morning = night }
            })
        }
        .sheet(item: $morning) { night in
            MorningEntryView(night: night)
        }
        .onAppear(perform: prepareForScreenshots)
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab diary`, `-shotOpen morning|night`).
    private func prepareForScreenshots() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") { tab = start }
        if defaults.bool(forKey: "seedDemo"), !Self.didSeed,
           ((try? context.fetchCount(FetchDescriptor<Night>())) ?? 0) == 0 {
            Self.didSeed = true
            DemoNights.insert(into: context)
        }
        switch defaults.string(forKey: "shotOpen") {
        case "night": showNight = true
        case "morning":
            let latest = try? context.fetch(FetchDescriptor<Night>(sortBy: [SortDescriptor(\.bedtime, order: .reverse)])).first
            morning = latest
        default: break
        }
    }
}

/// Eigene Menüleiste: vier Wörter ohne Symbole, aktiver Reiter Mint mit Unterstreichung. Bei sehr großer Schrift
/// 2 × 2 statt einer Zeile, damit nichts abgeschnitten wird.
struct NachtShell<Content: View>: View {
    @Binding var selection: String
    let tabs: [(String, String)]
    @ViewBuilder let content: (String) -> Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 0) {
            content(selection)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            Rectangle().fill(Palette.line).frame(height: 1)
            Group {
                if typeSize.isAccessibilitySize {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 4) { items }
                } else {
                    HStack(spacing: 4) { items }
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
            .background(Palette.card.ignoresSafeArea(edges: .bottom))
        }
        .background(Palette.ground.ignoresSafeArea())
    }

    @ViewBuilder private var items: some View {
        ForEach(tabs.indices, id: \.self) { index in
            let id = tabs[index].0
            let title = tabs[index].1
            let on = id == selection
            Button { selection = id } label: {
                VStack(spacing: 4) {
                    Text(title)
                        .font(Typo.text(16, relativeTo: .subheadline, bold: on))
                        .foregroundStyle(on ? Palette.mint : Palette.ink)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.9)
                    Rectangle().fill(on ? Palette.accent : .clear).frame(height: 2)
                }
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(on ? [.isSelected, .isButton] : .isButton)
        }
    }
}
