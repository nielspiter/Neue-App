import SwiftUI
import SwiftData
import PhotoCore

// Navigationskarte Fassung 4.1, F6 und F7: Kopf „Für: Tag · Platz ▾“, Sonderzustände, Erfassungsstand, Tag bearbeiten,
// der eine Planungs-Editor, Kalender mit Stand und Tagesliste, Mahlzeitenplätze. Regeln in `Booking.swift`.

// MARK: - Kopf „Für: Heute · Mittag ▾“ (V1)

/// Kopf an Eintragen (`EI`), Portion (`EI-POR`), Teller (`EI-TEL`) und Ergebnis (`FO-ERG`). Ändert nur den Entwurf.
/// Liest den Entwurf aus der Umgebung; ohne Entwurf (z. B. Portion aus „Oft gegessen“ auf Heute) zeigt er nichts.
struct BookingHeader: View {
    @Environment(BookingDraft.self) private var draft: BookingDraft?
    @Environment(\.theme) private var theme
    @AppStorage(MealSlots.storageKey) private var slotsRaw = ""
    /// „Für einen künftigen Tag planen“ (→ `PL-PLAN`); ohne Weg dorthin fehlt die Zeile.
    var onPlanFuture: (() -> Void)? = nil
    /// GP-0375: als Kapsel „Mittagessen“ oben auf der Ergebnisseite; das Angebot für den Tag des Fotos steht dort im Blatt
    /// (`BookingDayOffer`).
    var isCapsule: Bool = false
    /// Neue Gestaltung: „Mittagessen ›“ klein neben dem Namen; das Angebot für den Tag des Fotos steht ebenfalls im Blatt.
    var isInline: Bool = false
    @State private var choosing = false

    var body: some View {
        if let draft {
            let slots = MealSlots.decode(slotsRaw)
            VStack(alignment: .leading, spacing: 4) {
                Button {
                    if !draft.isFixed { choosing = true }
                } label: {
                    if isCapsule { capsuleLabel(draft, slots: slots) } else if isInline { inlineLabel(draft, slots: slots) } else {
                    HStack(spacing: 6) {
                        Image(systemName: draft.mode == .pick ? "calendar.badge.clock" : "calendar")
                            .foregroundStyle(Color.surfaceSecondary)
                        Text(draft.headerText(slots: slots))
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        if !draft.isFixed {
                            Image(systemName: "chevron.down")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(Color.surfaceSecondary)
                        }
                        Spacer(minLength: 0)
                    }
                    .foregroundStyle(.primary)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(draft.headerText(slots: slots))
                .accessibilityHint(draft.isFixed ? T("book4.header.fixed") : T("book4.header.hint"))
                if !isCapsule, !isInline { BookingDayOffer() }
            }
            .sheet(isPresented: $choosing) {
                BookingTargetSheet(draft: draft, onPlanFuture: onPlanFuture)
            }
        }
    }

    /// Heute genügt der Platz; ein anderer Tag steht davor.
    private func shortText(_ draft: BookingDraft, slots: [MealSlotDef]) -> String {
        let slot: String = MealSlots.title(forID: draft.slotID, in: slots) + draft.timeSuffix
        return Calendar.app.isDateInToday(draft.day) ? slot : BookingDraft.dayText(draft.day) + ", " + slot
    }

    private func inlineLabel(_ draft: BookingDraft, slots: [MealSlotDef]) -> some View {
        HStack(spacing: 4) {
            Text(shortText(draft, slots: slots))
                .font(.subheadline)
                .lineLimit(1)
            if !draft.isFixed { Image(systemName: "chevron.right").font(.caption.weight(.semibold)) }
        }
        .foregroundColor(SurfaceStyle.current.secondaryText.color)
        .frame(minWidth: 44, minHeight: 44)
        .contentShape(Rectangle())
    }

    private func capsuleLabel(_ draft: BookingDraft, slots: [MealSlotDef]) -> some View {
        let style: SurfaceStyle = SurfaceStyle.current
        return HStack(spacing: 6) {
            Text(shortText(draft, slots: slots))
                .font(.body.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            if !draft.isFixed {
                Image(systemName: "chevron.down").font(.footnote.weight(.semibold))
            }
        }
        .foregroundColor(style.primaryText.color)
        .padding(.horizontal, 16)
        .frame(minHeight: 44)
        .background(style.card.color, in: Capsule())
        .shadow(color: Z2PlateTone.shade.color.opacity(0.1), radius: 4, x: 0, y: 2)
        .contentShape(Capsule())
    }
}

/// Foto aus der Mediathek mit anderem Aufnahmetag: Der Tag wird angeboten, nie still gesetzt.
struct BookingDayOffer: View {
    @Environment(BookingDraft.self) private var draft: BookingDraft?
    @Environment(\.theme) private var theme

    var body: some View {
        if let draft, let offered = draft.offeredDay {
            Button {
                draft.setDay(offered)
                Haptics.tick()
            } label: {
                Label(T("book4.header.offer", BookingDraft.dayText(offered)), systemImage: "photo.on.rectangle")
                    .font(.footnote)
                    .frame(minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(theme.accent)
        }
    }
}

/// Tag, Platz und Uhrzeit des Entwurfs wählen. Im Modus eintragen kein künftiger Tag; dafür „Für einen künftigen Tag planen“.
struct BookingTargetSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    @AppStorage(MealSlots.storageKey) private var slotsRaw = ""
    let draft: BookingDraft
    var onPlanFuture: (() -> Void)?
    @State private var day: Date

    init(draft: BookingDraft, onPlanFuture: (() -> Void)? = nil) {
        self.draft = draft
        self.onPlanFuture = onPlanFuture
        _day = State(initialValue: draft.day)
    }

    var body: some View {
        let slots = MealSlots.decode(slotsRaw)
        NavigationStack {
            Form {
                Section {
                    DatePicker(T("book4.target.day"), selection: $day, in: ...Date.now, displayedComponents: .date)
                } footer: {
                    Text(T("book4.target.noFuture"))
                }
                if let onPlanFuture {
                    Section {
                        Button {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { onPlanFuture() }
                        } label: {
                            Label(T("book4.target.planFuture"), systemImage: "calendar.badge.plus")
                        }
                    }
                }
                Section {
                    ForEach(slots) { slot in
                        Button {
                            draft.setSlot(slot.id, slots: slots)
                            Haptics.tick()
                        } label: {
                            HStack {
                                Text(MealSlots.title(slot)).foregroundStyle(.primary)
                                Spacer()
                                if draft.slotID == slot.id {
                                    Image(systemName: "checkmark").foregroundStyle(Color.primary)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(draft.slotID == slot.id ? .isSelected : [])
                    }
                } header: {
                    Text(T("book4.target.slot"))
                }
                Section {
                    DatePicker(T("log.time"), selection: Binding(get: { draft.time }, set: { draft.setTime($0) }),
                               displayedComponents: .hourAndMinute)
                } footer: {
                    Text(T("book4.target.draftOnly"))
                }
            }
            .onChange(of: day) { _, newDay in draft.setDay(newDay, slots: slots) }
            .navigationTitle(T("book4.target.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("plan3.done")) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(Color(uiColor: .systemGroupedBackground))
    }
}

// MARK: - Konfliktfälle beim Buchen (V2)

/// Ein Tag als Blatt-Ziel (`.sheet(item:)`).
struct SheetDay: Identifiable {
    let day: Date
    var id: TimeInterval { day.timeIntervalSince1970 }
}

/// Ein Konflikt am Zieltag, der vor dem Buchen geklärt wird.
struct BookingConflict: Identifiable {
    let id = UUID()
    let kind: DayConflict
    let day: Date
    /// Einfügen und Kopieren auf mehrere Tage: so viele davon haben eine Summe, und so viele sind frei.
    var count = 1
    var others = 0

    var isSeveralDays: Bool { count + others > 1 }
}

extension View {
    /// Rückfrage vor dem Buchen: „nichts gegessen“ → Hinweis; Tagessumme → „Summe anpassen“ oder
    /// „Summe durch einzelne Einträge ersetzen“. Nie addieren.
    func bookingConflictDialog(_ conflict: Binding<BookingConflict?>, onBook: @escaping (Booking.Resolution) -> Void,
                               onAdjustSum: @escaping (Date) -> Void) -> some View {
        let shown = Binding<Bool>(get: { conflict.wrappedValue != nil }, set: { if !$0 { conflict.wrappedValue = nil } })
        return confirmationDialog(T("book4.conflict.title"), isPresented: shown, titleVisibility: .visible,
                                  presenting: conflict.wrappedValue) { item in
            if item.kind == .daySummary {
                if !item.isSeveralDays {
                    Button(T("book4.conflict.adjustSum")) { onAdjustSum(item.day) }
                }
                Button(T("book4.conflict.replaceSum")) { onBook(.replaceSummary) }
                if item.others > 0 {
                    // Ohne Entscheidung für die Summe lässt der Weg diese Tage aus (`DiaryCopy.insert`).
                    Button(T("book4.conflict.otherDays")) { onBook(.none) }
                }
            } else {
                Button(T("book4.conflict.bookAnyway")) { onBook(.none) }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { item in
            if item.kind == .daySummary {
                Text(item.isSeveralDays ? T("book4.conflict.several.msg", item.count) : T("book4.conflict.summary.msg"))
            } else {
                Text(T("book4.conflict.nothing.msg"))
            }
        }
    }
}

// MARK: - Sonderzustände (V1)

/// „Kamera ist aus“: In Einstellungen erlauben, ohne Foto eintragen (Suche mit Kontext) oder ein Foto aus der Mediathek.
struct CameraOffSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.theme) private var theme
    /// Strichcode: statt Mediathek „Nummer eintippen“.
    var forScanner = false
    let onWithoutPhoto: () -> Void
    var onLibrary: (() -> Void)? = nil

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Image(systemName: "camera.badge.ellipsis")
                    .font(.system(size: 40))
                    .foregroundStyle(Color.surfaceSecondary)
                    .accessibilityHidden(true)
                Text(T("book4.cam.title"))
                    .font(.title3.weight(.semibold))
                Text(forScanner ? T("book4.cam.scanner.body") : T("book4.cam.body"))
                    .font(.subheadline)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { onWithoutPhoto() }
                } label: {
                    Text(forScanner ? T("book4.cam.typeNumber") : T("book4.cam.without"))
                        .font(.body.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                .buttonStyle(.borderedProminent)
                .tint(theme.accent)
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                } label: {
                    Text(T("book4.cam.settings")).frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.bordered).tint(Color.primary)
                if let onLibrary {
                    Button {
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { onLibrary() }
                    } label: {
                        Text(T("book4.cam.library")).frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.bordered).tint(Color.primary)
                }
                Spacer(minLength: 0)
            }
            .padding(20)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(Color(uiColor: .systemGroupedBackground))
        // Paket P7 (Nr. 37): auf dem iPad ein kompaktes Formular in der Mitte statt einer großen Seite.
        .gpFormSheet()
    }
}

/// Zustand K: Foto-Schätzungen für diesen Zeitraum genutzt. Ohne Zähler und ohne festes Modell; im Schutzfall ohne Kaufhinweis.
struct PhotoLimitSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    let showsPurchase: Bool
    let onManual: () -> Void
    let onPurchase: () -> Void

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Image(systemName: "hand.raised")
                    .font(.system(size: 40))
                    .foregroundStyle(Color.surfaceSecondary)
                    .accessibilityHidden(true)
                Text(T("book4.limit.title"))
                    .font(.title3.weight(.semibold))
                Text(T("book4.limit.body"))
                    .font(.subheadline)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { onManual() }
                } label: {
                    Text(T("book4.limit.manual"))
                        .font(.body.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                .buttonStyle(.borderedProminent)
                .tint(theme.accent)
                if showsPurchase {
                    Button {
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { onPurchase() }
                    } label: {
                        Text(T("book4.limit.subscription")).frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.bordered).tint(Color.primary)
                }
                Spacer(minLength: 0)
            }
            .padding(20)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(Color(uiColor: .systemGroupedBackground))
        // Paket P7 (Nr. 37): auf dem iPad ein kompaktes Formular in der Mitte statt einer großen Seite.
        .gpFormSheet()
    }
}

// MARK: - Erfassungsstand (`TB-STAND`)

/// Ist dieser Tag vollständig eingetragen? Setzt nur den Erfassungsstand, nie Einträge oder Summen.
struct DayStatusSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    let day: Date
    @State private var confirmNothing = false

    var body: some View {
        let dayMeals = meals.on(day)
        let mark = DayCompleteness.mark(for: day)
        let status = DayStatusRules.status(dayMeals: dayMeals, mark: mark)
        let protected = !DaySummaryEntry.offersFasting(plan: planStore.plan)
        let check = DayStatusRules.nothingCheck(day: day, dayMeals: dayMeals, protected: protected)
        NavigationStack {
            Form {
                Section {
                    Label(status.title, systemImage: status.symbol)
                        .font(.headline)
                } header: {
                    Text(day.shown(.dateTime.weekday(.wide).day().month(.wide)))
                } footer: {
                    Text(T("book4.stand.purpose"))
                }
                Section {
                    choice(.complete, current: status)
                    choice(.incomplete, current: status)
                    switch check {
                    case .allowed:
                        Button {
                            confirmNothing = true
                        } label: {
                            Label(T("book4.status.nothingEaten"), systemImage: DayStatus.nothingEaten.symbol)
                        }
                    case .hasEntries:
                        reason(T("book4.stand.nothing.hasEntries"))
                    case .notPast:
                        reason(T("book4.stand.nothing.notPast"))
                    case .protected:
                        EmptyView()
                    }
                    if mark != nil || status == .nothingEaten {
                        Button(T("book4.stand.clear")) { apply(.notRecorded, dayMeals: dayMeals) }
                    }
                } header: {
                    Text(T("book4.stand.set"))
                } footer: {
                    Text(T("book4.stand.weekly"))
                }
            }
            .confirmationDialog(T("book4.nothing.confirmTitle"), isPresented: $confirmNothing, titleVisibility: .visible) {
                Button(T("book4.nothing.confirm")) { apply(.nothingEaten, dayMeals: dayMeals) }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("book4.nothing.confirmMsg"))
            }
            .navigationTitle(T("book4.stand.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(Color(uiColor: .systemGroupedBackground))
    }

    private func choice(_ value: DayStatus, current: DayStatus) -> some View {
        Button {
            apply(value, dayMeals: meals.on(day))
        } label: {
            HStack {
                Label(value.title, systemImage: value.symbol).foregroundStyle(.primary)
                Spacer()
                if current == value { Image(systemName: "checkmark").foregroundStyle(Color.primary) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(current == value ? .isSelected : [])
    }

    private func reason(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Label(T("book4.status.nothingEaten"), systemImage: DayStatus.nothingEaten.symbol)
                .foregroundStyle(Color.surfaceSecondary)
            Text(text)
                .font(.footnote)
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func apply(_ value: DayStatus, dayMeals: [Meal]) {
        DayStatusRules.apply(value, day: day, dayMeals: dayMeals, context: context)
        Haptics.success()
        dismiss()
    }
}

// MARK: - Tag bearbeiten (`TB-TAG`)

/// Auswählen, kopieren, einfügen, Notiz, als eigenes Gericht sichern. Statt „Mehr zum Tag“.
struct DayEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    let day: Date
    let onSelect: () -> Void
    let onCopy: () -> Void
    let onPaste: () -> Void
    let onNote: () -> Void

    var body: some View {
        let dayMeals = DayStatusRules.visible(meals.on(day))
        let copyable = !DiaryCopy.day(day, in: dayMeals).isEmpty
        let dishItems = DishFromMeals.items(dayMeals)
        NavigationStack {
            List {
                Section {
                    row(T("plan3.select"), T("book4.tag.select.d"), "checkmark.circle", enabled: copyable) { close(onSelect) }
                    row(T("plan3.copyDay"), T("book4.tag.copy.d"), "doc.on.doc", enabled: copyable) { close(onCopy) }
                    if !DiaryClipboard.shared.isEmpty {
                        row(T("plan3.pasteHere"), T("book4.tag.paste.d"), "doc.on.clipboard", enabled: true) { close(onPaste) }
                    }
                    row(T("plan3.note.title"), T("book4.tag.note.d"), "note.text", enabled: true) { close(onNote) }
                } footer: {
                    Text(T("book4.tag.purpose"))
                }
                Section {
                    NavigationLink {
                        OwnDishEditor(prefill: dishItems, prefillName: T("book4.tag.dishName", day.shown(.dateTime.weekday(.abbreviated).day().month())))
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Label(T("book4.tag.dish"), systemImage: "book.closed")
                            Text(T("book4.tag.dish.d"))
                                .font(.caption)
                                .foregroundStyle(Color.surfaceSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .disabled(dishItems.isEmpty)
                } footer: {
                    Text(dishItems.isEmpty ? T("book4.tag.dish.none") : T("book4.tag.dish.footer"))
                }
            }
            .navigationTitle(T("book4.tag.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
        }
    }

    private func row(_ title: String, _ detail: String, _ symbol: String, enabled: Bool,
                     action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 2) {
                Label(title, systemImage: symbol).foregroundStyle(.primary)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.5)
    }

    private func close(_ action: @escaping () -> Void) {
        dismiss()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { action() }
    }
}

// MARK: - Planzeile im Tagebuch (V2)

/// „Geplant: …“ mit „Gegessen eintragen“ und „Entfällt“ ab dem geplanten Tag. Zählt nie als gegessen.
struct PlannedOccurrenceRow: View {
    @Environment(\.theme) private var theme
    let occurrence: PlanOccurrence
    let showsNumbers: Bool
    let onEat: () -> Void
    let onSkip: () -> Void
    let onReopen: () -> Void
    let onEdit: () -> Void

    var body: some View {
        let item = occurrence.item
        let state = occurrence.state
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "calendar.badge.clock")
                    .foregroundStyle(Color.surfaceSecondary)
                    .accessibilityHidden(true)
                Text(T("book4.planned.row", item.name))
                    .font(.subheadline)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                if item.repeatsWeekly {
                    Image(systemName: "repeat")
                        .font(.caption)
                        .foregroundStyle(Color.surfaceSecondary)
                        .accessibilityLabel(T("book4.plan.weekly"))
                }
                Button(action: onEdit) {
                    Image(systemName: "ellipsis")
                        .font(.caption.weight(.bold))
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(Color.secondary.opacity(0.12)))
                }
                .buttonStyle(.borderless)
                .accessibilityLabel(T("book4.planned.edit", item.name))
            }
            Text(detailText(item))
                .font(.caption)
                .foregroundStyle(Color.surfaceSecondary)
            Text(stateText(state))
                .font(.caption)
                .foregroundStyle(Color.surfaceSecondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 1)
                .overlay(Capsule().strokeBorder(Color.secondary.opacity(0.4), lineWidth: 0.5))
            if state == .due || state == .missed {
                HStack(spacing: 8) {
                    Button(action: onEat) {
                        Label(T("book4.planned.eat"), systemImage: "checkmark")
                            .font(.subheadline.weight(.semibold))
                            .frame(minHeight: 36)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(theme.accent)
                    Button(action: onSkip) {
                        Text(T("book4.planned.skip"))
                            .font(.subheadline)
                            .frame(minHeight: 36)
                    }
                    .buttonStyle(.bordered).tint(Color.primary)
                }
            } else if state == .skipped {
                Button(action: onReopen) {
                    Text(T("book4.planned.reopen")).font(.subheadline)
                }
                .buttonStyle(.bordered).tint(Color.primary)
            }
        }
        .padding(.vertical, 4)
        .opacity(state == .missed || state == .skipped ? 0.7 : 1)
        .accessibilityElement(children: .contain)
    }

    private func detailText(_ item: PlannedMeal) -> String {
        guard item.hasValues else { return T("book4.planned.noValues") }
        guard showsNumbers else { return T("book4.planned.withValues") }
        return item.preview().kcalText
    }

    private func stateText(_ state: PlanItemState) -> String {
        switch state {
        case .upcoming: return T("book4.planned.upcoming")
        case .due: return T("book4.planned.due")
        case .missed: return T("book4.planned.missed")
        case .skipped: return T("book4.planned.skipped")
        case .done: return T("book4.planned.done")
        }
    }
}

// MARK: - Mahlzeit einplanen (`PL-PLAN`, der eine Planungs-Editor)

/// Planposition anlegen oder ändern: Tag, Platz, einmal oder jede Woche, Name (auch ohne Werte, z. B. „Restaurant“) und
/// wahlweise ein Lebensmittel oder Gericht. Vorschau „Was das für den Rest bedeutet“. Zählt nie als gegessen.
struct PlanMealEditor: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    @Query(sort: \PlannedMeal.date) private var planned: [PlannedMeal]
    @AppStorage(MealSlots.storageKey) private var slotsRaw = ""

    let existing: PlannedMeal?
    /// Vorkommen, von dem aus geändert wird (für „Nur dieses Mal“).
    let occurrenceDay: Date?
    /// Einstieg (G-44): bestimmt nur den Rückweg nach dem Speichern, nie, was der Editor zeigt.
    let route: PlanEditorRoute?
    /// Nach dem Speichern: Rückweg des Einstiegs (Tagebuch, Feste Mahlzeiten, Blatt „Eintragen“).
    let onSaved: ((PlanEditorReturn) -> Void)?
    @State private var day: Date
    @State private var slotID: String
    @State private var weekly: Bool
    @State private var name: String
    @State private var content: MealValues?
    @State private var picking = false
    @State private var confirmDelete = false
    /// Stand beim Öffnen; weicht die Eingabe davon ab, fragt „Abbrechen“ nach.
    @State private var start: String?
    /// Genau eine Schreibung je geöffnetem Editor (G-44).
    @State private var write = PlanEditorWrite()

    /// Der eine Weg (G-44): jeder Einstieg baut eine `PlanEditorRoute`; die vorhandene Position kommt per ID.
    init(route: PlanEditorRoute, existing: PlannedMeal? = nil, prefill: Meal? = nil,
         onSaved: ((PlanEditorReturn) -> Void)? = nil) {
        self.init(day: route.day, slotID: route.slotID, existing: existing, occurrenceDay: route.occurrenceDay,
                  prefill: prefill, prefillName: route.name, route: route, onSaved: onSaved)
    }

    init(day: Date, slotID: String? = nil, existing: PlannedMeal? = nil, occurrenceDay: Date? = nil, prefill: Meal? = nil,
         prefillName: String = "", route: PlanEditorRoute? = nil, onSaved: ((PlanEditorReturn) -> Void)? = nil) {
        self.existing = existing
        self.occurrenceDay = occurrenceDay
        self.route = route
        self.onSaved = onSaved
        let start: (day: Date, slotID: String) = PlanEditorRoute.start(day: day, slotID: slotID, existing: existing,
                                                                       slots: MealSlots.load())
        _day = State(initialValue: start.day)
        _slotID = State(initialValue: start.slotID)
        _weekly = State(initialValue: existing?.repeatsWeekly ?? false)
        let startName: String = existing?.name ?? prefill?.name ?? prefillName
        _name = State(initialValue: startName)
        if let existing, existing.hasValues {
            _content = State(initialValue: existing.values)
        } else if let prefill {
            _content = State(initialValue: MealValues(prefill))
        } else {
            _content = State(initialValue: nil)
        }
    }

    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var entered: String {
        let values: String = content.map { "\($0.name)|\($0.kcal)" } ?? ""
        return "\(DayCompleteness.dayKey(day))|\(slotID)|\(weekly)|\(name)|\(values)"
    }
    private var hasChanges: Bool { start != nil && start != entered }
    private var canSave: Bool { !trimmedName.isEmpty || content != nil }

    var body: some View {
        let slots = MealSlots.decode(slotsRaw)
        NavigationStack {
            Form {
                Section {
                    // Wochentag direkt am Datum (Urteil Aufgaben-1, Aufgabe d): „Samstag“ statt nur „05.12.2026“.
                    DatePicker(selection: $day,
                               in: Calendar.app.startOfDay(for: .now)...DiaryPlanning.lastMoment(),
                               displayedComponents: .date) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("book4.plan.day"))
                            Text(day.shown(.dateTime.weekday(.wide)))
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color.surfaceSecondary)
                        }
                    }
                    Picker(T("book4.target.slot"), selection: $slotID) {
                        ForEach(slots) { slot in Text(MealSlots.title(slot)).tag(slot.id) }
                    }
                    Picker(T("book4.plan.repeat"), selection: $weekly) {
                        Text(T("book4.plan.once")).tag(false)
                        Text(T("book4.plan.weekly")).tag(true)
                    }
                    .pickerStyle(.segmented)
                } footer: {
                    Text(weekly ? T("book4.plan.weekly.d", day.shown(.dateTime.weekday(.wide))) : T("book4.plan.purpose"))
                }
                Section {
                    TextField(T("book4.plan.name"), text: $name)
                    if let content {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(content.name)
                                if BookingProtection.showsNumbers(plan: planStore.plan) {
                                    Text(content.makeMeal(at: day).kcalText)
                                        .font(.caption.monospacedDigit())
                                        .foregroundStyle(Color.surfaceSecondary)
                                }
                            }
                            Spacer()
                            Button(T("book4.plan.removeContent")) { self.content = nil }
                                .buttonStyle(.borderless)
                                .font(.footnote)
                        }
                    }
                    Button {
                        picking = true
                    } label: {
                        Label(content == nil ? T("book4.plan.choose") : T("book4.plan.chooseOther"), systemImage: "magnifyingglass")
                    }
                } header: {
                    Text(T("book4.plan.what"))
                } footer: {
                    Text(T("book4.plan.what.d"))
                }
                Section {
                    Text(previewText)
                        .fixedSize(horizontal: false, vertical: true)
                } header: {
                    Text(T("book4.preview.title"))
                }
                if existing != nil {
                    Section {
                        Button(T("book4.plan.delete"), role: .destructive) {
                            if existing?.repeatsWeekly == true { confirmDelete = true } else { delete(wholeSeries: true) }
                        }
                    }
                }
            }
            .confirmationDialog(T("book4.plan.delete"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("book4.plan.deleteOnce")) { delete(wholeSeries: false) }
                Button(T("book4.plan.endSeries"), role: .destructive) { delete(wholeSeries: true) }
                Button(T("common.cancel"), role: .cancel) {}
            }
            .sheet(isPresented: $picking) {
                QuickAddView(day: day, slotID: slotID, mode: .pick) { meal in
                    content = MealValues(meal)
                    if trimmedName.isEmpty { name = meal.name }
                }
            }
            .keepsDraft(hasChanges)
            .onAppear { if start == nil { start = entered } }
            .navigationTitle(existing == nil ? T("book4.plan.title") : T("book4.plan.editTitle"))
            // Großer Titel in eigener Zeile: zwischen „Abbrechen“ und „Einplanen“ wurde er sonst abgeschnitten (Bild 13g).
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(existing == nil ? T("book4.plan.save") : T("common.save")) { save(slots: slots) }
                        .disabled(!canSave)
                }
            }
        }
    }

    /// „Für die anderen Mahlzeiten bleiben etwa …“ bzw. ohne Werte „Dein Tagesziel bleibt gleich“.
    private var previewText: String {
        let calendar = Calendar.app
        let target = planStore.plan?.kcalTarget(on: day) ?? 0
        let counted = meals.on(day).totals.kcal
        let mealIDs = Set(meals.map(\.id))
        let others = DiaryPlanning.occurrences(on: day, items: planned, mealIDs: mealIDs)
            .filter { $0.item.id != existing?.id && $0.item.hasValues && $0.state != .skipped }
        let otherKcal = others.reduce(0.0) { $0 + $1.item.kcal }
        let made: Meal? = content.map { $0.makeMeal(at: calendar.startOfDay(for: day)) }
        let span: (low: Double, high: Double) = made?.kcalSpan ?? (0, 0)
        return PlanPreview.text(hasValues: content != nil, planned: span, target: target, counted: counted,
                                otherPlanned: otherKcal, showsNumbers: BookingProtection.showsNumbers(plan: planStore.plan),
                                plannedValue: made?.kcal)
    }

    private func save(slots: [MealSlotDef]) {
        guard canSave else { return }
        let slot: MealSlotDef = MealSlots.slot(id: slotID, in: slots) ?? MealSlots.slot(for: Date.now, in: slots)
        guard let item = write.save(existing: existing, name: name, values: content, day: day, slot: slot,
                                    weekly: weekly, context: context) else { return }
        Haptics.success()
        if let route {
            let back: PlanEditorReturn = route.returnPath(savedDay: item.date, savedSlotID: item.slotID, itemID: item.id)
            onSaved?(back)
        }
        dismiss()
    }

    private func delete(wholeSeries: Bool) {
        guard let existing else { return }
        DiaryPlanning.cancel(existing, day: occurrenceDay ?? day, wholeSeries: wholeSeries, context: context)
        Haptics.success()
        dismiss()
    }
}

extension PlannedMeal {
    /// Inhalt ersetzen (mit Werten) oder entfernen (nur Name, zählt nie).
    func apply(values: MealValues?, name: String) {
        if let v = values {
            kcal = v.kcal
            protein = v.protein
            carbs = v.carbs
            fat = v.fat
            confidence = v.confidence
            photo = v.photo
            itemsData = v.itemsData
            source = v.source
            kcalLow = v.kcalLow
            kcalHigh = v.kcalHigh
            proteinLow = v.proteinLow
            proteinHigh = v.proteinHigh
            confirmed = v.confirmed
            microsData = v.microsData
            amount = v.amount
            unit = v.unit
            hasValues = true
        } else {
            kcal = 0
            protein = 0
            carbs = 0
            fat = 0
            confidence = "manual"
            photo = nil
            itemsData = nil
            source = Meal.Origin.own.rawValue
            kcalLow = 0
            kcalHigh = 0
            proteinLow = 0
            proteinHigh = 0
            microsData = nil
            amount = 0
            unit = ""
            hasValues = false
        }
        if !name.isEmpty { self.name = name }
    }
}

// MARK: - Feste Mahlzeiten (`PL-FEST`)

/// Alle kommenden Planpositionen und der eine Weg zum Einplanen. Für den Plan-Reiter („Feste Mahlzeiten · einmal oder
/// jede Woche“); öffnet denselben Editor wie das „+“ an einem künftigen Tag im Tagebuch.
struct FixedMealsView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \PlannedMeal.date) private var planned: [PlannedMeal]
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    @AppStorage(MealSlots.storageKey) private var slotsRaw = ""
    /// Planungs-Editor über dieselbe Route wie im Tagebuch (G-44): neu oder eine Zeile ändern.
    @State private var route: PlanEditorRoute?
    /// Rückweg nach „Speichern“: die gespeicherte Position bleibt kurz hervorgehoben.
    @State private var highlighted: UUID?

    var body: some View {
        let slots = MealSlots.decode(slotsRaw)
        let upcoming = DiaryPlanning.upcoming(items: planned, mealIDs: Set(meals.map(\.id)))
        List {
            Section {
                Button {
                    route = .new(from: .fixedMeals, day: PlanEditorRoute.tomorrow(), slotID: nil)
                } label: {
                    Label(T("book4.fest.add"), systemImage: "calendar.badge.plus")
                        .font(.body.weight(.semibold))
                }
            } footer: {
                Text(T("book4.fest.purpose"))
            }
            Section {
                if upcoming.isEmpty {
                    Text(T("book4.fest.empty")).foregroundStyle(Color.surfaceSecondary)
                }
                ForEach(upcoming) { occurrence in
                    occurrenceButton(occurrence, slots: slots)
                }
            } header: {
                Text(T("book4.fest.upcoming"))
            }
        }
        .navigationTitle(T("book4.fest.title"))
        .sheet(item: $route) { target in
            PlanMealEditor(route: target, existing: planned.first { $0.id == target.existingID }) { back in
                returnFromEditor(back)
            }
        }
        .onAppear(perform: applyScreenshotState)
    }

    private func occurrenceButton(_ occurrence: PlanOccurrence, slots: [MealSlotDef]) -> some View {
        let marked: Bool = highlighted == occurrence.item.id
        return Button {
            route = .edit(from: .fixedMeals, occurrence: occurrence)
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(occurrence.item.name).foregroundStyle(.primary)
                Text(occurrenceLine(occurrence, slots: slots))
                    .font(.caption)
                    .foregroundStyle(Color.surfaceSecondary)
                if marked {
                    Text(T("astra2.fest.saved")).font(.caption.weight(.semibold))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .listRowBackground(marked ? Color.primary.opacity(0.08) : nil)
    }

    /// Rückweg (G-44): nach dem Speichern bleibt man in der Liste, die gespeicherte Zeile ist markiert.
    private func returnFromEditor(_ back: PlanEditorReturn) {
        guard case .fixedMeals(let itemID) = back else { return }
        withAnimation(.snappy) { highlighted = itemID }
        if ScreenshotSupport.holdsBars { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            withAnimation { if highlighted == itemID { highlighted = nil } }
        }
    }

    /// Nur Bildschirmfotos: `-taskShot g-fest-editor` öffnet dieselbe Planposition im Editor (Einstieg Feste
    /// Mahlzeiten), `g-fest-saved` zeigt die Zeile wie nach „Speichern“ markiert (G-44, Bilder 24e, 24f).
    private func applyScreenshotState() {
        guard let shot = ScreenshotSupport.taskShot, route == nil, highlighted == nil else { return }
        let name: String = TaskShots.restaurantName
        let upcoming = DiaryPlanning.upcoming(items: planned, mealIDs: Set(meals.map(\.id)))
        guard let occurrence = upcoming.first(where: { $0.item.name == name }) else { return }
        if shot == "g-fest-editor" {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { route = .edit(from: .fixedMeals, occurrence: occurrence) }
        } else if shot == "g-fest-saved" {
            highlighted = occurrence.item.id
        }
    }

    private func occurrenceLine(_ occurrence: PlanOccurrence, slots: [MealSlotDef]) -> String {
        let slot = MealSlots.title(forID: MealSlots.resolvedID(slotID: occurrence.item.slotID, date: occurrence.item.date, in: slots), in: slots)
        let dayText = BookingDraft.dayText(occurrence.day)
        let kind = occurrence.item.repeatsWeekly ? T("book4.plan.weekly") : T("book4.plan.once")
        let values = occurrence.item.hasValues ? "" : " · " + T("book4.planned.noValues")
        return "\(dayText) · \(slot) · \(kind)\(values)"
    }
}

// MARK: - Kalender (`TB-KAL`) mit Stand, Plan-Punkt, Wiege-Punkt und Tagesliste (150)

struct DiaryCalendarSheet: View {
    enum Mode: String, CaseIterable, Identifiable {
        case calendar, list
        var id: String { rawValue }
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    @Query(sort: \PlannedMeal.date) private var planned: [PlannedMeal]
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]
    @Binding var day: Date
    @State private var month: Date
    @State private var mode: Mode

    init(day: Binding<Date>, startInList: Bool = false) {
        _day = day
        _month = State(initialValue: day.wrappedValue)
        _mode = State(initialValue: startInList ? .list : .calendar)
    }

    private var calendar: Calendar { DiaryWeek.calendar }

    var body: some View {
        let info = DayInfo.make(meals: meals, planned: planned, weights: weights, marks: DayCompleteness.load())
        NavigationStack {
            VStack(spacing: 0) {
                Picker(T("book4.kal.mode"), selection: $mode) {
                    Text(T("book4.kal.calendar")).tag(Mode.calendar)
                    Text(T("book4.kal.list")).tag(Mode.list)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                monthBar
                if mode == .calendar {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            grid(info)
                            legend
                        }
                        .padding(16)
                    }
                } else {
                    dayList(info)
                }
            }
            .navigationTitle(T("diary.calendar.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("diary.today")) { choose(.now) }
                }
            }
        }
    }

    private var monthBar: some View {
        let lastMonth = calendar.dateInterval(of: .month, for: DiaryPlanning.lastDay())?.start ?? .now
        let thisMonth = calendar.dateInterval(of: .month, for: month)?.start ?? month
        return HStack {
            Button { shift(-1) } label: { Image(systemName: "chevron.left").frame(width: 44, height: 44) }
                .accessibilityLabel(T("book4.kal.prev"))
            Spacer()
            Text(month.shown(.dateTime.month(.wide).year()))
                .font(.headline)
            Spacer()
            Button { shift(1) } label: { Image(systemName: "chevron.right").frame(width: 44, height: 44) }
                .disabled(thisMonth >= lastMonth)
                .accessibilityLabel(T("book4.kal.next"))
        }
        .padding(.horizontal, 8)
    }

    private func shift(_ months: Int) {
        month = calendar.date(byAdding: .month, value: months, to: month) ?? month
    }

    private func monthDays() -> [Date?] {
        guard let interval = calendar.dateInterval(of: .month, for: month) else { return [] }
        let first = interval.start
        let weekday = calendar.component(.weekday, from: first)
        let offset = (weekday - calendar.firstWeekday + 7) % 7
        let count = calendar.range(of: .day, in: .month, for: first)?.count ?? 30
        var out: [Date?] = Array(repeating: nil, count: offset)
        for index in 0..<count {
            out.append(calendar.date(byAdding: .day, value: index, to: first))
        }
        return out
    }

    private func grid(_ info: DayInfo) -> some View {
        let days = monthDays()
        let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
        let symbols = DiaryWeek.days(containing: .now).map { $0.shown(.dateTime.weekday(.narrow)) }
        // GP-0150 (D303): sieben Spalten passen bei den größten Schriften nicht; in Stufe 2 wird das Raster gedeckelt (Vorlesetext je Tag bleibt).
        return LazyVGrid(columns: columns, spacing: 6) {
            ForEach(Array(symbols.enumerated()), id: \.offset) { _, symbol in
                Text(symbol).font(.caption2).foregroundStyle(Color.surfaceSecondary)
            }
            ForEach(Array(days.enumerated()), id: \.offset) { _, entry in
                if let date = entry {
                    cell(date, info: info)
                } else {
                    Color.clear.frame(height: 52)
                }
            }
        }
        .dynamicTypeSize(Z2XxlLayout.cappedRange(stage2: Z2MonthDots.isStage2()))
    }

    private func cell(_ date: Date, info: DayInfo) -> some View {
        let key = DayCompleteness.dayKey(date)
        let isFuture = calendar.startOfDay(for: date) > calendar.startOfDay(for: .now)
        let status = info.status(for: key)
        let selected = calendar.isDate(date, inSameDayAs: day)
        let stage2 = Z2MonthDots.isStage2()
        let hasEntry = !DayStatusRules.visible(info.meals[key] ?? []).isEmpty
        let mark = Z2MonthDots.mark(stage2: stage2, hasEntry: hasEntry)
        return Button {
            choose(date)
        } label: {
            VStack(spacing: 2) {
                Text(date.shown(.dateTime.day()))
                    .font(.subheadline.weight(calendar.isDateInToday(date) ? .bold : .regular))
                    .monospacedDigit()
                if stage2 {
                    Circle().fill(theme.accent).frame(width: 8, height: 8)
                        .opacity(mark == .dot ? 1 : 0)
                        .accessibilityHidden(true)
                } else {
                    if isFuture {
                        Image(systemName: "circle").font(.system(size: 9)).opacity(0)
                    } else {
                        Image(systemName: status.symbol)
                            .font(.system(size: 11))
                            .foregroundStyle(status == .complete || status == .nothingEaten ? theme.accent : Color.secondary)
                    }
                    HStack(spacing: 3) {
                        Circle().fill(Color.secondary).frame(width: 4, height: 4)
                            .opacity(info.planDays.contains(key) ? 1 : 0)
                        Image(systemName: "scalemass.fill").font(.system(size: 7)).foregroundStyle(Color.surfaceSecondary)
                            .opacity(info.weighDays.contains(key) ? 1 : 0)
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(selected ? Color.primary.opacity(0.1) : Color.clear))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(date > DiaryPlanning.lastMoment())
        .accessibilityLabel(stage2 ? Z2MonthDots.label(date: date, hasEntry: hasEntry)
                            : cellLabel(date, key: key, status: status, isFuture: isFuture, info: info))
        .accessibilityHint(stage2 ? T("gp149.month.hint") : "")
        .accessibilityAddTraits(stage2 && selected ? .isSelected : [])
    }

    private func cellLabel(_ date: Date, key: String, status: DayStatus, isFuture: Bool, info: DayInfo) -> String {
        var parts = [date.shown(date: .complete, time: .omitted)]
        if !isFuture { parts.append(status.title) }
        if info.planDays.contains(key) { parts.append(T("book4.kal.planned")) }
        if info.weighDays.contains(key) { parts.append(T("book4.kal.weighed")) }
        return parts.joined(separator: ", ")
    }

    /// Zeichen und Wort je Stand, dazu Plan- und Wiege-Punkt (nicht nur Farbe).
    @ViewBuilder private var legend: some View {
        if Z2MonthDots.isStage2() {
            HStack(alignment: .top, spacing: 8) {
                Circle().fill(theme.accent).frame(width: 8, height: 8).padding(.top, 5).accessibilityHidden(true)
                Text(T("z2.month.legend"))
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(.caption)
        } else {
            legacyLegend
        }
    }

    private var legacyLegend: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach([DayStatus.complete, .partial, .notRecorded, .incomplete, .nothingEaten]) { status in
                Label(status.title, systemImage: status.symbol)
            }
            HStack(spacing: 6) {
                Circle().fill(Color.secondary).frame(width: 6, height: 6)
                Text(T("book4.kal.planned"))
            }
            Label(T("book4.kal.weighed"), systemImage: "scalemass.fill")
            Text(T("book4.kal.legend.d"))
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.caption)
    }

    /// Tagesliste (150): jeder Tag des Monats bis heute, mit Stand, Summe (nach Schutz), Plan- und Wiege-Punkt.
    private func dayList(_ info: DayInfo) -> some View {
        let today = calendar.startOfDay(for: .now)
        let days = monthDays().compactMap { $0 }.filter { $0 <= today || info.planDays.contains(DayCompleteness.dayKey($0)) }
        let showsNumbers = BookingProtection.showsNumbers(plan: planStore.plan)
        return List {
            ForEach(days.reversed(), id: \.self) { date in
                let key = DayCompleteness.dayKey(date)
                let isFuture = date > today
                Button {
                    choose(date)
                } label: {
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(date.shown(.dateTime.weekday(.abbreviated).day().month()))
                                .foregroundStyle(.primary)
                            if !isFuture {
                                Label(info.status(for: key).title, systemImage: info.status(for: key).symbol)
                                    .font(.caption)
                                    .foregroundStyle(Color.surfaceSecondary)
                            }
                        }
                        Spacer()
                        if info.planDays.contains(key) {
                            Text(T("book4.kal.planned")).font(.caption2).foregroundStyle(Color.surfaceSecondary)
                        }
                        if info.weighDays.contains(key) {
                            Image(systemName: "scalemass.fill").font(.caption2).foregroundStyle(Color.surfaceSecondary)
                                .accessibilityLabel(T("book4.kal.weighed"))
                        }
                        if showsNumbers, let text = info.kcalText(for: key) {
                            Text(text).font(.subheadline.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .listStyle(.plain)
    }

    private func choose(_ date: Date) {
        day = Calendar.app.startOfDay(for: date)
        dismiss()
    }
}

/// Je Tag: Erfassungsstand, Summe, Plan- und Wiege-Punkt (einmal gerechnet für Kalender und Tagesliste).
struct DayInfo {
    var meals: [String: [Meal]]
    var marks: [String: Bool]
    var planDays: Set<String>
    var weighDays: Set<String>

    static func make(meals: [Meal], planned: [PlannedMeal], weights: [WeightEntry], marks: [String: Bool],
                     now: Date = .now, calendar: Calendar = .app) -> DayInfo {
        var byDay: [String: [Meal]] = [:]
        for meal in meals {
            byDay[DayCompleteness.dayKey(meal.date, calendar: calendar), default: []].append(meal)
        }
        let mealIDs = Set(meals.map(\.id))
        var plans: Set<String> = []
        let today = calendar.startOfDay(for: now)
        for offset in -31...DiaryPlanning.horizonDays {
            guard let date = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            if DiaryPlanning.hasOpenPlan(on: date, items: planned, mealIDs: mealIDs, now: now, calendar: calendar) {
                plans.insert(DayCompleteness.dayKey(date, calendar: calendar))
            }
        }
        let weighs = Set(weights.map { DayCompleteness.dayKey($0.date, calendar: calendar) })
        return DayInfo(meals: byDay, marks: marks, planDays: plans, weighDays: weighs)
    }

    func status(for key: String) -> DayStatus {
        DayStatusRules.status(dayMeals: meals[key] ?? [], mark: marks[key])
    }

    func kcalText(for key: String) -> String? {
        let list = DayStatusRules.visible(meals[key] ?? [])
        guard !list.isEmpty else { return nil }
        return list.kcalTotalText
    }
}

// MARK: - Mahlzeitenplätze (`TB-DAR#Plätze`, E-38)

struct MealSlotsSettings: View {
    @AppStorage(MealSlots.storageKey) private var slotsRaw = ""
    @State private var newName = ""

    var body: some View {
        let slots = MealSlots.decode(slotsRaw)
        Section {
            ForEach(slots) { slot in
                VStack(alignment: .leading, spacing: 4) {
                    TextField(MealSlots.isBuiltIn(slot.id) ? T("slot.\(slot.id)") : T("book4.slot.unnamed"),
                              text: Binding(get: { slot.name }, set: { slotsRaw = MealSlots.encode(MealSlots.renaming(slot.id, to: $0, in: MealSlots.decode(slotsRaw))) }))
                        .font(.body.weight(.semibold))
                    Stepper(value: Binding(get: { slot.startHour },
                                           set: { slotsRaw = MealSlots.encode(MealSlots.moving(slot.id, toHour: $0, in: MealSlots.decode(slotsRaw))) }),
                            in: 0...23) {
                        Text(T("book4.slots.from", DiaryTimeline.date(on: .now, hour: slot.startHour).shown(date: .omitted, time: .shortened)))
                            .font(.subheadline)
                            .foregroundStyle(Color.surfaceSecondary)
                    }
                }
                .swipeActions {
                    if !MealSlots.isBuiltIn(slot.id) {
                        Button(role: .destructive) {
                            slotsRaw = MealSlots.encode(MealSlots.removing(slot.id, in: MealSlots.decode(slotsRaw)))
                        } label: {
                            Label(T("common.delete"), systemImage: "trash")
                        }
                    }
                }
            }
            if slots.count < MealSlots.maxCount {
                HStack {
                    TextField(T("book4.slots.newName"), text: $newName)
                    Button(T("book4.slots.add")) {
                        let list = MealSlots.adding(name: newName, startHour: 20, to: MealSlots.decode(slotsRaw))
                        slotsRaw = MealSlots.encode(list)
                        newName = ""
                        Haptics.tick()
                    }
                    .disabled(newName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        } header: {
            Text(T("book4.slots.title"))
        } footer: {
            Text(T("book4.slots.d"))
        }
    }
}
