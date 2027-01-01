import PhotosUI
import SwiftData
import SwiftUI
import PhotoCore

/// Ältere Fotos mit ihrem Datum in den Verlauf holen. Ohne KI, nichts wird übertragen.
struct ImportPhotosView: View {
    struct Item: Identifiable {
        let id = UUID()
        let image: UIImage
        /// `nil` = steht nicht im Foto und wurde noch nicht genannt.
        var date: Date?
        /// Datum, wie es im Foto steht. Für die Altersprüfung zählt es immer, auch wenn jemand ein anderes einstellt.
        let fileDate: Date?
        var dateFromPhoto: Bool { fileDate != nil && date == fileDate }
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \CheckIn.date, order: .reverse) private var checkIns: [CheckIn]

    @State private var picked: [PhotosPickerItem] = []
    @State private var items: [Item] = ScreenshotSupport.opensImport ? [Item(image: ScreenshotSupport.livePicture, date: ScreenshotSupport.oldDate, fileDate: ScreenshotSupport.oldDate)] : []
    @State private var isWorking = false
    @State private var failed = false
    /// Am Speichern lag es, nicht am Foto. Was noch nicht gespeichert ist, bleibt in der Liste.
    @State private var notSaved = false
    /// Auf allen diesen Fotos dieselbe Kleidung? `nil` = noch nicht beantwortet, dann ohne Vergleich.
    @State private var sameClothes: Bool?
    /// „Dasselbe wie am …“: mit welchem früheren Foto diese Kleidung übereinstimmt.
    @State private var match: OutfitOption?
    @State private var isOtherClothes = false

    /// Kleidung der Fotos, die schon im Verlauf liegen.
    private var outfits: [OutfitOption] { OutfitOption.options(from: checkIns.map(\.bodyPhoto), limit: OutfitOption.longLimit) }
    /// Dieselbe Frage wie nach der Aufnahme. Bei mehreren Fotos nur, wenn sie untereinander zusammenpassen.
    private var asksForMatch: Bool { !outfits.isEmpty && (items.count == 1 || sameClothes == true) }

    private var hasMinor: Bool { items.contains { isMinor($0) } }
    private var canSave: Bool { !hasMinor && items.allSatisfy { $0.date != nil } }

    private func isMinor(_ item: Item) -> Bool {
        planStore.plan?.mayBeMinor(onAnyOf: [item.date, item.fileDate].compactMap { $0 }) == true
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(T("import.body") + " " + T("import.own")).font(.body).foregroundStyle(Ink.sub)
                    if items.isEmpty {
                        picker(T("import.pick")).buttonStyle(.formMain)
                    } else {
                        ForEach($items) { $item in
                            row($item)
                            Hairline()
                        }
                        picker(T("import.more")).buttonStyle(.formText)
                        if items.count > 1 {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(T("import.clothes")).font(.headline).foregroundStyle(Ink.text)
                                Text(T("clothes.d")).font(.subheadline).foregroundStyle(Ink.sub)
                                Picker(T("import.clothes"), selection: $sameClothes) {
                                    Text(T("common.yes")).tag(Bool?.some(true))
                                    Text(T("common.no")).tag(Bool?.some(false))
                                }
                                .pickerStyle(.segmented)
                            }
                        }
                        if asksForMatch { matchQuestion }
                        Button(T("import.save")) { Task { await save() } }.buttonStyle(.formMain).disabled(!canSave)
                    }
                    if isWorking { ProgressView().frame(maxWidth: .infinity) }
                }
                .disabled(isWorking)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, FormLayout.margin)
                .padding(.vertical, 16)
            }
            .background(Ink.ground.ignoresSafeArea())
            .navigationTitle(T("import.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
        .tint(Ink.text)
        // Ausgewählte Fotos und eingestellte Tage gehen nicht durch ein Wischen verloren; „Abbrechen“ schließt weiter.
        .interactiveDismissDisabled(!items.isEmpty)
        .onChange(of: picked) { _, new in
            guard !new.isEmpty else { return }
            picked = []
            Task { await load(new) }
        }
        .alert(T("import.failed"), isPresented: $failed) { Button(T("common.ok")) {} }
        .saveAlert($notSaved)
        .privacyShield()
    }

    private var matchQuestion: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("clothes.title")).font(.headline).foregroundStyle(Ink.text)
            Text(T("clothes.d")).font(.subheadline).foregroundStyle(Ink.sub)
            ForEach(outfits) { option in
                ChoiceRow(title: T("clothes.same", option.date.dayWithYearIfOld()), isOn: match == option) {
                    match = option
                    isOtherClothes = false
                }
            }
            ChoiceRow(title: T("clothes.other"), isOn: isOtherClothes) {
                match = nil
                isOtherClothes = true
            }
        }
    }

    /// Kennung für alle Fotos zusammen. `nil` = nicht beantwortet, dann ohne Vergleich.
    private func sharedOutfit() -> String? {
        if asksForMatch, let match { return CheckInStore.outfit(for: match, in: checkIns, context: context) }
        // Allererstes Foto: Diese Kleidung ist ab jetzt die eine, wie in der Kamera.
        if items.count == 1 { return isOtherClothes || outfits.isEmpty ? OutfitOption.newID() : nil }
        return sameClothes == true ? OutfitOption.newID() : nil
    }

    private func picker(_ title: String) -> some View {
        PhotosPicker(selection: $picked, maxSelectionCount: 12, matching: .images) { Text(title) }
    }

    @ViewBuilder
    private func row(_ item: Binding<Item>) -> some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    thumb(item.wrappedValue)
                    Spacer()
                    remove(item.wrappedValue)
                }
                dateFields(item)
            }
        } else {
            HStack(alignment: .top, spacing: 14) {
                thumb(item.wrappedValue)
                dateFields(item)
                Spacer(minLength: 0)
                remove(item.wrappedValue)
            }
        }
    }

    private func thumb(_ item: Item) -> some View {
        Image(uiImage: item.image).resizable().scaledToFill()
            .frame(width: 60, height: 80)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .accessibilityHidden(true)
    }

    private func dateFields(_ item: Binding<Item>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            DateChoice(date: item.date)
            Text(isMinor(item.wrappedValue) ? T("import.minor") : item.wrappedValue.dateFromPhoto ? T("import.date.found") : T("import.date.missing"))
                .font(.footnote).foregroundStyle(isMinor(item.wrappedValue) ? Ink.text : Ink.sub)
        }
    }

    private func remove(_ item: Item) -> some View {
        Button {
            items.removeAll { $0.id == item.id }
        } label: {
            Image(systemName: "xmark").foregroundStyle(Ink.sub).frame(width: 44, height: 44)
        }
        .accessibilityLabel(T("import.remove"))
    }

    private func load(_ selection: [PhotosPickerItem]) async {
        isWorking = true
        defer { isWorking = false }
        for entry in selection {
            guard let data = try? await entry.loadTransferable(type: Data.self), let image = ImagePrep.downsampled(data: data, maxSide: 1600) else {
                failed = true
                continue
            }
            let date = PhotoDate.taken(data)
            items.append(Item(image: image, date: date, fileDate: date))
        }
        items.sort { ($0.date ?? .distantFuture) < ($1.date ?? .distantFuture) }
    }

    private func save() async {
        guard !isWorking, canSave else { return }
        isWorking = true
        defer { isWorking = false }
        let newest = (items.compactMap(\.date) + checkIns.map(\.date)).max()
        let shared = sharedOutfit(), isApart = items.count > 1 && sameClothes == false
        for item in items {
            guard let date = item.date else { continue }
            var outline = await OutlineVision.outline(from: item.image)
            // Neigung unbekannt; Kleidung nur, wenn der Nutzer sie genannt hat.
            outline?.capture = CaptureInfo(outfit: isApart ? OutfitOption.newID() : shared)
            do {
                try CheckInStore.add(images: [item.image], date: date, outline: outline, analysis: nil, in: context)
            } catch {
                notSaved = true
                return
            }
            // Schon gespeicherte nicht noch einmal anlegen, falls ein späteres Foto scheitert.
            items.removeAll { $0.id == item.id }
        }
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        await CheckInReminder.reschedule(plan: planStore.plan, last: newest, asks: false)
        dismiss()
    }
}

/// Datum eines Fotos. Ist keines bekannt, steht dort ein Knopf statt „heute“: Ein altes Foto soll nie still das heutige Datum bekommen.
struct DateChoice: View {
    @Binding var date: Date?
    @State private var draft = Date.now
    @State private var isChoosing = false

    var body: some View {
        if let known = date {
            DatePicker(T("import.date"), selection: Binding(get: { known }, set: { date = $0 }), in: ...Date.now, displayedComponents: .date)
                .labelsHidden()
        } else if isChoosing {
            DatePicker(T("import.date"), selection: $draft, in: ...Date.now, displayedComponents: .date).labelsHidden()
            Button(T("import.date.use")) { date = draft }.buttonStyle(.formText)
        } else {
            Button(T("import.date.set")) { isChoosing = true }.buttonStyle(.formText)
        }
    }
}

/// Gewicht oder Taillenmaß von Hand eintragen, ohne Foto.
struct MeasureSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \BodyMeasure.date, order: .reverse) private var measures: [BodyMeasure]

    @State private var date = Date.now
    @State private var weightText = ""
    @State private var waistText = ""
    /// Zuletzt gelöschter Eintrag, für „Rückgängig“.
    @State private var removed: Removed?
    @State private var saveFailed = false

    private struct Removed {
        let date: Date
        let weightKg: Double
        let waistCm: Double
    }

    private var hasDraft: Bool { !NumberInput.isEmpty(weightText) || !NumberInput.isEmpty(waistText) }

    private var weight: Double? { NumberInput.value(weightText, in: NumberInput.weight) }
    private var waist: Double? { NumberInput.value(waistText, in: NumberInput.waist) }
    /// Mindestens ein Wert, und keiner, der nicht stimmen kann.
    private var canSave: Bool {
        (weight != nil || waist != nil) && (weight != nil || NumberInput.isEmpty(weightText)) && (waist != nil || NumberInput.isEmpty(waistText))
    }
    /// Letzter Wert steht blass im leeren Feld.
    private var lastWeight: Double { measures.first { $0.weightKg > 0 }?.weightKg ?? planStore.plan?.weightKg ?? 75 }
    private var lastWaist: Double { measures.first { $0.waistCm > 0 }?.waistCm ?? 85 }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker(T("import.date"), selection: $date, in: ...Date.now, displayedComponents: .date)
                }
                Section {
                    NumberField(title: T("measure.weight"), unit: "kg", placeholder: lastWeight.oneDecimal, range: NumberInput.weight, text: $weightText)
                    NumberField(title: T("measure.waist.tape"), unit: "cm", placeholder: lastWaist.oneDecimal, range: NumberInput.waist, text: $waistText)
                } footer: {
                    Text(T("measure.footer"))
                }
                if !measures.isEmpty || removed != nil {
                    Section(T("measure.entries")) {
                        ForEach(measures) { entry in
                            HStack {
                                LabeledContent(entry.date.shortDay, value: text(entry))
                                Button { remove(entry) } label: {
                                    Image(systemName: "xmark").foregroundStyle(Ink.sub).frame(width: 44, height: 44)
                                }
                                .buttonStyle(.borderless)
                                .accessibilityLabel(T("measure.delete"))
                            }
                        }
                        .onDelete { offsets in
                            for entry in offsets.map({ measures[$0] }) { remove(entry) }
                        }
                        // Bleibt stehen, bis das Blatt schließt: kein Hinweis, der von selbst verschwindet.
                        if removed != nil {
                            HStack {
                                Text(T("measure.deleted"))
                                Spacer(minLength: 8)
                                Button(T("common.undo"), action: undo).buttonStyle(.borderless).frame(minHeight: 44)
                            }
                        }
                    }
                }
            }
            .navigationTitle(T("measure.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save).disabled(!canSave)
                }
            }
        }
        .tint(Ink.text)
        .interactiveDismissDisabled(hasDraft)
        .saveAlert($saveFailed)
        .privacyShield()
    }

    private func remove(_ entry: BodyMeasure) {
        let old = Removed(date: entry.date, weightKg: entry.weightKg, waistCm: entry.waistCm)
        context.delete(entry)
        if context.keep(tells: false) { removed = old } else { saveFailed = true }
    }

    private func undo() {
        guard let removed else { return }
        context.insert(BodyMeasure(date: removed.date, weightKg: removed.weightKg, waistCm: removed.waistCm))
        if context.keep(tells: false) { self.removed = nil } else { saveFailed = true }
    }

    private func text(_ entry: BodyMeasure) -> String {
        var parts: [String] = []
        if entry.weightKg > 0 { parts.append("\(entry.weightKg.oneDecimal) kg") }
        if entry.waistCm > 0 { parts.append("\(entry.waistCm.oneDecimal) cm") }
        return parts.joined(separator: " · ")
    }

    private func save() {
        guard canSave else { return }
        let kilos = weight ?? 0
        context.insert(BodyMeasure(date: date, weightKg: kilos, waistCm: waist ?? 0))
        guard context.keep(tells: false) else {
            saveFailed = true
            return
        }
        if kilos > 0, Calendar.current.isDateInToday(date) { planStore.plan?.weightKg = kilos }
        Haptics.success()
        dismiss()
    }
}
