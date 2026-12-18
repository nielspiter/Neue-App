import SwiftUI
import PhotoCore

/// Durchgang (Fassung 2, Platz 1 c1 + Astra-Übernahmen): Monat als Kopf, „noch 112 von 128 · 16 gesehen“ mit feinem
/// Fortschritt, großes Bild mit Chips (Datum · MB, Grund), Pillen „← Weg“ / „Behalten →“, darunter der Weg-Stapel
/// „vorgemerkt – noch nichts gelöscht“. Zuerst Abgelaufenes, dann Serien, dann der Rest. Gelöscht wird gesammelt.
struct PassView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    let onClose: () -> Void
    @State private var drag: CGSize = .zero
    @State private var history: [(String, Bool)] = []
    @State private var busy = false

    private var report: LibraryReport? { store.report }
    private var all: [LibItem] { report?.passOrder ?? [] }
    private var queue: [LibItem] {
        all.filter { !store.passKept.contains($0.id) && !store.passTrash.contains($0.id) }
    }
    private var trashItems: [LibItem] {
        let ids = Set(store.passTrash)
        return all.filter { ids.contains($0.id) }
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            if let current = queue.first {
                card(current)
                    .padding(.horizontal, LStyle.gutter)
                    .padding(.top, 10)
                buttons(current)
                    .padding(.horizontal, LStyle.gutter)
                    .padding(.top, 10)
            } else {
                done
            }
            Spacer(minLength: 0)
            trashBar
        }
        .lichtBackground()
        .lichtSheets(active: true)
    }

    private var header: some View {
        let seen = all.count - queue.count
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center) {
                Text(Fmt.month(.now)).lFont(.head(28)).foregroundStyle(LStyle.fg)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if !history.isEmpty {
                    Button(T("pass.undo")) { undo() }
                        .textRole(.bodyStrong)
                        .foregroundStyle(LStyle.ac)
                        .buttonStyle(.plain)
                }
                Button(action: onClose) {
                    Image(systemName: "xmark").font(.system(size: 15, weight: .semibold)).foregroundStyle(LStyle.fg)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel(T("action.close"))
            }
            HStack {
                Text(T("pass.progress", queue.count, all.count)).textRole(.note).foregroundStyle(LStyle.mute)
                Spacer()
                Text(T("pass.seen", seen)).textRole(.note).foregroundStyle(LStyle.mute)
            }
            .accessibilityElement(children: .combine)
            LengthBar(fraction: all.isEmpty ? 1 : Double(seen) / Double(all.count), color: LStyle.ac, height: 4)
        }
        .padding(.horizontal, LStyle.gutter)
        .padding(.top, 8)
    }

    private func hint(_ item: LibItem) -> (chip: String?, reason: String) {
        guard let found = report?.passReason(for: item.id) else {
            let day = item.date.map(Fmt.dayMonth) ?? ""
            return (nil, T("pass.reason.none", day, Fmt.bytes(item.bytes)))
        }
        switch found {
        case .expired(let shot):
            return (shot.stampText, T("pass.reason.expired", shot.displayTitle, Fmt.bytes(item.bytes), shot.reasonText))
        case .series:
            return (T("pass.chip.series"), T("pass.reason.series", Fmt.bytes(item.bytes)))
        case .duplicate:
            return (T("reason.duplicate"), T("pass.reason.duplicate", Fmt.bytes(item.bytes)))
        }
    }

    /// Weißer Chip auf dem Bild („16.11. · 4 MB“, „Teil einer Serie“).
    private func photoChip(_ text: String) -> some View {
        Text(text)
            .lFont(.mono(13, .semibold))
            .lineLimit(1)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .foregroundStyle(Color(white: 0.04))
            .background(Capsule().fill(Color.white.opacity(0.92)))
    }

    private func card(_ item: LibItem) -> some View {
        let h = hint(item)
        return VStack(alignment: .leading, spacing: 8) {
            AssetThumb(item: item, contentMode: .fill)
                .frame(maxWidth: .infinity)
                .frame(height: 400)
                .background(LStyle.tint)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .overlay(alignment: .bottom) {
                    HStack(spacing: 8) {
                        photoChip([item.date.map(Fmt.dayMonth), Fmt.bytes(item.bytes)].compactMap { $0 }.joined(separator: " · "))
                        Spacer(minLength: 4)
                        if let chip = h.chip { photoChip(chip) }
                    }
                    .padding(14)
                }
                .overlay(alignment: .topLeading) {
                    if drag.width < -40 { Stamp(text: T("pass.away"), size: 16).padding(16) }
                }
                .overlay(alignment: .topTrailing) {
                    if drag.width > 40 { photoChip(T("pass.keep")).padding(16) }
                }
                .offset(x: drag.width)
                .rotationEffect(.degrees(Double(drag.width / 40)))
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
                .accessibilityLabel(h.reason)
                .accessibilityAction(named: Text(T("pass.away"))) { decide(item, keep: false) }
                .accessibilityAction(named: Text(T("pass.keep"))) { decide(item, keep: true) }
            Text(h.reason).textRole(.note).foregroundStyle(LStyle.mute).lineLimit(2)
        }
    }

    private func buttons(_ item: LibItem) -> some View {
        HStack(spacing: 8) {
            Button { decide(item, keep: false) } label: {
                Text(T("pass.away.button")).frame(maxWidth: .infinity)
            }
            .buttonStyle(LButtonStyle(kind: .outline))
            Button { decide(item, keep: true) } label: {
                Text(T("pass.keep.button")).frame(maxWidth: .infinity)
            }
            .buttonStyle(LButtonStyle(kind: .black))
        }
    }

    private var done: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("pass.done.title")).lFont(.head(26)).foregroundStyle(LStyle.fg)
            Text(trashItems.isEmpty ? T("pass.done.nothing") : T("pass.done.body")).textRole(.body).foregroundStyle(LStyle.mute)
        }
        .padding(LStyle.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Weg-Stapel: vorgemerkt, noch nichts gelöscht; Löschen erst auf Knopfdruck (eine iOS-Rückfrage).
    private var trashBar: some View {
        let bytes = trashItems.reduce(0) { $0 + $1.bytes }
        return VStack(spacing: 0) {
            ThinRule()
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("pass.stack", trashItems.count, Fmt.bytes(bytes))).textRole(.bodyStrong).foregroundStyle(LStyle.fg)
                        .lineLimit(1).minimumScaleFactor(0.8)
                    Text(T("pass.marked")).textRole(.note).foregroundStyle(LStyle.mute)
                }
                Spacer(minLength: 8)
                Button(T("action.delete")) {
                    busy = true
                    Task {
                        let ok = await deleteItems(trashItems, area: nil, store: store, core: core)
                        if ok { history = [] }
                        busy = false
                    }
                }
                .buttonStyle(LButtonStyle(kind: .red))
                .disabled(trashItems.isEmpty || busy)
                .opacity(trashItems.isEmpty ? 0.4 : 1)
            }
            .padding(.horizontal, LStyle.gutter)
            .padding(.vertical, 12)
        }
        .background(LStyle.card)
    }

    private func decide(_ item: LibItem, keep: Bool) {
        withAnimation(.easeOut(duration: 0.2)) {
            if keep { store.passKept.insert(item.id) } else { store.passTrash.append(item.id) }
            history.append((item.id, keep))
        }
    }

    private func undo() {
        guard let last = history.popLast() else { return }
        if last.1 { store.passKept.remove(last.0) } else { store.passTrash.removeAll { $0 == last.0 } }
    }
}
