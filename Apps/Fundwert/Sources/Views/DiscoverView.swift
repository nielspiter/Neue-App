import SwiftUI
import SwiftData
import PhotoCore

/// Start: die letzten drei Stücke auf Brettern mit derselben Skala. Wer mehr wert ist, steht weiter rechts. Darunter Fotografieren und Preis prüfen.
struct DiscoverView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Find.createdAt, order: .reverse) private var finds: [Find]
    @Query(sort: \Piece.createdAt, order: .reverse) private var pieces: [Piece]
    let onScan: () -> Void
    let onFlea: () -> Void

    private var gross: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let stuecke = Schaustueck.juengste(finds, pieces, 3)
        // Dieselbe Skala wie in der Sammlung: Ein Stück steht hier und dort an derselben Stelle.
        let skala = Preisskala.gemeinsam(stuecke.map(\.wert), sammlung: Stueckwert.sammlung(finds, pieces))
        NavigationStack {
            GeometryReader { geo in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        kopf(leer: stuecke.isEmpty)
                        // Auf kleinen Geräten etwas niedriger, damit auch die anderen Stücke zu sehen sind.
                        let hoehe: CGFloat = gross ? 190 : geo.size.height > 590 ? 196 : 150
                        if stuecke.isEmpty {
                            // Noch nichts fotografiert: ein Beispiel, als solches beschriftet. Es steht unten, gleich über den Knöpfen.
                            Spacer(minLength: 8)
                            Beispielbrett(stueck: .uhr, hoehe: beispielhoehe(geo.size.height), nachFuss: !gross)
                            if gross { knoepfe.padding(.top, 14) }
                        } else {
                            reihen(stuecke, skala, hoehe)
                            if !gross, let skala {
                                // Unter einem einzigen Brett stehen seine Preise, sonst die gemeinsame Skala.
                                let einziges = stuecke.count == 1 ? stuecke.first?.wert : nil
                                SkalaAchse(skala: skala, wert: einziges?.spanne, unklar: einziges?.unklar ?? false).padding(.top, 8)
                            }
                        }
                    }
                    .padding(.horizontal, Inv.edge)
                    .padding(.top, 5)
                    .padding(.bottom, 16)
                    .frame(minHeight: stuecke.isEmpty && !gross ? geo.size.height : nil, alignment: .top)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !gross { KnopfLeiste(linie: false) { freizeile(leer: stuecke.isEmpty); knoepfe } }
            }
            .hauptseite()
        }
    }

    /// So groß, wie die Seite neben Überschrift, Skala und Preis erlaubt.
    private func beispielhoehe(_ platz: CGFloat) -> CGFloat {
        gross ? 214 : min(max(platz - 270, 174), 340)
    }

    /// Das jüngste Stück groß, die anderen kleiner darunter. Bei sehr großer Schrift folgen die Knöpfe gleich auf das erste.
    private func reihen(_ stuecke: [Schaustueck], _ skala: Preisskala?, _ hoehe: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: gross ? 32 : 18) {
            ForEach(Array(stuecke.enumerated()), id: \.element.id) { index, stueck in
                Offen(stueck: stueck) {
                    Fundreihe(stueck: stueck, skala: skala, hoehe: index == 0 ? (gross ? hoehe : hoehe - 14) : gross ? 176 : hoehe * 0.56, art: index == 0 ? .erste : .weitere)
                        // Luft zur Überschrift: Ein hohes Stück reicht bis an seine Oberkante.
                        .padding(.top, index == 0 && !gross ? 14 : 0)
                }
                if gross, index == 0 { knoepfe.padding(.top, -12) }
            }
        }
        .padding(.top, gross ? 14 : 6)
    }

    private func kopf(leer: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T(leer ? "inv.start.title" : "start.title")).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                .accessibilityAddTraits(.isHeader)
            if leer {
                Text(T("inv.start.lead")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Nur vor dem ersten Stück: wie viele Einschätzungen gratis sind. Später steht die Zahl in der Kamera und im Profil.
    @ViewBuilder
    private func freizeile(leer: Bool) -> some View {
        if leer, !core.purchases.hasAccess {
            Text(TZ("home.free.line", core.gate.freeScansLeft, core.gate.freeScansLeft))
                .font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                .multilineTextAlignment(.center).frame(maxWidth: .infinity)
        }
    }

    @ViewBuilder
    private var knoepfe: some View {
        if gross {
            VStack(spacing: 12) { foto; preis }
        } else {
            HStack(spacing: 10) {
                foto
                preis.fixedSize(horizontal: true, vertical: false)
            }
        }
    }

    private var foto: some View {
        Button(action: onScan) { Label(T("start.capture"), systemImage: "camera") }.buttonStyle(.haupt)
    }

    private var preis: some View {
        Button(T("start.flea"), action: onFlea).buttonStyle(.leise)
    }
}

/// Öffnet die Seite des Stücks; für VoiceOver ein einziger Knopf mit Name, Zeit und Wert.
struct Offen<Inhalt: View>: View {
    let stueck: Schaustueck
    @ViewBuilder let inhalt: () -> Inhalt

    var body: some View {
        NavigationLink { stueck.seite } label: { inhalt().contentShape(Rectangle()) }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(stueck.vorlesen)
            .accessibilityAddTraits(.isButton)
    }
}

/// Ein Stück auf seinem Brett über die ganze Breite, gleich auf Start, in Sammlung, Flohmarkt und beim Aufteilen. Name und Angaben stehen auf
/// der freieren Seite über demselben Brett; bei sehr großer Schrift der Name darüber und die Angaben darunter.
struct Brettzeile<Angaben: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let stueck: Schaustueck
    /// Skala aller zusammen gezeigten Bretter.
    let skala: Preisskala?
    var hoehe: CGFloat = 86
    /// Höchste Breite des Stücks.
    var breite: CGFloat = 92
    var tiefe: CGFloat = 14
    var kante: CGFloat = 6
    /// `false` = das Stück füllt die Höhe, auch wenn es in Wirklichkeit klein ist.
    var massstab = true
    /// Verlangter oder bezahlter Preis: schwarzes Schild unter der Vorderkante.
    var preis: Double?
    @ViewBuilder let angaben: () -> Angaben

    private var teil: Preisteil? { skala.flatMap { stueck.wert.teil($0) } }

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 8) {
                titel.fixedSize(horizontal: false, vertical: true)
                brett(nil)
                if let skala { SkalaAchse(skala: skala, wert: stueck.wert.spanne, unklar: stueck.wert.unklar) }
                VStack(alignment: .leading, spacing: 1) { angaben() }
                    .minimumScaleFactor(0.6)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            GeometryReader { geo in
                let platz = Fundreihe.aufteilung(mitte: (teil?.mitte ?? 0) * geo.size.width, stueck: platzbedarf(geo.size.width), breite: geo.size.width)
                ZStack(alignment: platz.textLinks ? .bottomLeading : .bottomTrailing) {
                    brett(platz.mitte / max(geo.size.width, 1))
                    VStack(alignment: .leading, spacing: 1) {
                        titel
                        // Der Name behält seine Größe. Fehlt Platz, wird er gekürzt, nicht der Preis.
                        Group { angaben() }.layoutPriority(1)
                    }
                    .minimumScaleFactor(0.6)
                    .multilineTextAlignment(.leading)
                    .frame(width: platz.text, alignment: .leading)
                    .frame(maxHeight: hoehe - 3 - tiefe * 0.6, alignment: .bottom)
                    .padding(.bottom, kante + tiefe + 3 + schildhoehe)
                }
            }
            .frame(height: StueckAufBrett.hoehe(hoehe, tiefe: tiefe, kante: kante) + schildhoehe)
        }
    }

    private var schildhoehe: CGFloat {
        preis == nil || skala == nil ? 0 : Preisschild.hoehe(gross: typeSize.isAccessibilitySize)
    }

    /// So viel Breite braucht das Stück höchstens; auf einer schmalen Spanne steht es kleiner.
    private func platzbedarf(_ platz: CGFloat) -> CGFloat {
        breite * StueckAufBrett.faktor(teil, stueck: breite, platz: platz) + 6
    }

    private var titel: some View {
        Text(stueck.titel).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink).lineLimit(typeSize.isAccessibilitySize ? 3 : 2)
            .minimumScaleFactor(1)
    }

    private func brett(_ stelle: CGFloat?) -> some View {
        VStack(spacing: 0) {
            StueckAufBrett(foto: stueck.foto, teil: teil, stelle: stelle, hoehe: hoehe, breite: breite,
                           tiefe: tiefe, kante: kante, mass: massstab ? stueck.mass : 1)
            if let preis, let skala { Preisschild(preis: preis, skala: skala) }
        }
        .accessibilityHidden(true)
    }
}

/// Ein Stück mit Zeit und Preis auf seinem Brett.
struct Fundreihe: View {
    enum Art {
        /// Jüngstes Stück auf dem Start: groß, mit großem Preis.
        case erste
        /// Die weiteren auf dem Start.
        case weitere
        /// Sammlung und Auswahl: niedriger, damit viele Bretter zu sehen sind.
        case liste
    }

    @Environment(\.dynamicTypeSize) private var typeSize
    let stueck: Schaustueck
    let skala: Preisskala?
    let hoehe: CGFloat
    var art: Art = .liste

    /// Platz für ein Stück und wo es steht, und auf welcher Seite daneben mehr Raum für den Text ist.
    static func aufteilung(mitte: CGFloat, stueck: CGFloat, breite: CGFloat) -> (mitte: CGFloat, textLinks: Bool, text: CGFloat) {
        let halb = min(stueck, breite) / 2
        let ort = min(max(mitte, halb), breite - halb)
        let links = ort - halb, rechts = breite - ort - halb
        return (ort, links > rechts, max(max(links, rechts) - 12, 0))
    }

    private var gross: Bool { typeSize.isAccessibilitySize }
    private var liste: Bool { art == .liste && !gross }
    private var zahl: CGFloat { art == .erste ? 36 : liste ? 20 : 24 }

    var body: some View {
        Brettzeile(stueck: stueck, skala: skala, hoehe: hoehe, breite: art == .erste || gross ? 130 : liste ? 92 : 102,
                   tiefe: art == .erste ? 26 : liste ? 14 : 20, kante: art == .erste ? 10 : liste ? 6 : 8, massstab: art != .erste) {
            // Bei großer Schrift zählt, dass es eine Schätzung ist; die Zeit steht im Stück.
            let zeile = gross && stueck.wert.enden != nil && !stueck.wert.unklar ? T("inv.stamp.estimated") : stueck.nebenzeile
            if !zeile.isEmpty {
                Text(zeile).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue).lineLimit(2)
            }
            Text(stueck.wert.text)
                .font(stueck.wert.betrag ? InvFont.wert(zahl, relativeTo: art == .erste ? .largeTitle : .title2) : InvFont.text(17))
                .foregroundStyle(stueck.wert.unklar ? Inv.blue : Inv.ink)
                .lineLimit(1)
                .padding(.top, liste ? 0 : 2)
        }
    }
}
