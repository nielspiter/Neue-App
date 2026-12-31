import SwiftUI
import SwiftData
import PhotoCore

/// Schadensakte: die Wohnung mit roten Lücken. Raum antippen und Sachen markieren, Schritte abhaken, Liste weitergeben.
/// Bleibt gespeichert, bis der Nutzer sie abschließt.
struct ClaimView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(ClaimBook.self) private var book
    @Environment(\.modelContext) private var context
    @Query(sort: \Room.createdAt) private var rooms: [Room]
    /// Bisherige oder neue Gestaltung (nur in Testversionen wählbar).
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    @State private var draft = ClaimDraft()
    @State private var loaded = false
    @State private var openRoom: Room?
    @State private var previewed: SharedFile?
    @State private var confirmClose = false
    @State private var editCause = false
    @State private var failed = false
    /// Von Hand angelegte Sache, die noch nicht in der Liste stand.
    @State private var added: Item?

    /// Neue Gestaltung, noch nichts markiert.
    private var isStarting: Bool { LookVariant.shown(lookRaw) == .bold && draft.items(in: rooms).isEmpty }
    /// Zuerst nur die Ursache. Solange sie im Blatt geändert wird, bleibt die Seite dahinter stehen.
    private var asksCause: Bool { isStarting && draft.cause == nil && !editCause }
    /// Danach das Dringende, ein Schritt nach dem anderen.
    private var urgent: (step: ClaimDraft.Step, number: Int)? { isStarting ? draft.urgentStep : nil }

    private var filled: [Room] { rooms.filter { !$0.items.isEmpty } }
    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        page
            // Linie statt weichem Rand: Sonst steht die nächste Überschrift halb verblasst über dem Knopf.
            .bottomAction(isShown: !big && !asksCause, line: true) {
                if let urgent { stepButton(urgent.step) } else { createButton }
            }
            .planPage()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $openRoom) { room in ClaimRoomSheet(room: room, draft: $draft) }
            .sheet(isPresented: $editCause) { causeSheet }
            .sheet(item: $added) { item in ItemPager(items: [item], start: item) }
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

    private var createButton: some View {
        Button(action: create) { ActionLabel(text: T("claim.create"), symbol: "square.and.arrow.up") }
            .buttonStyle(MainButton())
            .disabled(draft.items(in: rooms).isEmpty)
            .accessibilityIdentifier("claim.create")
    }

    private var page: some View {
        GeometryReader { geo in
            ScrollViewReader { reader in
                ScrollView {
                    // „Der Reihe nach“ beginnt unter dem ersten Bild, statt vom Knopf angeschnitten zu werden.
                    FoldStack(fold: big ? nil : geo.size.height - Self.top) {
                        if asksCause {
                            ClaimStart(draft: $draft, pageHeight: geo.size.height) { dismiss() }
                        } else {
                            content(reader)
                        }
                    }
                        .padding(.horizontal, PageGrid.side)
                        .padding(.top, Self.top)
                        .padding(.bottom, 24)
                }
                .scrollDismissesKeyboard(.interactively)
            }
        }
    }

    @ViewBuilder private func content(_ reader: ScrollViewProxy) -> some View {
        if let urgent {
            urgentHead(urgent.step, number: urgent.number)
            if big { stepButton(urgent.step).padding(.top, 20) }
            PartTitle(T("claim.what")).padding(.top, 26)
            affected.padding(.top, 12)
        } else {
            head
            if draft.cause == nil { causeBlock.padding(.top, 18) }
            affected.padding(.top, 20)
        }
        summary(reader)
        if big, urgent == nil { createButton.padding(.top, 20) }
        steps.padding(.top, 30).id(Self.stepsMark)
        papers.padding(.top, 30)
        Button(T("claim.finish")) { confirmClose = true }
            .font(.body).foregroundStyle(Tone.line).frame(minHeight: 52).padding(.top, 16)
            .accessibilityIdentifier("claim.finish")
    }

    private static let top: CGFloat = 16
    private static let stepsMark = "steps"

    private func load() {
        guard !loaded else { return }
        if let saved = book.draft { draft = saved }
        #if DEBUG
        // `-shotClaimStart cause`: noch ohne Ursache; `-shotClaimStart water`: Ursache gewählt, noch nichts markiert.
        if let start = UserDefaults.standard.string(forKey: "shotClaimStart") {
            draft = ClaimDraft()
            draft.setCause(ClaimDraft.Cause(rawValue: start))
            DispatchQueue.main.async { loaded = true }
            return
        }
        #endif
        // Nur für automatische Bildschirmfotos (`-openClaim YES`): Einbruch, drei Stücke aus drei Räumen.
        if UserDefaults.standard.bool(forKey: "openClaim"), draft.isEmpty {
            draft.setCause(.burglary)
            draft.date = Calendar.current.date(byAdding: .day, value: -2, to: .now) ?? .now
            let gone: [Furniture] = [.tv, .jewelry, .laptop]
            for item in rooms.flatMap(\.items) {
                if let shape = item.shape, gone.contains(shape) { draft.toggle(item.id) }
            }
            draft.done = [.police, .cards]
            // `-shotClaimRoom YES`: ein Raum, darin von mehreren gleichen Stücken nur ein Teil.
            if UserDefaults.standard.bool(forKey: "shotClaimRoom"),
               let many = rooms.flatMap(\.items).filter({ $0.count > 1 }).min(by: { $0.count < $1.count }) {
                draft.toggle(many.id)
                draft.setCount(1, of: many)
                openRoom = many.room
            }
        }
        DispatchQueue.main.async { loaded = true }
    }

    // MARK: Kopf

    private var title: String {
        if draft.items(in: rooms).isEmpty { return T("claim.what") }
        return draft.isGone ? T("claim.gone.title") : T("claim.hit.title")
    }

    private var head: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(.largeTitle.weight(.semibold)).foregroundStyle(Tone.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                causeLine
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            closeButton
        }
    }

    private var closeButton: some View {
        RoundButton(symbol: "xmark", label: T("common.close")) { dismiss() }
            .accessibilityIdentifier("claim.close")
    }

    /// Ursache und Tag; Antippen ändert beides.
    @ViewBuilder private var causeLine: some View {
        if let cause = draft.cause {
            Button { editCause = true } label: {
                HStack(spacing: 6) {
                    Text(T("claim.when", cause.title, draft.date.dayText))
                    Image(systemName: "chevron.up.chevron.down").font(.caption2.weight(.semibold)).accessibilityHidden(true)
                }
                .font(.body).foregroundStyle(Tone.mute)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44, alignment: .top)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressDim())
            .accessibilityHint(T("claim.cause"))
            .accessibilityIdentifier("claim.cause")
        }
    }

    /// Neue Gestaltung: Überschrift ist, was jetzt sofort zu tun ist, mit dem ganzen Text dazu.
    private func urgentHead(_ step: ClaimDraft.Step, number: Int) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 0) {
                    causeLine
                    PageTitle(step.title)
                }
                closeButton
            }
            Text(step.detail).font(.body).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
            Text(T("claim.step", "\(number)", "\(draft.steps.count)")).font(.subheadline).foregroundStyle(Tone.mute)
                .padding(.top, 6)
        }
    }

    private func stepButton(_ step: ClaimDraft.Step) -> some View {
        Button {
            Haptics.tick()
            draft.done.insert(step)
            if let next = draft.urgentStep { AccessibilityNotification.Announcement(next.step.title).post() }
        } label: {
            ActionLabel(text: T("claim.step.next"), symbol: "checkmark")
        }
        .buttonStyle(MainButton())
        .accessibilityHint(step.title)
        .accessibilityIdentifier("claim.step.next")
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

    private var causeSheet: some View {
        NavigationStack {
            ScrollView { causeBlock.padding(20) }
                .background(Tone.page.ignoresSafeArea())
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { editCause = false } } }
        }
        .tint(Tone.line)
        .presentationDetents([.medium, .large])
    }

    // MARK: Wohnung

    /// Ohne diesen Weg käme man mit leerer Liste hier nicht weiter.
    private var manualRow: some View {
        LineRow(title: T("roomdetail.manual"), action: addByHand)
            .accessibilityIdentifier("claim.manual")
    }

    private func addByHand() {
        let room = RoomSetup.firstEmpty(rooms) ?? rooms.first ?? RoomSetup.add(.other, to: rooms, context: context)
        let item = Item(name: "", category: .other)
        context.insert(item)
        item.room = room
        added = item
    }

    @ViewBuilder private var affected: some View {
        if filled.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("claim.what.empty")).font(.body).foregroundStyle(Tone.mute)
                    .fixedSize(horizontal: false, vertical: true)
                manualRow
            }
        } else {
            let hit = draft.selectedIDs
            FloorPlanView(rooms: rooms.map { PlanRoom(room: $0, value: draft.caption(for: $0), hit: hit) }, labels: !big, showsPlus: false) { id in
                if let room = filled.first(where: { $0.id == id }) { openRoom = room }
            }
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: draft.affected)
            if big {
                ForEach(filled) { room in
                    LineRow(title: room.name, detail: draft.caption(for: room)) { openRoom = room }
                }
            }
        }
    }

    @ViewBuilder private func summary(_ reader: ScrollViewProxy) -> some View {
        let totals = Totals(portions: draft.portions(in: rooms))
        VStack(alignment: .leading, spacing: 0) {
            if totals.itemCount > 0 {
                sum(totals).padding(.top, 12)
            } else if !filled.isEmpty {
                Text(T("claim.what.d")).font(.callout).foregroundStyle(Tone.mute).padding(.vertical, 14)
            }
            // Sonst stünde derselbe Schritt oben und hier.
            if urgent == nil, draft.cause != nil, let next = draft.nextStep {
                LineRow(title: T("claim.next", next.step.title), detail: T("claim.step", "\(next.number)", "\(draft.steps.count)"), symbol: "chevron.down") {
                    if reduceMotion {
                        reader.scrollTo(Self.stepsMark, anchor: .top)
                    } else {
                        withAnimation(.easeInOut(duration: 0.3)) { reader.scrollTo(Self.stepsMark, anchor: .top) }
                    }
                }
                .accessibilityIdentifier("claim.next")
            }
        }
    }

    private func sum(_ totals: Totals) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return layout {
            Text(T(totals.isApproximate ? "sum.about" : "sum.exact", T("n.things", totals.itemCount))).foregroundStyle(Tone.ink)
            if !big { Spacer(minLength: 0) }
            Text(totals.all.isZero ? T("value.none") : totals.headline)
                .fontWeight(.semibold).foregroundStyle(Tone.ink)
        }
        .font(.body)
        .frame(minHeight: 52)
        .accessibilityElement(children: .combine)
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
                        CheckCircle(isOn: done)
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
                    Toggle(T("claim.room.all"), isOn: Binding(
                        get: { draft.extent(of: room.items) == .all },
                        set: { draft.setRoom(room.items, affected: $0) }))
                        .font(.body.weight(.semibold)).foregroundStyle(Tone.ink)
                        .frame(minHeight: 56)
                        .accessibilityIdentifier("claim.room.all")
                    ForEach(room.sortedItems) { item in
                        let damage = draft.damage(of: item.id)
                        let part = draft.portion(of: item)
                        VStack(alignment: .leading, spacing: 0) {
                            Rule()
                            Button {
                                Haptics.tick()
                                draft.toggle(item.id)
                            } label: {
                                HStack(alignment: .top, spacing: 14) {
                                    CheckCircle(isOn: damage != nil)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.titleWithCount(item.displayName)).font(.body).foregroundStyle(Tone.ink)
                                        // Bei „2 von 4“ steht hier der Wert der zwei; so rechnet auch die Summe.
                                        Text(part.valueLine).font(.subheadline).foregroundStyle(Tone.mute)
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
                                if item.count > 1 {
                                    Stepper(T("claim.part", "\(part.count)", "\(item.count)"),
                                            value: Binding(get: { draft.portion(of: item).count }, set: { draft.setCount($0, of: item) }), in: 1...item.count)
                                        .font(.subheadline).foregroundStyle(Tone.ink)
                                        .padding(.leading, 40)
                                        .padding(.bottom, 12)
                                        .accessibilityIdentifier("claim.part")
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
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
                        .background(isOn ? Tone.line : Tone.page, in: Capsule())
                        .overlay(Capsule().stroke(isOn ? Tone.line : Tone.rule, lineWidth: 1))
                }
                .buttonStyle(PressDim())
                .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
            }
        }
    }
}
