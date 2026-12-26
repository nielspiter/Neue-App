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

/// Ein Wort, das über die Kante ragt: dunkel auf dem Grund, weiß auf dem Rot (in der Bilanz dunkel auf Grau). Mit `grad` 0 steht es gerade.
struct KippWort: View {
    let name: String
    /// Schriftgröße, schon mit der Schriftgröße des iPhones gerechnet.
    let groesse: CGFloat
    /// Breite des Felds am rechten Rand.
    let kante: CGFloat
    /// Schriftfarbe auf dem Feld.
    var imFeld: Color = .white
    var hoechsterUeberstand: CGFloat = 95
    var grad: Double = 8
    var zeilen = 1
    var weight: Font.Weight = .semibold
    /// Größte Schrift: Im Rot steht genau der letzte Buchstabe, nie ein halber.
    var ganzerBuchstabe = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var liegt = false

    private var anzeige: String {
        ganzerBuchstabe ? Kante.umbruch(name, groesse, platz: Kante.breite - Kante.rand - kante) : name
    }

    private var ueberstand: CGFloat {
        if ganzerBuchstabe { return min(Kante.letzterBuchstabe(anzeige, groesse), kante - 4) }
        return Kante.ueberstand(wortBreite: Kante.wortBreite(name, groesse), hoechstens: hoechsterUeberstand)
    }

    var body: some View {
        ZStack {
            wort.foregroundStyle(Kante.tinte).mask { maske(rechts: false) }
            wort.foregroundStyle(imFeld).mask { maske(rechts: true) }.accessibilityHidden(true)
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
        Text(anzeige)
            .font(.system(size: groesse, weight: weight))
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

/// Zeile im Kühlschrank: Wort links, Tage rechts, darunter eine feine Linie. Nur mit `haupt` ist das Wort groß und fett. Bei großer Schrift stehen die Tage unter dem Wort; das Brett schließt die Zeile ab.
struct FachZeile: View {
    let name: String
    /// Rechts stehen immer die Tage (oder der Zustand), Mengen klein hinter dem Namen.
    let rechts: String
    var menge = ""
    var haken: Bool?
    var gedimmt = false
    var brett: CGFloat = 1
    /// Größe des Worts, wenn es das fälligste Lebensmittel der Seite ist.
    var haupt: CGFloat?
    var betont = false
    /// Muss heute weg: Die Tage stehen weiß im Rot.
    var rot = false
    /// Farbe des Felds hinter den Tagen und der Schrift darauf. Grau heißt weggeworfen.
    var feld: Color = Kante.rot
    var imFeld: Color = .white
    var gestrichen = false
    /// Gehört zur Zeile und steht deshalb über dem Brett, etwa das Gericht zu einer Zutat.
    var zusatz: String?
    var brettFarbe: Color = Kante.brett
    /// Kleines Zeichen hinter der Angabe, etwa für eine Auswahl.
    var zeichen: String?
    /// Zeigt die Angabe rechts immer ganz, auch über mehrere Zeilen (Allergien).
    var ganz = false

    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .title2) private var faktor: CGFloat = 1

    private static let rotBreite: CGFloat = 84

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                if let haken { Haken(an: haken, neben: haupt ?? 21) }
                wort.layoutPriority(ganz ? 2 : 0)
                if !isLarge {
                    if !menge.isEmpty { mengeText.lineLimit(1) }
                    Spacer(minLength: 0)
                    if rot { tageImRot.frame(width: Self.rotBreite) } else { tage.layoutPriority(1) }
                }
            }
            .padding(.leading, Kante.rand)
            .padding(.trailing, rot && !isLarge ? 0 : Kante.rand)
            .padding(.top, isLarge ? 18 : 12)
            // Luft für Unterlängen: Ein „g“ stieße sonst an das Brett.
            .padding(.bottom, isLarge ? 10 : 8)
            if let zusatz {
                Text(zusatz).font(.subheadline).foregroundStyle(Kante.grau)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, haken == nil || isLarge ? Kante.rand : 58)
                    .padding(.trailing, Kante.rand)
                    .padding(.top, isLarge ? 0 : -6)
                    .padding(.bottom, isLarge ? 14 : 10)
            }
            if isLarge { angaben }
            Brett(dicke: isLarge ? brett * 1.75 : brett, farbe: brettFarbe).padding(.trailing, rot && !isLarge ? Self.rotBreite : 0)
        }
        .background(alignment: .trailing) {
            if rot && !isLarge { feld.frame(width: Self.rotBreite).accessibilityHidden(true) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    /// Größte Schrift: Menge und Tage gehören zum Wort und stehen deshalb über dem Brett.
    @ViewBuilder
    private var angaben: some View {
        if !menge.isEmpty { mengeText.padding(.horizontal, Kante.rand).padding(.bottom, 6) }
        if rot {
            schild.padding(.bottom, 16)
        } else if !rechts.isEmpty {
            tage.padding(.horizontal, Kante.rand).padding(.bottom, 14)
        }
    }

    private var wort: some View {
        let platz = Kante.breite - 2 * Kante.rand - (haken == nil ? 0 : 44)
        let size = Kante.passend(name, (haupt ?? 21) * faktor, platz: platz)
        return Text(name)
            .font(.system(size: size, weight: haupt == nil ? .regular : .semibold))
            .tracking(-0.025 * size)
            .strikethrough(gestrichen)
            .foregroundStyle(gedimmt ? Kante.grau : Kante.tinte)
            .lineLimit(isLarge ? 3 : 2)
            .minimumScaleFactor(0.7)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var mengeText: some View {
        Text(menge).font(isLarge ? .title3 : .subheadline).foregroundStyle(Kante.grau)
    }

    /// Der Zustand als Schild (größte Schrift).
    private var schild: some View {
        tageImRot
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .background(feld)
            .padding(.leading, Kante.rand)
    }

    private var tageImRot: some View {
        Text(rechts)
            .font(isLarge ? .title3.weight(.semibold) : .subheadline.weight(.semibold))
            .foregroundStyle(imFeld)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }

    private var tage: some View {
        HStack(spacing: 5) {
            Text(rechts).multilineTextAlignment(isLarge ? .leading : .trailing).fixedSize(horizontal: !isLarge && !ganz, vertical: true)
            if let zeichen { Image(systemName: zeichen).imageScale(.small).accessibilityHidden(true) }
        }
        .font(isLarge ? .title3 : .subheadline)
        .foregroundStyle(betont ? Kante.tinte : Kante.grau)
    }
}

/// Runder Haken: gefüllt = ja.
struct Haken: View {
    let an: Bool
    /// Schriftgröße des Worts daneben.
    var neben: CGFloat = 21
    @ScaledMetric(relativeTo: .title2) private var groesse: CGFloat = 26

    var body: some View {
        ZStack {
            Circle().fill(an ? Kante.tinte : Color.clear)
            Circle().strokeBorder(an ? Kante.tinte : Kante.grau, lineWidth: 1.8)
            if an { Image(systemName: "checkmark").font(.system(size: groesse * 0.46, weight: .bold)).foregroundStyle(Kante.grund) }
        }
        .frame(width: groesse, height: groesse)
        // Der Kreis hat keine Grundlinie: So sitzt er mittig neben dem Wort.
        .alignmentGuide(.firstTextBaseline) { _ in groesse / 2 + 0.352 * neben * groesse / 26 }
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
        // Der Umriss macht jeden Buchstaben breiter: Mehr Abstand, sonst stoßen sie zusammen.
        let size = Kante.passend(name, min(groesse * faktor, 76), platz: (Kante.breite - 2 * Kante.rand - 44) * (istVoll ? 1 : 0.9))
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
            .tracking(istVoll ? 0 : max(3.2, 0.06 * size))
            .lineLimit(2)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Leere Seite: Ein großes Wort steht auf dem Brett, als Umriss (kommt noch) oder gefüllt (stimmt schon).
struct LeeresBrett: View {
    let wort: String
    let text: String
    var voll = false
    var schwarz = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HohlWort(name: wort, voll: voll).padding(.horizontal, Kante.rand).padding(.top, 84)
            Brett(dicke: schwarz ? 8 : 4, farbe: schwarz ? Kante.tinte : Kante.brett)
            Text(text).foregroundStyle(Kante.grau)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Kante.rand)
                .padding(.top, 20)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Fortschritt als Brett: Das schwarze Brett wächst von links.
struct FortschrittsBrett: View {
    let fertig: Int
    let alle: Int

    var body: some View {
        let offen = Kante.kochRot(offen: alle - fertig, alle: alle, breite: Kante.breite)
        HStack(spacing: 0) {
            Kante.tinte
            Kante.brett.frame(width: offen)
        }
        .frame(height: 6)
        .accessibilityHidden(true)
    }
}

/// Ein Wort kippt vom grauen Brett ins Feld am rechten Rand (rot = heute fällig, grau = weggeworfen); `imRot` steht darunter weiß auf dem Rot.
struct KippFach: View {
    let name: String
    let groesse: CGFloat
    let kante: CGFloat
    var grad: Double = 6
    var brett: CGFloat = 4
    var oben: CGFloat = 26
    var imRot: String?
    var istGrau = false

    private var ueberstand: CGFloat { min(90, max(kante - 8, 0)) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            KippWort(name: name, groesse: groesse, kante: kante, imFeld: istGrau ? Kante.tinte : .white, hoechsterUeberstand: ueberstand, grad: grad)
                .padding(.top, oben)
            Brett(dicke: brett).padding(.trailing, kante)
            if let imRot {
                Text(imRot).font(.body.weight(.semibold)).foregroundStyle(Color.white)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .padding(.horizontal, 6)
                    .frame(width: kante)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.top, 16)
                    .padding(.bottom, 12)
            } else {
                Color.clear.frame(height: 14)
            }
        }
        .background(alignment: .trailing) { (istGrau ? Kante.brett : Kante.rot).frame(width: kante).accessibilityHidden(true) }
        .contentShape(Rectangle())
    }
}

/// „Beispiel“ an allem, was nicht aus einem eigenen Foto stammt.
struct BeispielZeile: View {
    var body: some View { Text(T("demo.example")).font(.subheadline).foregroundStyle(Kante.grau) }
}

/// Foto zur Gerichtsart. Es steht auf dem Brett, das darunter folgt; das Schild daran sagt immer, dass es ein Beispiel ist.
/// Auf kleinen Fotos reicht „Beispiel“, sonst deckt das Schild den Teller zu.
struct GerichtFoto: View {
    let datei: String
    let hoehe: CGFloat
    var klein = false

    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: hoehe)
            .overlay {
                if let bild = UIImage(named: datei + ".jpg") {
                    Image(uiImage: bild).resizable().scaledToFill().accessibilityHidden(true)
                }
            }
            .clipped()
            .overlay(alignment: .bottomLeading) {
                Text(T(klein ? "demo.example" : "photo.example"))
                    .font(.caption2)
                    .foregroundStyle(Kante.tinte)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Kante.grund)
                    .padding(.leading, klein ? 0 : Kante.rand)
            }
            // Das Foto ist größer als sein Rahmen und finge sonst Tipper daneben ab.
            .allowsHitTesting(false)
    }
}

/// Text, der nur zwischen Wörtern umbricht: Das System trennte sonst „Cherryto-maten“.
struct GanzeWoerter: View {
    let text: String
    let stil: UIFont.TextStyle
    let schrift: Font
    let platz: CGFloat
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(typeSize))
        let size = UIFont.preferredFont(forTextStyle: stil, compatibleWith: traits).pointSize
        // Etwas Luft, weil `umbruch` die engere halbfette Schrift misst.
        Text(Kante.umbruch(text, size, platz: platz * 0.93))
            .font(schrift)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(text)
    }
}

/// Ein Gericht als Zeile: Name, Zeit und Pfeil neben dem Foto, alles zusammen auf dem schwarzen Rezeptbrett.
/// Ohne Foto oder in größter Schrift hat der Text die ganze Breite.
struct GerichtZeile: View {
    let titel: String
    /// In Tinte unter dem Namen, etwa „Cherrytomaten: noch 2 Tage“.
    var hinweis: String?
    var angabe = ""
    var datei: String?
    var groesse: CGFloat = 20
    var stark = false
    var pfeil = true

    @ScaledMetric(relativeTo: .title2) private var faktor: CGFloat = 1

    private static let foto = CGSize(width: 126, height: 84)

    private var platz: CGFloat {
        let bild: CGFloat = datei == nil ? 0 : Self.foto.width
        let zeichen: CGFloat = pfeil ? 24 : 0
        let randRechts: CGFloat = datei == nil ? Kante.rand : 12
        return Kante.breite - Kante.rand - randRechts - bild - zeichen
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .bottom, spacing: 0) {
                HStack(alignment: .center, spacing: 12) {
                    texte.frame(maxWidth: .infinity, alignment: .leading)
                    if pfeil {
                        Image(systemName: "chevron.right").font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Kante.grau).frame(width: 12).accessibilityHidden(true)
                    }
                }
                .padding(.leading, Kante.rand)
                .padding(.trailing, datei == nil ? Kante.rand : 12)
                .padding(.vertical, 6)
                .frame(minHeight: datei == nil ? 0 : Self.foto.height)
                if let datei {
                    GerichtFoto(datei: datei, hoehe: Self.foto.height, klein: true).frame(width: Self.foto.width)
                }
            }
            Brett(dicke: stark ? 8 : 1, farbe: Kante.tinte)
        }
        .fixedSize(horizontal: false, vertical: true)
        .contentShape(Rectangle())
    }

    private var texte: some View {
        let size = Kante.passend(titel, groesse * faktor, platz: platz)
        return VStack(alignment: .leading, spacing: 4) {
            Text(titel)
                .font(.system(size: size, weight: stark ? .semibold : .regular)).tracking(-0.025 * size)
                .fixedSize(horizontal: false, vertical: true)
            if let hinweis { GanzeWoerter(text: hinweis, stil: .subheadline, schrift: .subheadline, platz: platz) }
            if !angabe.isEmpty {
                GanzeWoerter(text: angabe, stil: .subheadline, schrift: .subheadline, platz: platz).foregroundStyle(Kante.grau)
            }
        }
        .multilineTextAlignment(.leading)
    }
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
