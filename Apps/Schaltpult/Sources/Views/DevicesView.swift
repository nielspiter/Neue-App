import SwiftUI

/// Geräte: Jeder Fernseher ist ein gezeichneter Fernseher. Der gewählte liegt auf Blau und zeigt dasselbe wie das Pult;
/// eine Zeile antippen wählt aus und führt zum Pult zurück.
struct DevicesView: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(Connector.self) private var connector
    @State private var renaming: TVDevice?
    @State private var newName = ""
    @Environment(\.dynamicTypeSize) private var size
    @Environment(\.accessibilityReduceMotion) private var still
    @Namespace private var ground

    var body: some View {
        VStack(spacing: 0) {
            PageHead(title: T("tab.devices")) { leave() }
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    VStack(spacing: 8) {
                        ForEach(store.devices) { d in row(d).matchedGeometryEffect(id: d.id, in: ground) }
                    }
                    .background { chosen }
                    if connector.phase == .found {
                        VStack(alignment: .leading, spacing: 0) { results }.padding(.horizontal, 8).padding(.top, 8)
                    } else { add }
                }
                .padding(.horizontal, 16).padding(.top, size.isAccessibilitySize ? 12 : 20).padding(.bottom, SoftBottom.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .softBottom()
            RowButton(symbol: "person", title: T("tab.me"), line: false) { nav.open(.me) }
                .padding(.horizontal, 24)
        }
        .pageBackground()
        .alert(T("devices.rename"), isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })) {
            TextField(T("devices.rename.placeholder"), text: $newName)
            Button(T("common.save")) { if let r = renaming { store.rename(r.id, to: newName) }; renaming = nil }
            Button(T("common.cancel"), role: .cancel) { renaming = nil }
        }
    }

    private func leave() {
        connector.stopSearch()
        nav.close(.devices)
    }

    /// Eine Fläche für alle Zeilen: Beim Wechsel wandert sie hinter den Texten zur neuen.
    @ViewBuilder private var chosen: some View {
        if let id = store.current?.id {
            RoundedRectangle(cornerRadius: 40, style: .circular).fill(Palette.steer).matchedGeometryEffect(id: id, in: ground, isSource: false)
        }
    }

    private func choose(_ d: TVDevice) {
        connector.stopSearch()
        guard d.id != store.current?.id, !still else { store.select(d.id); nav.home(); return }
        withAnimation(.easeInOut(duration: 0.25)) { store.select(d.id) }
        Task {
            // Kurz zu sehen, wohin die Fläche wandert, dann zurück zum Pult.
            try? await Task.sleep(for: .milliseconds(300))
            if nav.path.last == .devices { nav.home() }
        }
    }

    private var add: some View {
        Button { nav.open(.search); connector.search() } label: {
            // Größte Schriften: daneben, damit die Zeile auch unter zwei Fernsehern noch ganz zu lesen ist.
            DeviceLine(picture: AddTV(), beside: !Screen.isNarrow) {
                Text(T("devices.add")).font(StyleFont.text(17, .semibold)).foregroundStyle(Palette.blue)
            }
            .frame(minHeight: 80)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressShrink())
    }

    private func row(_ d: TVDevice) -> some View {
        let on = d.id == store.current?.id, large = size.isAccessibilitySize
        return HStack(spacing: 0) {
            Button { choose(d) } label: {
                HStack(spacing: 0) {
                    DeviceLine(picture: ListTV(face: store.listFace(of: d))) { DeviceWords(device: d, all: store.devices) }
                    if !large { check(on) }
                }
                .frame(minHeight: 104)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressShrink())
            .accessibilityValue(on ? store.spokenState ?? "" : "")
            .accessibilityAddTraits(on ? .isSelected : [])
            if !large { menu(d).padding(.trailing, DeviceLineMetrics.edge) }
        }
        // Größte Schrift: Haken und Punkte stehen neben dem Fernseher, die Wörter haben die ganze Breite.
        .overlay(alignment: .topTrailing) {
            if large {
                HStack(spacing: 4) { check(on); menu(d) }
                    .frame(height: ListTV.size.height).padding(.top, DeviceLineMetrics.largeEdge).padding(.trailing, DeviceLineMetrics.edge)
            }
        }
    }

    private func check(_ on: Bool) -> some View {
        Image(systemName: "checkmark").font(.system(size: size.isAccessibilitySize ? 22 : 16, weight: .bold)).foregroundStyle(Palette.blue)
            .opacity(on ? 1 : 0).frame(width: DeviceLineMetrics.check).allowsHitTesting(false).accessibilityHidden(true)
    }

    private func menu(_ d: TVDevice) -> some View {
        Menu {
            // Größte Schrift: In der Zeile ist für die Modellnummer kein Platz.
            if size.isAccessibilitySize && !d.model.isEmpty { Section(d.model) { actions(d) } } else { actions(d) }
        } label: {
            Image(systemName: "ellipsis").font(.system(size: size.isAccessibilitySize ? 24 : 20, weight: .semibold)).foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44).contentShape(Rectangle())
        }
        .accessibilityLabel(T("devices.actions") + ", " + d.name)
    }

    @ViewBuilder private func actions(_ d: TVDevice) -> some View {
        Button(T("devices.rename"), systemImage: "pencil") { newName = d.name; renaming = d }
        if d.brand.pairing != .none {
            Button(T("devices.repair"), systemImage: "arrow.triangle.2.circlepath") { connector.repair(d) }
        }
        Button(T("devices.remove"), systemImage: "trash", role: .destructive) { remove(d) }
    }

    private func remove(_ d: TVDevice) {
        store.remove(d.id)
        // Der letzte ist weg: zurück auf Anfang, die Suche übernimmt.
        if store.devices.isEmpty { connector.stopSearch(); nav.home() }
    }

    @ViewBuilder private var results: some View {
        if let name = connector.refound {
            Text(T("devices.refound", name)).font(StyleFont.text(17)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true).padding(.vertical, 12)
        }
        if !connector.found.isEmpty {
            Text(T("devices.found")).font(StyleFont.text(20, .semibold)).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader).padding(.top, 20)
            FoundList()
        }
        SearchAgainRow { nav.open(.search); connector.search() }
        OtherWays()
    }
}
