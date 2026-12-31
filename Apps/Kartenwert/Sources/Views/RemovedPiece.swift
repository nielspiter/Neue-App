import SwiftUI
import SwiftData
import PhotoCore

/// Das zuletzt entfernte Stück. Solange die Leiste „Rückgängig“ zu sehen ist, liegt hier eine vollständige Kopie samt Fotos und Preisen.
@MainActor
@Observable
final class RemovedPiece {
    static let shared = RemovedPiece()

    enum Kept {
        case card(CollectedCard)
        case coin(CollectedCoin)
    }

    private(set) var kept: Kept?
    /// Jede Entfernung zählt weiter: So beginnt die Zeit für „Rückgängig“ von vorn.
    private(set) var turn = 0

    /// So lange steht die Leiste da. Mit VoiceOver bleibt sie, bis der Nutzer sie schließt.
    static let time: Duration = .seconds(10)

    var name: String {
        switch kept {
        case .card(let card)?: return card.name
        case .coin(let coin)?: return coin.name
        case nil: return ""
        }
    }

    /// Entfernt die Karte und behält eine Kopie. `false`: Das ging nicht, sie liegt noch in der Sammlung.
    @discardableResult
    func remove(_ card: CollectedCard, from context: ModelContext, save: SaveTrouble.Save = SaveTrouble.standard) -> Bool {
        guard !card.isDeleted, card.modelContext != nil else { return false }
        let copy = CollectedCard(copying: card)
        guard SaveTrouble.delete([card], from: context, save: save) else { return false }
        keep(.card(copy))
        return true
    }

    @discardableResult
    func remove(_ coin: CollectedCoin, from context: ModelContext, save: SaveTrouble.Save = SaveTrouble.standard) -> Bool {
        guard !coin.isDeleted, coin.modelContext != nil else { return false }
        let copy = CollectedCoin(copying: coin)
        guard SaveTrouble.delete([coin], from: context, save: save) else { return false }
        keep(.coin(copy))
        return true
    }

    private func keep(_ piece: Kept) {
        kept = piece
        turn += 1
    }

    /// Legt das Stück unverändert zurück. Geht das nicht, bleibt die Kopie hier und die Zeit für „Rückgängig“ beginnt von vorn.
    @discardableResult
    func restore(in context: ModelContext, save: SaveTrouble.Save = SaveTrouble.standard) -> Bool {
        let isBack: Bool
        switch kept {
        case .card(let card)?: isBack = SaveTrouble.insert(CollectedCard(copying: card), into: context, save: save)
        case .coin(let coin)?: isBack = SaveTrouble.insert(CollectedCoin(copying: coin), into: context, save: save)
        case nil: return false
        }
        if isBack { kept = nil } else { turn += 1 }
        return isBack
    }

    func forget() { kept = nil }
}

extension ModelContext {
    /// Erst die Seite schließen, dann entfernen: Sonst liest die ausblendende Seite ein Stück, das es nicht mehr gibt.
    @MainActor
    func removeAfterClosing(_ card: CollectedCard) {
        afterClosing { RemovedPiece.shared.remove(card, from: self) }
    }

    @MainActor
    func removeAfterClosing(_ coin: CollectedCoin) {
        afterClosing { RemovedPiece.shared.remove(coin, from: self) }
    }

    @MainActor
    private func afterClosing(_ remove: @escaping @MainActor () -> Bool) {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            // Liste und Ordner dahinter schließen die Lücke sichtbar.
            let isGone = withAnimation(UIAccessibility.isReduceMotionEnabled ? nil : .easeInOut(duration: 0.3)) { remove() }
            guard isGone else { return }
            UIAccessibility.post(notification: .announcement, argument: T("removed.line", RemovedPiece.shared.name))
        }
    }
}

/// Leiste über dem unteren Rand: „„Pharos Ignis“ entfernt“, Rückgängig, Schließen.
private struct RemovedBar: ViewModifier {
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.dynamicTypeSize) private var typeSize
    private let removed = RemovedPiece.shared

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if removed.kept != nil {
                    bar.padding(.horizontal, 12).padding(.bottom, 10).transition(.opacity)
                }
            }
            .task(id: removed.turn) {
                guard removed.kept != nil, !voiceOver, !ScreenshotSupport.showsRemoved else { return }
                try? await Task.sleep(for: RemovedPiece.time)
                guard !Task.isCancelled else { return }
                close()
            }
    }

    private var bar: some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 8))
        return HStack(alignment: .center, spacing: 0) {
            layout {
                Text(T("removed.line", removed.name))
                    .font(KWStyle.body(15, relativeTo: .subheadline))
                    .lineLimit(isLarge ? 3 : 2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button { undo() } label: {
                    Text(T("removed.undo"))
                        .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
                        .padding(.horizontal, isLarge ? 0 : 8)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .fixedSize(horizontal: !isLarge, vertical: false)
            }
            Button { close() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.close"))
        }
        .foregroundStyle(KWStyle.onFg)
        .padding(.leading, 18)
        .padding(.trailing, 4)
        .padding(.vertical, 6)
        .background(KWStyle.fg, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .accessibilityElement(children: .contain)
    }

    private func undo() {
        let isBack = withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) { removed.restore(in: context) }
        if isBack { Haptics.success() }
    }

    private func close() {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { removed.forget() }
    }
}

extension View {
    /// Zeigt nach dem Entfernen eines Stücks „Rückgängig“.
    func kwRemovedBar() -> some View { modifier(RemovedBar()) }
}
