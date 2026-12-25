import SwiftUI
import SwiftData
import PhotoCore

/// Start: die letzten drei Stücke auf ihren Brettern, links der kleinste, rechts der größte Preis. Darunter Fotografieren und Preis prüfen.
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
        NavigationStack {
            GeometryReader { geo in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        kopf(leer: stuecke.isEmpty)
                        // Auf kleinen Geräten etwas niedriger, damit auch die zweite Reihe zu sehen ist.
                        let hoehe: CGFloat = gross ? 190 : geo.size.height > 590 ? 230 : 180
                        if let erstes = stuecke.first {
                            Offen(stueck: erstes) { GrossesStueck(stueck: erstes, hoehe: hoehe) }.padding(.top, gross ? 14 : 8)
                            if gross { knoepfe.padding(.top, 14) }
                            weitere(Array(stuecke.dropFirst()), hoehe).padding(.top, gross ? 32 : 24)
                        } else {
                            // Noch nichts fotografiert: ein Beispiel, als solches beschriftet.
                            GrossesStueck(stueck: .beispiel(.vase), hoehe: hoehe, wort: T("sample.word")).padding(.top, 8)
                            if gross { knoepfe.padding(.top, 14) }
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

    private func kopf(leer: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T(leer ? "inv.start.title" : "start.title")).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                .accessibilityAddTraits(.isHeader)
            Text(T(leer ? "inv.start.lead" : "start.sub")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Zwei kleinere Stücke nebeneinander; ein einzelnes oder bei großer Schrift jedes über die ganze Breite.
    @ViewBuilder
    private func weitere(_ stuecke: [Schaustueck], _ hoehe: CGFloat) -> some View {
        if gross || stuecke.count == 1 {
            VStack(spacing: 32) {
                ForEach(stuecke) { stueck in
                    Offen(stueck: stueck) { GrossesStueck(stueck: stueck, hoehe: gross ? 176 : hoehe * 0.7) }
                }
            }
        } else {
            HStack(alignment: .bottom, spacing: 17) {
                ForEach(stuecke) { stueck in
                    Offen(stueck: stueck) { KleinesStueck(stueck: stueck, hoehe: hoehe * 0.45) }
                }
            }
        }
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

/// Ein Stück über die ganze Breite: Brett, Preise an den Enden, dazwischen Name und Zeit.
struct GrossesStueck: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let stueck: Schaustueck
    let hoehe: CGFloat
    /// Steht statt der Zeit da, z. B. „Beispiel“.
    var wort: String?

    var body: some View {
        VStack(spacing: 9) {
            StueckAufBrett(foto: stueck.foto, art: stueck.wert.art, hoehe: hoehe, tiefe: 44, kante: 13)
            Brettpreise(wert: stueck.wert) { seite in
                VStack(alignment: seite, spacing: 1) {
                    Text(stueck.titel).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink).lineLimit(2)
                    // Bei großer Schrift zählt, dass es eine Schätzung ist; die Zeit steht im Stück.
                    let zeile = wort ?? (typeSize.isAccessibilitySize && stueck.wert.enden != nil && !stueck.wert.unklar
                        ? T("inv.stamp.estimated") : stueck.nebenzeile)
                    if !zeile.isEmpty {
                        Text(zeile).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue).lineLimit(2)
                    }
                }
                .multilineTextAlignment(seite == .center ? .center : .leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Ein kleineres Stück: Preise, Name und Zeit untereinander.
struct KleinesStueck: View {
    let stueck: Schaustueck
    let hoehe: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            StueckAufBrett(foto: stueck.foto, art: stueck.wert.art, hoehe: hoehe, breite: 150, tiefe: 44, kante: 10)
                .padding(.bottom, 8)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                if let ende = stueck.wert.enden {
                    Text(ende.low)
                    Spacer(minLength: 0)
                    Text(ende.high)
                } else {
                    Text(stueck.wert.text)
                }
            }
            .font(stueck.wert.betrag ? InvFont.wert(22, relativeTo: .title2) : InvFont.text(17))
            .foregroundStyle(stueck.wert.unklar ? Inv.blue : Inv.ink)
            .lineLimit(1).minimumScaleFactor(0.6)
            Text(stueck.titel).font(InvFont.text(17)).foregroundStyle(Inv.ink).lineLimit(1)
            Text(stueck.nebenzeile).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue).lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .multilineTextAlignment(.leading)
    }
}
