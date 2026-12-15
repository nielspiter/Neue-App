import SwiftUI
import PhotoCore

/// Durchgang (Entwurf 2 „Monat mit Ablaufband und Wischfeldern“): Bilder des laufenden Monats, zuerst Abgelaufenes,
/// dann Serien, dann der Rest. Wischen nach links = weg, nach rechts = behalten. Gelöscht wird gesammelt am Ende.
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
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(T("pass.kicker")).lFont(.label).foregroundStyle(LStyle.mute)
                Spacer()
                if !history.isEmpty {
                    Button(T("pass.undo")) { undo() }
                        .textRole(.note)
                        .foregroundStyle(LStyle.fg)
                }
                Button(action: onClose) {
                    Image(systemName: "xmark").font(.system(size: 17, weight: .bold)).foregroundStyle(LStyle.fg)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel(T("action.close"))
            }
            HStack(alignment: .bottom) {
                Text(Fmt.monthYear(.now)).lFont(.head(26)).foregroundStyle(LStyle.fg)
                Spacer()
                VStack(alignment: .trailing, spacing: 0) {
                    Text("\(queue.count)").lFont(.display(40)).foregroundStyle(LStyle.fg)
                    Text(T("pass.left")).textRole(.note).foregroundStyle(LStyle.mute)
                }
                .accessibilityElement(children: .combine)
            }
            LengthBar(fraction: all.isEmpty ? 1 : 1 - Double(queue.count) / Double(all.count), color: LStyle.ac, height: 5)
            Text(T("pass.order")).textRole(.note).foregroundStyle(LStyle.mute)
        }
        .padding(.horizontal, LStyle.gutter)
        .padding(.top, 8)
    }

    private func hint(_ item: LibItem) -> (stamp: String?, reason: String) {
        guard let found = report?.passReason(for: item.id) else {
            let day = item.date.map(Fmt.dayMonth) ?? ""
            return (nil, T("pass.reason.none", day, Fmt.bytes(item.bytes)))
        }
        switch found {
        case .expired(let shot):
            return (shot.stampText, T("pass.reason.expired", shot.displayTitle, Fmt.bytes(item.bytes), shot.reasonText))
        case .series(let reason):
            return (reason.label, T("pass.reason.series", Fmt.bytes(item.bytes)))
        case .duplicate:
            return (T("reason.duplicate"), T("pass.reason.duplicate", Fmt.bytes(item.bytes)))
        }
    }

    private func card(_ item: LibItem) -> some View {
        let h = hint(item)
        return VStack(alignment: .leading, spacing: 8) {
            AssetThumb(item: item, contentMode: .fit)
                .frame(maxWidth: .infinity)
                .frame(height: 360)
                .background(Color(white: 0.1))
                .overlay(alignment: .bottomLeading) {
                    if let stamp = h.stamp { Stamp(text: stamp, size: 13).padding(12) }
                }
                .overlay(alignment: .topLeading) {
                    if drag.width < -40 { Stamp(text: T("pass.away"), rotation: -8, size: 16).padding(16) }
                }
                .overlay(alignment: .topTrailing) {
                    if drag.width > 40 {
                        Text(T("pass.keep")).lFont(.mono(16, .bold)).padding(6)
                            .overlay(RoundedRectangle(cornerRadius: LStyle.smallRadius, style: .continuous).strokeBorder(LStyle.ok, lineWidth: 2))
                            .foregroundStyle(LStyle.ok).rotationEffect(.degrees(6)).padding(16)
                    }
                }
                .offset(x: drag.width)
                .rotationEffect(.degrees(Double(drag.width / 30)))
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
            Text(h.reason).textRole(.note).foregroundStyle(LStyle.fg).lineLimit(2)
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
            .buttonStyle(LButtonStyle(kind: .outline))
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

    private var trashBar: some View {
        let bytes = trashItems.reduce(0) { $0 + $1.bytes }
        return VStack(spacing: 0) {
            HeavyRule()
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("pass.stack", trashItems.count, Fmt.bytes(bytes))).textRole(.bodyStrong).foregroundStyle(LStyle.fg)
                    Text(T("bar.iosAsks")).textRole(.note).foregroundStyle(LStyle.mute)
                }
                Spacer(minLength: 8)
                Button(T("pass.deleteAll")) {
                    busy = true
                    Task {
                        let ok = await deleteItems(trashItems, area: nil, store: store, core: core)
                        if ok { history = [] }
                        busy = false
                    }
                }
                .buttonStyle(LButtonStyle(kind: .black))
                .disabled(trashItems.isEmpty || busy)
                .opacity(trashItems.isEmpty ? 0.4 : 1)
            }
            .padding(.horizontal, LStyle.gutter)
            .padding(.vertical, 12)
        }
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
