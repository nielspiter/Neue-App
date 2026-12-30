import PhotoCore
import SwiftUI

/// „Was immer bleibt“: die Dinge, die gegen den Vorschlag behalten wurden. Ihre Namen gehen bei neuen Fotos mit, deshalb sind sie hier zu sehen und zu löschen.
struct KeepListPage: View {
    @State private var names = AppRecipe.alwaysKeep
    /// Die Liste vor dem letzten Herausnehmen.
    @State private var before: [String]?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T(names.isEmpty ? "me.keep.empty" : "me.keep.body")).font(.body).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
                    .padding(.bottom, 12)
                ForEach(names, id: \.self) { name in
                    Hairline()
                    Button { remove(name) } label: { ValueRow(title: name, symbol: "xmark") }
                        .buttonStyle(.plain)
                        .accessibilityHint(T("me.keep.remove"))
                }
                if names.count > 1 {
                    Button(T("me.keep.clear")) { before = names; AppRecipe.alwaysKeep = []; names = [] }.buttonStyle(.soft).padding(.top, 20)
                }
            }
            .padding(.horizontal, Style.gutter)
            .padding(.bottom, 28)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let before {
                UndoLine(text: T("me.keep.removed")) {
                    Haptics.tick()
                    AppRecipe.alwaysKeep = before
                    names = AppRecipe.alwaysKeep
                    self.before = nil
                }
                .padding(.horizontal, Style.gutter)
                .padding(.vertical, 8)
                .background(Style.page)
            }
        }
        .subHeader(T("me.keep.title"))
        .leichtPage()
        .onAppear { names = AppRecipe.alwaysKeep }
    }

    private func remove(_ name: String) {
        before = names
        AppRecipe.noteKeep(name, false)
        names = AppRecipe.alwaysKeep
    }
}
