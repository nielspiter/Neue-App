import SwiftUI
import UIKit
import PhotoCore

/// Fotozugriff erklären und erfragen. Steht nach der Begrüßung und in jedem Bereich, solange der Zugriff fehlt.
struct AccessView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.openURL) private var openURL
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Nach der Begrüßung: weiter in die App. In den Bereichen: nil.
    var onContinue: (() -> Void)? = nil
    /// Im Durchgang (Vollbild): schließen.
    var onClose: (() -> Void)? = nil

    var body: some View {
        let close = onClose.map { action in AnyView(RoundButton(symbol: "xmark", label: T("action.close"), action: action)) }
        LPage(title: "", head: .bare, trailing: close, foot: AnyView(buttons), hasMenu: onContinue == nil && onClose == nil) {
            if store.access == .denied && LookVariant.shown(lookRaw) == .bold { BoldAccessDenied() } else { explained }
        }
    }

    private var explained: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("access.title")).lFont(.title).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T("access.body")).lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8).padding(.bottom, 20)
            ThinRule()
            PictureRow(text: T("access.b1")) { DemoThumb(look: DemoLook(head: "OS 211 VIE-BER")) }
            ThinRule()
            PictureRow(text: T("access.b2")) { DemoThumb(look: DemoLook(palette: DemoMotif.beach)) }
            ThinRule()
            PictureRow(text: T("access.b3")) {
                DemoThumb(look: DemoLook(palette: DemoMotif.bread)).verdict(.goes)
            }
            ThinRule()
            Text(T(store.access == .denied ? "access.denied" : "access.limited"))
                .lFont(store.access == .denied ? .strong : .small)
                .foregroundStyle(store.access == .denied ? LStyle.fg : LStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 16)
        }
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
                    .buttonStyle(LButtonStyle(kind: store.hasAccess ? .filled : .soft))
            }
        }
    }
}

/// Bild links, ein Satz rechts; bei Bedienhilfen-Schrift untereinander.
struct PictureRow<Picture: View>: View {
    let text: String
    var opens = false
    @ViewBuilder let picture: () -> Picture
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 16))
        HStack(spacing: 8) {
            layout {
                picture().frame(width: 76, height: 60).pictureEdge(LStyle.thumbRadius).accessibilityHidden(true)
                Text(text).lFont(.body).foregroundStyle(LStyle.fg).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            if opens { Chevron() }
        }
        .padding(.vertical, 12)
        .frame(minHeight: 84)
        .contentShape(Rectangle())
    }
}
