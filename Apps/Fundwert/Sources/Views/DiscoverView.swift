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
        let skala = Preisskala.gemeinsam(stuecke.map(\.wert))
        NavigationStack {
            GeometryReader { geo in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        kopf(leer: stuecke.isEmpty)
                        // Auf kleinen Geräten etwas niedriger, damit auch die anderen Stücke zu sehen sind.
                        let hoehe: CGFloat = gross ? 190 : geo.size.height > 590 ? 196 : 150
                        if stuecke.isEmpty {
                            // Noch nichts fotografiert: ein Beispiel, als solches beschriftet.
                            Beispielbrett(stueck: .vase, hoehe: hoehe + 24).padding(.top, 8)
                            if gross { knoepfe.padding(.top, 14) }
                        } else {
                            reihen(stuecke, skala, hoehe)
                            if !gross, let skala { SkalaAchse(skala: skala).padding(.top, 8) }
                        }
                    }
                    .padding(.horizontal, Inv.edge)
                    .padding(.top, 5)
                    .padding(.bottom, 16)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !gross { KnopfLeiste(linie: false) { freizeile(leer: stuecke.isEmpty); knoepfe } }
            }
            .hauptseite()
        }
    }

    /// Das jüngste Stück groß, die anderen kleiner darunter. Bei sehr großer Schrift folgen die Knöpfe gleich auf das erste.
    private func reihen(_ stuecke: [Schaustueck], _ skala: Preisskala?, _ hoehe: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: gross ? 32 : 18) {
            ForEach(Array(stuecke.enumerated()), id: \.element.id) { index, stueck in
                Offen(stueck: stueck) {
                    Fundreihe(stueck: stueck, skala: skala, hoehe: index == 0 ? hoehe : gross ? 176 : hoehe * 0.56, erste: index == 0)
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

/// Ein Stück auf seinem Brett über die ganze Breite. Name, Zeit und Preis stehen auf der freieren Seite über demselben Brett;
/// bei sehr großer Schrift darunter.
struct Fundreihe: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let stueck: Schaustueck
    let skala: Preisskala?
    let hoehe: CGFloat
    /// Jüngstes Stück: größer, mit größerem Preis.
    let erste: Bool

    private var tiefe: CGFloat { erste ? 26 : 20 }
    private var kante: CGFloat { erste ? 10 : 8 }
    private var teil: Preisteil? { skala.flatMap { stueck.wert.teil($0) } }

    /// Platz für ein Stück und wo es steht, und auf welcher Seite daneben mehr Raum für den Text ist.
    static func aufteilung(mitte: CGFloat, stueck: CGFloat, breite: CGFloat) -> (mitte: CGFloat, textLinks: Bool, text: CGFloat) {
        let halb = min(stueck, breite) / 2
        let ort = min(max(mitte, halb), breite - halb)
        let links = ort - halb, rechts = breite - ort - halb
        return (ort, links > rechts, max(max(links, rechts) - 12, 0))
    }

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 8) {
                brett(nil)
                if let skala { SkalaAchse(skala: skala) }
                angaben
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            GeometryReader { geo in
                let platz = Self.aufteilung(mitte: (teil?.mitte ?? 0) * geo.size.width, stueck: erste ? 136 : 108, breite: geo.size.width)
                ZStack(alignment: platz.textLinks ? .bottomLeading : .bottomTrailing) {
                    brett(platz.mitte / max(geo.size.width, 1))
                    angaben
                        .frame(width: platz.text, alignment: .leading)
                        .padding(.bottom, kante + tiefe + 4)
                }
            }
            .frame(height: StueckAufBrett.hoehe(hoehe, tiefe: tiefe, kante: kante))
        }
    }

    private func brett(_ stelle: CGFloat?) -> some View {
        StueckAufBrett(foto: stueck.foto, teil: teil, stelle: stelle, hoehe: hoehe, breite: erste ? 130 : 102,
                       tiefe: tiefe, kante: kante, mass: erste ? 1 : stueck.mass)
    }

    private var angaben: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(stueck.titel).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink).lineLimit(2)
            // Bei großer Schrift zählt, dass es eine Schätzung ist; die Zeit steht im Stück.
            let zeile = typeSize.isAccessibilitySize && stueck.wert.enden != nil && !stueck.wert.unklar ? T("inv.stamp.estimated") : stueck.nebenzeile
            if !zeile.isEmpty {
                Text(zeile).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue).lineLimit(2)
            }
            Text(stueck.wert.text)
                .font(stueck.wert.betrag ? InvFont.wert(erste ? 36 : 24, relativeTo: erste ? .largeTitle : .title2) : InvFont.text(17))
                .foregroundStyle(stueck.wert.unklar ? Inv.blue : Inv.ink)
                .lineLimit(1)
                .padding(.top, 2)
        }
        .minimumScaleFactor(0.6)
        .multilineTextAlignment(.leading)
    }
}
