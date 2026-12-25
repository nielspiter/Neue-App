import SwiftUI
import UIKit

/// Eingabefeld für die Adresse des Fernsehers. Die Zahlentastatur von iOS zeigt je nach Sprache ein Komma statt des Punkts; darum bringt das
/// Feld seine eigene mit: dieselben großen Ziffern, unten links der Punkt. Einfügen, Auswählen und eine Tastatur mit Kabel gehen wie überall.
struct AddressField: UIViewRepresentable {
    @Binding var text: String
    @Binding var isActive: Bool
    let points: CGFloat
    let label: String
    let example: String
    let onSubmit: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> PadTextField {
        let field = PadTextField()
        field.delegate = context.coordinator
        field.addTarget(context.coordinator, action: #selector(Coordinator.changed(_:)), for: .editingChanged)
        field.autocorrectionType = .no
        field.autocapitalizationType = .none
        field.spellCheckingType = .no
        field.adjustsFontSizeToFitWidth = true
        field.minimumFontSize = 14
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        field.inputView = AddressPad(field: field)
        return field
    }

    func updateUIView(_ field: PadTextField, context: Context) {
        context.coordinator.parent = self
        if field.text != text { field.text = text }
        let font = UIFont.monospacedDigitSystemFont(ofSize: points, weight: .medium)
        if field.font != font { field.font = font }
        field.textColor = UIColor(Palette.ink)
        field.tintColor = UIColor(Palette.blue)
        field.attributedPlaceholder = NSAttributedString(string: example, attributes: [.foregroundColor: UIColor(Palette.hint), .font: font])
        field.accessibilityLabel = label
        field.wantsFocus = isActive
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: PadTextField, context: Context) -> CGSize? {
        CGSize(width: min(proposal.width ?? 200, 600), height: ceil(points * 1.3))
    }

    @MainActor
    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: AddressField
        init(_ parent: AddressField) { self.parent = parent }

        /// Ein eingefügtes oder getipptes Komma wird still zum Punkt.
        @objc func changed(_ field: UITextField) {
            let raw = field.text ?? "", clean = LocalNet.typed(raw)
            if clean != raw { field.text = clean }
            if parent.text != clean { parent.text = clean }
        }

        func textFieldDidBeginEditing(_ field: UITextField) { if !parent.isActive { parent.isActive = true } }
        func textFieldDidEndEditing(_ field: UITextField) { if parent.isActive { parent.isActive = false } }

        func textFieldShouldReturn(_ field: UITextField) -> Bool {
            parent.onSubmit()
            return false
        }
    }
}

/// Bekommt die Tastatur, sobald es auf dem Bildschirm ist.
final class PadTextField: UITextField {
    var wantsFocus = false { didSet { if wantsFocus != oldValue { takeFocus() } } }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        takeFocus()
    }

    private func takeFocus() {
        guard wantsFocus, window != nil, !isFirstResponder else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self, self.wantsFocus, self.window != nil else { return }
            self.becomeFirstResponder()
        }
    }
}

/// Ziffern, Punkt und Löschen; Löschen wiederholt beim Festhalten.
final class AddressPad: UIInputView, UIInputViewAudioFeedback {
    static let rows = [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], [".", "0", ""]]

    private weak var field: UITextField?
    private var timer: Timer?
    var enableInputClicksWhenVisible: Bool { true }

    init(field: UITextField) {
        self.field = field
        super.init(frame: CGRect(x: 0, y: 0, width: 320, height: 240), inputViewStyle: .keyboard)
        allowsSelfSizing = true
        translatesAutoresizingMaskIntoConstraints = false
        let grid = UIStackView(arrangedSubviews: Self.rows.map(line))
        grid.axis = .vertical
        grid.spacing = 7
        grid.distribution = .fillEqually
        grid.translatesAutoresizingMaskIntoConstraints = false
        addSubview(grid)
        NSLayoutConstraint.activate([
            grid.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            grid.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor, constant: 7),
            grid.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor, constant: -7),
            grid.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor, constant: -8),
            grid.heightAnchor.constraint(equalToConstant: 4 * 50 + 3 * 7)
        ])
    }

    required init?(coder: NSCoder) { super.init(coder: coder) }

    private func line(_ keys: [String]) -> UIView {
        let row = UIStackView(arrangedSubviews: keys.map(key))
        row.spacing = 7
        row.distribution = .fillEqually
        return row
    }

    private func key(_ word: String) -> UIView {
        let button = PadKey(type: .custom)
        button.layer.cornerRadius = 12
        button.layer.cornerCurve = .continuous
        button.backgroundColor = UIColor(Palette.padKey)
        button.tintColor = UIColor(Palette.ink)
        button.setTitleColor(UIColor(Palette.ink), for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 28, weight: .medium)
        if word.isEmpty {
            button.setImage(UIImage(systemName: "delete.left", withConfiguration: UIImage.SymbolConfiguration(pointSize: 22, weight: .medium)), for: .normal)
            button.accessibilityLabel = T("pad.delete")
            button.addAction(UIAction { [weak self] _ in self?.beginErasing() }, for: .touchDown)
            button.addAction(UIAction { [weak self] _ in self?.stop() }, for: [.touchUpInside, .touchUpOutside, .touchCancel])
        } else {
            button.setTitle(word, for: .normal)
            button.addAction(UIAction { [weak self] _ in self?.tap(word) }, for: .touchUpInside)
        }
        return button
    }

    private func tap(_ word: String) {
        UIDevice.current.playInputClick()
        field?.insertText(word)
        field?.sendActions(for: .editingChanged)
    }

    private func erase() {
        UIDevice.current.playInputClick()
        field?.deleteBackward()
        field?.sendActions(for: .editingChanged)
    }

    private func beginErasing() {
        erase()
        timer?.invalidate()
        let next = Timer(fire: Date().addingTimeInterval(0.5), interval: 0.1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.erase() }
        }
        RunLoop.main.add(next, forMode: .common)
        timer = next
    }

    private func stop() { timer?.invalidate(); timer = nil }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil { stop() }
    }
}

/// Gedrückt etwas blasser.
private final class PadKey: UIButton {
    override var isHighlighted: Bool { didSet { alpha = isHighlighted ? 0.45 : 1 } }
}
