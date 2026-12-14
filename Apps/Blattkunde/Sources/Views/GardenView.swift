import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Garten“ nach Entwurf Platz 1: Register Garten · Herbar, Gießstreifen der Woche, Pflanzen mit nächstem Gießtag.
struct GardenView: View {
    let onScan: () -> Void
    @Query(sort: \Specimen.createdAt, order: .reverse) private var specimens: [Specimen]
    @State private var register = "garden"
    /// Soll V2: nur Pflanzen zeigen, die für jemanden im Haushalt giftig sind.
    @State private var onlyRisky = false
    @State private var showsLight = false

    private var garden: [Specimen] {
        specimens.filter(\.inGarden).sorted {
            (Watering.daysUntilDue(lastWatered: $0.lastWatered, everyDays: $0.waterEveryDays) ?? 999)
                < (Watering.daysUntilDue(lastWatered: $1.lastWatered, everyDays: $1.waterEveryDays) ?? 999)
        }
    }

    private var shown: [Specimen] {
        let base = register == "garden" ? garden : specimens
        guard onlyRisky else { return base }
        return base.filter { $0.analysis.map { Household.isRisk($0.toxicity) } ?? false }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("garden.title"))
                            .font(HerbFont.name(32, relativeTo: .largeTitle))
                            .foregroundStyle(Herb.ink)
                            .accessibilityAddTraits(.isHeader)
                        Spacer()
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
                        WeekStrip(plants: Array(garden.prefix(6)), title: T("start.week"))
                    }
                    if !Household.members.filter({ $0 != "none" }).isEmpty {
                        Toggle(T("garden.filter.risky"), isOn: $onlyRisky)
                            .font(HerbFont.text(14))
                            .tint(Herb.violet)
                    }
                    if shown.isEmpty {
                        Sheet(dashed: true) {
                            Text(register == "garden" ? T("garden.empty") : T("herbar.empty"))
                                .font(HerbFont.text(14))
                                .foregroundStyle(Herb.mute)
                            Button(action: onScan) { Label(T("start.scan"), systemImage: "camera") }
                                .buttonStyle(OutlineButtonStyle())
                                .padding(.top, 10)
                        }
                    } else {
                        VStack(spacing: 0) {
                            ForEach(shown) { specimen in
                                NavigationLink {
                                    SpecimenDetailView(specimen: specimen)
                                } label: {
                                    SpecimenRow(specimen: specimen, showsWater: register == "garden")
                                }
                                .buttonStyle(.plain)
                                Rectangle().fill(Herb.line).frame(height: 1)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 120)
            }
            .herbSheet()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showsLight) { LightMeterView() }
        }
    }
}

/// Karteireiter: der gewählte Reiter ist mit der Linie darunter verbunden.
struct RegisterTabs: View {
    @Binding var selection: String
    let tabs: [(id: String, title: String, count: Int)]

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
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
            Spacer(minLength: 0)
        }
    }
}

struct SpecimenRow: View {
    let specimen: Specimen
    let showsWater: Bool

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            SpecimenThumb(photo: specimen.photo, size: 46)
            VStack(alignment: .leading, spacing: 2) {
                Text(specimen.displayName)
                    .font(HerbFont.text(16, weight: .bold))
                    .foregroundStyle(Herb.ink)
                Text(specimen.analysis?.botanicalName ?? "")
                    .font(HerbFont.botanical(14))
                    .foregroundStyle(Herb.mute)
            }
            Spacer()
            if showsWater {
                VStack(alignment: .trailing, spacing: 2) {
                    FieldLabel(T("garden.water"))
                    let due = Watering.daysUntilDue(lastWatered: specimen.lastWatered, everyDays: specimen.waterEveryDays) ?? 99
                    Text(Watering.dueLabel(lastWatered: specimen.lastWatered, everyDays: specimen.waterEveryDays))
                        .font(HerbFont.text(15, weight: .bold))
                        .foregroundStyle(due <= 0 ? Herb.violet : Herb.ink)
                }
            } else {
                Text(Ledger.format(specimen.number))
                    .font(HerbFont.mono(12))
                    .foregroundStyle(Herb.violet)
            }
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Beleg im Detail: Etikett, Gift-Felder, Pflege; gegossen, Gießabstand, in den Garten, Etikett teilen (Soll V4), löschen.
struct SpecimenDetailView: View {
    @Bindable var specimen: Specimen
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var confirmDelete = false
    @State private var showsLight = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SpecimenLabelCard(specimen: specimen)
                if let analysis = specimen.analysis {
                    ToxicBand(toxicity: analysis.toxicity)
                    if specimen.inGarden { waterBlock }
                    careBlock(analysis.care)
                }
                Button { showsLight = true } label: {
                    Label(T("light.open"), systemImage: "sun.max")
                }
                .buttonStyle(OutlineButtonStyle())
                ShareLink(item: labelImage, preview: SharePreview(specimen.displayName, image: labelImage)) {
                    Label(T("detail.share"), systemImage: "square.and.arrow.up")
                }
                .buttonStyle(OutlineButtonStyle())
                Button {
                    specimen.inGarden.toggle()
                    if specimen.inGarden && specimen.lastWatered == nil { specimen.lastWatered = .now }
                    try? context.save()
                    Task { await Watering.schedule(for: specimen) }
                } label: {
                    Label(specimen.inGarden ? T("detail.remove.garden") : T("detail.add.garden"),
                          systemImage: specimen.inGarden ? "minus" : "plus")
                }
                .buttonStyle(OutlineButtonStyle())
                Button(role: .destructive) { confirmDelete = true } label: {
                    Text(T("detail.delete")).font(HerbFont.text(14)).frame(maxWidth: .infinity)
                }
                .confirmationDialog(T("detail.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                    Button(T("detail.delete"), role: .destructive) {
                        Reminders.cancel(["pflanzen.water.\(specimen.number)"])
                        context.delete(specimen)
                        try? context.save()
                        dismiss()
                    }
                }
            }
            .padding(20)
        }
        .herbSheet()
        .sheet(isPresented: $showsLight) { LightMeterView() }
    }

    private var waterBlock: some View {
        Sheet {
            FieldLabel(T("detail.water"), color: Herb.ink)
            HStack {
                Text(T("detail.water.next", Watering.dueLabel(lastWatered: specimen.lastWatered, everyDays: specimen.waterEveryDays)))
                    .font(HerbFont.text(16, weight: .bold))
                    .foregroundStyle(Herb.ink)
                Spacer()
                Button {
                    specimen.lastWatered = .now
                    try? context.save()
                    Task { await Watering.schedule(for: specimen) }
                } label: {
                    Label(T("detail.watered"), systemImage: "drop.fill")
                }
                .buttonStyle(BlockButtonStyle(violet: true))
                .frame(maxWidth: 170)
            }
            .padding(.top, 4)
            Stepper(value: Binding(get: { max(specimen.waterEveryDays, 1) }, set: { specimen.waterEveryDaysOverride = $0; try? context.save() }),
                    in: 1...60) {
                Text(T("care.every", max(specimen.waterEveryDays, 1)))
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
                }
            }
        }
    }

    /// Etikett als Bild zum Teilen oder Drucken (ganz auf dem Gerät gerendert).
    @MainActor private var labelImage: Image {
        let renderer = ImageRenderer(content: SpecimenLabelCard(specimen: specimen).frame(width: 360).padding(16).background(Herb.sheet))
        renderer.scale = 3
        if let image = renderer.uiImage { return Image(uiImage: image) }
        return Image(systemName: "leaf")
    }
}

/// Herbar-Etikett: Foto mit Klebestreifen, Nummer, Name, botanischer Name, Familie, Datum.
struct SpecimenLabelCard: View {
    let specimen: Specimen

    var body: some View {
        Sheet {
            HStack(alignment: .top, spacing: 14) {
                ZStack(alignment: .bottomLeading) {
                    SpecimenThumb(photo: specimen.photo, size: 120)
                    Tape(width: 44).offset(x: 36, y: 6)
                }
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
