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
    static func lines(_ reason: PhotoCore.ScanFailure.Reason) -> String { cause(reason) + "\n" + T("show.failed.free") }

    /// Grund in einem kurzen Satz und dass nichts verbraucht ist.
    static func body(_ reason: PhotoCore.ScanFailure.Reason) -> String {
        Announce.sentences([cause(reason), T("show.failed.free")])
    }

    private static func cause(_ reason: PhotoCore.ScanFailure.Reason) -> String {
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

    var body: some View {
        let style = SurfaceStyle.current
        let title = ScanFailedText.title(page.failure.reason), text = ScanFailedText.body(page.failure.reason)
        let large = typeSize.isAccessibilitySize
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Sehr große Schrift: Die leere Angabe stünde unter dem Foto und nähme dem Satz den Platz.
                    PhotoCorner(data: photo, label: large ? nil : "– " + (BoerseCountry.current == .ch ? "CHF" : "€"), kind: .draft,
                                height: large ? LargePhoto.height(in: proxy.size.height) : min(290, proxy.size.height * 0.56),
                                quiet: true)
                        .accessibilityHidden(true)
                        .padding(.horizontal, 12)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(title).font(.title.weight(.semibold)).foregroundStyle(style.primaryText.color)
                            .accessibilityAddTraits(.isHeader)
                        Text(ScanFailedText.lines(page.failure.reason)).font(.body).foregroundStyle(style.secondaryText.color)
                            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 20)
                    .padding(.horizontal, 22)
                    .padding(.bottom, 24)
                }
                .padding(.top, 4)
            }
            .overlay(alignment: .top) { floating }
        }
        .pageGround()
        .safeAreaInset(edge: .bottom, spacing: 0) { buttons }
        .task {
            let image = page.failure.image
            photo = await Task.detached { image.jpegData(compressionQuality: 0.9) }.value
        }
        .onAppear { Announce.sayAfterTransition(Announce.sentences([title, text])) }
    }

    private var buttons: some View {
        BottomArea {
            Button(action: page.retry ?? page.retake) {
                ButtonText(page.retry == nil ? T("result.none.retake") : T("core.common.retry"),
                           short: page.retry == nil ? T("show.photo.retake") : nil)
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
            if page.retry != nil {
                Menu {
                    Button(action: page.retake) { Label(T("result.none.retake"), systemImage: "camera") }
                } label: { RoundIcon(systemImage: "ellipsis") }
                    .accessibilityLabel(T("result.more"))
            }
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }
}
