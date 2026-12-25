import SwiftUI
import PhotoCore

/// Regalbrett (grau) oder Rezeptbrett (schwarz) über die volle Breite.
struct Brett: View {
    var dicke: CGFloat = 4
    var farbe: Color = Kante.brett

    var body: some View { farbe.frame(maxWidth: .infinity).frame(height: dicke).accessibilityHidden(true) }
}

/// Dreht um einen Punkt, der vom rechten und vom unteren Rand aus gemessen ist (die Brettkante).
private struct Kippen: GeometryEffect {
    var grad: Double
    let vonRechts: CGFloat
    let vonUnten: CGFloat

    var animatableData: Double {
        get { grad }
        set { grad = newValue }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        let x = size.width - vonRechts
        let y = size.height - vonUnten
        let drehung = CGAffineTransform(translationX: x, y: y)
            .rotated(by: CGFloat(grad * .pi / 180))
            .translatedBy(x: -x, y: -y)
        return ProjectionTransform(drehung)
    }
}

/// Ein Wort, das über die Kante ins Rot ragt: dunkel auf dem Grund, weiß auf dem Rot. Mit `grad` 0 steht es gerade.
struct KippWort: View {
    let name: String
    /// Schriftgröße, schon mit der Schriftgröße des iPhones gerechnet.
    let groesse: CGFloat
    /// Breite des Rots am rechten Rand.
    let kante: CGFloat
    var hoechsterUeberstand: CGFloat = 95
    var grad: Double = 8
    var zeilen = 1

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var liegt = false

    private var ueberstand: CGFloat {
        Kante.ueberstand(wortBreite: Kante.wortBreite(name, groesse), hoechstens: hoechsterUeberstand)
    }

    var body: some View {
        ZStack {
            wort.foregroundStyle(Kante.tinte).mask { maske(rechts: false) }
            wort.foregroundStyle(Color.white).mask { maske(rechts: true) }.accessibilityHidden(true)
        }
        // Gekippt ragt das Wort übers Brett. Gerade steht es darüber, sonst schnitte das Brett Unterlängen ab.
        .padding(.bottom, grad == 0 ? 0 : -0.1 * groesse)
        .zIndex(1)
        .onAppear {
            guard !liegt else { return }
            if reduceMotion { liegt = true } else {
                withAnimation(.spring(response: 0.55, dampingFraction: 0.6).delay(0.25)) { liegt = true }
            }
        }
    }

    private var wort: some View {
        Text(name)
            .font(.system(size: groesse, weight: .semibold))
            .tracking(-0.025 * groesse)
            .lineLimit(zeilen)
            .minimumScaleFactor(zeilen == 1 ? 0.45 : 0.8)
            .padding(.leading, Kante.rand)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.trailing, max(kante - ueberstand, 0))
            .modifier(Kippen(grad: liegt ? grad : 0, vonRechts: kante, vonUnten: 0.24 * groesse))
    }

    private func maske(rechts: Bool) -> some View {
        HStack(spacing: 0) {
            Rectangle().opacity(rechts ? 0 : 1)
            Rectangle().opacity(rechts ? 1 : 0).frame(width: kante)
        }
        .padding(.vertical, -240)
    }
}

/// Zeile im Kühlschrank: Wort links, Tage rechts, darunter das Brett. Bei großer Schrift stehen die Tage unter dem Brett.
struct FachZeile: View {
    let name: String
    let rechts: String
    var haken: Bool?
    var gedimmt = false
    var brett: CGFloat = 4
    var betont = false

    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .title2) private var groesse: CGFloat = 27

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                if let haken { Haken(an: haken) }
                wort
                if !isLarge {
                    Spacer(minLength: 0)
                    tage.layoutPriority(1)
                }
            }
            .padding(.horizontal, Kante.rand)
            .padding(.top, isLarge ? 18 : 12)
            Brett(dicke: isLarge ? 7 : brett)
            if isLarge { tage.padding(.horizontal, Kante.rand).padding(.top, 6) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var wort: some View {
        let platz = Kante.breite - 2 * Kante.rand - (haken == nil ? 0 : 44)
        let size = Kante.passend(name, groesse, platz: platz)
        return Text(name)
            .font(.system(size: size, weight: .semibold))
            .tracking(-0.025 * size)
            .foregroundStyle(gedimmt ? Kante.grau : Kante.tinte)
            .lineLimit(isLarge ? 3 : 2)
            .minimumScaleFactor(0.7)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var tage: some View {
        Text(rechts)
            .font(isLarge ? .title3 : .subheadline.weight(betont ? .semibold : .regular))
            .foregroundStyle(betont ? Kante.tinte : Kante.grau)
            .fixedSize(horizontal: !isLarge, vertical: true)
    }
}

/// Runder Haken: gefüllt = ja.
struct Haken: View {
    let an: Bool
    @ScaledMetric(relativeTo: .title2) private var groesse: CGFloat = 26

    var body: some View {
        ZStack {
            Circle().fill(an ? Kante.tinte : Color.clear)
            Circle().strokeBorder(an ? Kante.tinte : Kante.grau, lineWidth: 1.8)
            if an { Image(systemName: "checkmark").font(.system(size: groesse * 0.46, weight: .bold)).foregroundStyle(Kante.grund) }
        }
        .frame(width: groesse, height: groesse)
        // Der Kreis hat keine Grundlinie: So sitzt er mittig neben dem Wort.
        .alignmentGuide(.firstTextBaseline) { $0[.bottom] - groesse * 0.14 }
        .accessibilityHidden(true)
    }
}

/// Wort nur als Umriss: fehlt noch. Der Umriss entsteht aus versetzten Kopien; bei „Kontrast erhöhen“ ist das Wort gefüllt.
struct HohlWort: View {
    let name: String
    var groesse: CGFloat = 50
    var voll = false

    @Environment(\.colorSchemeContrast) private var kontrast
    @ScaledMetric(relativeTo: .largeTitle) private var faktor: CGFloat = 1

    private static let richtungen: [CGSize] = (0..<12).map { index in
        let winkel = Double(index) / 12 * 2 * .pi
        return CGSize(width: cos(winkel) * 1.4, height: sin(winkel) * 1.4)
    }

    private var istVoll: Bool { voll || kontrast == .increased }

    var body: some View {
        let size = Kante.passend(name, min(groesse * faktor, 76), platz: Kante.breite - 2 * Kante.rand - 44)
        ZStack(alignment: .leading) {
            if !istVoll {
                ForEach(0..<Self.richtungen.count, id: \.self) { index in
                    text(size).foregroundStyle(Kante.tinte).offset(Self.richtungen[index])
                }
                .accessibilityHidden(true)
            }
            text(size).foregroundStyle(istVoll ? Kante.tinte : Kante.grund)
        }
    }

    private func text(_ size: CGFloat) -> some View {
        Text(name).font(.system(size: size, weight: .semibold))
            .lineLimit(2)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// „Beispiel“ an allem, was nicht aus einem eigenen Foto stammt.
struct BeispielZeile: View {
    var body: some View { Text(T("demo.example")).font(.subheadline).foregroundStyle(Kante.grau) }
}

/// Hinweis zum Schutz: Zeichen und Satz in Tinte, denn Rot bleibt dem Fälligen vorbehalten.
struct Warnung: View {
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill").accessibilityHidden(true)
            Text(text).fixedSize(horizontal: false, vertical: true)
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(Kante.tinte)
        .accessibilityElement(children: .combine)
    }
}

/// Untere Leiste: vier Bereiche, die Kamera steht als Knopf auf den Seiten. Bei sehr großer Schrift nur Zeichen,
/// gedrückt halten zeigt das Wort groß.
struct RestlosTabBar: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var selection: String

    private struct Bereich: Identifiable {
        let id: String
        let title: String
        let symbol: String
    }

    private var bereiche: [Bereich] {
        [Bereich(id: "fridge", title: T("tab.fridge"), symbol: "refrigerator"),
         Bereich(id: "recipes", title: T("tab.recipes"), symbol: "book.closed"),
         Bereich(id: "shopping", title: T("tab.shopping"), symbol: "bag"),
         Bereich(id: "balance", title: T("tab.balance"), symbol: "text.alignleft")]
    }

    var body: some View {
        VStack(spacing: 0) {
            Linie()
            HStack(spacing: 0) {
                ForEach(bereiche) { knopf($0) }
            }
            .padding(.horizontal, 8)
            .padding(.top, 6)
        }
        .background(Kante.grund)
    }

    private func knopf(_ bereich: Bereich) -> some View {
        let isOn = selection == bereich.id
        return Button {
            if !isOn { Haptics.tick() }
            selection = bereich.id
        } label: {
            VStack(spacing: 3) {
                Image(systemName: bereich.symbol)
                    .font(.system(size: 21, weight: isOn ? .semibold : .regular))
                    .symbolVariant(isOn ? .fill : .none)
                    .frame(height: 27)
                if !typeSize.isAccessibilitySize {
                    Text(bereich.title)
                        .font(.system(size: 11, weight: isOn ? .semibold : .medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
            }
            .foregroundStyle(isOn ? Kante.tinte : Kante.grau)
            .frame(maxWidth: .infinity, minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(bereich.title)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityShowsLargeContentViewer {
            Image(systemName: bereich.symbol)
            Text(bereich.title)
        }
    }
}
