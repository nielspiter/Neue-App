import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Start (Prüfen): die wichtigste Stelle als Foto der Wand mit altem und neuem Kringel, ein Satz dazu, wie dringend sie ist und
/// ein Knopf für das Kontrollfoto. Darunter die anderen Stellen. Beim allerersten Start: erst den Raum wählen.
struct HomeView: View {
    @Query(sort: \Spot.createdAt, order: .reverse) private var spots: [Spot]
    @Environment(ReminderCenter.self) private var reminders
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var pickerItem: PhotosPickerItem?
    @State private var photoFailed = false
    /// Nur damit „heute“ und „fällig“ nach Mitternacht stimmen.
    @State private var day = Date.now
    /// Der eben angetippte Raum: Der Kringel zieht sich darum, dann öffnet sich die Kamera.
    @State private var ringed: Room?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    /// Erster Start: Prüfung mit gewähltem Raum (der Raum geht als Angabe mit zur Einschätzung, wie bei Kontrollfotos).
    let onScanRoom: (Room) -> Void
    let onRecheck: (Spot) -> Void
    let onOpen: (Spot) -> Void
    /// Neue Gestaltung: gleich zur Mängelanzeige dieser Stelle.
    let onLetter: (Spot) -> Void
    /// Foto aus der Mediathek: startet die Prüfung direkt mit diesem Bild.
    let onPhoto: (UIImage, PhotoDate?) -> Void

    private var open: [Spot] { spots.filter { !$0.isResolved } }
    private var hero: Spot? { HomeHero.pick(spots, sensitive: AppRecipe.isSensitive) }

    /// Neue Gestaltung (`WandStart`); in den Bedienungshilfen-Größen bleibt der bisherige Aufbau.
    private var showsBold: Bool { LookVariant.shown(lookRaw) == .bold && !typeSize.isAccessibilitySize }

    var body: some View {
        let _ = day
        let hero = self.hero
        NavigationStack {
            Group {
                if showsBold, let hero { bold(hero) } else { classic(hero) }
            }
            .toolbar(.hidden, for: .navigationBar)
            .onNewDay { day = .now }
            .onChange(of: pickerItem) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self), let image = ImagePrep.downsampled(data: data) {
                        onPhoto(image, PhotoDate.read(from: data))
                    } else {
                        photoFailed = true
                    }
                    pickerItem = nil
                }
            }
            .alert(T("home.photoFailed"), isPresented: $photoFailed) { Button(T("common.ok"), role: .cancel) {} }
        }
    }

    private func classic(_ hero: Spot?) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if spots.isEmpty { firstStart } else if let hero { wall(hero) } else { allDone }
            }
            .padding(.horizontal, Style.gutter)
            .padding(.bottom, 24)
        }
        .softBottomEdge()
        .statusBarShield()
        .safeAreaInset(edge: .bottom, spacing: 0) { if let hero { recheckBar(hero) } }
        .wandBackground()
    }

    private func bold(_ spot: Spot) -> some View {
        WandStart(spot: spot, others: open.filter { $0.id != spot.id },
                  headline: Self.headline(spot, openCount: open.count, sensitive: AppRecipe.isSensitive),
                  status: status(spot), onOpen: onOpen, onRecheck: onRecheck, onLetter: onLetter) {
            if reminders.isDenied, open.contains(where: \.remindsMe) { ReminderHint().padding(.top, 14) }
            library
            privacy
        }
    }

    // MARK: Wiederkehrende Nutzung: die wichtigste Stelle groß

    @ViewBuilder private func wall(_ spot: Spot) -> some View {
        let timeline = spot.timeline
        let latest = timeline.last
        let before = spot.strictest?.base
        let comparable = Self.comparable(before, latest)
        let warning = self.warning(spot)
        // In den größten Schriften füllt schon ein Satz den Bildschirm: Im Ernstfall ist es die Warnung, das Foto folgt darunter.
        if let warning { warningFirst(spot, warning) }
        Button { onOpen(spot) } label: {
            WallPicture(image: latest?.photo.flatMap(UIImage.init(data:)), outline: latest?.outline, old: comparable ? before?.outline : nil, kind: spot.kind,
                        zoom: WallPicture.seriesZoom)
                .frame(height: typeSize.isAccessibilitySize ? 190 : 250)
                .padding(.horizontal, -Style.gutter)
        }
        .buttonStyle(.plain)
        .padding(.top, warning == nil ? 0 : 16)
        .accessibilityLabel(T("a11y.wall", spot.title))
        if let latest, latest.outline != nil {
            KringelLegend(old: comparable ? before.map { ComparePhoto.day($0) } : nil, now: ComparePhoto.day(latest)).padding(.top, 14)
        }
        if warning == nil {
            PageTitle(text: Self.headline(spot, openCount: open.count, sensitive: AppRecipe.isSensitive)).padding(.top, 14)
            if let level = HomeHero.urgency(spot, sensitive: AppRecipe.isSensitive) { urgencyRow(spot, level) }
        }
        Text(status(spot))
            .font(Style.text(17)).foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, warning == nil ? 0 : 14)
            .padding(.bottom, 20)
        let others = open.filter { $0.id != spot.id }
        if !others.isEmpty {
            Hairline()
            ForEach(others) { other in
                Button { onOpen(other) } label: { SpotRow(spot: other, last: other.id == others.last?.id) }.buttonStyle(.plain)
            }
        }
        if reminders.isDenied, open.contains(where: \.remindsMe) { ReminderHint().padding(.top, 14) }
        library
        privacy
    }

    /// Ernstfall in den größten Schriften, in beiden Gestaltungen; dieselbe Regel wie auf dem neuen Start (`Spot.isSerious`).
    private func warning(_ spot: Spot) -> RemovalDecision? {
        guard typeSize.isAccessibilitySize, let decision = AppRecipe.decision(for: spot), spot.isSerious(decision) else { return nil }
        return decision
    }

    /// „Im Wohnzimmer bitte nicht länger warten.“ und „Nicht selbst entfernen, Fachfirma holen.“ vor allem anderen.
    @ViewBuilder private func warningFirst(_ spot: Spot, _ decision: RemovalDecision) -> some View {
        PageTitle(text: T("home.hero.now", spot.room.inRoom), style: .title).padding(.top, 10).padding(.bottom, 10)
        NextStepBox(decision: decision)
        urgencyRow(spot, decision.urgency).padding(.top, 6)
        if spot.trend == .growing {
            Text(spot.trendLine)
                .font(Style.text(15, relativeTo: .subheadline, bold: true)).foregroundStyle(Style.warn)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
        }
    }

    private func urgencyRow(_ spot: Spot, _ level: Urgency) -> some View {
        Button { onOpen(spot) } label: {
            HStack(alignment: .firstTextBaseline, spacing: 9) {
                UrgencyDot(level: level)
                Text(level.title).font(Style.heading(17))
                Image(systemName: "chevron.right").font(.footnote.weight(.bold)).accessibilityHidden(true)
            }
            .foregroundStyle(level.tint)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("a11y.openSpot"))
    }

    /// Der gestrichelte Kringel gehört nur auf ein Foto mit gleichem Ausschnitt.
    private static func comparable(_ before: SpotCheck?, _ now: SpotCheck?) -> Bool {
        guard let old = before?.outline, let new = now?.outline else { return false }
        return old.isComparable(to: new)
    }

    /// Ein ganzer Satz: „Im Bad wirkt der Fleck größer.“ Ohne etwas Auffälliges: „3 Stellen unter Beobachtung.“
    static func headline(_ spot: Spot, openCount: Int, sensitive: Bool) -> String {
        switch HomeHero.reason(spot, sensitive: sensitive) {
        case .growing: return T(spot.kind == .crack ? "home.hero.growing.crack" : "home.hero.growing", spot.room.inRoom)
        case .now: return T("home.hero.now", spot.room.inRoom)
        case .returned: return T("home.hero.returned", spot.room.inRoom)
        case .due: return T("home.hero.due", spot.room.inRoom)
        case .watching: return openCount == 1 ? T("home.head.watching.one") : T("home.head.watching", "\(openCount)")
        }
    }

    /// Welche Stelle gemeint ist und wann das nächste Kontrollfoto dran ist.
    private func status(_ spot: Spot) -> String {
        let name = HomeHero.reason(spot, sensitive: AppRecipe.isSensitive) == .watching ? spot.title : spot.name
        if spot.isCheckDue { return T("home.due.line", name) }
        guard let date = spot.nextCheckAt else { return name }
        return T("home.next.line", name, date.dayAndMonth)
    }

    /// Der eine Knopf der Seite, immer zu sehen.
    private func recheckBar(_ spot: Spot) -> some View {
        BottomBar {
            Button { onRecheck(spot) } label: {
                // In den größten Schriften nur „Kontrollfoto“, damit das Wort nicht zerbricht.
                Label(typeSize.isAccessibilitySize ? T("spots.recheck") : T("home.due.button"), systemImage: "camera")
            }
            .buttonStyle(.chalkPrimary)
            .accessibilityLabel(T("a11y.recheck", spot.title))
        }
    }

    /// Alle Stellen sind erledigt.
    @ViewBuilder private var allDone: some View {
        PageTitle(text: T("home.head.none")).padding(.top, 20).padding(.bottom, 6)
        Text(T("home.allDone"))
            .font(Style.text(17)).foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 18)
        Hairline()
        ForEach(spots) { spot in
            Button { onOpen(spot) } label: { SpotRow(spot: spot, last: spot.id == spots.last?.id) }.buttonStyle(.plain)
        }
        library
        privacy
    }

    private var library: some View {
        PhotosPicker(selection: $pickerItem, matching: .images) { TextLink(text: T("home.library.link")) }
            .buttonStyle(.plain)
            .padding(.top, 10)
    }

    // MARK: Erster Start: Raum wählen

    @ViewBuilder private var firstStart: some View {
        PageTitle(text: T("home.first.question")).padding(.top, 20).padding(.bottom, 6)
        Text(T("home.first.hint"))
            .font(Style.text(17)).foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 18)
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10, alignment: .top), count: typeSize.isAccessibilitySize ? 1 : 2),
                  spacing: 14) {
            ForEach(Room.allCases) { room in
                Button { choose(room) } label: { RoomTile(room: room, ringed: ringed == room) }
                    .buttonStyle(.plain)
            }
        }
        library
        privacy
    }

    private func choose(_ room: Room) {
        guard ringed == nil else { return }
        Haptics.tick()
        guard !reduceMotion else { onScanRoom(room); return }
        withAnimation(.easeOut(duration: 0.3)) { ringed = room }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(340))
            onScanRoom(room)
            try? await Task.sleep(for: .milliseconds(500))
            ringed = nil
        }
    }

    private var privacy: some View {
        Text(T("home.privacy"))
            .font(Style.text(13, relativeTo: .footnote)).foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 14)
    }
}

/// Ein Raum zum Antippen: Zeichen in einem blassen Kringel, Name darunter. Angetippt zieht sich der blaue Kringel darüber.
/// Bei sehr großer Schrift steht der Name daneben.
private struct RoomTile: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let room: Room
    let ringed: Bool

    var body: some View {
        let large = typeSize.isAccessibilitySize
        let layout = large ? AnyLayout(HStackLayout(spacing: 16)) : AnyLayout(VStackLayout(spacing: 5))
        layout {
            Image(systemName: room.symbol)
                .font(.system(size: 21)).foregroundStyle(Style.ink)
                .frame(width: 66, height: 60)
                .background {
                    ZStack {
                        HandRing(width: 1.9, fullness: 2.1).fill(Style.mute.opacity(0.55))
                        HandRing(width: 3.6, fullness: 2.1, part: ringed ? 1 : 0).fill(Style.kringel)
                    }
                }
                .accessibilityHidden(true)
            Text(room.title)
                .font(Style.text(17)).foregroundStyle(Style.ink)
                .multilineTextAlignment(large ? .leading : .center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: large ? .leading : .center)
        .contentShape(Rectangle())
    }
}
