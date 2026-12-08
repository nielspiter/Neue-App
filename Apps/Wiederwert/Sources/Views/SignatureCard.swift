import SwiftUI
import PhotoCore

/// WW-0094 (nur mit `NewSurface.isOn`): einmalige Frage im Stapel nach dem festen Satz am Ende jedes Inserats.
/// Regeln in `ListingSignature`. Ohne eigene Animation; Wechsel über `WWMotion`.
struct SignatureCard: View {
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
                HStack(spacing: 12) {
                    Button(T("signature.save")) {
                        ListingSignature.save(text)
                        WWMotion.change { onDone() }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(ListingSignature.clean(text).isEmpty)
                    Button(T("signature.none")) {
                        ListingSignature.decline()
                        WWMotion.change { onDone() }
                    }
                    .buttonStyle(.bordered)
                }
                .frame(minHeight: PremiumMetrics.tapTarget)
            }
        }
    }
}

/// WW-0094: Zeile im Profil zum Ändern des Satzes.
struct SignatureSettingRow: View {
    @AppStorage(ListingSignature.key) private var stored = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("signature.profile")).textRole(.body)
            TextField(T("signature.placeholder"), text: Binding(get: { stored },
                                                                  set: { stored = ListingSignature.clean($0) }), axis: .vertical)
                .lineLimit(1...3)
                .textRole(.note)
            Text(T("signature.profile.note")).textRole(.note).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
