import SwiftUI
import SwiftData
import PhotoCore

/// WW-0082, neu gebaut am 25.12.2026 (H1): Start › „Mehr“ › „Bei mehreren Börsen einstellen“. Erst Teile wählen, dann je Teil die Börsen.
/// „Veröffentlichen“ legt fehlende Inserate an, fragt nach fehlenden Angaben und öffnet dieselbe Reihe wie überall
/// (`OfferPublishSheet`): Eigene Preise und Titel je Börse, Zustimmung, Tagesgrenze und die Warnung vor doppelten Anzeigen gelten auch
/// hier. Regeln in `BoerseBoard` und `Video12Offer`.
struct BoerseBoardSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @Environment(\.dynamicTypeSize) private var typeSize
    let items: [ClosetItem]

    private enum Stage { case pick, board }
    @State private var stage: Stage = .pick
    @State private var picked: Set<UUID> = []
    /// WW-0175: Vorauswahl nur einmal beim Öffnen; danach gilt, was die Person an- oder abwählt.
    @State private var prepicked = false
    @State private var cells: Set<BoardCell> = []
    @State private var warned: BoardCell?
    @State private var completing: MissingRun?
    /// Alle Fragen sind durch: Sobald das Blatt zu ist, geht es ans Veröffentlichen.
    @State private var completed = false
    @State private var publishing: PublishRun?

    private var boersen: [Boerse.ID] { BoerseSetup.load().chosen }
    private var eligible: [ClosetItem] { BoerseBoard.eligible(items) }
    private var chosenItems: [ClosetItem] { eligible.filter { picked.contains($0.id) } }

    var body: some View {
        NavigationStack {
            Group {
                switch stage {
                case .pick: pickList
                case .board: board
                }
            }
            .pageGround()
        }
        .solidSheet()
        .onAppear {
            // WW-0175 (Masterplan „mit einem Tipp auf mehrere Börsen“): Teile, die noch nicht überall eingestellt sind, stehen schon an.
            guard !prepicked else { return }
            prepicked = true
            picked = BoerseBoard.prepicked(eligible, boersen: boersen)
            if TaskShots.board == "markets" { showBoard() }
        }
    }

    private func showBoard() {
        cells = BoerseBoard.preselected(items: chosenItems, boersen: boersen)
        WWMotion.change { stage = .board }
        Announce.sayAfterTransition(T("board.title"))
    }

    // MARK: 1. Teile wählen

    private var pickList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(eligible) { item in
                    pickRow(item)
                    RowLine()
                }
                // WW-0101: leerer Zustand, wenn kein Teil infrage kommt (erst beim Öffnen gerechnet).
                Text(eligible.isEmpty ? T("board.empty") : T("board.pick.note"))
                    .font(eligible.isEmpty ? .body : .footnote).foregroundStyle(SurfaceStyle.current.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 12)
            }
            .padding(.horizontal, 20)
        }
        .pageBar(T("board.pick.title"), closes: true, sheet: true) { dismiss() }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomArea {
                Button { Haptics.tick(); showBoard() } label: { ButtonText(T("board.pick.next", picked.count)) }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                    .disabled(picked.isEmpty)
                    .accessibilityIdentifier("boardNext")
            }
        }
    }

    private func pickRow(_ item: ClosetItem) -> some View {
        let on = picked.contains(item.id)
        let style = SurfaceStyle.current
        return Button {
            Haptics.tick()
            if on { picked.remove(item.id) } else { picked.insert(item.id) }
        } label: {
            HStack(spacing: 14) {
                WareThumb(data: item.photo, side: 64, shape: ItemShape.of(item.analysis))
                VStack(alignment: .leading, spacing: 2) {
                    Text(Selling.safeTitle(of: item)).font(.body).foregroundStyle(style.primaryText.color)
                    if let price = priceLine(item) { Text(price).font(.subheadline).foregroundStyle(style.secondaryText.color) }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                PickMark(on: on)
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 80, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
    }

    /// Preis des Teils; ein noch nicht übernommener steht mit dem Wort „Vorschlag“ da.
    private func priceLine(_ item: ClosetItem) -> String? {
        let currency = item.analysis?.price.normalized.currency ?? "EUR"
        if let price = Selling.stackPrice(of: item)?.price { return Money.exact(price, currency: currency) }
        return Video12Offer.suggestedPrice(of: item, showPrice: showPrice)
            .map { Money.exact($0, currency: currency) + ", " + T("result.tag.suggested") }
    }

    // MARK: 2. Tafel

    private var board: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(chosenItems) { item in
                    boardItem(item)
                    if item.id != chosenItems.last?.id { RowLine() }
                }
                Text(boersen.map { Boerse.find($0).name + ": " + String(BoerseBoard.counts(cells, boersen: boersen)[$0] ?? 0) }.joined(separator: ", "))
                    .font(.footnote).foregroundStyle(SurfaceStyle.current.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
        .pageBar(T("board.title"), sheet: true) { WWMotion.change { stage = .pick } }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomArea {
                Button { Haptics.tick(); publish() } label: { ButtonText(T("ww277.offer.publish", cells.count)) }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                    .disabled(cells.isEmpty)
                    .accessibilityIdentifier("boardPublish")
            }
        }
        .alert(warned.map { Boerse.find($0.boerse).name } ?? "", isPresented: Binding(get: { warned != nil }, set: { if !$0 { warned = nil } }),
               presenting: warned) { cell in
            Button(T("ww.window.again")) { cells.insert(cell) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { _ in
            Text(T("safety.block.duplicate"))
        }
        .sheet(item: $completing, onDismiss: {
            guard completed else { return }
            completed = false
            openPublish()
        }) { run in
            MissingSheet(items: chosenItems, run: run) { completed = true }
        }
        .sheet(item: $publishing, onDismiss: { dismiss() }) { OfferPublishSheet(queue: $0.cells, items: chosenItems) }
    }

    private func boardItem(_ item: ClosetItem) -> some View {
        let style = SurfaceStyle.current
        let there = boersen.filter { item.isAlreadyOn($0) }
        let doubtful = boersen.filter { !item.isAlreadyOn($0) && Video12Offer.mayBeOnline(item, on: $0) }
        // Sehr große Schrift: Foto über dem Namen, der Text hat die ganze Breite.
        let large = typeSize.isAccessibilitySize
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 14))
        return VStack(alignment: .leading, spacing: 12) {
            // Ein Tipp auf das Teil schaltet alle seine Börsen an oder aus.
            Button {
                Haptics.tick()
                cells = BoerseBoard.toggledRow(cells, item: item, boersen: boersen)
            } label: {
            layout {
                WareThumb(data: item.photo, side: large ? 96 : 64, shape: ItemShape.of(item.analysis))
                VStack(alignment: .leading, spacing: 2) {
                    Text(Selling.safeTitle(of: item)).font(.body.weight(.semibold)).foregroundStyle(style.primaryText.color)
                        .accessibilityAddTraits(.isHeader)
                    if there.isEmpty, doubtful.isEmpty, let price = priceLine(item) {
                        Text(price).font(.subheadline).foregroundStyle(style.secondaryText.color)
                    }
                    ForEach(there, id: \.self) { id in
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Image(systemName: "checkmark").font(.footnote.weight(.bold)).foregroundStyle(style.accentText.color).accessibilityHidden(true)
                            Text(Boerse.find(id).name + ": " + T("ww277.offer.state.listed"))
                                .font(.subheadline).foregroundStyle(style.secondaryText.color)
                        }
                    }
                    ForEach(doubtful, id: \.self) { id in
                        Text(Boerse.find(id).name + ": " + T("ww277.offer.state.handedOver"))
                            .font(.subheadline).foregroundStyle(style.secondaryText.color)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                if !large { Spacer(minLength: 0) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("board.row.hint"))
            MarketChips(title: nil, markets: boersen.filter { !there.contains($0) }, isOn: { cells.contains(BoardCell(itemID: item.id, boerse: $0)) },
                        label: { id in
                            // Hat das Inserat bei dieser Börse einen eigenen Preis, steht er im Knopf.
                            let price = item.ownPrice(on: id).map { " · " + Money.exact($0, currency: item.analysis?.price.normalized.currency ?? "EUR") }
                            return Boerse.find(id).name + (price ?? "")
                        },
                        onToggle: { toggle(BoardCell(itemID: item.id, boerse: $0), item: item) })
                .accessibilityLabel(Selling.safeTitle(of: item))
        }
        .padding(.vertical, 16)
    }

    /// Steht das Teil dort vielleicht schon, kommt beim Anwählen sofort die Warnung.
    private func toggle(_ cell: BoardCell, item: ClosetItem) {
        if !cells.contains(cell), Video12Offer.mayBeOnline(item, on: cell.boerse) {
            warned = cell
        } else {
            cells = BoerseBoard.toggled(cells, cell)
        }
    }

    // MARK: 3. Veröffentlichen wie überall

    private var queue: [BoardCell] { BoerseBoard.queue(cells, items: chosenItems, boersen: boersen) }

    private func publish() {
        BoerseBoard.prepare(queue, items: chosenItems, showPrice: showPrice, now: .now)
        try? context.save()
        let open = queue.filter { cell in chosenItems.contains { $0.id == cell.itemID && Video12Offer.isOpen($0.listing(on: cell.boerse)?.status) } }
        if MissingFlow.count(open, items: chosenItems, showPrice: showPrice) > 0 { completing = MissingRun(cells: open) } else { openPublish() }
    }

    private func openPublish() { publishing = PublishRun(cells: Video12Offer.publishOrder(queue)) }
}

/// Runder Haken der Mehrfachauswahl, 28 pt.
private struct PickMark: View {
    let on: Bool

    var body: some View {
        let style = SurfaceStyle.current
        ZStack {
            if on {
                Circle().fill(style.primaryText.color)
                Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundStyle(style.background.color)
            } else {
                Circle().strokeBorder(style.secondaryText.color, lineWidth: 1)
            }
        }
        .frame(width: 28, height: 28)
        .accessibilityHidden(true)
    }
}
