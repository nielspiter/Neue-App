import SwiftUI

/// Beschriftung des blauen Hauptknopfs: Name und Betrag, derselbe wie in der Zeile. Bei Bedienhilfen-Schrift ohne Betrag, damit der feste
/// Knopf eine Zeile bleibt; der Betrag steht in der Zeile des Bereichs.
struct PrimaryLabel: View {
    let title: String
    let size: String?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 9) {
            Text(title)
            if let size, !typeSize.isAccessibilitySize { Text(size).lFont(.body) }
        }
        .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
        .frame(maxWidth: .infinity)
    }
}

/// „Deine neuesten Bilder bleiben“: die neuesten Fotos mit schwarzem Haken, vier je Reihe.
struct KeptGrid: View {
    let photos: [LibItem]

    var body: some View {
        if !photos.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("start.empty.kept")).lFont(.strong).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 4), spacing: 4) {
                    ForEach(photos) { Tile(item: $0).frame(maxWidth: .infinity).frame(height: LStyle.fitted(70, least: 54)).verdict(.stays, size: 20) }
                }
                .accessibilityHidden(true)
            }
            .padding(.top, 24)
        }
    }
}

/// Ein Bereich ohne Fund: ein Satz und die eigenen Bilder, die bleiben. Wie es weitergeht, sagt `EmptyFoot`.
struct EmptyArea: View {
    @Environment(LibraryStore.self) private var store
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(text).lFont(.section).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
            if let report = store.report { KeptGrid(photos: StartView.newest(report, without: store.choices.trashIDs, most: 8)) }
        }
    }
}

/// Der eine Hauptknopf eines leeren Bereichs: zum größten Bereich, in dem es etwas gibt, sonst zum Durchgang des Monats. Er führt nur
/// dorthin, gelöscht wird hier nie.
struct EmptyFoot: View {
    @Environment(LibraryStore.self) private var store
    let area: AreaKind
    let go: (AreaKind) -> Void

    var body: some View {
        if let report = store.report {
            let next = StartView.next(report, after: area)
            Button { if let next { go(next.area) } else { store.showsPass = true } } label: {
                PrimaryLabel(title: next?.title ?? T("start.passRow", Fmt.month(report.passMonth)),
                             size: next.flatMap { StartView.size($0.area, report) })
            }
            .buttonStyle(LButtonStyle())
            .accessibilityIdentifier("empty.next")
        }
    }
}
