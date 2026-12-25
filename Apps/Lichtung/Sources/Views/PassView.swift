import SwiftUI
import PhotoCore

/// Durchgang: Jedes Bild ist ein Beleg mit Abrisskante, darunter Tag, Punktlinie und Größe. Zwei gleich große Knöpfe, darunter der
/// Weg-Stapel mit Summe und Löschknopf. Ist der Monat durch, steht der ganze Auszug da. Zuerst Abgelaufenes, dann Serien, dann der Rest. Gelöscht wird gesammelt.
struct PassView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    let onClose: () -> Void
    @State private var drag: CGSize = .zero
    @State private var busy = false
    @State private var viewing: LibItem?
    // Einmal je Bericht und Monat berechnet, nicht bei jeder Bewegung des Fingers.
    @State private var all: [LibItem] = []
    @State private var hints: [String: PassHint] = [:]
    @State private var months: [Date] = []
    @State private var byID: [String: LibItem] = [:]

    private var month: Date { store.report?.passMonth ?? PassMonth.preset(now: .now) }
    private var queue: [LibItem] {
        let marked = store.choices.trashIDs, kept = store.choices.kept
        return all.filter { !kept.contains($0.id) && !marked.contains($0.id) }
    }
    /// Der Weg-Stapel gilt über alle Monate, damit nichts Vorgemerktes unbemerkt verschwindet.
    private var trashItems: [LibItem] { store.trashItems(byID) }

    var body: some View {
        Group {
            if !store.hasAccess {
                AccessView(onClose: onClose)
            } else if store.report == nil {
                // Während der ersten Durchsicht gibt es noch nichts zu wischen (Nachprüfung 22.12.2026, Fehler 4.5).
                StatementPage(title: T("tab.pass"), trailing: AnyView(closeButton), allowsBack: false) { ScanningBlock() }
            } else {
                pass
            }
        }
        .lichtSheets(active: true)
        .mediaViewer($viewing)
        .onAppear(perform: rebuild)
        .task { await store.showWipeForPhoto() }
        .onChange(of: store.reportVersion) { _, _ in rebuild() }
        // Nach jeder Entscheidung stimmen auch die Hinweise wieder: „ein besseres Bild bleibt“ steht nur da, wenn es noch so ist.
        .onChange(of: store.choices) { _, _ in hints = store.report?.passHints() ?? [:] }
    }

    @ViewBuilder private var pass: some View {
        let queue = self.queue, trash = trashItems
        if let current = queue.first {
            VStack(spacing: 0) {
                header(queue)
                slip(current).padding(.top, 12)
                VStack(spacing: 14) {
                    buttons(current)
                    if !trash.isEmpty {
                        DashRule()
                        SumFoot(value: Fmt.size(trash), title: T("pass.marked", trash.count)) { deleteButton(trash, kind: .outline) }
                    }
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.horizontal, LStyle.gutter)
                .padding(.top, 14)
                .padding(.bottom, 10)
            }
            .background(LStyle.bg.ignoresSafeArea())
        } else {
            finished(trash)
        }
    }

    /// Monat durch: der Auszug des Monats mit allem, was vorgemerkt ist, und einem Knopf.
    private func finished(_ trash: [LibItem]) -> some View {
        let marked = store.choices.trashIDs
        let away = all.filter { marked.contains($0.id) }.count
        return VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    titleRow
                    if all.isEmpty {
                        Text(T("pass.none.title")).textRole(.bodyStrong).foregroundStyle(LStyle.fg).padding(.top, 14)
                        Text(T("pass.none.body")).textRole(.body).foregroundStyle(LStyle.sub).fixedSize(horizontal: false, vertical: true)
                    } else {
                        Text(T("pass.done.title")).textRole(.body).foregroundStyle(LStyle.sub)
                    }
                    if !all.isEmpty || !trash.isEmpty {
                        Saldo(number: trash.isEmpty ? ByteFormat.zero() : Fmt.bytes(ByteSum(trash).bytes), circa: ByteSum(trash).isEstimate)
                            .padding(.top, 14)
                        Text(T(trash.isEmpty ? "pass.done.nothing" : "pass.marked.note")).textRole(.body).foregroundStyle(LStyle.sub).padding(.top, 8)
                    }
                    if !all.isEmpty { counts(away: away) }
                    if !trash.isEmpty { pile(trash) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, LStyle.gutter)
                .padding(.top, LStyle.titleTop)
                .padding(.bottom, 24)
            }
            .background(LStyle.card.ignoresSafeArea(edges: .top))
            .overlay(alignment: .top) { Color.clear.frame(height: 1).background(LStyle.card, ignoresSafeAreaEdges: .top) }
            TearEdge()
            StatementFoot(foot: AnyView(finish(trash)))
        }
        .background(LStyle.bg.ignoresSafeArea())
    }

    private func counts(away: Int) -> some View {
        VStack(spacing: 0) {
            DashRule().padding(.bottom, 6)
            LedgerRow(title: T("pass.seen"), value: Fmt.number(all.count))
            LedgerRow(title: T("pass.keep"), value: Fmt.number(all.count - away))
            LedgerRow(title: T("pass.away"), value: Fmt.number(away))
        }
        .padding(.top, 18)
    }

    /// Alles Vorgemerkte noch einmal im Bild, bevor es weg ist.
    private func pile(_ trash: [LibItem]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            DashRule().padding(.top, 6).padding(.bottom, 14)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 58), spacing: 6)], spacing: 6) {
                ForEach(trash) { item in
                    AssetThumb(item: item).frame(height: 64).lEdge(radius: LStyle.thumbRadius)
                        .contentShape(Rectangle())
                        .onTapGesture { viewing = item }
                        .onLongPressGesture(minimumDuration: 0.35) { viewing = item }
                }
            }
            AfterNote()
        }
    }

    /// Ist etwas vorgemerkt, löscht der eine Knopf, sonst führt er zurück.
    private func finish(_ trash: [LibItem]) -> some View {
        Button { if trash.isEmpty { onClose() } else { deleteStack(trash) } } label: {
            Text(trash.isEmpty ? T("balance.done") : T("delete.n", Fmt.number(trash.count))).lineLimit(1).frame(maxWidth: .infinity)
        }
        .buttonStyle(LButtonStyle())
        .disabled(busy)
        .accessibilityIdentifier(trash.isEmpty ? "pass.done" : "pass.delete")
    }

    private func deleteButton(_ trash: [LibItem], kind: LButtonStyle.Kind) -> some View {
        Button { deleteStack(trash) } label: { Text(T("delete.n", Fmt.number(trash.count))).lineLimit(1) }
            .buttonStyle(LButtonStyle(kind: kind))
            .disabled(busy)
            .accessibilityIdentifier("pass.delete")
    }

    private func deleteStack(_ trash: [LibItem]) {
        guard !busy else { return }
        busy = true
        Task {
            _ = await deleteItems(trash, area: nil, store: store, core: core)
            busy = false
        }
    }

    private var closeButton: some View { CloseCross(action: onClose).accessibilityIdentifier("pass.close") }

    private func rebuild() {
        guard let report = store.report else { return }
        hints = report.passHints()
        all = report.passOrder(hints: hints)
        months = report.months()
        if !months.contains(report.passMonth) { months = ([report.passMonth] + months).sorted(by: >) }
        byID = Dictionary(report.items.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
    }

    /// Monat zum Wählen, Zurücknehmen, Schließen.
    private var titleRow: some View {
        HStack(alignment: .center, spacing: 0) {
            Menu {
                ForEach(months, id: \.self) { m in
                    Button { choose(m) } label: {
                        if m == month { Label(Fmt.monthYear(m), systemImage: "checkmark") } else { Text(Fmt.monthYear(m)) }
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(Fmt.month(month)).lFont(.head(28)).foregroundStyle(LStyle.fg).lineLimit(1).minimumScaleFactor(0.7)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    Image(systemName: "chevron.down").font(.system(size: 14, weight: .semibold)).foregroundStyle(LStyle.sub)
                }
            }
            .accessibilityLabel(T("pass.month", Fmt.monthYear(month)))
            .accessibilityIdentifier("pass.month")
            Spacer()
            if !store.passHistory.isEmpty {
                Button { store.undoPass() } label: {
                    Image(systemName: "arrow.uturn.backward").font(.system(size: 17, weight: .semibold)).foregroundStyle(LStyle.fg)
                        .frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("pass.undo"))
            }
            closeButton
        }
        .frame(minHeight: 44)
    }

    private func header(_ queue: [LibItem]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            titleRow
            LengthBar(fraction: all.isEmpty ? 1 : Double(all.count - queue.count) / Double(all.count), color: LStyle.ac, height: 4).padding(.top, 4)
            Text(T("pass.progress", queue.count, all.count)).textRole(.note).foregroundStyle(LStyle.mute).padding(.top, 6)
        }
        .padding(.horizontal, LStyle.gutter)
        .padding(.top, LStyle.titleTop)
    }

    /// Der Grund für einen Vorschlag und Besonderheiten; nil, wenn es nichts zu sagen gibt.
    private func reason(_ item: LibItem) -> String? {
        var parts: [String] = []
        switch hints[item.id] {
        case .expired(let shot)?: parts.append(shot.reasonText)
        case .series?: parts.append(T("pass.hint.series"))
        case .duplicate?: parts.append(T("pass.hint.duplicate"))
        case nil: break
        }
        if item.isFavorite { parts.append(T("reason.favorite")) }
        if item.isBurst { parts.append(T("pass.burst")) }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    private func spoken(_ item: LibItem) -> String {
        [item.date.map(Fmt.dayMonthLong), Fmt.size(store.sized(item)), reason(item)].compactMap { $0 }.joined(separator: " · ")
    }

    /// Ein Bild als Beleg: Foto, Posten, Abrisskante. Beim Wischen bewegt sich der ganze Zettel.
    private func slip(_ item: LibItem) -> some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                AssetThumb(item: item, contentMode: .fill)
                    .frame(maxWidth: .infinity, minHeight: 140, maxHeight: .infinity)
                    .background(LStyle.tint)
                    .lEdge(radius: 5)
                    .overlay {
                        if item.isVideo {
                            Image(systemName: "play.fill").font(.system(size: 22)).foregroundStyle(.white)
                                .frame(width: 56, height: 56).background(Circle().fill(Color.black.opacity(0.45)))
                                .allowsHitTesting(false)
                        }
                    }
                // Ohne Grund bleibt die Zeile leer stehen, damit das Bild beim Weiterwischen nicht springt.
                LedgerRow(title: item.date.map(Fmt.dayMonthLong) ?? T("balance.line.photos"), value: Fmt.size(store.sized(item)),
                          note: reason(item) ?? " ", strong: true, minHeight: 0)
                    .padding(.horizontal, 4)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 10)
            .padding(.top, 10)
            .background(UnevenRoundedRectangle(topLeadingRadius: 10, topTrailingRadius: 10, style: .continuous).fill(LStyle.card))
            TearEdge()
        }
        .overlay(alignment: .topTrailing) { if drag.width < -40 { swipeMark(T("pass.away")) } }
        .overlay(alignment: .topLeading) { if drag.width > 40 { swipeMark(T("pass.keep")) } }
        .offset(x: drag.width)
        .rotationEffect(.degrees(Double(drag.width / 40)))
        .contentShape(Rectangle())
        .onTapGesture { viewing = item }
        .onLongPressGesture(minimumDuration: 0.35) { viewing = item }
        .gesture(
            DragGesture()
                .onChanged { drag = $0.translation }
                .onEnded { value in
                    if value.translation.width < -100 { decide(item, keep: false) }
                    else if value.translation.width > 100 { decide(item, keep: true) }
                    withAnimation(.spring(response: 0.3)) { drag = .zero }
                }
        )
        .accessibilityElement()
        .accessibilityLabel(spoken(item))
        .accessibilityAddTraits(.isImage)
        .accessibilityAction(named: Text(T("viewer.open"))) { viewing = item }
        .accessibilityAction(named: Text(T("pass.away"))) { decide(item, keep: false) }
        .accessibilityAction(named: Text(T("pass.keep"))) { decide(item, keep: true) }
        .padding(.horizontal, LStyle.gutter)
    }

    private func swipeMark(_ text: String) -> some View {
        Text(text).lFont(.mono(16, .semibold)).foregroundStyle(LStyle.fg)
            .padding(.horizontal, 12).padding(.vertical, 6)
            .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(LStyle.card))
            .padding(22)
    }

    private func buttons(_ item: LibItem) -> some View {
        HStack(spacing: 10) {
            Button { decide(item, keep: false) } label: { Text(T("pass.away")).lineLimit(1).frame(maxWidth: .infinity) }
                .buttonStyle(LButtonStyle(kind: .outline))
            Button { decide(item, keep: true) } label: { Text(T("pass.keep")).lineLimit(1).frame(maxWidth: .infinity) }
                .buttonStyle(LButtonStyle())
        }
    }

    private func choose(_ month: Date) { store.choosePassMonth(month) }

    private func decide(_ item: LibItem, keep: Bool) {
        withAnimation(.easeOut(duration: 0.2)) { store.decideInPass(item.id, keep: keep) }
    }
}
