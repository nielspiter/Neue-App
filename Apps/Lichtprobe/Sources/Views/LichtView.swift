import SwiftUI
import SwiftData
import PhotoCore

/// Start „Licht“ (Platz 1: Befund-Zettel): letztes Foto mit Markierungen, Probestreifen in eigener Reihe darunter,
/// nummerierte Befund-Liste, unten „Alles richten“ und „Anderes Foto“.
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
    /// Probestreifen auf dem leeren Start (Beispielfoto).
    @State private var startBilder: [UIImage] = []
    @State private var startStufe = 2
    @State private var startGefuellt = false
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    var body: some View {
        VStack(spacing: 0) {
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
                .padding(.bottom, 24)
            }
            // Der eine Hauptknopf steht fest über dem Menü, wie bei „Serien“.
            if pruefung.hatFoto && !pruefung.arbeitet {
                hauptknopf
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
            }
        }
        .laborGrund()
        .sheet(item: $streifen) { ziel in
            if let vorschau = pruefung.vorschau {
                ProbestreifenView(vorschau: vorschau, befunde: pruefung.befunde, korrektur: pruefung.korrektur, ziel: ziel) { k in
                    pruefung.korrektur = k
                    richten()
                }
            }
        }
        .sheet(item: $teilen) { TeilenBlatt(datei: $0.datei).presentationDetents([.medium, .large]) }
        .onChange(of: pruefung.zeit) { _, _ in
            meldung = nil
            letzterAbzug = nil
        }
        .task(id: pruefung.zeit) { bildschirmfotoSchalter() }
    }

    private var kopf: some View {
        SeitenKopf(titel: AppRecipe.displayName, zeile: kopfZeile) {
            if pruefung.gerichtet != nil && !pruefung.arbeitet { teilenKnopf }
            if !pruefung.hatFoto && !pruefung.arbeitet && !core.purchases.hasAccess {
                Text(T("start.rest", WochenKontingent(defaults: .standard).uebrig()))
                    .font(.footnote)
                    .foregroundStyle(Farbe.leise)
                    .multilineTextAlignment(.trailing)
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
        } else if pruefung.befunde.contains(where: { $0.reparierbar && !$0.art.istFarbe }) {
            HauptKnopf(titel: T("befund.alles"), aktiv: !rechnet) { allesRichten() }
        } else if let farbe = pruefung.befunde.first(where: \.reparierbar) {
            // Nur ein Farbton: Geschmackssache, also nicht „richten“, sondern im Probestreifen wählen.
            HauptKnopf(titel: T("streifen.mini")) { streifen = StreifenZiel(art: farbe.art) }
        } else {
            HauptKnopf(titel: T("befund.anderes"), aktion: onWaehlen)
        }
    }

    // MARK: Wird geprüft

    private var laedt: some View {
        VStack(spacing: 14) {
            ProgressView().controlSize(.large)
            Text(T("lade.text")).font(Schrift.text).foregroundStyle(Farbe.leise)
        }
        .frame(maxWidth: .infinity, minHeight: 300)
        .background(Farbe.flaeche, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    // MARK: Noch kein Foto

    private var leer: some View {
        VStack(alignment: .leading, spacing: 18) {
            LebenderStreifen(bilder: startBilder, gewaehlt: $startStufe, gefuellt: $startGefuellt)
            Text(T("start.leer.titel"))
                .font(.system(.title, design: .default, weight: .semibold))
                .foregroundStyle(Farbe.tinte)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 10) {
                punkt("water.waves", "start.leer.p1")
                punkt("sun.max", "start.leer.p2")
                punkt("drop", "start.leer.p3")
            }
            HauptKnopf(titel: T("scan.button"), aktion: onWaehlen)
            // Ein Beispielfoto zeigt sofort, was Gradino findet. Zählt nicht als Befund.
            Button { Task { await pruefung.beispielLaden() } } label: {
                Text(T("start.beispiel"))
                    .font(.callout)
                    .foregroundStyle(Farbe.cyan)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, -10)
        }
        .task {
            guard startBilder.isEmpty else { return }
            startBilder = await Task.detached(priority: .userInitiated) {
                // Mitte = Vorschlag wie im echten Probestreifen; der Horizont bleibt hier schief, das zeigt erst der Befund.
                Bildwerk.fassungen(Korrektur.probestreifen(Korrektur(belichtung: 2), art: .dunkel), von: Bildwerk.beispiel(), kante: 1000)
            }.value
        }
    }

    private func punkt(_ symbol: String, _ key: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(Farbe.cyan)
                .frame(width: 24)
            Text(T(key)).font(Schrift.text).foregroundStyle(Farbe.tinte)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Befund

    private var befundZettel: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let bild = pruefung.vorschauBild {
                VStack(spacing: 8) {
                    BefundBild(bild: bild, befunde: pruefung.befunde, messung: pruefung.messung)
                    LichtStreifen(pruefung: pruefung) { streifen = StreifenZiel(art: pruefung.lichtArt, stufe: $0) }
                }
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
                        befundZeile(index + 1, b)
                        Haarlinie()
                    }
                }
            }
        }
    }

    private func befundZeile(_ nr: Int, _ b: Befund) -> some View {
        Button {
            if b.reparierbar { streifen = StreifenZiel(art: b.art) }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 14) {
                Text("\(nr)")
                    .font(.system(size: 13, weight: .semibold, design: .rounded)) // fest, sonst sprengt die Zahl den Kreis
                    .foregroundStyle(Farbe.grund)
                    .frame(width: 26, height: 26)
                    .background(Farbe.marke(b.art), in: Circle())
                    .alignmentGuide(.firstTextBaseline) { d in d[VerticalAlignment.center] + 5 }
                VStack(alignment: .leading, spacing: 2) {
                    Text(BefundText.titel(b.art))
                        .font(Schrift.text)
                        .foregroundStyle(Farbe.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                    // Sehr große Schrift: Der Wert steht unter dem Befund, sonst bleibt von beiden nur das erste Wort.
                    if b.reparierbar && schriftgroesse.isAccessibilitySize {
                        Text(BefundText.wert(b))
                            .font(Schrift.wert)
                            .foregroundStyle(Farbe.tinte)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if !b.reparierbar {
                        Text(T("befund.nichtReparierbar"))
                            .font(Schrift.klein)
                            .foregroundStyle(Farbe.leise)
                    }
                }
                Spacer(minLength: 8)
                if b.reparierbar {
                    if !schriftgroesse.isAccessibilitySize {
                        Text(BefundText.wert(b))
                            .font(Schrift.wert)
                            .foregroundStyle(Farbe.tinte)
                    }
                    Image(systemName: "chevron.right").font(.system(size: 13, weight: .medium)).foregroundStyle(Farbe.leise)
                }
            }
            .padding(.vertical, 12)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(b.reparierbar ? T("befund.hinweis") : "")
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
        pruefung.korrektur = k
        richten()
    }

    /// Richtet mit der aktuellen Korrektur und legt einen Archiv-Eintrag an.
    private func richten() {
        rechnet = true
        meldung = nil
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
            Bildwerk.fotoBereit()
        }
    }

    // MARK: Ergebnis

    private var ergebnis: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let bild = zeigeOriginal ? pruefung.vorschauBild : pruefung.gerichtet {
                FotoFlaeche(bild: bild)
                    .overlay(alignment: .bottom) { HaltenPille(vorher: zeigeOriginal) }
                    .onLongPressGesture(minimumDuration: 0.05, maximumDistance: 40, perform: {}, onPressingChanged: { zeigeOriginal = $0 })
                    .accessibilityLabel(T("ergebnis.bild"))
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
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .medium)).foregroundStyle(Farbe.leise)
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
    /// Punkt, den die kleine Belichtungsreihe öffnet: der Licht-Befund, sonst „Aufhellen“ ohne Befund.
    var lichtArt: BefundArt { befunde.first { $0.art == .dunkel || $0.art == .hell }?.art ?? .dunkel }
}

/// Kleine Pille im Bild: gedrückt halten zeigt das Original.
struct HaltenPille: View {
    let vorher: Bool

    var body: some View {
        Text(T(vorher ? "ergebnis.vorher" : "ergebnis.halten"))
            .font(.footnote)
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Color.black.opacity(0.55), in: Capsule())
            .padding(10)
            .accessibilityHidden(true)
    }
}

/// Foto mit Markierungen: Horizont dort gestrichelt, wo er wirklich zu sehen ist, Kreis um das Gesicht (beide weiß).
struct BefundBild: View {
    let bild: UIImage
    let befunde: [Befund]
    let messung: Messung?

    var body: some View {
        FotoFlaeche(bild: bild)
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

/// Belichtungsreihe des geprüften Fotos: Mitte = Vorschlag, wie im großen Probestreifen.
struct LichtStreifen: View {
    let pruefung: Pruefung
    let aktion: (Int) -> Void
    @State private var bilder: [UIImage] = []

    var body: some View {
        // Ohne Licht-Befund ist die Mitte das unveränderte Foto, dann heißt sie auch so.
        StreifenReihe(bilder: bilder, gewaehlt: 2, mitte: pruefung.korrektur.belichtung == 0 ? T("streifen.original") : T("streifen.mitte"), aktion: aktion)
            .task(id: pruefung.zeit) {
                guard let vorschau = pruefung.vorschau else { return }
                let stufen = Korrektur.probestreifen(pruefung.korrektur, art: pruefung.lichtArt)
                let neu = await Task.detached(priority: .userInitiated) { Bildwerk.fassungen(stufen, von: vorschau, kante: 300) }.value
                if !Task.isCancelled {
                    bilder = neu
                    if !UserDefaults.standard.bool(forKey: "shotRichten") { Bildwerk.fotoBereit() }
                }
            }
    }
}
