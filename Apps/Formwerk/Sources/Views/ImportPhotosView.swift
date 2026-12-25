import PhotosUI
import SwiftData
import SwiftUI
import PhotoCore

/// Ältere Fotos mit ihrem Datum in den Verlauf holen. Ohne KI, nichts wird übertragen.
struct ImportPhotosView: View {
    struct Item: Identifiable {
        let id = UUID()
        let image: UIImage
        var date: Date
        /// Stand das Datum im Foto?
        let dateFromPhoto: Bool
    }

    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \CheckIn.date, order: .reverse) private var checkIns: [CheckIn]

    @State private var picked: [PhotosPickerItem] = []
    @State private var items: [Item] = []
    @State private var isWorking = false
    @State private var failed = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(T("import.body")).font(.body).foregroundStyle(Ink.sub)
                    if items.isEmpty {
                        picker(T("import.pick")).buttonStyle(.formMain)
                    } else {
                        ForEach($items) { $item in
                            row($item)
                            Hairline()
                        }
                        picker(T("import.more")).buttonStyle(.formText)
                        Button(T("import.save")) { Task { await save() } }.buttonStyle(.formMain)
                    }
                    if isWorking { ProgressView().frame(maxWidth: .infinity) }
                }
                .disabled(isWorking)
                .fixedSize(horizontal: false, vertical: true)
                .padding(20)
            }
            .background(Ink.ground.ignoresSafeArea())
            .navigationTitle(T("import.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
        .tint(theme.accent)
        .onChange(of: picked) { _, new in
            guard !new.isEmpty else { return }
            picked = []
            Task { await load(new) }
        }
        .alert(T("import.failed"), isPresented: $failed) { Button(T("common.ok")) {} }
        .privacyShield()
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
            DatePicker(T("import.date"), selection: item.date, in: ...Date.now, displayedComponents: .date)
                .labelsHidden()
            Text(item.wrappedValue.dateFromPhoto ? T("import.date.found") : T("import.date.missing"))
                .font(.footnote).foregroundStyle(Ink.sub)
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
            items.append(Item(image: image, date: date ?? .now, dateFromPhoto: date != nil))
        }
        items.sort { $0.date < $1.date }
    }

    private func save() async {
        guard !isWorking else { return }
        isWorking = true
        defer { isWorking = false }
        let newest = (items.map(\.date) + checkIns.map(\.date)).max()
        for item in items {
            let outline = await OutlineVision.outline(from: item.image)
            do {
                try CheckInStore.add(images: [item.image], date: item.date, outline: outline, analysis: nil, in: context)
            } catch {
                failed = true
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

/// Gewicht oder Taillenmaß von Hand eintragen, ohne Foto.
struct MeasureSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \BodyMeasure.date, order: .reverse) private var measures: [BodyMeasure]

    @State private var date = Date.now
    @State private var weightText = ""
    @State private var waistText = ""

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
                if !measures.isEmpty {
                    Section(T("measure.entries")) {
                        ForEach(measures) { entry in
                            LabeledContent(entry.date.shortDay, value: text(entry))
                        }
                        .onDelete { offsets in
                            for index in offsets { context.delete(measures[index]) }
                            try? context.save()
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
        .tint(theme.accent)
        .privacyShield()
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
        try? context.save()
        if kilos > 0, Calendar.current.isDateInToday(date) { planStore.plan?.weightKg = kilos }
        Haptics.success()
        dismiss()
    }
}
