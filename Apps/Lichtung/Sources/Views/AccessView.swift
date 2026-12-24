import SwiftUI
import UIKit
import PhotoCore

/// Fotozugriff erklären und erfragen. Steht nach dem Fragebogen und in jedem Bereich, solange der Zugriff fehlt.
struct AccessView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.openURL) private var openURL
    /// Nach dem Fragebogen: weiter in die App. In den Bereichen: nil.
    var onContinue: (() -> Void)? = nil

    /// Im Durchgang (Vollbild): Kreuz zum Schließen.
    var onClose: (() -> Void)? = nil

    var body: some View {
        StatementPage(title: T("access.title"), trailing: onClose.map { AnyView(close($0)) }, allowsBack: false, foot: AnyView(buttons)) {
            Text(T("access.body")).textRole(.body).foregroundStyle(LStyle.sub).fixedSize(horizontal: false, vertical: true).padding(.top, 6)
            DashRule().padding(.top, 20)
            row(T("access.b1")) { DemoThumb(look: DemoLook(head: "OS 211 VIE-BER")) }
            DashRule()
            row(T("access.b2")) { DemoThumb(look: DemoLook(palette: 5)) }
            DashRule()
            row(T("access.b3")) {
                Image(systemName: "checkmark").font(.system(size: 20, weight: .semibold)).foregroundStyle(LStyle.link)
                    .frame(maxWidth: .infinity, maxHeight: .infinity).background(LStyle.ac2)
            }
            DashRule()
            Text(T(store.access == .denied ? "access.denied" : "access.limited"))
                .textRole(store.access == .denied ? .bodyStrong : .note)
                .foregroundStyle(store.access == .denied ? LStyle.fg : LStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 16)
        }
    }

    private func close(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: "xmark").font(.system(size: 16, weight: .semibold)).foregroundStyle(LStyle.fg)
                .frame(width: 44, height: 44, alignment: .trailing).contentShape(Rectangle())
        }
        .accessibilityLabel(T("action.close"))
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
                    // „Weiter“ und nicht „Erlauben“: Entschieden wird erst in der Abfrage von iOS (Apple 5.1.1 iv).
                } label: { Text(T("access.continue")).frame(maxWidth: .infinity) }
                .buttonStyle(LButtonStyle())
                .accessibilityIdentifier("access.ask")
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
                .frame(width: 48, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: LStyle.thumbRadius, style: .continuous))
                .accessibilityHidden(true)
            Text(text).textRole(.body).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 14)
    }
}
