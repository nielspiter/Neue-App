import SwiftUI
import UIKit
import AVFoundation
import PhotosUI
import PhotoCore

// Design „Schaufenster“ (Inhaber-Wahl B, 23.12.2026): kleine gemeinsame Bausteine. Farben nur aus `SurfaceStyle.current`.

/// Karte: in der neuen Oberfläche ruhige Fläche ohne Rand und Schatten, sonst unverändert die Karte des Kerns.
/// Gleicher Name wie im Kern, damit jede vorhandene Stelle den neuen Look bekommt.
struct Card<Content: View>: View {
    @Environment(\.plainCards) private var plain
    private let padding: CGFloat?
    private let content: Content

    init(padding: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        if NewSurface.isOn {
            if plain {
                content.frame(maxWidth: .infinity, alignment: .leading)
            } else {
                content.frame(maxWidth: .infinity, alignment: .leading).surfaceCard()
            }
        } else {
            PhotoCore.Card(padding: padding) { content }
        }
    }
}

private struct PlainCardsKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// Seiten in der Sprache der Startseite: Karten ohne graue Fläche, Inhalt direkt auf dem Grund.
    var plainCards: Bool {
        get { self[PlainCardsKey.self] }
        set { self[PlainCardsKey.self] = newValue }
    }
}

/// Feine Linie zwischen zwei Zeilen.
struct RowLine: View {
    var body: some View {
        Rectangle().fill(SurfaceStyle.current.cardBorder.color).frame(height: 1).accessibilityHidden(true)
    }
}

extension Theme {
    /// Textlinks, Auswahl und Schalter: neue Oberfläche in Schriftfarbe, sonst wie bisher im Akzent. Orchidee bleibt der Kamera,
    /// offenen Aufgaben, Häkchen, Fortschritt und der Preisspanne vorbehalten.
    var link: Color { NewSurface.isOn ? SurfaceStyle.current.primaryText.color : accent }
}

private struct GroundModifier: ViewModifier {
    func body(content: Content) -> some View {
        if NewSurface.isOn {
            content.background(SurfaceStyle.current.background.color.ignoresSafeArea())
        } else {
            content.screenBackground()
        }
    }
}

private struct SolidSheet: ViewModifier {
    func body(content: Content) -> some View {
        if NewSurface.isOn {
            content.shotFrame(sheet: true).presentationBackground(SurfaceStyle.current.background.color).presentationCornerRadius(32)
        } else {
            content
        }
    }
}

extension View {
    /// Seitengrund: neue Oberfläche Weiß bzw. Tiefgrau, sonst wie im Kern.
    func pageGround() -> some View { modifier(GroundModifier()) }

    /// Blatt mit deckendem Grund (iOS macht halbhohe Blätter sonst durchsichtig).
    func solidSheet() -> some View { modifier(SolidSheet()) }
}

extension View {
    /// Knöpfe in der Titelleiste: Schriftfarbe statt Akzent (Orchidee nur für Kamera, offene Aufgabe, Häkchen, Fortschritt, Spanne).
    @ViewBuilder
    func barInk() -> some View {
        if NewSurface.isOn { tint(SurfaceStyle.current.primaryText.color) } else { self }
    }
}

/// Aufschrift eines Knopfs. Bei Bedienungshilfen-Schrift die kurze Fassung in einer Zeile, bis 28 pt und eher kleiner als umbrochen;
/// VoiceOver sagt immer den ganzen Satz.
struct ButtonText: View {
    let text: String
    let short: String?
    @Environment(\.dynamicTypeSize) private var typeSize

    init(_ text: String, short: String? = nil) {
        self.text = text
        self.short = short
    }

    var body: some View {
        if typeSize.isAccessibilitySize {
            // Feste Größen zur Wahl, keine mitschrumpfende Schrift.
            ViewThatFits(in: .horizontal) {
                line(ButtonLargeType.size)
                line(24)
                line(20)
                line(17)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(text)
        } else {
            Text(text)
        }
    }

    private func line(_ size: CGFloat) -> some View {
        Text(short ?? text).font(.system(size: size, weight: .semibold)).lineLimit(1)
    }
}

/// Höhe des großen Fotos bei Bedienungshilfen-Schrift: höchstens 190 pt, damit darunter Name und Auswahl ohne Scrollen stehen.
enum LargePhoto {
    static let limit: CGFloat = 190
    /// Über einer Liste, die ohne Rollen beginnen soll.
    @MainActor static var list: CGFloat { PhoneSize.isShort ? 80 : 120 }
    static func height(in available: CGFloat) -> CGFloat { min(limit, max(120, available * 0.3)) }
}

/// Aufklappen in der Sprache der Seiten: ganze Zeile antippbar, Pfeil in Nebenschrift-Grau (iOS zeichnet ihn sonst schwarz).
struct QuietDisclosureStyle: DisclosureGroupStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                WWMotion.change { configuration.isExpanded.toggle() }
            } label: {
                HStack(spacing: 12) {
                    configuration.label.frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: "chevron.down").font(.footnote.weight(.semibold))
                        .foregroundStyle(SurfaceStyle.current.secondaryText.color)
                        .rotationEffect(.degrees(configuration.isExpanded ? 180 : 0))
                        .accessibilityHidden(true)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T(configuration.isExpanded ? "show.collapse" : "show.expand"))
            if configuration.isExpanded { configuration.content }
        }
    }
}

extension View {
    /// Aufklapp-Zeile: neue Oberfläche mit grauem Pfeil, sonst wie bisher.
    @ViewBuilder
    func quietDisclosure() -> some View {
        if NewSurface.isOn { disclosureGroupStyle(QuietDisclosureStyle()) } else { self }
    }
}

/// Runder Knopf, 44 pt, deckend: über dem Foto weiß, auf dem Seitengrund (`onPage`) grau.
struct RoundIcon: View {
    let systemImage: String
    var onPage = false
    var body: some View {
        let style = SurfaceStyle.current
        Image(systemName: systemImage)
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(style.primaryText.color)
            .frame(width: 44, height: 44)
            .background(onPage ? style.secondaryButtonFill.color : style.floating.color, in: Circle())
            .contentShape(Circle())
    }
}

/// Große Zahl in leichter Schrift. Wächst mit der Schriftgröße bis zum 1,3-Fachen und wird eher kleiner als abgeschnitten.
struct BigNumber: View {
    let text: String
    let size: CGFloat
    @ScaledMetric(relativeTo: .largeTitle) private var unit: CGFloat = 1

    var body: some View {
        let shown = size * min(max(unit, 1), 1.3)
        Text(verbatim: text)
            .font(.system(size: shown, weight: .light))
            .tracking(-0.035 * shown)
            .foregroundStyle(SurfaceStyle.current.primaryText.color)
            .lineLimit(1)
            .minimumScaleFactor(0.4)
    }
}

/// Zeile mit Name, Wert und Pfeil (ruhig, ohne Rand).
struct ShowcaseRow: View {
    let title: String
    var value: String = ""
    var open = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let style = SurfaceStyle.current
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
                                                  : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        HStack(spacing: 8) {
            layout {
                Text(title).font(.body).foregroundStyle(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 8) }
                if !value.isEmpty {
                    Text(value).font(.subheadline)
                        .foregroundStyle(open ? style.accentText.color : style.secondaryText.color)
                        .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if typeSize.isAccessibilitySize { Spacer(minLength: 0) }
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(style.secondaryText.color)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Zwei oder drei Möglichkeiten als Umschalter: 48 pt, Fläche F3F4F6, Gewähltes weiß darin. Sehr große Schrift: untereinander
/// mit Haken.
struct SegmentSwitch<Value: Hashable>: View {
    let options: [(value: Value, label: String)]
    let selection: Value?
    let onSelect: (Value) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let style = SurfaceStyle.current
        let large = typeSize.isAccessibilitySize
        let layout = large ? AnyLayout(VStackLayout(spacing: 4)) : AnyLayout(HStackLayout(spacing: 4))
        layout {
            ForEach(Array(options.enumerated()), id: \.offset) { _, option in
                let on = option.value == selection
                Button {
                    Haptics.tick()
                    WWMotion.change { onSelect(option.value) }
                } label: {
                    HStack(spacing: 8) {
                        Text(option.label)
                            .font(on ? .body.weight(.semibold) : .body)
                            .foregroundStyle(on ? style.primaryText.color : style.secondaryTextOnTint.color)
                            .multilineTextAlignment(large ? .leading : .center)
                            .fixedSize(horizontal: false, vertical: true)
                        if large {
                            Spacer(minLength: 0)
                            if on { Image(systemName: "checkmark").foregroundStyle(style.accentText.color).accessibilityHidden(true) }
                        }
                    }
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(on ? style.segment.color : Color.clear, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(2)
        .background(style.secondaryButtonFill.color, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

/// Knopf für eine Auswahl (Größe, Zustand, Börse): 44 pt hoch, feiner Rand, gewählt mit kräftigem Rand in Schriftfarbe, ohne Zeichen.
struct ChoiceChip: View {
    let label: String
    var on = false
    /// Füllt die Breite der Spalte (Größen in drei Spalten).
    var wide = false
    /// Gewählt mit Haken, wo mehrere gelten können.
    var check = false
    let action: () -> Void

    private var words: Text {
        guard check, on else { return Text(label) }
        let mark = Text(Image(systemName: "checkmark")).font(.footnote.weight(.bold)).foregroundColor(SurfaceStyle.current.accentText.color)
        return mark + Text(verbatim: " " + label)
    }

    var body: some View {
        let style = SurfaceStyle.current
        Button(action: { Haptics.tick(); action() }) {
            words
                .font(.subheadline.weight(on ? .semibold : .medium))
                .foregroundStyle(style.primaryText.color)
                .lineLimit(wide ? 1 : nil)
                .padding(.horizontal, wide ? 2 : PhoneSize.isNarrow ? 9 : 14)
                .frame(minWidth: wide ? 0 : 44, maxWidth: wide ? .infinity : nil, minHeight: 44)
                .background(on ? style.secondaryButtonFill.color : Color.clear, in: Capsule())
                .overlay(Capsule().strokeBorder(on ? style.primaryText.color : style.chipBorder.color, lineWidth: on ? 2 : 1))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

/// Fester unterer Bereich einer Seite: deckender Grund, damit nichts durchscheint.
struct BottomArea<Content: View>: View {
    @ViewBuilder let content: () -> Content
    @State private var typing = false

    var body: some View {
        VStack(spacing: 4, content: content)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            // Der Balken unten am iPhone bringt seinen Abstand mit; ohne ihn und über der Tastatur sind es 12.
            .padding(.bottom, PhoneSize.hasHomeBar && !typing ? 0 : 12)
            .frame(maxWidth: .infinity)
            .background { BarGround() }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in typing = true }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in typing = false }
    }
}

/// Grund einer festen Leiste unten: deckend, darüber ein kurzer weicher Übergang, damit Zeilen nicht hart abreißen.
struct BarGround: View {
    var body: some View {
        let ground = SurfaceStyle.current.background.color
        ground.ignoresSafeArea(edges: .bottom)
            .overlay(alignment: .top) {
                LinearGradient(colors: [ground.opacity(0), ground], startPoint: .top, endPoint: .bottom)
                    .frame(height: 16).offset(y: -16)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Ruhiger zweiter Knopf unter dem Hauptknopf (nur Text).
struct QuietTextButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { QuietTextButtonBody(configuration: configuration) }
}

private struct QuietTextButtonBody: View {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var typeSize
    let configuration: ButtonStyleConfiguration

    var body: some View {
        let style = SurfaceStyle.current
        configuration.label
            .font(typeSize.isAccessibilitySize ? ButtonLargeType.font(typeSize) : .body.weight(.medium))
            .foregroundStyle(isEnabled ? style.primaryText.color : style.secondaryText.color)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Zeile unter einem schwachen Foto: „Foto ist zu dunkel“ und die Pille „Neu aufnehmen“.
struct WeakPhotoLine: View {
    let weakness: PhotoWeakness
    let onRetake: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            Text(weakness.text)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(SurfaceStyle.current.accentText.color)
                .fixedSize(horizontal: false, vertical: true)
            if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
            QuietPill(label: T("show.photo.retake"), action: onRetake).accessibilityIdentifier("retakeWeakPhoto")
        }
    }
}

/// Neues Foto für ein vorhandenes Teil. Ist die Kamera nicht erlaubt, bliebe die Systemkamera ohne ein Wort schwarz:
/// Dann steht hier der Grund mit dem Weg in die Einstellungen und zur Mediathek.
struct RetakeCamera: View {
    static var isAvailable: Bool { UIImagePickerController.isSourceTypeAvailable(.camera) }
    let onPhoto: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var picked: PhotosPickerItem?
    @State private var failed = false

    /// Foto aus der Mediathek; `nil`, wenn es sich nicht laden oder lesen ließ.
    static func libraryImage(_ data: Data?) -> UIImage? {
        data.flatMap { ImagePrep.downsampled(data: $0, maxSide: ItemPhotos.longEdge) }
    }

    /// Verweigert oder gesperrt (etwa durch Bildschirmzeit). Noch nicht gefragt zählt nicht: Dann fragt iOS selbst.
    static func isBlocked(_ status: AVAuthorizationStatus) -> Bool { status == .denied || status == .restricted }

    var body: some View {
        if Self.isAvailable, Self.isBlocked(AVCaptureDevice.authorizationStatus(for: .video)) { blocked } else { SystemCamera(onPhoto: onPhoto) }
    }

    private var blocked: some View {
        let style = SurfaceStyle.current
        return ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Button { dismiss() } label: { RoundIcon(systemImage: "xmark", onPage: true) }
                    .accessibilityLabel(T("common.close"))
                Text(CoreText.current("capture.denied")).font(.body).foregroundStyle(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                Button { ShareFailure.openSettings() } label: { Text(T("share.photoDenied.action")) }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                    .accessibilityIdentifier("cameraSettings")
                PhotosPicker(selection: $picked, matching: .images) { Text(T("flow.step.photos.library")) }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
                    .accessibilityIdentifier("cameraLibrary")
                if failed {
                    Text(T("photos.failed.body", 1)).font(.footnote).foregroundStyle(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
        }
        // Die Aufrufer lassen die Kamera bis an den Rand laufen; dieser Text braucht den Abstand zur Statusleiste.
        .safeAreaPadding(.top, 48)
        .background(style.background.color)
        .onChange(of: picked) { _, new in load(new) }
    }

    private func load(_ new: PhotosPickerItem?) {
        guard let new else { return }
        failed = false
        Task { @MainActor in
            let data = try? await new.loadTransferable(type: Data.self)
            // Inzwischen ein anderes gewählt: Nur das letzte zählt.
            guard picked == new else { return }
            picked = nil
            guard let image = Self.libraryImage(data) else {
                failed = true
                return
            }
            onPhoto(image)
            dismiss()
        }
    }
}

/// Systemkamera, ohne Kamera (Simulator) die Mediathek.
private struct SystemCamera: UIViewControllerRepresentable {
    let onPhoto: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = RetakeCamera.isAvailable ? .camera : .photoLibrary
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: SystemCamera
        init(_ parent: SystemCamera) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage { parent.onPhoto(image) }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { parent.dismiss() }
    }
}

/// Foto groß im Original (ohne Aufhellen, ohne Ausschnitt), mit Schließen.
struct OriginalPhotoSheet: View {
    let photos: [Data]
    @Environment(\.dismiss) private var dismiss
    @State private var index = 0
    @State private var images: [Int: UIImage] = [:]

    var body: some View {
        let style = SurfaceStyle.current
        ZStack(alignment: .topLeading) {
            style.background.color.ignoresSafeArea()
            TabView(selection: $index) {
                ForEach(photos.indices, id: \.self) { position in
                    Group {
                        if let image = images[position] {
                            Image(uiImage: image).resizable().scaledToFit()
                                .accessibilityLabel(T("photos.a11y", position + 1))
                        } else {
                            ProgressView()
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .tag(position)
                    .task {
                        let data = photos[position]
                        images[position] = await Task.detached { ImagePrep.downsampled(data: data, maxSide: 2048) }.value
                    }
                }
            }
            .tabViewStyle(.page(indexDisplayMode: photos.count > 1 ? .always : .never))
            Button { dismiss() } label: { RoundIcon(systemImage: "xmark", onPage: true) }
                .accessibilityLabel(T("common.close"))
                .padding(16)
        }
        .solidSheet()
    }
}

/// Zurückwischen bleibt möglich, obwohl die Seite ihre Kopfzeile selbst zeichnet.
struct SwipeBack: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Holder { Holder() }
    func updateUIViewController(_ controller: Holder, context: Context) {}

    final class Holder: UIViewController, UIGestureRecognizerDelegate {
        private weak var previous: UIGestureRecognizerDelegate?

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            guard let gesture = navigationController?.interactivePopGestureRecognizer, gesture.delegate !== self else { return }
            previous = gesture.delegate
            gesture.delegate = self
        }

        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)
            guard let gesture = navigationController?.interactivePopGestureRecognizer, gesture.delegate === self else { return }
            gesture.delegate = previous
        }

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            (navigationController?.viewControllers.count ?? 0) > 1
        }
    }
}

// MARK: - Wechsel zwischen Start und den übrigen Bereichen (ohne Menüleiste)

private struct ShowcaseGoKey: EnvironmentKey {
    static let defaultValue: (String) -> Void = { _ in }
}

extension EnvironmentValues {
    /// Bereich wechseln („home“, „profile“, …) in der neuen Oberfläche.
    var showcaseGo: (String) -> Void {
        get { self[ShowcaseGoKey.self] }
        set { self[ShowcaseGoKey.self] = newValue }
    }
}

/// Rahmen der App: neue Oberfläche ohne Menüleiste (Start mit Suche und Kamera unten, Profil als Kreis oben rechts), sonst die
/// Menüleiste des Kerns wie bisher. Gleiche Angaben wie `TabShell`.
struct AppShell: View {
    let tabs: [ShellTab]
    @Binding var selection: String
    let scanLabel: String
    let scanTitle: String?
    let onScan: () -> Void

    var body: some View {
        if NewSurface.isOn {
            TabView(selection: $selection) {
                ForEach(tabs) { tab in
                    tab.content
                        .tag(tab.id)
                        .toolbar(.hidden, for: .tabBar)
                }
            }
            .environment(\.showcaseGo) { id in selection = id }
            .shotFrame()
        } else {
            TabShell(tabs: tabs, selection: $selection, scanLabel: scanLabel, scanTitle: scanTitle, onScan: onScan)
        }
    }
}

private struct BackHome: ViewModifier {
    let title: String
    @Environment(\.showcaseGo) private var go

    func body(content: Content) -> some View {
        if NewSurface.isOn {
            content.pageBar(title) { go("home") }
        } else {
            content
        }
    }
}

extension View {
    /// Oberste Zeile mit dem Weg zurück zum Start für Bereiche, die früher Reiter waren.
    func backHome(_ title: String) -> some View { modifier(BackHome(title: title)) }

    /// Oberste Zeile einer Unterseite in der neuen Oberfläche; sonst bleibt die Titelleiste des Systems.
    func subpageBar(_ title: String) -> some View { modifier(SubpageBar(title: title)) }
}

private struct SubpageBar: ViewModifier {
    let title: String
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        if NewSurface.isOn { content.pageBar(title) { dismiss() } } else { content }
    }
}
