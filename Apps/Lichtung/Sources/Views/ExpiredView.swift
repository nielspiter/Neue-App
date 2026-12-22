import SwiftUI
import PhotoCore

/// Abgelaufen als Auszug: zuerst, was sicher vorbei ist (vorgewählt), dann, was man selbst ansehen muss (nie vorgewählt). Die Summe der
/// Auswahl steht über der Abrisskante, der Knopf darunter.
struct ExpiredView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @State private var selected: Set<String> = []
    @State private var didPreselect = false
    @State private var busy = false
    @State private var viewing: LibItem?
    @State private var showsInfo = false

    private var shots: [ExpiredShot] { store.report?.expired ?? [] }
    private var chosen: [ExpiredShot] { shots.filter { selected.contains($0.id) } }

    var body: some View {
        let shots = self.shots
        let sure = shots.filter(\.isSure), check = shots.filter { !$0.isSure }
        StatementPage(title: T("expired.title"), pinned: shots.isEmpty ? nil : AnyView(total), foot: shots.isEmpty ? nil : AnyView(button)) {
            if store.report == nil {
                ScanningBlock()
            } else if shots.isEmpty {
                Text(T("expired.empty")).textRole(.body).foregroundStyle(LStyle.mute).padding(.vertical, 16)
            } else {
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
                    Text(T("viewer.hint.thumb")).textRole(.note).foregroundStyle(LStyle.mute).padding(.top, 10)
                }
            }
        }
        .mediaViewer($viewing)
        .onAppear(perform: preselect)
        .onChange(of: shots.count) { _, _ in preselect() }
        .alert(T("expired.hint.short"), isPresented: $showsInfo) {
            Button(T("action.ok"), role: .cancel) {}
        } message: {
            Text(T("expired.hint"))
        }
    }

    private var total: some View {
        SelectionTotal(items: chosen.map(\.item), note: T("total.undo")) { showsInfo = true }
    }

    private var button: some View {
        DeleteButton(count: chosen.count, busy: busy) {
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
            Button { viewing = shot.item } label: {
                AssetThumb(item: shot.item)
                    .frame(width: 40, height: 52)
                    .lEdge(radius: LStyle.thumbRadius)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("viewer.open"))
            Button {
                if on { selected.remove(shot.id) } else { selected.insert(shot.id) }
            } label: {
                HStack(spacing: 12) {
                    LedgerRow(title: shot.displayTitle, value: Fmt.size(shot.item), note: shot.reasonText, minHeight: 60)
                    CheckBox(on: on)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(on ? .isSelected : [])
        }
        .padding(.vertical, 2)
    }
}
