import SwiftUI
import SwiftData
import PhotoCore

/// Zuhause: die Wohnung als Modell mit einer Zahl. Der Knopf nennt den ersten Raum, der noch fehlt.
struct HomeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(ClaimBook.self) private var claim
    @Query(sort: \Room.createdAt) private var rooms: [Room]
    let onScan: (Room?) -> Void
    let onOpen: (Room) -> Void
    let onItem: (Item) -> Void
    let onCheckList: () -> Void
    let onInsurance: () -> Void
    let onClaim: () -> Void

    @State private var shared: SharedFile?
    @State private var lastBackup = BackupFile.lastBackup
    @State private var asked = Yearly.isAsked
    @State private var editRooms = false
    @State private var notice: String?
    /// Bisherige oder neue Gestaltung (nur in Testversionen wählbar).
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @ScaledMetric(relativeTo: .largeTitle) private var boldSize: CGFloat = 46

    private var items: [Item] { rooms.flatMap(\.items) }
    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let all = items
        let totals = Totals(items: all)
        Group {
            if isBold { boldPage(all, totals) } else { classicPage(all, totals) }
        }
        .shareSheet($shared) { _ in
            BackupFile.noteSaved()
            lastBackup = BackupFile.lastBackup
        }
        .sheet(isPresented: $editRooms) { RoomsEditor() }
        .alert(notice ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
            Button(T("common.ok"), role: .cancel) {}
        }
        .onAppear { lastBackup = BackupFile.lastBackup }
    }

    /// Größte Schrift: Dort zählt der Text mehr als das Haus, es gilt die bisherige Seite.
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold && !big && !rooms.isEmpty }

    /// Was der feste Knopf anschneiden würde, beginnt erst darunter: Keine Zeile verschwindet halb hinter ihm.
    private static let foldGap: CGFloat = 150
    private static let foldEdge: CGFloat = 20

    private func classicPage(_ all: [Item], _ totals: Totals) -> some View {
        GeometryReader { geo in
            ScrollView {
                FoldStack(fold: big ? nil : geo.size.height - PageGrid.top, maxGap: Self.foldGap, edge: Self.foldEdge) {
                    head(totals)
                    FloorPlanView(rooms: rooms.map { PlanRoom(room: $0) }, large: big) { id in open(id) }
                        .padding(.top, 18)
                    if big { scanButton.padding(.top, 20) }
                    rows(all, checkCount: totals.checkCount).padding(.top, 14)
                    Button(T("rooms.edit")) { editRooms = true }
                        .font(.subheadline.weight(.semibold)).foregroundStyle(Tone.line)
                        .frame(minHeight: 44)
                        .padding(.top, 8)
                        .accessibilityIdentifier("home.rooms")
                    if !all.isEmpty { backupDate }
                }
                .padding(.horizontal, PageGrid.side)
                .padding(.top, PageGrid.top)
                .padding(.bottom, 24)
            }
        }
        .bottomAction(isShown: !big) { scanButton }
        .planPage()
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: Neue Gestaltung

    private func boldPage(_ all: [Item], _ totals: Totals) -> some View {
        GeometryReader { geo in
            ScrollView {
                FoldStack(fold: geo.size.height, maxGap: Self.foldGap, edge: Self.foldEdge) {
                    // Haus und Boden bleiben ein Stück: Das Blau endet immer am Boden.
                    VStack(alignment: .leading, spacing: 0) {
                        boldHead(totals)
                        HouseView(rooms: rooms.map { PlanRoom(room: $0) }, onTap: open, onEdit: { editRooms = true })
                    }
                    .background(HouseTone.sky)
                    rows(all, checkCount: totals.checkCount).padding(.horizontal, PageGrid.side)
                    if !all.isEmpty { backupDate.padding(.horizontal, PageGrid.side).padding(.vertical, 12) }
                }
                .frame(maxWidth: .infinity, minHeight: geo.size.height, alignment: .top)
                .background(Tone.page)
            }
            // Beim Ziehen nach unten bleibt es über dem Haus blau.
            .background(alignment: .top) { HouseTone.sky.frame(height: geo.size.height / 2) }
        }
        .bottomAction { scanButton }
        .background(Tone.page.ignoresSafeArea())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if totals.itemCount > 0 {
                ToolbarItem(placement: .principal) {
                    Text(valueTitle(totals)).font(.subheadline).foregroundStyle(HouseTone.softOnSky)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .dynamicTypeSize(...DynamicTypeSize.xLarge)
                        // Vorgelesen wird die Zeile zusammen mit der Zahl.
                        .accessibilityHidden(true)
                }
            }
        }
        .toolbar(.visible, for: .navigationBar)
        // Nur mit sichtbarem Grund achtet iOS auf die helle Uhr. Er hat genau die Farbe des Himmels darunter.
        .toolbarBackground(HouseTone.sky, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    @ViewBuilder private func boldHead(_ totals: Totals) -> some View {
        Group {
            if totals.itemCount == 0 {
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("home.empty.title")).font(.title.weight(.semibold)).foregroundStyle(HouseTone.onSky)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("home.empty.body")).font(.body).foregroundStyle(HouseTone.softOnSky)
                }
                .fixedSize(horizontal: false, vertical: true)
            } else {
                let filled = rooms.filter { !$0.items.isEmpty }.count
                VStack(alignment: .leading, spacing: 0) {
                    Text(totals.all.isZero ? T("value.none") : totals.headline)
                        .font(.system(size: min(boldSize, 54), weight: .light))
                        .kerning(-1.2)
                        .foregroundStyle(HouseTone.onSky)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("home.things", T("n.things", totals.itemCount), "\(filled)", "\(rooms.count)"))
                        .font(.subheadline).foregroundStyle(HouseTone.softOnSky)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spokenHead(totals, filled: filled))
                .accessibilityAddTraits(.isHeader)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, PageGrid.side)
        .padding(.bottom, 18)
    }

    private func spokenHead(_ totals: Totals, filled: Int) -> String {
        let number: String = totals.all.isZero ? T("value.none") : totals.headline
        let things: String = T("home.things", T("n.things", totals.itemCount), "\(filled)", "\(rooms.count)")
        return [valueTitle(totals), number, things].joined(separator: ", ")
    }

    private func open(_ id: UUID) {
        if let room = rooms.first(where: { $0.id == id }) { onOpen(room) }
    }

    /// Wann zuletzt eine Sicherung als Datei abgelegt wurde.
    private var backupDate: some View {
        Text(lastBackup.map { T("home.backup.last", $0.shortText) } ?? T("home.backup.never"))
            .font(.footnote).foregroundStyle(Tone.mute)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("home.backup.date")
    }

    @ViewBuilder private func head(_ totals: Totals) -> some View {
        if totals.itemCount == 0 {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("home.empty.title")).font(.largeTitle.weight(.semibold)).foregroundStyle(Tone.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(T("home.empty.body")).font(.body).foregroundStyle(Tone.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
        } else {
            let filled = rooms.filter { !$0.items.isEmpty }.count
            HeadNumber(above: valueTitle(totals),
                       number: totals.all.isZero ? T("value.none") : totals.headline,
                       below: big ? nil : T("home.things", T("n.things", totals.itemCount), "\(filled)", "\(rooms.count)"))
        }
    }

    private func valueTitle(_ totals: Totals) -> String {
        guard totals.isApproximate else { return T("home.value") }
        return big ? T("home.value.short") : T("home.value.about")
    }

    /// Nennt den Raum, der als Nächstes fehlt; sind alle erfasst, entscheidet das Foto über den Raum.
    private var scanButton: some View {
        let next = RoomSetup.firstEmpty(rooms)
        return Button { onScan(next) } label: {
            ActionLabel(text: next.map { T("home.scan.room", $0.name) } ?? T("scan.button"), symbol: "camera")
        }
        .buttonStyle(MainButton())
        // Sonst bräche „fotografieren“ mitten im Wort.
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityIdentifier("home.scan")
    }

    @ViewBuilder private func rows(_ items: [Item], checkCount: Int) -> some View {
        if claim.draft != nil {
            LineRow(title: T("home.claim"), detail: T("home.claim.d"), tint: Tone.hit, action: onClaim)
                .accessibilityIdentifier("home.claim")
        }
        let open = items.filter(\.needsCheck).sorted { $0.totalRange.high > $1.totalRange.high }
        if !open.isEmpty {
            LineRow(title: T("home.check", checkCount), detail: open.prefix(3).map(\.shortName).joined(separator: ", "), action: onCheckList)
                .accessibilityIdentifier("home.check")
        }
        if let soon = WarrantyReminder.endingSoon(items).first, let until = soon.warrantyUntil {
            LineRow(title: T("home.warranty", soon.displayName), detail: T("home.warranty.d", until.shortText)) { onItem(soon) }
        }
        nextRow(items)
    }

    @ViewBuilder private func nextRow(_ items: [Item]) -> some View {
        switch NextStep.compute(rooms: rooms, lastBackup: lastBackup, insuredSum: Household.insured,
                                lastChange: ChangeLog.last, yearlyAsked: asked) {
        case .scanRoom, .done:
            // Der Grundriss zeigt leere Räume schon mit einem Plus; ist alles erledigt, braucht es keine Zeile.
            EmptyView()
        case .addReceipts:
            if let item = NextStep.receiptItems(items).first {
                LineRow(title: T("next.receipt", item.displayName), detail: T("next.receipt.d")) { onItem(item) }
            }
        case .backup:
            let unsaved = BackupNeed(rooms: rooms, lastBackup: lastBackup, lastChange: ChangeLog.last)
            LineRow(title: T("next.backup"), detail: unsaved.detail) {
                if let url = BackupFile.write(rooms: rooms) { shared = SharedFile(url: url) } else { notice = T("export.failed") }
            }
            .accessibilityIdentifier("home.backup")
        case .check:
            LineRow(title: T("next.check"), detail: T("next.check.d"), action: onInsurance)
        case .yearly:
            LineRow(title: T("next.yearly"), detail: T("next.yearly.d")) {
                Task {
                    let on = await Yearly.set(true)
                    asked = true
                    notice = on ? T("yearly.on") : T("reminder.denied")
                }
            }
        }
    }
}

/// Räume ordnen, umbenennen, ergänzen und löschen. Die Reihenfolge ist die im Grundriss.
struct RoomsEditor: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Room.createdAt) private var rooms: [Room]
    @State private var renaming: Room?
    @State private var newName = ""
    @State private var deleting: Room?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(rooms) { room in
                        HStack {
                            Text(room.name).foregroundStyle(Tone.ink)
                            Spacer(minLength: 8)
                            Menu {
                                Button(T("roomdetail.rename")) {
                                    newName = room.name
                                    renaming = room
                                }
                                Button(T("roomdetail.delete"), role: .destructive) { deleting = room }
                            } label: {
                                Image(systemName: "ellipsis").frame(width: 44, height: 44)
                                    .accessibilityLabel(T("rooms.more", room.name))
                            }
                        }
                        .listRowBackground(Tone.page)
                    }
                    .onMove(perform: move)
                } footer: {
                    Text(T("rooms.edit.footer")).foregroundStyle(Tone.mute)
                }
                Section(T("rooms.add")) {
                    ForEach(RoomKind.allCases) { kind in
                        Button(kind.title) { RoomSetup.add(kind, to: rooms, context: context) }
                            .foregroundStyle(Tone.line)
                            .listRowBackground(Tone.page)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Tone.page.ignoresSafeArea())
            .navigationTitle(T("rooms.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
            .modifier(RoomRename(room: $renaming, name: $newName))
            .confirmationDialog(T("roomdetail.delete.title"), isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
                                titleVisibility: .visible, presenting: deleting) { room in
                Button(T("roomdetail.delete"), role: .destructive) { RoomSetup.delete(room, context: context) }
            } message: { room in
                Text(T("roomdetail.delete.message", room.items.count))
            }
        }
    }

    /// Reihenfolge = Anlagezeit; beim Verschieben werden die vorhandenen Zeiten neu verteilt.
    private func move(_ from: IndexSet, _ to: Int) {
        let times = rooms.map(\.createdAt).sorted()
        var order = rooms
        order.move(fromOffsets: from, toOffset: to)
        for (index, room) in order.enumerated() {
            room.createdAt = times[index].addingTimeInterval(Double(index) * 0.001)
        }
        try? context.save()
        ChangeLog.note()
    }
}

/// Eingabe für einen neuen Raumnamen.
struct RoomRename: ViewModifier {
    @Environment(\.modelContext) private var context
    @Binding var room: Room?
    @Binding var name: String

    func body(content: Content) -> some View {
        content.alert(T("roomdetail.rename"), isPresented: Binding(get: { room != nil }, set: { if !$0 { room = nil } }),
                      presenting: room) { target in
            TextField(T("roomdetail.rename"), text: $name)
            Button(T("common.save")) {
                let trimmed = name.trimmingCharacters(in: .whitespaces)
                if !trimmed.isEmpty {
                    target.name = trimmed
                    try? context.save()
                    ChangeLog.note()
                }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }
}
