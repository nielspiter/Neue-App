import SwiftUI
import PhotoCore

/// Abgelaufen (Entwurf 2 „Liste nach Art mit Stempel“): Reiter nach Art, jede Zeile mit Kästchen, Mini-Screenshot,
/// Titel, Grund, Stempel und MB. Unsichere Erkennung gestrichelt „vermutlich“ und nicht vorausgewählt.
struct ExpiredView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @State private var selected: Set<String> = []
    @State private var didPreselect = false
    @State private var filter: ExpiredGroup? = nil
    @State private var busy = false

    private var shots: [ExpiredShot] { store.report?.expired ?? [] }
    private var visible: [ExpiredShot] { filter.map { f in shots.filter { $0.kind.group == f } } ?? shots }
    private var chosen: [ExpiredShot] { shots.filter { selected.contains($0.id) } }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    BackLabel()
                    PageHead(kicker: nil, title: T("expired.title"),
                             detail: T("expired.detail", shots.count, Fmt.bytes(shots.reduce(0) { $0 + $1.item.bytes })))
                    if store.isScanning && shots.isEmpty { ScanningCard() }
                    filters
                    if shots.isEmpty && !store.isScanning {
                        Text(T("expired.empty")).textRole(.body).foregroundStyle(LStyle.mute).padding(.vertical, 20)
                    }
                    ForEach(ExpiredGroup.allCases) { group in
                        let rows = visible.filter { $0.kind.group == group }
                        if !rows.isEmpty {
                            VStack(alignment: .leading, spacing: 0) {
                                Text(group.title).lFont(.label).foregroundStyle(LStyle.mute).padding(.bottom, 4)
                                HeavyRule()
                                ForEach(rows) { shot in row(shot) }
                            }
                        }
                    }
                    Text(T("expired.footer")).textRole(.note).foregroundStyle(LStyle.mute).padding(.top, 6)
                }
                .padding(.horizontal, LStyle.gutter)
                .padding(.top, 12)
                .padding(.bottom, 20)
            }
            DeleteBar(title: T("bar.selected", chosen.count, Fmt.bytes(chosen.reduce(0) { $0 + $1.item.bytes })),
                      detail: T("bar.iosAsks"), enabled: !chosen.isEmpty && !busy) {
                busy = true
                Task {
                    let ok = await deleteItems(chosen.map(\.item), area: .expired, store: store, core: core)
                    if ok { selected = [] }
                    busy = false
                }
            }
        }
        .lichtBackground()
        .toolbar(.hidden, for: .navigationBar)
        .onAppear(perform: preselect)
        .onChange(of: shots.count) { _, _ in preselect() }
    }

    private func preselect() {
        guard !didPreselect, !shots.isEmpty else { return }
        didPreselect = true
        selected = Set(shots.filter(\.isSure).map(\.id))
    }

    private var filters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                chip(nil, T("filter.all", shots.count))
                ForEach(ExpiredGroup.allCases) { g in
                    let n = shots.filter { $0.kind.group == g }.count
                    if n > 0 { chip(g, "\(g.title) \(n)") }
                }
            }
        }
    }

    private func chip(_ group: ExpiredGroup?, _ text: String) -> some View {
        let on = filter == group
        return Button { filter = group } label: {
            Text(text)
                .textRole(.note)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .foregroundStyle(on ? LStyle.bg : LStyle.fg)
                .background(Rectangle().fill(on ? LStyle.fg : Color.clear))
                .overlay(Rectangle().strokeBorder(LStyle.fg, lineWidth: 1.2))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func row(_ shot: ExpiredShot) -> some View {
        let on = selected.contains(shot.id)
        return Button {
            if on { selected.remove(shot.id) } else { selected.insert(shot.id) }
        } label: {
            HStack(alignment: .center, spacing: 12) {
                CheckBox(on: on, dashed: !shot.isSure)
                AssetThumb(item: shot.item)
                    .frame(width: 40, height: 60)
                    .overlay(Rectangle().strokeBorder(LStyle.line, lineWidth: 1))
                VStack(alignment: .leading, spacing: 4) {
                    Text(shot.displayTitle).textRole(.bodyStrong).foregroundStyle(LStyle.fg).lineLimit(2)
                    Text(shot.reasonText).textRole(.note).foregroundStyle(LStyle.mute).lineLimit(2)
                    Stamp(text: shot.stampText, dashed: !shot.isSure, rotation: -2, size: 10)
                }
                Spacer(minLength: 6)
                Text(Fmt.bytes(shot.item.bytes)).lFont(.mono(12, .medium)).foregroundStyle(LStyle.mute)
            }
            .padding(.vertical, 10)
            .overlay(alignment: .bottom) { ThinRule() }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}
