import SwiftUI
import PhotoCore

/// WW-0094 (nur mit `NewSurface.isOn`): einmalige Frage im Stapel nach dem festen Satz am Ende jedes Inserats.
/// Regeln in `ListingSignature`. Ohne eigene Animation; Wechsel über `WWMotion`.
struct SignatureCard: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let onDone: () -> Void
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("signature.ask.title")).textRole(.bodyStrong)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(T("signature.ask.body")).textRole(.note).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
                TextField(T("signature.placeholder"), text: $text, axis: .vertical)
                    .lineLimit(1...3)
                    .focused($focused)
                    .textRole(.body)
                    .onChange(of: text) { _, new in
                        if new.count > ListingSignature.maxLength { text = String(new.prefix(ListingSignature.maxLength)) }
                    }
                // WW-0131: Knöpfe der neuen Oberfläche, bei größter Schrift untereinander.
                LargeType.buttonRow(dynamicTypeSize) {
                    Button(T("signature.save")) {
                        ListingSignature.save(text)
                        WWMotion.change { onDone() }
                    }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                    .disabled(ListingSignature.clean(text).isEmpty)
                    Button(T("signature.none")) {
                        ListingSignature.decline()
                        WWMotion.change { onDone() }
                    }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
                }
                .frame(minHeight: PremiumMetrics.tapTarget)
            }
        }
    }
}

/// WW-0094: Zeile im Profil zum Ändern des Satzes.
struct SignatureSettingRow: View {
    @AppStorage(ListingSignature.key) private var stored = ""
    /// WW-0130: Beim Tippen nur Länge begrenzen (Leerzeichen am Ende bleiben, sonst lässt sich kein zweites Wort tippen);
    /// bereinigt wird beim Verlassen des Felds.
    @State private var draft: String?
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("signature.profile")).textRole(.body)
            TextField(T("signature.placeholder"), text: Binding(get: { draft ?? stored },
                                                                  set: { draft = ListingSignature.typing($0) }), axis: .vertical)
                // WW-0271 (Bedienhilfen-Prüfung „Hit area is too small“, `SwiftUI.VerticalTextView` im Profil, hell und
                // dunkel): Einzeilig war das Feld in der Zusatz-Schrift nur etwa 16 hoch. Die Tippfläche wird mindestens 44
                // hoch, das Feld bleibt optisch einzeilig (höchstens drei Zeilen wie bisher; Prüfung: kein Dauer-Dreizeiler).
                .lineLimit(1...3)
                .padding(.vertical, 14)  // Tippfläche des Felds selbst (nicht nur ein Rahmen darum) etwa 44 hoch
                .textRole(.note)
                .focused($focused)
                .onChange(of: focused) { _, isFocused in
                    if !isFocused { commit() }
                }
                .onDisappear(perform: commit)
            Text(T("signature.profile.note")).textRole(.note).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func commit() {
        guard let draft else { return }
        stored = ListingSignature.clean(draft)
        self.draft = nil
    }
}
