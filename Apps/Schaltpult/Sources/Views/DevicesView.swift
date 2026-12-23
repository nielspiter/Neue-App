import SwiftUI

/// Geräte: Der gewählte Fernseher liegt auf Blau mit Haken; eine Zeile antippen wählt aus und führt zum Pult zurück.
struct DevicesView: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(Connector.self) private var connector
    @State private var renaming: TVDevice?
    @State private var newName = ""
    @Environment(\.dynamicTypeSize) private var size

    var body: some View {
        VStack(spacing: 0) {
            PageHead(title: T("tab.devices")) { leave() }
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(store.devices) { row($0) }
                    VStack(alignment: .leading, spacing: 0) {
                        if connector.phase == .found { results } else {
                            Button { nav.open(.search); connector.search() } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: "plus").font(.system(size: 20, weight: .semibold)).frame(width: 24)
                                    Text(T("devices.add")).font(StyleFont.text(17, .semibold)).multilineTextAlignment(.leading)
                                    Spacer(minLength: 0)
                                }
                                .foregroundStyle(Palette.blue)
                                .frame(minHeight: 56)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(PressShrink())
                            .padding(.leading, 14)
                        }
                    }
                    .padding(.horizontal, 8).padding(.top, 8)
                }
                .padding(.horizontal, 16).padding(.top, 20).padding(.bottom, SoftBottom.height)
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

    private func row(_ d: TVDevice) -> some View {
        let on = d.id == store.current?.id
        return HStack(spacing: 0) {
            Button { store.select(d.id); connector.stopSearch(); nav.home() } label: {
                HStack(alignment: .center, spacing: 14) {
                    Image(systemName: "checkmark").font(.system(size: 20, weight: .bold)).foregroundStyle(Palette.blue)
                        .opacity(on ? 1 : 0).frame(width: 24).accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(d.name).font(StyleFont.name).foregroundStyle(Palette.ink)
                        Text(dotted(d.details, large: size.isAccessibilitySize)).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(.leading, 22).padding(.vertical, 14)
                .frame(minHeight: 104)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressShrink())
            .accessibilityAddTraits(on ? .isSelected : [])
            Menu {
                Button(T("devices.rename"), systemImage: "pencil") { newName = d.name; renaming = d }
                if d.brand.pairing != .none {
                    Button(T("devices.repair"), systemImage: "arrow.triangle.2.circlepath") { connector.repair(d) }
                }
                Button(T("devices.remove"), systemImage: "trash", role: .destructive) { remove(d) }
            } label: {
                Image(systemName: "ellipsis").font(.system(size: 20, weight: .semibold)).foregroundStyle(Palette.ink)
                    .frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .accessibilityLabel(T("devices.actions") + ", " + d.name)
            .padding(.trailing, 10)
        }
        .background { if on { RoundedRectangle(cornerRadius: 40, style: .circular).fill(Palette.steer) } }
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
        if connector.keepsLooking {
            HStack(spacing: 12) {
                ProgressView().accessibilityHidden(true)
                Text(T("devices.on.sub")).font(StyleFont.text(15)).foregroundStyle(Palette.sub).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 14)
        }
        RowButton(title: T("devices.search.again")) { nav.open(.search); connector.search() }
        OtherWays()
    }
}
