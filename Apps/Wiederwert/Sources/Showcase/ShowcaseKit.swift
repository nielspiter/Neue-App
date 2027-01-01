import SwiftUI
import UIKit
import PhotoCore

// Design „Schaufenster“, Runde 6 (25.12.2026): Raster und Bausteine, die jede Seite nutzt.

extension Money {
    /// Betrag, der seine Cent zeigt, wenn er welche hat (H5): „83 €“, „83,50 €“.
    static func exact(_ value: Double, currency: String = "EUR") -> String {
        let value = (value * 100).rounded() / 100
        return format(value, currency: currency, cents: value != value.rounded())
    }
}

/// Größe des iPhones; `-shotWidth 320` (nur Belegbilder) stellt das kleinste iPhone nach.
@MainActor
enum PhoneSize {
    static let shotWidth = UserDefaults.standard.integer(forKey: "shotWidth")
    static let size: CGSize = shotWidth > 0 ? CGSize(width: CGFloat(shotWidth), height: 568) : UIScreen.main.bounds.size
    /// Unter 360 pt breit (iPhone SE der ersten Generation, vergrößerte Anzeige).
    static var isNarrow: Bool { size.width < 360 }
    /// iPhones mit wenig Höhe: Zeilen statt Kacheln, niedrigere Fotos.
    static var isShort: Bool { size.height < 700 }
    /// iPhone mit Balken am unteren Rand: Der sichere Bereich hält schon den Abstand.
    static var hasHomeBar: Bool { size.height / max(size.width, 1) > 1.9 }
}

/// Nur für Belegbilder (`-shotWidth 320`): die Seite in der Größe des kleinsten iPhones.
private struct ShotFrame: ViewModifier {
    let sheet: Bool

    func body(content: Content) -> some View {
        if PhoneSize.shotWidth > 0 {
            content
                .frame(width: PhoneSize.size.width, height: PhoneSize.size.height - (sheet ? 40 : 20), alignment: .top)
                .clipped()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(Color(uiColor: .systemGray3).ignoresSafeArea())
        } else {
            content
        }
    }
}

extension View {
    func shotFrame(sheet: Bool = false) -> some View { modifier(ShotFrame(sheet: sheet)) }
}

// MARK: - Foto füllt die Seite

/// Seite mit großem Foto: Es wird so hoch, dass der Inhalt bis zur Faltkante genau über dem Fuß endet. Darunter beginnt `rest`, nie mit
/// halber Zeile. Passt es nicht, bleibt das Foto bei seiner kleinsten Höhe und die Seite rollt.
struct FoldPage<Photo: View, Fold: View, Rest: View>: View {
    let range: ClosedRange<CGFloat>
    /// Sehr große Schrift: Das Foto hat seine feste Höhe, die Angabe steht darunter.
    var ownHeight = false
    /// Abstand über dem Foto.
    var top: CGFloat = 0
    /// Folgt direkt auf die Angabe: beim Öffnen ganz über dem Knopf zu sehen oder gar nicht, nie angeschnitten.
    var next: AnyView?
    @ViewBuilder let photo: () -> Photo
    @ViewBuilder let fold: () -> Fold
    @ViewBuilder let rest: () -> Rest

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                FoldLayout(height: proxy.size.height - top, range: range, ownHeight: ownHeight, whole: next != nil) {
                    VStack(spacing: 0) { photo() }
                    VStack(alignment: .leading, spacing: 0) { fold() }.frame(maxWidth: .infinity, alignment: .leading)
                    if let next { next.frame(maxWidth: .infinity, alignment: .leading) }
                    VStack(alignment: .leading, spacing: 0) { rest() }.frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.top, top)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)
            // Nur für Belegbilder (`-shotDraftEnd YES`): das untere Ende der Seite.
            .defaultScrollAnchor(UserDefaults.standard.bool(forKey: "shotDraftEnd") ? .bottom : nil)
            // Auf kleinen iPhones zeigt der Rollbalken kurz, dass es unten weitergeht.
            .scrollIndicatorsFlash(onAppear: PhoneSize.isShort)
        }
    }
}

struct FoldLayout: Layout {
    let height: CGFloat
    let range: ClosedRange<CGFloat>
    var ownHeight = false
    /// Was auf die Angabe folgt, endet nie halb hinter dem Knopf.
    var whole = false

    /// Höhe des Fotos (reine Rechnung, testbar).
    static func photoHeight(available: CGFloat, content: CGFloat, range: ClosedRange<CGFloat>) -> CGFloat {
        min(max((available - content).rounded(.down), range.lowerBound), range.upperBound)
    }

    /// Bliebe unter dem höchsten Foto noch Platz, kommt der nächste Block ganz dazu. Passt er nicht, füllt das Foto den Rest: So ist
    /// am Knopf nie eine Zeile angeschnitten. `next`: Höhen der folgenden Blöcke.
    static func wholeHeight(available: CGFloat, content: CGFloat, next: [CGFloat], range: ClosedRange<CGFloat>) -> CGFloat {
        var height: CGFloat = (available - content).rounded(.down)
        // Der weiche Übergang über dem Knopf soll die letzte Zeile nicht bleichen.
        var air: CGFloat = 10
        for block in next where height > range.upperBound {
            let less: CGFloat = (height - block - air).rounded(.down)
            if less < range.lowerBound { return height }
            height = less
            air = 0
        }
        return min(max(height, range.lowerBound), range.upperBound)
    }

    private func heights(_ width: CGFloat, _ subviews: Subviews) -> [CGFloat] {
        let free = ProposedViewSize(width: width, height: nil)
        let content = subviews.dropFirst().map { $0.sizeThatFits(free).height }
        guard let first = subviews.first else { return [] }
        if ownHeight { return [first.sizeThatFits(free).height] + content }
        let photo: CGFloat = whole
            ? Self.wholeHeight(available: height, content: content.first ?? 0, next: Array(content.dropFirst()), range: range)
            : Self.photoHeight(available: height, content: content.first ?? 0, range: range)
        return [photo] + content
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 0
        return CGSize(width: width, height: heights(width, subviews).reduce(0, +))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for (view, height) in zip(subviews, heights(bounds.width, subviews)) {
            view.place(at: CGPoint(x: bounds.minX, y: y), proposal: ProposedViewSize(width: bounds.width, height: height))
            y += height
        }
    }
}

// MARK: - Leisten

/// Oberste Zeile einer Seite: runder Knopf links, Titel mittig, rechts höchstens ein runder Knopf. In Blättern (`sheet`) mit mehr
/// Abstand zur Oberkante.
struct PageBar<Trailing: View>: View {
    let title: String
    var short: String? = nil
    var closes = false
    var sheet = false
    /// Was VoiceOver zum Schließen sagt (ohne Angabe „Schließen“ bzw. „Zurück“).
    var spokenBack: String? = nil
    let onBack: () -> Void
    @ViewBuilder let trailing: () -> Trailing
    @Environment(\.barGround) private var ground
    @Environment(\.inSheet) private var inSheet

    var body: some View {
        let style = SurfaceStyle.current
        ZStack {
            ViewThatFits(in: .horizontal) {
                Text(title).lineLimit(1)
                if let short { Text(short).lineLimit(1) }
                Text(title).font(.subheadline.weight(.semibold)).multilineTextAlignment(.center).lineLimit(2)
            }
            .font(.body.weight(.semibold))
            .foregroundStyle(style.primaryText.color)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(title)
            .accessibilityAddTraits(.isHeader)
            .padding(.horizontal, 52)
            HStack {
                Button(action: onBack) { RoundIcon(systemImage: closes ? "xmark" : "chevron.left", onPage: true) }
                    .accessibilityLabel(spokenBack ?? T(closes ? "common.close" : "show.back"))
                    .accessibilityIdentifier(closes ? "closePage" : "backPage")
                Spacer(minLength: 0)
                trailing()
            }
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .frame(maxWidth: .infinity, minHeight: 44)
        .padding(.horizontal, 16)
        .padding(.top, sheet || inSheet ? 14 : 3)
        .padding(.bottom, 6)
        .background((ground ?? style.background.color).ignoresSafeArea(edges: .top))
    }
}

private struct InSheetKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// Auch Unterseiten in einem Blatt beginnen mit dem Abstand zur Blattkante.
    var inSheet: Bool {
        get { self[InSheetKey.self] }
        set { self[InSheetKey.self] = newValue }
    }
}

private struct BarGroundKey: EnvironmentKey {
    static let defaultValue: Color? = nil
}

extension EnvironmentValues {
    /// Grund der obersten Zeile, wo er nicht der Seitengrund ist (Profil: Grund der Listen-Zeilen des Systems).
    var barGround: Color? {
        get { self[BarGroundKey.self] }
        set { self[BarGroundKey.self] = newValue }
    }
}

extension View {
    /// Eigene oberste Zeile statt der Titelleiste des Systems; Zurückwischen bleibt.
    func pageBar<Trailing: View>(_ title: String, short: String? = nil, closes: Bool = false, sheet: Bool = false, spokenBack: String? = nil,
                                 onBack: @escaping () -> Void, @ViewBuilder trailing: @escaping () -> Trailing) -> some View {
        safeAreaInset(edge: .top, spacing: 0) {
            PageBar(title: title, short: short, closes: closes, sheet: sheet, spokenBack: spokenBack, onBack: onBack, trailing: trailing)
        }
        .toolbar(.hidden, for: .navigationBar)
        .background { SwipeBack().accessibilityHidden(true) }
    }

    func pageBar(_ title: String, short: String? = nil, closes: Bool = false, sheet: Bool = false, spokenBack: String? = nil,
                 onBack: @escaping () -> Void) -> some View {
        pageBar(title, short: short, closes: closes, sheet: sheet, spokenBack: spokenBack, onBack: onBack) { EmptyView() }
    }
}

/// „Schließen“/„Abbrechen“ in einer Titelleiste des Systems: neue Oberfläche als Zeichen, sonst wie bisher als Wort. VoiceOver liest das Wort.
struct BarCloseLabel: View {
    let title: String
    init(_ title: String) { self.title = title }

    var body: some View {
        if NewSurface.isOn {
            Image(systemName: "xmark").font(.system(size: 15, weight: .semibold)).accessibilityLabel(title)
        } else {
            Text(title)
        }
    }
}

// MARK: - Pillen und Text

/// Kleine graue Taste in einer Zeile („Noch nicht“, „Ja“, „Andere“): 36 pt hoch, Tippfläche 44.
struct QuietPill: View {
    let label: String
    /// Was VoiceOver sagt, wenn die Aufschrift allein nicht reicht.
    var spoken: String? = nil
    /// Die Tippfläche wächst nur nach oben (über einer Reihe von Knöpfen).
    var growsUp = false
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            PillFace(label: label)
                .padding(.top, growsUp ? 8 : 4).padding(.bottom, growsUp ? 0 : 4)
                .contentShape(Rectangle())
                .padding(.top, growsUp ? -8 : -4).padding(.bottom, growsUp ? 0 : -4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(spoken ?? label)
    }
}

struct PillFace: View {
    let label: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let style = SurfaceStyle.current
        let large = typeSize.isAccessibilitySize
        Text(label)
            .font(large ? .system(size: 28, weight: .semibold) : (PhoneSize.isNarrow ? Font.footnote : Font.subheadline).weight(.semibold))
            .foregroundStyle(style.primaryText.color)
            .lineLimit(1)
            .padding(.horizontal, large ? 20 : PhoneSize.isNarrow ? 9 : 14)
            .frame(minHeight: large ? 60 : 36)
            .background(style.secondaryButtonFill.color, in: RoundedRectangle(cornerRadius: large ? 30 : 18, style: .continuous))
            .fixedSize(horizontal: true, vertical: false)
    }
}

/// Text, dessen Zeilen etwa gleich lang sind: nie ein einzelnes Wort in der letzten Zeile eines Titels.
struct Balanced: Layout {
    private func width(_ view: LayoutSubview, _ full: CGFloat) -> CGFloat {
        let height = view.sizeThatFits(ProposedViewSize(width: full, height: nil)).height
        let line = view.sizeThatFits(.unspecified).height
        guard full.isFinite, height > line * 1.3 else { return full }
        var low = full / 2, high = full
        for _ in 0..<7 {
            let middle = (low + high) / 2
            if view.sizeThatFits(ProposedViewSize(width: middle, height: nil)).height <= height { high = middle } else { low = middle }
        }
        return high.rounded(.up)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let view = subviews.first else { return .zero }
        return view.sizeThatFits(ProposedViewSize(width: width(view, proposal.width ?? .infinity), height: nil))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: bounds.origin, proposal: ProposedViewSize(width: bounds.width, height: nil))
    }
}

/// Nummerierte Zeilen („So geht’s“, Tipps, Versand).
struct NumberedLines: View {
    let lines: [String]
    /// Größe der Ziffer; der Text daneben bleibt gleich.
    var digits: CGFloat = 28
    var small = false
    var spacing: CGFloat = 14

    var body: some View {
        let style = SurfaceStyle.current
        VStack(alignment: .leading, spacing: spacing) {
            ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                HStack(alignment: .firstTextBaseline, spacing: small ? 14 : 16) {
                    Text(verbatim: String(index + 1))
                        .font(small ? .subheadline : .system(size: digits, weight: .light))
                        .foregroundStyle(small ? style.secondaryText.color : style.primaryText.color)
                        .frame(minWidth: small ? 8 : 18, alignment: .leading)
                    Text(line).font(small ? .subheadline : .body).foregroundStyle(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}
