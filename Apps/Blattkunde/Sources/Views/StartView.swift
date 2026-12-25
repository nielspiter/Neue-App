import SwiftUI
import SwiftData
import PhotoCore

/// Start: eine Pflanze, groß über die ganze Breite: die, die heute Wasser braucht, sonst die nächste.
/// Darunter ein Satz und die eine Handlung des Tages: „Gegossen“. Die übrigen stehen klein mit ihrem Wasserstand in einer Zeile.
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
    /// Pflanze, deren Gießen eben zurückgenommen wurde: Sie kommt wieder nach vorn.
    @State private var focus: PersistentIdentifier?
    /// Gerade gegossene Pflanze: bleibt noch groß stehen, bis die Farbe oben angekommen ist.
    @State private var filling: PersistentIdentifier?
    /// Was Grau heißt, steht nur da, bis zum ersten Mal „Gegossen“ getippt wurde.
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

    /// Alle außer der großen, die nächsten zuerst.
    private var others: [Specimen] { garden.filter { $0.id != main?.id } }
    /// Die große Pflanze ist heute dran (oder gerade gegossen worden): Dann nennt der Satz darunter ihren Namen.
    private var isTask: Bool { !due.isEmpty }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    photo
                        .frame(minHeight: isLarge ? 300 : 280, maxHeight: isLarge ? 300 : .infinity)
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

    // MARK: Foto

    @ViewBuilder private var photo: some View {
        if let main { hero(main) } else { empty }
    }

    /// Ist die Pflanze heute dran, steht nichts auf dem Foto: Name und Aufgabe stehen direkt darunter.
    private func hero(_ plant: Specimen) -> some View {
        let level = Watering.waterLevel(for: plant, now: today)
        return Button(action: onGarden) {
            WaterPhoto(image: PhotoCache.image(plant.photo), level: level, shade: isTask ? 0 : 0.6)
                .overlay(alignment: .bottomLeading) {
                    if !isTask { heroCaption(plant, hasPlan: level != nil) }
                }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("water.a11y", plant.displayName, Watering.dayText(for: plant, now: today)))
        .accessibilityAddTraits(.isButton)
    }

    private func heroCaption(_ plant: Specimen, hasPlan: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(plant.displayName).herbFont(28, cap: 40).lineLimit(2).minimumScaleFactor(0.7)
            HStack(spacing: 5) {
                if hasPlan { Image(systemName: "drop") }
                Text(Watering.dayText(for: plant, now: today)).lineLimit(1).minimumScaleFactor(0.7)
            }
            .herbFont(17, cap: 30)
        }
        .foregroundStyle(.white)
        .multilineTextAlignment(.leading)
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
    }

    /// Noch keine Pflanze: ein Beispiel, als solches gekennzeichnet.
    private var empty: some View {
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
            headline
            if !isLarge { hint }
            if !isTask || dueCase != nil { caseRow }
            mainButton.padding(.top, isTask ? 14 : 8)
            if isLarge { hint }
            gardenRow.padding(.top, 8)
        }
    }

    @ViewBuilder private var headline: some View {
        if isTask, let main {
            title(T(filling == main.id ? "start.watered.title" : "start.water.title", main.displayName))
        } else {
            title(T(garden.contains { Watering.wateredToday($0, now: today) } ? "start.done" : "start.today.none"))
        }
    }

    /// Höchstens eine ruhige Zeile: seit wann es fällig ist, was Grau heißt, oder wer am nächsten Gießtag zusammen dran ist.
    @ViewBuilder private var hint: some View {
        if let text = hintText {
            Text(text)
                .font(HerbFont.scaled(17))
                .foregroundStyle(Herb.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, isLarge ? 12 : 4)
        }
    }

    private var hintText: String? {
        guard isTask, let main else { return nextLine }
        if filling == main.id { return nil }
        if let days = Watering.daysUntilDue(main, now: today), days < 0 { return Watering.dayText(for: main, now: today).sentenceStart }
        return greyKnown ? nil : T("start.grey")
    }

    private func title(_ text: String) -> some View {
        PageTitle(text)
            .lineLimit(isLarge ? nil : 3)
            .minimumScaleFactor(0.8)
    }

    /// „Montag: Farn, Basilikum“. Ist es nur eine Pflanze, steht sie schon groß auf dem Foto.
    private var nextLine: String? {
        guard let next = Watering.nextUp(garden, now: today), next.plants.count > 1 else { return nil }
        return T("start.next", Self.dayName(next.day, now: today), Watering.shortList(next.plants.map(\.displayName)))
    }

    static func dayName(_ day: Date, now: Date, calendar: Calendar = .current) -> String {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: day).day ?? 0
        if days == 1 { return T("water.tomorrow").sentenceStart }
        let style: Date.FormatStyle = days < 7 ? .dateTime.weekday(.wide) : .dateTime.day().month(.wide)
        return day.formatted(style.locale(PlantLanguage.locale)).sentenceStart
    }

    /// Die übrigen Pflanzen, jede klein mit ihrem Wasserstand; führt in den Garten.
    @ViewBuilder private var gardenRow: some View {
        let count = others.count
        if count > 0 {
            Button(action: onGarden) {
                HStack(spacing: 12) {
                    if !isLarge {
                        HStack(spacing: 2) {
                            ForEach(others.prefix(3)) { plant in
                                WaterPhoto(image: PhotoCache.image(plant.photo), level: Watering.waterLevel(for: plant, now: today), shade: 0)
                                    .frame(width: 48, height: 56)
                            }
                        }
                    }
                    Text(TN("start.today.more", count, count)).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(HerbFont.scaled(13, weight: .semibold)).foregroundStyle(Herb.mute)
                        .accessibilityHidden(true)
                }
                .font(HerbFont.scaled(17))
                .foregroundStyle(Herb.ink)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    @ViewBuilder private var mainButton: some View {
        if let last = desk.recent.last, filling != nil || !isTask {
            undoButton(last)
        } else if !isTask {
            // Heute nichts zu gießen: Dann ist Bestimmen die Handlung. Sonst liegt es in der Mitte der Menüleiste.
            Button(action: onScan) { Label(T(isLarge ? "scan.button" : "scan.title"), systemImage: "camera") }
                .buttonStyle(OutlineButtonStyle())
        } else if let next = main {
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
