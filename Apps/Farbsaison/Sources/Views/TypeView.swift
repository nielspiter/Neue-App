import SwiftUI
import SwiftData
import PhotoCore

/// Start „Typ“: Name, Stand, vier Hauptfarben groß und die acht übrigen schmal. Passende gemerkte Teile hängen an ihrem Streifen, ein Knopf steht fest
/// über der Menüleiste. Wer weiter scrollt, findet den nächsten Schritt und den Nachbartyp.
struct TypeView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    @Query(sort: \CheckedItem.date, order: .reverse) private var items: [CheckedItem]
    @AppStorage(FavoriteColors.key) private var favorites = ""
    @State private var showManual = false
    @State private var shown: NamedColor?

    let onScan: () -> Void
    let onCheck: () -> Void
    let onTest: () -> Void
    let onShow: (SeasonTab) -> Void

    var body: some View {
        GeometryReader { proxy in
            if let reading = readings.first {
                page(reading, size: proxy.size)
            } else {
                ScrollView { welcome(height: min(300, max(150, proxy.size.height - 440))).padding(.bottom, Ink.gap) }
                    .clockGuard()
            }
        }
        .inkGround()
        .fullScreenCover(item: $shown) { ColorShowView(colors: readings.first?.type.railOrder ?? [], start: $0) }
        .sheet(isPresented: $showManual) {
            ManualTypePicker { type in
                context.insert(TypeReading(manual: type))
                try? context.save()
                Achievements.evaluate(context: context, badges: badges)
                showManual = false
            }
        }
    }

    // MARK: Noch kein Farbtyp

    private func welcome(height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            SeasonRails(height: height).edgeToEdge()
            Text(T("welcome.title")).heroText().padding(.top, 10)
            Text(T("welcome.sub")).bodyText(Ink.quiet)
            Button(T("welcome.start"), action: onScan).buttonStyle(InkButtonStyle()).padding(.top, 8)
            if !core.purchases.hasAccess {
                Text(T("welcome.free", core.gate.freeScansLeft)).quietText().frame(maxWidth: .infinity)
            }
            Button(T("test.entry.new"), action: onTest).linkText().frame(maxWidth: .infinity).padding(.top, 6)
            Button(T("welcome.manual")) { showManual = true }.linkText().frame(maxWidth: .infinity)
        }
        .padding(.horizontal, Ink.margin)
    }

    // MARK: Mit Farbtyp

    private func page(_ reading: TypeReading, size: CGSize) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Ink.gap) {
                // Unter dem Satz bleibt Luft bis zum Knopf; Weiteres beginnt erst darunter.
                header(reading, size: size)
                    .frame(minHeight: typeSize.isAccessibilitySize ? 0 : size.height - 76, alignment: .top)
                Text(reading.type.short).bodyText()
                nextStep(reading.type)
                if let analysis = ColorInsights.latestAnalysis(readings), let other = analysis.runnerUpType, other != reading.type {
                    neighbour(other, difference: analysis.runnerUpDifference)
                }
                Text(T("honest.note")).quietText(13)
            }
            .padding(.horizontal, Ink.margin)
            .padding(.top, 3)
            .padding(.bottom, Ink.gap)
        }
        .clockGuard()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar(showsLine: false) {
                Button(T("check.title"), action: onCheck).buttonStyle(InkButtonStyle())
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
    }

    private func header(_ reading: TypeReading, size: CGSize) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(reading.type.title).heroText().lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
            Text(ColorInsights.shortStatus(readings)).bodyText(Ink.quiet).padding(.top, 4)
            if typeSize.isAccessibilitySize {
                BandList(colors: reading.type.railOrder, favorites: favorites) { shown = $0 }.padding(.top, 16)
            } else {
                hanging(reading.type, size: size).padding(.top, 18)
            }
            Text(fitText(reading.type)).bodyText().padding(.top, 20)
        }
    }

    /// Die Leiste mit bis zu zwei Teilen: Jedes Foto liegt unter seinem verlängerten Streifen.
    private func hanging(_ type: SeasonType, size: CGSize) -> some View {
        let pins = PinnedItems.pair(items, type: type)
        let height = min(298, max(180, size.height - 400))
        let drops = Dictionary(uniqueKeysWithValues: pins.map { ($0.strip, height + 62) })
        return ZStack(alignment: .topLeading) {
            if !pins.isEmpty {
                HStack(spacing: 12) {
                    ForEach(pins) { pin in
                        ItemPhoto(item: pin.item)
                            .frame(maxWidth: .infinity)
                            .frame(height: 118)
                            .accessibilityElement()
                            .accessibilityLabel("\(ColorMath.word(pin.item.color)), \(pin.verdict.stage.title), \(pin.verdict.nearest.name)")
                    }
                }
                .padding(.top, height + 38)
            }
            StripRail(colors: type.railOrder, height: height, drops: drops, nameSize: 16,
                      main: PinnedItems.mainStrips(type, pinned: pins.map(\.strip))) { shown = $0 }
                .id("\(type.rawValue)-\(pins.map(\.strip))")
                .edgeToEdge()
        }
    }

    private func fitText(_ type: SeasonType) -> String {
        let count = PinnedItems.fitting(items, type: type).count
        switch count {
        case 0: return T("type.items.none")
        case 1: return T("type.items.one")
        default: return T("type.items", count)
        }
    }

    @ViewBuilder
    private func nextStep(_ type: SeasonType) -> some View {
        let confirmations = ColorInsights.confirmations(readings, for: type)
        let step = ColorInsights.nextStep(confirmations: confirmations, hasPhoto: readings.contains { $0.photo != nil })
        VStack(alignment: .leading, spacing: 6) {
            Text(step.title).sectionText()
            Text(step.detail).bodyText(Ink.quiet)
            switch step {
            case .confirm:
                Button(T("next.confirm.go"), action: onScan).linkText()
                Button(T("test.entry"), action: onTest).linkText()
                ReminderRow()
            case .drape:
                Button(T("next.drape.go")) { onShow(.drape) }.linkText()
            case .colors:
                Button(T("next.colors.go")) { onShow(.palette) }.linkText()
            }
        }
    }

    private func neighbour(_ other: SeasonType, difference: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("reading.neighbour", other.title)).sectionText()
            if !difference.isEmpty { Text(SeasonType.localized(difference)).bodyText(Ink.quiet) }
            Button(T("neighbour.compare")) { onShow(.drape) }.linkText()
        }
    }
}

/// Wer seinen Typ schon kennt, wählt ihn ohne Foto.
struct ManualTypePicker: View {
    @Environment(\.dismiss) private var dismiss
    let onPick: (SeasonType) -> Void

    var body: some View {
        NavigationStack {
            List {
                ForEach(Season.allCases) { season in
                    Section(season.title) {
                        ForEach(SeasonType.allCases.filter { $0.season == season }) { type in
                            Button { onPick(type) } label: { row(type) }
                        }
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle(T("manual.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
        .tint(Ink.text)
    }

    private func row(_ type: SeasonType) -> some View {
        HStack(spacing: 14) {
            StripRail(colors: type.railOrder, height: 44, showsNames: false).frame(width: 84).allowsHitTesting(false).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(type.title).bodyText(weight: .semibold)
                Text(type.short).quietText(14)
            }
        }
    }
}

/// Erinnerung an das Bestätigungs-Selfie. Zeigt nur dann „geplant“, wenn iOS die Mitteilung wirklich vorgemerkt hat.
struct ReminderRow: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var state: ConfirmReminder.State = .none

    var body: some View {
        Group {
            switch state {
            case .none:
                Button(T("next.remind")) { Task { state = await ConfirmReminder.schedule() } }.linkText()
            case .planned(let date):
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("next.remind.on", date.dayMonth)).quietText()
                    Button(T("next.remind.off")) {
                        ConfirmReminder.cancel()
                        state = .none
                    }
                    .linkText()
                }
            case .denied:
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("next.remind.denied")).quietText()
                    Button(T("settings.open")) {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                    .linkText()
                }
            }
        }
        .task { state = await ConfirmReminder.current() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { state = await ConfirmReminder.current() } }
        }
    }
}
