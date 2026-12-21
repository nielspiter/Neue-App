import SwiftUI
import PhotoCore

/// Abgelaufen (Fassung 2, Platz 1 c1 + Astra-Übernahme): Karten je Art, jede Zeile mit Mini-Screenshot, Titel,
/// Grund („Flug war am 3.11. · vor 41 Tagen“), Quelle („Datum im Bild erkannt · 4 MB“) und Auswahl-Kreis rechts.
/// Unsicheres grau und nicht vorausgewählt. Über dem Knopf der ehrliche Hinweis zu „Zuletzt gelöscht“ und iCloud.
struct ExpiredView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @State private var selected: Set<String> = []
    @State private var didPreselect = false
    @State private var busy = false
    @State private var viewing: LibItem?

    private var shots: [ExpiredShot] { store.report?.expired ?? [] }
    private var chosen: [ExpiredShot] { shots.filter { selected.contains($0.id) } }
    private var allOn: Bool { !shots.isEmpty && selected.count == shots.count }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    BackLabel()
                    HStack(alignment: .firstTextBaseline) {
                        PageHead(kicker: nil, title: T("expired.title"),
                                 detail: T("expired.detail", shots.count, Fmt.bytes(shots.reduce(0) { $0 + $1.item.bytes })))
                        if !shots.isEmpty {
                            Button(allOn ? T("expired.selectNone") : T("expired.selectAll")) {
                                selected = allOn ? [] : Set(shots.map(\.id))
                            }
                            .textRole(.bodyStrong)
                            .foregroundStyle(LStyle.ac)
                            .buttonStyle(.plain)
                        }
                    }
                    if store.isScanning && shots.isEmpty { ScanningCard() }
                    if shots.isEmpty && !store.isScanning {
                        Text(T("expired.empty")).textRole(.body).foregroundStyle(LStyle.mute).padding(.vertical, 20)
                    }
                    ForEach(ExpiredGroup.allCases) { group in
                        let rows = shots.filter { $0.kind.group == group }
                        if !rows.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(group.title).lFont(.label).foregroundStyle(LStyle.mute).padding(.leading, 4)
                                VStack(spacing: 0) {
                                    ForEach(Array(rows.enumerated()), id: \.element.id) { i, shot in
                                        row(shot)
                                        if i < rows.count - 1 { ThinRule() }
                                    }
                                }
                                .lCard(padding: 14)
                            }
                        }
                    }
                    if !shots.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(T("viewer.hint.thumb"))
                            if shots.contains(where: { !$0.isSure }) { Text(T("expired.footer")) }
                        }
                        .textRole(.note).foregroundStyle(LStyle.mute)
                    }
                }
                .padding(.horizontal, LStyle.gutter)
                .padding(.top, 12)
                .padding(.bottom, 20)
            }
            bottom
        }
        .lichtBackground()
        .toolbar(.hidden, for: .navigationBar)
        .mediaViewer($viewing)
        .onAppear(perform: preselect)
        .onChange(of: shots.count) { _, _ in preselect() }
    }

    /// Hinweis + großer Löschknopf „3 löschen · 12 MB“.
    private var bottom: some View {
        let bytes = chosen.reduce(0) { $0 + $1.item.bytes }
        let enabled = !chosen.isEmpty && !busy
        return VStack(spacing: 10) {
            Text(T("expired.hint")).textRole(.note).foregroundStyle(LStyle.mute)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                busy = true
                Task {
                    let ok = await deleteItems(chosen.map(\.item), area: .expired, store: store, core: core)
                    if ok { selected = [] }
                    busy = false
                }
            } label: {
                Text(T("expired.deleteN", chosen.count, Fmt.bytes(bytes))).frame(maxWidth: .infinity)
            }
            .buttonStyle(LButtonStyle())
            .disabled(!enabled)
        }
        .padding(.horizontal, LStyle.gutter)
        .padding(.vertical, 12)
        .background(LStyle.bg)
    }

    private func preselect() {
        guard !didPreselect, !shots.isEmpty else { return }
        didPreselect = true
        selected = Set(shots.filter(\.isSure).map(\.id))
    }

    private func row(_ shot: ExpiredShot) -> some View {
        let on = selected.contains(shot.id)
        return HStack(alignment: .center, spacing: 12) {
            Button { viewing = shot.item } label: {
                AssetThumb(item: shot.item)
                    .frame(width: 44, height: 58)
                    .lEdge()
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("viewer.open"))
            Button {
                if on { selected.remove(shot.id) } else { selected.insert(shot.id) }
            } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(shot.displayTitle).textRole(.bodyStrong).foregroundStyle(LStyle.fg).lineLimit(2)
                        Text(shot.reasonText).textRole(.note).foregroundStyle(LStyle.mute).lineLimit(2)
                        Text(T(shot.isSure ? "expired.source.text" : "expired.source.guess", Fmt.bytes(shot.item.bytes)))
                            .textRole(.note).foregroundStyle(shot.isSure ? LStyle.ac : LStyle.mute)
                    }
                    Spacer(minLength: 6)
                    CheckBox(on: on, dashed: !shot.isSure)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(on ? .isSelected : [])
        }
        .padding(.vertical, 10)
    }
}
