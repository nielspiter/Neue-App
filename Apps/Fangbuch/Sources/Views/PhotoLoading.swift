import SwiftUI
import PhotoCore

/// „Foto wird geladen“: Ein Bild aus iCloud braucht manchmal einige Sekunden, ohne Zeichen sähe das wie ein toter Knopf aus.
struct PhotoLoading: View {
    var body: some View {
        HStack(spacing: 10) {
            ProgressView().tint(FangStyle.ink)
            Text(T("photo.loading"))
                .font(FangStyle.font(15))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Dasselbe als ganze Seite vor der Auswertung, mit Ausweg.
struct PhotoLoadingPage: View {
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 0)
            PhotoLoading()
            Spacer(minLength: 0)
            Button(T("common.cancel"), action: onCancel).buttonStyle(FangTextButtonStyle())
        }
        .padding(FangStyle.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .fangBackground()
    }
}
