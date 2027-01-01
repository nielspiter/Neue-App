import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Garten“: Umschalter Garten · Herbar, darunter die eigenen Fotos als Wand. Im Garten zeigt jedes Foto seinen Wasserstand,
/// im Herbar steht es voll in Farbe mit dem Giftschild.
struct GardenView: View {
    let onScan: () -> Void
    /// „garden“ oder „herbar“.
    @Binding var register: String
    @Query(sort: \Specimen.createdAt, order: .reverse) private var specimens: [Specimen]
    /// Soll V2: nur Pflanzen zeigen, die für jemanden im Haushalt giftig oder unbekannt sind.
    @State private var onlyRisky = false
    @State private var showsLight = false
    @State private var adds = false
    /// Mitteilungen in iOS verboten (Blattkunde-P4): ehrlicher Hinweis mit Weg in die Einstellungen.
    @AppStorage(Household.blockedKey) private var remindersBlocked = false
    /// Nur für Bildschirmfotos (`-shotNotifDenied YES`): Hinweis zeigen, ohne etwas zu speichern.
    @State private var shotHint = ReminderAccess.simulatesDenied
    @Environment(\.scenePhase) private var scenePhase
    /// Nur für Bildschirmfotos (`-shotDetail YES`): öffnet die Pflanze mit eigenem Namen.
    @State private var shotSpecimen: Specimen?
    @MainActor private static var didOpenShot = false
    @Environment(\.herbToday) private var today
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(WaterDesk.self) private var desk
    /// Haushalt im Profil geändert: Filter und Hinweise sofort neu zeichnen.
    @AppStorage(Household.revisionKey) private var householdRevision = 0

    private var isGarden: Bool { register == "garden" }
    private var garden: [Specimen] { desk.sorted(specimens, now: today) }
    /// Nur Bestimmtes gehört ins Herbar; von Hand Angelegtes steht im Garten.
    private var herbar: [Specimen] { specimens.filter(\.isIdentified) }

    /// Der Filter wirkt nur, solange jemand im Haushalt lebt, für den Gift-Hinweise zählen (sonst ist auch der Schalter weg).
    private var filters: Bool { householdRevision >= 0 && onlyRisky && Household.hasMembers }

    private var shown: [Specimen] {
        let base = isGarden ? garden : herbar
        guard filters else { return base }
        return base.filter { Household.needsCaution($0) }
    }

    private var emptyText: String {
        if filters && !(isGarden ? garden : herbar).isEmpty { return T("garden.filter.empty") }
        return isGarden ? T("garden.empty") : T("herbar.empty")
    }

    private var title: String {
        if isGarden { return garden.isEmpty ? T("garden.title") : WaterSummary.sentence(for: garden, now: today) }
        let count = herbar.count
        return count == 0 ? T("garden.tab.herbar") : TN("herbar.count", count, count)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 12) {
                        PageTitle(title)
                        controls
                        if remindersBlocked || shotHint {
                            NotificationsBlockedHint(onDismiss: { remindersBlocked = false; shotHint = false })
                        }
                        if isGarden, desk.recent.last != nil {
                            Button { desk.undo(among: specimens, context: context) } label: {
                                Label(undoTitle, systemImage: "arrow.uturn.backward")
                            }
                            .buttonStyle(OutlineButtonStyle())
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 14)
                    if shown.isEmpty {
                        emptyState
                    } else if isGarden {
                        gardenWall
                        if shown.contains(where: { $0.waterEveryDays > 0 || $0.fertilizeEveryDays > 0 }) {
                            WeekStrip(plants: shown, today: today)
                                .padding(.horizontal, 20)
                                .padding(.top, 24)
                        }
                    } else {
                        PhotoWall(items: shown, height: typeSize.isAccessibilitySize ? 300 : 240) { herbarTile($0) }
                    }
                    if isGarden {
                        Button { adds = true } label: { ArrowRow(title: T("add.title"), symbol: "plus") }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("garden.add")
                            .padding(.horizontal, 20)
                            .padding(.top, 8)
                        Button { showsLight = true } label: { ArrowRow(title: T("light.open"), symbol: "sun.max") }
                            .buttonStyle(.plain)
                            .padding(.horizontal, 20)
                    }
                }
                .padding(.bottom, 110)
            }
            // Nur für Bildschirmfotos (`-shotGardenEnd YES`): beginnt unten, beim Wochenstreifen.
            .defaultScrollAnchor(UserDefaults.standard.bool(forKey: "shotGardenEnd") ? .bottom : nil)
            .herbSheet()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showsLight) { LightMeterView() }
            .sheet(isPresented: $adds) { AddPlantView() }
            .navigationDestination(item: $shotSpecimen) { SpecimenDetailView(specimen: $0) }
            .onChange(of: specimens.count, initial: true) { _, _ in openShotDetail() }
            .onChange(of: scenePhase) { _, phase in
                // Zurück aus den Einstellungen: ist es jetzt erlaubt, verschwindet der Hinweis.
                guard phase == .active, remindersBlocked else { return }
                Task { if await ReminderAccess.promise() != .none { remindersBlocked = false } }
            }
        }
    }

    private var undoTitle: String {
        T("undo.name", specimens.first { $0.id == desk.recent.last }?.displayName ?? "")
    }

    private var controls: some View {
        Adaptive(spacing: 10) {
            RegisterTabs(selection: $register, tabs: [("garden", T("garden.tab.garden")), ("herbar", T("garden.tab.herbar"))])
            if householdRevision >= 0, Household.hasMembers {
                Button {
                    Haptics.tick()
                    onlyRisky.toggle()
                } label: {
                    Label(T("garden.filter.short"), systemImage: onlyRisky ? "exclamationmark.triangle.fill" : "exclamationmark.triangle")
                        .font(HerbFont.scaled(15, weight: .semibold))
                        .lineLimit(1)
                        .fixedSize()
                        .foregroundStyle(onlyRisky ? Color.white : Herb.ink)
                        .padding(.horizontal, 16)
                        .frame(minHeight: 44)
                        .background(Capsule().fill(onlyRisky ? Herb.toxic : Herb.card))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("garden.filter.risky"))
                .accessibilityAddTraits(onlyRisky ? .isSelected : [])
            }
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(emptyText)
                .font(HerbFont.scaled(17))
                .foregroundStyle(Herb.mute)
                .fixedSize(horizontal: false, vertical: true)
            if !filters {
                Button(action: onScan) { Label(T("scan.title"), systemImage: "camera") }
                    .buttonStyle(OutlineButtonStyle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 6)
    }

    /// Ist heute etwas zu gießen, steht die erste fällige Pflanze groß über die ganze Breite, die übrigen darunter zu zweit.
    @ViewBuilder private var gardenWall: some View {
        let plants = shown
        let isLarge = typeSize.isAccessibilitySize
        let leads = plants.first.map { desk.isRecent($0) || !Watering.dueToday([$0], now: today).isEmpty } ?? false
        VStack(spacing: 2) {
            if leads, let first = plants.first {
                gardenTile(first, nameSize: 28).frame(height: isLarge ? 380 : 320)
            }
            let wall = leads ? Array(plants.dropFirst()) : plants
            let left = Set(stride(from: 0, to: wall.count, by: 2).map { wall[$0].id })
            PhotoWall(items: wall, height: isLarge ? 330 : 260) { plant in
                gardenTile(plant, inset: isLarge || left.contains(plant.id) ? 20 : 14)
            }
        }
    }

    /// Foto mit Wasserstand; fällige Pflanzen tragen ihren eigenen Knopf „Gegossen“.
    /// Am linken Rand beginnt die Schrift genau unter der Überschrift (`inset` 20).
    private func gardenTile(_ plant: Specimen, nameSize: CGFloat = 19, inset: CGFloat = 20) -> some View {
        let isDue = !Watering.dueToday([plant], now: today).isEmpty
        return NavigationLink {
            SpecimenDetailView(specimen: plant)
        } label: {
            WaterTile(specimen: plant, leavesRoom: isDue, nameSize: nameSize, inset: inset)
        }
        .buttonStyle(.plain)
        .overlay(alignment: .bottomLeading) {
            if isDue {
                WaterPill(name: plant.displayName) {
                    desk.water(plant, context: context, reduceMotion: reduceMotion)
                }
                .padding(inset)
            }
        }
    }

    private func herbarTile(_ specimen: Specimen) -> some View {
        NavigationLink {
            SpecimenDetailView(specimen: specimen)
        } label: {
            ShieldTile(name: specimen.displayName, photo: PhotoCache.image(specimen.photo), toxicity: specimen.analysis?.shownToxicity ?? .unknown)
        }
        .buttonStyle(.plain)
    }

    private func openShotDetail() {
        guard UserDefaults.standard.bool(forKey: "shotDetail"), !Self.didOpenShot,
              let plant = specimens.filter(\.inGarden).min(by: { $0.number < $1.number }) else { return }
        Self.didOpenShot = true
        // Eigener Name wie ihn ein Nutzer eintippt (Blattkunde-P8); nur für dieses Bildschirmfoto.
        if plant.nickname.isEmpty {
            plant.nickname = T("demo.nickname")
            plant.place = T("demo.place")
        }
        shotSpecimen = plant
    }
}

/// Gartenpflanze auf der Fotowand: Wasserstand, Name, nächster Gießtag, dazu Düngen, wenn es an der Reihe ist.
struct WaterTile: View {
    let specimen: Specimen
    /// Platz für den Knopf „Gegossen“ freihalten.
    let leavesRoom: Bool
    var nameSize: CGFloat = 19
    var inset: CGFloat = 20
    @Environment(\.herbToday) private var today

    var body: some View {
        let level = Watering.waterLevel(for: specimen, now: today)
        let day = Watering.dayText(for: specimen, now: today)
        let feeds = Watering.needsFeeding(specimen, now: today)
        WaterPhoto(image: PhotoCache.image(specimen.currentPhoto), level: level)
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 2) {
                    // Über dem Namen: So stehen Name und Tag auf Nachbarfotos immer auf derselben Höhe.
                    if feeds { Label(T("fertilize.today"), systemImage: "leaf") }
                    Text(specimen.displayName).herbFont(nameSize, cap: 36).lineLimit(2).minimumScaleFactor(0.7)
                    DropDay(text: day, hasPlan: level != nil)
                }
                .font(HerbFont.scaled(15, weight: .semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, inset)
                .padding(.bottom, leavesRoom ? inset + 54 : 16)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("water.a11y", specimen.displayName, day) + (feeds ? ", " + T("fertilize.today") : ""))
    }
}

/// Foto voll in Farbe mit Name und Giftschild: Herbar, Profil.
struct ShieldTile: View {
    let name: String
    let photo: UIImage?
    let toxicity: Toxicity
    var nameSize: CGFloat = 19
    var inset: CGFloat = 14

    var body: some View {
        WaterPhoto(image: photo, level: nil, shade: 0.7)
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(name).herbFont(nameSize, cap: 32).foregroundStyle(.white).lineLimit(2).minimumScaleFactor(0.7)
                    ToxicShield(toxicity)
                }
                .multilineTextAlignment(.leading)
                .padding(.horizontal, inset)
                .padding(.bottom, 12)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(name + ", " + toxicity.shieldText)
    }
}

/// Hinweis, wenn iOS Mitteilungen verbietet (Blattkunde-P4): sagt ehrlich, dass keine Erinnerung kommt, und öffnet die Einstellungen.
struct NotificationsBlockedHint: View {
    var onDismiss: (() -> Void)?
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "bell.slash")
                    .font(HerbFont.scaled(15, weight: .medium))
                    .foregroundStyle(Herb.warn)
                Text(T("notif.denied.title"))
                    .font(HerbFont.scaled(15, weight: .semibold))
                    .foregroundStyle(Herb.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if let onDismiss {
                    Button(action: onDismiss) {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Herb.mute)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("notif.denied.dismiss"))
                }
            }
            Text(T("notif.denied.body", AppRecipe.displayName))
                .font(HerbFont.scaled(14))
                .foregroundStyle(Herb.mute)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            } label: {
                Text(T("notif.denied.open"))
                    .font(HerbFont.scaled(15, weight: .semibold))
                    .foregroundStyle(Herb.jade)
                    .frame(minHeight: 44)
            }
            .buttonStyle(.plain)
            .padding(.top, 2)
            .accessibilityIdentifier("notif.openSettings")
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Herb.radius, style: .continuous).fill(Herb.card))
    }
}

/// Umschalter Garten · Herbar.
struct RegisterTabs: View {
    @Binding var selection: String
    let tabs: [(id: String, title: String)]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs.indices, id: \.self) { index in
                let tab = tabs[index]
                let selected = tab.id == selection
                Button { selection = tab.id } label: {
                    Text(tab.title)
                        .font(HerbFont.scaled(15, weight: selected ? .semibold : .medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(selected ? Herb.ink : Herb.mute)
                        .padding(.horizontal, 6)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background { if selected { Capsule().fill(Herb.raised).padding(3) } }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .background(Capsule().fill(Herb.card))
    }
}

/// Satz über dem Garten: „Heute 2 Pflanzen gießen“ oder der nächste Gießtag dieser Woche.
enum WaterSummary {
    static func sentence(for plants: [Specimen], now: Date = .now) -> String {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        // Jede Pflanze zählt nur an ihrem nächsten Gießtag; überfällige zählen für heute.
        let dueDays: [Date] = plants.compactMap { plant in
            guard let due = Watering.nextDue(for: plant) else { return nil }
            return max(calendar.startOfDay(for: due), today)
        }
        for day in Watering.weekDays(now: now) where day >= today {
            let count = dueDays.filter { $0 == day }.count
            guard count > 0 else { continue }
            if day == today { return TN("garden.summary.today", count, count) }
            let name = day.formatted(Date.FormatStyle.plant().weekday(.wide))
            return TN("garden.summary.day", count, name, count)
        }
        return T("garden.summary.none")
    }
}

/// Beleg im Detail: Etikett, Gift-Felder, Pflege; gegossen, Gießabstand, in den Garten, Etikett teilen (Soll V4), löschen.
struct SpecimenDetailView: View {
    @Bindable var specimen: Specimen
    @State private var asksWatered = false
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var confirmDelete = false
    @State private var showsLight = false
    @State private var showsCamera = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.herbToday) private var today
    /// Etikett als Bild zum Teilen; wird nur neu gezeichnet, wenn sich Name oder Sprache ändert.
    @State private var labelImage: UIImage?
    @State private var showsAllHistory = false
    @State private var deleted = false
    /// Eben entfernt, jüngste zuletzt: „Rückgängig“ bleibt stehen, solange die Seite offen ist.
    @State private var removedPhotos: [FollowUp] = []
    @State private var removedEvents: [CareEvent] = []
    /// Kurze Bestätigung nach dem Tippen (Blattkunde-D16): „Heute gegossen“ bzw. „Gedüngt“.
    @State private var confirmed: CareEvent.Kind?

    private func flash(_ kind: CareEvent.Kind) {
        confirmed = kind
        Task {
            try? await Task.sleep(for: .seconds(1.6))
            if confirmed == kind { withAnimation(.easeOut(duration: 0.2)) { confirmed = nil } }
        }
    }

    var body: some View {
        PhotoPage(headerHeight: 320) { _ in
            photo
        } content: {
            VStack(alignment: .leading, spacing: 0) {
                if let analysis = specimen.analysis {
                    ToxicBand(analysis)
                }
                VStack(alignment: .leading, spacing: 28) {
                    if specimen.analysis == nil { UnidentifiedNote() }
                    if specimen.inGarden { waterButton }
                    PhotoHistory(specimen: specimen, onAdd: { showsCamera = true }, onRemove: removePhoto)
                    if !removedPhotos.isEmpty { undoButton("detail.photo.undo", action: restorePhoto) }
                    if specimen.inGarden { waterBlock }
                    if let analysis = specimen.analysis { careBlock(analysis.shown.care) }
                    nameBlock
                    if !specimen.careLog.isEmpty || !removedEvents.isEmpty { historyBlock }
                    if let analysis = specimen.analysis { facts(analysis) }
                    buttons
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 110)
            }
        }
        .onAppear(perform: renderLabel)
        .onChange(of: specimen.displayName) { _, _ in renderLabel() }
        .onDisappear { if !deleted { save() } }
        .toolbarBackground(.hidden, for: .navigationBar)
        .fullScreenCover(isPresented: $showsCamera) {
            PhotoCapture { image in
                showsCamera = false
                guard let image else { return }
                guard let photo = PhotoStore.jpeg(image) else {
                    Sicherungsfehler.zeigenFotoFehler()
                    return
                }
                specimen.laterPhotos.append(FollowUp(date: .now, photo: photo))
                save()
            }
            .ignoresSafeArea()
        }
        .modifier(LastWateredQuestion(isPresented: $asksWatered) { moveToGarden(true, wateredDaysAgo: $0) })
        .sheet(isPresented: $showsLight) { LightMeterView(target: specimen.analysis?.care.lightLevel ?? -1, plantName: specimen.displayName) }
    }

    /// Das Foto mit Wasserstand (nur im Garten), Name groß darauf.
    private var photo: some View {
        let level = specimen.inGarden ? Watering.waterLevel(for: specimen, now: today) : nil
        return WaterPhoto(image: PhotoCache.image(specimen.currentPhoto), level: level)
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(specimen.displayName)
                        .herbFont(36, cap: 46)
                        .tracking(-0.8)
                        .lineLimit(3)
                        .minimumScaleFactor(0.6)
                        .accessibilityAddTraits(.isHeader)
                    if specimen.inGarden {
                        DropDay(text: Watering.dayText(for: specimen, now: today), hasPlan: level != nil)
                            .herbFont(17, cap: 28)
                    }
                }
                .foregroundStyle(.white)
                .padding(20)
            }
    }

    /// Belegnummer, botanischer Name, Familie und wie sicher die Bestimmung war.
    private func facts(_ analysis: PlantID) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            if !analysis.botanicalName.isEmpty { Text(analysis.botanicalName).italic().foregroundStyle(Herb.ink) }
            if !analysis.family.isEmpty { Text(T("result.family", analysis.family)) }
            Text(T("conf.a11y", Certainty.label(analysis.confidenceLevel)))
            Text(SpecimenLabelCard.number(specimen))
        }
        .font(HerbFont.scaled(15))
        .foregroundStyle(Herb.mute)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private var buttons: some View {
        VStack(spacing: 10) {
            Button { showsLight = true } label: {
                Label(T("light.open.plant"), systemImage: "sun.max")
            }
            .buttonStyle(OutlineButtonStyle())
            if let labelImage {
                let image = Image(uiImage: labelImage)
                ShareLink(item: image, preview: SharePreview(specimen.displayName, image: image)) {
                    Label(T("detail.share"), systemImage: "square.and.arrow.up")
                }
                .buttonStyle(OutlineButtonStyle())
            }
            // Ohne Bestimmung steht die Pflanze nur im Garten: Herausnehmen hieße, sie zu verlieren. Dafür gibt es „Löschen“.
            if specimen.isIdentified || !specimen.inGarden {
                Button {
                    if !specimen.inGarden && specimen.waterEveryDays > 0 { asksWatered = true } else { moveToGarden(!specimen.inGarden) }
                } label: {
                    Label(specimen.inGarden ? T("detail.remove.garden") : T("detail.add.garden"),
                          systemImage: specimen.inGarden ? "minus" : "plus")
                }
                .buttonStyle(OutlineButtonStyle())
            }
            Button(role: .destructive) { confirmDelete = true } label: {
                Text(T("detail.delete")).font(HerbFont.text(15)).frame(maxWidth: .infinity, minHeight: 44)
            }
            .confirmationDialog(T("detail.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("detail.delete"), role: .destructive) {
                    // Erst die Seite schließen, dann löschen: Auf der Seite darf kein gelöschter Beleg mehr stehen.
                    deleted = true
                    dismiss()
                    let store = context
                    let item = specimen
                    Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(450))
                        store.delete(item)
                        guard store.sichern() else {
                            Sicherungsfehler.zeigenNichtGeloescht()
                            return
                        }
                        await Watering.scheduleAll(context: store)
                    }
                }
            }
        }
    }

    /// `daysAgo` = vor so vielen Tagen gegossen; `nil` = nicht angegeben.
    private func moveToGarden(_ on: Bool, wateredDaysAgo daysAgo: Int? = nil) {
        withAnimation(.easeInOut(duration: 0.3)) {
            specimen.setInGarden(on)
            if let daysAgo { specimen.begin(wateredDaysAgo: daysAgo) }
        }
        save()
        Task {
            if on { await Watering.offerRemindersIfNeeded() }
            await Watering.scheduleAll(context: context)
        }
    }

    /// Eigener Name und Standort (Blattkunde-P8): zwei gleiche Pflanzen bleiben unterscheidbar; Garten und Mitteilung zeigen den Namen.
    private var nameBlock: some View {
        Sheet {
            FieldLabel(T("detail.name"))
            TextField(specimen.analysis?.commonName ?? T("plant.generic"), text: $specimen.nickname)
                .font(HerbFont.scaled(16))
                .textInputAutocapitalization(.sentences)
                .submitLabel(.done)
                .onSubmit { save() }
                .accessibilityIdentifier("detail.nickname")
                .padding(.top, 4)
            HairLine().padding(.vertical, 8)
            FieldLabel(T("detail.place"))
            TextField(T("detail.place.hint"), text: $specimen.place)
                .font(HerbFont.scaled(16))
                .submitLabel(.done)
                .onSubmit { save() }
                .padding(.top, 4)
        }
    }

    private func removePhoto(_ item: FollowUp) {
        specimen.laterPhotos.removeAll { $0 == item }
        removedPhotos.append(item)
        save()
    }

    private func restorePhoto() {
        guard let item = removedPhotos.popLast() else { return }
        specimen.laterPhotos.append(item)
        save()
    }

    private func restoreEvent() {
        guard let event = removedEvents.popLast() else { return }
        Watering.restore(event, to: specimen)
        save()
    }

    private func undoButton(_ identifier: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { Label(T("undo"), systemImage: "arrow.uturn.backward") }
            .buttonStyle(OutlineButtonStyle())
            .accessibilityIdentifier(identifier)
    }

    @discardableResult
    private func save() -> Bool {
        let isSaved = context.sichernOderMelden()
        Task { await Watering.scheduleAll(context: context) }
        return isSaved
    }

    /// Pflegeverlauf (Blattkunde-P7): bleibt nach Neustart erhalten. Jeder Eintrag lässt sich entfernen, falls er falsch abgehakt wurde.
    private var historyBlock: some View {
        let log = specimen.careLog
        return Sheet {
            SectionTitle(T("detail.history")).padding(.bottom, 4)
            ForEach(showsAllHistory ? log : Array(log.prefix(6))) { event in
                HStack(spacing: 10) {
                    Image(systemName: event.kind == .water ? "drop.fill" : "leaf.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(event.kind == .water ? Herb.water : Herb.jade)
                        .frame(width: 18)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(event.kind == .water ? T("history.water") : T("history.fertilize"))
                            .font(HerbFont.text(15)).foregroundStyle(Herb.ink)
                        Text(event.date.formatted(Date.FormatStyle.plant().day().month(.abbreviated)))
                            .font(HerbFont.text(13)).foregroundStyle(Herb.mute)
                    }
                    Spacer(minLength: 0)
                    Button {
                        Watering.remove(event, from: specimen)
                        removedEvents.append(event)
                        save()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Herb.mute)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("history.remove"))
                }
                .padding(.top, 2)
            }
            if !removedEvents.isEmpty { undoButton("detail.history.undo", action: restoreEvent).padding(.top, 6) }
            if log.count > 6 && !showsAllHistory {
                Button { showsAllHistory = true } label: {
                    Text(T("history.all", log.count))
                        .font(HerbFont.scaled(14, weight: .medium))
                        .foregroundStyle(Herb.jade)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Blau nur, wenn heute gegossen werden soll; sonst bleibt der Knopf da, aber leise.
    @ViewBuilder private var waterButton: some View {
        if Watering.dueToday([specimen], now: today).isEmpty {
            waterAction.buttonStyle(OutlineButtonStyle())
        } else {
            waterAction.buttonStyle(BlockButtonStyle(water: true))
        }
    }

    /// Der Knopf sagt, was er tut, danach kurz „Heute gegossen“.
    private var waterAction: some View {
        Button {
            withAnimation(WaterDesk.rise(reduceMotion: reduceMotion)) { Watering.markWatered(specimen) }
            guard save() else { return }
            Haptics.success()
            flash(.water)
        } label: {
            Label(confirmed == .water ? T("watered.done") : T("watered.mark"), systemImage: confirmed == .water ? "checkmark" : "drop")
        }
        .disabled(confirmed == .water)
        .accessibilityIdentifier("detail.watered")
    }

    /// Abstände für Gießen und Düngen.
    private var waterBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Neuer Abstand plant die Erinnerung sofort neu (Blattkunde-P4).
            // 0 = kein Gießplan (z. B. draußen im Beet); gespeichert als -1, damit der Vorschlag der KI nicht zurückkommt.
            // Gezeigt wird der Abstand, der heute gilt (im Winter länger); wer ihn ändert, bestimmt ihn fürs ganze Jahr.
            let interval = Watering.interval(for: specimen, now: today)
            Stepper(value: Binding(get: { interval }, set: { specimen.waterEveryDaysOverride = $0 == 0 ? -1 : $0; save() }),
                    in: 0...90) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(interval > 0 ? TN("care.every", interval, interval) : T("water.noplan"))
                        .font(HerbFont.scaled(17)).foregroundStyle(Herb.ink)
                    if interval > 0 {
                        Text(T("detail.water.next", Watering.dueLabel(for: specimen, now: today)))
                            .font(HerbFont.scaled(15)).foregroundStyle(Herb.mute)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 12)
            if interval > 0 {
                // Wer im Winter den längeren Abstand ändert, soll wissen, dass er auch im Sommer gilt.
                Text(Watering.checkText(seasonal: specimen.watersLessInWinter, now: today)
                    + (interval != specimen.waterEveryDays ? " " + T("water.own") : ""))
                    .font(HerbFont.scaled(15))
                    .foregroundStyle(Herb.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
            }
            HairLine().padding(.top, 12)
            // Eigener Abstand in Wochen-Schritten; 0 = kein Dünger. Ohne Düngebedarf nie „fällig“ (Blattkunde-P7).
            Stepper(value: Binding(get: { specimen.fertilizeEveryDays }, set: { specimen.fertilizeEveryDaysOverride = $0 == 0 ? -1 : $0; save() }),
                    in: 0...126, step: 7) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(specimen.fertilizeEveryDays > 0 ? T("care.fertilize") + ": " + TN("care.every", specimen.fertilizeEveryDays, specimen.fertilizeEveryDays)
                         : T("fertilize.own"))
                        .font(HerbFont.scaled(17)).foregroundStyle(Herb.ink)
                    Text(specimen.fertilizeEveryDays > 0 ? T("detail.water.next", Watering.fertilizeLabel(for: specimen, now: today))
                         : Watering.fertilizeLabel(for: specimen, now: today))
                        .font(HerbFont.scaled(15)).foregroundStyle(Herb.mute)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 12)
            if specimen.fertilizeEveryDays > 0 {
                Button {
                    Watering.markFertilized(specimen)
                    if save() { flash(.fertilize) }
                } label: {
                    Label(confirmed == .fertilize ? T("fertilized.done") : T("fertilized.mark"),
                          systemImage: confirmed == .fertilize ? "checkmark" : "leaf")
                }
                .buttonStyle(OutlineButtonStyle())
                .disabled(confirmed == .fertilize)
                .accessibilityIdentifier("detail.fertilized")
            }
        }
    }

    private func careBlock(_ care: Care) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            let items: [(String, String)] = [(T("care.water"), care.water), (T("care.light"), care.light), (T("care.soil"), care.soil),
                                             (T("care.temperature"), care.temperature), (T("care.fertilize"), care.fertilize)].filter { !$0.1.isEmpty }
            ForEach(items.indices, id: \.self) { index in
                let item = items[index]
                VStack(alignment: .leading, spacing: 2) {
                    FieldLabel(item.0)
                    Text(item.1).font(HerbFont.text(15)).foregroundStyle(Herb.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    /// Etikett zum Teilen oder Drucken, immer hell und in normaler Schriftgröße (ganz auf dem Gerät gezeichnet).
    @MainActor private func renderLabel() {
        // Das Etikett ist ein Herbarbeleg mit Nummer und Bestimmung.
        guard specimen.isIdentified else { return }
        let label = SpecimenLabelCard(specimen: specimen)
            .frame(width: 360)
            .padding(16)
            .background(Herb.sheet)
            .environment(\.colorScheme, .light)
            .dynamicTypeSize(.large)
        let renderer = ImageRenderer(content: label)
        renderer.scale = 3
        labelImage = renderer.uiImage
    }
}

/// Die Pflanze im Lauf der Zeit: erstes Foto und jedes spätere mit Datum. Bis drei Fotos füllen die Breite, danach rollt die Reihe.
struct PhotoHistory: View {
    let specimen: Specimen
    let onAdd: () -> Void
    let onRemove: (FollowUp) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let photos = specimen.photoHistory
        VStack(alignment: .leading, spacing: 10) {
            Adaptive(spacing: 8) {
                SectionTitle(T("history.photos")).frame(maxWidth: .infinity, alignment: .leading)
                Button(action: onAdd) {
                    Label(T("history.photo.add"), systemImage: "camera")
                        .font(HerbFont.scaled(17, weight: .semibold))
                        .foregroundStyle(Herb.jade)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("detail.photo.add")
            }
            // Ein einzelnes Foto steht schon groß oben.
            if photos.count > 1 {
                if photos.count <= 3 && !typeSize.isAccessibilitySize {
                    row(photos, width: nil)
                } else {
                    ScrollView(.horizontal, showsIndicators: false) { row(photos, width: 128) }
                        .defaultScrollAnchor(.trailing)
                }
            }
        }
    }

    private func row(_ photos: [FollowUp], width: CGFloat?) -> some View {
        HStack(alignment: .top, spacing: 2) {
            ForEach(photos.indices, id: \.self) { index in
                tile(photos[index], isFirst: index == 0, isLast: index == photos.count - 1).frame(width: width)
            }
        }
    }

    private func tile(_ item: FollowUp, isFirst: Bool, isLast: Bool) -> some View {
        let day = item.date.formatted(Date.FormatStyle.plant().day().month(.abbreviated))
        return VStack(alignment: .leading, spacing: 5) {
            Color.clear
                .aspectRatio(3.0 / 4.0, contentMode: .fit)
                .overlay { WaterPhoto(image: PhotoCache.image(item.photo, maxPixels: 800), level: nil, shade: 0) }
                .overlay(alignment: .bottomLeading) { if isLast && DemoGarden.isShown { ExamplePill().padding(6) } }
                .clipped()
            Text(day).font(HerbFont.scaled(13)).foregroundStyle(Herb.mute).lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .contextMenu {
            // Das erste Foto gehört zum Herbarbeleg und bleibt.
            if !isFirst {
                Button(role: .destructive) { onRemove(item) } label: { Label(T("history.photo.remove"), systemImage: "trash") }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(day)
        .accessibilityAddTraits(.isImage)
    }
}

/// Herbar-Etikett zum Teilen oder Drucken: Foto, Nummer, Name, botanischer Name, Familie, Datum.
struct SpecimenLabelCard: View {
    let specimen: Specimen

    static func number(_ specimen: Specimen) -> String {
        T("label.number.full", Ledger.format(specimen.number),
          specimen.createdAt.formatted(Date.FormatStyle.plant().day().month(.twoDigits).year()))
    }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            WaterPhoto(image: PhotoCache.image(specimen.photo), level: nil, shade: 0)
                .frame(width: 120, height: 150)
            VStack(alignment: .leading, spacing: 4) {
                Text(specimen.displayName)
                    .font(HerbFont.name(22))
                    .foregroundStyle(Herb.ink)
                if let analysis = specimen.analysis {
                    Text(analysis.botanicalName)
                        .font(HerbFont.botanical(15))
                        .foregroundStyle(Herb.mute)
                    if !analysis.family.isEmpty {
                        Text(T("result.family", analysis.family)).font(HerbFont.scaled(13)).foregroundStyle(Herb.mute)
                    }
                    Text(T("conf.a11y", Certainty.label(analysis.confidenceLevel))).font(HerbFont.scaled(13)).foregroundStyle(Herb.mute)
                    ToxicShield(analysis.shownToxicity).padding(.top, 2)
                }
                Text(Self.number(specimen)).font(HerbFont.scaled(13)).foregroundStyle(Herb.mute).padding(.top, 2)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }
}
