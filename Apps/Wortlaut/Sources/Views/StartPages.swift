import SwiftUI
import PhotoCore

/// Große Überschrift auf Einstieg und Bezahlseite (34/42).
struct PageTitle: View {
    let text: String
    var size: CGFloat = 34

    var body: some View {
        Text(text)
            .typo(size, .semibold, relativeTo: .largeTitle)
            .foregroundStyle(AppRecipe.Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            // Schon in der Grundgröße groß: So bleibt auch „automaticamente“ in einer Zeile, und der Titel ist größer als der Text.
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .accessibilityAddTraits(.isHeader)
    }
}

/// „Sind alle einverstanden?“ vor jeder Aufnahme, mit einem Satz zum Vorlesen. „Ja, aufnehmen“ startet sofort.
struct ConsentSheet: View {
    let onConfirm: () -> Void
    let onCancel: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var height: CGFloat = 396
    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                content
                    .background { GeometryReader { geo in Color.clear.preference(key: HeightKey.self, value: geo.size.height) } }
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: 6) {
                Button(T("consent.go")) { Haptics.tap(); onConfirm() }
                    .buttonStyle(PillButtonStyle())
                    .accessibilityIdentifier("consent.go")
                Button(action: onCancel) {
                    Text(T("common.cancel"))
                        .typo(17, .semibold, relativeTo: .headline).foregroundStyle(P.ink)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, AppRecipe.margin)
            .padding(.top, 8)
            .padding(.bottom, 4)
        }
        .pageText()
        .onPreferenceChange(HeightKey.self) { height = max(396, $0 + 160) }
        .background(P.paper.ignoresSafeArea())
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.height(height)])
        .presentationCornerRadius(36)
        .presentationDragIndicator(.visible)
        .presentationBackground(P.paper)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("consent.title"))
                .typo(28, .semibold, relativeTo: .title).foregroundStyle(P.ink)
                .bigTitle()
            Text(AppLanguageChoice.quoted(T("q.consent.phrase")))
                .typo(22, .regular, relativeTo: .title2).foregroundStyle(P.ink)
                .lineSpacing(3)
                .quietText()
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, 15)
                .overlay(alignment: .leading) { RoundedRectangle(cornerRadius: 1.5).fill(P.voice2).frame(width: 3).padding(.vertical, 4) }
                .padding(.top, 20)
            Text(T("consent.body")).font(.body).foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 22)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppRecipe.margin)
        .padding(.top, 38)
        .padding(.bottom, 16)
    }

    private struct HeightKey: PreferenceKey {
        static let defaultValue: CGFloat = 0
        static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
    }
}
