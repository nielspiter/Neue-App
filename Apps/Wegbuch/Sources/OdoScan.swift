import Foundation
import ImageIO
import SwiftUI
import UIKit
import Vision

/// Tacho-Foto: den Kilometerstand aus erkannten Textzeilen wählen. Reine Regel ohne Gerät, deshalb testbar.
/// Das Foto selbst wird nur auf dem iPhone gelesen (Apple Vision), nicht gespeichert und nicht gesendet.
enum OdoRead {
    /// Höchstens so viele km über dem erwarteten Stand gilt eine Zahl als „passend“.
    static let window: Double = 5_000

    /// Eine Zahl aus dem Foto.
    struct Candidate: Equatable {
        var value: Double
        /// Stellen ohne führende Nullen.
        var digits: Int
        /// Hatte Nachkommastellen (z. B. Tageskilometer „123.4“), deshalb nachrangig.
        var decimal: Bool
        var confidence: Float
    }

    /// Wahrscheinlichster Tachostand aus Vision-Zeilen (Text, Sicherheit 0…1).
    /// Mit `hint` (letzter bekannter Stand): die Zahl, die am nächsten darüber liegt (höchstens +5.000 km);
    /// sonst irgendeine Zahl nicht darunter (ein Tacho läuft nicht rückwärts). Ohne `hint`: die längste Zahl,
    /// bei Gleichstand die sicherste. Nichts Passendes: nil.
    static func pick(_ lines: [(String, Float)], hint: Double?) -> Double? {
        var all: [Candidate] = []
        for (text, confidence) in lines {
            all += candidates(in: text, confidence: confidence)
        }
        guard !all.isEmpty else { return nil }
        if let hint {
            let near = all.filter { $0.value >= hint && $0.value <= hint + window }
            if let best = near.min(by: { closer($0, $1, to: hint) }) { return best.value }
            let above = all.filter { $0.value >= hint }
            return above.min(by: ranksBefore)?.value
        }
        return all.min(by: ranksBefore)?.value
    }

    /// `a` liegt näher am erwarteten Stand als `b` (Gleichstand: ganze Zahl vor Kommazahl, dann sicherer).
    private static func closer(_ a: Candidate, _ b: Candidate, to hint: Double) -> Bool {
        let da = a.value - hint
        let db = b.value - hint
        if da != db { return da < db }
        if a.decimal != b.decimal { return !a.decimal }
        return a.confidence > b.confidence
    }

    /// Reihenfolge ohne erwarteten Stand: ganze Zahl vor Kommazahl, mehr Stellen, sicherer, größer.
    private static func ranksBefore(_ a: Candidate, _ b: Candidate) -> Bool {
        if a.decimal != b.decimal { return !a.decimal }
        if a.digits != b.digits { return a.digits > b.digits }
        if a.confidence != b.confidence { return a.confidence > b.confidence }
        return a.value > b.value
    }

    /// Alle Zahlen mit 3 bis 7 Ziffern in einer Zeile. Leerzeichen, schmale Leerzeichen und Tausenderpunkte werden
    /// entfernt; ein Komma oder Punkt mit nicht genau drei Ziffern dahinter gilt als Dezimalstelle und wird abgeschnitten.
    static func candidates(in text: String, confidence: Float) -> [Candidate] {
        let spaces: Set<Character> = ["\u{00A0}", "\u{2009}", "\u{202F}", "\u{2007}", "\t"]
        let normalized = String(text.map { spaces.contains($0) ? " " : $0 })
        let allowed: Set<Character> = [".", ",", " ", "'"]
        // Abschnitte aus Ziffern und Trennzeichen; Buchstaben, Doppelpunkt, Grad usw. trennen.
        var chunks: [String] = []
        var current = ""
        for ch in normalized {
            if ch.isASCII && (ch.isNumber || allowed.contains(ch)) {
                current.append(ch)
            } else {
                chunks.append(current)
                current = ""
            }
        }
        chunks.append(current)

        var variants: [String] = []
        for chunk in chunks {
            let trimmed = chunk.trimmingCharacters(in: .whitespaces)
            guard trimmed.contains(where: { $0.isNumber }) else { continue }
            variants.append(trimmed)
            let parts = trimmed.split(separator: " ").map(String.init)
            if parts.count > 1 {
                variants += parts
                // „48 215 123.4“: benachbarte Teile wie „48“ + „215“ zusammen (Tausender mit Leerzeichen).
                for i in 0..<(parts.count - 1) {
                    let first = parts[i]
                    let second = parts[i + 1]
                    if first.count <= 3, second.count == 3, first.allSatisfy({ $0.isNumber }), second.allSatisfy({ $0.isNumber }) {
                        variants.append(first + second)
                    }
                }
            }
        }

        var result: [Candidate] = []
        for variant in variants {
            if let candidate = parse(variant, confidence: confidence) { result.append(candidate) }
        }
        return result
    }

    private static func parse(_ raw: String, confidence: Float) -> Candidate? {
        var text = raw.replacingOccurrences(of: " ", with: "")
        var decimal = false
        if let sep = text.lastIndex(where: { $0 == "." || $0 == "," }) {
            let after = text[text.index(after: sep)...]
            if after.isEmpty {
                text = String(text[..<sep])
            } else if after.count != 3 {
                decimal = true
                text = String(text[..<sep])
            }
        }
        let digits = text.filter { $0 != "." && $0 != "," && $0 != "'" }
        guard digits.count >= 3, digits.count <= 7, digits.allSatisfy({ $0.isASCII && $0.isNumber }),
              let value = Double(digits) else { return nil }
        let significant = String(Int(value)).count
        return Candidate(value: value, digits: significant, decimal: decimal, confidence: confidence)
    }
}

/// Texterkennung auf dem Gerät (Apple Vision, genau). Kein Netz, das Bild wird nicht gespeichert.
enum OdoScanner {
    static func read(image: UIImage) async -> [(String, Float)] {
        guard let cgImage = image.cgImage else { return [] }
        let orientation = cgOrientation(image.imageOrientation)
        return await Task.detached(priority: .userInitiated) { () -> [(String, Float)] in
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = false
            do {
                try VNImageRequestHandler(cgImage: cgImage, orientation: orientation, options: [:]).perform([request])
            } catch {
                return []
            }
            var lines: [(String, Float)] = []
            for observation in request.results ?? [] {
                for candidate in observation.topCandidates(3) {
                    lines.append((candidate.string, candidate.confidence))
                }
            }
            return lines
        }.value
    }

    private static func cgOrientation(_ orientation: UIImage.Orientation) -> CGImagePropertyOrientation {
        switch orientation {
        case .up: return .up
        case .down: return .down
        case .left: return .left
        case .right: return .right
        case .upMirrored: return .upMirrored
        case .downMirrored: return .downMirrored
        case .leftMirrored: return .leftMirrored
        case .rightMirrored: return .rightMirrored
        @unknown default: return .up
        }
    }
}

/// Kamera (im Simulator ohne Kamera: Fotomediathek). Das Bild wird nur an den Aufrufer gereicht, nicht gesichert.
struct CameraPicker: UIViewControllerRepresentable {
    let onImage: (UIImage?) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onImage: onImage) }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        picker.allowsEditing = false
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onImage: (UIImage?) -> Void

        init(onImage: @escaping (UIImage?) -> Void) {
            self.onImage = onImage
        }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            onImage(info[.originalImage] as? UIImage)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            onImage(nil)
        }
    }
}

/// Knopf „Tacho fotografieren“: Foto aufnehmen, Zahl auf dem Gerät lesen, ins Feld setzen. Gespeichert wird erst
/// mit dem vorhandenen Sichern-Knopf; der Hinweis („Gelesen: … – bitte prüfen“) steht in `note`.
struct OdoScanButton: View {
    @Binding var value: Double?
    let hint: Double?
    @Binding var note: String?
    var iconOnly = false
    @State private var picking = false
    @State private var busy = false

    init(value: Binding<Double?>, hint: Double?, note: Binding<String?>, iconOnly: Bool = false) {
        self._value = value
        self.hint = hint
        self._note = note
        self.iconOnly = iconOnly
    }

    var body: some View {
        Button {
            note = nil
            picking = true
        } label: {
            if busy {
                ProgressView().frame(maxWidth: iconOnly ? nil : .infinity, minHeight: iconOnly ? 44 : 54)
            } else if iconOnly {
                Image(systemName: "camera.viewfinder")
                    .font(.system(size: 21, weight: .regular))
                    .foregroundStyle(W.acText)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            } else {
                HStack(spacing: 8) {
                    Image(systemName: "camera.viewfinder").font(.system(size: 19, weight: .regular))
                    Text(T("odo.scan")).weg(.bodyStrong)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(W.soft, in: RoundedRectangle(cornerRadius: 27, style: .continuous))
                .contentShape(Rectangle())
            }
        }
        .buttonStyle(.borderless)
        .foregroundStyle(W.fg)
        .disabled(busy)
        .accessibilityLabel(T("odo.scan"))
        .fullScreenCover(isPresented: $picking) {
            CameraPicker { image in
                picking = false
                if let image { read(image) }
            }
            .ignoresSafeArea()
        }
    }

    private func read(_ image: UIImage) {
        busy = true
        Task {
            let lines = await OdoScanner.read(image: image)
            busy = false
            if let found = OdoRead.pick(lines, hint: hint) {
                value = found
                note = T("odo.scan.read", found.odo)
            } else {
                note = T("odo.scan.none")
            }
        }
    }
}

/// Eigene Zeile mit Knopf und Hinweis darunter (unter `DigitCells`).
struct OdoScanRow: View {
    @Binding var value: Double?
    let hint: Double?
    @State private var note: String?

    init(value: Binding<Double?>, hint: Double?) {
        self._value = value
        self.hint = hint
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            OdoScanButton(value: $value, hint: hint, note: $note)
            if let note { Text(note).wegNote() }
        }
    }
}
