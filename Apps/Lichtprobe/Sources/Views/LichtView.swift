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
    @State private var teilenURL: URL?
    @State private var meldung: String?
    @State private var zeigeOriginal = false
    @State private var rechnet = false
    @State private var letzterAbzug: Abzug?
    /// Probestreifen auf dem leeren Start (Beispielfoto).
    @State private var startBilder: [UIImage] = []
    @State private var startStufe = 3
    @State private var startGefuellt = false

    var body: some View {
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
        .laborGrund()
        .sheet(item: $streifen) { ziel in
            if let vorschau = pruefung.vorschau {
                ProbestreifenView(vorschau: vorschau, befunde: pruefung.befunde, korrektur: pruefung.korrektur, ziel: ziel) { k in
                    pruefung.korrektur = k
                    richten()
                }
            }
        }
        .onChange(of: pruefung.zeit) { _, _ in
            teilenURL = nil
            meldung = nil
            letzterAbzug = nil
        }
        .task(id: pruefung.zeit) { bildschirmfotoSchalter() }
    }

    private var kopf: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(AppRecipe.displayName)
                    .font(Schrift.titel)
                    .foregroundStyle(Farbe.tinte)
                    .accessibilityAddTraits(.isHeader)
                if let zeit = pruefung.zeit, !pruefung.arbeitet {
                    Text(pruefung.istBeispiel ? T("start.beispielZeile") : T("start.zeile", zeit.local(.dateTime.hour().minute())))
                        .font(Schrift.klein)
                        .foregroundStyle(Farbe.leise)
                }
            }
            Spacer(minLength: 8)
            if pruefung.gerichtet != nil && !pruefung.arbeitet { teilen }
            if !pruefung.hatFoto && !pruefung.arbeitet && !core.purchases.hasAccess {
                Text(T("start.rest", WochenKontingent(defaults: .standard).uebrig()))
                    .font(.footnote)
                    .foregroundStyle(Farbe.leise)
                    .multilineTextAlignment(.trailing)
                    .padding(.top, 16)
            }
        }
        .padding(.top, 12)
    }

    @ViewBuilder
    private var teilen: some View {
        if let teilenURL {
            ShareLink(item: teilenURL) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(Farbe.cyan)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(T("ergebnis.teilen"))
        } else {
            ProgressView().frame(width: 44, height: 44)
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
                Bildwerk.fassungen(Korrektur.probestreifen(Korrektur(belichtung: 1), art: .dunkel), von: Bildwerk.beispiel(), kante: 1000)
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
                    BefundBild(bild: bild, befunde: pruefung.befunde, gesicht: pruefung.messung?.gesichtRahmen)
                    LichtStreifen(pruefung: pruefung) { streifen = StreifenZiel(art: pruefung.lichtArt, stufe: $0) }
                }
            }
            if pruefung.befunde.isEmpty {
                Text(T("befund.keiner"))
                    .font(Schrift.kopf)
                    .foregroundStyle(Farbe.tinte)
                Text(T("befund.keiner.text"))
                    .font(Schrift.text)
                    .foregroundStyle(Farbe.leise)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(pruefung.befunde.enumerated()), id: \.element.id) { index, b in
                        befundZeile(index + 1, b)
                        Haarlinie()
                    }
                }
            }
            HStack(spacing: 10) {
                HauptKnopf(titel: T("befund.alles"),
                           aktiv: !rechnet && pruefung.befunde.contains { $0.reparierbar && !$0.art.istFarbe }) { allesRichten() }
                NebenKnopf(titel: T("befund.anderes"), aktion: onWaehlen)
                    .frame(maxWidth: 150)
            }
            .padding(.top, 8)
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
                    if !b.reparierbar {
                        Text(T("befund.nichtReparierbar"))
                            .font(Schrift.klein)
                            .foregroundStyle(Farbe.leise)
                    }
                }
                Spacer(minLength: 8)
                Text(BefundText.wert(b))
                    .font(Schrift.wert)
                    .foregroundStyle(Farbe.tinte)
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

    /// Richtet mit der aktuellen Korrektur, legt einen Archiv-Eintrag an und bereitet die Datei zum Teilen vor.
    private func richten() {
        rechnet = true
        teilenURL = nil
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
            let k = pruefung.korrektur
            guard let datei = await pruefung.datei(), pruefung.zeit == foto, pruefung.korrektur == k else { return }
            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent("\(AppRecipe.displayName)-\(Int(Date().timeIntervalSince1970)).\(datei.endung)")
            if (try? datei.daten.write(to: url)) != nil { teilenURL = url }
            Bildwerk.fotoBereit()
        }
    }

    // MARK: Ergebnis

    private var ergebnis: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let bild = zeigeOriginal ? pruefung.vorschauBild : pruefung.gerichtet {
                Image(uiImage: bild)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(alignment: .bottomTrailing) { HaltenPille(vorher: zeigeOriginal) }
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
            HauptKnopf(titel: T("ergebnis.sichern"), aktiv: !rechnet) { sichern() }
            Text(meldung ?? T("ergebnis.original"))
                .font(Schrift.klein)
                .foregroundStyle(meldung == nil ? Farbe.leise : Farbe.cyan)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func ergebnisZeile(_ b: Befund) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Circle().fill(Farbe.marke(b.art)).frame(width: 8, height: 8)
                .alignmentGuide(.firstTextBaseline) { d in d[VerticalAlignment.center] + 5 }
            Text(BefundText.ergebnis(b, korrektur: pruefung.korrektur))
                .font(Schrift.text)
                .foregroundStyle(Farbe.tinte)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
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

/// Foto mit Markierungen: gestrichelte Horizont-Linie, Kreis um das Gesicht (beide weiß).
struct BefundBild: View {
    let bild: UIImage
    let befunde: [Befund]
    let gesicht: CGRect?

    var body: some View {
        Image(uiImage: bild)
            .resizable()
            .scaledToFit()
            .overlay {
                GeometryReader { geo in
                    let w = geo.size.width, h = geo.size.height
                    if let horizont = befunde.first(where: { $0.art == .horizont }) {
                        // Weiß mit leichtem Schatten: auf hellen und dunklen Fotos zu sehen.
                        linie(w, h).stroke(Color.white, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [8, 7]))
                            .shadow(color: .black.opacity(0.5), radius: 1.5)
                        // Positiv = steigt nach rechts; in SwiftUI dreht ein negativer Winkel gegen den Uhrzeigersinn.
                        .rotationEffect(.degrees(-horizont.wert))
                    }
                    if let g = gesicht, befunde.contains(where: { $0.art == .gesichtImSchatten }) {
                        Ellipse()
                            .stroke(Color.white, lineWidth: 3)
                            .frame(width: g.width * w * 1.5, height: g.height * h * 1.5)
                            .position(x: g.midX * w, y: (1 - g.midY) * h)
                    }
                }
                .allowsHitTesting(false)
            }
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .accessibilityElement()
            .accessibilityLabel(T("befund.bild", befunde.count))
    }

    private func linie(_ w: CGFloat, _ h: CGFloat) -> Path {
        Path { p in
            p.move(to: CGPoint(x: w * 0.06, y: h * 0.5))
            p.addLine(to: CGPoint(x: w * 0.94, y: h * 0.5))
        }
    }
}

/// Belichtungsreihe des geprüften Fotos: Mitte = Vorschlag, wie im großen Probestreifen.
struct LichtStreifen: View {
    let pruefung: Pruefung
    let aktion: (Int) -> Void
    @State private var bilder: [UIImage] = []

    var body: some View {
        StreifenReihe(bilder: bilder, gewaehlt: 2, aktion: aktion)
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
