import PhotosUI
import SwiftUI
import PhotoCore

/// Kamera wie beim letzten Mal: oben das letzte gute Foto als Streifen, darunter das laufende Bild mit gleicher Breite.
/// Kamera, Auslöser und Prüfung kommen vom Kern (`CapturePageContext`).
struct CapturePage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let context: CapturePageContext
    /// Letztes vergleichbares Foto; `nil` beim ersten Mal.
    let last: SmileCheck?

    var body: some View {
        VStack(spacing: 0) {
            topBar
            if let last, !typeSize.isAccessibilitySize {
                CheckStrip(check: last, height: 112)
                Smile.accent.frame(height: 4).accessibilityHidden(true)
            }
            camera
            controls
        }
        .foregroundStyle(Smile.ink)
        .background(Smile.page.ignoresSafeArea())
    }

    private var topBar: some View {
        HStack(spacing: 8) {
            RoundButton(symbol: "xmark", label: T("common.close"), action: context.close)
            Text(context.title).font(.body.weight(.semibold)).multilineTextAlignment(.center)
                .lineLimit(2).minimumScaleFactor(0.6).frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
            RoundButton(symbol: "arrow.triangle.2.circlepath", label: T("capture.switch")) {
                Haptics.tick()
                context.switchCamera()
            }
        }
        .padding(.horizontal, Smile.margin)
        .padding(.vertical, 8)
    }

    private var camera: some View {
        Color.black
            .overlay { context.preview }
            .clipped()
            .overlay(alignment: .leading) {
                if last != nil, !typeSize.isAccessibilitySize {
                    // Das laufende Bild hat noch kein sicheres Blatt: Das Wort bekommt immer einen weißen Grund.
                    Text(T("capture.now")).font(.title3.weight(.semibold)).foregroundStyle(Smile.paperInk)
                        .padding(8).background(.white, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .dynamicTypeSize(...DynamicTypeSize.xLarge)
                        .padding(.leading, 12)
                        .accessibilityHidden(true)
                }
            }
            .frame(minHeight: 160, maxHeight: .infinity)
            .accessibilityElement(children: .contain)
    }

    private var controls: some View {
        VStack(spacing: 0) {
            Text(T("capture.task")).font(.title3.weight(.semibold))
            Text(context.loadFailed ? T("capture.loadFailed") : T("capture.light"))
                .font(.body).foregroundStyle(context.loadFailed ? Smile.lamp : Smile.mute).padding(.top, 2)
            shutterRow.padding(.top, 14)
            if let more = context.wantsMoreShots { closeUp(more).padding(.top, 2) }
            privacy.padding(.top, 6)
        }
        .multilineTextAlignment(.center)
        .minimumScaleFactor(0.7)
        .lineLimit(typeSize.isAccessibilitySize ? 3 : nil)
        .padding(.horizontal, Smile.margin)
        .padding(.top, 14)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity)
        .background(Smile.page)
        // Die Anleitung bleibt vollständig; Platz gibt das Kamerabild ab.
        .fixedSize(horizontal: false, vertical: true)
        // Auslöser und Hinweis müssen zusammen auf eine Seite passen, ohne zu rollen.
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    /// Neben dem Auslöser ist Platz: Bei großer Schrift wächst „3 gratis“ mit.
    private var sideWidth: CGFloat { typeSize.isAccessibilitySize ? 104 : 44 }

    private var shutterRow: some View {
        HStack {
            PhotosPicker(selection: context.libraryItem, matching: .images) {
                Image(systemName: "photo.on.rectangle")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Smile.ink)
                    .frame(width: 44, height: 44)
                    .background(Smile.soft, in: Circle())
            }
            .frame(width: sideWidth, alignment: .leading)
            .accessibilityLabel(T("capture.library"))
            Spacer()
            Button(action: context.shoot) {
                Image(systemName: "camera")
                    .font(.system(size: 26, weight: .medium))
                    .foregroundStyle(Smile.onAccent)
                    .frame(width: 64, height: 64)
                    .background(Smile.accent, in: Circle())
                    .padding(5)
                    .overlay { Circle().strokeBorder(Smile.accent, lineWidth: 4) }
                    .padding(4)
            }
            .buttonStyle(.plain)
            .disabled(!context.isReady)
            .opacity(context.isReady ? 1 : 0.4)
            .accessibilityLabel(T("capture.shoot"))
            Spacer()
            // Gleicht die Mediathek links aus; zeigt, wie viele Auswertungen noch frei sind.
            VStack(spacing: 0) {
                if let left = context.freeScansLeft {
                    Text("\(left)").font(.body.weight(.semibold)).monospacedDigit()
                    Text(T("capture.free")).font(.caption).foregroundStyle(Smile.mute)
                }
            }
            .frame(width: sideWidth)
            .dynamicTypeSize(...(typeSize.isAccessibilitySize ? DynamicTypeSize.accessibility2 : .xLarge))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(context.freeScansLeft.map { T("capture.free.a11y", $0) } ?? "")
            .accessibilityHidden(context.freeScansLeft == nil)
        }
    }

    private func closeUp(_ isOn: Binding<Bool>) -> some View {
        Button {
            Haptics.tick()
            isOn.wrappedValue.toggle()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: isOn.wrappedValue ? "checkmark" : "plus").accessibilityHidden(true)
                Text(T("capture.closeUp"))
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Smile.accent)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn.wrappedValue ? .isSelected : [])
    }

    /// Der ganze Satz bleibt erreichbar: bei großer Schrift in einer kleinen, rollenden Fläche.
    @ViewBuilder
    private var privacy: some View {
        let text = Text(context.privacyText).font(.footnote).foregroundStyle(Smile.mute).lineLimit(nil)
            .fixedSize(horizontal: false, vertical: true)
        if typeSize.isAccessibilitySize {
            ScrollView { text.dynamicTypeSize(...DynamicTypeSize.xxxLarge).padding(.bottom, 16) }
                .frame(height: 108)
                // Rollt weich aus, statt mitten in der Zeile abzubrechen.
                .mask { LinearGradient(stops: [.init(color: .black, location: 0.8), .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom) }
        } else {
            text
        }
    }
}
