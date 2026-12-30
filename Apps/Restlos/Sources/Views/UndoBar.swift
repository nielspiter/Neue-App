import SwiftUI
import PhotoCore

/// Über der Menüleiste: was gerade passiert ist und „Rückgängig“. Läuft nicht ab; das Kreuz nimmt es weg.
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
                if let step = offer.rescue { RescueRing(step: step) }
                label(offer.text).lineLimit(1)
                Spacer(minLength: 0)
                undoButton
                close
            }
            // Große Schrift, lange Namen: Der Satz bekommt seine eigene Zeile.
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 12) {
                    if let step = offer.rescue { RescueRing(step: step) }
                    label(offer.text).lineLimit(3).fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 8)
                HStack(spacing: 12) {
                    undoButton
                    Spacer(minLength: 0)
                    close
                }
            }
        }
        .padding(.leading, Kitchen.edge)
        .padding(.trailing, 10)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Kitchen.surface)
        .overlay(alignment: .top) { Rectangle().fill(Kitchen.line).frame(height: 1) }
        .onAppear {
            guard undo.shouldAnnounce() else { return }
            AccessibilityNotification.Announcement("\(offer.text). \(T("undo.action"))").post()
        }
    }

    private func label(_ text: String) -> some View {
        Text(text).font(.callout).foregroundStyle(Kitchen.ink)
    }

    private var undoButton: some View {
        Button {
            Haptics.tick()
            undo.undo()
        } label: {
            Text(T("undo.action"))
                .font(.callout.weight(.semibold))
                .foregroundStyle(Kitchen.ink)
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
                .foregroundStyle(Kitchen.secondary)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
        .accessibilityIdentifier("undo.close")
    }
}

/// Signaturmoment: Der grüne Ring von „Gerettet“ füllt sich im selben Moment um das Stück, das gerade gerettet wurde, und
/// die Zahl darin geht mit. Einmal, unter einer halben Sekunde, sperrt nichts; mit „Bewegung reduzieren“ steht er gleich
/// auf dem neuen Stand.
struct RescueRing: View {
    let step: RescueStep
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var filled = false
    @ScaledMetric(relativeTo: .callout) private var size: CGFloat = 36

    init(step: RescueStep) {
        self.step = step
    }

    var body: some View {
        let shown: Double = filled ? step.to : step.from
        let number: Int = filled ? step.after : step.before
        ZStack {
            Circle().stroke(Kitchen.savedFill, lineWidth: 4)
            Circle()
                .trim(from: 0, to: CGFloat(shown))
                .stroke(Kitchen.saved, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text(String(number))
                .font(.system(.footnote, design: .rounded, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(Kitchen.saved)
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(5)
        }
        .frame(width: size, height: size)
        .padding(2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("progress.of", step.after, step.goal))
        .onAppear {
            guard !filled else { return }
            if reduceMotion {
                filled = true
            } else {
                withAnimation(.easeOut(duration: 0.45)) { filled = true }
            }
        }
    }
}

extension View {
    /// Zeile „Rückgängig“ unter dem Inhalt eines Reiters, direkt über der Menüleiste.
    func undoBar() -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) { UndoBar() }
    }
}
