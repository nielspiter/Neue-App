import SwiftUI

/// Profil → „Sprache“: „Wie das iPhone“ und die 8 Sprachen, jeweils im eigenen Namen. Wirkt sofort (Wurzel hat `.id(language)`).
struct LanguageScreen: View {
    @AppStorage(AppLanguage.storageKey) private var language = ""

    var body: some View {
        List {
            Section {
                choice(code: "", name: T("lang.system"))
                ForEach(AppLanguage.all, id: \.code) { item in
                    choice(code: item.code, name: item.name)
                }
            } footer: {
                Text(T("lang.footer"))
            }
        }
        .navigationTitle(T("me.language"))
    }

    private func choice(code: String, name: String) -> some View {
        Button {
            AppLanguage.chosen = code
            AppLanguage.applyToCore()
            language = code
        } label: {
            HStack {
                Text(name).foregroundStyle(.primary)
                Spacer()
                if language == code {
                    Image(systemName: "checkmark").foregroundStyle(.tint)
                }
            }
        }
        .accessibilityAddTraits(language == code ? .isSelected : [])
    }
}
