import SwiftUI

/// Hinweis über allen Seiten, wenn gespeicherte Daten nicht lesbar waren oder die letzte Änderung nicht gesichert ist.
struct StorageNotice: View {
    @Environment(BillingStore.self) private var store

    var body: some View {
        if case .damaged(let backup) = store.loadProblem {
            notice(title: T("storage.damaged.title"), message: T("storage.damaged.message")) {
                ShareLink(item: backup) { Text(T("storage.damaged.share")) }
                    .buttonStyle(OutlinePillStyle())
                Button(T("storage.damaged.ok")) { withAnimation { store.acknowledgeLoadProblem() } }
                    .buttonStyle(OutlinePillStyle())
            }
        } else if store.saveFailed, store.loadProblem == nil {
            notice(title: T("storage.unsaved.title"), message: T("storage.unsaved.message")) {
                Button(T("storage.retry")) { store.retrySaving() }
                    .buttonStyle(OutlinePillStyle())
            }
        }
    }

    private func notice<Buttons: View>(title: String, message: String, @ViewBuilder buttons: () -> Buttons) -> some View {
        let row = buttons()
        return VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: "exclamationmark.triangle.fill")
                .font(.app(.subheadline, .semibold))
                .foregroundStyle(Palette.alert)
            Text(message)
                .font(.app(.footnote))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { row }
                VStack(alignment: .leading, spacing: 8) { row }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Palette.card.ignoresSafeArea(edges: .top))
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.edge).frame(height: 1) }
        .accessibilityElement(children: .contain)
    }
}

/// Die Datei mit den Rechnungen ist da, aber gerade nicht lesbar: erklären und noch einmal versuchen, nichts anzeigen, was leer aussieht.
struct StorageUnavailableView: View {
    @Environment(BillingStore.self) private var store

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Image(systemName: "lock.doc")
                    .font(.app(.largeTitle))
                    .foregroundStyle(Palette.muted)
                    .accessibilityHidden(true)
                Text(T("storage.unavailable.title")).font(.app(.title3, .semibold))
                Text(T("storage.unavailable.message")).font(.app(.body)).foregroundStyle(Palette.muted)
                Button(T("storage.retry")) { store.retryLoading() }
                    .buttonStyle(InkPillStyle())
            }
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center)
            .padding(24)
            .frame(maxWidth: .infinity)
            .padding(.top, 80)
        }
        .background(Palette.canvas.ignoresSafeArea())
    }
}
