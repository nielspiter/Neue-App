import SwiftUI
import PhotoCore

/// Erste Seite: das Prinzip der App an einem Beispiel. Fest = enthält, Krümel = Spuren.
struct WelcomeView: View {
    let onContinue: () -> Void

    var body: some View {
        NavigationStack {
            Page {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("welcome.example")).font(.subheadline)
                    Lead(T("report.contains")).padding(.top, 28)
                    Big(Allergen.peanuts.short, 72)
                }
                .padding(.horizontal, sideMargin)
                .padding(.top, 8)
                .padding(.bottom, 12)
                .berryPlane()
                .accessibilityElement(children: .combine)

                VStack(alignment: .leading, spacing: 2) {
                    Lead(T("welcome.traces")).keepsCrumbsAway()
                    Big(Allergen.peanuts.short, 38, .regular).keepsCrumbsAway()
                }
                .padding(.horizontal, sideMargin)
                .padding(.top, 84)
                .padding(.bottom, 56)
                .crumbsBehind(.long(180, seed: 3))
                .accessibilityElement(children: .combine)

                VStack(alignment: .leading, spacing: 12) {
                    Big(T("welcome.title"), 34).accessibilityAddTraits(.isHeader)
                    Text(T("welcome.body")).font(.body)
                    Text(T("welcome.private")).font(.subheadline).foregroundStyle(Palette.soft)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, sideMargin)
            } actions: {
                Button(T("welcome.next"), action: onContinue).buttonStyle(.ink)
            }
            .pageBar(onBerry: true)
            .toolbar { ToolbarItem(placement: .principal) { Text(verbatim: "") } }
        }
    }
}
