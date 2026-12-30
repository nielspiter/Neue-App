import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// D199 (Stufe 2): die eine Rückgängig-Leiste. Karte im Stil der neuen Oberfläche (`style.card`, Rand
/// `style.cardBorder`), links Symbol und Satz, rechts „Rückgängig“ (mind. 44 pt), unten ein dünner Zeitbalken.
/// Steht 8 Sekunden (`UndoBar.seconds`). Mit VoiceOver wird die Aktion angesagt, und die Leiste bleibt stehen, bis man
/// sie schließt; bei „Bewegung reduzieren“ kein Zeitbalken. Erscheint nur am obersten Ort (Reiter-Ansicht oder Blatt).
@MainActor
struct UndoBarView: View {
    /// Abstand nach unten: über der Menüleiste mit dem Foto-Knopf (96) oder im Blatt (16).
    var bottomPadding: CGFloat = 96

    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @State private var hostID = UUID()
    private var bar: UndoBar { UndoBar.shared }
    private var style: SurfaceStyle { SurfaceStyle.current }
    /// Bleibt stehen, bis man schließt: VoiceOver (genug Zeit, WCAG 2.2.1) und Bildschirmfotos (`-holdBars YES`).
    private var keepsOpen: Bool { voiceOver || ScreenshotSupport.holdsBars }

    var body: some View {
        ZStack(alignment: .bottom) {
            // Immer da (auch ohne Leiste), damit sich dieser Ort an- und abmeldet.
            Color.clear
                .frame(width: 0, height: 0)
                .accessibilityHidden(true)
                .onAppear { bar.addHost(hostID) }
                .onDisappear { bar.removeHost(hostID) }
            if let action = bar.pending, bar.isTopHost(hostID) {
                content(action)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .task(id: action.token) { await waitForDeadline(action) }
            }
        }
        .animation(UIAccessibility.isReduceMotionEnabled ? nil : Animation.snappy, value: bar.pending?.token)
        .onChange(of: scenePhase) { _, phase in
            // App geht in den Hintergrund: ausstehendes Löschen ausführen, damit nichts halb gelöscht liegen bleibt.
            if phase == .background { bar.commitPending() }
        }
    }

    private func content(_ action: UndoBar.Action) -> some View {
        let shape = RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous)
        return VStack(spacing: 0) {
            HStack(spacing: style.spacing.s) {
                Image(systemName: symbol(action.kind))
                    .foregroundColor(style.secondaryText.color)
                    .accessibilityHidden(true)
                Text(action.text)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: style.spacing.s)
                if let title = action.secondaryTitle, let secondary = action.secondary {
                    Button {
                        Haptics.tap()
                        secondary()
                        Z2Motion.change(.snappy) { bar.close(action.token) }
                    } label: {
                        Text(title)
                            .font(.subheadline)
                            .foregroundColor(style.secondaryText.color)
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .buttonStyle(.plain)
                }
                Button {
                    Z2Haptics.play(.undo)  // GP-0085 (D255): war Haptics.tap(), jetzt über die zentrale Zuordnung
                    Z2Motion.change(.snappy) { bar.undo(in: context) }
                } label: {
                    Text(T("ns.saved.undo"))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(style.primaryText.color)
                        .frame(minWidth: 44, minHeight: 44)
                }
                .buttonStyle(.plain)
                if keepsOpen {
                    Button {
                        Z2Motion.change(.snappy) { bar.commitPending() }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.footnote.weight(.semibold))
                            .foregroundColor(style.secondaryText.color)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.close"))
                }
            }
            .padding(.horizontal, style.spacing.m)
            if !keepsOpen && !reduceMotion {
                ProgressView(timerInterval: action.startedAt...action.deadline, countsDown: true,
                             label: { EmptyView() }, currentValueLabel: { EmptyView() })
                    .progressViewStyle(.linear)
                    .tint(style.secondaryText.color)
                    .padding(.horizontal, style.spacing.m)
                    .padding(.bottom, style.spacing.xs)
                    .accessibilityHidden(true)
            }
        }
        .background(style.card.color, in: shape)
        .overlay(shape.strokeBorder(style.cardBorder.color, lineWidth: 1))
        .padding(.horizontal, style.spacing.m)
        .padding(.bottom, bottomPadding)
    }

    private func symbol(_ kind: UndoBar.Kind) -> String {
        switch kind {
        case .added: return "checkmark.circle"
        case .deleted: return "trash"
        case .changed: return "pencil"
        }
    }

    /// Ansage für VoiceOver, sonst bis zur Frist warten und abschließen.
    private func waitForDeadline(_ action: UndoBar.Action) async {
        if voiceOver {
            UIAccessibility.post(notification: .announcement, argument: T("ns.undo.a11y", action.text))
        }
        if keepsOpen { return }
        let wait: Double = bar.remaining(now: Date())
        try? await Task.sleep(nanoseconds: UInt64(wait * 1_000_000_000))
        guard !Task.isCancelled, bar.pending?.token == action.token else { return }
        Z2Motion.change(.snappy) { _ = bar.expire(now: Date().addingTimeInterval(0.05)) }
    }
}

extension View {
    /// D199: die eine Rückgängig-Leiste unten, nur bei Stufe 2 auf der neuen Oberfläche. Für Blätter, die sonst die
    /// Leiste der Reiter-Ansicht verdecken würden; ohne Stufe 2 unverändert.
    @MainActor @ViewBuilder func undoBarInSheet() -> some View {
        if UndoBar.isActive() {
            overlay(alignment: .bottom) { UndoBarView(bottomPadding: 16) }
        } else {
            self
        }
    }
}
