import SwiftUI
import PhotoCore

/// Abgelaufen: zuerst, was sicher vorbei ist (vorgewählt), dann, was man selbst ansehen muss (nie vorgewählt).
struct ExpiredView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selected: Set<String> = []
    @State private var didPreselect = false
    @State private var busy = false
    @State private var viewing: LibItem?
    /// Von der leeren Seite weiter zum nächsten Bereich.
    let go: (AreaKind) -> Void

    var body: some View {
        let shots = store.report?.expired ?? []
        let sure = shots.filter(\.isSure), check = shots.filter { !$0.isSure }
        let chosen = shots.filter { selected.contains($0.id) }
        // Der Betrag steht schon neben „Sicher vorbei“. Unten erscheint er erst, wenn die Auswahl davon abweicht.
        let isPreset = Set(chosen.map(\.id)) == Set(sure.map(\.id))
        LPage(title: T("expired.title"), head: .sub,
              foot: shots.isEmpty ? AnyView(EmptyFoot(area: .expired, go: go)) : AnyView(foot(chosen.map(\.item), showsAmount: !isPreset)), footRolls: false) {
            if store.report == nil {
                ScanningBlock()
            } else if shots.isEmpty {
                EmptyArea(text: T("expired.empty"))
            } else {
                StrokeBar(marks: (sure + check).map { selected.contains($0.id) ? .goes : .open }).padding(.top, 10)
                StrokeLegend(parts: legend(chosen.count, of: shots.count), role: .small, size: 20).padding(.top, 6)
                if !sure.isEmpty {
                    SectionHead(title: T("expired.sureHead"), value: Fmt.size(sure.map(\.item))).padding(.top, 16)
                    grid(sure).padding(.top, 10)
                }
                if !check.isEmpty {
                    SectionHead(title: T("expired.checkHead"), value: TCount("series.count", check.count)).padding(.top, sure.isEmpty ? 10 : 24)
                    Hint(T("expired.checkWhy")).padding(.top, 2)
                    grid(check).padding(.top, 10)
                }
                Hint(T("gesture.hint")).padding(.top, 20)
                AfterNote()
            }
        }
        .mediaViewer($viewing)
        .onAppear(perform: preselect)
        .onChange(of: shots.count) { _, _ in preselect() }
    }

    private func foot(_ chosen: [LibItem], showsAmount: Bool) -> some View {
        DeleteFoot(items: chosen, showsAmount: showsAmount, busy: busy) {
            busy = true
            Task {
                let ok = await deleteItems(chosen, area: .expired, store: store, core: core)
                if ok { selected = [] }
                busy = false
            }
        }
    }

    private func preselect() {
        let shots = store.report?.expired ?? []
        guard !didPreselect, !shots.isEmpty else { return }
        didPreselect = true
        selected = Set(shots.filter { $0.isSure && !store.choices.isSpared($0.id) }.map(\.id))
    }

    @ViewBuilder private func grid(_ shots: [ExpiredShot]) -> some View {
        if typeSize.isAccessibilitySize {
            LazyVStack(alignment: .leading, spacing: 18) { ForEach(shots) { row($0) } }
        } else {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8, alignment: .top), count: 3), spacing: 14) {
                ForEach(shots) { cell($0) }
            }
        }
    }

    /// Das ganze Ticket samt Strichcode, nichts abgeschnitten.
    private func cell(_ shot: ExpiredShot) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Tile(item: shot.item, radius: 10, whole: true)
                .aspectRatio(PhotoCrop.ticket, contentMode: .fit)
                .frame(maxWidth: .infinity)
                .verdict(sign(shot))
            Text(shot.kind.title).lFont(.smallStrong).foregroundStyle(LStyle.fg).lineLimit(1).minimumScaleFactor(0.7).padding(.top, 5)
            Text(shot.shortReason).lFont(.small).foregroundStyle(LStyle.mute).lineLimit(2).minimumScaleFactor(0.8)
        }
        .modifier(choice(shot))
    }

    private func row(_ shot: ExpiredShot) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Tile(item: shot.item, radius: 10, whole: true).frame(width: 104, height: 104 / PhotoCrop.ticket)
            VStack(alignment: .leading, spacing: 2) {
                Text(shot.kind.title).lFont(.strong).foregroundStyle(LStyle.fg)
                Text(shot.shortReason).lFont(.body).foregroundStyle(LStyle.mute)
                // Neben dem Ticket: In dieser Größe läge das Zeichen über Ziel und Titel.
                Sign(kind: sign(shot), size: 26).padding(.top, 4)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .modifier(choice(shot))
    }

    private func sign(_ shot: ExpiredShot) -> Sign.Kind { selected.contains(shot.id) ? .goes : .open }

    /// Beschriftet das Strichband: wie viele gewählt sind und wie viele offen.
    private func legend(_ chosen: Int, of all: Int) -> [StrokeLegend.Part] {
        let goes = StrokeLegend.Part(kind: .goes, text: TCount("pass.go", chosen))
        let open = StrokeLegend.Part(kind: .open, text: T("strokes.open", all - chosen))
        return [goes, open]
    }

    private func choice(_ shot: ExpiredShot) -> some ViewModifier {
        let on = selected.contains(shot.id)
        return ShotChoice(on: on, label: [shot.displayTitle, shot.shortReason, Fmt.size(shot.item)].joined(separator: ", "),
                          tap: { toggle(shot, on) }, hold: { viewing = shot.item })
    }

    /// Ein abgewähltes sicheres Ticket bleibt abgewählt, auch wenn man die Seite verlässt.
    private func toggle(_ shot: ExpiredShot, _ on: Bool) {
        if on { selected.remove(shot.id) } else { selected.insert(shot.id) }
        if shot.isSure { store.spare(shot.id, on) }
    }
}

/// Auswahl mit vorgelesenem Titel aus dem Bild, Grund und Größe.
private struct ShotChoice: ViewModifier {
    let on: Bool
    let label: String
    let tap: () -> Void
    let hold: () -> Void

    func body(content: Content) -> some View { content.pick(on: on, tap: tap, hold: hold).accessibilityLabel(label) }
}
