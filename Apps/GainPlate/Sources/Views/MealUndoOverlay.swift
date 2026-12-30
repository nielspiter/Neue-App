import SwiftUI
import SwiftData
import PhotoCore

/// Leiste über der Menüleiste nach dem Speichern eines Fotos oder dem Löschen im Tagebuch (G-18):
/// „Hähnchen mit Reis eingetragen · Rückgängig“. Verschwindet nach einigen Sekunden von selbst.
struct MealUndoOverlay: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    private var undo: MealUndo { MealUndo.shared }

    var body: some View {
        // D199: Stufe 2 auf der neuen Oberfläche zeigt die eine Rückgängig-Leiste (`UndoBar`); `MealUndo` meldet seine
        // Aktionen dort an. Stufe 1 unverändert.
        if UndoBar.isActive() {
            UndoBarView(bottomPadding: 96)
        } else {
            legacyBar
        }
    }

    private var legacyBar: some View {
        Group {
            if let pending = undo.pending {
                HStack(spacing: 10) {
                    Image(systemName: pending.kind == .saved ? "checkmark.circle.fill" : "trash")
                        .foregroundStyle(pending.kind == .saved ? AnyShapeStyle(.primary) : AnyShapeStyle(Color.surfaceSecondary))
                        .accessibilityHidden(true)
                    Text(pending.text)
                        .font(.footnote.weight(.semibold))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 8)
                    // „Ansehen“ (V1): Tagebuch an diesem Tag, Eintrag hervorgehoben.
                    if pending.kind == .saved, !pending.savedIDs.isEmpty, let day = pending.day {
                        Button {
                            Haptics.tap()
                            DiaryFocus.shared.show(day: day, highlight: pending.savedIDs)
                            TabRouter.shared.requestedTab = TabRouter.diaryTab
                            Z2Motion.change(.snappy) { undo.pending = nil }
                        } label: {
                            Text(T("book4.undo.show")).font(.footnote.weight(.semibold))
                                .frame(minHeight: 44)
                        }
                        .foregroundStyle(Color.surfaceSecondary)
                    }
                    Button {
                        Haptics.tap()
                        Z2Motion.change(.snappy) { undo.undo(in: context) }
                    } label: {
                        Text(T("nextcard.undo")).font(GPText.section.font)
                            .frame(minHeight: 44)
                    }
                    .foregroundStyle(.primary)
                }
                .padding(.horizontal, GPSpace.outer)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: GPRadius.card, style: .continuous))
                .shadow(color: .black.opacity(0.12), radius: 12, y: 4)
                .padding(.horizontal, 16)
                // Über der Menüleiste mit dem Foto-Knopf.
                .padding(.bottom, 96)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .task(id: pending.token) {
                    // Nur Bildschirmfotos (`-holdBars YES`): die Leiste bleibt stehen.
                    if ScreenshotSupport.holdsBars { return }
                    try? await Task.sleep(nanoseconds: UInt64(MealUndo.seconds * 1_000_000_000))
                    guard !Task.isCancelled, undo.pending?.token == pending.token else { return }
                    Z2Motion.change(.snappy) { undo.pending = nil }
                }
            }
        }
        .animation(UIAccessibility.isReduceMotionEnabled ? nil : Animation.snappy, value: undo.pending)
    }
}
