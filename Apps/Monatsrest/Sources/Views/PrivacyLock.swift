import SwiftUI
import UIKit
import Observation
import LocalAuthentication
import PhotoCore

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

/// App-Sperre. Das Sperrbild liegt in einem eigenen Fenster über allem, auch über offenen Blättern und Vollbildern.
/// Schon beim Wechsel in den App-Umschalter deckt es die Beträge ab.
@MainActor
@Observable
final class AppLock {
    static let shared = make()

    /// Erst nach Face ID, Touch ID oder Code wieder offen.
    private(set) var isLocked: Bool
    /// Nur abgedeckt, solange die App nicht vorn ist.
    private(set) var isCovered = false
    @ObservationIgnored private(set) var window: UIWindow?
    @ObservationIgnored private var isAsking = false
    /// Je Rückkehr fragt die App nur einmal von selbst; danach nur über „Entsperren“ (sonst käme die Frage endlos).
    @ObservationIgnored private var hasAsked = false
    @ObservationIgnored private let check: @MainActor () async -> Bool

    init(check: @escaping @MainActor () async -> Bool = { await MRPrivacy.unlock() }) {
        self.check = check
        isLocked = Self.isOn
    }

    /// Bildschirmfotos zeigen das Sperrbild selbst: Dort bleibt die Abfrage des iPhones aus.
    private static func make() -> AppLock {
        #if DEBUG
        if UserDefaults.standard.object(forKey: "shotStage") != nil { return AppLock(check: { false }) }
        #endif
        return AppLock()
    }

    static var isOn: Bool { UserDefaults.standard.bool(forKey: MRPrivacy.lockKey) }
    var isShowing: Bool { Self.isOn && (isLocked || isCovered) }

    func willResign() {
        isCovered = true
        refresh()
    }

    func didEnterBackground() {
        isLocked = Self.isOn
        hasAsked = false
        refresh()
    }

    func didBecomeActive() async {
        isCovered = false
        refresh()
        guard isShowing, !hasAsked else { return }
        await unlock()
    }

    func unlock() async {
        guard Self.isOn, isLocked, !isAsking else { return }
        isAsking = true
        hasAsked = true
        let ok = await check()
        isAsking = false
        if ok { isLocked = false }
        refresh()
    }

    /// Schalter im Profil. Einschalten gelingt nur, wenn sich die App auch wieder öffnen lässt.
    func turn(on: Bool) async {
        guard on != Self.isOn else { return }
        if on {
            guard await check() else { return }
        }
        UserDefaults.standard.set(on, forKey: MRPrivacy.lockKey)
        isLocked = false
        refresh()
    }

    private func refresh() {
        guard isShowing else {
            window?.isHidden = true
            window = nil
            return
        }
        guard window == nil else { return }
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let scene = scenes.first(where: { $0.activationState != .background }) ?? scenes.first else { return }
        MRKeyboard.dismiss()
        let cover = UIWindow(windowScene: scene)
        cover.windowLevel = .alert + 1
        cover.rootViewController = UIHostingController(rootView: LockScreen(lock: self))
        cover.isHidden = false
        window = cover
    }
}

/// Verbindet die Sperre mit dem Ablauf der App. Bis zum ersten Entsperren steht das Sperrbild auch an Stelle der Seiten.
struct MRLockGate<Content: View>: View {
    @AppStorage(MRPrivacy.lockKey) private var lockOn = false
    @ViewBuilder let content: () -> Content
    private var lock: AppLock { AppLock.shared }

    init(@ViewBuilder content: @escaping () -> Content) { self.content = content }

    var body: some View {
        ZStack {
            content()
            if lockOn && lock.isLocked { LockScreen(lock: lock) }
        }
        .task { await lock.didBecomeActive() }
        // Ohne Umweg über `scenePhase`: Das Bild für den App-Umschalter entsteht gleich danach.
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in lock.willResign() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in lock.didEnterBackground() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in Task { await lock.didBecomeActive() } }
    }
}

/// Sperrbild, gebaut wie die Begrüßung: Titel, Satz, die Restlinie ohne Zahlen und ein Knopf.
struct LockScreen: View {
    let lock: AppLock
    @AppStorage(MRAppearance.key) private var appearance = 0
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let large = typeSize.isAccessibilitySize
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    MRTitle(T("lock.title")).padding(.horizontal, MRGrid.margin)
                    Text(T("lock.reason")).mr(.text).foregroundStyle(MR.sub).mrWrap()
                        .padding(.horizontal, MRGrid.margin)
                        .padding(.top, 8)
                    RampSketch().frame(height: MRGrid.sketch(large: large)).padding(.top, 24)
                }
                .padding(.top, MRGrid.top)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            MRFoot(line: false) {
                // Im App-Umschalter nur die Fläche, kein Knopf.
                Button { Task { await lock.unlock() } } label: { Text(T("lock.unlock")) }
                    .buttonStyle(MRButtonStyle())
                    .opacity(lock.isLocked ? 1 : 0)
                    .accessibilityHidden(!lock.isLocked)
                    .accessibilityIdentifier("unlock")
            }
        }
        .mrScreen()
        .preferredColorScheme(MRAppearance.scheme(appearance))
    }
}
