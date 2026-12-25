import SwiftUI
import SwiftData
import PhotoCore

/// Schadensakte: Räume im Grundriss antippen, einzelne Sachen abwählen, Schritte abhaken, Liste weitergeben.
/// Bleibt gespeichert, bis der Nutzer sie abschließt.
struct ClaimView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(ClaimBook.self) private var book
    @Query(sort: \Room.createdAt) private var rooms: [Room]

    @State private var draft = ClaimDraft()
    @State private var loaded = false
    @State private var openRoom: Room?
    @State private var previewed: SharedFile?
    @State private var confirmClose = false
    @State private var failed = false

    private var filled: [Room] { rooms.filter { !$0.items.isEmpty } }

    var body: some View {
        page
            .bottomAction { bottom }
            .background(Tone.page.ignoresSafeArea())
            .navigationTitle(T("claim.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
            .sheet(item: $openRoom) { room in ClaimRoomSheet(room: room, draft: $draft) }
            .pdfPreview($previewed)
            .alert(T("export.failed"), isPresented: $failed) { Button(T("common.ok"), role: .cancel) {} }
            .confirmationDialog(T("claim.finish.title"), isPresented: $confirmClose, titleVisibility: .visible) {
                Button(T("claim.finish"), role: .destructive) {
                    loaded = false
                    book.set(nil)
                    dismiss()
                }
            } message: {
                Text(T("claim.finish.message"))
            }
            .onAppear(perform: load)
            .onChange(of: draft) { _, new in if loaded { book.set(new) } }
            .tint(Tone.line)
    }

    private var bottom: some View {
        let hit = draft.items(in: rooms)
        let totals = Totals(items: hit)
        return VStack(spacing: 8) {
            if !hit.isEmpty {
                Text(T("claim.summary", T("n.things", totals.itemCount), totals.allText)).font(.callout).foregroundStyle(Tone.ink)
                    .multilineTextAlignment(.center)
            }
            Button(T("claim.create"), action: create).buttonStyle(MainButton()).disabled(hit.isEmpty)
                .accessibilityIdentifier("claim.create")
        }
    }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                causeBlock
                PartTitle(T("claim.what")).padding(.top, 30)
                Text(filled.isEmpty ? T("claim.what.empty") : T("claim.what.d")).font(.callout).foregroundStyle(Tone.mute).padding(.top, 4)
                if !filled.isEmpty { plan.padding(.top, 16) }
                ForEach(filled.filter { draft.extent(of: $0.items) != .none }) { room in
                    let count = room.items.filter { draft.damage(of: $0.id) != nil }.count
                    LineRow(title: room.name, value: T("claim.count", "\(count)", "\(room.items.count)")) { openRoom = room }
                }
                steps.padding(.top, 30)
                papers.padding(.top, 30)
                Button(T("claim.finish")) { confirmClose = true }
                    .font(.body).foregroundStyle(Tone.hit).frame(minHeight: 52).padding(.top, 16)
                    .accessibilityIdentifier("claim.finish")
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private func load() {
        guard !loaded else { return }
        if let saved = book.draft { draft = saved }
        // Nur für automatische Bildschirmfotos (`-openClaim YES`): Einbruch, drei Stücke im Wohnzimmer.
        if UserDefaults.standard.bool(forKey: "openClaim"), draft.isEmpty,
           let room = rooms.max(by: { $0.items.count < $1.items.count }) {
            draft.setCause(.burglary)
            for item in room.sortedItems.prefix(3) { draft.toggle(item.id) }
            draft.done = [.police]
        }
        DispatchQueue.main.async { loaded = true }
    }

    private var causeBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            PartTitle(T("claim.cause"))
            FlowChoice(options: ClaimDraft.Cause.allCases, title: \.title, selection: Binding(
                get: { draft.cause }, set: { draft.setCause($0) }))
                .padding(.top, 12)
            DatePicker(T("claim.date"), selection: $draft.date, in: ...Date.now, displayedComponents: .date)
                .font(.body).foregroundStyle(Tone.ink)
                .frame(minHeight: 52).padding(.top, 10)
        }
    }

    @ViewBuilder private var plan: some View {
        if typeSize.isAccessibilitySize {
            ForEach(filled) { room in
                Toggle(room.name, isOn: Binding(get: { draft.extent(of: room.items) != .none }, set: { _ in draft.toggleRoom(room.items) }))
                    .frame(minHeight: 52)
            }
        } else {
            FloorPlanView(rooms: rooms.map(planRoom)) { id in
                guard let room = filled.first(where: { $0.id == id }) else { return }
                Haptics.tick()
                draft.toggleRoom(room.items)
            }
        }
    }

    private func planRoom(_ room: Room) -> PlanRoom {
        let count = room.items.filter { draft.damage(of: $0.id) != nil }.count
        let mark: PlanRoom.Mark
        switch draft.extent(of: room.items) {
        case .none: mark = .none
        case .some: mark = .some
        case .all: mark = .all
        }
        let value = count == 0 ? T("n.things", room.items.count) : T("claim.plan", count)
        return PlanRoom(room: room, value: value, mark: room.items.isEmpty ? .none : mark)
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 0) {
            PartTitle(T("claim.steps")).padding(.bottom, 10)
            ForEach(draft.steps) { step in
                let done = draft.done.contains(step)
                Button {
                    Haptics.tick()
                    if done { draft.done.remove(step) } else { draft.done.insert(step) }
                } label: {
                    HStack(alignment: .top, spacing: 14) {
                        CheckBox(isOn: done)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(step.title).font(.body).foregroundStyle(Tone.ink)
                            if !done { Text(step.detail).font(.subheadline).foregroundStyle(Tone.mute) }
                        }
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 12)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressDim())
                .overlay(alignment: .top) { Rule() }
                .accessibilityAddTraits(done ? [.isButton, .isSelected] : .isButton)
                .accessibilityIdentifier("claim.step.\(step.rawValue)")
            }
            Text(T("claim.deadline")).font(.footnote).foregroundStyle(Tone.mute).padding(.top, 10)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var papers: some View {
        VStack(alignment: .leading, spacing: 0) {
            PartTitle(T("claim.numbers")).padding(.bottom, 10)
            Rule()
            TextField(T("claim.number.insurer"), text: $draft.claimNumber).autocorrectionDisabled().frame(minHeight: 52)
            if draft.cause == .burglary || !draft.policeReference.isEmpty {
                Rule()
                TextField(T("claim.number.police"), text: $draft.policeReference).autocorrectionDisabled().frame(minHeight: 52)
            }
            Rule()
        }
    }

    private func create() {
        let sections = Export.sections(rooms: rooms, only: draft.selectedIDs)
        var options = Export.Options()
        options.allPhotos = true
        if let url = Export.writePDF(kind: .damage(draft), sections: sections, check: nil, options: options) {
            previewed = SharedFile(url: url)
        } else {
            failed = true
        }
    }
}

/// Die Sachen eines Raums: abwählen oder sagen, was damit passiert ist.
struct ClaimRoomSheet: View {
    @Environment(\.dismiss) private var dismiss
    let room: Room
    @Binding var draft: ClaimDraft

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(room.sortedItems) { item in
                        let damage = draft.damage(of: item.id)
                        VStack(alignment: .leading, spacing: 0) {
                            Rule()
                            Button {
                                Haptics.tick()
                                draft.toggle(item.id)
                            } label: {
                                HStack(alignment: .top, spacing: 14) {
                                    CheckBox(isOn: damage != nil)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.titleWithCount(item.displayName)).font(.body).foregroundStyle(Tone.ink)
                                        Text(item.valueLine).font(.subheadline).foregroundStyle(Tone.mute)
                                    }
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                                    Spacer(minLength: 0)
                                }
                                .padding(.vertical, 12)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(PressDim())
                            .accessibilityAddTraits(damage != nil ? [.isButton, .isSelected] : .isButton)
                            if let damage {
                                Menu {
                                    ForEach(ClaimDraft.Damage.allCases) { kind in
                                        Button(kind.title) { draft.affected[item.id.uuidString] = kind }
                                    }
                                } label: {
                                    HStack(spacing: 6) {
                                        Text(damage.title)
                                        Image(systemName: "chevron.up.chevron.down").font(.caption2.weight(.semibold)).accessibilityHidden(true)
                                    }
                                    .font(.subheadline).foregroundStyle(Tone.hit).frame(minHeight: 44)
                                }
                                .padding(.leading, 40)
                                .padding(.top, -8)
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
            }
            .background(Tone.page.ignoresSafeArea())
            .navigationTitle(room.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
        }
        .tint(Tone.line)
    }
}

/// Eckiges Kästchen zum Abhaken.
struct CheckBox: View {
    let isOn: Bool
    @ScaledMetric(relativeTo: .body) private var size: CGFloat = 26

    var body: some View {
        let side = min(size, 40)
        RoundedRectangle(cornerRadius: 6, style: .continuous)
            .fill(isOn ? Tone.line : Tone.room)
            .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(isOn ? Tone.line : Tone.dash, lineWidth: 1.5))
            .overlay {
                if isOn { Image(systemName: "checkmark").font(.system(size: side * 0.5, weight: .bold)).foregroundStyle(Tone.onLine) }
            }
            .frame(width: side, height: side)
            .accessibilityHidden(true)
    }
}

/// Kurze Auswahl nebeneinander, die bei wenig Platz umbricht. Noch einmal antippen nimmt die Wahl zurück.
struct FlowChoice<Option: Identifiable & Equatable>: View {
    let options: [Option]
    let title: KeyPath<Option, String>
    @Binding var selection: Option?

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(options) { option in
                let isOn = selection == option
                Button {
                    Haptics.tick()
                    selection = isOn ? nil : option
                } label: {
                    Text(option[keyPath: title])
                        .font(.body.weight(isOn ? .semibold : .regular))
                        .foregroundStyle(isOn ? Tone.onLine : Tone.ink)
                        .padding(.horizontal, 16)
                        .frame(minHeight: 44)
                        .background(isOn ? Tone.line : Tone.room, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(isOn ? Tone.line : Tone.rule, lineWidth: 1))
                }
                .buttonStyle(PressDim())
                .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
            }
        }
    }
}
