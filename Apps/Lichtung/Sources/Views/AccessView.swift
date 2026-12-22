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
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    PageHead(kicker: nil, title: T("access.title"))
                    Text(T("access.body")).textRole(.body).foregroundStyle(LStyle.fg)
                    VStack(alignment: .leading, spacing: 18) {
                        row(T("access.b1")) { DemoThumb(look: DemoLook(head: "OS 211 VIE-BER")) }
                        row(T("access.b2")) { DemoThumb(look: DemoLook(palette: 5)) }
                        row(T("access.b3")) {
                            Image(systemName: "checkmark").font(.system(size: 20, weight: .semibold)).foregroundStyle(LStyle.ac)
                                .frame(maxWidth: .infinity, maxHeight: .infinity).background(LStyle.ac2)
                        }
                    }
                    if store.access == .denied {
                        Text(T("access.denied")).textRole(.body).foregroundStyle(LStyle.fg)
                            .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                            .background(RoundedRectangle(cornerRadius: LStyle.smallRadius, style: .continuous).fill(LStyle.ac2))
                    } else {
                        Text(T("access.limited")).textRole(.note).foregroundStyle(LStyle.mute)
                    }
                }
                .padding(.horizontal, LStyle.gutter)
                .padding(.top, 32)
                .padding(.bottom, 20)
            }
            // Knöpfe fest unten, wie auf den Seiten davor und danach.
            buttons
                .padding(.horizontal, LStyle.gutter)
                .padding(.top, 10)
                .padding(.bottom, 16)
        }
        .lichtBackground()
    }

    private var buttons: some View {
        VStack(spacing: 10) {
            if store.access == .denied {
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
    }

    /// Kleines Beispiel links, ein Satz rechts.
    private func row<Picture: View>(_ text: String, @ViewBuilder picture: () -> Picture) -> some View {
        HStack(alignment: .center, spacing: 14) {
            picture()
                .frame(width: 52, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: LStyle.smallRadius, style: .continuous))
                .accessibilityHidden(true)
            Text(text).textRole(.body).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }
}
