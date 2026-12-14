import SwiftUI
import PhotoCore

/// Checklisten zum Abhaken: Probefahrt, Unterlagen, Kaufvertrag, Fragen an den Verkäufer. Häkchen je Auto der Garage.
struct ChecklistsView: View {
    @Environment(GarageStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    LupeHeader(label: T("lists.label", store.currentCar?.displayName ?? T("lists.general")), title: T("tab.lists"))
                    Text(T("lists.hint")).lupe(.body).foregroundStyle(Lupe.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    ForEach(Checklist.allCases) { list in
                        section(list)
                    }
                    Text(T("lists.legal")).lupe(.note).foregroundStyle(Lupe.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Lupe.margin)
                .padding(.vertical, 12)
            }
            .lupeScreen()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func section(_ list: Checklist) -> some View {
        let carID = store.currentCar?.id
        let done = store.checkedCount(list, car: carID)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(T(list.titleKey)).lupe(.head).foregroundStyle(Lupe.fg)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text(T("lists.count", done, list.itemKeys.count)).lupe(.monoSmall)
                    .foregroundStyle(done == list.itemKeys.count ? Lupe.fg : Lupe.mute)
            }
            .padding(.bottom, 6)
            LupeRule(thick: true)
            ForEach(list.itemKeys, id: \.self) { key in
                let on = store.isChecked(key, car: carID)
                Button {
                    store.toggle(key, car: carID)
                    Haptics.tick()
                } label: {
                    HStack(alignment: .top, spacing: 10) {
                        ZStack {
                            RoundedRectangle(cornerRadius: Lupe.light ? 7 : 0, style: .continuous).fill(on ? (Lupe.light ? Lupe.ink : Lupe.fg) : Lupe.card)
                            RoundedRectangle(cornerRadius: Lupe.light ? 7 : 0, style: .continuous).strokeBorder(Lupe.line, lineWidth: Lupe.border)
                            if on { Glyph(kind: .check, size: 16).foregroundStyle(Lupe.light ? Lupe.onInk : Lupe.bg) }
                        }
                        .frame(width: 24, height: 24)
                        Text(T(key)).lupe(.body).foregroundStyle(on ? Lupe.mute : Lupe.fg)
                            .strikethrough(on && !Lupe.light, color: Lupe.mute) // v2.3: im leichten Stil nur grau
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 10)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
                LupeRule()
            }
        }
    }
}
