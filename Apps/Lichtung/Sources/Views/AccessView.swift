import SwiftUI
import UIKit
import PhotoCore

/// Fotozugriff erklären und erfragen. Steht nach dem Fragebogen und in jedem Bereich, solange der Zugriff fehlt.
struct AccessView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.openURL) private var openURL
    /// Nach dem Fragebogen: weiter in die App. In den Bereichen: nil.
    var onContinue: (() -> Void)? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PageHead(kicker: T("access.kicker"), title: T("access.title"))
                Text(T("access.body")).textRole(.body).foregroundStyle(LStyle.fg)
                VStack(alignment: .leading, spacing: 0) {
                    row("1", T("access.b1"))
                    row("2", T("access.b2"))
                    row("3", T("access.b3"), last: true)
                }
                .lCard(padding: 4)
                Text(T("access.limited")).textRole(.note).foregroundStyle(LStyle.mute)

                if store.access == .denied {
                    Text(T("access.denied")).textRole(.body).foregroundStyle(LStyle.ac)
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    } label: { Text(T("access.settings")).frame(maxWidth: .infinity) }
                    .buttonStyle(LButtonStyle())
                } else if !store.hasAccess {
                    Button {
                        Task {
                            await store.requestAccess()
                            if store.hasAccess { onContinue?() }
                        }
                    } label: { Text(T("access.allow")).frame(maxWidth: .infinity) }
                    .buttonStyle(LButtonStyle())
                }
                if let onContinue, store.hasAccess || store.access == .denied {
                    Button(action: onContinue) { Text(T("access.continue")).frame(maxWidth: .infinity) }
                        .buttonStyle(LButtonStyle(kind: store.hasAccess ? .filled : .outline))
                }
            }
            .padding(LStyle.gutter)
        }
        .lichtBackground()
    }

    private func row(_ n: String, _ text: String, last: Bool = false) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(n).lFont(.mono(13, .bold)).foregroundStyle(LStyle.ac)
            Text(text).textRole(.body).foregroundStyle(LStyle.fg)
            Spacer(minLength: 0)
        }
        .padding(12)
        .overlay(alignment: .bottom) { if !last { ThinRule().padding(.horizontal, 12) } }
    }
}
