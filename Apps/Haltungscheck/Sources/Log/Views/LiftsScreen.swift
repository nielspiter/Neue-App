import SwiftUI
import SwiftData
import PhotoCore

/// „Übungen“: Suche, die zuletzt trainierten mit ihrem Gewicht auf der Stange und alle übrigen als Tafel: je Muskelgruppe der Mensch mit
/// dem Muskel in Blau.
struct LiftsListScreen: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core
    @Query(sort: \CustomLift.created) private var custom: [CustomLift]
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @State private var search = ""
    @State private var showsAll = false
    @State private var creating = false

    var body: some View {
        let trimmed = search.trimmingCharacters(in: .whitespaces)
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                PageTitle(T("me.lifts"))
                SearchField(text: $search).padding(.top, 12)
                if trimmed.isEmpty {
                    trained
                    groups
                } else {
                    LiftRows(lifts: LiftLibrary.filtered(own: own, query: trimmed, muscle: nil, equipment: nil))
                        .padding(.top, 16)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.immediately)
        .subpage {
            Button { creating = true } label: { HeadIcon("plus") }
                .accessibilityLabel(T("lift.custom.new"))
        }
        .sheet(isPresented: $creating) {
            CustomLiftEditor(canCreate: core.purchases.hasAccess || own.count < FreeLimits.customLifts) { _ in }
        }
    }

    private var own: [Lift] { custom.filter { !$0.hidden }.map(\.lift) }

    @ViewBuilder
    private var trained: some View {
        let all = LiftLoad.latest(workouts)
        let lead = LiftLoad.lead(all)
        let others = all.filter { $0.liftID != lead?.liftID }
        let columns = Array(repeating: GridItem(.flexible(), spacing: 12, alignment: .top), count: typeSize.isAccessibilitySize ? 1 : 3)
        if !all.isEmpty {
            AdaptiveStack(spacing: 8, vertical: .center) {
                SectionTitle(T("lifts.trained"))
                Spacer(minLength: 8)
                if all.count > 4 {
                    Button(showsAll ? T("lifts.less") : T("lifts.all")) { ListMotion.run { showsAll.toggle() } }
                        .buttonStyle(SoftButtonStyle())
                }
            }
            .padding(.top, 24)
            if let lead {
                NavigationLink(value: LiftRoute(id: lead.liftID)) { TrainedLift(item: lead, custom: custom, showsImage: true) }
                    .buttonStyle(.plain)
                    .padding(.top, 8)
            }
            LazyVGrid(columns: columns, alignment: .leading, spacing: 24) {
                ForEach(showsAll ? others : Array(others.prefix(3))) { item in
                    NavigationLink(value: LiftRoute(id: item.liftID)) { TrainedLift(item: item, custom: custom) }
                        .buttonStyle(.plain)
                }
            }
            .padding(.top, 20)
        }
    }

    private var groups: some View {
        let lifts = LiftLibrary.allLifts(custom: custom)
        let counts = Dictionary(grouping: lifts, by: \.muscle).mapValues(\.count)
        let muscles = MuscleGroup.allCases.filter { (counts[$0] ?? 0) > 0 }
        let columns = Array(repeating: GridItem(.flexible(), spacing: 12, alignment: .top), count: 3)
        return VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("lifts.everything"))
                .padding(.top, 32)
                .padding(.bottom, 4)
            if typeSize.isAccessibilitySize {
                ForEach(muscles, id: \.self) { muscle in
                    NavigationLink { MuscleLiftsScreen(muscle: muscle) } label: {
                        RegisterRow(title: muscle.title, value: "\(counts[muscle] ?? 0)")
                            .frame(minHeight: 56)
                    }
                    .buttonStyle(.plain)
                    if muscle != muscles.last { Hairline() }
                }
            } else {
                LazyVGrid(columns: columns, alignment: .leading, spacing: 18) {
                    ForEach(muscles, id: \.self) { muscle in
                        NavigationLink { MuscleLiftsScreen(muscle: muscle) } label: { MuscleTile(muscle: muscle) }
                            .buttonStyle(.plain)
                    }
                }
                .padding(.top, 8)
            }
        }
    }
}

/// Eine Muskelgruppe der Tafel: der Ausschnitt des Körpers, an dem der Muskel sitzt, er selbst in Blau (Katalog `Figuren`).
/// Ausdauer hat keinen einzelnen Muskel und zeigt die Uhr.
struct MuscleTile: View {
    @Environment(\.colorScheme) private var scheme
    let muscle: MuscleGroup

    static func picture(_ muscle: MuscleGroup) -> String? {
        muscle == .cardio ? nil : "figur-muscle-" + muscle.rawValue
    }

    /// Näher am Muskel, wo er klein im Bild sitzt: Vergrößerung und die Bildstelle, die in die Mitte rückt (Anteil der Kante).
    /// An Arm und Schulter reicht eine Seite, sonst sähen sechs Kacheln gleich aus.
    static func closeUp(_ muscle: MuscleGroup) -> (zoom: CGFloat, x: CGFloat, y: CGFloat) {
        switch muscle {
        case .shoulders: return (1.6, 0.2, 0.3)
        case .biceps: return (1.6, 0.2, 0.44)
        case .triceps: return (1.6, 0.2, 0.5)
        case .forearms: return (1.6, 0.2, 0.46)
        case .chest: return (1.25, 0.5, 0.33)
        case .abs: return (1.35, 0.5, 0.5)
        case .lowerBack: return (1.35, 0.5, 0.56)
        case .traps: return (1.2, 0.5, 0.42)
        case .glutes: return (1.15, 0.5, 0.27)
        case .back, .quadriceps, .hamstrings, .calves, .fullBody, .cardio: return (1, 0.5, 0.5)
        }
    }

    /// Verschiebung des vergrößerten Bildes, damit `spot` in der Mitte steht; nie mit einer Lücke am Rand.
    static func shift(_ spot: CGFloat, zoom: CGFloat, side: CGFloat) -> CGFloat {
        min(max(side / 2 - spot * zoom * side, side - zoom * side), 0)
    }

    var body: some View {
        let colors = LoadColors.of(scheme)
        VStack(alignment: .leading, spacing: 7) {
            ZStack {
                Brand.calm
                if let name = Self.picture(muscle) {
                    let near = Self.closeUp(muscle)
                    GeometryReader { geo in
                        let side = geo.size.width
                        Image(name).resizable().interpolation(.high)
                            .frame(width: side * near.zoom, height: side * near.zoom)
                            .offset(x: Self.shift(near.x, zoom: near.zoom, side: side), y: Self.shift(near.y, zoom: near.zoom, side: side))
                    }
                } else {
                    Canvas { context, size in
                        GearDrawing(gear: .watch).draw(in: context, size: size, colors: colors)
                    }
                    .padding(16)
                }
            }
            .aspectRatio(1, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .accessibilityHidden(true)
            Text(muscle.title.softHyphens)
                .font(Brand.font(.subheadline))
                .foregroundStyle(Brand.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Trainierte Übung: Gewicht groß, der Zuwachs orange, darunter der Name. Nur die erste zeigt dazu ihr Bild; vier kleine
/// nebeneinander wären kaum zu unterscheiden.
struct TrainedLift: View {
    let item: LiftLoad.Lifted
    let custom: [CustomLift]
    var showsImage = false

    var body: some View {
        let lift = LiftLibrary.lift(item.liftID, custom: custom)
        let unit = WeightUnit.current
        AdaptiveStack(spacing: 12, vertical: .center) {
            VStack(alignment: .leading, spacing: 0) {
                NumberUnit(value: unit.number(item.kg ?? 0), unit: unit.symbol, size: showsImage ? 64 : 36, cap: showsImage ? 88 : 72)
                Text(lift.name.softHyphens)
                    .font(showsImage ? Brand.font(.body, weight: .medium) : Brand.font(.subheadline))
                    .foregroundStyle(Brand.ink)
                if item.isMore, let kg = item.kg, let before = item.before {
                    Text(showsImage ? T("more.by", LoadText.difference(from: before, to: kg)) : LoadText.plus(from: before, to: kg))
                        .font(Brand.font(.body, weight: .medium))
                        .foregroundStyle(Brand.accent)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            if showsImage {
                // Der Mensch in der Übung wie auf ihrer Seite; ohne gezeichnete Figur das Gerät.
                if let figure = BodyFigure.key(item.liftID) {
                    BodyFigureView(figure: figure).frame(width: 160, height: 156)
                } else {
                    LiftImage(lift: lift, kg: item.kg, previous: item.before, place: .alone)
                        .frame(width: 180, height: 140)
                }
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Alle Übungen einer Muskelgruppe mit Filter nach Gerät.
struct MuscleLiftsScreen: View {
    @Query(sort: \CustomLift.created) private var custom: [CustomLift]
    let muscle: MuscleGroup
    @State private var equipment: Equipment?

    var body: some View {
        let own = custom.filter { !$0.hidden }.map(\.lift)
        let all = LiftLibrary.filtered(own: own, query: "", muscle: muscle, equipment: nil)
        let kinds = Equipment.allCases.filter { kind in all.contains { $0.equipment == kind } }
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                PageTitle(muscle.title)
                if kinds.count > 1 {
                    ChoiceStrip(all: T("picker.equipment.all"), items: kinds, selection: $equipment) { $0.title }
                        .padding(.horizontal, -20)
                        .padding(.top, 12)
                }
                LiftRows(lifts: all.filter { equipment == nil || $0.equipment == equipment })
                    .padding(.top, 12)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .subpage()
    }
}

/// Übungen als Zeilen mit dem Bestgewicht; eigene lassen sich über die drei Punkte löschen.
struct LiftRows: View {
    @Environment(WorkoutSession.self) private var session
    @Environment(\.modelContext) private var context
    @Query(sort: \CustomLift.created) private var custom: [CustomLift]
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    let lifts: [Lift]
    @State private var deleting: CustomLift?
    @State private var saveFailed = false

    var body: some View {
        let used = Set(workouts.flatMap { $0.entries.map(\.liftID) })
        let best = Dictionary(LiftLoad.bests(workouts).map { ($0.liftID, $0.kg ?? 0) }, uniquingKeysWith: max)
        VStack(alignment: .leading, spacing: 0) {
            if lifts.isEmpty {
                Text(T("lifts.none"))
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.muted)
                    .padding(.top, 12)
            }
            ForEach(lifts) { lift in
                HStack(spacing: 4) {
                    NavigationLink(value: LiftRoute(id: lift.id)) {
                        RegisterRow(title: lift.name.softHyphens,
                                    value: best[lift.id].map { WeightUnit.current.format($0) } ?? (used.contains(lift.id) ? T("lifts.used") : ""))
                            .frame(minHeight: 56)
                    }
                    .buttonStyle(.plain)
                    if lift.isCustom, let own = custom.first(where: { $0.liftID == lift.id }) {
                        Menu {
                            Button(role: .destructive) { deleting = own } label: { Label(T("routine.delete"), systemImage: "trash") }
                        } label: {
                            Image(systemName: "ellipsis").foregroundStyle(Brand.ink).frame(width: 44, height: 44)
                        }
                        .accessibilityLabel(T("lifts.options", lift.name))
                    }
                }
                Hairline()
            }
        }
        .confirmationDialog(T("routine.delete.q", deleting?.name ?? ""), isPresented: Binding(
            get: { deleting != nil }, set: { if !$0 { deleting = nil } }
        ), titleVisibility: .visible) {
            Button(T("routine.delete"), role: .destructive) {
                if let deleting { remove(deleting) }
                deleting = nil
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("lift.delete.msg"))
        }
        .saveFailedAlert($saveFailed)
    }

    /// Kommt die Übung in einem Training oder einer Routine vor, wird sie nur ausgeblendet, damit ihr Name dort bleibt.
    private func remove(_ lift: CustomLift) {
        let routines = (try? context.fetch(FetchDescriptor<Routine>())) ?? []
        let id = lift.liftID
        let inHistory = workouts.contains { workout in workout.entries.contains { $0.liftID == id } }
        let inRoutine = routines.contains { routine in routine.items.contains { $0.liftID == id } }
        let inCurrent = (session.current?.entries ?? []).contains { $0.liftID == id }
        ListMotion.run {
            if inHistory || inRoutine || inCurrent { lift.hidden = true } else { context.delete(lift) }
            saveFailed = !context.saveOrRestore()
        }
    }
}

/// Suchfeld als graue Kapsel.
struct SearchField: View {
    @Binding var text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(Brand.muted).accessibilityHidden(true)
            TextField("", text: $text, prompt: Text(T("picker.search")).foregroundStyle(Brand.muted))
                .font(Brand.font(.body))
                .foregroundStyle(Brand.ink)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .accessibilityLabel(T("picker.search"))
            if !text.isEmpty {
                Button { text = "" } label: {
                    Image(systemName: "xmark").font(.system(size: 14, weight: .medium)).foregroundStyle(Brand.muted).frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("lifts.clear"))
            }
        }
        .padding(.leading, 18)
        .padding(.trailing, text.isEmpty ? 18 : 4)
        .frame(minHeight: 48)
        .background(Brand.surface2, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

/// Auswahl als Reihe von Kapseln zum Wischen, die erste steht für „alles“.
struct ChoiceStrip<Item: Hashable>: View {
    let all: String
    let items: [Item]
    @Binding var selection: Item?
    let title: (Item) -> String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip(all, isOn: selection == nil) { selection = nil }
                ForEach(items, id: \.self) { item in
                    chip(title(item), isOn: selection == item) { selection = item }
                }
            }
            .padding(.horizontal, 20)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private func chip(_ text: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            Text(text)
                .font(Brand.font(.subheadline, weight: .medium))
                .foregroundStyle(Brand.ink)
                .padding(.horizontal, 16)
                .frame(minHeight: 44)
                .choiceSurface(isOn)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
