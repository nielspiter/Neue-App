import SwiftUI
import PhotoCore

/// Durchgang (Lichtung-D3): Monat wählbar, das Bild füllt die Karte, eine Unterzeile, zwei gleich große Knöpfe,
/// darunter der Weg-Stapel als Textzeile. Zuerst Abgelaufenes, dann Serien, dann der Rest. Gelöscht wird gesammelt.
struct PassView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    let onClose: () -> Void
    @State private var drag: CGSize = .zero
    /// Stand vor jeder Entscheidung, zum Zurücknehmen.
    @State private var history: [Choices] = []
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
        let queue = self.queue
        VStack(spacing: 0) {
            header(queue)
            if let current = queue.first {
                card(current)
                    .padding(.horizontal, LStyle.gutter)
                    .padding(.top, 14)
                buttons(current)
                    .padding(.horizontal, LStyle.gutter)
                    .padding(.top, 14)
            } else {
                done
                Spacer(minLength: 0)
            }
            trashLine
        }
        .lichtBackground()
        .lichtSheets(active: true)
        .mediaViewer($viewing)
        .onAppear(perform: rebuild)
        .task { await store.showWipeForPhoto() }
        .onChange(of: store.reportVersion) { _, _ in rebuild() }
        // Nach jeder Entscheidung stimmen auch die Hinweise wieder: „ein besseres Bild bleibt“ steht nur da, wenn es noch so ist.
        .onChange(of: store.choices) { _, _ in hints = store.report?.passHints() ?? [:] }
    }

    private func rebuild() {
        guard let report = store.report else { return }
        hints = report.passHints()
        all = report.passOrder(hints: hints)
        months = report.months()
        if !months.contains(report.passMonth) { months = ([report.passMonth] + months).sorted(by: >) }
        byID = Dictionary(report.items.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
    }

    private func header(_ queue: [LibItem]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center) {
                Menu {
                    ForEach(months, id: \.self) { m in
                        Button { choose(m) } label: {
                            if m == month { Label(Fmt.monthYear(m), systemImage: "checkmark") } else { Text(Fmt.monthYear(m)) }
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(Fmt.month(month)).lFont(.head(28)).foregroundStyle(LStyle.fg)
                        Image(systemName: "chevron.down").font(.system(size: 14, weight: .semibold)).foregroundStyle(LStyle.sub)
                    }
                }
                .accessibilityLabel(T("pass.month", Fmt.monthYear(month)))
                .accessibilityIdentifier("pass.month")
                Spacer()
                if !history.isEmpty {
                    Button { undo() } label: {
                        Image(systemName: "arrow.uturn.backward").font(.system(size: 16, weight: .semibold)).foregroundStyle(LStyle.fg)
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel(T("pass.undo"))
                }
                Button(action: onClose) {
                    Image(systemName: "xmark").font(.system(size: 16, weight: .semibold)).foregroundStyle(LStyle.fg)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel(T("action.close"))
            }
            Text(T("pass.progress", queue.count, all.count)).font(.system(.subheadline)).foregroundStyle(LStyle.sub)
            LengthBar(fraction: all.isEmpty ? 1 : Double(all.count - queue.count) / Double(all.count), color: LStyle.ac, height: 4)
        }
        .padding(.horizontal, LStyle.gutter)
        .padding(.top, 8)
    }

    /// Eine Zeile unter dem Bild: Datum, Größe und der Grund, falls es einen gibt.
    private func line(_ item: LibItem) -> String {
        var parts = [item.date.map(Fmt.dayMonth), Fmt.size(store.sized(item))].compactMap { $0 }
        if item.isFavorite { parts.append(T("reason.favorite")) }
        switch hints[item.id] {
        case .expired(let shot)?: parts.append(shot.reasonText)
        case .series?: parts.append(T("pass.hint.series"))
        case .duplicate?: parts.append(T("pass.hint.duplicate"))
        case nil: break
        }
        return parts.joined(separator: " · ")
    }

    private func card(_ item: LibItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            AssetThumb(item: item, contentMode: .fill)
                .frame(maxWidth: .infinity, minHeight: 180, maxHeight: .infinity)
                .background(LStyle.tint)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay {
                    if item.isVideo {
                        Image(systemName: "play.fill").font(.system(size: 22)).foregroundStyle(.white)
                            .frame(width: 56, height: 56).background(Circle().fill(Color.black.opacity(0.45)))
                            .allowsHitTesting(false)
                    }
                }
                .overlay(alignment: .topTrailing) { if drag.width < -40 { swipeMark(T("pass.away")) } }
                .overlay(alignment: .topLeading) { if drag.width > 40 { swipeMark(T("pass.keep")) } }
                .offset(x: drag.width)
                .rotationEffect(.degrees(Double(drag.width / 40)))
                .contentShape(Rectangle())
                .onTapGesture { viewing = item }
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
                .accessibilityLabel(line(item))
                .accessibilityAddTraits(.isImage)
                .accessibilityAction(named: Text(T("viewer.open"))) { viewing = item }
                .accessibilityAction(named: Text(T("pass.away"))) { decide(item, keep: false) }
                .accessibilityAction(named: Text(T("pass.keep"))) { decide(item, keep: true) }
            Text(line(item)).font(.system(.subheadline)).foregroundStyle(LStyle.sub).lineLimit(2)
                .accessibilityHidden(true)
        }
    }

    private func swipeMark(_ text: String) -> some View {
        Text(text).lFont(.mono(16, .semibold)).foregroundStyle(Color(white: 0.04))
            .padding(.horizontal, 12).padding(.vertical, 6)
            .background(Capsule().fill(Color.white.opacity(0.92)))
            .padding(16)
    }

    private func buttons(_ item: LibItem) -> some View {
        HStack(spacing: 10) {
            Button { decide(item, keep: false) } label: { Text(T("pass.away")).frame(maxWidth: .infinity) }
                .buttonStyle(LButtonStyle(kind: .outline))
            Button { decide(item, keep: true) } label: { Text(T("pass.keep")).frame(maxWidth: .infinity) }
                .buttonStyle(LButtonStyle())
        }
    }

    private var done: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T(all.isEmpty ? "pass.none.title" : "pass.done.title")).lFont(.head(26)).foregroundStyle(LStyle.fg)
            Text(T(all.isEmpty ? "pass.none.body" : (trashItems.isEmpty ? "pass.done.nothing" : "pass.done.body")))
                .textRole(.body).foregroundStyle(LStyle.mute)
        }
        .padding(LStyle.gutter)
        .padding(.top, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Weg-Stapel: vorgemerkt, noch nichts gelöscht; gelöscht wird erst nach Tipp und iOS-Rückfrage.
    @ViewBuilder private var trashLine: some View {
        let trash = trashItems
        if !trash.isEmpty {
            HStack(spacing: 10) {
                Text(T("pass.stackLine", trash.count, Fmt.size(trash)))
                    .font(.system(.subheadline)).foregroundStyle(LStyle.sub)
                Spacer(minLength: 8)
                Button {
                    busy = true
                    Task {
                        let ok = await deleteItems(trash, area: nil, store: store, core: core)
                        if ok { history = [] }
                        busy = false
                    }
                } label: {
                    Text(T("action.delete")).font(.system(.subheadline, weight: .semibold)).foregroundStyle(LStyle.ac)
                        .frame(minHeight: 44).contentShape(Rectangle())
                }
                .disabled(busy)
                .accessibilityIdentifier("pass.delete")
            }
            .monospacedDigit()
            .padding(.horizontal, LStyle.gutter)
            .padding(.vertical, 6)
        } else {
            Color.clear.frame(height: 12)
        }
    }

    private func choose(_ month: Date) {
        history = []
        store.choosePassMonth(month)
    }

    private func decide(_ item: LibItem, keep: Bool) {
        withAnimation(.easeOut(duration: 0.2)) {
            history.append(store.choices)
            if keep { store.keep(item.id) } else { store.mark(item.id) }
        }
    }

    private func undo() {
        guard let last = history.popLast() else { return }
        store.restore(last)
    }
}
