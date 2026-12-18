import SwiftUI
import LocalAuthentication

/// Sichtschutz und App-Sperre (Video-Auswertung: Leitbild zeigt „Beträge verbergen“ und App-Sperre beim Start).
/// Beides bleibt auf dem Gerät; ausgeschaltet ist das Standardverhalten.
enum MRPrivacy {
    /// Beträge als „•••“ zeigen (z. B. in Bus und Bahn).
    static let hideKey = "mr.hideAmounts"
    /// Beim Öffnen Face ID, Touch ID oder den iPhone-Code verlangen.
    static let lockKey = "mr.appLock"

    static var hidden: Bool { UserDefaults.standard.bool(forKey: hideKey) }
    static let mask = "•••"

    /// Kann dieses iPhone die App sperren (Code oder Biometrie eingerichtet)?
    static var canLock: Bool {
        var error: NSError?
        return LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
    }

    /// Fragt Face ID / Touch ID / Code ab.
    @MainActor
    static func unlock() async -> Bool {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else { return true }
        do {
            return try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: T("lock.reason"))
        } catch {
            return false
        }
    }
}

/// Deckt die App ab, solange sie gesperrt ist; entsperrt beim Öffnen von selbst.
struct MRLockGate<Content: View>: View {
    @AppStorage(MRPrivacy.lockKey) private var lockOn = false
    @Environment(\.scenePhase) private var phase
    @State private var locked = true
    @State private var asking = false
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        ZStack {
            content
            if lockOn && locked {
                lockScreen
                    .transition(.opacity)
            }
        }
        .task { if lockOn { await ask() } else { locked = false } }
        .onChange(of: phase) { _, new in
            guard lockOn else { return }
            if new == .background { locked = true }
            if new == .active && locked { Task { await ask() } }
        }
        .onChange(of: lockOn) { _, on in if on { locked = false } }
    }

    private var lockScreen: some View {
        VStack(spacing: 18) {
            Spacer()
            MRIcon(glyph: .lock, size: 30).foregroundStyle(MR.ac)
            Text(T("lock.title")).mr(.titleSmall).foregroundStyle(MR.ink)
            Button {
                Task { await ask() }
            } label: {
                Text(T("lock.unlock")).mr(.bodyStrong).foregroundStyle(MR.ac)
                    .frame(minHeight: 44)
            }
            .buttonStyle(.plain)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(MR.bg.ignoresSafeArea())
        .accessibilityElement(children: .contain)
    }

    @MainActor
    private func ask() async {
        guard !asking else { return }
        asking = true
        let ok = await MRPrivacy.unlock()
        asking = false
        withAnimation(.easeOut(duration: 0.2)) { locked = !ok }
    }
}
