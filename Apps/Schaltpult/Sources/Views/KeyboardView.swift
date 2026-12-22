import SwiftUI

/// „Schreiben & Wischen auf einem Blatt“ (Platz 1): Schreibzeile oben, Rasterfläche darunter.
/// Wischen = Pfeil, Tippen = OK. Lautstärke bleibt am Rand.
struct KeyboardView: View {
    @Environment(TVStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var sent = false
    @State private var sending = false
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                FieldTitle(text: T("kb.write"))
                if store.current?.brand.canType == false {
                    Text(T("kb.notSupported")).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                HStack(spacing: 8) {
                    TextField(T("kb.placeholder"), text: $text)
                        .focused($focused)
                        .submitLabel(.send)
                        .onSubmit(send)
                        .font(StyleFont.text(18))
                        .foregroundStyle(Palette.ink)
                        .padding(.horizontal, 14).frame(minHeight: 52)
                        .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.keyRadius, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
                    PultKey(T("kb.send"), lit: !text.isEmpty) { send() }.frame(width: 96).disabled(sending)
                }
                }
                if store.current?.brand == .androidTV {
                    Text(T("kb.atvHint")).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                if sent { Text(T("kb.sent")).font(StyleFont.text(15)).foregroundStyle(Palette.ok).frame(maxWidth: .infinity, alignment: .leading) }
                if let e = store.lastError { Text(T(e.messageKey)).font(StyleFont.text(15)).foregroundStyle(Palette.warn) }
                FieldTitle(text: T("kb.pad"))
                HStack(alignment: .top, spacing: 12) {
                    pad
                    VStack(spacing: 8) {
                        PultKey("", symbol: "plus", height: 80, repeats: true) { store.press(.volumeUp) }.accessibilityLabel(T("key.volUp"))
                        PultKey("", symbol: "speaker.slash", height: 60) { store.press(.mute) }.accessibilityLabel(T("key.mute"))
                        PultKey("", symbol: "minus", height: 80, repeats: true) { store.press(.volumeDown) }.accessibilityLabel(T("key.volDown"))
                    }
                    .frame(width: 64)
                }
                HStack(spacing: 8) {
                    PultKey(T("key.back"), symbol: "arrow.uturn.backward") { store.press(.back) }
                    PultKey(T("key.home"), symbol: "house") { store.press(.home) }
                    PultKey("", symbol: "playpause") { store.press(.play) }.accessibilityLabel(T("key.play"))
                }
            }
            .padding(16)
            .stellwerkBackground()
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button(T("common.done")) { dismiss() }.foregroundStyle(Palette.accent) } }
        }
        .presentationDetents([.large])
    }

    /// Rasterfläche: Wischen in eine Richtung = ein Pfeil, Tippen = OK.
    private var pad: some View {
        Canvas { ctx, size in
            let step: CGFloat = 24
            var x: CGFloat = 0
            while x <= size.width { ctx.fill(Path(CGRect(x: x, y: 0, width: 1, height: size.height)), with: .color(Palette.hair)); x += step }
            var y: CGFloat = 0
            while y <= size.height { ctx.fill(Path(CGRect(x: 0, y: y, width: size.width, height: 1)), with: .color(Palette.hair)); y += step }
        }
        .frame(maxWidth: .infinity, minHeight: 240)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
        .overlay(Text(T("kb.padHint")).font(StyleFont.label(13)).foregroundStyle(Palette.sub))
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 18).onEnded { v in
            let dx = v.translation.width, dy = v.translation.height
            if abs(dx) > abs(dy) { store.press(dx > 0 ? .right : .left) } else { store.press(dy > 0 ? .down : .up) }
        })
        .onTapGesture { store.press(.ok) }
        .accessibilityElement()
        .accessibilityLabel(T("kb.pad"))
        .accessibilityAction(named: T("key.up")) { store.press(.up) }
        .accessibilityAction(named: T("key.down")) { store.press(.down) }
        .accessibilityAction(named: T("key.left")) { store.press(.left) }
        .accessibilityAction(named: T("key.right")) { store.press(.right) }
        .accessibilityAction { store.press(.ok) }
    }

    private func send() {
        guard !text.isEmpty, !sending else { return }
        sending = true
        sent = false
        Task {
            // „Gesendet“ erst, wenn der Fernseher den Text angenommen hat; sonst bleibt er stehen.
            sent = await store.type(text)
            if sent { text = "" }
            sending = false
        }
    }
}
