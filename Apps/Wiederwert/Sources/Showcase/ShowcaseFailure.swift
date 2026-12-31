import SwiftUI
import PhotoCore

// Design „Schaufenster“, D4 (24.12.2026): Die Auswertung ist gescheitert oder das Foto passt nicht. Dieselbe Seite wie ein Teil: Foto
// in der Etikami-Form, in der Ecke noch kein Betrag, darunter was los ist, ein Hauptknopf. Der Ablauf (noch einmal, neues Foto)
// bleibt der des Kerns (`ScanFlowConfig.failurePage`).

/// Überschrift und Satz (reine Regel, testbar). Beides sagt auch VoiceOver an.
enum ScanFailedText {
    static func title(_ reason: PhotoCore.ScanFailure.Reason) -> String {
        if case .rejected(let rejection) = reason, let title = rejection.title { return title }
        return T("show.failed.title")
    }

    /// Dasselbe auf der Seite: jeder Satz in seiner Zeile.
    static func lines(_ reason: PhotoCore.ScanFailure.Reason) -> String { parts(reason).joined(separator: "\n") }

    /// Grund in einem kurzen Satz und dass nichts verbraucht ist.
    static func body(_ reason: PhotoCore.ScanFailure.Reason) -> String {
        Announce.sentences(parts(reason))
    }

    /// Der Satz zur unvollständigen Auswertung sagt schon selbst, dass kein Gratis-Teil gezählt wurde.
    private static func parts(_ reason: PhotoCore.ScanFailure.Reason) -> [String] {
        let first: String = cause(reason)
        return first == T("scan.incomplete.body") ? [first] : [first, T("show.failed.free")]
    }

    static func cause(_ reason: PhotoCore.ScanFailure.Reason) -> String {
        switch reason {
        case .rejected(let rejection): return rejection.tip
        case .analysis(.offline): return T("show.failed.offline")
        case .analysis(.server): return T("show.failed.server")
        case .analysis(let error): return error.errorDescription ?? T("show.failed.server")
        }
    }
}

struct ScanFailedPage: View {
    let page: ScanFailurePage
    /// „Selbst ausfüllen“; `nil` beim Prüfen eines fremden Angebots.
    var onManual: (() -> Void)? = nil
    @State private var photo: Data?
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    #if DEBUG
    /// Nur Belegbilder: `-shotRejected YES` (mit `-shotScan YES -shotError YES`) zeigt „kein Teil auf dem Foto“ statt des Dienstfehlers.
    private var shotRejected: Bool { UserDefaults.standard.bool(forKey: "shotRejected") }
    #else
    private var shotRejected: Bool { false }
    #endif

    private var reason: PhotoCore.ScanFailure.Reason {
        guard shotRejected else { return page.failure.reason }
        return .rejected(ScanRejection(title: T("result.none.title"), tip: T("result.none.body")))
    }
    private var retry: (() -> Void)? { shotRejected ? nil : page.retry }
    /// Im Belegbild ein viel zu naher Ausschnitt: ein Foto, auf dem wirklich kein Teil zu erkennen ist.
    private var image: UIImage {
        guard shotRejected, let whole = page.failure.image.cgImage else { return page.failure.image }
        let side = CGFloat(min(whole.width, whole.height)) * 0.22
        let rect = CGRect(x: CGFloat(whole.width) * 0.4, y: CGFloat(whole.height) * 0.45, width: side, height: side)
        return whole.cropping(to: rect).map { UIImage(cgImage: $0) } ?? page.failure.image
    }

    var body: some View {
        if LookVariant.shown(lookRaw) == .bold {
            BoldFailurePage(text: BoldFailureText(reason, keepsPhoto: retry != nil), photo: image,
                            retry: retry, retake: page.retake, close: page.close, onManual: onManual)
        } else {
            classic
        }
    }

    private var classic: some View {
        let style = SurfaceStyle.current
        let title = ScanFailedText.title(reason), text = ScanFailedText.body(reason)
        let large = typeSize.isAccessibilitySize
        return FoldPage(range: 130...560, ownHeight: large) {
            // Sehr große Schrift: Die leere Angabe stünde unter dem Foto und nähme dem Satz den Platz.
            PhotoCorner(data: photo, label: large ? nil : "– " + (BoerseCountry.current == .ch ? "CHF" : "€"), kind: .draft,
                        height: large ? LargePhoto.limit : nil, quiet: true)
                .accessibilityHidden(true)
                .padding(.horizontal, 12)
        } fold: {
            VStack(alignment: .leading, spacing: 7) {
                Balanced {
                    Text(title).font(.title.weight(.semibold)).foregroundStyle(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityAddTraits(.isHeader)
                Text(ScanFailedText.lines(reason)).font(.body).foregroundStyle(style.secondaryText.color)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 17)
            .padding(.horizontal, 20)
            .padding(.bottom, 14)
        } rest: {
            EmptyView()
        }
        .overlay(alignment: .top) { floating }
        .pageGround()
        .safeAreaInset(edge: .bottom, spacing: 0) { buttons }
        .task {
            let image = self.image
            photo = await Task.detached { image.jpegData(compressionQuality: 0.9) }.value
        }
        .onAppear { Announce.sayAfterTransition(Announce.sentences([title, text])) }
    }

    private var buttons: some View {
        BottomArea {
            Button(action: retry ?? page.retake) {
                ButtonText(retry == nil ? T("result.none.retake") : T("core.common.retry"),
                           short: retry == nil ? T("show.photo.retake") : nil)
            }
            .buttonStyle(SurfacePrimaryButtonStyle())
            .accessibilityIdentifier("failedRetry")
            if let onManual {
                Button(action: onManual) { ButtonText(T("manual.title")) }
                    .buttonStyle(QuietTextButtonStyle())
                    .accessibilityIdentifier("failedManual")
            }
        }
    }

    private var floating: some View {
        HStack {
            Button(action: page.close) { RoundIcon(systemImage: "xmark") }
                .accessibilityLabel(T("common.close"))
            Spacer()
            if retry != nil {
                Menu {
                    Button(action: page.retake) { Label(T("result.none.retake"), systemImage: "camera") }
                } label: { RoundIcon(systemImage: "ellipsis") }
                    .accessibilityLabel(T("result.more"))
            }
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, 24)
        .padding(.top, 12)
    }
}
