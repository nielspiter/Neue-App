import SwiftUI
import PhotoCore

/// Was gerade geübt wird: die Tagesrunde zählt für Plan und Serie, der Extra-Block und ein einzelnes Wort nicht.
enum RundenModus {
    case tag, extra, einzel
}

/// Antwort auf eine Aufgabe: bei Paaren je Wort, sonst für das gesuchte Wort.
struct Antwort {
    let korrekt: Bool
    var falsch: Set<UUID> = []
    /// Bei Paaren: nur dieses Wort ist schon beantwortet; `nil` = die ganze Aufgabe.
    var nur: UUID? = nil
}

/// Was in einer Tagesrunde schon gewertet ist. Jede Antwort geht sofort in den Plan; nur die erste je Wort zählt.
struct Rundenwertung {
    private(set) var bewertet: Set<UUID> = []
    private(set) var richtig = 0
    /// Falsch beantwortete Wörter der Runde (je Wort einmal) für den freiwilligen Extra-Block.
    private(set) var fehler: [WordCard] = []
    /// Wörter, die seit dieser Runde sitzen.
    private(set) var neuSitzend: [WordCard] = []

    mutating func werte(_ aufgabe: Uebung, _ antwort: Antwort, store: WortSpeicher, now: Date = CoreClock.now) {
        func aktuell(_ id: UUID) -> WordCard? { store.scene(containing: id)?.words.first { $0.id == id } }
        for teil in RundenPlan.gewertet(aufgabe, korrekt: antwort.korrekt, falsch: antwort.falsch) where !bewertet.contains(teil.word.id) {
            if let nur = antwort.nur, nur != teil.word.id { continue }
            let sassVorher = aktuell(teil.word.id)?.sitzt ?? false
            bewertet.insert(teil.word.id)
            store.answer(teil.word.id, correct: teil.korrekt, now: now)
            if teil.korrekt {
                richtig += 1
                if !sassVorher, let neu = aktuell(teil.word.id), neu.sitzt { neuSitzend.append(neu) }
            } else {
                fehler = RundenPlan.merkeFehler(fehler, teil.word)
            }
        }
    }

    /// Alle Wörter dieser Aufgabe sind gewertet.
    func erledigt(_ aufgabe: Uebung) -> Bool {
        RundenPlan.gewertet(aufgabe, korrekt: true).allSatisfy { bewertet.contains($0.word.id) }
    }
}

/// Tagesrunde: Zähler mit einem Feld je Wort, das Foto mit dem leeren Schild am gesuchten Ding, vier Antworten.
/// Antippen antwortet sofort; „Weiß ich nicht“ zählt wie daneben. Danach steht das Wort im Schild und die Rückmeldung darunter.
/// Fehler: kein Abzug, der Zähler läuft nie rückwärts. Falsche Wörter fehlen morgen noch einmal und können nach der Runde
/// freiwillig in einem Extra-Block geübt werden. Schließen geht jederzeit: Jede Antwort zählt sofort, der Rest der Runde bleibt für heute gemerkt.
/// Mit `einzelWort`: nur dieses Wort üben („Jetzt üben“ unter „Wörter“), ohne Einfluss auf Plan und Serie.
struct RoundView: View {
    @Environment(WortSpeicher.self) private var store
    @Environment(CoreServices.self) private var core
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @AppStorage(AppRecipe.minutesKey) private var minuten = 10
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    var einzelWort: WordCard? = nil
    /// Gerade gesicherte Wörter: eine freiwillige Übung nur mit ihnen, ohne Einfluss auf Plan und Serie.
    var neueWoerter: [UUID] = []
    /// „Noch eine Runde“, obwohl heute schon alles geschafft ist.
    var freiwillig = false
    /// Nur diese Wörter der Tagesrunde (ein Ort von „Heute“). Die übrigen bleiben für heute offen; gezählt ist die Runde erst mit ihnen.
    var nur: [UUID] = []
    let onClose: () -> Void

    @State private var aufgaben: [Uebung] = []
    @State private var index = 0
    @State private var wertung = Rundenwertung()
    /// Die Tagesrunde ist gezählt (nur einmal, schon mit der letzten Antwort).
    @State private var abgeschlossen = false
    /// Es wird nur ein Ort geübt, und andere Wörter der Tagesrunde stehen noch aus.
    @State private var teilrunde = false
    @State private var extraModus = false
    @State private var extraGemacht = false
    @State private var fertig = false
    /// Beginn der Runde: Sie zählt für diesen Tag, auch wenn sie nach Mitternacht endet.
    @State private var beginn = CoreClock.now

    private var nurUeben: Bool { einzelWort != nil || !neueWoerter.isEmpty }
    /// Neue Gestaltung: höchstens die Hälfte gewusst, und der Extra-Block steht noch offen.
    private var schwach: Bool {
        guard LookVariant.shown(lookRaw) == .bold, !nurUeben, !extraGemacht, !wertung.fehler.isEmpty else { return false }
        return SchwacheRunde.gilt(richtig: wertung.richtig, gesamt: wertung.bewertet.count)
    }
    private var modus: RundenModus { nurUeben ? .einzel : (extraModus ? .extra : .tag) }

    var body: some View {
        VStack(spacing: 0) {
            if fertig && schwach {
                SchwacheRunde(fehler: wertung.fehler, neuSitzend: wertung.neuSitzend.count, richtig: wertung.richtig, gesamt: wertung.bewertet.count,
                              stand: store.stand(language: target, minuten: minuten), teil: teilrunde, onExtra: extraStarten, onClose: onClose)
            } else if fertig {
                RundenAbschluss(
                    szene: abschlussSzene, neuSitzend: wertung.neuSitzend, richtig: wertung.richtig, gesamt: wertung.bewertet.count,
                    stand: store.stand(language: target, minuten: minuten), einzeln: nurUeben, neu: !neueWoerter.isEmpty, teil: teilrunde,
                    fehler: extraGemacht ? 0 : wertung.fehler.count, extraGemacht: extraGemacht,
                    onExtra: extraStarten, onClose: onClose
                )
            } else {
                kopf
                if index < aufgaben.count {
                    aufgabenBild(aufgaben[index])
                        .id(aufgaben[index].id)
                        .transition(.opacity)
                } else {
                    Text(T("round.empty")).schrift(.text).foregroundStyle(Stil.leise).padding(Stil.rand)
                    Spacer()
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .wortGrund()
        .unterUhr()
        .onAppear(perform: starten)
        .onDisappear { Aussprache.shared.stopp() }
    }

    @ViewBuilder
    private func aufgabenBild(_ aufgabe: Uebung) -> some View {
        let bild = aufgabe.ziel.lage == nil ? nil : store.bild(word: aufgabe.ziel)
        switch aufgabe.art {
        case .satz:
            SatzAufgabe(aufgabe: aufgabe, bild: bild, modus: modus, onAntwort: beantwortet, onDone: naechste)
        case .paare:
            PaarAufgabe(aufgabe: aufgabe, onAntwort: beantwortet, onDone: naechste)
        case .tippen:
            TippAufgabe(aufgabe: aufgabe, bild: bild, modus: modus, vorrat: store.words(language: aufgabe.ziel.language),
                        onAntwort: beantwortet, onDone: naechste)
        case .sprechen:
            SprechAufgabe(aufgabe: aufgabe, bild: bild, modus: modus, onAntwort: beantwortet, onDone: naechste, onSkip: ueberspringen)
        case .bedeutung, .hoeren:
            WahlAufgabe(aufgabe: aufgabe, bild: bild, modus: modus, onAntwort: beantwortet, onDone: naechste)
        }
    }

    /// Schließen, ein Feld je Wort und „3 von 8“.
    private var kopf: some View {
        let zaehler = Rundenzaehler(aufgaben: aufgaben, index: index)
        let text = extraModus ? T("round.extra.counter", zaehler.stelle, zaehler.gesamt) : T("round.counter", zaehler.stelle, zaehler.gesamt)
        return HStack(spacing: 16) {
            RundKnopf(symbol: "xmark", ansage: T("common.close"), action: onClose)
            if aufgaben.isEmpty {
                Spacer()
            } else {
                HStack(spacing: 4) {
                    ForEach(0..<zaehler.gesamt, id: \.self) { feld in
                        Capsule()
                            .fill(feld < zaehler.davor + zaehler.jetzt ? Stil.tinte : Stil.offen)
                            .frame(height: 6)
                            .frame(maxWidth: .infinity)
                    }
                }
                .accessibilityHidden(true)
                Text(text)
                    .schrift(.notizStark)
                    .foregroundStyle(Stil.tinte)
                    .monospacedDigit()
                    .lineLimit(1)
                    .fixedSize()
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .padding(.horizontal, Stil.rand)
        // Die Abdeckung unter der Uhrzeit ist einen Punkt hoch und schnitt den runden Knopf sonst oben an.
        .padding(.top, 2)
        .padding(.bottom, 12)
    }

    // MARK: Ablauf

    /// Szene für den Abschluss: Wo etwas neu sitzt, sonst die erste der Runde.
    private var abschlussSzene: SceneEntry? {
        let wort = einzelWort ?? wertung.neuSitzend.first ?? aufgaben.first?.ziel
        return wort.flatMap { store.scene(containing: $0.id) }
    }

    private func starten() {
        guard aufgaben.isEmpty else { return }
        beginn = CoreClock.now
        let szenen = store.sceneList(language: target)
        let words = szenen.flatMap(\.words).filter(\.wiederholbar)
        var rng = Rundenzufall()
        #if DEBUG
        // Bildschirmfotos: immer dieselben Antworten, damit 03, 03b und 03c dieselbe Frage zeigen.
        if UserDefaults.standard.string(forKey: "shotOpen") == "round" { rng = Rundenzufall(fest: 3) }
        #endif
        if let einzelWort {
            aufgaben = RundenPlan.einzel(einzelWort, vorrat: words, rng: &rng)
            return
        }
        if !neueWoerter.isEmpty {
            let gemeint = Set(neueWoerter)
            let frisch = words.filter { gemeint.contains($0.id) }
            aufgaben = RundenPlan.neu(frisch, vorrat: words, sprechen: Zuhoerer.moeglich(sprache: target), rng: &rng)
            return
        }
        let stand = store.stand(language: target, minuten: minuten, now: beginn)
        guard stand.genug else { return }
        var runde = stand.runde
        if !runde.isEmpty {
            // Gemerkt wird immer die ganze Runde: Nach einem Ort fehlt heute genau der Rest.
            store.beginneRunde(runde.map(\.id), language: target, now: beginn)
            let eigene: [WordCard] = RundenPlan.teil(runde, nur: nur)
            teilrunde = eigene.count < runde.count
            runde = eigene
        } else {
            let vorrang = Reise.vorrang(scenes: szenen, datum: Reise.datum(), now: beginn)
            runde = RundenPlan.auswahl(words, now: beginn, vorrang: vorrang, freiwillig: freiwillig)
        }
        var orte: [UUID: UUID] = [:]
        for szene in szenen {
            for word in szene.words { orte[word.id] = szene.id }
        }
        aufgaben = RundenPlan.baue(runde: runde, vorrat: words, orte: orte, sprechen: Zuhoerer.moeglich(sprache: target), rng: &rng)
        #if DEBUG
        fuerBildschirmfoto()
        #endif
    }

    #if DEBUG
    /// Nur Bildschirmfotos: `-shotTask tippen` beginnt mit dieser Aufgabe, `-shotIndex 2` mit der dritten,
    /// `-shotTask fertig` beantwortet alle Wörter (das dritte falsch) und zeigt den Abschluss,
    /// `-shotTask schwach` dasselbe mit nur zwei richtigen.
    private func fuerBildschirmfoto() {
        let defaults = UserDefaults.standard
        if let stelle = defaults.string(forKey: "shotIndex").flatMap({ Int($0) }), aufgaben.indices.contains(stelle) { index = stelle }
        guard let art = defaults.string(forKey: "shotTask") else { return }
        if art == "fertig" || art == "schwach" {
            for (stelle, aufgabe) in aufgaben.enumerated() {
                let korrekt: Bool = art == "schwach" ? stelle < 2 : stelle != 2
                wertung.werte(aufgabe, Antwort(korrekt: korrekt), store: store)
            }
            if !teilrunde { store.finishRound(language: target, now: beginn) }
            abgeschlossen = true
            fertig = true
        } else if let stelle = aufgaben.firstIndex(where: { $0.art.rawValue == art }) {
            index = stelle
        } else if let neueArt = UebungsArt(rawValue: art), neueArt != .paare, let erste = aufgaben.first {
            var rng = SystemRandomNumberGenerator()
            aufgaben[0] = RundenPlan.aufgabe(neueArt, erste.ziel, vorrat: store.words(language: target), rng: &rng)
        }
    }
    #endif

    /// Freiwilliger Extra-Block: die Fehler der Runde noch einmal, mit eigenem Zähler.
    private func extraStarten() {
        var rng = SystemRandomNumberGenerator()
        let words = store.words(language: target).filter(\.wiederholbar)
        let block = RundenPlan.extraBlock(fehler: wertung.fehler, vorrat: words, rng: &rng)
        guard !block.isEmpty else { return }
        aufgaben = block
        index = 0
        extraModus = true
        withAnimation(.easeInOut(duration: Motion.select)) { fertig = false }
    }

    /// Antwort sofort in den Plan übernehmen; mit der letzten ist die Runde gezählt, auch wenn man auf der Rückmeldung schließt.
    private func beantwortet(_ antwort: Antwort) {
        // Einzel-Übung und Extra-Block zählen nicht für den Plan.
        guard modus == .tag, index < aufgaben.count else { return }
        wertung.werte(aufgaben[index], antwort, store: store)
        if index == aufgaben.count - 1 && wertung.erledigt(aufgaben[index]) { schliesseAb() }
    }

    private func schliesseAb() {
        guard !abgeschlossen else { return }
        abgeschlossen = true
        // Ein einzelner Ort ist noch nicht die Runde des Tages: Ziel und Serie warten auf den Rest.
        if !teilrunde { store.finishRound(language: target, now: beginn) }
        store.aktualisiere()
        Erinnerung.planen(geuebtHeute: store.roundsToday() > 0)
    }

    /// Sprechen gerade nicht möglich: Aufgabe ohne Wertung überspringen; weitere Sprech-Aufgaben werden Hör-Aufgaben.
    private func ueberspringen() {
        guard index < aufgaben.count else { return }
        var rng = SystemRandomNumberGenerator()
        let words = store.words(language: target).filter(\.wiederholbar)
        for stelle in aufgaben.indices where stelle > index && aufgaben[stelle].art == .sprechen {
            let alt = aufgaben[stelle]
            aufgaben[stelle] = RundenPlan.aufgabe(.hoeren, alt.ziel, vorrat: words, wiederholung: alt.istWiederholung, rng: &rng)
        }
        naechste()
    }

    private func naechste() {
        if index + 1 < aufgaben.count {
            withAnimation(.easeInOut(duration: Motion.select)) { index += 1 }
            return
        }
        if extraModus {
            extraModus = false
            extraGemacht = true
        } else if !nurUeben {
            schliesseAb()
            core.notePositiveMoment()
        }
        Haptics.success()
        withAnimation(.easeInOut(duration: Motion.select)) { fertig = true }
    }
}

// MARK: - Abschluss

/// Nach der Runde: je Wort, das jetzt sitzt, ein Ausschnitt aus seinem Foto (sonst das Foto der Runde), was gelernt wurde und was morgen fehlt.
struct RundenAbschluss: View {
    @Environment(WortSpeicher.self) private var store
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    let szene: SceneEntry?
    let neuSitzend: [WordCard]
    let richtig: Int
    let gesamt: Int
    let stand: Tagesstand
    let einzeln: Bool
    var neu = false
    /// Nur ein Ort der Tagesrunde: Der Abschluss nennt, wie viele Wörter heute noch warten.
    var teil = false
    /// Wörter für den Extra-Block (0 = kein Angebot).
    let fehler: Int
    let extraGemacht: Bool
    let onExtra: () -> Void
    let onClose: () -> Void

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(titel)
                        .schrift(.kopf)
                        .foregroundStyle(Stil.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.horizontal, Stil.rand)
                        .padding(.top, 5)
                        .padding(.bottom, 14)
                    if !stuecke.isEmpty {
                        mosaik.frame(minHeight: gross ? 260 : 220, maxHeight: gross ? 300 : .infinity)
                    } else if let szene, !szene.words.isEmpty, store.bild(for: szene) != nil {
                        let hoechstens = Bildfeld.hoechsteHoehe(store.bild(for: szene), breite: geo.size.width)
                        foto(szene).frame(minHeight: gross ? min(260, hoechstens) : 220, maxHeight: gross ? min(260, hoechstens) : hoechstens)
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        if einzeln {
                            absatz(T(neu ? "round.new.note" : "round.single.note"), .text, Stil.tinte)
                        } else {
                            ergebnis
                        }
                    }
                    .padding(.horizontal, Stil.rand)
                    .padding(.top, 20)
                    if gross || (stuecke.isEmpty && (szene == nil || quer)) { Spacer(minLength: 0) }
                    VStack(spacing: 4) {
                        if fehler > 0 && !einzeln {
                            Button(TN("round.extra.link", fehler), action: onExtra).buttonStyle(WortLinkTaste())
                        }
                        Button(T("round.done.close"), action: onClose).buttonStyle(WortTaste())
                    }
                    .padding(.horizontal, Stil.rand)
                    .padding(.top, 20)
                    .padding(.bottom, 22)
                }
                .frame(minHeight: geo.size.height, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private var titel: String {
        if einzeln { return T("round.single.title") }
        if teil { return T("round.part.title") }
        if !stand.fertig { return T("round.done.title") }
        return stand.warten > 0 ? T("today.enough") : T("today.none")
    }

    private var gross: Bool { schriftgroesse.isAccessibilitySize }

    private var quer: Bool {
        guard let bild = szene.flatMap({ store.bild(for: $0) }) else { return true }
        return bild.size.width > bild.size.height
    }

    /// Neu sitzende Wörter, die im Foto zu zeigen sind, höchstens vier.
    private var stuecke: [WordCard] {
        let zeigbar = neuSitzend.filter { $0.lage != nil && store.bild(word: $0) != nil }
        return Array(zeigbar.prefix(4))
    }

    /// Ein Wort je Zeile; drei: das erste breit, zwei darunter; vier: zwei mal zwei. Lange Wörter bekommen immer die ganze Breite.
    nonisolated static func reihen(_ words: [WordCard]) -> [[WordCard]] {
        let lang = words.contains { $0.display.count > 13 }
        if lang || words.count < 3 { return words.map { [$0] } }
        let oben = words.count == 3 ? 1 : 2
        return [Array(words.prefix(oben)), Array(words.dropFirst(oben))]
    }

    /// Bei drei Wörtern steht das erste über die ganze Breite: das aus dem Foto mit den meisten Bildpunkten, damit es scharf ist.
    nonisolated static func schaerfstesZuerst(_ words: [WordCard], breite: (WordCard) -> CGFloat) -> [WordCard] {
        guard words.count == 3 else { return words }
        let breiten = words.map(breite)
        guard let groesste = breiten.max(), let stelle = breiten.firstIndex(of: groesste), stelle > 0 else { return words }
        var liste = words
        let vorn = liste.remove(at: stelle)
        return [vorn] + liste
    }

    private var mosaik: some View {
        let reihen = Self.reihen(Self.schaerfstesZuerst(stuecke) { store.bild(word: $0)?.size.width ?? 0 })
        return VStack(spacing: 3) {
            ForEach(reihen.indices, id: \.self) { index in
                HStack(spacing: 3) {
                    ForEach(reihen[index]) { word in stueck(word) }
                }
            }
        }
    }

    private func stueck(_ word: WordCard) -> some View {
        let lage = word.lage ?? CGPoint(x: 0.5, y: 0.5)
        let schilder = Schild.aus([word]) { _ in .richtig }
        return SzenenFoto(bild: store.bild(word: word), schilder: schilder, ausschnitt: .ding(lage, word.umfang),
                          schrift: Schildschrift.groesse(schriftgroesse), frei: store.frei(word: word), nachbarn: store.nachbarn(word: word), scharf: true,
                          ansage: word.display)
    }

    /// Alle Wörter tragen ihr Schild; in der größten Schrift steht das Foto allein, denn Punkte ohne Wort sagen nichts.
    private func foto(_ szene: SceneEntry) -> some View {
        let teile = gross ? [] : Schild.aus(szene.words) { _ in .wort }
        return SzenenFoto(bild: store.bild(for: szene), schilder: teile, ausschnitt: .alle, schrift: Schildschrift.groesse(schriftgroesse),
                          frei: szene.freieStellen, ansage: szene.displayTitle)
    }

    @ViewBuilder
    private var ergebnis: some View {
        if neuSitzend.isEmpty {
            if gesamt > 0 { absatz(T("round.done.score", richtig, gesamt), .titel, Stil.tinte) }
        } else {
            VStack(alignment: .leading, spacing: 4) {
                absatz(TN("round.done.known", neuSitzend.count), .titel, Stil.tinte)
                if gross {
                    // Je Wort eine Zeile: Es wird eher kleiner als getrennt.
                    ForEach(genannte) { word in
                        Text(word.display.gesetzt).schrift(.text).foregroundStyle(Stil.tinte).lineLimit(1).minimumScaleFactor(0.5)
                    }
                    absatz(wiederText, .text, Stil.tinte)
                } else {
                    absatz(sitzText, .text, Stil.tinte)
                }
            }
        }
        VStack(alignment: .leading, spacing: 2) {
            if !neuSitzend.isEmpty && gesamt > 0 { absatz(T("round.done.score", richtig, gesamt), .text, Stil.leise) }
            if teil {
                if stand.zahl > 0 { absatz(TN("round.part.left", stand.zahl), .text, Stil.leise) }
            } else if !stand.fertig {
                absatz(T("round.done.more", stand.gemacht, stand.ziel), .text, Stil.leise)
            } else if stand.morgen > 0 {
                absatz(TN("today.tomorrow", stand.morgen), .text, Stil.leise)
            }
            if extraGemacht { absatz(T("round.extra.done"), .text, Stil.leise) }
        }
    }

    /// Lange Listen liest niemand; die Wörter stehen unter „Wörter“.
    private var genannte: [WordCard] { neuSitzend.count <= 4 ? neuSitzend : [] }

    /// „Du siehst sie in 7 Tagen wieder.“ Zahl und „Tagen“ bleiben in einer Zeile.
    private var wiederText: String {
        let tage = Merktreppe.tage(stufe: Merktreppe.sitztAb - 1)
        let satz = T("round.done.back" + Mehrzahl.anhang(neuSitzend.count, sprache: AppSprache.code), tage)
        return satz.replacingOccurrences(of: "\(tage) ", with: "\(tage)\u{00A0}")
    }

    /// „L’uovo, la cappa und l’erba. Du siehst sie in 7 Tagen wieder.“
    private var sitzText: String {
        guard !genannte.isEmpty else { return wiederText }
        let liste = ListFormatter()
        liste.locale = AppSprache.locale
        let namen = liste.string(from: genannte.map(\.display.gesetzt)) ?? ""
        return namen.prefix(1).uppercased() + String(namen.dropFirst()) + ". " + wiederText
    }

    private func absatz(_ text: String, _ rolle: SchriftRolle, _ farbe: Color) -> some View {
        Text(text).schrift(rolle).foregroundStyle(farbe).fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Bausteine der Runde

/// Gerüst jeder Aufgabe: oben das Foto über die ganze Breite, darunter Frage, Antwort und Knöpfe. Rollt, wenn es eng wird.
struct AufgabenGeruest<Oben: View, Unten: View>: View {
    let bild: UIImage?
    let word: WordCard
    let zustand: SchildZustand
    /// Großes Foto (Wahl) oder ein kleineres, wenn unten mehr Platz gebraucht wird.
    var gross = false
    /// Bei größter Schrift steht der Fuß fest über Rand oder Tastatur, der Inhalt rollt darüber.
    var fussFest = false
    /// Das Wort wird direkt in die rote Lücke geschrieben; `nil` = nur ansehen.
    var schreibfeld: Schreibfeld?
    /// Mindestbreite der Lücke; bleibt auch nach dem Prüfen gleich, damit das Foto nicht springt.
    var schreibBreite: CGFloat = 0
    @ViewBuilder let inhalt: Oben
    @ViewBuilder let fuss: Unten
    @Environment(WortSpeicher.self) private var store
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let bild, let lage = word.lage {
                        SzenenFoto(bild: bild, schilder: Schild.aus([word]) { _ in zustand }, ausschnitt: .ding(lage, word.umfang),
                                   schrift: word.display.count > 18 ? 17 : 24, punkt: 12,
                                   frei: store.frei(word: word), nachbarn: store.nachbarn(word: word), schreibBreite: schreibBreite,
                                   ansage: ansage)
                            .overlayPreferenceValue(SchildAnker.self) { anker in
                                if let schreibfeld { SchreibSchild(feld: schreibfeld, luecke: anker[SchildAnker.luecke]) }
                            }
                            .frame(height: hoehe(geo.size.height))
                    }
                    inhalt
                        .padding(.horizontal, Stil.rand)
                        .padding(.top, 20)
                    Spacer(minLength: 16)
                    if !fest {
                        fuss
                            .padding(.horizontal, Stil.rand)
                            .padding(.bottom, 22)
                    }
                }
                .frame(minHeight: geo.size.height, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if fest { fuss.festerFuss() }
        }
    }

    private var fest: Bool { fussFest && schriftgroesse.isAccessibilitySize }

    private func hoehe(_ seite: CGFloat) -> CGFloat {
        Bildfeld.aufgabe(seite: seite, wahl: gross, bedienhilfe: schriftgroesse.isAccessibilitySize, schreibt: schreibBreite > 0)
    }

    /// Wer das Foto nicht sieht, hört, welches Ding gemeint ist.
    private var ansage: String {
        zustand == .leer ? T("round.photo.a11y", word.translation) : word.translation
    }
}

/// Was das Schild in der Lücke zum Schreiben braucht.
struct Schreibfeld {
    @Binding var text: String
    let fokus: FocusState<Bool>.Binding
    let onFertig: () -> Void
}

/// Eingabe genau auf der roten Lücke im Foto. Fände die Lücke keinen Platz, steht sie unten in der Mitte.
struct SchreibSchild: View {
    let feld: Schreibfeld
    let luecke: Anchor<CGRect>?
    @ScaledMetric(relativeTo: .title3) private var schrift: CGFloat = 20

    var body: some View {
        GeometryReader { geo in
            let ersatz = CGRect(x: geo.size.width / 2 - 100, y: geo.size.height - 56, width: 200, height: 44)
            let platz = luecke.map { geo[$0] } ?? ersatz
            eingabe
                .frame(width: platz.width, height: max(platz.height, 44))
                .background(SchildGrund(farbe: Stil.fehlt).opacity(luecke == nil ? 1 : 0))
                .position(x: platz.midX, y: platz.midY)
        }
    }

    private var eingabe: some View {
        TextField(text: feld.$text, prompt: Text(T("round.type.placeholder")).foregroundStyle(Color.white.opacity(0.9))) {
            Text(T("round.type.placeholder"))
        }
        .font(.system(size: min(schrift, 24), weight: .semibold))
        .foregroundStyle(Color.white)
        .tint(Color.white)
        .multilineTextAlignment(.center)
        .minimumScaleFactor(0.6)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled(true)
        .submitLabel(.done)
        .focused(feld.fokus)
        .onSubmit(feld.onFertig)
        .padding(.horizontal, 10)
        // Über dem weißen Strich der Lücke.
        .padding(.bottom, 5)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .accessibilityIdentifier("round.type.field")
    }
}

/// Frage der Aufgabe. Ohne Ding im Foto steht das gesuchte Wort in der Erklärsprache groß darunter.
struct AufgabenFrage: View {
    let frage: String
    var wort: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(frage)
                .schrift(wort == nil ? .titel : .notiz)
                .foregroundStyle(wort == nil ? Stil.tinte : Stil.leise)
                // Die Anweisung ist Nebentext: Sie nimmt dem Wort und dem Feld darunter nicht den Platz.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            if let wort { Text(wort.gesetzt).schrift(.titel).foregroundStyle(Stil.tinte) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// „Weiß ich nicht“ mit dem Hinweis, was das bedeutet.
struct WeissNicht: View {
    let modus: RundenModus
    /// `false`: Der Knopf steht schon fest am unteren Rand, hier nur der Hinweis.
    var zeigtKnopf = true
    let action: () -> Void

    var body: some View {
        VStack(spacing: 2) {
            if zeigtKnopf { WeissNichtKnopf(action: action) }
            Text(modus == .tag ? T("round.dontKnow.note") : T("round.again.free"))
                .schrift(.klein)
                .foregroundStyle(Stil.leise)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
    }
}

struct WeissNichtKnopf: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(T("round.dontKnow")).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
        }
        .buttonStyle(WortLinkTaste(rolle: .textStark))
    }
}

/// Rückmeldung nach jeder Antwort: das Wort mit Übersetzung und Ton, was gewählt war und wann es wiederkommt.
struct Rueckmeldung: View {
    @Environment(WortSpeicher.self) private var store
    let ziel: WordCard
    let korrekt: Bool
    let modus: RundenModus
    /// Das irrtümlich gewählte Wort.
    var gewaehlt: WordCard?
    /// Das irrtümlich getippte Wort.
    var getippt = ""
    /// Ein anderes gelerntes Wort mit derselben Bedeutung war getippt und zählt.
    var auch: WordCard?
    /// Beim Satz steht statt des Worts der ganze Satz.
    var satz = false
    @AccessibilityFocusState private var fokus: Bool

    private var text: String { satz ? ziel.example : ziel.display }
    private var uebersetzung: String { satz ? ziel.exampleTranslation : ziel.translation }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if korrekt {
                Label(T("round.right"), systemImage: "checkmark").schrift(.textStark).foregroundStyle(Stil.richtig)
                    .accessibilityFocused($fokus)
            } else {
                Text(satz ? T("round.wrong.sentence") : T("round.wrong")).schrift(.textStark).foregroundStyle(Stil.tinte)
                    .accessibilityFocused($fokus)
            }
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(text.gesetzt).schrift(.titel).foregroundStyle(Stil.tinte)
                    Text(uebersetzung.gesetzt).schrift(.text).foregroundStyle(Stil.tinte)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                TonKnopf(text: text, sprache: ziel.language)
            }
            .padding(.top, 6)
            if !korrekt { irrtum }
            if korrekt, let auch {
                Text(T("round.also", auch.display.gesetzt)).schrift(.notiz).foregroundStyle(Stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
            }
            VStack(alignment: .leading, spacing: 2) {
                if korrekt && !satz && !ziel.example.isEmpty { Text(ziel.example.gesetzt) }
                Text(termin)
            }
            .schrift(.notiz)
            .foregroundStyle(Stil.leise)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 18)
        }
        .onAppear { fokus = true }
    }

    /// Wann das Wort wiederkommt: dieselbe Rechnung wie im Plan.
    private var termin: String {
        guard modus == .tag else { return T("round.again.free") }
        guard korrekt else { return T("round.again") }
        let jetzt = CoreClock.now
        return TN("round.back", Wiederholung.richtig(ziel, now: jetzt).tageBisDran(now: jetzt))
    }

    @ViewBuilder
    private var irrtum: some View {
        if let gewaehlt {
            zeile(T("round.chosen"), gewaehlt.display.gesetzt, gewaehlt.article.isEmpty ? gewaehlt.translation : T("round.thatIs", gewaehlt.translation), gewaehlt)
        } else if !getippt.isEmpty {
            zeile(T("round.typed"), getippt, nil, nil)
        }
    }

    private func zeile(_ muster: String, _ wort: String, _ bedeutung: String?, _ bildWort: WordCard?) -> some View {
        let teile = muster.components(separatedBy: "%@")
        let vorn = Text(teile.first ?? "")
        let hinten = Text(teile.count > 1 ? teile[1] : "")
        return VStack(alignment: .leading, spacing: 12) {
            Haarlinie()
            HStack(spacing: 12) {
                if let bildWort { WortBild(word: bildWort, seite: 42, radius: 9).accessibilityHidden(true) }
                VStack(alignment: .leading, spacing: 0) {
                    (vorn + Text(wort).fontWeight(.semibold) + hinten).schrift(.notiz).foregroundStyle(Stil.tinte)
                    if let bedeutung { Text(bedeutung.gesetzt).schrift(.notiz).foregroundStyle(Stil.leise) }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
        }
        .padding(.top, 14)
    }
}

/// „Weiter“ unter jeder Rückmeldung.
struct WeiterTaste: View {
    let action: () -> Void

    var body: some View {
        Button(T("round.next"), action: action).buttonStyle(WortTaste()).accessibilityIdentifier("round.next")
    }
}

/// Eine Antwort zur Wahl: das weiße Schild wie im Foto, alle gleich breit und ganz antippbar.
struct AntwortSchild: View {
    let word: WordCard
    /// Das Schild ist gerade unterwegs in die Lücke.
    let weg: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(word.display.gesetzt)
                .schrift(.textStark)
                .foregroundStyle(Stil.schildSchrift)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.8)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 62)
                .background(SchildGrund())
                .anchorPreference(key: SchildAnker.self, value: .bounds) { [word.id.uuidString: $0] }
                .opacity(weg ? 0 : 1)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Das gewählte Schild auf dem Weg von der Antwort in die rote Lücke.
struct FliegendesSchild: View {
    let text: String
    let von: CGRect
    let nach: CGRect
    @State private var da = false

    static let dauer: Double = 0.34

    var body: some View {
        let platz = da ? nach : von
        // In der Lücke ist die Schrift größer (24 statt 17), in schmalen Lücken gleich.
        let endgroesse: CGFloat = nach.height > 40 ? 1.4 : 1
        Text(text)
            .schrift(.textStark)
            .foregroundStyle(Stil.schildSchrift)
            .lineLimit(1)
            .fixedSize()
            .scaleEffect(da ? endgroesse : 1)
            .frame(width: platz.width, height: platz.height)
            .background(SchildGrund())
            .position(x: platz.midX, y: platz.midY)
            .onAppear { withAnimation(.easeInOut(duration: Self.dauer)) { da = true } }
    }
}

/// Foto oder Bedeutung → Wort, Hören → Wort: bis zu vier Antworten. Antippen antwortet sofort: Das Schild fliegt in die Lücke
/// (bei „Bewegung reduzieren“, VoiceOver und größter Schrift nur der Wechsel).
struct WahlAufgabe: View {
    let aufgabe: Uebung
    let bild: UIImage?
    let modus: RundenModus
    /// Sofort beim Antworten: Wer danach schließt, verliert nichts.
    let onAntwort: (Antwort) -> Void
    /// „Weiter“
    let onDone: () -> Void
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @Environment(\.accessibilityVoiceOverEnabled) private var vorgelesen

    private enum Stand: Equatable {
        case offen
        /// `nil`: „Weiß ich nicht“.
        case beantwortet(UUID?)
    }

    @State private var stand: Stand
    /// Wort, dessen Schild gerade in die Lücke fliegt.
    @State private var flug: UUID?

    init(aufgabe: Uebung, bild: UIImage?, modus: RundenModus, onAntwort: @escaping (Antwort) -> Void, onDone: @escaping () -> Void) {
        self.aufgabe = aufgabe
        self.bild = bild
        self.modus = modus
        self.onAntwort = onAntwort
        self.onDone = onDone
        var anfang = Stand.offen
        #if DEBUG
        // Nur Bildschirmfotos: `-shotAntwort richtig|falsch` zeigt gleich die Rückmeldung. Schon hier und nicht erst beim Erscheinen,
        // damit der Inhalt nicht wechselt, während sich die Runde noch öffnet (im Bild 03c saß der Kopf 40 Punkte zu tief).
        switch UserDefaults.standard.string(forKey: "shotAntwort") {
        case "richtig": anfang = .beantwortet(aufgabe.ziel.id)
        case "falsch": anfang = .beantwortet(aufgabe.optionen.filter { $0.id != aufgabe.ziel.id }.max { $0.display < $1.display }?.id)
        default: break
        }
        #endif
        _stand = State(initialValue: anfang)
    }

    private var hoeren: Bool { aufgabe.art == .hoeren }
    private var ziel: WordCard { aufgabe.ziel }
    private var korrekt: Bool { stand == .beantwortet(ziel.id) }

    private var schild: SchildZustand {
        if stand == .offen { return .leer }
        return korrekt ? .richtig : .falsch
    }

    var body: some View {
        AufgabenGeruest(bild: bild, word: ziel, zustand: schild, gross: true, fussFest: stand != .offen) {
            if stand == .offen {
                VStack(alignment: .leading, spacing: 14) {
                    frage
                    antworten
                }
            } else {
                Rueckmeldung(ziel: ziel, korrekt: korrekt, modus: modus, gewaehlt: falschGewaehlt)
            }
        } fuss: {
            if stand == .offen {
                WeissNicht(modus: modus, zeigtKnopf: !knopfFest) { antworte(nil) }
            } else {
                WeiterTaste(action: onDone)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if knopfFest { festerKnopf }
        }
        .overlayPreferenceValue(SchildAnker.self) { anker in flugbild(anker) }
        .onDisappear { flug = nil }
        .onAppear(perform: beginne)
    }

    @ViewBuilder
    private func flugbild(_ anker: [String: Anchor<CGRect>]) -> some View {
        if let flug, let start = anker[flug.uuidString], let ziel = anker[SchildAnker.luecke],
           let word = aufgabe.optionen.first(where: { $0.id == flug }) {
            GeometryReader { geo in
                FliegendesSchild(text: word.display.gesetzt, von: geo[start], nach: geo[ziel])
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    /// Größte Schrift: „Weiß ich nicht“ steht fest am unteren Rand und ist immer ganz zu sehen; die Antworten rollen darüber.
    private var knopfFest: Bool { stand == .offen && schriftgroesse.isAccessibilitySize }

    private var festerKnopf: some View {
        WeissNichtKnopf { antworte(nil) }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Stil.rand)
            .padding(.vertical, 4)
            .background(Stil.papier, ignoresSafeAreaEdges: .bottom)
            .overlay(alignment: .top) { Haarlinie() }
    }

    private var falschGewaehlt: WordCard? {
        guard case .beantwortet(let id) = stand, let id, id != ziel.id else { return nil }
        return aufgabe.optionen.first { $0.id == id }
    }

    @ViewBuilder
    private var frage: some View {
        if hoeren {
            AufgabenFrage(frage: T("round.listen.prompt"))
            HoerTasten(word: ziel)
        } else if bild != nil {
            AufgabenFrage(frage: T("round.photo.question"))
        } else {
            AufgabenFrage(frage: T("round.meaning.question", Lernsprache.name(ziel.language)), wort: ziel.translation)
        }
    }

    /// Zwei mal zwei Felder; lange Wörter und größte Schrift bekommen eine Zeile für sich.
    @ViewBuilder
    private var antworten: some View {
        if schriftgroesse.isAccessibilitySize || aufgabe.optionen.contains(where: { $0.display.count > 18 }) {
            VStack(spacing: 10) {
                ForEach(aufgabe.optionen) { option in AntwortSchild(word: option, weg: flug == option.id) { antworte(option.id) } }
            }
        } else {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 11), GridItem(.flexible())], spacing: 11) {
                ForEach(aufgabe.optionen) { option in AntwortSchild(word: option, weg: flug == option.id) { antworte(option.id) } }
            }
        }
    }

    private func beginne() {
        if hoeren && stand == .offen { sprich() }
    }

    private func sprich() { Aussprache.shared.sprich(ziel.display, sprache: ziel.language) }

    private func antworte(_ id: UUID?) {
        guard stand == .offen, flug == nil else { return }
        onAntwort(Antwort(korrekt: id == ziel.id))
        let still = ruhig || vorgelesen || schriftgroesse.isAccessibilitySize
        guard let id, bild != nil, !still else {
            zeige(id)
            return
        }
        flug = id
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(FliegendesSchild.dauer * 1_000_000_000) + 30_000_000)
            // Inzwischen geschlossen: nichts mehr zeigen und nichts sprechen.
            guard flug == id else { return }
            zeige(id)
        }
    }

    private func zeige(_ id: UUID?) {
        if id == ziel.id { Haptics.success() } else { Haptics.warning() }
        withAnimation(.easeInOut(duration: Motion.select)) {
            stand = .beantwortet(id)
            flug = nil
        }
        // Nach der Antwort das richtige Wort einmal hören.
        sprich()
    }
}

/// „Anhören“ und „Langsam“, nebeneinander oder bei großer Schrift untereinander.
struct HoerTasten: View {
    let word: WordCard

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Stil.abstand) { tasten }
            VStack(spacing: 8) { tasten }
        }
    }

    @ViewBuilder
    private var tasten: some View {
        Button { Aussprache.shared.sprich(word.display, sprache: word.language) } label: {
            Label(T("round.listen.play"), systemImage: "speaker.wave.2").lineLimit(1).fixedSize()
        }
        .buttonStyle(WortRandTaste())
        Button { Aussprache.shared.sprich(word.display, sprache: word.language, langsam: true) } label: {
            Label(T("round.listen.slow"), systemImage: "tortoise").lineLimit(1).fixedSize()
        }
        .buttonStyle(WortRandTaste())
    }
}

/// Foto und Bedeutung sehen → Wort selbst tippen (mit oder ohne Artikel; Akzente und Groß/Klein sind egal).
struct TippAufgabe: View {
    let aufgabe: Uebung
    let bild: UIImage?
    let modus: RundenModus
    /// Alle Wörter der Lernsprache: Ein anderes mit derselben Übersetzung ist auch richtig.
    let vorrat: [WordCard]
    /// Sofort beim Antworten: Wer danach schließt, verliert nichts.
    let onAntwort: (Antwort) -> Void
    /// „Weiter“
    let onDone: () -> Void
    @State private var eingabe = ""
    @State private var auch: WordCard?
    @State private var korrekt = false
    @State private var geprueft = false
    @FocusState private var fokus: Bool
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    /// Geschrieben wird in der roten Lücke im Foto. In der größten Schrift und ohne Foto steht ein großes Feld unter der Frage.
    private var imSchild: Bool { bild != nil && !schriftgroesse.isAccessibilitySize }

    private var schreibfeld: Schreibfeld? {
        guard imSchild, !geprueft else { return nil }
        return Schreibfeld(text: $eingabe, fokus: $fokus, onFertig: { if !leer { pruefe() } })
    }

    private var leer: Bool { eingabe.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        AufgabenGeruest(bild: bild, word: aufgabe.ziel, zustand: geprueft ? (korrekt ? .richtig : .falsch) : .leer,
                        fussFest: true, schreibfeld: schreibfeld, schreibBreite: imSchild ? 200 : 0) {
            if geprueft {
                Rueckmeldung(ziel: aufgabe.ziel, korrekt: korrekt, modus: modus, getippt: eingabe.trimmingCharacters(in: .whitespaces), auch: auch)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    AufgabenFrage(frage: T("round.type.question", Lernsprache.name(aufgabe.ziel.language)), wort: aufgabe.ziel.translation)
                    if !imSchild { feld }
                    Text(T("round.type.hint")).schrift(.klein).foregroundStyle(Stil.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    if schriftgroesse.isAccessibilitySize { weissNicht }
                }
            }
        } fuss: {
            if geprueft {
                WeiterTaste(action: onDone)
            } else {
                VStack(spacing: 4) {
                    Button(T("round.check")) { pruefe() }.buttonStyle(WortTaste(aktiv: !leer)).disabled(leer)
                    if !schriftgroesse.isAccessibilitySize { weissNicht }
                }
            }
        }
        .onAppear { fokus = true }
    }

    private var weissNicht: some View {
        WeissNichtKnopf {
            eingabe = ""
            pruefe()
        }
    }

    private var feld: some View {
        TextField(T("round.type.placeholder"), text: $eingabe)
            .schrift(.text)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .foregroundStyle(Stil.tinte)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled(true)
            .submitLabel(.done)
            .focused($fokus)
            .onSubmit { if !leer { pruefe() } }
            .padding(.horizontal, 16)
            .frame(minHeight: 56)
            .overlay(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous).strokeBorder(Stil.rahmen, lineWidth: 1.5))
    }

    private func pruefe() {
        guard !geprueft else { return }
        fokus = false
        let genau = Eingabe.stimmt(eingabe, aufgabe.ziel)
        auch = genau ? nil : Eingabe.auchRichtig(eingabe, fuer: aufgabe.ziel, vorrat: vorrat)
        korrekt = genau || auch != nil
        onAntwort(Antwort(korrekt: korrekt))
        if korrekt { Haptics.success() } else { Haptics.warning() }
        withAnimation(.easeInOut(duration: Motion.select)) { geprueft = true }
        Aussprache.shared.sprich(aufgabe.ziel.display, sprache: aufgabe.ziel.language)
    }
}

/// Nachsprechen: Wort sehen und hören, dann sagen. Erkennung nur auf dem iPhone. Gewertet wird nur ein erkanntes Wort;
/// versteht das iPhone etwas anderes, gibt es weitere Versuche oder es geht ohne Wertung weiter (die Erkennung irrt sich
/// bei einzelnen Wörtern zu oft, um daraus einen Fehler zu machen).
struct SprechAufgabe: View {
    let aufgabe: Uebung
    let bild: UIImage?
    let modus: RundenModus
    /// Sofort beim Antworten: Wer danach schließt, verliert nichts.
    let onAntwort: (Antwort) -> Void
    /// „Weiter“
    let onDone: () -> Void
    /// Sprechen gerade nicht möglich: auch die weiteren Sprech-Aufgaben der Runde ersetzen.
    let onSkip: () -> Void
    @StateObject private var ohr = Zuhoerer()
    @State private var geschafft = false
    @State private var versucht = false

    var body: some View {
        AufgabenGeruest(bild: bild, word: aufgabe.ziel, zustand: geschafft ? .richtig : .wort) {
            if geschafft {
                Rueckmeldung(ziel: aufgabe.ziel, korrekt: true, modus: modus)
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .center, spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            AufgabenFrage(frage: T("round.speak.question"), wort: aufgabe.ziel.display)
                            Text(aufgabe.ziel.translation.gesetzt).schrift(.text).foregroundStyle(Stil.tinte)
                        }
                        RundKnopf(symbol: "speaker.wave.2", ansage: T("word.speak.a11y", aufgabe.ziel.display.gesetzt)) {
                            // Während des Zuhörens nicht dazwischenreden.
                            ohr.stopp()
                            Aussprache.shared.sprich(aufgabe.ziel.display, sprache: aufgabe.ziel.language, langsam: true)
                        }
                    }
                    zustand
                }
            }
        } fuss: {
            if geschafft {
                WeiterTaste(action: onDone)
            } else {
                knoepfe
            }
        }
        .onChange(of: ohr.erkannt) { _, text in
            guard !geschafft, Eingabe.gesagt(text, aufgabe.ziel) else { return }
            ohr.stopp()
            onAntwort(Antwort(korrekt: true))
            Haptics.success()
            withAnimation(.easeInOut(duration: Motion.select)) { geschafft = true }
        }
        .onChange(of: ohr.lage) { alt, _ in if alt == .hoert { versucht = true } }
        .onDisappear { ohr.beenden() }
    }

    private var knoepfe: some View {
        VStack(spacing: 4) {
            switch ohr.lage {
            case .keinZugriff, .nichtDa:
                Button(T("round.speak.skip")) { onSkip() }.buttonStyle(WortTaste())
            case .hoert:
                Button(T("round.speak.stop")) { ohr.stopp() }.buttonStyle(WortTaste())
            case .bereit:
                Button {
                    Aussprache.shared.stopp()
                    ohr.start(sprache: aufgabe.ziel.language, erwartet: [aufgabe.ziel.display, aufgabe.ziel.lemma])
                } label: {
                    Label(versucht ? T("round.speak.retry") : T("round.speak.start"), systemImage: "mic")
                }
                .buttonStyle(WortTaste())
                if versucht {
                    Button(T("round.speak.unscored")) { onDone() }.buttonStyle(WortLinkTaste(rolle: .textStark))
                } else {
                    Button(T("round.speak.cant")) { onSkip() }.buttonStyle(WortLinkTaste(rolle: .textStark))
                }
            }
        }
    }

    @ViewBuilder
    private var zustand: some View {
        switch ohr.lage {
        case .keinZugriff:
            hinweis(T("round.speak.denied"))
        case .nichtDa:
            hinweis(T("round.speak.unavailable"))
        case .hoert, .bereit:
            VStack(alignment: .leading, spacing: 6) {
                if ohr.lage == .hoert || versucht {
                    Text(statusText).schrift(.notizStark).foregroundStyle(Stil.tinte)
                    if !ohr.erkannt.isEmpty { Text(ohr.erkannt).schrift(.titel).foregroundStyle(Stil.tinte) }
                }
                Text(T("round.speak.privacy")).schrift(.klein).foregroundStyle(Stil.leise)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var statusText: String {
        if ohr.lage == .hoert { return T("round.speak.listening") }
        return ohr.erkannt.isEmpty ? T("round.speak.nothing") : T("round.speak.heard")
    }

    private func hinweis(_ text: String) -> some View {
        Text(text).schrift(.text).foregroundStyle(Stil.tinte)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Satz aus Kacheln legen: Übersetzung oben, Kacheln antippen, „Prüfen“.
struct SatzAufgabe: View {
    let aufgabe: Uebung
    let bild: UIImage?
    let modus: RundenModus
    /// Sofort beim Antworten: Wer danach schließt, verliert nichts.
    let onAntwort: (Antwort) -> Void
    /// „Weiter“
    let onDone: () -> Void
    /// Indizes der gewählten Kacheln in Reihenfolge.
    @State private var gelegt: [Int] = []
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @State private var geprueft = false

    private var antwort: [String] { gelegt.map { aufgabe.kacheln[$0] } }
    private var korrekt: Bool { Satzkacheln.stimmt(antwort, aufgabe.loesung) }
    private var voll: Bool { gelegt.count == aufgabe.kacheln.count }

    var body: some View {
        AufgabenGeruest(bild: bild, word: aufgabe.ziel, zustand: geprueft ? (korrekt ? .richtig : .falsch) : .wort, fussFest: true) {
            if geprueft {
                Rueckmeldung(ziel: aufgabe.ziel, korrekt: korrekt, modus: modus, satz: true)
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    AufgabenFrage(frage: T("round.sentence.prompt"),
                                  wort: aufgabe.ziel.exampleTranslation.isEmpty ? aufgabe.ziel.translation : aufgabe.ziel.exampleTranslation)
                    kacheln.dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    if schriftgroesse.isAccessibilitySize { weissNicht }
                }
            }
        } fuss: {
            if geprueft {
                WeiterTaste(action: onDone)
            } else {
                VStack(spacing: 4) {
                    Button(T("round.check")) { pruefe() }.buttonStyle(WortTaste(aktiv: voll)).disabled(!voll)
                    if !schriftgroesse.isAccessibilitySize { weissNicht }
                }
            }
        }
    }

    private var weissNicht: some View {
        WeissNichtKnopf {
            gelegt = []
            pruefe()
        }
    }

    private var kacheln: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Gelegte Kacheln (antippen nimmt sie zurück).
            FlowLayout(spacing: 8) {
                ForEach(gelegt, id: \.self) { kachel in
                    kachelKnopf(aufgabe.kacheln[kachel], liegt: true) { gelegt.removeAll { $0 == kachel } }
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .topLeading)
            .overlay(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous).strokeBorder(Stil.rahmen, lineWidth: 1.5))
            // Übrige Kacheln.
            FlowLayout(spacing: 8) {
                ForEach(aufgabe.kacheln.indices.filter { !gelegt.contains($0) }, id: \.self) { kachel in
                    kachelKnopf(aufgabe.kacheln[kachel], liegt: false) { gelegt.append(kachel) }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .topLeading)
        }
    }

    private func pruefe() {
        guard !geprueft else { return }
        onAntwort(Antwort(korrekt: korrekt))
        if korrekt { Haptics.success() } else { Haptics.warning() }
        withAnimation(.easeInOut(duration: Motion.select)) { geprueft = true }
        Aussprache.shared.sprich(aufgabe.ziel.example, sprache: aufgabe.ziel.language)
    }

    private func kachelKnopf(_ text: String, liegt: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text.gesetzt)
                .schrift(.textStark)
                .foregroundStyle(liegt ? Stil.aufTinte : Stil.tinte)
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background(Capsule(style: .continuous).fill(liegt ? Stil.tinte : Stil.flaeche))
        }
        .buttonStyle(.plain)
    }
}

/// Vier Paare zuordnen: links die Wörter, rechts die Übersetzungen. Jedes Wort zählt für sich.
struct PaarAufgabe: View {
    let aufgabe: Uebung
    /// Sofort beim Antworten: Wer danach schließt, verliert nichts.
    let onAntwort: (Antwort) -> Void
    /// „Weiter“
    let onDone: () -> Void
    @State private var rechts: [WordCard] = []
    @State private var links: UUID?
    @State private var erledigt: Set<UUID> = []
    /// Wörter, zu denen erst eine falsche Bedeutung getippt wurde.
    @State private var falsch: Set<UUID> = []
    @State private var falschesPaar: UUID?

    private var fertig: Bool { erledigt.count == aufgabe.optionen.count }

    var body: some View {
        AufgabenGeruest(bild: nil, word: aufgabe.ziel, zustand: .wort) {
            VStack(alignment: .leading, spacing: 16) {
                AufgabenFrage(frage: T("round.pairs.prompt"))
                spalten
                if fertig {
                    ergebnis
                } else {
                    Text(T("round.pairs.hint")).schrift(.notiz).foregroundStyle(Stil.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        } fuss: {
            if fertig { WeiterTaste(action: onDone) }
        }
        .onAppear { if rechts.isEmpty { rechts = aufgabe.optionen.shuffled() } }
    }

    private var spalten: some View {
        HStack(alignment: .top, spacing: 11) {
            VStack(spacing: 10) {
                ForEach(aufgabe.optionen) { word in
                    paarKnopf(word.display.gesetzt, id: word.id, gewaehlt: links == word.id) {
                        links = word.id
                        Aussprache.shared.sprich(word.display, sprache: word.language)
                    }
                }
            }
            VStack(spacing: 10) {
                ForEach(rechts) { word in
                    paarKnopf(word.translation.gesetzt, id: word.id, gewaehlt: false, daneben: falschesPaar == word.id) { pruefe(word.id) }
                }
            }
        }
    }

    private var ergebnis: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(T("round.pairs.done"), systemImage: "checkmark").schrift(.textStark).foregroundStyle(Stil.richtig)
            if !falsch.isEmpty {
                let namen = aufgabe.optionen.filter { falsch.contains($0.id) }.map(\.display.gesetzt).joined(separator: ", ")
                Text(namen + ": " + T("round.again")).schrift(.notiz).foregroundStyle(Stil.leise)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func pruefe(_ id: UUID) {
        guard let links else { return }
        if links == id {
            erledigt.insert(id)
            self.links = nil
            onAntwort(Antwort(korrekt: !falsch.contains(id), falsch: falsch, nur: id))
            Haptics.tap()
        } else {
            falsch.insert(links)
            onAntwort(Antwort(korrekt: false, falsch: falsch, nur: links))
            falschesPaar = id
            Haptics.warning()
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 500_000_000)
                falschesPaar = nil
            }
        }
    }

    private func paarKnopf(_ text: String, id: UUID, gewaehlt: Bool, daneben: Bool = false, action: @escaping () -> Void) -> some View {
        let erledigtesPaar = erledigt.contains(id)
        let form = RoundedRectangle(cornerRadius: Stil.radius, style: .continuous)
        let randFarbe: Color = daneben || gewaehlt ? Stil.tinte : Stil.linie
        return Button(action: action) {
            Text(text)
                .schrift(.textStark)
                .foregroundStyle(erledigtesPaar ? Stil.leise : Stil.tinte)
                .multilineTextAlignment(.leading)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 62, alignment: .leading)
                .background(form.fill(erledigtesPaar ? Stil.flaeche : Stil.antwort))
                .overlay(form.strokeBorder(erledigtesPaar ? Color.clear : randFarbe, lineWidth: gewaehlt || daneben ? 2 : 1))
                // Daneben: ein Kreuz statt Rot, denn Rot heißt nur „fehlt“.
                .overlay(alignment: .topTrailing) {
                    if daneben {
                        Image(systemName: "xmark").font(.system(size: 13, weight: .bold)).foregroundStyle(Stil.tinte).padding(8)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(erledigtesPaar)
        .accessibilityAddTraits(gewaehlt ? .isSelected : [])
    }
}
