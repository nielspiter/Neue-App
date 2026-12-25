import SwiftUI
import SwiftData
import PhotoCore

/// Start „Licht“: das Foto mit Markierungen und seinem Namen („Original“), darunter fünf Fassungen, die auf Tipp groß erscheinen,
/// dann die nummerierte Befund-Liste. Fest unten der eine Hauptknopf.
struct LichtView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Bindable var pruefung: Pruefung
    let onWaehlen: () -> Void
    @State private var streifen: StreifenZiel?
    @State private var teilen: TeilenZiel?
    @State private var bereitetVor = false
    @State private var meldung: String?
    @State private var zeigeOriginal = false
    @State private var rechnet = false
    @State private var letzterAbzug: Abzug?
    /// Die fünf Fassungen unter dem Foto. Gewählt = groß zu sehen; vor dem Richten ist zuerst keine gewählt.
    @State private var fassungen: [UIImage] = []
    @State private var stufen: [Korrektur] = []
    @State private var gewaehlt: Int?
    /// Mitte des Streifens, wenn sie im großen Probestreifen verändert wurde; sonst der Vorschlag.
    @State private var eigeneMitte: Korrektur?
    /// Probestreifen auf dem leeren Start (Beispielfoto).
    @State private var startBilder: [UIImage] = []
    @State private var startStufe = 2
    @State private var startGefuellt = false
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    /// Der Kreis wächst mit seiner Nummer, höchstens auf doppelte Größe.
    @ScaledMetric(relativeTo: .footnote) private var nummerRoh: CGFloat = 26
    private var nummer: CGFloat { min(52, nummerRoh) }

    private var grosseSchrift: Bool { schriftgroesse.isAccessibilitySize }
    private var istLeer: Bool { !pruefung.hatFoto && !pruefung.arbeitet }

    var body: some View {
        Group {
            if istLeer && !grosseSchrift {
                // Der Streifen nimmt allen Platz, den Text und Knopf übrig lassen.
                VStack(alignment: .leading, spacing: 16) {
                    kopf
                    leer
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 8)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        kopf
                        if pruefung.arbeitet {
                            laedt
                        } else if pruefung.gerichtet != nil {
                            ergebnis
                        } else if pruefung.hatFoto {
                            befundZettel
                        } else {
                            leer
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 32)
                }
                .scrollBounceBehavior(.basedOnSize)
                .deckendeUhr()
            }
        }
        // Der eine Hauptknopf steht fest über dem Menü, wie bei „Serien“.
        .fuss(zeigen: pruefung.hatFoto && !pruefung.arbeitet) { hauptknopf }
        .laborGrund()
        .sheet(item: $streifen) { ziel in
            if let vorschau = pruefung.vorschau {
                ProbestreifenView(vorschau: vorschau, befunde: pruefung.befunde, mitGesicht: pruefung.messung?.gesicht != nil,
                                  korrektur: pruefung.korrektur, ziel: ziel) { k in
                    eigeneMitte = k
                    richten(k)
                }
            }
        }
        .sheet(item: $teilen) { TeilenBlatt(datei: $0.datei).presentationDetents([.medium, .large]) }
        .onChange(of: pruefung.zeit) { _, _ in
            meldung = nil
            letzterAbzug = nil
            gewaehlt = nil
            eigeneMitte = nil
        }
        .task(id: pruefung.zeit) { bildschirmfotoSchalter() }
        .task(id: StreifenAuftrag(zeit: pruefung.zeit, mitte: mitte)) { await fassungenRechnen() }
    }

    // MARK: Die fünf Fassungen

    private struct StreifenAuftrag: Equatable { var zeit: Date?; var mitte: Korrektur }

    /// Mitte des Streifens: der Vorschlag ohne Farbe (die ist Geschmack), oder was im großen Probestreifen gewählt wurde.
    private var mitte: Korrektur { eigeneMitte ?? Korrektur.vorschlag(fuer: pruefung.befunde, mitFarbe: false) }

    /// „Original“ heißt die Mitte nur, wenn dort wirklich nichts verändert ist.
    private var mitteName: String {
        if mitte == Korrektur() { return T("streifen.original") }
        return eigeneMitte == nil ? T("streifen.mitte") : T("streifen.deine")
    }

    private func fassungenRechnen() async {
        guard let vorschau = pruefung.vorschau else { return }
        fassungen = []
        let neu = Korrektur.probestreifen(mitte, art: pruefung.lichtArt)
        let gerechnet = await Task.detached(priority: .userInitiated) { Bildwerk.fassungen(neu, von: vorschau, kante: 1000) }.value
        guard !Task.isCancelled else { return }
        stufen = neu
        fassungen = gerechnet
        // Nur für Bildschirmfotos (`-shotStufe 3`): eine Fassung antippen.
        if let nr = UserDefaults.standard.string(forKey: "shotStufe").flatMap(Int.init), pruefung.gerichtet == nil { waehle(nr) }
        fotoMelden()
    }

    /// Bildschirmfoto erst, wenn Foto und Streifen stehen. Den offenen Probestreifen meldet dieser selbst.
    private func fotoMelden() {
        let d = UserDefaults.standard
        if d.bool(forKey: "openStreifen") || d.string(forKey: "openStreifenArt") != nil { return }
        if d.bool(forKey: "shotRichten"), pruefung.gerichtet == nil { return }
        if fassungen.count == 5 { Bildwerk.fotoBereit() }
    }

    /// Tipp auf einen Streifen: Diese Fassung steht sofort groß da. Vor dem Richten hebt ein zweiter Tipp die Wahl wieder auf.
    private func waehle(_ i: Int) {
        guard i >= 0, i < fassungen.count, i < stufen.count, !rechnet else { return }
        Haptics.tick()
        if pruefung.gerichtet == nil {
            gewaehlt = gewaehlt == i ? nil : i
        } else if stufen[i] != pruefung.korrektur {
            pruefung.gerichtet = fassungen[i]
            richten(stufen[i])
        }
    }

    private func reihe(_ aktiv: Int?) -> some View {
        let quer = pruefung.vorschauBild.map { $0.size.width > $0.size.height } ?? true
        return StreifenReihe(bilder: fassungen, gewaehlt: aktiv, mitte: mitteName, hoehe: quer && !grosseSchrift ? 92 : 64) { waehle($0) }
    }

    private var kopf: some View {
        SeitenKopf(titel: AppRecipe.displayName, zeile: kopfZeile) {
            if pruefung.gerichtet != nil && !pruefung.arbeitet { teilenKnopf }
            if !pruefung.hatFoto && !pruefung.arbeitet && !core.purchases.hasAccess {
                Text(T("start.rest", WochenKontingent(defaults: .standard).uebrig()))
                    .font(.footnote)
                    .foregroundStyle(Farbe.leise)
                    .multilineTextAlignment(.trailing)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .padding(.top, 16)
            }
        }
    }

    private var kopfZeile: String? {
        guard let zeit = pruefung.zeit, !pruefung.arbeitet else { return nil }
        return pruefung.istBeispiel ? T("start.beispielZeile") : T("start.zeile", zeit.local(.dateTime.hour().minute()))
    }

    /// Die Datei zum Teilen entsteht erst beim Tippen (volle Größe, ohne Aufnahmeort) und wird danach gelöscht.
    private var teilenKnopf: some View {
        Button {
            bereitetVor = true
            Task { @MainActor in
                if let url = await pruefung.teilDatei() { teilen = TeilenZiel(datei: url) } else { meldung = T("ergebnis.fehler") }
                bereitetVor = false
            }
        } label: {
            Group {
                if bereitetVor {
                    ProgressView()
                } else {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundStyle(Farbe.cyan)
                }
            }
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(bereitetVor || rechnet)
        .accessibilityLabel(T("ergebnis.teilen"))
        .accessibilityHint(T("ergebnis.teilen.ohneOrt"))
    }

    // MARK: Hauptknopf

    @ViewBuilder
    private var hauptknopf: some View {
        if pruefung.gerichtet != nil {
            HauptKnopf(titel: T("ergebnis.sichern"), aktiv: !rechnet) { sichern() }
        } else if let gewaehlt, gewaehlt < stufen.count, stufen[gewaehlt] != Korrektur() {
            HauptKnopf(titel: T("streifen.nehmen"), aktiv: !rechnet) { richten(stufen[gewaehlt]) }
        } else if richtbar > 0 {
            HauptKnopf(titel: T(richtbar > 1 ? "befund.alles" : "befund.richten"), aktiv: !rechnet) { allesRichten() }
        } else if let farbe = pruefung.befunde.first(where: \.reparierbar) {
            // Nur ein Farbton: Geschmackssache, also nicht „richten“, sondern im Probestreifen wählen.
            HauptKnopf(titel: T("streifen.mini")) { streifen = StreifenZiel(art: farbe.art) }
        } else {
            HauptKnopf(titel: T("befund.anderes"), aktion: onWaehlen)
        }
    }

    /// So viele Punkte richtet ein Tipp auf den Hauptknopf (Farbe zählt nicht, sie ist Geschmack).
    private var richtbar: Int { pruefung.befunde.filter { $0.reparierbar && !$0.art.istFarbe }.count }

    // MARK: Wird geprüft

    private var laedt: some View {
        VStack(spacing: 22) {
            BalkenLauf()
            Text(T("lade.text")).font(Schrift.text).foregroundStyle(Farbe.leise)
        }
        .frame(maxWidth: .infinity, minHeight: 380)
        .accessibilityElement(children: .combine)
    }

    // MARK: Noch kein Foto

    private var leer: some View {
        VStack(alignment: .leading, spacing: 14) {
            LebenderStreifen(bilder: startBilder, gewaehlt: $startStufe, gefuellt: $startGefuellt,
                             hoehe: grosseSchrift ? 200 : nil, mitte: T("streifen.original"))
            Text(T("start.leer.titel"))
                .font(Schrift.kopf)
                .foregroundStyle(Farbe.tinte)
                .fixedSize(horizontal: false, vertical: true)
            HauptKnopf(titel: T("scan.button"), aktion: onWaehlen)
            // Ein Beispielfoto zeigt sofort, was Gradino findet. Zählt nicht als Befund.
            Button { Task { await pruefung.beispielLaden() } } label: {
                Text(T("start.beispiel"))
                    .font(.callout)
                    .foregroundStyle(Farbe.cyan)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, -8)
        }
        .task { if startBilder.isEmpty { startBilder = await FuenfFelder.belichtungen("garten") } }
    }

    // MARK: Befund

    private var befundZettel: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(spacing: 8) {
                if let gewaehlt, gewaehlt < fassungen.count {
                    FotoFlaeche(bild: fassungen[gewaehlt], marke: BefundText.gewaehlt(gewaehlt, mitte: mitteName))
                        .accessibilityElement()
                        .accessibilityLabel(BefundText.gewaehlt(gewaehlt, mitte: mitteName))
                } else if let bild = pruefung.vorschauBild {
                    BefundBild(bild: bild, befunde: pruefung.befunde, messung: pruefung.messung)
                }
                if !grosseSchrift { reihe(gewaehlt) }
            }
            if pruefung.befunde.isEmpty {
                Text(T("befund.keiner"))
                    .font(Schrift.kopf)
                    .foregroundStyle(Farbe.tinte)
                Text(pruefung.messung.map(BefundText.unauffaellig) ?? "")
                    .font(Schrift.text)
                    .foregroundStyle(Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(pruefung.befunde.enumerated()), id: \.element.id) { index, b in
                        if index > 0 { Haarlinie() }
                        befundZeile(index + 1, b)
                    }
                }
            }
            // Sehr große Schrift: erst der Befund, dann der Streifen.
            if grosseSchrift { reihe(gewaehlt) }
        }
    }

    private func befundZeile(_ nr: Int, _ b: Befund) -> some View {
        Button {
            if b.reparierbar { streifen = StreifenZiel(art: b.art) }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 14) {
                Text("\(nr)")
                    .font(.system(.footnote, design: .rounded, weight: .semibold))
                    .foregroundStyle(Farbe.grund)
                    .frame(width: nummer, height: nummer)
                    .background(Farbe.marke(b.art), in: Circle())
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                VStack(alignment: .leading, spacing: 2) {
                    Text(BefundText.titel(b.art))
                        .font(Schrift.text)
                        .foregroundStyle(Farbe.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility4)
                    // Sehr große Schrift: Der Wert steht unter dem Befund, sonst bleibt von beiden nur das erste Wort.
                    if b.reparierbar && grosseSchrift { wert(b) }
                    if let grenze = BefundText.grenze(b) {
                        Text(grenze)
                            .font(Schrift.klein)
                            .foregroundStyle(Farbe.leise)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 8)
                if b.reparierbar {
                    if !grosseSchrift { wert(b) }
                    Pfeil()
                }
            }
            .padding(.vertical, 12)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(b.reparierbar ? T("befund.hinweis") : "")
    }

    private func wert(_ b: Befund) -> some View {
        Text(BefundText.wert(b))
            .font(Schrift.wert)
            .foregroundStyle(Farbe.tinte)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .dynamicTypeSize(...DynamicTypeSize.accessibility4)
    }

    /// Nur für automatische Bildschirmfotos (`-seedDemo YES` plus `-openStreifen YES` bzw. `-shotRichten YES`).
    private func bildschirmfotoSchalter() {
        let d = UserDefaults.standard
        guard d.bool(forKey: "seedDemo"), pruefung.hatFoto, pruefung.gerichtet == nil else { return }
        if d.bool(forKey: "openStreifen") {
            d.set(false, forKey: "openStreifen")
            streifen = StreifenZiel(art: pruefung.lichtArt)
        } else if let art = d.string(forKey: "openStreifenArt").flatMap(BefundArt.init(rawValue:)) {
            streifen = StreifenZiel(art: art)
        } else if d.bool(forKey: "shotRichten") {
            d.set(false, forKey: "shotRichten")
            allesRichten()
        }
    }

    /// „Alles richten“ nimmt den Vorschlag. Farbe bleibt, wie sie ist (oder wie im Probestreifen gewählt) – nie ungefragt.
    private func allesRichten() {
        var k = Korrektur.vorschlag(fuer: pruefung.befunde, mitFarbe: false)
        k.waerme = pruefung.korrektur.waerme
        richten(k)
    }

    /// Richtet das Foto und legt einen Archiv-Eintrag an.
    private func richten(_ k: Korrektur) {
        pruefung.korrektur = k
        rechnet = true
        meldung = nil
        gewaehlt = nil
        Task { @MainActor in
            let foto = pruefung.zeit
            await pruefung.richten()
            rechnet = false
            // Nachgestellte Stufen ersetzen den Archiv-Eintrag desselben Fotos, statt ihn zu verdoppeln.
            if !pruefung.istBeispiel, let abzug = await pruefung.abzug(), pruefung.zeit == foto {
                if let letzterAbzug, letzterAbzug.modelContext != nil { context.delete(letzterAbzug) }
                context.insert(abzug)
                letzterAbzug = abzug
            }
            fotoMelden()
        }
    }

    // MARK: Ergebnis

    private var ergebnis: some View {
        let unveraendert = pruefung.korrektur == Korrektur()
        return VStack(alignment: .leading, spacing: 16) {
            VStack(spacing: 8) {
                if let bild = zeigeOriginal ? pruefung.vorschauBild : pruefung.gerichtet {
                    FotoFlaeche(bild: bild, marke: T(zeigeOriginal || unveraendert ? "streifen.original" : "ergebnis.gerichtet"),
                                hinweis: zeigeOriginal || unveraendert ? nil : T("ergebnis.halten"))
                        .onLongPressGesture(minimumDuration: 0.05, maximumDistance: 40, perform: {}, onPressingChanged: { zeigeOriginal = $0 })
                        .accessibilityElement()
                        .accessibilityLabel(T("ergebnis.bild"))
                }
                // Umrandet ist die Fassung, die oben steht. Ein Tipp daneben wechselt sofort.
                reihe(stufen.firstIndex(of: pruefung.korrektur))
            }
            VStack(alignment: .leading, spacing: 0) {
                ForEach(pruefung.befunde) { b in
                    Button { if b.reparierbar { streifen = StreifenZiel(art: b.art) } } label: { ergebnisZeile(b) }
                        .buttonStyle(.plain)
                        .accessibilityHint(b.reparierbar ? T("befund.hinweis") : "")
                }
            }
            Text(meldung ?? hinweis)
                .font(Schrift.klein)
                .foregroundStyle(meldung == nil ? Farbe.leise : Farbe.cyan)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Vor dem Sichern: Es wird eine Kopie, und was diese Kopie nicht mehr kann.
    private var hinweis: String {
        ([T("ergebnis.original")] + pruefung.verluste.map { T("verlust.\($0.rawValue)") }).joined(separator: " ")
    }

    private func ergebnisZeile(_ b: Befund) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            PunktZeile(farbe: Farbe.marke(b.art), text: BefundText.ergebnis(b, korrektur: pruefung.korrektur))
            Spacer(minLength: 4)
            if b.reparierbar {
                Pfeil()
            }
        }
        .padding(.vertical, 8)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    private func sichern() {
        rechnet = true
        Task { @MainActor in
            defer { rechnet = false }
            guard let datei = await pruefung.datei() else { meldung = T("ergebnis.fehler"); return }
            switch await Bildwerk.inFotosSichern(datei) {
            case .gesichert:
                meldung = T("ergebnis.gesichert")
                Haptics.success()
                core.notePositiveMoment()
            case .keinRecht: meldung = T("ergebnis.keinRecht")
            case .fehler: meldung = T("ergebnis.fehler")
            }
        }
    }
}

extension Pruefung {
    /// Was die fünf Fassungen unter dem Foto abstufen: der Licht-Befund (auch „Person im Schatten“), sonst die Helligkeit.
    var lichtArt: BefundArt { befunde.first { [.dunkel, .hell, .gesichtImSchatten].contains($0.art) }?.art ?? .dunkel }
}

/// Foto mit Markierungen: Horizont dort gestrichelt, wo er wirklich zu sehen ist, Kreis um das Gesicht (beide weiß).
struct BefundBild: View {
    let bild: UIImage
    let befunde: [Befund]
    let messung: Messung?

    var body: some View {
        FotoFlaeche(bild: bild, marke: T("streifen.original"))
            .overlay {
                GeometryReader { geo in
                    let rahmen = Self.eingepasst(bild.size, in: geo.size)
                    ZStack(alignment: .topLeading) {
                        if let h = messung?.horizont, befunde.contains(where: { $0.art == .horizont }) {
                            linie(h, rahmen).stroke(Color.white, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [8, 7]))
                                .shadow(color: .black.opacity(0.5), radius: 1.5)
                        }
                        if let g = messung?.gesicht?.rahmen, befunde.contains(where: { $0.art == .gesichtImSchatten }) {
                            Ellipse()
                                .stroke(Color.white, lineWidth: 2.5)
                                .shadow(color: .black.opacity(0.4), radius: 1.5)
                                .frame(width: g.width * rahmen.width * 1.25, height: g.height * rahmen.height * 1.35)
                                .position(x: rahmen.minX + g.midX * rahmen.width, y: rahmen.minY + (1 - g.midY) * rahmen.height)
                        }
                    }
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
                    .clipShape(FotoForm(rahmen: rahmen))
                }
                .allowsHitTesting(false)
            }
            .accessibilityElement()
            .accessibilityLabel(T("befund.bild", befunde.count))
    }

    /// Wo ein mittig eingepasstes Bild in der Fläche liegt.
    static func eingepasst(_ bild: CGSize, in flaeche: CGSize) -> CGRect {
        guard bild.width > 0, bild.height > 0 else { return CGRect(origin: .zero, size: flaeche) }
        let s = min(flaeche.width / bild.width, flaeche.height / bild.height)
        let w = bild.width * s, h = bild.height * s
        return CGRect(x: (flaeche.width - w) / 2, y: (flaeche.height - h) / 2, width: w, height: h)
    }

    /// Ein Strich je Abschnitt mit sichtbarer Kante; vor Personen und Dingen bleibt eine Lücke.
    private func linie(_ h: Horizont, _ r: CGRect) -> Path {
        let steigung = CGFloat(tan(h.grad * Double.pi / 180)), feld = r.width / CGFloat(max(1, h.abschnitte.count))
        let mitte: CGFloat = r.minY + CGFloat(h.lage) * r.height
        func punkt(_ x: CGFloat) -> CGPoint {
            let abstand: CGFloat = x - r.width / 2
            return CGPoint(x: r.minX + x, y: mitte - abstand * steigung)
        }
        return Path { p in
            var i = 0
            while i < h.abschnitte.count {
                guard h.abschnitte[i] else { i += 1; continue }
                var j = i
                while j < h.abschnitte.count, h.abschnitte[j] { j += 1 }
                p.move(to: punkt(CGFloat(i) * feld))
                p.addLine(to: punkt(CGFloat(j) * feld))
                i = j
            }
        }
    }

    private struct FotoForm: Shape {
        let rahmen: CGRect
        func path(in _: CGRect) -> Path { Path(roundedRect: rahmen, cornerRadius: 20, style: .continuous) }
    }
}
