import SwiftUI
import SwiftData
import PhotoCore

/// Menü: Depot · Erträge · [Erfassen] · Wissen · Ich. „Erfassen“ ist der Mittelknopf der eigenen Leiste.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @State private var tab = Reiter.depot
    @State private var zeigeErfassen = false
    /// PDF oder Bild, das aus einer anderen App (Teilen → Belego) kam.
    @State private var geteilt: [GeteilteDatei] = []
    /// Kam an, während noch ein Beleg offen war: wird danach gelesen.
    @State private var wartend: [GeteilteDatei] = []
    @State private var erfassenOffen = false
    @State private var meldung: Eingangsmeldung?
    @State private var ruecknahme = Zuruecknahme.shared
    @State private var leistenHoehe: CGFloat = 0
    @MainActor private static var didSeed = false

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $tab) {
                seite(.depot) { DepotView(verdeckt: zeigeErfassen, onErfassen: { zeigeErfassen = true }) }
                seite(.ertraege) { AusschuettungenView() }
                seite(.wissen) { WissenView() }
                seite(.ich) { ProfilView() }
            }
            VStack(spacing: 0) {
                if let angebot = ruecknahme.angebot {
                    ZuruecknahmeLeiste(angebot: angebot).id(angebot.id)
                        .background { GeometryReader { geo in Color.clear.onChange(of: geo.size.height, initial: true) { _, neu in leistenHoehe = neu } } }
                }
                Leiste(wahl: $tab) { zeigeErfassen = true }
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .fotoBreite()
        .opacity(FotoZiel.shared.wartet ? 0 : 1)
        .onOpenURL { url in
            guard url.isFileURL else { return }
            // Sofort in den Speicher holen und die Kopie löschen, auch wenn danach abgebrochen wird oder kein Lesen mehr frei ist.
            guard let datei = Eingang.app.hole(url) else {
                meldung = .unlesbar
                return
            }
            nimmAn(datei)
        }
        .eingangsHinweis(Binding(get: { zeigeErfassen ? nil : meldung }, set: { meldung = $0 }))
        .fullScreenCover(isPresented: $zeigeErfassen, onDismiss: nachErfassen) {
            ErfassenView(geteilt: geteilt, meldung: $meldung, onOffen: { erfassenOffen = $0 }, onClose: { zeigeErfassen = false })
                .environment(core)
                .environment(\.theme, AppRecipe.theme)
                .fotoBreite()
        }
        .meldetSicherung()
        // Wer woanders weitermacht, braucht „Rückgängig“ nicht mehr.
        .onChange(of: tab) { _, _ in ruecknahme.vergiss() }
        .onChange(of: zeigeErfassen) { _, offen in if offen { ruecknahme.vergiss() } }
        .onAppear(perform: vorbereiten)
        .task {
            Eingang.app.leereExport()
            // Reste früherer Fassungen im Eingangsordner. Kurz warten, damit ein gerade geteilter Beleg erst ankommt.
            try? await Task.sleep(nanoseconds: 5_000_000_000)
            Eingang.app.leereOrdner()
        }
        .appSperre()
    }

    /// Ein offener Beleg bleibt offen; die neue Datei wartet. Sonst wird sie sofort gelesen.
    private func nimmAn(_ datei: GeteilteDatei) {
        guard zeigeErfassen else {
            geteilt = [datei]
            zeigeErfassen = true
            return
        }
        // Mehrere Dateien auf einmal kommen einzeln an: Auch die erste darf dabei nicht verloren gehen.
        wartend.append(datei)
        if erfassenOffen || !geteilt.isEmpty { meldung = .wartet } else { zeigeErfassen = false }
    }

    private func nachErfassen() {
        guard !zeigeErfassen else { return }
        erfassenOffen = false
        geteilt = wartend
        wartend = []
        if !geteilt.isEmpty { zeigeErfassen = true }
    }

    /// Platz für die Leiste in jedem Bereich, damit das Ende jeder Liste erreichbar bleibt.
    private func seite<Inhalt: View>(_ reiter: Reiter, @ViewBuilder _ inhalt: () -> Inhalt) -> some View {
        inhalt()
            .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: Leiste.hoehe + (ruecknahme.angebot == nil ? 0 : leistenHoehe)).allowsHitTesting(false) }
            .tag(reiter)
            .toolbar(.hidden, for: .tabBar)
    }

    /// Kürzt einmal die Belegzeilen früherer Fassungen. Der Rest nur für automatische Bildschirmfotos in der CI (`-seedDemo YES`, `-seedOne YES`, `-startTab ausschuettungen`, `-shotOpen` mit einem Ziel aus `FotoZiel.erfassen`).
    private func vorbereiten() {
        Verbuchung.kuerzeBelegzeilen(in: context)
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab").flatMap({ Reiter(rawValue: $0) }) { tab = start }
        if defaults.bool(forKey: "seedDemo"), !Self.didSeed,
           ((try? context.fetchCount(FetchDescriptor<Position>())) ?? 0) == 0 {
            Self.didSeed = true
            DemoDaten.insert(into: context, heute: Foto.heute ?? .now, alsBeispiel: false)
            if Foto.an, defaults.bool(forKey: "seedFee") { DemoDaten.gebuehrOhneBestand(in: context, heute: Foto.heute ?? .now) }
            if Foto.an, defaults.bool(forKey: "seedSale") { DemoDaten.teilverkauf(in: context, heute: Foto.heute ?? .now) }
            if Foto.an, let zustand = defaults.string(forKey: "seedZustand") { DemoDaten.zustand(zustand, in: context, heute: Foto.heute ?? .now) }
        }
        if Foto.schalter("seedBeispiel"), !Self.didSeed {
            Self.didSeed = true
            DemoDaten.insert(into: context, heute: Foto.heute ?? .now)
        }
        if Foto.an, defaults.bool(forKey: "seedOne"), !Self.didSeed {
            Self.didSeed = true
            DemoDaten.ersterBeleg(in: context)
            if let zustand = defaults.string(forKey: "seedZustand") { DemoDaten.zustand(zustand, in: context, heute: Foto.heute ?? .now) }
        }
        if defaults.bool(forKey: StartplanView.gleichErfassenKey) {
            defaults.removeObject(forKey: StartplanView.gleichErfassenKey)
            zeigeErfassen = true
        }
        // `-shotRueckgaengig YES` zeigt die Leiste nach dem Löschen.
        if Foto.schalter("shotRueckgaengig"), let b = try? context.fetch(FetchDescriptor<Buchung>()).first {
            ruecknahme.biete(T("booking.deleted"), [BuchungsKopie(b)])
        }
        if FotoZiel.erfassen.contains(defaults.string(forKey: "shotOpen") ?? "") { zeigeErfassen = true }
    }
}

/// Die vier Bereiche. Die Kennungen stehen auch in den Startargumenten der Bildschirmfotos.
enum Reiter: String, CaseIterable, Identifiable {
    case depot, ertraege = "ausschuettungen", wissen, ich

    var id: String { rawValue }

    var titel: String {
        switch self {
        case .depot: return T("tab.depot")
        case .ertraege: return T("tab.payouts.short")
        case .wissen: return T("tab.knowledge")
        case .ich: return T("tab.me")
        }
    }
}

/// Eigene Leiste: gleiche Fläche wie die Seite, Haarlinie oben, eigene Zeichen, Beschriftung immer 11 pt.
struct Leiste: View {
    @Binding var wahl: Reiter
    let onErfassen: () -> Void

    static let hoehe: CGFloat = 58

    var body: some View {
        HStack(spacing: 0) {
            reiter(.depot)
            reiter(.ertraege)
            Button(action: onErfassen) {
                eintrag(T("tab.capture"), fett: true) {
                    Leistenzeichen.Erfassen()
                        .stroke(style: StrokeStyle(lineWidth: 1.9, lineCap: .round, lineJoin: .round))
                        .foregroundStyle(stil.aufTaste)
                        .frame(width: 22, height: 22)
                        .frame(width: 48, height: 32)
                        .background(stil.taste, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .foregroundStyle(stil.akzent)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("tab.capture"))
            .accessibilityShowsLargeContentViewer { Text(T("tab.capture")) }
            .accessibilityIdentifier("erfassen")
            reiter(.wissen)
            reiter(.ich)
        }
        .padding(.horizontal, 6)
        .frame(height: Self.hoehe)
        .frame(maxWidth: 640)
        .frame(maxWidth: .infinity)
        .background(stil.grund.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Linie() }
    }

    /// Alle fünf gleich gebaut, damit die Namen auf einer Linie stehen: Zeichenfeld 32 hoch, 3 Abstand, Name in 14.
    private func eintrag<Zeichen: View>(_ name: String, fett: Bool, @ViewBuilder _ zeichen: () -> Zeichen) -> some View {
        VStack(spacing: 3) {
            zeichen().frame(height: 32)
            // Feste Größe wie in Apples Leisten; langes Drücken zeigt den Reiter groß.
            Text(name).font(.custom(fett ? "Figtree-SemiBold" : "Figtree-Regular", fixedSize: 11)).lineLimit(1).fixedSize().frame(height: 14)
        }
        .frame(maxWidth: .infinity, minHeight: Self.hoehe)
        .contentShape(Rectangle())
    }

    private func reiter(_ r: Reiter) -> some View {
        let an = wahl == r
        return Button { wahl = r } label: {
            eintrag(r.titel, fett: an) {
                Leistenzeichen(reiter: r)
                    .stroke(style: StrokeStyle(lineWidth: an ? 2.1 : 1.6, lineCap: .round, lineJoin: .round))
                    .frame(width: 24, height: 24)
            }
            .foregroundStyle(an ? stil.tinte : stil.gedaempft)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(r.titel)
        .accessibilityShowsLargeContentViewer { Text(r.titel) }
        .accessibilityAddTraits(an ? .isSelected : [])
    }
}

/// Zeichen der Leiste im Feld 24: Koffer, Kalender, Buch, Person.
struct Leistenzeichen: Shape {
    let reiter: Reiter

    func path(in r: CGRect) -> Path {
        let s = r.width / 24
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: r.minX + x * s, y: r.minY + y * s) }
        func feld(_ x: CGFloat, _ y: CGFloat, _ b: CGFloat, _ h: CGFloat) -> CGRect { CGRect(x: r.minX + x * s, y: r.minY + y * s, width: b * s, height: h * s) }
        var p = Path()
        switch reiter {
        case .depot:
            p.addRoundedRect(in: feld(3, 7.5, 18, 12.5), cornerSize: CGSize(width: 2.5 * s, height: 2.5 * s))
            p.move(to: pt(8.5, 7.5))
            p.addLine(to: pt(8.5, 6))
            p.addQuadCurve(to: pt(10.3, 4.2), control: pt(8.5, 4.2))
            p.addLine(to: pt(13.7, 4.2))
            p.addQuadCurve(to: pt(15.5, 6), control: pt(15.5, 4.2))
            p.addLine(to: pt(15.5, 7.5))
            p.move(to: pt(3, 13))
            p.addLine(to: pt(10, 13))
            p.move(to: pt(14, 13))
            p.addLine(to: pt(21, 13))
            p.addRect(feld(10, 11.7, 4, 2.6))
        case .ertraege:
            p.addRoundedRect(in: feld(3.5, 5, 17, 15), cornerSize: CGSize(width: 2 * s, height: 2 * s))
            p.move(to: pt(3.5, 9.5))
            p.addLine(to: pt(20.5, 9.5))
            for y in [13.0, 16.5] as [CGFloat] {
                for x in [8.0, 12.0, 16.0] as [CGFloat] {
                    p.move(to: pt(x, y))
                    p.addLine(to: pt(x + 0.01, y))
                }
            }
        case .wissen:
            p.move(to: pt(12, 6.5))
            p.addCurve(to: pt(3.5, 5), control1: pt(10, 5), control2: pt(6.5, 4.5))
            p.addLine(to: pt(3.5, 18.5))
            p.addCurve(to: pt(12, 20), control1: pt(6.5, 18), control2: pt(10, 18.5))
            p.addCurve(to: pt(20.5, 18.5), control1: pt(14, 18.5), control2: pt(17.5, 18))
            p.addLine(to: pt(20.5, 5))
            p.addCurve(to: pt(12, 6.5), control1: pt(17.5, 4.5), control2: pt(14, 5))
            p.closeSubpath()
            p.move(to: pt(12, 6.5))
            p.addLine(to: pt(12, 20))
        case .ich:
            p.addEllipse(in: feld(8.2, 4.5, 7.6, 7.6))
            p.move(to: pt(4.8, 20))
            p.addArc(center: pt(12, 21.83), radius: 7.43 * s, startAngle: .degrees(194.3), endAngle: .degrees(345.7), clockwise: false)
        }
        return p
    }

    /// Sucherecken mit einem Blatt darin.
    struct Erfassen: Shape {
        func path(in r: CGRect) -> Path {
            let s = r.width / 24
            func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: r.minX + x * s, y: r.minY + y * s) }
            var p = Path()
            for (a, ecke, b) in [(pt(4, 8), pt(4, 4), pt(8, 4)), (pt(16, 4), pt(20, 4), pt(20, 8)),
                                 (pt(20, 16), pt(20, 20), pt(16, 20)), (pt(8, 20), pt(4, 20), pt(4, 16))] {
                p.move(to: a)
                p.addArc(tangent1End: ecke, tangent2End: b, radius: 2 * s)
                p.addLine(to: b)
            }
            p.addLines([pt(9, 8), pt(13, 8), pt(15.5, 10.5), pt(15.5, 16), pt(9, 16)])
            p.closeSubpath()
            return p
        }
    }
}
