import SwiftUI
import PhotoCore

/// WW-0211: Seite „Vorschau“ (nur Test-Fassungen, siehe `PreviewPage`). Je Punkt ein Schalter mit Erklärung; ab Werk aus.
struct PreviewPageView: View {
    var body: some View {
        Form {
            Section {
                Text(T("labs.lead")).fixedSize(horizontal: false, vertical: true)
            }
            ForEach(PreviewPage.items) { item in
                Section {
                    PreviewToggle(item: item)
                } footer: {
                    Text(T(item.noteKey))
                }
            }
        }
        .navigationTitle(T("labs.title"))
    }
}

private struct PreviewToggle: View {
    let item: PreviewPage.Item
    @AppStorage private var on: Bool

    init(item: PreviewPage.Item) {
        self.item = item
        _on = AppStorage(wrappedValue: false, item.defaultsKey)
    }

    var body: some View {
        Toggle(isOn: $on) {
            Text(T(item.titleKey)).fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Zeile im Profil, die zur Vorschau führt (nur, wenn `PreviewPage.isAvailable`).
struct PreviewPageSection: View {
    var body: some View {
        Section {
            NavigationLink {
                PreviewPageView()
            } label: {
                // Nur der Titel (Lauf 48440780300: zweizeiliger Zweittext als abgeschnitten gemeldet); Erklärung auf der Seite.
                Text(T("labs.title"))
            }
            .profileRow()
        }
    }
}
