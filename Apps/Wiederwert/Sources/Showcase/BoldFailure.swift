import SwiftUI
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`) der Seite nach einer gescheiterten Auswertung. Zwei Fälle: Es lag nicht am Foto (dann bleibt es
// groß da, und der Weg ohne Auswertung ist eine eigene Zeile), oder auf dem Foto war kein Teil (dann steht das Beispiel daneben).

/// Was die Seite sagt (reine Regel, testbar).
struct BoldFailureText: Equatable {
    let title: String
    let lines: [String]
    /// Auf dem Foto war nichts zu verkaufen: eigenes Foto neben dem Beispiel.
    let noItem: Bool
    /// Der Dienst hat selbst gesagt, was er sah. Dann verspricht das Beispiel nicht, dass es mit diesem Teil klappt.
    let hasNote: Bool
    let offline: Bool
    /// Zeichen in der ausgesparten Ecke des Fotos.
    let symbol: String

    /// `keepsPhoto`: Dieselben Fotos lassen sich noch einmal auswerten.
    init(_ reason: PhotoCore.ScanFailure.Reason, keepsPhoto: Bool) {
        let free: String = T("show.failed.free")
        switch reason {
        case .rejected(let rejection) where rejection.tip == T("scan.incomplete.body"):
            // Dieser Satz sagt schon, dass nichts gezählt wurde.
            title = ScanFailedText.title(reason)
            lines = [rejection.tip]
            noItem = false
            hasNote = false
            offline = false
            symbol = "questionmark"
        case .rejected(let rejection):
            let known: Bool = [T("result.none.body"), T("bargain.none.body")].contains(rejection.tip)
            title = known ? T("failed.bold.none") : ScanFailedText.title(reason)
            lines = [rejection.tip, free]
            noItem = true
            hasNote = !known
            offline = false
            symbol = "questionmark"
        case .analysis(let error):
            let cut: Bool = error == .offline
            let kept: String = keepsPhoto ? T("failed.bold.kept") : ""
            title = cut ? T("failed.bold.offline") : ScanFailedText.title(reason)
            // „Kein Internet“ steht schon in der Überschrift.
            let cause: String = cut ? "" : ScanFailedText.cause(reason)
            lines = [cause, kept, free].filter { !$0.isEmpty }
            noItem = false
            hasNote = false
            offline = cut
            symbol = cut ? "wifi.slash" : "exclamationmark.triangle"
        }
    }

    var spoken: String { Announce.sentences([title] + lines) }
}

struct BoldFailurePage: View {
    let text: BoldFailureText
    let photo: UIImage
    let retry: (() -> Void)?
    let retake: () -> Void
    let close: () -> Void
    let onManual: (() -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize

    private var large: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        Group {
            if text.noItem { noItem } else { kept }
        }
        .pageGround()
        .safeAreaInset(edge: .bottom, spacing: 0) { buttons }
        .onAppear { Announce.sayAfterTransition(text.spoken) }
    }

    // MARK: Es lag nicht am Foto

    private static let notch = CGSize(width: 92, height: 84)

    private var kept: some View {
        FoldPage(range: 130...560, ownHeight: large) {
            corner
                .frame(height: large ? LargePhoto.limit : nil)
                .accessibilityHidden(true)
                .padding(.horizontal, 12)
        } fold: {
            VStack(alignment: .leading, spacing: 0) {
                heading
                if let onManual { manualRow(onManual).padding(.top, 18) }
            }
            .padding(.top, 17)
            .padding(.horizontal, 20)
            .padding(.bottom, 14)
        } rest: {
            EmptyView()
        }
        .overlay(alignment: .top) { floating }
    }

    private var corner: some View {
        let style = SurfaceStyle.current
        return Color.clear
            .overlay(alignment: .top) { Image(uiImage: photo).resizable().scaledToFill() }
            .clipShape(PhotoCornerShape(cut: Self.notch, outer: 32, inner: 24))
            .overlay(alignment: .bottomTrailing) {
                Image(systemName: text.symbol).font(.system(size: 34, weight: .medium)).foregroundStyle(style.accentText.color)
                    .frame(width: Self.notch.width, height: Self.notch.height)
            }
    }

    private var heading: some View {
        let style = SurfaceStyle.current
        return VStack(alignment: .leading, spacing: 7) {
            Balanced {
                Text(text.title).font(.title.weight(.semibold)).foregroundStyle(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityAddTraits(.isHeader)
            Text(text.lines.joined(separator: "\n")).font(.body).foregroundStyle(style.secondaryText.color)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// „Selbst ausfüllen“ als ganze Zeile: der Weg, der auch ohne Internet weiterführt.
    private func manualRow(_ action: @escaping () -> Void) -> some View {
        let style = SurfaceStyle.current
        return Button(action: action) {
            HStack(spacing: 14) {
                if !large { Image(systemName: "pencil").font(.system(size: 20, weight: .medium)).accessibilityHidden(true) }
                VStack(alignment: .leading, spacing: 2) {
                    Text(text.offline ? T("failed.bold.manual") : T("manual.title")).font(.headline)
                    if text.offline {
                        Text(T("failed.bold.manual.detail")).font(.subheadline).foregroundStyle(style.secondaryTextOnTint.color)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(style.secondaryTextOnTint.color)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(style.primaryText.color)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .frame(minHeight: 52)
            .background(style.secondaryButtonFill.color, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("failedManual")
    }

    private var floating: some View {
        HStack {
            Button(action: close) { RoundIcon(systemImage: "xmark") }
                .accessibilityLabel(T("common.close"))
            Spacer()
            if retry != nil {
                Menu {
                    Button(action: retake) { Label(T("result.none.retake"), systemImage: "camera") }
                } label: { RoundIcon(systemImage: "ellipsis") }
                    .accessibilityLabel(T("result.more"))
            }
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, 24)
        .padding(.top, 12)
    }

    // MARK: Kein Teil auf dem Foto

    /// Höhe der beiden Fotos, damit die drei Tipps im ersten Bild bleiben.
    static func tileHeight(screen: CGFloat) -> CGFloat { screen < 700 ? 112 : min(max(screen - 660, 150), 252) }

    private var noItem: some View {
        let short: Bool = PhoneSize.isShort
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                heading
                pair.padding(.top, short ? 18 : 22)
                NumberedLines(lines: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")], spacing: short ? 8 : 14)
                    .padding(.top, short ? 12 : 24)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .top, spacing: 0) { closeBar }
    }

    private var closeBar: some View {
        HStack {
            Button(action: close) { RoundIcon(systemImage: "xmark", onPage: true) }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
            Spacer()
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, 20)
        .padding(.vertical, 4)
        .background(SurfaceStyle.current.background.color.ignoresSafeArea(edges: .top))
    }

    /// Eigenes Foto und Beispiel nebeneinander, bei sehr großer Schrift untereinander.
    private var pair: some View {
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 20)) : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
        let sample: UIImage? = SamplePhoto.data("demo-photo").flatMap { UIImage(data: $0) }
        return layout {
            tile(photo, caption: T("failed.bold.yours"), good: false)
            if let sample { tile(sample, caption: text.hasNote ? T("corner.example") : T("failed.bold.works"), good: true) }
        }
    }

    private func tile(_ image: UIImage, caption: String, good: Bool) -> some View {
        let style = SurfaceStyle.current
        let height: CGFloat = large ? 150 : Self.tileHeight(screen: PhoneSize.size.height)
        return VStack(alignment: .leading, spacing: 9) {
            Color.clear
                .frame(height: height)
                .frame(maxWidth: .infinity)
                .overlay { Image(uiImage: image).resizable().scaledToFill() }
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay {
                    if good {
                        RoundedRectangle(cornerRadius: 29, style: .continuous).strokeBorder(style.accent.color, lineWidth: 3).padding(-6)
                    }
                }
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                if good, !text.hasNote { Image(systemName: "checkmark") }
                Text(caption).fixedSize(horizontal: false, vertical: true)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(good ? style.accentText.color : style.primaryText.color)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(good && !text.hasNote ? Announce.sentences([T("corner.example"), caption]) : caption)
        .accessibilityAddTraits(.isImage)
    }

    // MARK: Knöpfe

    private var buttons: some View {
        BottomArea {
            if let retry {
                Button(action: retry) { ButtonText(T("core.common.retry")) }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                    .accessibilityIdentifier("failedRetry")
            } else {
                Button(action: retake) {
                    HStack(spacing: 9) {
                        if !large { Image(systemName: "camera").accessibilityHidden(true) }
                        ButtonText(T("result.none.retake"), short: T("show.photo.retake"))
                    }
                }
                .buttonStyle(SurfacePrimaryButtonStyle())
                .accessibilityIdentifier("failedRetry")
            }
            // Sonst ist „Selbst ausfüllen“ die Zeile unter dem Foto.
            if text.noItem, let onManual {
                Button(action: onManual) { ButtonText(T("manual.title")) }
                    .buttonStyle(QuietTextButtonStyle())
                    .accessibilityIdentifier("failedManual")
            }
        }
    }
}
