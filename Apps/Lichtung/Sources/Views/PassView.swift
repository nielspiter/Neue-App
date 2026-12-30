import SwiftUI
import PhotoCore

/// Durchgang: ein Monat, ein Bild nach dem anderen, zwei gleich breite Knöpfe. Oben steht für jedes Bild ein Strich: schwarz bleibt,
/// rot geht, kurz und grau ist offen. Zuerst Abgelaufenes, dann Serien, dann der Rest. Gelöscht wird gesammelt am Ende.
struct PassView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onClose: () -> Void
    @State private var drag: CGSize = .zero
    @State private var viewing: LibItem?
    @State private var showsStack = false
    // Einmal je Bericht und Monat berechnet, nicht bei jeder Bewegung des Fingers.
    @State private var all: [LibItem] = []
    /// Der Monat, zu dem `all` gehört: Solange er offen ist, bleibt die Reihenfolge stehen.
    @State private var shownMonth: Date?
    @State private var hints: [String: PassHint] = [:]
    @State private var months: [Date] = []
    /// Je Monat: wie viele noch offen sind.
    @State private var openCounts: [Date: Int] = [:]

    private var month: Date { store.report?.passMonth ?? PassMonth.preset(now: LichtClock.now) }

    var body: some View {
        Group {
            if !store.hasAccess {
                AccessView(onClose: onClose)
            } else if store.report == nil {
                // Während der ersten Durchsicht gibt es noch nichts zu wischen (Nachprüfung 22.12.2026, Fehler 4.5).
                LPage(title: T("tab.pass"), trailing: AnyView(closeButton)) { ScanningBlock() }
            } else if showsStack {
                MarkedView(onBack: { showsStack = false })
            } else {
                pass
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .lichtSheets(active: true)
        .onAppear(perform: rebuild)
        .onceShown(if: ScreenshotSupport.asksWipe) { store.showWipeForPhoto() }
        .shotReady(.page("pass"))
        .shotCurtain()
        .onChange(of: store.reportVersion) { _, _ in rebuild() }
        // Nach jeder Entscheidung stimmen auch die Hinweise wieder: „ein besseres Bild bleibt“ steht nur da, wenn es noch so ist.
        .onChange(of: store.choices) { _, _ in
            hints = store.report?.passHints() ?? [:]
            countOpen()
        }
    }

    /// Der Weg-Stapel gilt über alle Monate, damit nichts Vorgemerktes unbemerkt verschwindet.
    @ViewBuilder private var pass: some View {
        let marked = store.choices.trashIDs, kept = store.choices.kept
        let queue = all.filter { !kept.contains($0.id) && !marked.contains($0.id) }
        let marks: [PassMark] = all.map { marked.contains($0.id) ? .goes : (kept.contains($0.id) ? .stays : .open) }
        if let current = queue.first {
            open(current, left: queue.count, marks: marks, stack: store.trashItems()).mediaViewer($viewing)
        } else {
            finished(marks, stack: store.trashItems()).mediaViewer($viewing, onKeep: { store.rescue($0.id) })
        }
    }

    // MARK: Ein Bild

    private func open(_ item: LibItem, left: Int, marks: [PassMark], stack: [LibItem]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            titleRow.frame(minHeight: LStyle.headHeight(large: typeSize.isAccessibilitySize))
            StrokeBar(marks: marks).padding(.top, 4)
            Text(T("pass.progress", left, all.count)).lFont(.small).foregroundStyle(LStyle.mute).padding(.top, 6)
            photo(item).padding(.top, 10)
            VStack(spacing: 0) {
                buttons(item)
                if !stack.isEmpty {
                    ThinRule().padding(.top, 12)
                    MarkedRow(items: stack) { showsStack = true }.padding(.top, 2)
                }
            }
            .padding(.top, 12)
        }
        .padding(.horizontal, LStyle.gutter)
        .padding(.bottom, 6)
        .background(LStyle.bg.ignoresSafeArea())
    }

    /// Foto mit Tag und Größe darunter. Beim Wischen bewegt sich alles zusammen.
    private func photo(_ item: LibItem) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Tile(item: item, radius: LStyle.photoRadius)
                .frame(maxWidth: .infinity, minHeight: 110, maxHeight: .infinity)
                .overlay {
                    if item.isVideo {
                        Image(systemName: "play.fill").font(.system(size: 22)).foregroundStyle(.white)
                            .frame(width: 56, height: 56).background(Circle().fill(Color.black.opacity(0.45)))
                    }
                }
                .overlay(alignment: .topLeading) { if drag.width > 40 { Sign(kind: .stays, size: 56).padding(18) } }
                .overlay(alignment: .topTrailing) { if drag.width < -40 { Sign(kind: .goes, size: 56).padding(18) } }
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(item.date.map { Fmt.weekday($0) } ?? T("old.item")).lFont(.strong).foregroundStyle(LStyle.fg)
                Spacer(minLength: 0)
                Text(Fmt.size(store.sized(item))).lFont(.body).foregroundStyle(LStyle.mute)
            }
            .lineLimit(1).minimumScaleFactor(0.6)
            .padding(.top, 10)
            // Ohne Grund bleibt die Zeile leer stehen, damit das Bild beim Weiterwischen nicht springt.
            Text(reason(item) ?? " ").lFont(.small).foregroundStyle(LStyle.mute).lineLimit(typeSize.isAccessibilitySize ? 2 : 1).minimumScaleFactor(0.7)
                .padding(.top, 1)
        }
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
                    withAnimation(reduceMotion ? nil : .spring(response: 0.3)) { drag = .zero }
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([item.date.map { Fmt.weekday($0) }, Fmt.size(store.sized(item)), reason(item)].compactMap { $0 }.joined(separator: ", "))
        .accessibilityAddTraits(.isImage)
        .accessibilityAction(named: Text(T("viewer.open"))) { viewing = item }
        .accessibilityAction(named: Text(T("pass.away"))) { decide(item, keep: false) }
        .accessibilityAction(named: Text(T("pass.keep"))) { decide(item, keep: true) }
    }

    /// Dieselben Farben und Zeichen wie auf den Bildern: Rot mit Papierkorb geht, Schwarz mit Haken bleibt.
    private func buttons(_ item: LibItem) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 10))
        return layout {
            Button { decide(item, keep: false) } label: { label("trash", T("pass.away")) }
                .buttonStyle(LButtonStyle(kind: .danger))
                .accessibilityIdentifier("pass.away")
            Button { decide(item, keep: true) } label: { label("checkmark", T("pass.keep")) }
                .buttonStyle(LButtonStyle(kind: .stay))
                .accessibilityIdentifier("pass.keep")
        }
    }

    private func label(_ symbol: String, _ title: String) -> some View {
        HStack(spacing: 9) {
            Image(systemName: symbol).accessibilityHidden(true)
            Text(title).lineLimit(1)
        }
        .frame(maxWidth: .infinity)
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
        return parts.isEmpty ? nil : parts.joined(separator: ", ")
    }

    private func decide(_ item: LibItem, keep: Bool) {
        withAnimation(.easeOut(duration: 0.2)) { store.decideInPass(item.id, keep: keep) }
    }

    // MARK: Monat durch

    /// Was geht und was bleibt, dann alles Vorgemerkte noch einmal im Bild, bevor es weg ist.
    private func finished(_ marks: [PassMark], stack: [LibItem]) -> some View {
        let away = marks.filter { $0 == .goes }.count
        let foot: AnyView = stack.isEmpty ? AnyView(
            Button(action: onClose) { Text(T("balance.done")).frame(maxWidth: .infinity) }
                .buttonStyle(LButtonStyle())
                .accessibilityIdentifier("pass.done")
        ) : AnyView(StackButton(items: stack))
        return LPage(title: "", head: .bare, trailing: AnyView(titleRow), foot: foot, footRolls: false) {
            if all.isEmpty {
                Text(T("pass.none.title")).lFont(.strong).foregroundStyle(LStyle.fg).padding(.top, 14)
                Text(T("pass.none.body")).lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
            } else {
                StrokeBar(marks: marks).padding(.top, 4)
                legend(away: away, stays: marks.count - away).padding(.top, 12)
            }
            if !all.isEmpty || !stack.isEmpty {
                let sum = ByteSum(stack)
                BigNumber(bytes: sum.bytes, isEstimate: sum.isEstimate).padding(.top, 14)
                Text(T(stack.isEmpty ? "pass.done.nothing" : "pass.marked.note")).lFont(.body).foregroundStyle(LStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !stack.isEmpty {
                MarkedGrid(items: stack, viewing: $viewing).padding(.top, 20)
                AfterNote()
            }
        }
    }

    private func legend(away: Int, stays: Int) -> some View {
        let goes = StrokeLegend.Part(kind: .goes, text: TCount("pass.go", away))
        let keeps = StrokeLegend.Part(kind: .stays, text: TCount("pass.stay", stays))
        return StrokeLegend(parts: [goes, keeps])
    }

    // MARK: Kopf

    private var closeButton: some View {
        RoundButton(symbol: "xmark", label: T("action.close"), action: onClose).accessibilityIdentifier("pass.close")
    }

    private func rebuild() {
        guard let report = store.report else { return }
        hints = report.passHints()
        let fresh = report.passOrder(hints: hints)
        all = shownMonth == report.passMonth ? LibraryReport.steady(all, fresh: fresh) : fresh
        shownMonth = report.passMonth
        months = report.months()
        if !months.contains(report.passMonth) { months = ([report.passMonth] + months).sorted(by: >) }
        countOpen()
    }

    private func countOpen() {
        let decided = store.choices.kept.union(store.choices.trashIDs)
        openCounts = store.report?.openByMonth(decided: decided) ?? [:]
    }

    /// „März 2026, 12 offen“ oder „März 2026, erledigt“ mit Haken.
    @ViewBuilder private func monthChoice(_ m: Date) -> some View {
        let left = openCounts[m]
        let state = left.map { $0 > 0 ? T("pass.month.open", $0) : T("pass.month.done") }
        let title = [Fmt.monthYear(m), state].compactMap { $0 }.joined(separator: ", ")
        if left == 0 {
            Label(title, systemImage: "checkmark.circle.fill")
        } else if m == month {
            Label(title, systemImage: "checkmark")
        } else {
            Text(title)
        }
    }

    /// Monat zum Wählen, Zurücknehmen, Schließen.
    private var titleRow: some View {
        HStack(spacing: 10) {
            Menu {
                ForEach(months, id: \.self) { m in
                    Button { store.choosePassMonth(m) } label: { monthChoice(m) }
                }
            } label: {
                HStack(spacing: 8) {
                    Text(Fmt.month(month)).lFont(.title).lineLimit(1).minimumScaleFactor(0.5)
                    Image(systemName: "chevron.down").font(.system(size: 15, weight: .semibold))
                }
                .foregroundStyle(LStyle.fg)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .accessibilityLabel(T("pass.month", Fmt.monthYear(month)))
            .accessibilityIdentifier("pass.month")
            Spacer(minLength: 0)
            if !store.passHistory.isEmpty {
                RoundButton(symbol: "arrow.uturn.backward", label: T("series.undo")) { store.undoPass() }
                    .accessibilityIdentifier("pass.undo")
            }
            closeButton
        }
    }
}
