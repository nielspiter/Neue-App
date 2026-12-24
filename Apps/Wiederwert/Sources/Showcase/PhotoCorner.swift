import SwiftUI
import UIKit
import PhotoCore

// Design „Schaufenster“ (Inhaber-Wahl B, 23.12.2026): Das Foto ist das Schaufenster; in seiner ausgesparten Ecke unten rechts
// steht genau eine Angabe (Preis oder Name der Börse). Einziger Baustein dafür auf allen Seiten. Passt die Angabe nicht in die
// Ecke, ist die Schrift sehr groß oder läge die Ecke auf der Ware, bleibt das Foto ganz und die Angabe steht darunter.

/// Wo die Ecke verwendet wird: Maße nach Entwurf und Urteil (Außenradius 32, innen 24; kleine Kacheln 22/16).
enum PhotoCornerKind: CaseIterable {
    case tile, hero, draft, price, market

    /// Größte und kleinste Schrift der Angabe.
    var fontSizes: ClosedRange<CGFloat> {
        switch self {
        case .tile: return 19...24
        case .hero: return 34...44
        case .draft: return 40...56
        case .price: return 60...88
        case .market: return 26...44
        }
    }
    var weight: UIFont.Weight {
        switch self {
        case .tile, .hero: return .regular
        case .draft, .price: return .light
        case .market: return .semibold
        }
    }
    /// Preis-Ecke höchstens 40 % der Breite und 20 % der Höhe. Zwei Seiten zeigen Größeres: Auf der Preisseite ist die Zahl
    /// selbst der Inhalt (88 pt passen nie in 40 %), beim Veröffentlichen steht ein Name statt eines Preises.
    var limit: CGSize {
        switch self {
        case .tile, .hero, .draft: return CGSize(width: 0.40, height: 0.20)
        case .price: return CGSize(width: 0.64, height: 0.32)
        case .market: return CGSize(width: 0.64, height: 0.20)
        }
    }
    var outerRadius: CGFloat { self == .tile ? 22 : 32 }
    var innerRadius: CGFloat { self == .tile ? 16 : 24 }
    /// Luft um die Angabe: links zur Rundung, rechts zum Rand, oben.
    var padding: (leading: CGFloat, trailing: CGFloat, top: CGFloat) {
        switch self {
        case .tile: return (12, 4, 7)
        case .hero: return (18, 6, 11)
        case .draft, .market: return (22, 8, 13)
        case .price: return (26, 8, 16)
        }
    }
    /// Schrift, wenn die Angabe unter dem Foto steht.
    var belowSize: CGFloat {
        switch self {
        case .tile: return 24
        case .hero, .market: return 36
        case .draft: return 44
        case .price: return 88
        }
    }
    /// Breite, für die das Bild geladen wird.
    var points: CGFloat { self == .tile ? 220 : 420 }
}

/// Ergebnis der Rechnung: Ecke mit Größe und Schrift oder `cut == nil` (Angabe unter dem Foto), dazu der Bildausschnitt.
struct PhotoCornerPlacement: Equatable {
    var cut: CGSize?
    var fontSize: CGFloat
    /// Lage des Ausschnitts (0 bis 1) und Vergrößerung gegenüber „füllt den Rahmen“.
    var focus: CGPoint
    var zoom: CGFloat
}

/// Reine Rechnung ohne Ansicht (testbar).
enum PhotoCornerRule {
    /// Mindestabstand der Ware zur Ecke.
    static let gap: CGFloat = 12
    /// Beginn oben: Kragen und Etikett gehören ins Bild.
    static let standard = CGPoint(x: 0.5, y: 0.12)

    static func measure(_ text: String, size: CGFloat, weight: UIFont.Weight) -> CGSize {
        let font = UIFont.systemFont(ofSize: size, weight: weight)
        let width = (text as NSString).size(withAttributes: [.font: font, .kern: -0.035 * size]).width
        return CGSize(width: width.rounded(.up), height: font.lineHeight)
    }

    /// Platzbedarf der Angabe bei der größten Schrift, die in die Grenzen passt; `nil` = passt nicht.
    static func cut(_ label: String, kind: PhotoCornerKind, frame: CGSize) -> (size: CGSize, font: CGFloat)? {
        let limit = CGSize(width: frame.width * kind.limit.width, height: frame.height * kind.limit.height)
        let pad = kind.padding
        var font = kind.fontSizes.upperBound
        while font >= kind.fontSizes.lowerBound {
            let text = measure(label, size: font, weight: kind.weight)
            // Zeilenhöhe ohne die Luft unter der Grundlinie: Ziffern sitzen auf der Unterkante des Fotos.
            let size = CGSize(width: text.width + pad.leading + pad.trailing, height: (text.height * 0.82 + pad.top).rounded(.up))
            if size.width <= limit.width, size.height <= limit.height { return (size, font) }
            font -= 1
        }
        return nil
    }

    static func place(_ label: String?, kind: PhotoCornerKind, frame: CGSize, photo: CGSize?, map: PhotoMap?,
                      whole: Bool = false, largeType: Bool = false) -> PhotoCornerPlacement {
        let below = PhotoCornerPlacement(cut: nil, fontSize: kind.belowSize, focus: standard, zoom: 1)
        guard let label, !label.isEmpty, !largeType, frame.width > 0, frame.height > 0,
              let fit = cut(label, kind: kind, frame: frame) else { return below }
        var placed = PhotoCornerPlacement(cut: fit.size, fontSize: fit.font, focus: standard, zoom: 1)
        // Ganz gezeigte Ware steht über der Ecke (siehe `PhotoCorner`), Fotos ohne Karte bleiben beim üblichen Ausschnitt.
        guard !whole, let photo, photo.width > 0, photo.height > 0, let map else { return placed }

        struct Option { let focus: CGPoint; let zoom: CGFloat; let clear: Bool; let kept: Double }
        let known = map.ware != nil
        // Unruhiger Hintergrund: Wo die Ware liegt, ist unbekannt; dann nur wenig verschieben, damit nichts abgeschnitten wird.
        let xs: [CGFloat] = known ? [0.5, 0.3, 0.7, 0, 1] : [0.5, 0.35, 0.65]
        let ys: [CGFloat] = known ? [0.12, 0, 0.3, 0.5, 0.75, 1] : [0.12, 0.3, 0.5]
        let zooms: [CGFloat] = known ? [1, 1.12, 1.22] : [1]
        var options: [Option] = []
        for zoom in zooms {
            for y in ys {
                for x in xs {
                    let seen = visible(frame: frame, photo: photo, focus: CGPoint(x: x, y: y), zoom: zoom)
                    let unit = CGSize(width: seen.width / frame.width, height: seen.height / frame.height)
                    let zone = CGRect(x: seen.maxX - (fit.size.width + gap) * unit.width, y: seen.maxY - (fit.size.height + gap) * unit.height,
                                      width: (fit.size.width + gap) * unit.width, height: (fit.size.height + gap) * unit.height)
                    if known {
                        let edge = CGRect(x: seen.minX, y: seen.maxY - 1.6 / CGFloat(PhotoMap.side), width: zone.minX - seen.minX,
                                          height: 1.6 / CGFloat(PhotoMap.side))
                        let clear = map.wareShare(in: zone) <= 0.08
                        // Läuft die Ware unten breit aus dem Bild, schneidet die Ecke nur Stoff an, keinen Umriss.
                        guard clear || map.wareShare(in: edge) >= 0.6 else { continue }
                        options.append(Option(focus: CGPoint(x: x, y: y), zoom: zoom, clear: clear, kept: map.wareKept(in: seen)))
                    } else if map.noise(in: zone) <= 0.13 {
                        options.append(Option(focus: CGPoint(x: x, y: y), zoom: zoom, clear: true, kept: 1))
                    }
                }
            }
        }
        // Gemessen am üblichen Ausschnitt darf höchstens ein kleiner Teil der Ware verloren gehen.
        let usual = map.wareKept(in: visible(frame: frame, photo: photo, focus: standard, zoom: 1))
        let good = options.filter { $0.kept >= 0.85 * usual }
        guard let best = good.first(where: \.clear) ?? good.first else { return below }
        placed.focus = best.focus
        placed.zoom = best.zoom
        return placed
    }

    /// Größe des Bildes im Rahmen (füllt ihn, mal `zoom`).
    static func scaled(frame: CGSize, photo: CGSize, zoom: CGFloat) -> CGSize {
        let scale = max(frame.width / photo.width, frame.height / photo.height) * zoom
        return CGSize(width: photo.width * scale, height: photo.height * scale)
    }

    /// Sichtbarer Teil des Fotos in Einheiten 0 bis 1.
    static func visible(frame: CGSize, photo: CGSize, focus: CGPoint, zoom: CGFloat) -> CGRect {
        let size = scaled(frame: frame, photo: photo, zoom: zoom)
        return CGRect(x: (size.width - frame.width) * focus.x / size.width, y: (size.height - frame.height) * focus.y / size.height,
                      width: frame.width / size.width, height: frame.height / size.height)
    }
}

/// Umriss des Fotos mit ausgesparter Ecke unten rechts; `cut == .zero`: gewöhnliches gerundetes Rechteck.
struct PhotoCornerShape: Shape {
    var cut: CGSize = .zero
    var outer: CGFloat
    var inner: CGFloat

    /// Die Ecke wächst und schrumpft weich (Augenblick des Verkaufs).
    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(cut.width, cut.height) }
        set { cut = CGSize(width: newValue.first, height: newValue.second) }
    }

    func path(in rect: CGRect) -> Path {
        guard cut.width > 4, cut.height > 4 else {
            return Path(roundedRect: rect, cornerRadius: outer, style: .continuous)
        }
        let r = min(inner, cut.width / 2, cut.height / 2)
        let (left, top, right, bottom) = (rect.minX, rect.minY, rect.maxX, rect.maxY)
        let (x, y) = (right - cut.width, bottom - cut.height)
        var path = Path()
        path.move(to: CGPoint(x: left + outer, y: top))
        path.addArc(tangent1End: CGPoint(x: right, y: top), tangent2End: CGPoint(x: right, y: bottom), radius: outer)
        path.addArc(tangent1End: CGPoint(x: right, y: y), tangent2End: CGPoint(x: x, y: y), radius: r)
        path.addArc(tangent1End: CGPoint(x: x, y: y), tangent2End: CGPoint(x: x, y: bottom), radius: r)
        path.addArc(tangent1End: CGPoint(x: x, y: bottom), tangent2End: CGPoint(x: left, y: bottom), radius: r)
        path.addArc(tangent1End: CGPoint(x: left, y: bottom), tangent2End: CGPoint(x: left, y: top), radius: outer)
        path.addArc(tangent1End: CGPoint(x: left, y: top), tangent2End: CGPoint(x: right, y: top), radius: outer)
        path.closeSubpath()
        return path
    }
}

/// Foto mit Preis-Ecke. `onPhoto`/`onLabel` machen Foto bzw. Angabe antippbar (beide mit eigenem Namen für VoiceOver); ohne sie
/// ist der Baustein nur Bild und der Aufrufer beschreibt ihn.
struct PhotoCorner: View {
    let data: Data?
    let label: String?
    let kind: PhotoCornerKind
    let height: CGFloat
    var shape: ItemShape = .wearable
    var onPhoto: (() -> Void)? = nil
    var onLabel: (() -> Void)? = nil
    /// Verkauf: Die Angabe löst sich aus der Ecke und gleitet hinunter, das Foto wächst zur vollen Form zusammen.
    var closes = false
    /// Angabe in Nebenschrift-Grau (z. B. „– €“, solange nichts erkannt ist).
    var quiet = false
    /// Was VoiceOver zur Angabe sagt (z. B. „Preis 30 €, Vorschlag“).
    var spokenLabel: String? = nil
    /// Meldet ein zu dunkles oder unscharfes Foto (für die Zeile darunter).
    var onWeakness: ((PhotoWeakness?) -> Void)? = nil

    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var width: CGFloat = 0
    @State private var loaded: PhotoLook?

    private var look: PhotoLook? { data.flatMap { PhotoLook.cached(for: $0, points: kind.points) } ?? loaded }

    var body: some View {
        let look = data == nil ? nil : self.look
        let frame = CGSize(width: width, height: height)
        let place = PhotoCornerRule.place(label, kind: kind, frame: frame, photo: look?.image.size, map: look?.map,
                                          whole: shape.showsWhole, largeType: typeSize.isAccessibilitySize)
        let outline = PhotoCornerShape(cut: closes ? .zero : place.cut ?? .zero, outer: kind.outerRadius, inner: kind.innerRadius)
        VStack(alignment: .leading, spacing: 4) {
            Color.clear
                .frame(maxWidth: .infinity).frame(height: height)
                .overlay { picture(look, place: place, frame: frame) }
                .clipShape(outline)
                .contentShape(outline)
                .overlay { tapArea(outline, action: onPhoto, label: T("form.photos.title"), hint: T("form.photo.enlarge")) }
                .overlay(alignment: .bottomTrailing) {
                    if let label, let cut = place.cut {
                        button(text(label, size: place.fontSize)
                            .padding(.leading, kind.padding.leading).padding(.trailing, kind.padding.trailing)
                            .padding(.top, kind.padding.top * 0.6)
                            .frame(width: cut.width, height: cut.height))
                            .offset(y: closes ? 150 : 0)
                            .opacity(closes ? 0 : 1)
                    }
                }
                .background {
                    GeometryReader { proxy in
                        Color.clear.onAppear { width = proxy.size.width }
                            .onChange(of: proxy.size.width) { _, new in width = new }
                    }
                }
            if let label, place.cut == nil, width > 0 {
                button(text(label, size: place.fontSize).frame(minHeight: 44, alignment: .leading)).padding(.leading, 10)
                    .opacity(closes ? 0 : 1)
            }
        }
        .task(id: data.map { ThumbCache.key($0, pixels: kind.points) }) {
            guard let data else { loaded = nil; return }
            loaded = await PhotoLook.load(for: data, points: kind.points)
            onWeakness?(loaded?.weakness)
        }
    }

    @ViewBuilder
    private func picture(_ look: PhotoLook?, place: PhotoCornerPlacement, frame: CGSize) -> some View {
        let style = SurfaceStyle.current
        if let look, frame.width > 0 {
            if shape.showsWhole {
                // Möbel und Geräte ganz: eingepasst auf ruhigem Grund, die Ecke bleibt frei.
                style.secondaryButtonFill.color
                Image(uiImage: look.image).resizable().scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .padding(.horizontal, 12).padding(.top, 12)
                    .padding(.bottom, (place.cut?.height ?? 0) + 12)
            } else {
                let size = PhotoCornerRule.scaled(frame: frame, photo: look.image.size, zoom: place.zoom)
                Image(uiImage: look.image).resizable()
                    .frame(width: size.width, height: size.height)
                    .position(x: size.width / 2 - (size.width - frame.width) * place.focus.x,
                              y: size.height / 2 - (size.height - frame.height) * place.focus.y)
            }
        } else {
            style.secondaryButtonFill.color
            if data == nil {
                Image(systemName: "photo").font(.title).foregroundStyle(style.secondaryText.color).accessibilityHidden(true)
            }
        }
    }

    private func text(_ label: String, size: CGFloat) -> some View {
        // Bei Bedienungshilfen-Schrift wächst die Angabe mit; dann steht sie immer unter dem Foto.
        let large = typeSize.isAccessibilitySize
        let font: Font = large ? .largeTitle.weight(Font.Weight(kind.weight)) : .system(size: size, weight: Font.Weight(kind.weight))
        // Betrag und Börsenname sind je ein Wort: lieber etwas kleiner als mitten im Wort getrennt.
        return Text(verbatim: label)
            .font(font)
            .tracking(large ? 0 : -0.035 * size)
            .foregroundStyle(quiet ? SurfaceStyle.current.secondaryText.color : SurfaceStyle.current.primaryText.color)
            .lineLimit(1)
            .minimumScaleFactor(large ? 0.5 : 0.6)
    }

    @ViewBuilder
    private func button<Content: View>(_ content: Content) -> some View {
        if let onLabel {
            Button(action: onLabel) { content.contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .accessibilityLabel(spokenLabel ?? label ?? "")
                .accessibilityIdentifier("cornerLabel")
        } else {
            content.accessibilityLabel(spokenLabel ?? label ?? "")
        }
    }

    @ViewBuilder
    private func tapArea(_ outline: PhotoCornerShape, action: (() -> Void)?, label: String, hint: String) -> some View {
        if let action {
            Button(action: action) { Color.clear.contentShape(outline) }
                .buttonStyle(.plain)
                .accessibilityLabel(label)
                .accessibilityHint(hint)
        }
    }
}

private extension Font.Weight {
    init(_ weight: UIFont.Weight) {
        switch weight {
        case .light: self = .light
        case .semibold: self = .semibold
        default: self = .regular
        }
    }
}
