import SwiftUI
import PhotoCore

/// Der Auswertungs-Dienst ist in diesem Bau nicht erreichbar: ehrlich sagen, statt ein Beispiel als eigenes Ergebnis zu zeigen.
struct ScanOffView: View {
    let onClose: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                TitleText(T("scan.off.title"))
                Text(T("scan.off.detail")).font(.body).foregroundStyle(Smile.ink).fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Smile.margin)
            .padding(.top, 72)
            .padding(.bottom, 24)
        }
        .background(Smile.page.ignoresSafeArea())
        .bottomActions(isShown: true) { Button(T("common.close"), action: onClose).buttonStyle(PillStyle()) }
    }
}
