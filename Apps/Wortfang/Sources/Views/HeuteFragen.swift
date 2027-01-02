import SwiftUI
import UIKit
import PhotoCore

/// „Heute“ in der neuen Gestaltung: ein Foto bis unter die Uhr mit einer Frage direkt am Ding. Darüber liegt eine weiße Fläche mit runden Ecken:
/// was zu tun ist, die Orte der Runde mit der Zahl ihrer Wörter und der Knopf. Ist alles geübt, trägt das Foto die Wörter mit Haken.
/// „Alle“ ist vorgewählt; ein Tipp auf einen Ort zeigt sein Foto und übt nur seine Wörter,
/// ein Tipp aufs Foto öffnet es samt allen Wörtern.
struct HeuteFragen<Knopf: View>: View {
    @Environment(WortSpeicher.self) private var store
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    /// Alle Orte zeigen statt der ersten und „Weitere Orte“.
    @State private var alleOrte = false
    /// Das Foto ist weggerollt: Hinter der Uhr liegt dann die Seite.
    @State private var fotoWeg = false
    let titel: String
    /// Dauer der Runde, der Ausblick auf morgen oder was noch fehlt.
    let neben: String
    let szenen: [SceneEntry]
    /// Leer, wenn heute nichts fehlt oder noch keine Runde möglich ist.
    let runde: [WordCard]
    /// Fotos der heutigen Runden, wenn für heute alles geschafft ist.
    var geschafft: [GeuebtesFoto] = []
    /// Nur Bildschirmfotos: Wort, das zuerst gewählt ist.
    var vorgabe: UUID?
    /// Gewählter Ort; `nil` = alle. Der Knopf richtet sich danach.
    @Binding var ort: UUID?
    /// Platz unter der Uhr.
    let platz: CGSize
    /// Höhe der Uhr.
    let uhr: CGFloat
    let onRound: () -> Void
    let onCatch: () -> Void
    let onOpenScene: (SceneEntry) -> Void
    @ViewBuilder let knopf: Knopf

    private var gross: Bool { schriftgroesse.isAccessibilitySize }
    /// Kleines iPhone: engere Abstände, das Foto behält die Höhe.
    private var eng: Bool { platz.height < 640 }
    /// Ecken der weißen Fläche; so weit liegt sie auch über dem Foto.
    private var ecke: CGFloat { 26 }

    /// Was oben zu sehen ist.
    private enum Oben {
        case frage(WordCard)
        case geschafft(GeuebtesFoto)
        case ruhig(SceneEntry)
        case leer
    }

    var body: some View {
        let woerter: [WordCard] = HeuteAuswahl.geordnet(runde) { zeigbar($0) }
        let orte: [HeuteOrt] = geschafft.isEmpty ? HeuteAuswahl.orte(woerter, in: szenen) : HeuteAuswahl.orte(geschafft)
        let oben: Oben = self.oben(woerter, orte: orte)
        let aufFoto: Bool = hatBild(oben) && !fotoWeg
        ZStack(alignment: .top) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ZStack { foto(oben) }
                        .frame(minHeight: uhr + ecke + 200, maxHeight: .infinity)
                    flaeche(orte, aktiv: aktiv(oben, orte: orte))
                        .padding(.top, -ecke)
                }
                .frame(minHeight: platz.height + uhr, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
            .ignoresSafeArea(edges: .top)
            if fotoWeg { uhrGrund }
        }
        .clockTone(aufFoto ? .light : .system)
    }

    /// Hinter der Uhr liegt die Seite: Gerollter Text läuft nicht durch sie hindurch.
    private var uhrGrund: some View {
        Color.clear.frame(height: 1)
            .background(Stil.papier, ignoresSafeAreaEdges: .top)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func oben(_ woerter: [WordCard], orte: [HeuteOrt]) -> Oben {
        if let erstes = geschafft.first { return .geschafft(geschafft.first { $0.id == ort } ?? erstes) }
        let hier: WordCard? = orte.first { $0.id == ort }?.woerter.first
        if let word = hier ?? woerter.first(where: { $0.id == vorgabe }) ?? woerter.first { return .frage(word) }
        if let szene = szenen.first(where: { store.bild(for: $0) != nil }) ?? szenen.first { return .ruhig(szene) }
        return .leer
    }

    /// Die gewählte Taste: vor der Runde ein Ort oder „Alle“ (`nil`), danach das gezeigte Foto.
    private func aktiv(_ oben: Oben, orte: [HeuteOrt]) -> UUID? {
        if case .geschafft(let foto) = oben { return foto.id }
        return orte.first { $0.id == ort }?.id
    }

    private func hatBild(_ oben: Oben) -> Bool {
        switch oben {
        case .frage(let word): return bild(word) != nil
        case .geschafft(let foto): return store.bild(for: foto.szene) != nil
        case .ruhig(let szene): return store.bild(for: szene) != nil
        case .leer: return false
        }
    }

    // MARK: Weiße Fläche

    private func flaeche(_ orte: [HeuteOrt], aktiv: UUID?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            kopf
            // Ein einziger Ort: Zahl und Foto sagen schon alles.
            if orte.count > 1 {
                HeuteOrte(orte: orte, gewaehlt: aktiv, geuebt: !geschafft.isEmpty, alle: $alleOrte, onWahl: waehle)
                    .padding(.top, eng ? 12 : 14)
            }
            if !gross {
                knopf
                    .padding(.horizontal, Stil.rand)
                    .padding(.top, eng ? 14 : (orte.count > 1 ? 16 : 22))
            }
        }
        .padding(.top, eng ? 16 : 20)
        .padding(.bottom, gross ? 20 : (eng ? 14 : 20))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { flaechenGrund }
    }

    private var flaechenGrund: some View {
        UnevenRoundedRectangle(topLeadingRadius: ecke, topTrailingRadius: ecke, style: .continuous)
            .fill(Stil.papier)
            .overlay {
                GeometryReader { geo in
                    Color.clear.onChange(of: geo.frame(in: .global).minY < uhr, initial: true) { _, weg in fotoWeg = weg }
                }
            }
            .accessibilityHidden(true)
    }

    private var kopf: some View {
        VStack(alignment: .leading, spacing: eng ? 4 : 6) {
            Text(titel)
                .schrift(.kopf)
                .foregroundStyle(Stil.tinte)
                .accessibilityAddTraits(.isHeader)
            if !neben.isEmpty {
                Text(neben)
                    .schrift(.text)
                    .foregroundStyle(Stil.tinte)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Stil.rand)
    }

    // MARK: Foto

    @ViewBuilder
    private func foto(_ oben: Oben) -> some View {
        switch oben {
        case .frage(let word): frageFoto(word).id(word.id).transition(.opacity)
        case .geschafft(let foto): geschafftesFoto(foto).id(foto.id).transition(.opacity)
        case .ruhig(let szene): ruhigesFoto(szene)
        case .leer: leer
        }
    }

    private func frageFoto(_ word: WordCard) -> some View {
        let szene: SceneEntry? = self.szene(word)
        let foto: UIImage? = bild(word)
        let oeffne: () -> Void = { if let szene { onOpenScene(szene) } }
        return HeuteFoto(bild: foto, frei: szene?.freieStellen ?? [], dinge: szene?.nachbarn(ohne: []) ?? [], gefragt: word.lage, uhr: uhr,
                         bedeckt: ecke, onFoto: oeffne) { feld, stellen in
            HeuteFrage(word: word, hatBild: foto != nil, feld: feld, frei: stellen, nachbarn: szene?.nachbarn(ohne: [word.id]) ?? [],
                       ansage: ansage(word, szene), onFrage: onRound, onFoto: oeffne)
        }
    }

    /// Für heute geschafft: jedes geübte Wort mit Haken an seinem Ding.
    private func geschafftesFoto(_ foto: GeuebtesFoto) -> some View {
        let woerter: [WordCard] = foto.szene.words.filter { foto.geuebt.contains($0.id) }
        let zahl: String = TN("scene.practised", woerter.count)
        let ansage: String = ([foto.szene.displayTitle, zahl] + woerter.map(\.display)).joined(separator: ", ")
        return schilderFoto(foto.szene, woerter: woerter, zustand: .richtig, aussen: .alle, ansage: ansage)
    }

    /// Heute fehlt nichts oder es sind noch zu wenige Wörter: das neueste Foto mit seinen Wörtern, ohne Rot.
    private func ruhigesFoto(_ szene: SceneEntry) -> some View {
        let ansage: String = szene.displayTitle + ", " + TN("scene.words", szene.words.count)
        return schilderFoto(szene, woerter: gross ? [] : szene.words, zustand: .wort, aussen: .keine, ansage: ansage)
    }

    private func schilderFoto(_ szene: SceneEntry, woerter: [WordCard], zustand: SchildZustand, aussen: Aussenzahl, ansage: String) -> some View {
        let schilder: [Schild] = Schild.aus(woerter) { _ in zustand }
        let nachbarn: [CGRect] = szene.nachbarn(ohne: Set(woerter.map(\.id)))
        let ohneDing: Int = woerter.filter { $0.lage == nil }.count
        let foto: UIImage? = store.bild(for: szene)
        let oeffne: () -> Void = { onOpenScene(szene) }
        return HeuteFoto(bild: foto, frei: szene.freieStellen, dinge: szene.nachbarn(ohne: []), schilder: schilder, uhr: uhr, bedeckt: ecke,
                         onFoto: oeffne) { feld, stellen in
            // Kleine Punkte: Sie sitzen auf Nase und Ohr und sollen sie nicht zudecken.
            SzenenFoto(bild: foto, schilder: schilder, liegtUnten: feld, schrift: Schildschrift.groesse(schriftgroesse), punkt: 10, frei: stellen,
                       nachbarn: nachbarn, aussen: aussen, ohneDing: ohneDing, ansage: ansage, onTipp: { sprich($0, in: szene) })
                .onTapGesture(perform: oeffne)
                .accessibilityAddTraits(.isButton)
                .accessibilityAction(.default, oeffne)
        }
    }

    /// Noch kein Foto: Die Fläche, auf der es stehen wird, öffnet die Kamera.
    private var leer: some View {
        Button(action: onCatch) {
            Stil.flaeche
                .overlay {
                    Image(systemName: "camera").font(.system(size: 44, weight: .regular)).foregroundStyle(Stil.leise)
                        .padding(.top, uhr)
                        .padding(.bottom, ecke)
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

    private func szene(_ word: WordCard) -> SceneEntry? {
        szenen.first { szene in szene.words.contains { $0.id == word.id } }
    }

    private func bild(_ word: WordCard) -> UIImage? { szene(word).flatMap { store.bild(for: $0) } }

    private func zeigbar(_ word: WordCard) -> Bool { word.lage != nil && bild(word) != nil }

    private func waehle(_ neuer: UUID?) {
        Haptics.tick()
        withAnimation(.easeInOut(duration: 0.2)) { ort = neuer }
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

    /// Die Orte immer in der Reihenfolge der Fotos, vor wie nach der Runde: Keine Taste wechselt den Platz. Ihre Zahlen ergeben zusammen die Zahl im Titel.
    static func orte(_ woerter: [WordCard], in szenen: [SceneEntry]) -> [HeuteOrt] {
        var gruppen: [UUID: [WordCard]] = [:]
        for word in woerter {
            guard let szene = szenen.first(where: { szene in szene.words.contains { $0.id == word.id } }) else { continue }
            gruppen[szene.id, default: []].append(word)
        }
        return szenen.compactMap { szene -> HeuteOrt? in
            guard let eigene = gruppen[szene.id] else { return nil }
            return HeuteOrt(id: szene.id, titel: szene.displayTitle, woerter: eigene)
        }
    }

    /// Für heute geschafft: die geübten Fotos als Orte, jeder mit der Zahl seiner geübten Wörter.
    static func orte(_ fotos: [GeuebtesFoto]) -> [HeuteOrt] {
        fotos.map { foto in
            HeuteOrt(id: foto.id, titel: foto.szene.displayTitle, woerter: foto.szene.words.filter { foto.geuebt.contains($0.id) })
        }
    }

    /// Die Wörter des gewählten Orts. Leer bei „Alle“, bei nur einem Ort und wenn der gewählte keine offenen Wörter mehr hat:
    /// Dann gilt die ganze Runde.
    static func teil(_ orte: [HeuteOrt], ort: UUID?) -> [UUID] {
        guard orte.count > 1, let ort, let gewaehlt = orte.first(where: { $0.id == ort }) else { return [] }
        return gewaehlt.woerter.map(\.id)
    }

    /// Was zuerst zu sehen ist und wie viele Wörter an den übrigen Orten hängen (0: alle Orte stehen da).
    /// Läge der gezeigte Ort hinter „Weitere Orte“, stehen gleich alle da.
    static func gekuerzt(_ orte: [HeuteOrt], alle: Bool, gezeigt: UUID? = nil) -> (sichtbar: [HeuteOrt], rest: Int) {
        guard !alle, orte.count > hoechstensOrte else { return (orte, 0) }
        let sichtbar: [HeuteOrt] = Array(orte.prefix(hoechstensOrte - 1))
        if let gezeigt, !sichtbar.contains(where: { $0.id == gezeigt }) { return (orte, 0) }
        let rest: Int = orte.dropFirst(hoechstensOrte - 1).reduce(0) { $0 + $1.woerter.count }
        return (sichtbar, rest)
    }
}

/// Die Orte der Runde als Tasten: zuerst „Alle“, dann „Im Park“, darunter „3 Wörter“. Immer eine Zeile. Passt sie nicht ganz
/// hinein, läuft sie am rechten Rand weich aus und lässt sich wischen. So behält das Foto die Höhe.
struct HeuteOrte: View {
    let orte: [HeuteOrt]
    /// Gewählter Ort; `nil` = „Alle“.
    let gewaehlt: UUID?
    /// Die Zahlen nennen geübte Wörter statt offener. Dann wechseln die Tasten nur das Foto, und „Alle“ entfällt.
    var geuebt = false
    @Binding var alle: Bool
    let onWahl: (UUID?) -> Void

    /// So breit läuft die Zeile aus; am Ende der Zeile bleibt ebenso viel frei, dort ist dann nichts verdeckt.
    private static let auslauf: CGFloat = 44

    private static let alleKennung = "alle"

    private var zusammen: Int { orte.reduce(0) { $0 + $1.woerter.count } }

    var body: some View {
        let teil = HeuteAuswahl.gekuerzt(orte, alle: alle, gezeigt: gewaehlt)
        ViewThatFits(in: .horizontal) {
            zeile(teil.sichtbar, rest: teil.rest, luecke: 8, innen: 12, rolle: nil)
                .padding(.horizontal, Stil.rand)
            // Etwas enger, damit nicht nur der letzte Rand fehlt.
            zeile(teil.sichtbar, rest: teil.rest, luecke: 6, innen: 9, rolle: nil)
                .padding(.horizontal, Stil.rand)
            // Kleines iPhone: kleinere Namen, damit „Alle“ und drei Orte ganz dastehen.
            zeile(teil.sichtbar, rest: teil.rest, luecke: 5, innen: 7, klein: true, rolle: nil)
                .padding(.horizontal, Stil.rand)
            rollbar(teil.sichtbar, rest: teil.rest)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func rollbar(_ sichtbar: [HeuteOrt], rest: Int) -> some View {
        ScrollViewReader { rolle in
            ScrollView(.horizontal, showsIndicators: false) {
                zeile(sichtbar, rest: rest, luecke: 8, innen: 12, rolle: rolle)
                    .padding(.leading, Stil.rand)
                    .padding(.trailing, Self.auslauf)
            }
            .mask { auslaufend }
            .onAppear { if let gewaehlt { rolle.scrollTo(gewaehlt) } }
        }
    }

    private var auslaufend: some View {
        HStack(spacing: 0) {
            Color.black
            LinearGradient(colors: [Color.black, Color.black.opacity(0)], startPoint: .leading, endPoint: .trailing)
                .frame(width: Self.auslauf)
        }
    }

    private func zeile(_ sichtbar: [HeuteOrt], rest: Int, luecke: CGFloat, innen: CGFloat, klein: Bool = false,
                       rolle: ScrollViewProxy?) -> some View {
        HStack(spacing: luecke) {
            if !geuebt {
                taste(T("today.places.all"), zahl: zusammen, aktiv: gewaehlt == nil, innen: innen, klein: klein) {
                    guard gewaehlt != nil else { return }
                    onWahl(nil)
                    if let rolle { withAnimation(.easeInOut(duration: 0.2)) { rolle.scrollTo(Self.alleKennung, anchor: .center) } }
                }
                .id(Self.alleKennung)
            }
            ForEach(sichtbar) { ort in
                let aktiv: Bool = ort.id == gewaehlt
                taste(ort.titel, zahl: ort.woerter.count, aktiv: aktiv, innen: innen, klein: klein) {
                    guard !aktiv else { return }
                    onWahl(ort.id)
                    // Ein angeschnittener Ort rückt ganz ins Bild.
                    if let rolle { withAnimation(.easeInOut(duration: 0.2)) { rolle.scrollTo(ort.id, anchor: .center) } }
                }
                .id(ort.id)
            }
            if rest > 0 {
                taste(T("today.places.more"), zahl: rest, aktiv: false, innen: innen, klein: klein) { alle = true }
            }
        }
    }

    private func taste(_ titel: String, zahl: Int, aktiv: Bool, innen: CGFloat, klein: Bool, action: @escaping () -> Void) -> some View {
        let form = RoundedRectangle(cornerRadius: 14, style: .continuous)
        return Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                Text(titel).schrift(klein ? .kleinStark : .notizStark).foregroundStyle(Stil.tinte).lineLimit(1).fixedSize()
                Text(TN("scene.words", zahl)).schrift(.klein).foregroundStyle(Stil.leise).lineLimit(1).fixedSize()
            }
            .padding(.horizontal, innen)
            .padding(.vertical, 5)
            .frame(minHeight: 44)
            .background(form.fill(Stil.flaeche))
            .overlay { form.strokeBorder(aktiv ? Stil.tinte : Color.clear, lineWidth: 2) }
            .contentShape(form)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(titel + ", " + TN(geuebt ? "scene.practised" : "scene.words", zahl))
        .accessibilityAddTraits(aktiv ? .isSelected : [])
    }
}

/// Roter Punkt am gefragten Ding und daneben ein weißes Schild mit feiner roter Kante, „Wie heißt das?“; das Foto steht dahinter
/// (`HeuteFoto`). Wörter ohne Ding im Foto fragt es mit der Übersetzung.
struct HeuteFrage: View {
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    let word: WordCard
    let hatBild: Bool
    /// Lage des Fotos im Rahmen.
    let feld: CGRect
    /// Stellen, die frei bleiben (Anteile 0…1).
    let frei: [CGRect]
    let nachbarn: [CGRect]
    let ansage: String
    let onFrage: () -> Void
    let onFoto: () -> Void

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
    }

    private func inhalt(_ rahmen: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            if hatBild, let lage = word.lage {
                amDing(lage, rahmen: rahmen)
            } else {
                ohneDing(rahmen)
            }
        }
        .frame(width: rahmen.width, height: rahmen.height, alignment: .topLeading)
    }

    @ViewBuilder
    private func amDing(_ lage: CGPoint, rahmen: CGSize) -> some View {
        let text: String = T("today.question")
        let punkt: CGPoint = FragePlatz.punkt(lage, in: feld, rahmen: rahmen)
        let schrift: CGFloat = FragePlatz.schrift(text, wunsch: wunsch, breite: rahmen.width)
        let groesse: CGSize = FragePlatz.mass(text, schrift: schrift, breite: rahmen.width)
        let stellen: [CGRect] = frei.map { Bildfeld.flaeche($0, in: feld) }
        let andere: [CGRect] = nachbarn.map { Bildfeld.flaeche($0, in: feld) }.filter { !$0.contains(punkt) }
        let ding: CGRect = FragePlatz.ding(punkt, umfang: word.umfang, feld: feld)
        let platz: CGRect = FragePlatz.platz(punkt: punkt, ding: ding, schild: groesse, rahmen: rahmen, frei: stellen, andere: andere)
        let kreis: CGFloat = FragePlatz.kreis(ding)
        let linie = Path { pfad in
            pfad.move(to: punkt)
            pfad.addLine(to: Schilder.ansatz(punkt, platz))
        }
        // Dieselbe dünne weiße Linie wie an den Wortschildern, mit einem Hauch Schatten für helle Fotos. Nur der Punkt ist rot, mit weißer Kontur.
        ZStack(alignment: .topLeading) {
            linie.stroke(Color.black.opacity(0.28), lineWidth: 4)
            linie.stroke(Color.white, lineWidth: 2.2)
            Circle().fill(Stil.fehlt)
                .overlay { Circle().strokeBorder(Color.white, lineWidth: 2) }
                .frame(width: kreis, height: kreis)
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
        let oben: CGFloat = !hatBild ? (rahmen.height - groesse.height) / 2 : rahmen.height - groesse.height - 20
        let links: CGFloat = (rahmen.width - groesse.width) / 2
        schild(text, CGRect(origin: CGPoint(x: links, y: max(oben, 0)), size: groesse), schrift: schrift)
    }

    private func schild(_ text: String, _ platz: CGRect, schrift: CGFloat) -> some View {
        let form = RoundedRectangle(cornerRadius: 12, style: .continuous)
        return Button(action: onFrage) {
            Text(text)
                .font(.system(size: schrift, weight: .semibold))
                .foregroundStyle(Stil.schildSchrift)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, FragePlatz.innen)
                .frame(width: platz.width, height: platz.height)
                .background(form.fill(Color.white))
                .overlay { form.strokeBorder(Stil.fehlt, lineWidth: 1.5) }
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

    /// Durchmesser des roten Punkts: auf kleinen Dingen (Nase) kleiner, damit sie zu erkennen bleiben.
    static func kreis(_ ding: CGRect) -> CGFloat { min(max(min(ding.width, ding.height) * 0.45, 13), 20) }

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

/// Zustände der Seite für Bildschirmfotos: `-shotHeute eins|wenig|viele|ort|ohneding|rand|nichts|leer`. Ändert nichts am Lernstand und
/// wirkt nur in der Entwicklerfassung.
struct HeuteProbe {
    var szenen: [SceneEntry]
    var stand: Tagesstand
    var vorgabe: UUID?
    /// Gewählter Ort statt „Alle“.
    var ort: UUID?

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
        case "ort":
            // Der zweite Ort: Foto und Knopf unterscheiden sich sichtbar von „Alle“.
            let zweiter: HeuteOrt? = HeuteAuswahl.orte(stand.runde, in: szenen).dropFirst().first
            return HeuteProbe(szenen: szenen, stand: stand, ort: zweiter?.id)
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
