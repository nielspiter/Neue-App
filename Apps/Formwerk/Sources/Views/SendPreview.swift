import SwiftUI
import PhotoCore

/// „Das wird geschickt“: genau die Kopien, die zur Auswertung gehen, mit verdecktem Kopf. Ohne den Knopf hier verlässt nichts das iPhone.
struct SendPreview: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let images: [UIImage]
    let onSend: () -> Void
    let onBack: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 12) {
                    PageTitle(T("send.title"))
                    Spacer(minLength: 0)
                    CloseButton(action: onBack)
                }
                Text(T("send.d")).font(.body).foregroundStyle(Ink.sub)
                if images.count == 1 || typeSize.isAccessibilitySize {
                    ForEach(images.indices, id: \.self) { picture($0).frame(maxWidth: 330) }
                } else {
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(images.indices, id: \.self) { picture($0) }
                    }
                }
                if ScreenshotSupport.showsSend { ExampleNote(hasNumbers: false) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, FormLayout.margin)
            .padding(.top, 9)
            .padding(.bottom, 24)
        }
        .background(Ink.ground.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 6) {
                Button(T("send.go"), action: onSend).buttonStyle(.formMain)
                Button(T("send.back"), action: onBack).buttonStyle(.formQuiet)
            }
            .padding(.horizontal, FormLayout.margin)
            .padding(.top, 10)
            .padding(.bottom, 8)
            .background(Ink.ground)
            .softEdge(isFirm: typeSize.isAccessibilitySize)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
    }

    private func picture(_ index: Int) -> some View {
        Image(uiImage: images[index]).resizable().scaledToFit()
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .accessibilityLabel(T("send.photo"))
    }
}
