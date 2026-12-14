import SwiftUI
import PhotoCore

/// Profil (Platz 1 „Kein Konto“, `entwuerfe/bilder/profil-2.jpg`): Datenschutz-Satz als Titel, Gratis-Stand,
/// Einheit, Sprache, eigene Daten. Darunter das Profil des Kerns (Abo, Datenschutz, Hilfe, Rechtliches, Alles löschen).
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(GarageStore.self) private var store
    @AppStorage(LupeLanguage.key) private var language = ""
    @AppStorage(Units.key) private var units = Units.km.rawValue

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: { store.deleteAll() }) {
                Section {
                    LupeHeader(label: T("profile.label"), title: T("profile.title"))
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 4, trailing: 16))
                    Text(T("profile.sub")).lupe(.body).foregroundStyle(Lupe.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 8, trailing: 16))
                    freeBox
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 8, trailing: 16))
                    settings
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 8, trailing: 16))
                    dataBox
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 12, trailing: 16))
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .buttonStyle(.plain)
            }
            .scrollContentBackground(.hidden)
            .lupeScreen()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var freeBox: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("profile.free.title")).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                Spacer(minLength: 8)
                Text(freeBadge).lupe(.noteStrong)
                    .foregroundStyle(core.purchases.hasAccess || store.freeInspectionUsed ? Lupe.fg : Lupe.onAc)
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(core.purchases.hasAccess || store.freeInspectionUsed ? Lupe.soft : Lupe.ac)
            }
            Text(T("profile.free.text")).lupe(.body).foregroundStyle(Lupe.fg)
                .fixedSize(horizontal: false, vertical: true)
            if !core.purchases.hasAccess {
                Button { core.isPaywallPresented = true } label: {
                    Text(T("profile.free.prices"))
                }
                .buttonStyle(LupeButtonStyle(kind: .frame, compact: true))
                Text(T("profile.free.trial")).lupe(.note).foregroundStyle(Lupe.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(12)
        .lupeBox()
    }

    private var freeBadge: String {
        if core.purchases.hasAccess { return T("profile.free.premium") }
        return store.freeInspectionUsed ? T("profile.free.used") : T("profile.free.open")
    }

    private var settings: some View {
        VStack(spacing: 0) {
            HStack {
                Text(T("profile.units")).lupe(.body).foregroundStyle(Lupe.fg)
                Spacer()
                HStack(spacing: 0) {
                    unitButton(.km, T("profile.units.km"))
                    unitButton(.miles, T("profile.units.miles"))
                }
                .overlay(Rectangle().strokeBorder(Lupe.line, lineWidth: Lupe.border))
            }
            .padding(.vertical, 10)
            LupeRule()
            Menu {
                Picker(selection: $language) {
                    ForEach(LupeLanguage.codes, id: \.self) { Text(LupeLanguage.name($0)).tag($0) }
                } label: {
                    EmptyView()
                }
            } label: {
                HStack {
                    Text(T("profile.language")).lupe(.body).foregroundStyle(Lupe.fg)
                    Spacer()
                    Text(LupeLanguage.name(language)).lupe(.body).foregroundStyle(Lupe.fg)
                    Glyph(kind: .chevron, size: 12).foregroundStyle(Lupe.mute)
                }
                .padding(.vertical, 10)
                .contentShape(Rectangle())
            }
            LupeRule()
        }
    }

    private func unitButton(_ unit: Units, _ title: String) -> some View {
        let on = units == unit.rawValue
        return Button {
            units = unit.rawValue
            Haptics.tick()
        } label: {
            Text(title).lupe(.noteStrong)
                .foregroundStyle(on ? Lupe.bg : Lupe.fg)
                .padding(.horizontal, 12)
                .frame(minHeight: 36)
                .background(on ? Lupe.fg : Lupe.card)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private var dataBox: some View {
        VStack(alignment: .leading, spacing: 6) {
            FieldLabel(T("profile.data", store.inspections.count, store.photoCount))
            Text(T("profile.data.text")).lupe(.note).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
            if let error = store.lastError {
                Text(T("profile.data.error", error)).lupe(.note).foregroundStyle(Lupe.warn)
            }
        }
    }
}
