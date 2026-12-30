import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import PhotoCore

/// Woche planen: je Tag ein Anlass, dazu eine Kombi. „Offene Tage füllen“ lässt Geplantes in Ruhe.
struct WeekPlanView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var garments: [Garment]
    @AppStorage(DayChoice.weatherKey) private var weatherRaw = Weather.mild.rawValue
    @AppStorage(DayChoice.weatherDayKey) private var weatherDay = 0.0
    @AppStorage(DayChoice.occasionKey) private var occasionRaw = ""
    /// Anlass je Wochentag (Stelle 0 = Sonntag).
    @State private var occasions: [Occasion] = []
    @State private var plans: [Int: [UUID]] = [:]
    @State private var note: String?

    private var days: [Date] {
        let today = Calendar.current.startOfDay(for: .now)
        return (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: today) }
    }

    private func occasion(_ day: Date) -> Occasion {
        let index = WeekOccasions.index(of: day)
        return occasions.indices.contains(index) ? occasions[index] : .casual
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("week.intro")).font(Face.body).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true)
                    WeatherChoice(raw: Binding { weatherRaw } set: { raw in
                        weatherRaw = raw
                        weatherDay = Date.now.timeIntervalSince1970
                    })
                    .padding(.vertical, 16)
                    ForEach(Array(days.enumerated()), id: \.offset) { index, day in row(index, day) }
                    if let note { Text(note).font(Face.small).foregroundStyle(Tone.warn).padding(.top, 12) }
                    if !plans.isEmpty {
                        Button { clearAll() } label: { TapRow(title: T("week.clear"), symbol: "") }.buttonStyle(.plain).padding(.top, 12)
                    }
                }
                .padding(.horizontal, 24).padding(.vertical, 12)
            }
            .safeAreaInset(edge: .bottom) {
                Button(plans.count >= 7 ? T("week.full") : T("week.fill")) { fill(all: true, day: nil) }
                    .buttonStyle(.ink).disabled(garments.count < 3 || plans.count >= 7)
                    .padding(.horizontal, 24).padding(.vertical, 10).background(Tone.page).softEdge()
            }
            .undoBar()
            .onChange(of: UndoCenter.shared.restored) { _, _ in read() }
            .pageGround()
            .navigationTitle(T("week.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { CloseMark { dismiss() } } }
            .onAppear(perform: load)
        }
        .presentationBackground(Tone.page)
    }

    private func row(_ index: Int, _ day: Date) -> some View {
        let pieces = (plans[index] ?? []).compactMap { id in garments.first { $0.uid == id } }
        let name = index == 0 ? T("week.today") : day.formatted(.appDateTime.weekday(.wide).day().month(.abbreviated).locale(AppLang.locale)).capitalizedFirst
        return VStack(alignment: .leading, spacing: 10) {
            FlowPair(stacked: typeSize.isAccessibilitySize) {
                Text(name).font(Face.strong).foregroundStyle(Tone.ink)
            } trailing: {
                Menu {
                    Picker(T("day.occasion"), selection: Binding { occasion(day) } set: { set($0, for: day) }) {
                        ForEach(Occasion.allCases) { Text($0.title).tag($0) }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(occasion(day).title).font(Face.body)
                        Image(systemName: "chevron.up.chevron.down").font(.caption)
                    }
                    .foregroundStyle(Tone.muted).frame(minHeight: 44).contentShape(Rectangle())
                }
                .accessibilityLabel(T("day.occasion") + ", " + occasion(day).title)
            }
            if pieces.isEmpty {
                Button(T("week.suggest")) { fill(all: false, day: index) }
                    .buttonStyle(TextButtonStyle(ink: Tone.muted)).disabled(garments.count < 3)
            } else {
                OutfitStrip(pieces: pieces)
                if pieces.contains(where: { !OutfitPlanner.suits($0.piece, occasion: occasion(day)) }) { PartlyNote() }
                HStack(spacing: 24) {
                    Button(T("week.other")) { another(index) }
                    Button(T("week.remove")) { remove([index], text: T("undo.day")) }
                }
                .buttonStyle(TextButtonStyle())
            }
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) { Hairline() }
    }

    private func load() {
        occasions = WeekOccasions.load() ?? Array(repeating: DayChoice.occasion(occasionRaw), count: 7)
        read()
    }

    private func read() {
        var out: [Int: [UUID]] = [:]
        for (index, day) in days.enumerated() {
            let ids = PlanStore.ids(for: day).filter { id in garments.contains { $0.uid == id } }
            if !ids.isEmpty { out[index] = ids }
        }
        plans = out
    }

    private func set(_ occasion: Occasion, for day: Date) {
        let index = WeekOccasions.index(of: day)
        guard occasions.indices.contains(index) else { return }
        occasions[index] = occasion
        WeekOccasions.save(occasions)
    }

    private func fill(all: Bool, day: Int?) {
        let wanted = days.map(occasion)
        let result = WeekPlanner.fill(from: garments.map(\.piece), occasions: wanted, taken: plans, weather: Weather(rawValue: weatherRaw) ?? .mild,
                                      taste: Taste(OnboardingStore.load()))
        let useful = all ? result : result.filter { $0.key == day }
        note = useful.isEmpty ? T("trip.empty") : nil
        for (index, ids) in useful { write(ids, index) }
        if !useful.isEmpty { Haptics.success() }
        // Der gewählte Anlass gilt ab jetzt für diesen Wochentag.
        WeekOccasions.save(occasions)
    }

    /// Für einen Tag eine andere Kombi, ohne die übrige Woche anzutasten.
    private func another(_ index: Int) {
        guard days.indices.contains(index), let old = plans[index] else { return }
        let options = OutfitPlanner.suggest(from: garments.map(\.piece), occasion: occasion(days[index]),
                                            weather: Weather(rawValue: weatherRaw) ?? .mild, limit: 12, strict: true,
                                            taste: Taste(OnboardingStore.load())).map { $0.pieces.map(\.id) }
        let place = options.firstIndex { Set($0) == Set(old) } ?? -1
        guard options.count > 1 || place < 0, !options.isEmpty else { note = T("week.only"); return }
        Haptics.tick()
        write(options[(place + 1) % options.count], index)
    }

    private func write(_ ids: [UUID], _ index: Int) {
        guard days.indices.contains(index) else { return }
        PlanStore.set(ids, for: days[index])
        withAnimation(Moves.snappy) { plans[index] = ids.isEmpty ? nil : ids }
    }

    private func clearAll() { remove(Array(days.indices), text: T("undo.week")) }

    /// Pläne wegnehmen; unten steht danach „Zurücknehmen“.
    private func remove(_ places: [Int], text: String) {
        let dates = days
        let old = plans.filter { places.contains($0.key) && dates.indices.contains($0.key) }
        for index in places { write([], index) }
        UndoCenter.shared.propose(text) {
            for (index, ids) in old { PlanStore.set(ids, for: dates[index]) }
            return true
        }
    }
}

/// Zwei Teile einer Zeile; bei sehr großer Schrift untereinander.
struct FlowPair<Leading: View, Trailing: View>: View {
    let stacked: Bool
    @ViewBuilder var leading: () -> Leading
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        if stacked {
            VStack(alignment: .leading, spacing: 2) { leading(); trailing() }
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 12) { leading(); Spacer(minLength: 8); trailing() }
        }
    }
}

/// Ehrlich, wenn der Schrank für den Anlass nicht alles hergibt.
struct PartlyNote: View {
    var body: some View {
        Text(T("plan.partly")).font(Face.small).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true)
    }
}

struct WeatherChoice: View {
    @Binding var raw: String

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(Weather.allCases) { item in
                Button { Haptics.tick(); raw = item.rawValue } label: { WordChoice(text: item.title, selected: item.rawValue == raw) }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(item.rawValue == raw ? .isSelected : [])
            }
        }
    }
}

/// Reise packen: Tage, Anlässe und Wetter wählen; heraus kommt ein kleiner Koffer und eine Kombi für jeden Tag.
struct TripView: View {
    @Environment(\.dismiss) private var dismiss
    @Query private var garments: [Garment]
    @AppStorage("stilfaden.trip.days") private var days = 4
    @AppStorage("stilfaden.trip.weather") private var weatherRaw = Weather.mild.rawValue
    @State private var occasions: Set<Occasion> = TripStore.occasions()
    @State private var packed: Set<UUID> = TripStore.packed()
    @State private var plan = TripPlanner.Plan(days: [], pieces: [])

    private struct Key: Equatable { let days: Int; let weather: String; let occasions: Set<Occasion>; let count: Int }

    private func garment(_ id: UUID) -> Garment? { garments.first { $0.uid == id } }
    private func names(_ outfit: OutfitSuggestion) -> [Garment] { outfit.pieces.compactMap { garment($0.id) } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("trip.intro")).font(Face.body).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true)
                    Stepper(value: $days, in: 1...14) { Text(T("trip.days", days)).font(Face.strong).foregroundStyle(Tone.ink) }
                        .padding(.vertical, 16)
                    WeatherChoice(raw: $weatherRaw)
                    OccasionChoice(selection: $occasions, needsOne: true).padding(.top, 16)
                    if plan.days.isEmpty {
                        Text(T("trip.empty")).font(Face.body).foregroundStyle(Tone.warn).fixedSize(horizontal: false, vertical: true).padding(.top, 28)
                    } else {
                        packlist.padding(.top, 32)
                        outfits.padding(.top, 32)
                    }
                }
                .padding(.horizontal, 24).padding(.vertical, 12)
            }
            .pageGround()
            .navigationTitle(T("trip.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { CloseMark { dismiss() } }
                ToolbarItem(placement: .primaryAction) {
                    ShareLink(item: shareText) { Image(systemName: "square.and.arrow.up") }
                        .accessibilityLabel(T("trip.share")).disabled(plan.days.isEmpty)
                }
            }
            .onChange(of: Key(days: days, weather: weatherRaw, occasions: occasions, count: garments.count), initial: true) { _, _ in rebuild() }
            .onChange(of: packed) { _, now in TripStore.save(packed: now) }
        }
        .presentationBackground(Tone.page)
    }

    private func rebuild() {
        TripStore.save(occasions: occasions)
        plan = TripPlanner.plan(from: garments.map(\.piece), days: days, occasions: Occasion.allCases.filter(occasions.contains),
                                weather: Weather(rawValue: weatherRaw) ?? .mild, taste: Taste(OnboardingStore.load()))
    }

    private var packlist: some View {
        VStack(alignment: .leading, spacing: 0) {
            let done = plan.pieces.filter { packed.contains($0.id) }.count
            SectionTitle(T("trip.packlist", plan.pieces.count))
            Text(T("trip.packed", done, plan.pieces.count)).font(Face.small).foregroundStyle(Tone.muted).padding(.top, 4).padding(.bottom, 6)
            ForEach(plan.pieces) { piece in
                if let item = garment(piece.id) {
                    let on = packed.contains(piece.id)
                    Button {
                        Haptics.tick()
                        if on { packed.remove(piece.id) } else { packed.insert(piece.id) }
                    } label: {
                        HStack(spacing: 14) {
                            GarmentPiece(garment: item).frame(width: 48, height: 54)
                            Text(item.name).font(Face.body).foregroundStyle(on ? Tone.muted : Tone.ink).strikethrough(on)
                                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                            Image(systemName: on ? "checkmark.circle.fill" : "circle").font(.title2).foregroundStyle(on ? Tone.ink : Tone.muted)
                        }
                        .padding(.vertical, 8).contentShape(Rectangle()).overlay(alignment: .bottom) { Hairline() }
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            if done > 0 {
                Button { packed = [] } label: { TapRow(title: T("trip.reset"), symbol: "") }.buttonStyle(.plain)
            }
        }
    }

    private var outfits: some View {
        VStack(alignment: .leading, spacing: 18) {
            SectionTitle(T("trip.outfits"))
            ForEach(Array(plan.days.enumerated()), id: \.offset) { index, outfit in
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("trip.day", index + 1)).font(Face.body).foregroundStyle(Tone.muted)
                    OutfitStrip(pieces: names(outfit))
                    if !outfit.misfits.isEmpty { PartlyNote() }
                }
            }
        }
    }

    private var shareText: String {
        var lines = [T("trip.share.head", days)]
        lines += plan.pieces.compactMap { garment($0.id)?.name }.map { "☐ " + $0 }
        lines.append("")
        for (index, outfit) in plan.days.enumerated() {
            lines.append(T("trip.day", index + 1) + ": " + names(outfit).map(\.name).joined(separator: ", "))
        }
        return lines.joined(separator: "\n")
    }
}

/// Kombi von Hand bauen: Teile antippen, oben erscheint die Kombi auf dem Faden.
struct BuildOutfitView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Garment.addedAt, order: .reverse) private var garments: [Garment]
    @State private var chosen: [UUID] = []
    /// Ein zweites Oberteil kommt als Lage dazu, statt das erste zu ersetzen.
    @State private var layering = false

    private func pieces(_ ids: [UUID]) -> [Garment] { ids.compactMap { id in garments.first { $0.uid == id } } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if chosen.isEmpty {
                        Text(T("build.empty")).font(Face.body).foregroundStyle(Tone.muted)
                            .fixedSize(horizontal: false, vertical: true).padding(.horizontal, 24).padding(.vertical, 12)
                    } else if typeSize.isAccessibilitySize {
                        OutfitStrip(pieces: pieces(chosen), height: 120).padding(24)
                    } else {
                        OutfitStage(pieces: pieces(chosen)) { toggle($0) }.frame(height: 380)
                    }
                    ForEach(categories) { category in
                        SectionTitle(category.title).padding(.horizontal, 24).padding(.top, 24).padding(.bottom, 10)
                        if category == .top, garments.filter({ $0.category == .top }).count > 1 { layerSwitch }
                        LazyVGrid(columns: ClosetGrid.columns(typeSize), spacing: 14) {
                            ForEach(garments.filter { $0.category == category }) { garment in
                                Button { toggle(garment) } label: {
                                    ClosetCell(garment: garment, selected: chosen.contains(garment.uid))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    OwnOutfitsList(title: T("build.saved")).padding(.horizontal, 24).padding(.top, 32)
                }
                .padding(.bottom, 24)
            }
            .safeAreaInset(edge: .bottom) {
                Button(T("build.save"), action: save).buttonStyle(.ink).disabled(chosen.count < 2)
                    .padding(.horizontal, 24).padding(.vertical, 10).background(Tone.page).softEdge()
            }
            .undoBar()
            .pageGround()
            .navigationTitle(T("build.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { DraftClose(hasChanges: !chosen.isEmpty) } }
            .interactiveDismissDisabled(!chosen.isEmpty)
            .onAppear(perform: load)
        }
        .presentationBackground(Tone.page)
    }

    private var layerSwitch: some View {
        Button {
            Haptics.tick()
            layering.toggle()
        } label: {
            Label(T("build.layer"), systemImage: layering ? "checkmark.square.fill" : "square")
                .font(Face.body).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(layering ? .isSelected : [])
        .padding(.horizontal, 24).padding(.bottom, 6)
    }

    private func load() {
        // Nur für automatische Bildschirmfotos (`-shotOpen build`): eine Auswahl zeigen.
        if UserDefaults.standard.string(forKey: "shotOpen") == "build", chosen.isEmpty {
            chosen = [GarmentCategory.top, .bottom, .shoes].compactMap { category in
                garments.first { $0.category == category && $0.photo != nil }?.uid
            }
        }
    }

    private func save() {
        guard OwnOutfits.add(chosen) else { return }
        Haptics.success()
        dismiss()
    }

    private func toggle(_ garment: Garment) {
        Haptics.tick()
        withAnimation(Moves.snappy) {
            if chosen.contains(garment.uid) {
                chosen.removeAll { $0 == garment.uid }
            } else {
                chosen = Self.adding(garment.category, to: chosen, layer: layering) { id in garments.first { $0.uid == id }?.category }
                chosen.append(garment.uid)
            }
        }
    }

    /// Je Art höchstens ein Teil (außer Accessoires), und ein Kleid ersetzt Oberteil und Hose (und umgekehrt).
    /// `layer`: Ein zweites Oberteil darf bleiben, mehr als zwei nie.
    static func adding(_ category: GarmentCategory, to chosen: [UUID], layer: Bool = false,
                       categoryOf: (UUID) -> GarmentCategory?) -> [UUID] {
        let keptTop: UUID? = layer && category == .top ? chosen.last(where: { categoryOf($0) == .top }) : nil
        return chosen.filter { id in
            guard let other = categoryOf(id) else { return false }
            if id == keptTop { return true }
            if category != .accessory && other == category { return false }
            if category == .dress && (other == .top || other == .bottom) { return false }
            if (category == .top || category == .bottom) && other == .dress { return false }
            return true
        }
    }

    private var categories: [GarmentCategory] {
        GarmentCategory.allCases.filter { category in garments.contains { $0.category == category } }
    }
}

extension OwnFit {
    var text: String {
        switch self {
        case .weather: return T("own.fit.weather")
        case .occasion: return T("plan.partly")
        }
    }
}

/// „Deine Kombis“: alles selbst Gebaute, immer tragbar und vormerkbar. Passt etwas heute nicht, steht das kurz dabei.
struct OwnOutfitsList: View {
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Query private var garments: [Garment]
    @Query(sort: \WearEvent.date, order: .reverse) private var events: [WearEvent]
    @AppStorage(DayChoice.occasionKey) private var occasionRaw = ""
    @AppStorage(DayChoice.weatherKey) private var weatherRaw = Weather.mild.rawValue
    @State private var entries = OwnOutfits.all()
    @State private var tomorrow = Set(PlanStore.ids(for: PlanStore.tomorrow))
    var title: String?

    private var occasion: Occasion { DayChoice.occasion(occasionRaw) }
    private var weather: Weather { Weather(rawValue: weatherRaw) ?? .mild }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            if let title, !entries.isEmpty { SectionTitle(title) }
            ForEach(entries) { entry in
                let parts = entry.pieceIDs.compactMap { id in garments.first { $0.uid == id } }
                if !parts.isEmpty { row(entry, parts) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onChange(of: UndoCenter.shared.restored) { _, _ in withAnimation(Moves.snappy) { entries = OwnOutfits.all() } }
    }

    private func row(_ entry: OwnOutfits.Entry, _ parts: [Garment]) -> some View {
        let ids = Set(parts.map(\.uid))
        let worn = events.first { Calendar.current.isDateInToday($0.date) && Set($0.garmentIDs) == ids }
        return VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 10) {
                OutfitStrip(pieces: parts, height: 76)
                Button {
                    let place = OwnOutfits.all().firstIndex { $0.id == entry.id } ?? 0
                    OwnOutfits.remove(entry.id)
                    withAnimation(Moves.snappy) { entries = OwnOutfits.all() }
                    UndoCenter.shared.propose(T("undo.outfit")) {
                        OwnOutfits.putBack(entry, at: place)
                        return true
                    }
                } label: { Image(systemName: "trash").foregroundStyle(Tone.muted).frame(width: 44, height: 44) }
                .buttonStyle(.plain)
                .accessibilityLabel(T("build.delete"))
            }
            if worn == nil, let hint = OwnFit.hint(parts.map(\.piece), occasion: occasion, weather: weather) { small(hint.text) }
            if worn != nil { small(T("today.worn")) }
            if tomorrow == ids { small(T("today.planned.tomorrow")) }
            FlowLayout(spacing: 24) {
                if let worn {
                    Button(T("common.undo")) { Wardrobe.undo(worn, context: context) }
                } else {
                    Button(T("today.wear")) { wear(parts) }
                }
                if tomorrow != ids {
                    Button(T("today.plan.tomorrow")) {
                        PlanStore.set(parts.map(\.uid), for: PlanStore.tomorrow)
                        Haptics.success()
                        withAnimation(Moves.snappy) { tomorrow = ids }
                    }
                }
            }
            .buttonStyle(TextButtonStyle())
        }
        .padding(.bottom, 6)
        .overlay(alignment: .bottom) { Hairline() }
    }

    private func small(_ text: String) -> some View {
        Text(text).font(Face.small).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true)
    }

    private func wear(_ parts: [Garment]) {
        // Für heute vorgemerkt: Dann zählt der Anlass aus dem Wochenplan, wie auf „Heute“.
        let isPlanned = Set(PlanStore.ids(for: .now)) == Set(parts.map(\.uid))
        Wardrobe.wear(parts, occasion: isPlanned ? WeekOccasions.occasion(on: .now) ?? occasion : occasion, context: context, badges: badges)
        core.notePositiveMoment()
    }
}

/// Dieselbe Liste als eigene Seite, direkt aus dem Menü auf „Heute“.
struct OwnOutfitsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView { OwnOutfitsList().padding(.horizontal, 24).padding(.vertical, 16) }
                .undoBar()
                .pageGround()
                .navigationTitle(T("build.saved"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .cancellationAction) { CloseMark { dismiss() } } }
        }
        .presentationBackground(Tone.page)
    }
}

/// Bild einer Kombi zum Teilen: Teile und Faden auf Weiß; entsteht auf dem iPhone.
struct OutfitPicture: Transferable, @unchecked Sendable {
    let pieces: [Garment]

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { export in
            try await MainActor.run {
                let view = OutfitStage(pieces: export.pieces) { _ in }
                    .frame(width: 390, height: 560)
                    .overlay(alignment: .bottomTrailing) {
                        Text(verbatim: "Stilfaden").font(Face.smallStrong).foregroundStyle(Tone.muted).padding(16)
                    }
                    .background(Tone.page)
                    .environment(\.colorScheme, .light)
                let renderer = ImageRenderer(content: view)
                renderer.scale = 3
                guard let data = renderer.uiImage?.pngData() else { throw CocoaError(.fileWriteUnknown) }
                return data
            }
        }
    }
}
