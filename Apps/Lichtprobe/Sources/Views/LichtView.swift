import SwiftUI
import SwiftData
import PhotoCore

/// Start „Licht“ (Platz 1: Befund-Zettel): letztes Foto mit Fettstift-Markierungen, Probestreifen darunter,
/// nummerierte Befund-Liste, unten „Alles richten“ und „Anderes Foto“.
struct LichtView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Bindable var pruefung: Pruefung
    let onWaehlen: () -> Void
    @State private var streifenArt: BefundArt?
    @State private var teilenURL: URL?
    @State private var meldung: String?
    @State private var zeigeOriginal = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    kopf
                    if pruefung.gerichtet != nil {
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
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $streifenArt) { art in
                ProbestreifenView(pruefung: pruefung, art: art)
            }
            .task(id: pruefung.zeit) { bildschirmfotoSchalter() }
            .onReceive(NotificationCenter.default.publisher(for: .naechsterPunkt)) { note in
                let ziel = note.object as? String ?? ""
                if ziel == "fertig" { allesRichten(mitVorschlag: false) } else { streifenArt = BefundArt(rawValue: ziel) }
            }
        }
    }

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(AppRecipe.displayName)
                .font(Schrift.titel)
                .foregroundStyle(Farbe.tinte)
                .accessibilityAddTraits(.isHeader)
            if let zeit = pruefung.zeit {
                Text(T("start.zeile", zeit.local(.dateTime.hour().minute())))
                    .font(Schrift.klein)
                    .foregroundStyle(Farbe.leise)
            }
        }
        .padding(.top, 12)
    }

    // MARK: Noch kein Foto

    private var leer: some View {
        VStack(alignment: .leading, spacing: 18) {
            ProbestreifenMarke()
                .frame(height: 150)
            Text(T("start.leer.titel"))
                .font(Schrift.kopf)
                .foregroundStyle(Farbe.tinte)
            Text(T("start.leer.text"))
                .font(Schrift.text)
                .foregroundStyle(Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 10) {
                ForEach(["start.leer.p1", "start.leer.p2", "start.leer.p3"], id: \.self) { key in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text("—").font(Schrift.wert).foregroundStyle(Farbe.cyan)
                        Text(T(key)).font(Schrift.text).foregroundStyle(Farbe.tinte)
                    }
                }
            }
            HauptKnopf(titel: T("scan.button"), aktion: onWaehlen)
            // Erster Start als Prüfauftrag (Astra + Zweitprüfer Runde 1): ein Beispielfoto zeigt sofort, was Gradino findet. Zählt nicht als Befund.
            NebenKnopf(titel: T("start.beispiel")) { pruefung.laden(Bildwerk.beispiel()) }
            if !core.purchases.hasAccess {
                Text(T("start.rest", WochenKontingent(defaults: .standard).uebrig()))
                    .etikett(Farbe.leise)
            }
        }
    }

    // MARK: Befund

    private var befundZettel: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let bild = pruefung.vorschauBild {
                BefundBild(bild: bild, befunde: pruefung.befunde, gesicht: pruefung.messung?.gesichtRahmen)
                    .overlay(alignment: .bottom) {
                        MiniStreifen(pruefung: pruefung)
                            .onTapGesture { streifenArt = pruefung.befunde.first(where: \.reparierbar)?.art ?? .dunkel }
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
                Text(T("befund.anzahl", pruefung.befunde.count)).etikett()
                VStack(spacing: 0) {
                    ForEach(Array(pruefung.befunde.enumerated()), id: \.element.id) { index, b in
                        befundZeile(index + 1, b)
                        Haarlinie()
                    }
                }
            }
            HStack(spacing: 10) {
                HauptKnopf(titel: T("befund.alles"), aktiv: pruefung.befunde.contains { $0.reparierbar && !$0.art.istFarbe }) { allesRichten() }
                NebenKnopf(titel: T("befund.anderes"), aktion: onWaehlen)
                    .frame(maxWidth: 150)
            }
            .padding(.top, 8)
        }
    }

    private func befundZeile(_ nr: Int, _ b: Befund) -> some View {
        Button {
            if b.reparierbar { streifenArt = b.art }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 14) {
                Text("\(nr)")
                    .font(.system(.footnote, design: .rounded, weight: .semibold))
                    .foregroundStyle(Color.white)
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
            streifenArt = pruefung.befunde.first(where: \.reparierbar)?.art ?? .dunkel
        } else if d.bool(forKey: "shotRichten") {
            d.set(false, forKey: "shotRichten")
            allesRichten()
        }
    }

    /// Richtet das Foto: „Alles richten“ nimmt den Vorschlag, nach dem Probestreifen bleibt die gewählte Stufe.
    private func allesRichten(mitVorschlag: Bool = true) {
        if mitVorschlag {
            // Farbe bleibt, wie sie ist (oder wie im Probestreifen gewählt) – nie ungefragt.
            var k = Korrektur.vorschlag(fuer: pruefung.befunde, mitFarbe: false)
            k.waerme = pruefung.korrektur.waerme
            pruefung.korrektur = k
        }
        pruefung.richten()
        if let abzug = pruefung.abzug() { context.insert(abzug) }
        teilenURL = nil
        Task { @MainActor in
            guard let daten = pruefung.vollbild() else { return }
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(AppRecipe.displayName)-\(Int(Date().timeIntervalSince1970)).jpg")
            try? daten.write(to: url)
            teilenURL = url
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
                    .overlay(alignment: .topLeading) {
                        Text(zeigeOriginal ? T("ergebnis.vorher") : T("ergebnis.nachher"))
                            .font(Schrift.etikett)
                            .padding(.horizontal, 6).padding(.vertical, 3)
                            .background(Farbe.tinte)
                            .foregroundStyle(Farbe.grund)
                            .padding(8)
                    }
                    .onLongPressGesture(minimumDuration: 0.05, maximumDistance: 40, perform: {}, onPressingChanged: { zeigeOriginal = $0 })
                    .accessibilityLabel(T("ergebnis.bild"))
            }
            Text(T("ergebnis.halten")).etikett(Farbe.leise)
            VStack(alignment: .leading, spacing: 8) {
                ForEach(pruefung.befunde) { b in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Circle().fill(Farbe.marke(b.art)).frame(width: 10, height: 10)
                        Text(BefundText.ergebnis(b, korrektur: pruefung.korrektur))
                            .font(Schrift.text)
                            .foregroundStyle(Farbe.tinte)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            HauptKnopf(titel: T("ergebnis.sichern")) { sichern() }
            HStack(spacing: 10) {
                if let teilenURL {
                    ShareLink(item: teilenURL) {
                        Text(T("ergebnis.teilen"))
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: 52)
                            .foregroundStyle(Farbe.tinte)
                            .overlay(Capsule().stroke(Farbe.linie, lineWidth: 1.5))
                    }
                } else {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 52)
                }
                NebenKnopf(titel: T("ergebnis.neu"), aktion: onWaehlen)
            }
            if let meldung {
                Text(meldung).font(Schrift.wert).foregroundStyle(Farbe.cyan)
            }
            Text(T("ergebnis.original")).font(Schrift.klein).foregroundStyle(Farbe.leise)
        }
    }

    private func sichern() {
        Task { @MainActor in
            guard let daten = pruefung.vollbild() else { return }
            let ok = await Bildwerk.inFotosSichern(daten)
            meldung = ok ? T("ergebnis.gesichert") : T("ergebnis.keinRecht")
            if ok { core.notePositiveMoment() }
        }
    }
}

extension BefundArt: Identifiable {
    var id: String { rawValue }
}

/// Foto mit Fettstift-Markierungen: gestrichelte Horizont-Linie (Magenta), Kreis um das Gesicht (Cyan).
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
                        Path { p in
                            p.move(to: CGPoint(x: w * 0.06, y: h * 0.5))
                            p.addLine(to: CGPoint(x: w * 0.94, y: h * 0.5))
                        }
                        .stroke(Farbe.marke(.horizont), style: StrokeStyle(lineWidth: 3, dash: [10, 6]))
                        .rotationEffect(.degrees(-horizont.wert))
                    }
                    if let g = gesicht, befunde.contains(where: { $0.art == .gesichtImSchatten }) {
                        Ellipse()
                            .stroke(Farbe.marke(.gesichtImSchatten), lineWidth: 3)
                            .frame(width: g.width * w * 1.8, height: g.height * h * 1.8)
                            .position(x: g.midX * w, y: (1 - g.midY) * h)
                    }
                }
                .allowsHitTesting(false)
            }
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .accessibilityElement()
            .accessibilityLabel(T("befund.bild", befunde.count))
    }
}

/// Fünf kleine Belichtungsstufen unter dem Foto (Markenzeichen Probestreifen); Antippen öffnet den großen Streifen.
struct MiniStreifen: View {
    let pruefung: Pruefung
    @State private var stufen: [UIImage] = []

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<5, id: \.self) { i in
                ZStack(alignment: .bottomLeading) {
                    if i < stufen.count {
                        Image(uiImage: stufen[i]).resizable().scaledToFill()
                    } else {
                        Farbe.leise.opacity(0.2 + Double(i) * 0.15)
                    }
                    Text(BefundText.streifen[i])
                        .font(Schrift.etikett)
                        .padding(.horizontal, 4).padding(.vertical, 2)
                        .background(Color.black)
                        .foregroundStyle(.white)
                        .padding(4)
                }
                .frame(maxWidth: .infinity, minHeight: 44, maxHeight: 44)
                .clipped()
                .overlay(alignment: .bottom) { if i == 2 { Capsule().fill(Farbe.cyan).frame(height: 4).padding(.horizontal, 6).padding(.bottom, 4) } }
            }
        }
        .accessibilityElement()
        .accessibilityLabel(T("streifen.mini"))
        .accessibilityAddTraits(.isButton)
        .task(id: pruefung.zeit) { berechnen() }
    }

    private func berechnen() {
        guard let vorschau = pruefung.vorschau else { return }
        let klein = Bildwerk.verkleinert(vorschau, kante: 240)
        var basis = pruefung.korrektur
        basis.belichtung = 0
        stufen = [-1.0, -0.5, 0, 0.5, 1].compactMap { s in
            var k = basis
            k.belichtung = s
            return Bildwerk.ui(Bildwerk.labor.anwenden(k, auf: klein))
        }
    }
}

/// Probestreifen als Zeichen für den leeren Start (eigene Zeichnung, keine Grafik aus einer Bibliothek).
struct ProbestreifenMarke: View {
    var body: some View {
        GeometryReader { geo in
            HStack(spacing: 0) {
                ForEach(0..<5, id: \.self) { i in
                    ZStack(alignment: .bottomLeading) {
                        Color(white: 0.18 + Double(i) * 0.15)
                        Text(BefundText.streifen[i])
                            .font(Schrift.etikett)
                            .padding(.horizontal, 4).padding(.vertical, 2)
                            .background(Color.black)
                            .foregroundStyle(.white)
                            .padding(4)
                    }
                    .overlay(alignment: .bottom) { if i == 3 { Capsule().fill(Farbe.cyan).frame(height: 4).padding(.horizontal, 6).padding(.bottom, 4) } }
                }
            }
            .overlay {
                Path { p in
                    p.move(to: CGPoint(x: 0, y: geo.size.height * 0.62))
                    p.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height * 0.52))
                }
                .stroke(Farbe.cyan, style: StrokeStyle(lineWidth: 3, dash: [10, 6]))
            }
        }
        .accessibilityHidden(true)
    }
}
