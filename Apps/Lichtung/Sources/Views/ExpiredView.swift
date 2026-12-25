import SwiftUI
import PhotoCore

/// Abgelaufen als Auszug: zuerst, was sicher vorbei ist (vorgewählt), dann, was man selbst ansehen muss (nie vorgewählt). Summe
/// und Löschknopf stehen in einer Zeile unter der Abrisskante.
struct ExpiredView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @State private var selected: Set<String> = []
    @State private var didPreselect = false
    @State private var busy = false
    @State private var viewing: LibItem?

    private var shots: [ExpiredShot] { store.report?.expired ?? [] }
    private var chosen: [ExpiredShot] { shots.filter { selected.contains($0.id) } }

    var body: some View {
        let shots = self.shots
        let sure = shots.filter(\.isSure), check = shots.filter { !$0.isSure }
        StatementPage(title: T("expired.title"), foot: shots.isEmpty ? nil : AnyView(foot)) {
            if store.report == nil {
                ScanningBlock()
            } else if shots.isEmpty {
                Text(T("expired.empty")).textRole(.body).foregroundStyle(LStyle.mute).padding(.vertical, 16)
            } else {
                Text(T("gesture.hint")).textRole(.note).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
                LazyVStack(alignment: .leading, spacing: 0) {
                    if !sure.isEmpty {
                        SectionHead(title: T("expired.sureHead"), value: T("expired.sureSum", sure.count, Fmt.size(sure.map(\.item)))).padding(.top, 14)
                        ForEach(sure) { row($0) }
                        if !check.isEmpty { DashRule().padding(.top, 8) }
                    }
                    if !check.isEmpty {
                        SectionHead(title: T("expired.checkHead"), value: Fmt.number(check.count)).padding(.top, 16)
                        Text(T("expired.checkWhy")).textRole(.note).foregroundStyle(LStyle.mute).padding(.top, 2)
                            .fixedSize(horizontal: false, vertical: true)
                        ForEach(check) { row($0) }
                    }
                    AfterNote()
                }
            }
        }
        .mediaViewer($viewing)
        .onAppear(perform: preselect)
        .onChange(of: shots.count) { _, _ in preselect() }
    }

    private var foot: some View {
        DeleteFoot(items: chosen.map(\.item), busy: busy) {
            busy = true
            Task {
                let ok = await deleteItems(chosen.map(\.item), area: .expired, store: store, core: core)
                if ok { selected = [] }
                busy = false
            }
        }
    }

    private func preselect() {
        guard !didPreselect, !shots.isEmpty else { return }
        didPreselect = true
        selected = Set(shots.filter(\.isSure).map(\.id))
    }

    private func row(_ shot: ExpiredShot) -> some View {
        let on = selected.contains(shot.id)
        return HStack(alignment: .center, spacing: 12) {
            AssetThumb(item: shot.item)
                .frame(width: 42, height: 54)
                .lEdge(radius: 6)
            LedgerRow(title: shot.displayTitle, value: Fmt.size(shot.item), note: shot.reasonText, minHeight: 56)
            CheckBox(on: on)
        }
        .padding(.vertical, 4)
        .pick(on: on, tap: { if on { selected.remove(shot.id) } else { selected.insert(shot.id) } }, hold: { viewing = shot.item })
    }
}
