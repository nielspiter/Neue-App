import SwiftUI
import PhotoCore

// Neue Gestaltung des Foto-Ergebnisses (`LookVariant.bold`): Das Bild steht oben, der Text darunter hat die ganze Breite.

/// Maße des Kopfes: höchstens ein Drittel der Seite. Das Foto führt, daneben steht nur, was erkannt wurde.
enum PlateSize {
    /// Sichtbare Höhe ohne Uhr und Home-Balken; darunter liegen iPhone SE und mini.
    static func isSmall(_ height: CGFloat) -> Bool { height > 0 && height < 740 }

    static func plate(_ height: CGFloat) -> CGFloat {
        guard height > 0 else { return 160 }
        if isSmall(height) { return height < 660 ? 112 : 128 }
        let grown: CGFloat = 168 + (height - 810) * 0.4
        return min(180, max(148, grown))
    }

    /// Weißer Rand um das Foto.
    static let ring: CGFloat = 5
    /// Der Teller steht neben Teilen und Schließen statt darunter: So weit rückt er unter den Platz der Tasten hinauf.
    static let rise: CGFloat = 46
    /// Abstand zwischen Teller und Text.
    static let gap: CGFloat = 14

    /// iPhones ohne Aussparung haben eine niedrige Statusleiste: Dort bleibt darunter Luft, sonst klebt der Kopf an der Uhr.
    static func air(_ safeTop: CGFloat) -> CGFloat { safeTop > 0 && safeTop < 30 ? 10 : 0 }

    /// Rechte Kante des Tellers mit Ring; links beginnt er auf der Kante des Textes.
    static func plateRight(_ plate: CGFloat) -> CGFloat { Pass.side + plate + 2 * ring }
}

/// Kopf der Seite: das Foto als Teller auf der Kante des Textes, daneben der Name des Gerichts. Das Urteil steht darunter über die ganze Breite.
struct PlateHeader: View {
    let photo: UIImage?
    /// Oberkante des Bildes.
    let top: CGFloat
    let plate: CGFloat
    /// Was erkannt wurde; ohne Namen steht der Teller allein.
    var name: String = ""
    /// Zweite, leise Zeile („Beispiel“).
    var note: String = ""
    /// So viel Platz brauchen Teilen und Schließen rechts über dem Namen.
    var clearance: CGFloat = 0

    var body: some View {
        HStack(alignment: .center, spacing: PlateSize.ring + PlateSize.gap) {
            PlatePhoto(image: photo, size: plate, ring: PlateSize.ring)
            if !name.isEmpty || !note.isEmpty {
                DishName(name: name, note: note).padding(.top, clearance)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, Pass.side + PlateSize.ring)
        .padding(.trailing, Pass.side)
        .padding(.top, top)
        .padding(.bottom, PlateSize.gap)
    }
}

/// Name neben dem Teller, so groß, dass kein Wort mitten im Wort umbricht. Lange Namen enden mit „…“, jede Zutat steht unten einzeln.
private struct DishName: View {
    let name: String
    let note: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            // Kurze Namen so groß wie die Frage darunter: Sie stehen als eigene Überschrift neben dem Teller.
            if name.count <= 24 {
                lines(22).frame(minWidth: widest(22), idealWidth: widest(22), maxWidth: .infinity, alignment: .leading)
            }
            lines(17).frame(minWidth: widest(17), idealWidth: widest(17), maxWidth: .infinity, alignment: .leading)
            lines(15).frame(minWidth: widest(15), idealWidth: widest(15), maxWidth: .infinity, alignment: .leading)
            lines(12).frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    private func lines(_ size: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            if !name.isEmpty {
                Text(name).font(Pass.body(size, bold: true)).foregroundStyle(Pass.ink).lineLimit(3)
            }
            if !note.isEmpty {
                Text(note).font(Pass.body(Self.noteSize(size))).foregroundStyle(Pass.mute)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    private static func noteSize(_ size: CGFloat) -> CGFloat { size > 17 ? 17 : size }

    /// Das längste Wort mit etwas Luft; nach einem Bindestrich darf die Zeile enden.
    private func widest(_ size: CGFloat) -> CGFloat {
        let bold: CGFloat = Self.longest(name, TextMass.scaled(size), .semibold)
        let plain: CGFloat = Self.longest(note, TextMass.scaled(Self.noteSize(size)), .regular)
        return ceil(max(bold, plain) * 1.06)
    }

    private static func longest(_ text: String, _ size: CGFloat, _ weight: UIFont.Weight) -> CGFloat {
        let words: [String] = text.replacingOccurrences(of: "-", with: "- ").split(separator: " ").map(String.init)
        return words.map { TextMass.width($0, size, weight) }.max() ?? 0
    }
}

/// Das Urteil so groß, wie es in eine Zeile passt; sonst in der kleinsten Größe über mehrere Zeilen.
struct BigVerdict: View {
    let text: String
    /// Von groß nach klein.
    let sizes: [CGFloat]

    var body: some View {
        ViewThatFits(in: .horizontal) {
            ForEach(sizes, id: \.self) { size in
                Text(text).font(Pass.head(size, relativeTo: .largeTitle)).lineLimit(1)
            }
            Text(text).font(Pass.head(sizes.last ?? 36, relativeTo: .largeTitle)).fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Pass.ink)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Kein Urteil möglich: erst die sichere Antwort, dann drei Schritte zum besseren Foto.
struct UnreadableHelp: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let photo: UIImage?
    /// Was der Dienst zum Foto sagt; oft leer.
    let note: String
    let isFood: Bool
    let topInset: CGFloat
    let plate: CGFloat
    let isSmall: Bool

    static let steps = ["scan.tip.1", "scan.tip.2", "scan.tip.3"]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if typeSize.isAccessibilitySize {
                Color.clear.frame(height: topInset + 8)
            } else {
                PlateHeader(photo: photo, top: topInset, plate: plate)
            }
            VStack(alignment: .leading, spacing: isSmall ? 10 : 14) {
                Text(T("result.unusable.title")).font(Pass.head(30, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
                    .accessibilityAddTraits(.isHeader)
                if isFood { Text(T("todo.ask")).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink) }
                if !note.isEmpty { Text(note).font(Pass.body(16)).foregroundStyle(Pass.ink) }
                Text(T("result.unusable.steps")).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute)
                ForEach(Array(Self.steps.enumerated()), id: \.offset) { index, key in
                    step(index + 1, T(key))
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Pass.side)
            .padding(.top, isSmall ? 4 : 10)
        }
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(verbatim: "\(number)")
                .font(Pass.capped(15, bold: true, upTo: .accessibilityMedium)).foregroundStyle(Pass.onButton)
                .padding(5)
                .frame(minWidth: 28, minHeight: 28)
                .background(Pass.button, in: Circle())
            Text(text).font(Pass.body(17)).foregroundStyle(Pass.ink)
        }
        .accessibilityElement(children: .combine)
    }
}
