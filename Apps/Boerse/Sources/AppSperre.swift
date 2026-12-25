import SwiftUI
import UIKit
import LocalAuthentication

/// App-Sperre mit Face ID, Touch ID oder Gerätecode (Einstellung unter „Ich“). Nichts verlässt das iPhone.
enum AppSperre {
    static let key = "appLockEnabled"

    /// Ob das Gerät überhaupt eine Sperre anbietet (Code gesetzt).
    static var verfuegbar: Bool {
        LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: nil)
    }

    static func entsperren() async -> Bool {
        let kontext = LAContext()
        guard kontext.canEvaluatePolicy(.deviceOwnerAuthentication, error: nil) else { return true }
        return (try? await kontext.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: T("lock.reason"))) ?? false
    }
}

/// Stand der Sperre, für die ganze App gemeinsam.
@MainActor
@Observable
final class SperrStand {
    static let shared = SperrStand()

    private(set) var gesperrt = false
    private var pruefe = false
    private var fenster: UIWindow?

    /// Sichtbar gesperrt (Fenster liegt über allem, auch über offenem „Erfassen“, Kamera und Bezahlseite).
    var istAbgedeckt: Bool { fenster?.isHidden == false }

    /// Beim Start: gesperrt beginnen, wenn die Einstellung an ist.
    func beginne(aktiv: Bool) {
        guard aktiv else { return }
        sperre()
        Task { await entsperren() }
    }

    func wechsel(_ phase: ScenePhase, aktiv: Bool) {
        guard aktiv else {
            gesperrt = false
            decke(auf: true)
            return
        }
        if phase == .background { sperre() }
        if phase == .active, gesperrt { Task { await entsperren() } }
    }

    func entsperren() async {
        guard !pruefe else { return }
        pruefe = true
        defer { pruefe = false }
        if await AppSperre.entsperren() {
            gesperrt = false
            decke(auf: true)
        }
    }

    private func sperre() {
        gesperrt = true
        decke(auf: false)
    }

    /// Eigenes Fenster über der App: Eine Ansicht innerhalb der App läge unter jedem Vollbild.
    private func decke(auf: Bool) {
        if auf {
            fenster?.isHidden = true
            fenster = nil
            return
        }
        guard fenster == nil, let szene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else { return }
        let neu = UIWindow(windowScene: szene)
        neu.windowLevel = .alert + 1
        neu.rootViewController = UIHostingController(rootView: SperrAnsicht())
        neu.isHidden = false
        fenster = neu
    }
}

/// Was man sieht, solange die App gesperrt ist.
struct SperrAnsicht: View {
    var body: some View {
        VStack(spacing: 28) {
            zettel
            Titel(T("lock.title"), rang: .abschnitt).multilineTextAlignment(.center)
        }
        .padding(.horizontal, stil.rand)
        .padding(.top, 40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(T("lock.unlock")) { Task { await SperrStand.shared.entsperren() } }
                .buttonStyle(HauptTaste())
                .frame(maxWidth: 640)
                .seitenFuss(linie: false)
        }
        .background(stil.grund.ignoresSafeArea())
    }

    /// Ein Beleg ohne eine einzige Zahl: drei Zeilen als Striche, auf der mittleren der Marker.
    private var zettel: some View {
        VStack(spacing: 8) {
            Capsule().fill(stil.linie).frame(height: 8)
            Markerstrich().fill(stil.markeZeile).frame(height: Markerlage.hoehe).padding(.horizontal, -Markerlage.zeile.width)
            Capsule().fill(stil.linie).frame(height: 8)
        }
        .padding(.horizontal, 21)
        .frame(width: 200, height: 102)
        .background(stil.papier, in: RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous).strokeBorder(stil.papierRand, lineWidth: 1))
        .accessibilityHidden(true)
    }
}

/// Sperrt beim Wechsel in den Hintergrund und beim Start.
struct SperrSchicht: ViewModifier {
    @AppStorage(AppSperre.key) private var aktiv = false
    @Environment(\.scenePhase) private var phase

    func body(content: Content) -> some View {
        content
            .onAppear { SperrStand.shared.beginne(aktiv: aktiv) }
            .onChange(of: phase) { _, neu in SperrStand.shared.wechsel(neu, aktiv: aktiv) }
    }
}

extension View {
    func appSperre() -> some View { modifier(SperrSchicht()) }
}
