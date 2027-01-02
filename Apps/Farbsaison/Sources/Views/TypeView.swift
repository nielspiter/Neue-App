import SwiftUI
import SwiftData
import PhotoCore

/// Start „Typ“: Name, Stand, alle zwölf Farben mit Namen in drei gleichen Reihen. Lang ist nur ein Streifen, der zu einem gemerkten Teil führt. Ein Knopf steht fest
/// über der Menüleiste. Wer weiter scrollt, findet den nächsten Schritt und den Nachbartyp.
struct TypeView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    @Query(sort: \CheckedItem.date, order: .reverse) private var items: [CheckedItem]
    @AppStorage(FavoriteColors.key) private var favorites = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var showManual = false
    @State private var saveFailed = false
    /// Dasselbe auf dem Blatt „Typ von Hand wählen“.
    @State private var manualFailed = false
    @State private var shown: NamedColor?

    let onScan: () -> Void
    let onCheck: () -> Void
    let onTest: () -> Void
    let onShow: (SeasonTab) -> Void

    /// Neue Gestaltung mit Stofflagen; bei den größten Schriften bleibt der bisherige Aufbau.
    private var showsLayers: Bool { LookVariant.shown(lookRaw) == .bold && !typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { proxy in
            if let reading = readings.first, showsLayers {
                layerPage(reading, size: proxy.size)
            } else if let reading = readings.first {
                page(reading, size: proxy.size)
            } else {
                ScrollView { welcome(height: min(300, max(150, proxy.size.height - 440))).padding(.bottom, Ink.gap) }
                    .clockGuard()
            }
        }
        .inkGround()
        .fullScreenCover(item: $shown) { ColorShowView(colors: shownPalette($0), start: $0) }
        .saveFailedAlert($saveFailed)
        .sheet(isPresented: $showManual) {
            ManualTypePicker { type in
                context.insert(TypeReading(manual: type))
                guard context.keep() else {
                    manualFailed = true
                    return
                }
                Achievements.evaluate(context: context, badges: badges)
                showManual = false
            }
            .saveFailedAlert($manualFailed)
        }
    }

    /// Zum Weiterwischen die Palette, aus der die Farbe stammt: die eigene, sonst die daneben gezeigte.
    private func shownPalette(_ color: NamedColor) -> [NamedColor] {
        let own: [NamedColor] = readings.first?.type.railOrder ?? []
        guard !own.contains(color), let other = ColorInsights.majority(readings)?.type.railOrder else { return own }
        return other.contains(color) ? other : own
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
                if let majority = ColorInsights.majority(readings) {
                    offer(majority, instead: reading)
                } else {
                    nextStep(reading.type)
                }
                if let other = ColorInsights.companion(readings) { neighbour(other) }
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
        let height = min(282, max(180, size.height - 416))
        let drops = Dictionary(uniqueKeysWithValues: pins.map { ($0.strip, height + 58) })
        return ZStack(alignment: .topLeading) {
            if !pins.isEmpty {
                HStack(spacing: 12) {
                    ForEach(pins) { pin in
                        ItemPhoto(item: pin.item)
                            .frame(maxWidth: .infinity)
                            .frame(height: 126)
                            .accessibilityElement()
                            .accessibilityLabel("\(ColorMath.word(pin.item.color)), \(pin.verdict.stage.title), \(pin.verdict.nearest.name)")
                    }
                }
                .padding(.top, height + 30)
            }
            StripRail(colors: type.railOrder, height: height, drops: drops, nameSize: 16, isEven: true) { shown = $0 }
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
        let step = ColorInsights.nextStep(confirmations: confirmations, hasPhoto: readings.contains { $0.photo != nil },
                                          isContested: ColorInsights.isContested(readings))
        VStack(alignment: .leading, spacing: 6) {
            Text(step.title).sectionText()
            Text(step.detail).bodyText(Ink.quiet)
            switch step {
            case .confirm:
                Button(T("next.confirm.go"), action: onScan).linkText()
                Button(T("test.entry"), action: onTest).linkText()
                ReminderRow()
            case .settle:
                Button(T("next.confirm.go"), action: onScan).linkText()
                Button(T("test.entry"), action: onTest).linkText()
            case .drape:
                Button(T("next.drape.go")) { onShow(.drape) }.linkText()
            case .colors:
                Button(T("next.colors.go")) { onShow(.palette) }.linkText()
            }
        }
    }

    // MARK: Neue Gestaltung: Stofflagen

    private func layerPage(_ reading: TypeReading, size: CGSize) -> some View {
        let majority: ColorInsights.Majority? = ColorInsights.majority(readings)
        return ScrollView {
            VStack(alignment: .leading, spacing: Ink.gap) {
                if let majority {
                    twoStacks(reading, majority, size: size)
                } else {
                    oneStack(reading.type, size: size).frame(minHeight: size.height - 76, alignment: .top)
                }
                Text(reading.type.short).bodyText()
                if majority == nil { nextStep(reading.type) }
                if let other = ColorInsights.companion(readings) { neighbour(other) }
                Text(T("honest.note")).quietText(13)
            }
            .padding(.horizontal, Ink.margin)
            .padding(.top, 3)
            .padding(.bottom, Ink.gap)
        }
        .clockGuard()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar(showsLine: false) {
                if let majority {
                    Button(T("test.entry"), action: onTest).buttonStyle(InkButtonStyle())
                    Button(T("reading.take.new", majority.type.title)) { take(majority, for: reading) }.buttonStyle(QuietButtonStyle())
                } else {
                    Button(T("check.title"), action: onCheck).buttonStyle(InkButtonStyle())
                }
            }
        }
    }

    private func oneStack(_ type: SeasonType, size: CGSize) -> some View {
        let pins: [PinnedItem] = PinnedItems.pair(items, type: type)
        let isSmall: Bool = size.height < 640
        // Titel, Stand, Satz, Hinweis und der feste Knopf brauchen den Rest der Höhe.
        let room: CGFloat = size.height - 76 - (isSmall ? 160 : 180)
        let layout = StapelLayout(count: type.railOrder.count, open: Set(pins.map(\.strip)), available: room)
        return VStack(alignment: .leading, spacing: 0) {
            Text(type.title).heroText(isSmall ? 32 : 40).lineLimit(1)
            Text(ColorInsights.shortStatus(readings)).bodyText(Ink.quiet)
            StapelView(colors: type.railOrder, favorites: favorites, layout: layout, pins: pins) { shown = $0 }
                .edgeToEdge()
                .padding(.top, isSmall ? 8 : 14)
            Text(fitText(type)).bodyText().fixedSize(horizontal: false, vertical: true).padding(.top, isSmall ? 8 : 12)
            Text(ColorInsights.firstSentence(T("honest.note"))).quietText(13).padding(.top, 3)
        }
    }

    /// Ein anderer Typ zeigte sich öfter: beide Paletten nebeneinander, links die gültige.
    private func twoStacks(_ reading: TypeReading, _ majority: ColorInsights.Majority, size: CGSize) -> some View {
        let isSmall: Bool = size.height < 640
        let room: CGFloat = size.height - 134 - (isSmall ? 207 : 244)
        let layout = StapelLayout(count: reading.type.railOrder.count, open: [], available: room)
        let width: CGFloat = (size.width - 2) / 2
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("majority.title")).heroText(isSmall ? 25 : 32).lineLimit(2).fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .top, spacing: 2) {
                stack(reading.type, layout: layout, inset: Ink.margin).frame(width: width)
                stack(majority.type, layout: layout, inset: 14).frame(width: width)
            }
            .edgeToEdge()
            .padding(.top, isSmall ? 6 : 14)
            Text(T("reading.stays", reading.type.title)).quietText().fixedSize(horizontal: false, vertical: true).padding(.top, isSmall ? 6 : 12)
            // Unten stehen die Haupt- und die Nebenaktion; was sonst noch geht, sind ruhige Zeilen.
            VStack(spacing: 0) {
                layerRow(T("next.confirm.go"), action: onScan)
                Rectangle().fill(Ink.line).frame(height: 1)
                layerRow(T("check.title"), action: onCheck)
            }
        }
    }

    private func layerRow(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(title).font(Face.font(17, .medium)).foregroundStyle(Ink.text).multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Ink.quiet).accessibilityHidden(true)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func stack(_ type: SeasonType, layout: StapelLayout, inset: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Text(type.title).font(Face.font(19, .semibold)).foregroundStyle(Ink.text)
                Text(ColorInsights.dayCount(readings, of: type)).quietText()
            }
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .padding(.leading, inset)
            .padding(.trailing, 6)
            .accessibilityElement(children: .combine)
            StapelView(colors: type.railOrder, favorites: favorites, layout: layout, inset: inset, spokenPrefix: type.title) { shown = $0 }
                .padding(.top, 8)
        }
    }

    private func take(_ majority: ColorInsights.Majority, for reading: TypeReading) {
        reading.choose(majority.type)
        guard context.keep() else {
            saveFailed = true
            return
        }
        Achievements.evaluate(context: context, badges: badges)
        Haptics.tick()
    }

    /// Ein anderer Typ zeigte sich klar häufiger. Gewechselt wird nur mit diesem Knopf.
    private func offer(_ majority: ColorInsights.Majority, instead reading: TypeReading) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("majority.title")).sectionText()
            Text(majority.text + " " + T("reading.stays", reading.type.title)).bodyText(Ink.quiet)
            Button(T("reading.take.new", majority.type.title)) { take(majority, for: reading) }.linkText()
            Button(T("next.confirm.go"), action: onScan).linkText()
            Button(T("test.entry"), action: onTest).linkText()
        }
    }

    private func neighbour(_ other: ColorInsights.Companion) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(other.title).sectionText()
            if !other.difference.isEmpty { Text(SeasonType.localized(other.difference)).bodyText(Ink.quiet) }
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
