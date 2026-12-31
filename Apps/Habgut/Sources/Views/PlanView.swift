import SwiftUI
import SwiftData
import PhotoCore

/// Seite nach der Begrüßung: der Grundriss der gewählten Räume, noch leer. Der erste Raum wird gleich fotografiert.
struct PlanView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    private var kinds: [RoomKind] { Household.chosenRooms(answers) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("plan.title")).font(.largeTitle.weight(.semibold)).foregroundStyle(Tone.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(T("plan.sub")).font(.body).foregroundStyle(Tone.mute).padding(.top, 6)
                if big {
                    VStack(spacing: 0) {
                        ForEach(kinds) { kind in LineRow(title: kind.title, symbol: "plus", action: begin) }
                        Rule()
                    }
                    .padding(.top, 16)
                } else {
                    let rooms = kinds.map { PlanRoom(kind: $0, name: $0.title, value: T("room.empty")) }
                    FloorPlanView(rooms: rooms) { _ in begin() }.padding(.top, 24)
                }
                if big { start.padding(.top, 24) }
                Text(T("plan.free")).font(.callout).foregroundStyle(Tone.ink).padding(.top, 24)
                Text(T("privacy.photo")).font(.footnote).foregroundStyle(Tone.mute).padding(.top, 10)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 24)
        }
        .bottomAction(isShown: !big) { start }
        .planPage()
    }

    private var big: Bool { typeSize.isAccessibilitySize }

    private var start: some View {
        Button(action: begin) { ActionLabel(text: T("plan.start"), symbol: "camera") }.buttonStyle(MainButton())
            .accessibilityIdentifier("plan.start")
    }

    private func begin() {
        guard RoomSetup.addMissing(context: context, kinds: kinds) else {
            Sicherungsfehler.zeigen()
            return
        }
        onContinue()
    }
}

/// Anlegen, Ergänzen und Löschen von Räumen an einer Stelle.
@MainActor
enum RoomSetup {
    /// Die Räume aus der Begrüßung wurden schon einmal angelegt; später Gelöschtes kommt nicht von selbst zurück.
    nonisolated static let createdKey = "habgut.roomsCreated"

    static func all(_ context: ModelContext) -> [Room] {
        (try? context.fetch(FetchDescriptor<Room>(sortBy: [SortDescriptor(\.createdAt)]))) ?? []
    }

    /// Erster Raum, zu dem noch nichts in der Liste steht.
    nonisolated static func firstEmpty(_ rooms: [Room]) -> Room? {
        rooms.sorted { $0.createdAt < $1.createdAt }.first { $0.items.isEmpty }
    }

    /// Beim Start: nur, wenn noch nie Räume angelegt wurden.
    static func ensureRooms(context: ModelContext, kinds: [RoomKind], defaults: UserDefaults = .standard) {
        guard !defaults.bool(forKey: createdKey) else { return }
        guard all(context).isEmpty else {
            defaults.set(true, forKey: createdKey)
            return
        }
        addMissing(context: context, kinds: kinds, defaults: defaults)
    }

    /// Nach der Begrüßung (auch nach einer wiederholten): gewählte Räume, die es noch nicht gibt, kommen dazu.
    /// `false`, wenn das Sichern gescheitert ist: Dann ist nichts angelegt und der nächste Versuch beginnt von vorn.
    @discardableResult
    static func addMissing(context: ModelContext, kinds: [RoomKind], defaults: UserDefaults = .standard,
                           write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        let have = Set(all(context).map(\.kind))
        let now = Date.now
        for (index, kind) in kinds.enumerated() where !have.contains(kind) {
            let room = Room(kind: kind)
            // Reihenfolge wie gewählt.
            room.createdAt = now.addingTimeInterval(Double(index))
            context.insert(room)
        }
        guard context.sichern(write) else { return false }
        defaults.set(true, forKey: createdKey)
        return true
    }

    /// Sichern muss, wer das aufruft: Oft kommen im selben Zug noch Sachen dazu, und dann gilt alles oder nichts.
    @discardableResult
    static func add(_ kind: RoomKind, to rooms: [Room], context: ModelContext) -> Room {
        let names = Set(rooms.map(\.name))
        var name = kind.title
        var number = 2
        while names.contains(name) {
            name = "\(kind.title) \(number)"
            number += 1
        }
        let room = Room(kind: kind, name: name)
        // Immer ans Ende, auch wenn die Räume aus der Begrüßung ein paar Sekunden voraus sind.
        if let last = rooms.map(\.createdAt).max(), last >= room.createdAt { room.createdAt = last.addingTimeInterval(1) }
        context.insert(room)
        ChangeLog.note()
        return room
    }

    static func delete(_ room: Room, context: ModelContext) {
        // Erst im nächsten Moment: Bis dahin ist die Ansicht des Raums geschlossen.
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 450_000_000)
            guard !room.isGone else { return }
            context.delete(room)
            guard context.sichernOderMelden() else { return }
            ChangeLog.note()
            refreshReminders(context)
        }
    }

    static func refreshReminders(_ context: ModelContext) {
        let items = (try? context.fetch(FetchDescriptor<Item>())) ?? []
        Task { await WarrantyReminder.refresh(items) }
    }

    /// Räume mit Standardnamen („Küche“, „Bad 2“) heißen nach einem Sprachwechsel wie in der neuen Sprache;
    /// selbst vergebene Namen bleiben.
    static func translateNames(_ rooms: [Room], to language: String = AppLang.current) {
        for room in rooms {
            if let name = translated(room.name, kind: room.kind, to: language), name != room.name { room.name = name }
        }
    }

    nonisolated static func translated(_ name: String, kind: RoomKind, to language: String) -> String? {
        func title(_ code: String) -> String {
            AppLang.bundle(for: code).localizedString(forKey: "room.\(kind.rawValue)", value: nil, table: nil)
        }
        for code in AppLang.codes {
            let standard = title(code)
            if name == standard { return title(language) }
            if name.hasPrefix(standard + " "), let number = Int(name.dropFirst(standard.count + 1)) { return "\(title(language)) \(number)" }
        }
        return nil
    }
}
