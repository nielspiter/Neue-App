import SwiftUI
import UIKit

/// Große Zahl zum Tippen mit der Tastatur des iPhones, laufend mit Tausenderzeichen. Ein eigenes Feld, weil nur UIKit die Schreibmarke
/// an ihrer Ziffer halten kann; gerechnet wird in `AmountTyping`. Es ist so breit wie der Platz: So rollt darin nie etwas zur Seite.
struct MRAmountEntry: UIViewRepresentable {
    let label: String
    let identifier: String
    /// Ohne Tausenderzeichen.
    @Binding var raw: String
    @Binding var isTyping: Bool
    let size: CGFloat
    var typing = AmountTyping()

    static func font(_ size: CGFloat) -> UIFont { MRFace.light.ui(size) }

    /// Enge Laufweite wie die große Zahl, aber nicht hinter der letzten Ziffer: Sonst stünde die Schreibmarke in ihr.
    static func styled(_ text: String, size: CGFloat, color: UIColor) -> NSAttributedString {
        let out = NSMutableAttributedString(string: text, attributes: [.font: font(size), .foregroundColor: color])
        if out.length > 1 { out.addAttribute(.kern, value: size * MRType.figure.tracking, range: NSRange(location: 0, length: out.length - 1)) }
        return out
    }

    static func width(_ text: String, size: CGFloat) -> CGFloat { styled(text, size: size, color: .black).size().width }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField()
        field.keyboardType = .decimalPad
        field.delegate = context.coordinator
        field.tintColor = UIColor(MR.ac)
        field.accessibilityLabel = label
        field.accessibilityIdentifier = identifier
        context.coordinator.refresh(field)
        return field
    }

    func updateUIView(_ field: UITextField, context: Context) {
        let coordinator = context.coordinator
        coordinator.entry = self
        coordinator.refresh(field)
        guard isTyping != field.isFirstResponder else { return }
        // Nicht mitten im Aufbau der Seite.
        Task { @MainActor in coordinator.follow(field) }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextField, context: Context) -> CGSize? {
        let wide = proposal.width ?? 200
        return CGSize(width: wide.isFinite ? wide : 200, height: Self.font(size).lineHeight)
    }

    @MainActor
    final class Coordinator: NSObject, UITextFieldDelegate {
        var entry: MRAmountEntry
        private var raw: String?
        private var size: CGFloat = 0

        init(_ entry: MRAmountEntry) { self.entry = entry }

        /// Neuer Wert von außen: Marke ans Ende. Nur eine andere Schriftgröße: Sie bleibt, wo sie ist.
        func refresh(_ field: UITextField) {
            guard raw != entry.raw || size != entry.size else { return }
            var place: Int?
            if raw == entry.raw, let range = field.selectedTextRange { place = field.offset(from: field.beginningOfDocument, to: range.start) }
            show(entry.raw, at: place, in: field)
        }

        func follow(_ field: UITextField) {
            if entry.isTyping {
                if !field.isFirstResponder, field.window != nil { field.becomeFirstResponder() }
            } else if field.isFirstResponder {
                field.resignFirstResponder()
            }
        }

        private func show(_ new: String, at place: Int?, in field: UITextField) {
            raw = new
            size = entry.size
            field.font = MRAmountEntry.font(size)
            field.attributedPlaceholder = MRAmountEntry.styled("0", size: size, color: UIColor(MR.mute))
            field.attributedText = MRAmountEntry.styled(entry.typing.shown(new), size: size, color: UIColor(MR.ink))
            guard let place, let position = field.position(from: field.beginningOfDocument, offset: place) else { return }
            field.selectedTextRange = field.textRange(from: position, to: position)
        }

        /// Jede Eingabe läuft hier durch; das Feld selbst ändert nie etwas.
        func textField(_ field: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
            guard let next = entry.typing.edit(field.text ?? "", range, string) else { return false }
            show(next.raw, at: entry.typing.position(next.caret, in: entry.typing.shown(next.raw)), in: field)
            if entry.raw != next.raw { entry.raw = next.raw }
            return false
        }

        func textFieldDidBeginEditing(_ field: UITextField) { if !entry.isTyping { entry.isTyping = true } }

        func textFieldDidEndEditing(_ field: UITextField) { if entry.isTyping { entry.isTyping = false } }
    }
}
