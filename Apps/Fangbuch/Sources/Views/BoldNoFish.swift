import SwiftUI
import PhotoCore

/// „Kein Fisch erkannt“ in der neuen Gestaltung (`LookVariant.bold`): zuerst ein Beispiel, wie das Foto gelingt, dann das eigene Foto und
/// der Weg von Hand.
struct BoldNoFish: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let image: UIImage
    /// Hinweis der Auswertung zu diesem Foto; leer = der feste Satz der App.
    let tip: String
    let region: FishingRegion
    let onRetake: () -> Void
    let onManual: () -> Void
    let onClose: () -> Void

    /// Beispielbild (`Resources/DemoPhotos`): ganzer Fisch von der Seite, Maßband daneben.
    @MainActor private static let example: UIImage? = ScreenshotSupport.demoFile("demo-forelle").flatMap { UIImage(data: $0) }

    private var large: Bool { typeSize.isAccessibilitySize }
    private var isSmall: Bool { FangScreen.bounds.height < 700 }
    /// Ohne Tabelle für das Land gibt es auch von Hand keine Regel, dann wird keine versprochen.
    private var hasTable: Bool { RulesTables.table(for: region) != nil }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                if large { Spacer(minLength: 0) } else { title.padding(.top, 4) }
                FangCircleButton(symbol: "xmark", label: T("common.close"), action: onClose)
            }
            .padding(.leading, FangStyle.gutter)
            .padding(.trailing, 16)
            .padding(.top, 6)
            FangActionPage(holds: true) {
                page
            } actions: {
                Button(action: onRetake) {
                    HStack(spacing: 9) {
                        if !large { Image(systemName: "camera").font(.system(size: 18, weight: .semibold)).accessibilityHidden(true) }
                        Text(T("result.none.retake"))
                    }
                }
                .buttonStyle(FangPrimaryButtonStyle())
                // Der Fisch liegt da, auch wenn die Auswertung ihn nicht sieht: Schonmaß und Schonzeit gibt es auch so.
                Button(T("manual.fromPhoto"), action: onManual).buttonStyle(FangTextButtonStyle())
            } more: {
                EmptyView()
            }
        }
    }

    private var title: some View {
        Text(T("result.none.title"))
            .font(FangStyle.font(isSmall ? 27 : 30, .semibold))
            .foregroundStyle(FangStyle.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }

    private var page: some View {
        VStack(alignment: .leading, spacing: 0) {
            if large { title.padding(.horizontal, FangStyle.gutter) }
            Text(tip.isEmpty ? T("result.none.body") : tip)
                .font(FangStyle.font(isSmall ? 16 : 17))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, FangStyle.gutter)
                .padding(.top, 4)
                .padding(.bottom, isSmall ? 12 : 18)
            if let example = Self.example { exampleView(example) }
            own
            // Auf dem kleinsten iPhone führt nur der Knopf „Von Hand eintragen“.
            if !isSmall || large { byHand }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Beispiel

    @ViewBuilder private func exampleView(_ photo: UIImage) -> some View {
        let width = FangScreen.bounds.width
        let full = width * photo.size.height / max(photo.size.width, 1)
        let box = min(full, width * (isSmall ? 0.63 : 0.667))
        Image(uiImage: photo)
            .resizable()
            .interpolation(.high)
            .frame(width: width, height: full)
            .overlay {
                FishCorners().stroke(Color.white, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            }
            .frame(width: width, height: box)
            .clipped()
            .overlay(alignment: .topLeading) {
                if !large { pill(T("nofish.example"), ink: .white, ground: Color.black.opacity(0.72)).padding(12) }
            }
            .overlay(alignment: .bottomLeading) {
                if !large {
                    pill(T("nofish.tape"), ink: .black, ground: .white)
                        .padding(.horizontal, FangStyle.gutter)
                        .padding(.bottom, 12)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("nofish.example") + ". " + T("nofish.tape"))
            .accessibilityAddTraits(.isImage)
        if large {
            // Sehr große Schrift deckte den Fisch zu und steht darum unter dem Bild.
            VStack(alignment: .leading, spacing: 4) {
                Text(T("nofish.example")).font(FangStyle.font(17, .semibold)).foregroundStyle(FangStyle.ink)
                Text(T("nofish.tape")).font(FangStyle.font(15)).foregroundStyle(FangStyle.sub)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, FangStyle.gutter)
            .padding(.top, 12)
            .accessibilityHidden(true)
        }
    }

    private func pill(_ text: String, ink: Color, ground: Color) -> some View {
        Text(text)
            .font(FangStyle.font(15, .semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .foregroundStyle(ink)
            .padding(.horizontal, 13)
            .frame(minHeight: 32)
            .background(Capsule().fill(ground))
    }

    // MARK: Eigenes Foto

    private var own: some View {
        FangStack(spacing: 16) {
            Color.clear
                .overlay { Image(uiImage: image).resizable().scaledToFill() }
                .frame(width: isSmall ? 104 : 150, height: isSmall ? 58 : 100)
                .clipShape(RoundedRectangle(cornerRadius: FangStyle.cornerSmall, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(T("nofish.yours")).font(FangStyle.font(17, .semibold)).foregroundStyle(FangStyle.ink)
                Text(T("offline.notCounted")).font(FangStyle.font(15)).foregroundStyle(FangStyle.sub)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, FangStyle.gutter)
        .padding(.top, isSmall ? 12 : 20)
        .padding(.bottom, isSmall ? 12 : 20)
    }

    private var byHand: some View {
        VStack(alignment: .leading, spacing: 2) {
            Rectangle().fill(FangStyle.hairline).frame(height: 1).padding(.bottom, 16)
            Text(T(hasTable ? "nofish.ask" : "nofish.ask.none"))
                .font(FangStyle.font(17, .semibold))
                .foregroundStyle(FangStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T(hasTable ? "nofish.ask.body" : "nofish.ask.none.body"))
                .font(FangStyle.font(15))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, FangStyle.gutter)
    }
}

/// Vier Ecken um den Fisch auf `demo-forelle.jpg`, als Anteile des ganzen Bilds. Links und rechts sitzen sie auf Maul und Schwanzende
/// (`DemoPhoto.ends`).
struct FishCorners: Shape {
    func path(in rect: CGRect) -> Path {
        let left = rect.minX + rect.width * 0.071
        let right = rect.minX + rect.width * 0.867
        let top = rect.minY + rect.height * 0.322
        let bottom = rect.minY + rect.height * 0.635
        let arm = rect.width * 0.052
        var path = Path()
        path.move(to: CGPoint(x: left, y: top + arm))
        path.addLine(to: CGPoint(x: left, y: top))
        path.addLine(to: CGPoint(x: left + arm, y: top))
        path.move(to: CGPoint(x: right - arm, y: top))
        path.addLine(to: CGPoint(x: right, y: top))
        path.addLine(to: CGPoint(x: right, y: top + arm))
        path.move(to: CGPoint(x: left, y: bottom - arm))
        path.addLine(to: CGPoint(x: left, y: bottom))
        path.addLine(to: CGPoint(x: left + arm, y: bottom))
        path.move(to: CGPoint(x: right - arm, y: bottom))
        path.addLine(to: CGPoint(x: right, y: bottom))
        path.addLine(to: CGPoint(x: right, y: bottom - arm))
        return path
    }
}
