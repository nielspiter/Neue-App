import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Garten“ nach Entwurf Platz 1: Register Garten · Herbar, Gießstreifen der Woche, Pflanzen mit nächstem Gießtag.
struct GardenView: View {
    let onScan: () -> Void
    @Query(sort: \Specimen.createdAt, order: .reverse) private var specimens: [Specimen]
    /// Startreiter; `-gardenRegister herbar` öffnet für Bildschirmfotos das Herbar.
    @State private var register = UserDefaults.standard.string(forKey: "gardenRegister") ?? "garden"
    /// Soll V2: nur Pflanzen zeigen, die für jemanden im Haushalt giftig sind.
    @State private var onlyRisky = false
    @State private var showsLight = false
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
    /// Haushalt im Profil geändert: Filter und Hinweise sofort neu zeichnen.
    @AppStorage(Household.revisionKey) private var householdRevision = 0

    private var garden: [Specimen] {
        specimens.filter(\.inGarden).sorted {
            (Watering.daysUntilDue($0, now: today) ?? 999) < (Watering.daysUntilDue($1, now: today) ?? 999)
        }
    }

    /// Der Filter wirkt nur, solange jemand im Haushalt lebt, für den Gift-Hinweise zählen (sonst ist auch der Schalter weg).
    private var filters: Bool { householdRevision >= 0 && onlyRisky && Household.hasMembers }

    private var shown: [Specimen] {
        let base = register == "garden" ? garden : specimens
        guard filters else { return base }
        return base.filter { $0.analysis.map { Household.needsCaution($0.shownToxicity) } ?? false }
    }

    private var emptyText: String {
        if filters && !(register == "garden" ? garden : specimens).isEmpty { return T("garden.filter.empty") }
        return register == "garden" ? T("garden.empty") : T("herbar.empty")
    }

    /// Herbar: zwei Herbarblätter je Reihe (Blattkunde-D1), bei sehr großer Schrift eins.
    private var herbarColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 14, alignment: .top), count: typeSize.isAccessibilitySize ? 1 : 2)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Adaptive(alignment: .firstTextBaseline, spacing: 8) {
                        Text(T("garden.title"))
                            .font(HerbFont.name(32))
                            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                            .foregroundStyle(Herb.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .accessibilityAddTraits(.isHeader)
                        Button { showsLight = true } label: {
                            Label(T("light.open"), systemImage: "sun.max")
                                .font(HerbFont.text(14, weight: .medium))
                                .foregroundStyle(Herb.violet)
                        }
                    }
                    RegisterTabs(selection: $register, tabs: [
                        ("garden", T("garden.tab.garden"), garden.count),
                        ("herbar", T("garden.tab.herbar"), specimens.count)
                    ])
                    if register == "garden", !garden.isEmpty {
                        Text(WaterSummary.sentence(for: garden, now: today))
                            .font(HerbFont.scaled(22, weight: .semibold))
                            .foregroundStyle(Herb.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if remindersBlocked || shotHint {
                        NotificationsBlockedHint(onDismiss: { remindersBlocked = false; shotHint = false })
                    }
                    if householdRevision >= 0, Household.hasMembers {
                        Toggle(T("garden.filter.risky"), isOn: $onlyRisky)
                            .font(HerbFont.text(14))
                            .tint(Herb.violet)
                    }
                    if shown.isEmpty {
                        Sheet(dashed: true) {
                            Text(emptyText)
                                .font(HerbFont.text(14))
                                .foregroundStyle(Herb.mute)
                            if !filters {
                                Button(action: onScan) { Label(T("start.scan"), systemImage: "camera") }
                                    .buttonStyle(OutlineButtonStyle())
                                    .padding(.top, 10)
                            }
                        }
                    } else if register == "herbar" {
                        LazyVGrid(columns: herbarColumns, spacing: 14) {
                            ForEach(shown) { specimen in
                                NavigationLink {
                                    SpecimenDetailView(specimen: specimen)
                                } label: {
                                    SpecimenSheet(specimen: specimen, analysis: specimen.analysis)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    } else {
                        // Garten: jede Pflanze genau einmal, rechts ihre Woche (Blattkunde-D5).
                        // Heute-Spalte als helle Kapsel hinter allen Zeilen (Blattkunde-D7).
                        VStack(spacing: 0) {
                            if !typeSize.isAccessibilitySize { WeekHeader() }
                            ForEach(shown) { specimen in
                                NavigationLink {
                                    SpecimenDetailView(specimen: specimen)
                                } label: {
                                    GardenRow(specimen: specimen)
                                }
                                .buttonStyle(.plain)
                                HairLine()
                            }
                        }
                        .background(alignment: .trailing) { if !typeSize.isAccessibilitySize { TodayColumn() } }
                        WeekLegend()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 120)
            }
            .herbSheet()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showsLight) { LightMeterView() }
            .navigationDestination(item: $shotSpecimen) { SpecimenDetailView(specimen: $0) }
            .onChange(of: specimens.count, initial: true) { _, _ in openShotDetail() }
            .onChange(of: scenePhase) { _, phase in
                // Zurück aus den Einstellungen: ist es jetzt erlaubt, verschwindet der Hinweis.
                guard phase == .active, remindersBlocked else { return }
                Task { if await ReminderAccess.promise() != .none { remindersBlocked = false } }
            }
        }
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
                    .foregroundStyle(Herb.violet)
                    .frame(minHeight: 44)
            }
            .buttonStyle(.plain)
            .padding(.top, 2)
            .accessibilityIdentifier("notif.openSettings")
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Herb.card))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Herb.line, lineWidth: 1))
    }
}

/// Karteireiter: der gewählte Reiter ist mit der Linie darunter verbunden.
struct RegisterTabs: View {
    @Binding var selection: String
    let tabs: [(id: String, title: String, count: Int)]

    var body: some View {
        Adaptive(alignment: .bottom, spacing: 0) {
            ForEach(tabs.indices, id: \.self) { index in
                let tab = tabs[index]
                let selected = tab.id == selection
                Button { selection = tab.id } label: {
                    HStack(spacing: 6) {
                        Text(tab.title).font(HerbFont.text(15, weight: .bold))
                        Text("\(tab.count)").font(HerbFont.mono(11))
                            .foregroundStyle(Herb.mute)
                    }
                    .foregroundStyle(Herb.ink)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(selected ? Herb.card : Color.clear, in: Capsule())
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Kopfzeile der Wochenpunkte (Mo–So), rechtsbündig über den Spalten der Gartenzeilen.
struct WeekHeader: View {
    var isTrailing = true
    @Environment(\.herbToday) private var now

    var body: some View {
        let today = Calendar.current.startOfDay(for: now)
        HStack(spacing: 0) {
            if isTrailing { Spacer() }
            ForEach(Watering.weekDays(now: now), id: \.self) { day in
                Text(String(day.formatted(.dateTime.weekday(.narrow).locale(PlantLanguage.locale))))
                    .font(HerbFont.scaled(11, weight: day == today ? .semibold : .regular))
                    .foregroundStyle(day == today ? Herb.violet : Herb.mute)
                    .frame(width: GardenRow.dayWidth)
            }
        }
        .accessibilityHidden(true)
        // Die Buchstaben stehen in 18 pt breiten Spalten.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .padding(.vertical, 6)
    }
}

/// Helle Kapsel hinter der Heute-Spalte aller Zeilen (Blattkunde-D7).
struct TodayColumn: View {
    @Environment(\.herbToday) private var now

    var body: some View {
        let today = Calendar.current.startOfDay(for: now)
        HStack(spacing: 0) {
            ForEach(Watering.weekDays(now: now), id: \.self) { day in
                if day == today {
                    Capsule().fill(Herb.ochre).frame(width: GardenRow.dayWidth - 2)
                        .frame(width: GardenRow.dayWidth)
                } else {
                    Color.clear.frame(width: GardenRow.dayWidth)
                }
            }
        }
        .frame(maxHeight: .infinity)
        .accessibilityHidden(true)
    }
}

/// Zeichen des Wochenstreifens: gegossen (Punkt), gießen (Tropfen), düngen (Blatt).
struct WeekLegend: View {
    var body: some View {
        Adaptive(spacing: 16) {
            HStack(spacing: 5) { Circle().fill(Herb.water).frame(width: 6, height: 6); Text(T("week.legend.watered")) }
            HStack(spacing: 5) { Image(systemName: "drop.fill").foregroundStyle(Herb.water); Text(T("week.legend.due")) }
            HStack(spacing: 5) { Image(systemName: "leaf.fill").foregroundStyle(Herb.violet); Text(T("week.legend.fertilize")) }
        }
        .font(HerbFont.scaled(12))
        .foregroundStyle(Herb.mute)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 2)
        .accessibilityElement(children: .combine)
    }
}

/// Gartenzeile: Foto, Name, nächster Gießtag; rechts sieben Tage (Mo–So): gegossen = Punkt, fällig = Tropfen, Düngen = Blatt.
/// Bei sehr großer Schrift steht die Woche mit eigenen Tagesbuchstaben unter dem Namen.
struct GardenRow: View {
    static let dayWidth: CGFloat = 18
    let specimen: Specimen
    @Environment(\.herbToday) private var today
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let due = Watering.dueLabel(for: specimen, now: today)
        Adaptive(spacing: 12) {
            HStack(alignment: .center, spacing: 12) {
                SpecimenThumb(photo: specimen.photo, size: 52)
                VStack(alignment: .leading, spacing: 2) {
                    Text(specimen.displayName)
                        .font(HerbFont.scaled(17, weight: .semibold))
                        .foregroundStyle(Herb.ink)
                        .lineLimit(2)
                    Text(due)
                        .font(HerbFont.text(14))
                        .foregroundStyle(Herb.mute)
                        .lineLimit(2)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            if typeSize.isAccessibilitySize {
                VStack(spacing: 0) {
                    WeekHeader(isTrailing: false)
                    strip
                }
                .fixedSize()
            } else {
                strip
            }
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("week.a11y", specimen.displayName, due))
        .accessibilityAddTraits(.isButton)
    }

    private var strip: some View {
        let week = Watering.weekMarks(for: specimen, now: today)
        return HStack(spacing: 0) {
            ForEach(week.indices, id: \.self) { index in
                DayMarkView(mark: week[index])
                    .frame(width: Self.dayWidth, height: 24)
            }
        }
    }
}

/// Ein Tag im Streifen (Blattkunde-D7): Tropfen 16 pt = gießen, Punkt 6 pt = gegossen, Blatt 12 pt = düngen.
struct DayMarkView: View {
    let mark: Watering.DayMark

    var body: some View {
        ZStack {
            if mark.waterDue {
                Image(systemName: "drop.fill").font(.system(size: 16)).foregroundStyle(Herb.water)
                if mark.fertilizeDue {
                    Image(systemName: "leaf.fill").font(.system(size: 8)).foregroundStyle(Herb.violet).offset(x: 6, y: 7)
                }
            } else if mark.fertilizeDue {
                Image(systemName: "leaf.fill").font(.system(size: 12)).foregroundStyle(Herb.violet)
            } else if mark.watered {
                Circle().fill(Herb.water).frame(width: 6, height: 6)
            } else {
                Circle().fill(Herb.line).frame(width: 5, height: 5)
            }
        }
    }
}

/// Satz über dem Garten: „Heute 2 Pflanzen gießen“ oder der nächste Gießtag dieser Woche.
enum WaterSummary {
    static func sentence(for plants: [Specimen], now: Date = .now) -> String {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        // Jede Pflanze zählt nur an ihrem nächsten Gießtag; überfällige zählen für heute.
        let dueDays: [Date] = plants.compactMap { plant in
            guard let due = Watering.nextDue(lastWatered: plant.waterAnchor, everyDays: plant.waterEveryDays) else { return nil }
            return max(calendar.startOfDay(for: due), today)
        }
        for day in Watering.weekDays(now: now) where day >= today {
            let count = dueDays.filter { $0 == day }.count
            guard count > 0 else { continue }
            if day == today { return TN("garden.summary.today", count, count) }
            let name = day.formatted(.dateTime.weekday(.wide).locale(PlantLanguage.locale))
            return TN("garden.summary.day", count, name, count)
        }
        return T("garden.summary.none")
    }
}

/// Beleg im Detail: Etikett, Gift-Felder, Pflege; gegossen, Gießabstand, in den Garten, Etikett teilen (Soll V4), löschen.
struct SpecimenDetailView: View {
    @Bindable var specimen: Specimen
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var confirmDelete = false
    @State private var showsLight = false
    @Environment(\.herbToday) private var today
    /// Etikett als Bild zum Teilen; wird nur neu gezeichnet, wenn sich Name oder Sprache ändert.
    @State private var labelImage: UIImage?
    @State private var showsAllHistory = false
    @State private var deleted = false
    /// Kurze Bestätigung nach dem Abhaken (Blattkunde-D16): „Gegossen ✓“ bzw. „Gedüngt ✓“.
    @State private var confirmed: CareEvent.Kind?

    private func flash(_ kind: CareEvent.Kind) {
        confirmed = kind
        Task {
            try? await Task.sleep(for: .seconds(1.6))
            if confirmed == kind { withAnimation(.easeOut(duration: 0.2)) { confirmed = nil } }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SpecimenLabelCard(specimen: specimen)
                if let analysis = specimen.analysis {
                    ToxicBand(toxicity: analysis.shownToxicity, withholdsSafe: analysis.withholdsSafe)
                    nameBlock
                    if specimen.inGarden { waterBlock }
                    careBlock(analysis.care)
                    if !specimen.careLog.isEmpty { historyBlock }
                }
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
                Button {
                    specimen.setInGarden(!specimen.inGarden)
                    save()
                    let asks = specimen.inGarden
                    Task {
                        if asks { await Watering.offerRemindersIfNeeded() }
                        await Watering.scheduleAll(context: context)
                    }
                } label: {
                    Label(specimen.inGarden ? T("detail.remove.garden") : T("detail.add.garden"),
                          systemImage: specimen.inGarden ? "minus" : "plus")
                }
                .buttonStyle(OutlineButtonStyle())
                Button(role: .destructive) { confirmDelete = true } label: {
                    Text(T("detail.delete")).font(HerbFont.text(14)).frame(maxWidth: .infinity, minHeight: 44)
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
                            try? store.save()
                            await Watering.scheduleAll(context: store)
                        }
                    }
                }
            }
            .padding(20)
        }
        .herbSheet()
        .onAppear(perform: renderLabel)
        .onChange(of: specimen.displayName) { _, _ in renderLabel() }
        .onDisappear { if !deleted { save() } }
        .sheet(isPresented: $showsLight) { LightMeterView(target: specimen.analysis?.care.lightLevel ?? -1, plantName: specimen.displayName) }
    }

    /// Eigener Name und Standort (Blattkunde-P8): zwei gleiche Pflanzen bleiben unterscheidbar; Garten und Mitteilung zeigen den Namen.
    private var nameBlock: some View {
        Sheet {
            FieldLabel(T("detail.name"), color: Herb.ink)
            TextField(specimen.analysis?.commonName ?? "", text: $specimen.nickname)
                .font(HerbFont.scaled(16))
                .textInputAutocapitalization(.sentences)
                .submitLabel(.done)
                .onSubmit { save() }
                .accessibilityIdentifier("detail.nickname")
                .padding(.top, 4)
            HairLine().padding(.vertical, 8)
            FieldLabel(T("detail.place"), color: Herb.ink)
            TextField(T("detail.place.hint"), text: $specimen.place)
                .font(HerbFont.scaled(16))
                .submitLabel(.done)
                .onSubmit { save() }
                .padding(.top, 4)
        }
    }

    private func save() {
        try? context.save()
        Task { await Watering.scheduleAll(context: context) }
    }

    /// Pflegeverlauf (Blattkunde-P7): bleibt nach Neustart erhalten. Jeder Eintrag lässt sich entfernen, falls er falsch abgehakt wurde.
    private var historyBlock: some View {
        let log = specimen.careLog
        return Sheet {
            FieldLabel(T("detail.history"), color: Herb.ink)
            ForEach(showsAllHistory ? log : Array(log.prefix(6))) { event in
                HStack(spacing: 10) {
                    Image(systemName: event.kind == .water ? "drop.fill" : "leaf.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(event.kind == .water ? Herb.water : Herb.violet)
                        .frame(width: 18)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(event.kind == .water ? T("history.water") : T("history.fertilize"))
                            .font(HerbFont.text(15)).foregroundStyle(Herb.ink)
                        Text(event.date.formatted(.dateTime.day().month(.abbreviated).locale(PlantLanguage.locale)))
                            .font(HerbFont.text(13)).foregroundStyle(Herb.mute)
                    }
                    Spacer(minLength: 0)
                    Button {
                        Watering.remove(event, from: specimen)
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
            if log.count > 6 && !showsAllHistory {
                Button { showsAllHistory = true } label: {
                    Text(T("history.all", log.count))
                        .font(HerbFont.scaled(14, weight: .medium))
                        .foregroundStyle(Herb.violet)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var waterBlock: some View {
        Sheet {
            FieldLabel(T("detail.water"), color: Herb.ink)
            Text(specimen.waterEveryDays > 0 ? T("detail.water.next", Watering.dueLabel(for: specimen, now: today)) : T("water.noplan"))
                .font(HerbFont.text(16, weight: .bold))
                .foregroundStyle(Herb.ink)
                .padding(.top, 4)
            // Knopf sagt, was er tut (Blattkunde-D16), danach kurz „Gegossen ✓“.
            Button {
                Watering.markWatered(specimen)
                save()
                flash(.water)
            } label: {
                Label(confirmed == .water ? T("watered.done") : T("watered.mark"), systemImage: confirmed == .water ? "checkmark" : "drop.fill")
            }
            .buttonStyle(BlockButtonStyle())
            .disabled(confirmed == .water)
            .padding(.top, 10)
            .accessibilityIdentifier("detail.watered")
            // Neuer Abstand plant die Erinnerung sofort neu (Blattkunde-P4).
            // 0 = kein Gießplan (z. B. draußen im Beet); gespeichert als -1, damit der Vorschlag der KI nicht zurückkommt.
            Stepper(value: Binding(get: { specimen.waterEveryDays }, set: { specimen.waterEveryDaysOverride = $0 == 0 ? -1 : $0; save() }),
                    in: 0...60) {
                Text(specimen.waterEveryDays > 0 ? TN("care.every", specimen.waterEveryDays, specimen.waterEveryDays) : T("water.noplan"))
                    .font(HerbFont.text(14))
                    .foregroundStyle(Herb.ink)
            }
            .padding(.top, 8)
            HairLine().padding(.vertical, 10)
            // Düngen (Blattkunde-P7): nächster Termin aus dem Abstand der KI oder dem eigenen Abstand.
            VStack(alignment: .leading, spacing: 2) {
                FieldLabel(T("detail.fertilize"))
                // Ohne Düngebedarf nie „fällig“ (Blattkunde-P7).
                Text(Watering.fertilizeLabel(for: specimen, now: today))
                    .font(HerbFont.text(15, weight: .bold))
                    .foregroundStyle(Herb.ink)
            }
            if specimen.fertilizeEveryDays > 0 {
                Button {
                    Watering.markFertilized(specimen)
                    save()
                    flash(.fertilize)
                } label: {
                    Label(confirmed == .fertilize ? T("fertilized.done") : T("fertilized.mark"),
                          systemImage: confirmed == .fertilize ? "checkmark" : "leaf")
                }
                .buttonStyle(OutlineButtonStyle())
                .disabled(confirmed == .fertilize)
                .padding(.top, 10)
                .accessibilityIdentifier("detail.fertilized")
            }
            // Eigener Abstand in Wochen-Schritten; 0 = kein Dünger.
            Stepper(value: Binding(get: { specimen.fertilizeEveryDays }, set: { specimen.fertilizeEveryDaysOverride = $0 == 0 ? -1 : $0; save() }),
                    in: 0...126, step: 7) {
                Text(specimen.fertilizeEveryDays > 0 ? TN("care.every", specimen.fertilizeEveryDays, specimen.fertilizeEveryDays) : T("fertilize.own"))
                    .font(HerbFont.text(14))
                    .foregroundStyle(Herb.ink)
            }
            .padding(.top, 8)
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

/// Herbar-Etikett: Foto mit Klebestreifen, Nummer, Name, botanischer Name, Familie, Datum.
struct SpecimenLabelCard: View {
    let specimen: Specimen

    var body: some View {
        Sheet {
            Adaptive(alignment: .top, spacing: 14) {
                SpecimenThumb(photo: specimen.photo, size: 120)
                    .tapedCorners()
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("label.number.full", Ledger.format(specimen.number),
                           specimen.createdAt.formatted(.dateTime.day().month(.twoDigits).year().locale(PlantLanguage.locale))))
                        .font(HerbFont.mono(11))
                        .foregroundStyle(Herb.violet)
                    Text(specimen.displayName)
                        .font(HerbFont.name(22))
                        .foregroundStyle(Herb.ink)
                    if let analysis = specimen.analysis {
                        Text(analysis.botanicalName)
                            .font(HerbFont.botanical(15))
                            .foregroundStyle(Herb.mute)
                        if !analysis.family.isEmpty {
                            Text(T("result.family", analysis.family))
                                .font(HerbFont.mono(11))
                                .foregroundStyle(Herb.mute)
                        }
                        ConfidenceBars(level: analysis.confidenceLevel).padding(.top, 4)
                    }
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}
