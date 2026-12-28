import SwiftUI
import PhotoCore

/// Medikament, Nahrungsergänzung, Heilkraut oder Kosmetik: kein Urteil, sondern wer es beantworten kann.
struct RemedyNote: View {
    @Environment(\.openURL) private var openURL
    /// Als ganze Ergebnis-Seite (große Überschrift, „hat dich nichts gekostet“) oder als Karte in der Liste.
    var isPage = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("remedy.title"))
                .font(Pass.head(isPage ? 30 : 20, relativeTo: isPage ? .largeTitle : .title3)).foregroundStyle(Pass.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T("remedy.body")).font(Pass.body(17)).foregroundStyle(Pass.ink).fixedSize(horizontal: false, vertical: true)
            if let centre = AdviceCentre.of(region: PhotoCore.AppLanguage.region), let url = centre.url {
                Text(T("remedy.centre")).font(Pass.body(16)).foregroundStyle(Pass.mute).fixedSize(horizontal: false, vertical: true)
                Button(centre.name) { openURL(url) }.buttonStyle(PassLinkStyle())
            }
            if isPage { Text(T("result.unusable.free")).font(Pass.caption).foregroundStyle(Pass.mute) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
