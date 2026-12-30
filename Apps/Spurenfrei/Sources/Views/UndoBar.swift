import SwiftUI
import PhotoCore

/// Über der Menüleiste: was gerade gelöscht wurde und „Rückgängig“. Läuft nicht ab; das Kreuz nimmt es weg.
struct UndoBar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let undo = UndoCenter.shared

    init() {}

    var body: some View {
        ZStack {
            if let offer = undo.offer {
                bar(offer)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                    .id(offer.id)
            }
        }
        .clipped()
        .animation(.easeOut(duration: 0.25), value: undo.offer?.id)
    }

    private func bar(_ offer: UndoCenter.Offer) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                label(offer.text).lineLimit(1)
                Spacer(minLength: 0)
                undoButton
                close
            }
            // Große Schrift, lange Namen: Der Satz bekommt seine eigene Zeile.
            VStack(alignment: .leading, spacing: 0) {
                label(offer.text)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                HStack(spacing: 12) {
                    undoButton
                    Spacer(minLength: 0)
                    close
                }
            }
        }
        .padding(.leading, AppLayout.edge)
        .padding(.trailing, 10)
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.paper)
        .overlay(alignment: .top) { Rectangle().fill(Palette.dots).frame(height: 1) }
        .onAppear {
            guard undo.shouldAnnounce() else { return }
            AccessibilityNotification.Announcement("\(offer.text). \(T("undo.action"))").post()
        }
    }

    private func label(_ text: String) -> some View {
        Text(text).font(.callout).foregroundStyle(Palette.ink)
    }

    private var undoButton: some View {
        Button {
            Haptics.tick()
            undo.undo()
        } label: {
            Text(T("undo.action"))
                .font(.callout.weight(.semibold))
                .foregroundStyle(Palette.petrol)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("undo.action")
    }

    private var close: some View {
        Button { undo.clear() } label: {
            Image(systemName: "xmark")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Palette.secondaryInk)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
        .accessibilityIdentifier("undo.close")
    }
}

extension View {
    /// Zeile „Rückgängig“ unter dem Inhalt eines Reiters, direkt über der Menüleiste.
    func undoBar() -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) { UndoBar() }
    }

    /// Vergrößert nur die Tippfläche (mindestens 44 Punkt), das Aussehen bleibt.
    func tapArea(_ extra: CGFloat) -> some View {
        contentShape(Rectangle().inset(by: -extra))
    }
}

/// Signaturmoment: Der Prüfbeleg mit der eigenen Zutatenliste läuft direkt nach dem Foto von oben nach unten heraus, wie
/// frisch gedruckt. Das Urteil steht vom ersten Augenblick an da. Einmal, unter einer halben Sekunde, sperrt nichts;
/// mit „Bewegung reduzieren“ und bei gespeicherten Prüfungen steht der Beleg sofort ganz da.
struct ReceiptPrint: ViewModifier {
    let isFresh: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isOut = false

    /// So viel vom Beleg ist sofort zu sehen: mindestens Kopf und Urteil.
    static let headHeight: CGFloat = 260
    static let duration: Double = 0.45

    private var isWhole: Bool { !isFresh || reduceMotion || isOut }

    func body(content: Content) -> some View {
        content
            .mask(alignment: .top) {
                // Seitlich und unten mit Luft, damit der Schatten des Papiers nicht abgeschnitten wird.
                GeometryReader { geo in
                    let full: CGFloat = geo.size.height + 40
                    Rectangle().frame(height: isWhole ? full : min(ReceiptPrint.headHeight, full))
                }
                .padding(.horizontal, -20)
                .padding(.top, -20)
            }
            .onAppear {
                guard isFresh, !isOut else { return }
                if reduceMotion {
                    isOut = true
                } else {
                    withAnimation(.easeOut(duration: ReceiptPrint.duration)) { isOut = true }
                }
            }
    }
}
