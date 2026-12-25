import SwiftUI
import SwiftData
import PhotoCore

/// Start: die eigenen Pflanzen als Fotos nebeneinander. Links groß die, die heute Wasser braucht, daneben die nächsten.
/// Darunter ein Satz und die eine Handlung des Tages: „Gegossen“.
struct StartView: View {
    let onScan: () -> Void
    /// Öffnet einen vorhandenen Fall (nicht die Kamera für einen neuen).
    let onOpenCase: (DoctorCase) -> Void
    let onGarden: () -> Void

    @Query(sort: \Specimen.createdAt, order: .reverse) private var specimens: [Specimen]
    @Query(sort: \DoctorCase.createdAt, order: .reverse) private var cases: [DoctorCase]
    @Environment(\.modelContext) private var context
    @Environment(\.herbToday) private var today
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(WaterDesk.self) private var desk
    /// Von Hand nach links geholte Pflanze (blasse schmale Spalte angetippt).
    @State private var focus: PersistentIdentifier?
    /// Gerade gegossene Pflanze: bleibt noch groß stehen, bis die Farbe oben angekommen ist.
    @State private var filling: PersistentIdentifier?
    /// Was Grau heißt, steht nur, bis zum ersten Mal „Gegossen“ getippt wurde.
    @AppStorage(Household.greyKnownKey) private var greyKnown = false

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    private var garden: [Specimen] { desk.sorted(specimens, now: today) }
    private var due: [Specimen] { Watering.dueToday(garden, now: today) }

    /// Die große Pflanze: gerade gegossen, sonst angetippt, sonst die am längsten fällige, sonst die nächste.
    private var main: Specimen? {
        let plants = garden
        return plants.first { $0.id == filling }
            ?? plants.first { $0.id == focus && Watering.dueToday([$0], now: today).count == 1 }
            ?? due.first
            ?? plants.first
    }

    /// Links die große, daneben höchstens zwei (bei sehr großer Schrift eine).
    private var shown: [Specimen] {
        guard let main else { return [] }
        return Array(([main] + garden.filter { $0.id != main.id }).prefix(isLarge ? 2 : 3))
    }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    photos(top: proxy.safeAreaInsets.top)
                        .frame(minHeight: isLarge ? 376 : 300, maxHeight: isLarge ? 376 : .infinity)
                    VStack(alignment: .leading, spacing: 0) { words }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 16)
                }
                .frame(minHeight: proxy.size.height + proxy.safeAreaInsets.top, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
            .ignoresSafeArea(edges: .top)
            .overlay(alignment: .top) { TopVeil(height: proxy.safeAreaInsets.top + 12) }
        }
        .herbSheet()
    }

    // MARK: Fotos

    @ViewBuilder private func photos(top: CGFloat) -> some View {
        if shown.isEmpty {
            empty(top: top)
        } else {
            GeometryReader { proxy in
                let widths = Self.widths(shown.count, total: proxy.size.width)
                HStack(spacing: 2) {
                    ForEach(Array(shown.enumerated()), id: \.element.id) { index, plant in
                        column(plant, isMain: index == 0, height: proxy.size.height, top: top)
                            .frame(width: widths[index])
                    }
                }
            }
        }
    }

    /// Breiten der Spalten: eine füllt alles, zwei teilen 60 zu 40, drei 50 zu 25 zu 25; dazwischen 2 Punkt.
    static func widths(_ count: Int, total: CGFloat) -> [CGFloat] {
        switch count {
        case ..<2: return [total]
        case 2:
            let first = ((total - 2) * 0.6).rounded()
            return [first, max(0, total - 2 - first)]
        default:
            let first = ((total - 4) * 0.5).rounded()
            let rest = max(0, (total - 4 - first) / 2)
            return [first, rest, rest]
        }
    }

    private func column(_ plant: Specimen, isMain: Bool, height: CGFloat, top: CGFloat) -> some View {
        let level = Watering.waterLevel(for: plant, now: today)
        let isDry = level == 0
        let ink = isDry ? Herb.ink : Color.white
        let day = Watering.dayText(for: plant, short: !isMain, now: today)
        return Button {
            if !isMain, isDry {
                withAnimation(.easeInOut(duration: 0.3)) { focus = plant.id; filling = nil }
            } else {
                onGarden()
            }
        } label: {
            WaterPhoto(image: PhotoCache.image(plant.photo), level: level)
                .overlay(alignment: .topLeading) {
                    if isMain, isDry, !greyKnown {
                        Text(T("start.grey"))
                            .herbFont(17, cap: 26)
                            .foregroundStyle(Herb.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, 16)
                            .padding(.top, top + 16)
                    }
                }
                .overlay(alignment: .bottomLeading) {
                    VStack(alignment: .leading, spacing: 4) {
                        if isMain {
                            // Bei sehr großer Schrift steht der Name schon im Satz darunter.
                            if !isLarge { Text(plant.displayName).herbFont(22).lineLimit(2).minimumScaleFactor(0.7) }
                        } else if isLarge {
                            Text(plant.displayName).herbFont(19, cap: 26).lineLimit(2).minimumScaleFactor(0.6)
                        } else {
                            // Der Name bleibt ganz im farbigen oder ganz im blassen Teil.
                            let part = height * CGFloat(isDry ? 1 : (level ?? 1))
                            UprightName(text: plant.displayName, length: min(230, max(84, part - 58)))
                        }
                        HStack(spacing: 5) {
                            if isMain, level != nil { Image(systemName: "drop") }
                            Text(day).lineLimit(isMain ? 2 : 1).minimumScaleFactor(0.6)
                        }
                        .herbFont(17, cap: 28)
                        .foregroundStyle(isDry ? Herb.water : ink)
                    }
                    .foregroundStyle(ink)
                    .multilineTextAlignment(.leading)
                    .padding(.leading, isMain ? 16 : 12)
                    .padding(.trailing, 6)
                    .padding(.bottom, 16)
                }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("water.a11y", plant.displayName, Watering.dayText(for: plant, now: today)))
        .accessibilityAddTraits(.isButton)
    }

    /// Noch keine Pflanze: ein Beispiel, als solches gekennzeichnet.
    private func empty(top: CGFloat) -> some View {
        WaterPhoto(image: PhotoCache.demo("demo-scan"), level: nil)
            .overlay(alignment: .bottomLeading) {
                ExamplePill().padding(20)
            }
            .accessibilityHidden(true)
    }

    // MARK: Satz und Knöpfe

    @ViewBuilder private var words: some View {
        if garden.isEmpty {
            title(T("start.question"))
            Text(T(specimens.isEmpty ? "start.empty.body" : "garden.empty"))
                .font(HerbFont.scaled(17))
                .foregroundStyle(Herb.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            caseRow
            Button(action: onScan) { Label(T(isLarge ? "scan.button" : "scan.title"), systemImage: "camera") }
                .buttonStyle(BlockButtonStyle())
                .padding(.top, 16)
        } else {
            if let main, filling == main.id, !due.isEmpty {
                title(T("start.watered.title", main.displayName))
            } else if let next = due.isEmpty ? nil : main {
                title(T("start.water.title", next.displayName))
            } else {
                title(T(garden.contains { Watering.wateredToday($0, now: today) } ? "start.done" : "start.today.none"))
                if let line = nextLine {
                    Text(line).font(HerbFont.scaled(17)).foregroundStyle(Herb.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 4)
                }
            }
            rows
            mainButton.padding(.top, 8)
            Button(action: onScan) { Label(T(isLarge ? "scan.button" : "scan.title"), systemImage: "camera") }
                .buttonStyle(OutlineButtonStyle())
                .padding(.top, 10)
        }
    }

    private func title(_ text: String) -> some View {
        PageTitle(text)
            .lineLimit(isLarge ? nil : 3)
            .minimumScaleFactor(0.8)
    }

    /// „Morgen: Basilikum“ oder „Montag: Farn, Basilikum“.
    private var nextLine: String? {
        guard let next = Watering.nextUp(garden, now: today) else { return nil }
        return T("start.next", Self.dayName(next.day, now: today), Watering.shortList(next.plants.map(\.displayName)))
    }

    static func dayName(_ day: Date, now: Date, calendar: Calendar = .current) -> String {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: day).day ?? 0
        if days == 1 { return T("water.tomorrow").sentenceStart }
        let style: Date.FormatStyle = days < 7 ? .dateTime.weekday(.wide) : .dateTime.day().month(.wide)
        return day.formatted(style.locale(PlantLanguage.locale)).sentenceStart
    }

    @ViewBuilder private var rows: some View {
        let more = garden.count - shown.count
        if !due.isEmpty, more > 0 {
            Button(action: onGarden) {
                HStack(spacing: 6) {
                    Text(TN("start.today.more", more, more)).fixedSize(horizontal: false, vertical: true)
                    Image(systemName: "chevron.right").font(HerbFont.scaled(13, weight: .semibold)).accessibilityHidden(true)
                }
                .font(HerbFont.scaled(15))
                .foregroundStyle(Herb.ink)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        if due.isEmpty || dueCase != nil { caseRow }
    }

    @ViewBuilder private var mainButton: some View {
        if let last = desk.recent.last, filling != nil || due.isEmpty {
            undoButton(last)
        } else if let next = main, !due.isEmpty {
            if let last = desk.recent.last { undoButton(last).padding(.bottom, 10) }
            Button { water(next) } label: { Label(T("watered.mark"), systemImage: "drop") }
                .buttonStyle(BlockButtonStyle(water: true))
                .accessibilityLabel(T("start.watered.a11y", next.displayName))
                .accessibilityIdentifier("start.watered")
        }
    }

    /// Nennt die Pflanze, sobald schon die nächste an der Reihe ist.
    private func undoButton(_ id: PersistentIdentifier) -> some View {
        let name = garden.first { $0.id == id }?.displayName ?? ""
        let isPrevious = main?.id != id
        return Button {
            filling = nil
            focus = id
            desk.undo(among: garden, context: context)
        } label: {
            Label(isPrevious ? T("undo.name", name) : T("undo"), systemImage: "arrow.uturn.backward")
        }
        .buttonStyle(OutlineButtonStyle())
        .accessibilityIdentifier("start.undo")
    }

    private func water(_ plant: Specimen) {
        let id = plant.id
        filling = id
        desk.water(plant, context: context, reduceMotion: reduceMotion)
        withAnimation(.easeInOut(duration: 0.3)) { greyKnown = true }
        Task {
            // Erst wenn die Farbe oben ist, kommt die nächste durstige Pflanze an die Reihe.
            try? await Task.sleep(for: .seconds(1.4))
            guard filling == id else { return }
            withAnimation(.easeInOut(duration: 0.35)) { filling = nil; focus = nil }
        }
    }

    // MARK: Offener Fall

    private var dueCase: DoctorCase? { cases.first { $0.isRecheckDue(now: today) } }
    /// Zuerst ein Fall, dessen Nachkontrolle fällig ist, sonst der neueste offene.
    private var openCase: DoctorCase? { dueCase ?? cases.first(where: \.isOpen) }

    @ViewBuilder private var caseRow: some View {
        if let item = openCase {
            Button { onOpenCase(item) } label: {
                HStack(spacing: 6) {
                    Text(caseText(item)).fixedSize(horizontal: false, vertical: true)
                    Image(systemName: "chevron.right").font(HerbFont.scaled(13, weight: .semibold)).accessibilityHidden(true)
                }
                .font(HerbFont.scaled(15))
                .foregroundStyle(Herb.ink)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private func caseText(_ item: DoctorCase) -> String {
        let name = item.diagnosis?.shownName ?? T("plant.generic")
        guard !item.isRecheckDue(now: today), let day = item.recheckAt else { return T("start.case.due", name) }
        return T("start.case.recheck", name, day.formatted(.dateTime.day().month(.wide).locale(PlantLanguage.locale)))
    }
}

extension String {
    /// Erster Buchstabe groß („morgen“ → „Morgen“), der Rest bleibt.
    var sentenceStart: String { prefix(1).uppercased() + dropFirst() }
}

/// Marke „Beispiel“ auf Fotos, die nicht vom Nutzer sind.
struct ExamplePill: View {
    var body: some View {
        Text(T("demo.pill"))
            .font(HerbFont.scaled(13, weight: .semibold))
            .foregroundStyle(Herb.shieldInk)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Capsule().fill(Color.white.opacity(0.92)))
    }
}
