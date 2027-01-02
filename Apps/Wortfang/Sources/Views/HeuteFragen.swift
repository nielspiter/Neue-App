import SwiftUI
import UIKit
import PhotoCore

/// „Heute“ in der neuen Gestaltung: ein Foto, eine Frage direkt am Ding, darunter die Orte der Runde mit der Zahl ihrer Wörter.
/// Ein Tipp auf einen Ort zeigt sein Foto, ein Tipp aufs Foto öffnet es samt allen Wörtern.
struct HeuteFragen<Knopf: View>: View {
    @Environment(WortSpeicher.self) private var store
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    /// Gewähltes Wort; ohne Wahl das erste mit einem Ding im Foto.
    @State private var gewaehlt: UUID?
    /// Alle Orte zeigen statt der ersten und „Weitere Orte“.
    @State private var alleOrte = false
    let titel: String
    /// Dauer der Runde, der Ausblick auf morgen oder was noch fehlt.
    let neben: String
    let szenen: [SceneEntry]
    /// Leer, wenn heute nichts fehlt oder noch keine Runde möglich ist.
    let runde: [WordCard]
    /// Nur Bildschirmfotos: Wort, das zuerst gewählt ist.
    var vorgabe: UUID?
    let platz: CGSize
    let onRound: () -> Void
    let onCatch: () -> Void
    let onOpenScene: (SceneEntry) -> Void
    @ViewBuilder let knopf: Knopf

    private var gross: Bool { schriftgroesse.isAccessibilitySize }
    /// Kleines iPhone: engere Abstände, das Foto behält die Höhe.
    private var eng: Bool { platz.height < 640 }

    var body: some View {
        let woerter: [WordCard] = HeuteAuswahl.geordnet(runde) { zeigbar($0) }
        let wahl: UUID? = gewaehlt ?? vorgabe
        let vorn: WordCard? = woerter.first { $0.id == wahl } ?? woerter.first
        let orte: [HeuteOrt] = HeuteAuswahl.orte(woerter, in: szenen)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                kopf
                ZStack { foto(vorn) }
                    .frame(minHeight: gross ? 260 : 240, maxHeight: .infinity)
                // Ein einziger Ort: Zahl und Foto sagen schon alles.
                if orte.count > 1 {
                    HeuteOrte(orte: orte, gewaehlt: vorn?.id, alle: $alleOrte, onWahl: waehle)
                        .padding(.top, eng ? 10 : 14)
                }
                if !gross {
                    knopf
                        .padding(.horizontal, Stil.rand)
                        .padding(.top, eng ? 12 : 18)
                        .padding(.bottom, eng ? 12 : 18)
                }
            }
            .padding(.bottom, gross ? 20 : 0)
            .frame(minHeight: platz.height, alignment: .top)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(titel)
                .schrift(.kopf)
                .foregroundStyle(Stil.tinte)
                .accessibilityAddTraits(.isHeader)
            if !neben.isEmpty {
                Text(neben)
                    .schrift(.notiz)
                    .foregroundStyle(Stil.leise)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Stil.rand)
        .padding(.top, 5)
        .padding(.bottom, eng ? 10 : 14)
    }

    // MARK: Foto

    @ViewBuilder
    private func foto(_ vorn: WordCard?) -> some View {
        if let vorn {
            let szene: SceneEntry? = ort(vorn)
            HeuteFrage(word: vorn, bild: bild(vorn), frei: szene?.freieStellen ?? [], nachbarn: szene?.nachbarn(ohne: [vorn.id]) ?? [],
                       ansage: ansage(vorn, szene), onFrage: onRound, onFoto: { if let szene { onOpenScene(szene) } })
                .id(vorn.id)
                .transition(.opacity)
        } else if let szene = szenen.first(where: { store.bild(for: $0) != nil }) ?? szenen.first {
            ruhigesFoto(szene)
        } else {
            leer
        }
    }

    /// Heute fehlt nichts oder es sind noch zu wenige Wörter: das neueste Foto mit seinen Wörtern, ohne Rot.
    private func ruhigesFoto(_ szene: SceneEntry) -> some View {
        let woerter: [WordCard] = gross ? [] : szene.words
        let gezeigt: Set<UUID> = Set(woerter.map(\.id))
        let zahl: String = TN("scene.words", szene.words.count)
        return SzenenFoto(bild: store.bild(for: szene), schilder: Schild.aus(woerter) { _ in .wort }, ausschnitt: .alle,
                          schrift: Schildschrift.groesse(schriftgroesse), punkt: 12, frei: szene.freieStellen,
                          nachbarn: szene.nachbarn(ohne: gezeigt), ansage: szene.displayTitle + ", " + zahl,
                          onTipp: { sprich($0, in: szene) })
            .onTapGesture { onOpenScene(szene) }
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { onOpenScene(szene) }
    }

    /// Noch kein Foto: Die Fläche, auf der es stehen wird, öffnet die Kamera.
    private var leer: some View {
        Button(action: onCatch) {
            Stil.flaeche
                .overlay {
                    Image(systemName: "camera").font(.system(size: 44, weight: .regular)).foregroundStyle(Stil.leise)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // Der Knopf darunter sagt und tut dasselbe.
        .accessibilityHidden(true)
    }

    private func ansage(_ word: WordCard, _ szene: SceneEntry?) -> String {
        let frage: String = T("round.photo.a11y", word.translation.gesetzt)
        guard let szene else { return frage }
        return szene.displayTitle + ". " + frage
    }

    // MARK: Zuordnung

    private func ort(_ word: WordCard) -> SceneEntry? {
        szenen.first { szene in szene.words.contains { $0.id == word.id } }
    }

    private func bild(_ word: WordCard) -> UIImage? { ort(word).flatMap { store.bild(for: $0) } }

    private func zeigbar(_ word: WordCard) -> Bool { word.lage != nil && bild(word) != nil }

    private func waehle(_ word: WordCard) {
        Haptics.tick()
        withAnimation(.easeInOut(duration: 0.2)) { gewaehlt = word.id }
    }

    private func sprich(_ id: UUID, in szene: SceneEntry) {
        guard let word = szene.words.first(where: { $0.id == id }) else { return }
        Aussprache.shared.sprich(word.display, sprache: word.language)
    }
}

/// Ein Ort (Foto) der Runde mit seinen Wörtern.
struct HeuteOrt: Identifiable {
    let id: UUID
    let titel: String
    let woerter: [WordCard]
}

/// Reihenfolge der Wörter und Orte auf „Heute“.
enum HeuteAuswahl {
    /// Bis zu so vielen Orten stehen alle da, sonst die ersten und „Weitere Orte“: Der Knopf bleibt ohne Rollen erreichbar.
    static let hoechstensOrte = 4

    /// Erst Wörter mit einem Ding im Foto, dann die übrigen („morgen“); sonst bleibt die Reihenfolge der Runde.
    static func geordnet(_ runde: [WordCard], zeigbar: (WordCard) -> Bool) -> [WordCard] {
        var mit: [WordCard] = []
        var ohne: [WordCard] = []
        for word in runde {
            if zeigbar(word) { mit.append(word) } else { ohne.append(word) }
        }
        return mit + ohne
    }

    /// Die Orte in der Reihenfolge ihrer ersten Wörter; ihre Zahlen ergeben zusammen die Zahl im Titel.
    static func orte(_ woerter: [WordCard], in szenen: [SceneEntry]) -> [HeuteOrt] {
        var folge: [SceneEntry] = []
        var gruppen: [UUID: [WordCard]] = [:]
        for word in woerter {
            guard let szene = szenen.first(where: { szene in szene.words.contains { $0.id == word.id } }) else { continue }
            if gruppen[szene.id] == nil { folge.append(szene) }
            gruppen[szene.id, default: []].append(word)
        }
        return folge.map { HeuteOrt(id: $0.id, titel: $0.displayTitle, woerter: gruppen[$0.id] ?? []) }
    }

    /// Was zuerst zu sehen ist und wie viele Wörter an den übrigen Orten hängen (0: alle Orte stehen da).
    static func gekuerzt(_ orte: [HeuteOrt], alle: Bool) -> (sichtbar: [HeuteOrt], rest: Int) {
        guard !alle, orte.count > hoechstensOrte else { return (orte, 0) }
        let sichtbar: [HeuteOrt] = Array(orte.prefix(hoechstensOrte - 1))
        let rest: Int = orte.dropFirst(hoechstensOrte - 1).reduce(0) { $0 + $1.woerter.count }
        return (sichtbar, rest)
    }
}

/// Die Orte der Runde als Tasten: „Im Park 3“, „Im Garten 2“. Immer eine Zeile: Was nicht hineinpasst, steht angeschnitten am Rand und lässt sich
/// herbeiwischen. So behält das Foto die Höhe.
struct HeuteOrte: View {
    let orte: [HeuteOrt]
    /// Gewähltes Wort; sein Ort trägt den Rahmen.
    let gewaehlt: UUID?
    @Binding var alle: Bool
    let onWahl: (WordCard) -> Void

    var body: some View {
        let teil = HeuteAuswahl.gekuerzt(orte, alle: alle)
        ScrollViewReader { rolle in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(teil.sichtbar) { ort in
                        let aktiv: Bool = ort.woerter.contains { $0.id == gewaehlt }
                        taste(ort.titel, zahl: ort.woerter.count, aktiv: aktiv) {
                            guard !aktiv, let erstes = ort.woerter.first else { return }
                            onWahl(erstes)
                            // Ein angeschnittener Ort rückt ganz ins Bild.
                            withAnimation(.easeInOut(duration: 0.2)) { rolle.scrollTo(ort.id) }
                        }
                        .id(ort.id)
                    }
                    if teil.rest > 0 {
                        taste(T("today.places.more"), zahl: teil.rest, aktiv: false) { alle = true }
                    }
                }
                .padding(.horizontal, Stil.rand)
            }
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
            .fixedSize(horizontal: false, vertical: true)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func taste(_ titel: String, zahl: Int, aktiv: Bool, action: @escaping () -> Void) -> some View {
        let form = RoundedRectangle(cornerRadius: 22, style: .continuous)
        return Button(action: action) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(titel).schrift(.notizStark).lineLimit(1).fixedSize()
                Text(verbatim: "\(zahl)").schrift(.notiz).monospacedDigit().fixedSize()
            }
            .foregroundStyle(Stil.tinte)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(minHeight: 44)
            .background(form.fill(Stil.flaeche))
            .overlay { form.strokeBorder(aktiv ? Stil.tinte : Color.clear, lineWidth: 2) }
            .contentShape(form)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(titel + ", " + TN("scene.words", zahl))
        .accessibilityAddTraits(aktiv ? .isSelected : [])
    }
}

/// Das Foto des gewählten Worts mit rotem Punkt am Ding und „Wie heißt das?“ daneben. Wörter ohne Ding im Foto fragt es mit der Übersetzung.
struct HeuteFrage: View {
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    let word: WordCard
    let bild: UIImage?
    /// Stellen, die frei bleiben (Anteile 0…1); ohne Angabe sucht das iPhone nach Gesichtern.
    let frei: [CGRect]
    let nachbarn: [CGRect]
    let ansage: String
    let onFrage: () -> Void
    let onFoto: () -> Void
    @State private var gesichter: [CGRect] = []

    private var wunsch: CGFloat {
        if schriftgroesse.isAccessibilitySize { return 24 }
        return schriftgroesse >= .xxLarge ? 21 : 19
    }

    var body: some View {
        GeometryReader { geo in inhalt(geo.size) }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(ansage)
            .accessibilityAddTraits([.isImage, .isButton])
            .accessibilityAction { onFoto() }
            .task(id: word.id) {
                guard frei.isEmpty, word.lage != nil, let bild else { return }
                gesichter = await Gesichter.finde(bild)
            }
    }

    private func inhalt(_ rahmen: CGSize) -> some View {
        let lage: CGPoint? = bild == nil ? nil : word.lage
        let mitte: CGPoint = lage ?? CGPoint(x: 0.5, y: 0.5)
        let feld: CGRect = Bildfeld.feld(bild: bild?.size ?? .zero, rahmen: rahmen, mitte: mitte)
        return ZStack(alignment: .topLeading) {
            Group {
                if let bild {
                    Image(uiImage: bild)
                        .resizable()
                        .frame(width: max(feld.width, 1), height: max(feld.height, 1))
                        .offset(x: feld.minX, y: feld.minY)
                } else {
                    Stil.fotoGrund
                }
            }
            .frame(width: rahmen.width, height: rahmen.height, alignment: .topLeading)
            .clipped()
            .contentShape(Rectangle())
            .onTapGesture(perform: onFoto)
            if let lage {
                amDing(lage, feld: feld, rahmen: rahmen)
            } else {
                ohneDing(rahmen)
            }
        }
        .frame(width: rahmen.width, height: rahmen.height, alignment: .topLeading)
    }

    @ViewBuilder
    private func amDing(_ lage: CGPoint, feld: CGRect, rahmen: CGSize) -> some View {
        let text: String = T("today.question")
        let punkt: CGPoint = FragePlatz.punkt(lage, in: feld, rahmen: rahmen)
        let schrift: CGFloat = FragePlatz.schrift(text, wunsch: wunsch, breite: rahmen.width)
        let groesse: CGSize = FragePlatz.mass(text, schrift: schrift, breite: rahmen.width)
        let stellen: [CGRect] = (frei.isEmpty ? gesichter : frei).map { Bildfeld.flaeche($0, in: feld) }
        let andere: [CGRect] = nachbarn.map { Bildfeld.flaeche($0, in: feld) }.filter { !$0.contains(punkt) }
        let ding: CGRect = FragePlatz.ding(punkt, umfang: word.umfang, feld: feld)
        let platz: CGRect = FragePlatz.platz(punkt: punkt, ding: ding, schild: groesse, rahmen: rahmen, frei: stellen, andere: andere)
        let linie = Path { pfad in
            pfad.move(to: punkt)
            pfad.addLine(to: Schilder.ansatz(punkt, platz))
        }
        // Rot auf Rot (Halsband, Apfel) wäre nicht zu sehen: Linie und Punkt haben eine weiße Kontur.
        ZStack(alignment: .topLeading) {
            linie.stroke(Color.white, lineWidth: 6)
            linie.stroke(Stil.fehlt, lineWidth: 3)
            Circle().fill(Stil.fehlt)
                .overlay { Circle().strokeBorder(Color.white, lineWidth: 2) }
                .frame(width: 20, height: 20)
                .position(punkt)
        }
        .allowsHitTesting(false)
        schild(text, platz, schrift: schrift)
    }

    @ViewBuilder
    private func ohneDing(_ rahmen: CGSize) -> some View {
        let text: String = T("today.question.word", word.translation.gesetzt)
        let schrift: CGFloat = FragePlatz.schrift(text, wunsch: wunsch, breite: rahmen.width)
        let groesse: CGSize = FragePlatz.mass(text, schrift: schrift, breite: rahmen.width)
        // Im Foto unten, ohne Foto in der Mitte. Kein Punkt und kein Faden: Das Wort hängt an keinem Ding.
        let oben: CGFloat = bild == nil ? (rahmen.height - groesse.height) / 2 : rahmen.height - groesse.height - 20
        let links: CGFloat = (rahmen.width - groesse.width) / 2
        schild(text, CGRect(origin: CGPoint(x: links, y: max(oben, 0)), size: groesse), schrift: schrift)
    }

    private func schild(_ text: String, _ platz: CGRect, schrift: CGFloat) -> some View {
        Button(action: onFrage) {
            Text(text)
                .font(.system(size: schrift, weight: .semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, FragePlatz.innen)
                .frame(width: platz.width, height: platz.height)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Stil.fehlt))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .position(x: platz.midX, y: platz.midY)
    }
}

/// Wo „Wie heißt das?“ neben seinem Ding steht.
enum FragePlatz {
    /// Abstand zum Rand des Fotos.
    static let rand: CGFloat = 14
    /// Luft links und rechts vom Text.
    static let innen: CGFloat = 14

    /// Mitte des Dings im Rahmen; ragt es über den Rand, bleibt der Punkt ganz zu sehen.
    static func punkt(_ lage: CGPoint, in feld: CGRect, rahmen: CGSize) -> CGPoint {
        let p = Bildfeld.punkt(lage, in: feld)
        let x: CGFloat = min(max(p.x, rand), max(rahmen.width - rand, rand))
        let y: CGFloat = min(max(p.y, rand), max(rahmen.height - rand, rand))
        return CGPoint(x: x, y: y)
    }

    static func ding(_ punkt: CGPoint, umfang: CGSize, feld: CGRect) -> CGRect {
        let b: CGFloat = umfang.width * feld.width
        let h: CGFloat = umfang.height * feld.height
        return CGRect(x: punkt.x - b / 2, y: punkt.y - h / 2, width: b, height: h)
    }

    /// Schriftgröße, bei der auch das längste Wort in eine Zeile passt: Kein Wort bricht mitten durch.
    static func schrift(_ text: String, wunsch: CGFloat, breite: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: wunsch, weight: .semibold)
        var laengstes: CGFloat = 1
        for wort in text.split(separator: " ") {
            let weite: CGFloat = (String(wort) as NSString).size(withAttributes: [.font: font]).width
            laengstes = max(laengstes, weite)
        }
        let platz: CGFloat = max(breite - 2 * rand - 2 * innen, 80) / 1.06
        guard laengstes > platz else { return wunsch }
        return max((wunsch * platz / laengstes).rounded(.down), 12)
    }

    /// Größe des Schilds mit 6 % Luft; lange Sätze brechen zwischen Wörtern um.
    static func mass(_ text: String, schrift: CGFloat, breite: CGFloat) -> CGSize {
        let font = UIFont.systemFont(ofSize: schrift, weight: .semibold)
        let hoechstens: CGFloat = max(breite - 2 * rand - 2 * innen, 80)
        let grenze = CGSize(width: hoechstens / 1.06, height: .greatestFiniteMagnitude)
        let feld: CGRect = (text as NSString).boundingRect(with: grenze, options: [.usesLineFragmentOrigin, .usesFontLeading],
                                                           attributes: [.font: font], context: nil)
        let textBreite: CGFloat = min(ceil(feld.width * 1.06), hoechstens)
        return CGSize(width: textBreite + 2 * innen, height: max(46, ceil(feld.height) + 22))
    }

    /// Am liebsten rechts unter dem Punkt. Gesichter bleiben frei, danach das Ding selbst und andere benannte Dinge.
    /// Immer ganz im Rahmen, solange das Schild hineinpasst.
    static func platz(punkt: CGPoint, ding: CGRect, schild: CGSize, rahmen: CGSize, frei: [CGRect], andere: [CGRect]) -> CGRect {
        let rechts: CGFloat = max(rahmen.width - rand - schild.width, 0)
        let unten: CGFloat = max(rahmen.height - rand - schild.height, 0)
        func klemme(_ wert: CGFloat, _ hoechstens: CGFloat) -> CGFloat { min(max(wert, min(rand, hoechstens)), hoechstens) }
        let spalten: [(x: CGFloat, kosten: CGFloat)] = [
            (punkt.x + 4, 0), (punkt.x - 4 - schild.width, 6), (punkt.x - schild.width / 2, 12)
        ]
        let wege: [(weg: CGFloat, kosten: CGFloat)] = [(48, 0), (30, 10), (84, 20), (120, 40), (160, 60)]
        var bestes: (platz: CGRect, kosten: CGFloat)?
        for weg in wege {
            let zeilen: [(y: CGFloat, kosten: CGFloat)] = [(punkt.y + weg.weg, 0), (punkt.y - weg.weg - schild.height, 8)]
            for zeile in zeilen {
                if zeile.y < rand || zeile.y > unten { continue }
                for spalte in spalten {
                    let ecke = CGPoint(x: klemme(spalte.x, rechts), y: zeile.y)
                    let feld = CGRect(origin: ecke, size: schild)
                    var kosten: CGFloat = weg.kosten + zeile.kosten + spalte.kosten
                    for stelle in frei { kosten += 200 * Schilder.deckt(feld, stelle) }
                    for stelle in andere { kosten += 60 * Schilder.deckt(feld, stelle) }
                    kosten += 40 * Schilder.deckt(feld, ding)
                    if kosten < (bestes?.kosten ?? .greatestFiniteMagnitude) - 0.01 { bestes = (feld, kosten) }
                }
            }
        }
        if let bestes { return bestes.platz }
        // Sehr niedriger Rahmen: auf die Seite mit mehr Platz.
        let y: CGFloat = punkt.y < rahmen.height / 2 ? unten : rand
        return CGRect(origin: CGPoint(x: klemme(punkt.x + 4, rechts), y: klemme(y, unten)), size: schild)
    }
}

/// Zustände der Seite für Bildschirmfotos: `-shotHeute eins|wenig|viele|ohneding|rand|nichts|leer`. Ändert nichts am Lernstand und
/// wirkt nur in der Entwicklerfassung.
struct HeuteProbe {
    var szenen: [SceneEntry]
    var stand: Tagesstand
    var vorgabe: UUID?

    static func lies(_ szenen: [SceneEntry], _ stand: Tagesstand, defaults: UserDefaults = .standard) -> HeuteProbe {
        #if DEBUG
        return fuer(defaults.string(forKey: "shotHeute") ?? "", szenen, stand)
        #else
        return HeuteProbe(szenen: szenen, stand: stand)
        #endif
    }

    #if DEBUG
    static func fuer(_ art: String, _ szenen: [SceneEntry], _ stand: Tagesstand) -> HeuteProbe {
        let alle: [WordCard] = szenen.flatMap(\.words)
        let echte = HeuteProbe(szenen: szenen, stand: stand)
        switch art {
        case "eins": return HeuteProbe(szenen: szenen, stand: mit(Array(stand.runde.prefix(1)), stand))
        case "wenig": return HeuteProbe(szenen: szenen, stand: mit(Array(stand.runde.prefix(3)), stand))
        case "viele":
            let schon: Set<UUID> = stand.fehlt
            let weitere: [WordCard] = alle.filter { !schon.contains($0.id) && $0.lage != nil }
            let runde: [WordCard] = stand.runde + weitere
            return HeuteProbe(szenen: szenen, stand: mit(Array(runde.prefix(RundenPlan.maxWoerter)), stand))
        case "ohneding":
            guard let word = alle.first(where: { $0.lage == nil }) else { return echte }
            return HeuteProbe(szenen: szenen, stand: mit(mitVorn(word, stand), stand), vorgabe: word.id)
        case "rand":
            guard let word = alle.min(by: { luft($0) < luft($1) }) else { return echte }
            return HeuteProbe(szenen: szenen, stand: mit(mitVorn(word, stand), stand), vorgabe: word.id)
        case "nichts": return HeuteProbe(szenen: szenen, stand: mit([], stand))
        case "leer":
            let nichts = Tagesstand(runde: [], fehlt: [], genug: false, fertig: false, gemacht: 0, ziel: stand.ziel, warten: 0, morgen: 0, woche: 0)
            return HeuteProbe(szenen: [], stand: nichts)
        default: return echte
        }
    }

    private static func mitVorn(_ word: WordCard, _ stand: Tagesstand) -> [WordCard] {
        [word] + Array(stand.runde.filter { $0.id != word.id }.prefix(7))
    }

    private static func mit(_ runde: [WordCard], _ stand: Tagesstand) -> Tagesstand {
        Tagesstand(runde: runde, fehlt: Set(runde.map(\.id)), genug: true, fertig: runde.isEmpty, gemacht: stand.gemacht, ziel: stand.ziel,
                   warten: 0, morgen: stand.morgen, woche: stand.woche)
    }

    /// Abstand zum nächsten Rand des Fotos.
    private static func luft(_ word: WordCard) -> CGFloat {
        guard let lage = word.lage else { return 1 }
        return min(min(lage.x, 1 - lage.x), min(lage.y, 1 - lage.y))
    }
    #endif
}
