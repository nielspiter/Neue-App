import SwiftUI
import PhotoCore

/// Ein Schritt zu einem brauchbaren Foto. Reine Regel, getestet.
enum RetakeStep: String, CaseIterable, Identifiable {
    case light, stand, clothes, alone

    var id: String { rawValue }

    var text: String {
        switch self {
        case .light: return T("issue.step.light")
        case .stand: return T("issue.step.stand")
        case .clothes: return T("issue.step.clothes")
        case .alone: return T("issue.step.alone")
        }
    }

    /// Drei Schritte, der Grund zuerst. `nil` bei einem Schutzhinweis: Dort hilft kein besseres Foto, es bleibt die bisherige Seite.
    static func steps(for issue: String) -> [RetakeStep]? {
        switch issue {
        case "looks_underage", "pregnancy": return nil
        case "too_dark": return [.light, .stand, .clothes]
        case "clothing_hides_body": return [.clothes, .stand, .light]
        case "several_people": return [.alone, .stand, .light]
        default: return [.stand, .light, .clothes]
        }
    }
}

/// Unbrauchbares Foto in der neuen Gestaltung (`LookVariant.bold`): der Grund als Überschrift, so steht das iPhone richtig, drei Schritte.
struct UnusablePhotoPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    /// Hinweis der Auswertung zu genau diesem Foto, oft leer.
    let note: String
    let steps: [RetakeStep]
    let onRetake: () -> Void
    /// `nil` = Dieses Foto taugt auch als Erinnerung nicht.
    let onSaveOnly: (() -> Void)?
    let onClose: () -> Void

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: 12) {
                    PageTitle(title)
                    Spacer(minLength: 0)
                    CloseButton(action: onClose)
                }
                Text(T("result.notCounted")).font(.body).foregroundStyle(Ink.sub).padding(.top, 4)
                if isLarge { buttons.padding(.top, 20) }
                // In größter Schrift sagen es die Schritte; die Zeichnung nähme ihnen den Platz.
                if !isLarge { SetupSketch().padding(.top, 20) }
                if !note.isEmpty { Text(note).font(.body).foregroundStyle(Ink.text).padding(.top, 16) }
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                        line(index + 1, step.text, isFirst: index == 0)
                    }
                }
                .padding(.top, 18)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, FormLayout.margin)
            .padding(.top, 9)
            .padding(.bottom, 28)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !isLarge {
                buttons
                    .padding(.horizontal, FormLayout.margin)
                    .padding(.top, 10)
                    .padding(.bottom, 6)
                    .background(Ink.ground)
                    .softEdge()
            }
        }
        .coversStatusBar()
    }

    private var buttons: some View {
        VStack(spacing: 2) {
            Button(T("result.retake"), action: onRetake).buttonStyle(.formMain)
            if let onSaveOnly { Button(T("camera.saveOnly"), action: onSaveOnly).buttonStyle(.formText) }
        }
        .frame(maxWidth: .infinity)
    }

    /// Der erste Schritt ist der, an dem dieses Foto gescheitert ist: gefüllter Kreis, halbfett.
    private func line(_ number: Int, _ text: String, isFirst: Bool) -> some View {
        HStack(alignment: .center, spacing: 14) {
            Text(verbatim: "\(number)")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(isFirst ? Ink.onText : Ink.text)
                .frame(width: 28, height: 28)
                .background(isFirst ? Ink.text : Ink.ground, in: Circle())
                .overlay { Circle().strokeBorder(isFirst ? Ink.text : Ink.lineOld, lineWidth: 1.8) }
                .accessibilityHidden(true)
            Text(text).font(.body.weight(isFirst ? .semibold : .regular)).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(number). \(text)")
    }
}
