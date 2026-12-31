import PhotoCore
import SwiftUI
import UIKit

/// Was dasteht, wenn das Pult nichts bewirken kann: was los ist, was hilft und der eine nächste Schritt.
struct NoticeWords: Equatable {
    enum Action: Equatable { case check, settings, pair }
    let title: String
    let text: String
    let button: String
    let action: Action

    /// nil: Die Verbindung steht, es gibt nichts zu melden.
    @MainActor
    init?(_ store: TVStore) {
        switch store.link {
        case .ready: return nil
        case .silent where store.access.verdict == .denied:
            // Nur wo es sicher an iOS liegt: Dann hülfe auch die Prüfung nicht weiter.
            self.init(title: T("search.access"), text: T("err.access"), button: CoreText.current("capture.openSettings"), action: .settings)
        case .silent:
            self.init(title: T("tv.silent"), text: T(store.access.key(or: "check.reach.fail")), button: T("check.title"), action: .check)
        case .unpaired:
            self.init(title: T("tv.repair"), text: T("err.pair"), button: T("devices.repair"), action: .pair)
        }
    }

    init(title: String, text: String, button: String, action: Action) {
        self.title = title
        self.text = text
        self.button = button
        self.action = action
    }
}

/// Schriften und Höhen der Meldung. Reine Rechnung, damit Tests jede Sprache und Größe prüfen: Nichts rollt, nichts wird abgeschnitten.
struct NoticeLook: Equatable {
    let room: CGFloat
    let title: CGFloat
    let text: CGFloat
    let button: CGFloat
    let buttonHeight: CGFloat
    let textHeight: CGFloat
    let gap: CGFloat

    init(_ words: NoticeWords, layout: PultLayout) {
        let box = layout.notice, large = layout.large, small = layout.small
        let air: CGFloat = small ? 14 : 20
        gap = small ? 8 : 14
        buttonHeight = small ? 48 : 56
        room = box.width - 2 * (layout.width < 360 ? 14 : 20)
        let titleBase: CGFloat = small ? (large ? 30 : 25) : (large ? 36 : 29)
        title = Fit.size([words.title], in: room, titleBase, least: 0.5)
        let used: CGFloat = 2 * air + 1.2 * title + buttonHeight + 2 * gap
        textHeight = box.height - used
        text = Fit.block(words.text, in: CGSize(width: room, height: textHeight), large ? 25 : 18, lines: 8, least: 0.5, weight: .regular)
        button = Fit.size([words.button], in: room - 32, large ? 24 : 18, least: 0.5)
    }
}

/// Große Meldung unter dem Fernseher, an der Stelle von Ring und Ziffern. Sie geht von selbst, sobald er wieder antwortet.
struct ConnectionNotice: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(Connector.self) private var connector
    @Environment(\.openURL) private var openURL
    let words: NoticeWords
    let layout: PultLayout

    var body: some View {
        let look = NoticeLook(words, layout: layout), box = layout.notice
        VStack(spacing: look.gap) {
            Text(words.title).font(.system(size: look.title, weight: .semibold)).foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.8)
                .accessibilityAddTraits(.isHeader)
            Text(words.text).font(.system(size: look.text)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: act) {
                Text(words.button).font(.system(size: look.button, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8)
                    .foregroundStyle(Palette.onBlue)
                    .padding(.horizontal, 16)
                    .frame(width: min(look.room, max(200, Fit.width(words.button, look.button) + 56)), height: look.buttonHeight)
                    .background(Palette.blue, in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(PressShrink())
            .padding(.top, 2)
        }
        .multilineTextAlignment(.center)
        .frame(width: look.room)
        .frame(width: box.width, height: box.height)
        .background(Palette.idle, in: RoundedRectangle(cornerRadius: 40, style: .circular))
        .position(x: box.midX, y: box.midY)
        .accessibilityElement(children: .contain)
        .accessibilitySortPriority(18)
        .task(id: words.action) { await store.awaitReply() }
    }

    private func act() {
        switch words.action {
        case .check: nav.open(.check)
        case .settings: if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
        case .pair: connector.repair(store.current)
        }
    }
}

/// Tasten, die gerade nichts bewirken: blass, an ihrem Platz. Antippen bleibt ein neuer Versuch, denn der erste kann nur gestockt haben.
struct Dormant: ViewModifier {
    let on: Bool

    func body(content: Content) -> some View { content.opacity(on ? 0.6 : 1) }
}
