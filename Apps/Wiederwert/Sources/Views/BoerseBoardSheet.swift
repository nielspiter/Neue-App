import SwiftUI
import SwiftData
import PhotoCore

/// WW-0082 (nur mit `NewSurface.isOn`): Stapel › „Mehr“ › „Bei mehreren Börsen einstellen“. Drei Schritte: Teile wählen,
/// Tafel Teile × Börsen, nacheinander erstellen (Einstell-Assistent je Paar). Regeln in `BoerseBoard`. Wechsel über `WWMotion`.
struct BoerseBoardSheet: View {
    @Environment(\.dismiss) private var dismiss
    let items: [ClosetItem]

    private enum Stage { case pick, board, run }
    @State private var stage: Stage = .pick
    @State private var picked: Set<UUID> = []
    /// WW-0175: Vorauswahl nur einmal beim Öffnen; danach gilt, was die Person an- oder abwählt.
    @State private var prepicked = false
    @State private var cells: Set<BoardCell> = []
    @State private var queue: [BoardCell] = []
    @State private var position = 0

    private var boersen: [Boerse.ID] { BoerseSetup.load().chosen }
    private var eligible: [ClosetItem] { BoerseBoard.eligible(items) }
    private var chosenItems: [ClosetItem] { eligible.filter { picked.contains($0.id) } }

    var body: some View {
        NavigationStack {
            Group {
                switch stage {
                case .pick: pickList
                case .board: board
                case .run: runStep
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Group { Button(T("common.close")) { dismiss() } }.barInk() }
            }
        }
    }

    // MARK: 1. Teile wählen

    private var pickList: some View {
        List {
            Section {
                ForEach(eligible) { item in
                    Toggle(isOn: Binding(get: { picked.contains(item.id) },
                                         set: { on in if on { picked.insert(item.id) } else { picked.remove(item.id) } })) {
                        HStack(spacing: 12) {
                            ItemThumb(data: item.photo, size: 44)
                            Text(Selling.safeTitle(of: item)).textRole(.body)
                        }
                    }
                }
            } footer: {
                // WW-0101: leerer Zustand, wenn kein Teil infrage kommt (erst beim Öffnen gerechnet).
                Text(eligible.isEmpty ? T("board.empty") : T("board.pick.note")).textRole(.note)
            }
        }
        .navigationTitle(T("board.pick.title"))
        .onAppear {
            // WW-0175 (Masterplan „mit einem Tipp auf mehrere Börsen“): Teile, die noch nicht überall eingestellt sind,
            // stehen schon an; vorher musste jedes Teil einzeln angetippt werden, bevor „Weiter“ ging.
            guard !prepicked else { return }
            prepicked = true
            picked = BoerseBoard.prepicked(eligible, boersen: boersen)
        }
        .safeAreaInset(edge: .bottom) {
            bottomButton(T("board.pick.next", picked.count), disabled: picked.isEmpty) {
                cells = BoerseBoard.preselected(items: chosenItems, boersen: boersen)
                stage = .board
            }
        }
    }

    // MARK: 2. Tafel

    private var board: some View {
        let counts = BoerseBoard.counts(cells, boersen: boersen)
        return List {
            ForEach(chosenItems) { item in
                Section {
                    ForEach(boersen, id: \.self) { id in
                        let cell = BoardCell(itemID: item.id, boerse: id)
                        if item.isAlreadyOn(id) {
                            Label(T("board.listed", Boerse.find(id).name), systemImage: "checkmark.seal")
                                .textRole(.note).foregroundStyle(Color.quietText)
                        } else {
                            Toggle(Boerse.find(id).name, isOn: Binding(get: { cells.contains(cell) },
                                                                        set: { _ in cells = BoerseBoard.toggled(cells, cell) }))
                        }
                    }
                } header: {
                    Button {
                        cells = BoerseBoard.toggledRow(cells, item: item, boersen: boersen)
                    } label: {
                        Text(Selling.safeTitle(of: item)).textRole(.bodyStrong)
                            .tapTarget(alignment: .leading)  // WW-0155
                    }
                    .buttonStyle(.plain)
                    .sectionHeader()
                    .accessibilityHint(T("board.row.hint"))
                }
            }
            Section {
                Text(boersen.map { "\(Boerse.find($0).name): \(counts[$0] ?? 0)" }.joined(separator: " · ")).textRole(.note)
            }
        }
        .navigationTitle(T("board.title"))
        .safeAreaInset(edge: .bottom) {
            bottomButton(T("board.create", cells.count), disabled: cells.isEmpty) {
                queue = BoerseBoard.queue(cells, items: chosenItems, boersen: boersen)
                position = 0
                stage = .run
            }
        }
    }

    // MARK: 3. Nacheinander erstellen

    @ViewBuilder
    private var runStep: some View {
        if queue.indices.contains(position), let item = chosenItems.first(where: { $0.id == queue[position].itemID }) {
            BoerseAssistantView(boerse: Boerse.find(queue[position].boerse), item: item, confirmed: item.confirmedFacts,
                                edits: [:], editsOwner: item.id, remembersChoice: false)
                .id(queue[position])
                // WW-0104: Fortschritt („2 von 6“) bei jedem Schritt ansagen.
                // WW-0123: nach dem Bildschirmwechsel, sonst verschluckt VoiceOver die Ansage.
                .onAppear { Announce.sayAfterTransition(BoerseBoard.progressText(position: position, total: queue.count)) }
                .safeAreaInset(edge: .bottom) {
                    VStack(spacing: 4) {
                        Text(BoerseBoard.progressText(position: position, total: queue.count)).textRole(.note).foregroundStyle(Color.quietText)
                        bottomButton(position + 1 < queue.count ? T("board.next") : T("board.finish"), disabled: false) {
                            if position + 1 < queue.count { position += 1 } else { dismiss() }
                        }
                    }
                }
        } else {
            Text(T("board.done")).textRole(.bodyStrong).padding(16)
        }
    }

    private func bottomButton(_ title: String, disabled: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            WWMotion.change { action() }
        } label: {
            Text(title)
        }
        // WW-0131: Hauptknopf der neuen Oberfläche (Innenabstand, Umbruch, „gesperrt“-Aussehen), Leiste im Seitengrund.
        .buttonStyle(SurfacePrimaryButtonStyle())
        .disabled(disabled)
        .padding(16)
        .background(ToneContrast.barBackground(surfaceOn: true))
    }
}
