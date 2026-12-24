import SwiftUI
import PhotoCore

/// Was gerade geübt wird: die Tagesrunde zählt für Plan und Serie, der Extra-Block und ein einzelnes Wort nicht.
enum RundenModus {
    case tag, extra, einzel

    /// Satz unter einer falschen Antwort: sagt genau, was mit dem Wort passiert.
    var fehlerHinweis: String { self == .tag ? T("round.again") : T("round.again.free") }
}

/// Tagesrunde: Zähler und Balken, das gesuchte Ding im Bild, große Antworten, „Prüfen“.
/// Aufgaben im Wechsel: Bild/Bedeutung, Hören, Satz legen, Tippen, Sprechen, dazu Paare.
/// Fehler: kein Abzug, der Zähler läuft nie rückwärts. Falsche Wörter kommen morgen wieder und können nach der Runde
/// freiwillig in einem Extra-Block geübt werden (Astra P0 Nr. 2). Schließen geht jederzeit.
/// Mit `einzelWort`: nur dieses Wort üben („Jetzt üben“ im Lexikon), ohne Einfluss auf Plan und Serie.
struct RoundView: View {
    @Environment(WortSpeicher.self) private var store
    @Environment(CoreServices.self) private var core
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @AppStorage(AppRecipe.minutesKey) private var minuten = 10
    var einzelWort: WordCard? = nil
    let onClose: () -> Void

    @State private var aufgaben: [Uebung] = []
    @State private var index = 0
    @State private var richtig = 0
    @State private var bewertet: Set<UUID> = []
    /// Falsch beantwortete Wörter der Runde (je Wort einmal) für den freiwilligen Extra-Block.
    @State private var fehler: [WordCard] = []
    @State private var extraModus = false
    @State private var extraGemacht = false
    @State private var fertig = false
    /// Beginn der Runde: Sie zählt für diesen Tag, auch wenn sie nach Mitternacht endet.
    @State private var beginn = CoreClock.now

    private var modus: RundenModus { einzelWort != nil ? .einzel : (extraModus ? .extra : .tag) }

    var body: some View {
        VStack(spacing: 0) {
            kopf
            if fertig {
                abschluss
            } else if index < aufgaben.count {
                aufgabenBild(aufgaben[index])
                    .id(aufgaben[index].id)
                    .transition(.opacity)
            } else {
                Spacer()
                Text(T("round.empty")).schrift(.text).foregroundStyle(Stil.leise).padding(Stil.rand)
                Spacer()
            }
        }
        .wortGrund()
        .unterUhr()
        .onAppear(perform: starten)
        .onDisappear { Aussprache.shared.stopp() }
    }

    @ViewBuilder
    private func aufgabenBild(_ aufgabe: Uebung) -> some View {
        switch aufgabe.art {
        case .satz:
            SatzAufgabe(aufgabe: aufgabe, modus: modus, onDone: weiter)
        case .paare:
            PaarAufgabe(aufgabe: aufgabe, onDone: weiter)
        case .tippen:
            TippAufgabe(aufgabe: aufgabe, modus: modus, onDone: weiter)
        case .sprechen:
            SprechAufgabe(aufgabe: aufgabe, onDone: weiter, onOhneWertung: naechste, onSkip: ueberspringen)
        case .bedeutung, .hoeren:
            WahlAufgabe(aufgabe: aufgabe, bild: bild(aufgabe.ziel), modus: modus, onDone: weiter)
        }
    }

    /// Schließen, Zähler und Balken mit einem Feld je Aufgabe.
    private var kopf: some View {
        HStack(spacing: 10) {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Stil.tinte)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("common.close"))
            if !fertig && !aufgaben.isEmpty {
                HStack(spacing: 3) {
                    ForEach(0..<aufgaben.count, id: \.self) { feld in
                        Capsule()
                            .fill(feld < index ? Stil.tinte : (feld == index ? Stil.akzent : Stil.linie))
                            .frame(height: 6)
                            .frame(maxWidth: .infinity)
                    }
                }
                .accessibilityHidden(true)
                Text(extraModus ? T("round.extra.counter", min(index + 1, aufgaben.count), aufgaben.count)
                     : T("round.counter", min(index + 1, aufgaben.count), aufgaben.count))
                    .schrift(.notizStark)
                    .foregroundStyle(Stil.leise)
                    .monospacedDigit()
                    .lineLimit(1)
                    .fixedSize()
            } else {
                Spacer()
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .padding(.leading, 8)
        .padding(.trailing, Stil.rand)
        .padding(.bottom, 6)
    }

    // MARK: Abschluss

    private var abschluss: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(einzelWort == nil ? T("round.done.title") : T("round.single.title"))
                            .font(.system(.largeTitle).weight(.semibold))
                            .foregroundStyle(Stil.tinte)
                            .accessibilityAddTraits(.isHeader)
                        ForEach(ergebnisZeilen, id: \.self) { zeile in
                            Text(zeile).schrift(.text).foregroundStyle(Stil.leise)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    if einzelWort == nil {
                        VStack(alignment: .leading, spacing: 10) {
                            Etikett(TN("today.streak", store.streak(now: store.jetzt)))
                            WochenKaestchen(woche: Serie.woche(runden: store.rounds, heute: store.jetzt))
                        }
                        VStack(alignment: .leading, spacing: 10) {
                            Etikett(T("stair.title"))
                            MerktreppeBild(stufen: Merktreppe.stufen(store.words(language: target)))
                        }
                    }
                    if !fehler.isEmpty && !extraGemacht && einzelWort == nil { extraAngebot }
                }
                .padding(Stil.rand)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button(T("round.done.close"), action: onClose)
                .buttonStyle(WortTaste())
                .padding(.horizontal, Stil.rand)
                .padding(.vertical, 12)
        }
    }

    private var ergebnisZeilen: [String] {
        if einzelWort != nil { return [T("round.single.note")] }
        var zeilen: [String] = []
        if !bewertet.isEmpty { zeilen.append(T("round.done.score", richtig, bewertet.count)) }
        let ziel = Tagesziel.runden(minuten: minuten)
        let gemacht = store.roundsToday(now: beginn)
        let offen = RundenPlan.faelligeZahl(store.words(language: target), now: store.jetzt)
        if Tagesziel.erreicht(gemacht: gemacht, ziel: ziel, offen: offen) {
            zeilen.append(T("round.done.allDone"))
        } else {
            zeilen.append(T("round.done.more", gemacht, ziel))
        }
        if extraGemacht { zeilen.append(T("round.extra.done")) }
        return zeilen
    }

    private var extraAngebot: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(TN("round.extra.offer", fehler.count)).schrift(.textStark).foregroundStyle(Stil.tinte)
            Text(fehler.map(\.display).joined(separator: " · ")).schrift(.notiz).foregroundStyle(Stil.leise)
            Button(T("round.extra.start"), action: extraStarten).buttonStyle(WortRandTaste())
                .padding(.top, 4)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .wortFlaeche()
    }

    // MARK: Ablauf

    /// Bild der Szene, aus der das Wort stammt.
    private func bild(_ word: WordCard) -> UIImage? {
        store.scene(containing: word.id).flatMap { store.bild(for: $0) }
    }

    private func starten() {
        guard aufgaben.isEmpty else { return }
        beginn = CoreClock.now
        let words = store.words(language: target).filter(\.wiederholbar)
        if let einzelWort {
            var rng = SystemRandomNumberGenerator()
            aufgaben = RundenPlan.einzel(einzelWort, vorrat: words, rng: &rng)
            return
        }
        aufgaben = RundenPlan.baue(words: words, alle: words, now: beginn,
                                   sprechen: Zuhoerer.moeglich(sprache: target),
                                   vorrang: Reise.vorrang(scenes: store.sceneList(language: target),
                                                          datum: Reise.datum(), now: beginn))
        #if DEBUG
        // Nur Bildschirmfotos: `-shotTask tippen` beginnt mit dieser Aufgabe, `-shotTask fertig` zeigt den Abschluss.
        if let art = UserDefaults.standard.string(forKey: "shotTask") {
            if art == "fertig" {
                bewertet = Set(aufgaben.map(\.ziel.id))
                richtig = max(bewertet.count - 1, 0)
                fehler = Array(aufgaben.prefix(1).map(\.ziel))
                store.finishRound(now: beginn)
                fertig = true
            } else if let stelle = aufgaben.firstIndex(where: { $0.art.rawValue == art }) {
                index = stelle
            }
        }
        #endif
    }

    /// Freiwilliger Extra-Block: die Fehler der Runde noch einmal, mit eigenem Zähler „Extra 1/3“.
    private func extraStarten() {
        var rng = SystemRandomNumberGenerator()
        let words = store.words(language: target).filter(\.wiederholbar)
        let block = RundenPlan.extraBlock(fehler: fehler, vorrat: words, rng: &rng)
        guard !block.isEmpty else { return }
        aufgaben = block
        index = 0
        extraModus = true
        withAnimation(.easeInOut(duration: Motion.select)) { fertig = false }
    }

    /// Antwort übernehmen und zur nächsten Aufgabe. Nur die erste Antwort je Wort zählt für den Plan.
    private func weiter(_ korrekt: Bool) {
        guard index < aufgaben.count else { return }
        let aufgabe = aufgaben[index]
        // Einzel-Übung und Extra-Block zählen nicht für den Plan.
        if modus == .tag {
            for word in RundenPlan.gewertet(aufgabe, korrekt: korrekt) where !bewertet.contains(word.id) {
                bewertet.insert(word.id)
                if korrekt { richtig += 1 }
                store.answer(word.id, correct: korrekt)
            }
            // Fehler merken; die Runde wird dadurch nicht länger (Zähler läuft nie rückwärts).
            if !korrekt {
                fehler = RundenPlan.merkeFehler(fehler, aufgabe.ziel, art: aufgabe.art)
            }
        }
        naechste()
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
        } else if einzelWort == nil {
            store.finishRound(now: beginn)
            store.aktualisiere()
            Erinnerung.planen(geuebtHeute: store.roundsToday() > 0)
            core.notePositiveMoment()
        }
        Haptics.success()
        withAnimation(.easeInOut(duration: Motion.select)) { fertig = true }
    }
}

// MARK: - Bausteine der Runde

/// Gerüst jeder Aufgabe: Frage oben, Antworten unten, dazwischen Luft; bei großer Schrift rollt alles. Darunter fest der Fuß.
struct AufgabenGeruest<Frage: View, Antwort: View, Fuss: View>: View {
    @ViewBuilder let frage: Frage
    @ViewBuilder let antwort: Antwort
    @ViewBuilder let fuss: Fuss

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                ScrollView {
                    VStack(spacing: 0) {
                        Spacer(minLength: 8)
                        frage
                        Spacer(minLength: 24)
                        antwort
                    }
                    .padding(.horizontal, Stil.rand)
                    .padding(.bottom, 8)
                    .frame(maxWidth: .infinity, minHeight: geo.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            fuss
        }
    }
}

/// Die Frage (klein) und das gesuchte Wort (groß), mittig.
struct AufgabenFrage: View {
    let frage: String
    var wort: String?
    var zusatz: String?
    @ScaledMetric(relativeTo: .largeTitle) private var groesse: CGFloat = 34

    var body: some View {
        VStack(spacing: 10) {
            Text(frage)
                .schrift(.text)
                .foregroundStyle(Stil.leise)
            if let wort {
                Text(wort)
                    .font(.system(size: min(groesse, 52), weight: .semibold))
                    .foregroundStyle(Stil.tinte)
                    .minimumScaleFactor(0.5)
            }
            if let zusatz {
                Text(zusatz).schrift(.text).foregroundStyle(Stil.leise)
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

/// Haupttaste unter der Aufgabe.
struct PruefTaste: View {
    let aktiv: Bool
    let action: () -> Void

    var body: some View {
        Button(T("round.check"), action: action)
            .buttonStyle(WortTaste(aktiv: aktiv))
            .disabled(!aktiv)
            .padding(.horizontal, Stil.rand)
            .padding(.vertical, 12)
    }
}

/// Rückmeldung unter einer Aufgabe mit „Weiter“.
struct Rueckmeldung: View {
    let korrekt: Bool
    var loesung: String?
    var hinweis: String?
    let onWeiter: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(korrekt ? T("round.right") : T("round.wrong"), systemImage: korrekt ? "checkmark.circle.fill" : "arrow.uturn.left.circle.fill")
                .schrift(.textStark)
                .foregroundStyle(korrekt ? Stil.richtig : Stil.tinte)
            if !korrekt {
                if let loesung {
                    Text(T("round.solution", loesung)).schrift(.textStark).foregroundStyle(Stil.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let hinweis {
                    Text(hinweis).schrift(.notiz).foregroundStyle(Stil.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Button(T("round.next"), action: onWeiter).buttonStyle(WortTaste())
                .padding(.top, 6)
        }
        .padding(.horizontal, Stil.rand)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Stil.karte.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Stil.linie).frame(height: Stil.strich) }
    }
}

/// Eine Antwort zur Wahl: Artikel und Wort in einer Zeile.
struct AntwortStreifen: View {
    let word: WordCard
    let gewaehlt: Bool
    /// Nach dem Prüfen: richtig (grün), falsch gewählt (Graphit, ohne Strafrot), sonst neutral.
    /// Vor dem Prüfen zeigt die Wahl nur Rahmen und zarte Tönung (Blindprüfung 18.12.: gefüllte Akzentfläche wirkte wie „falsch“).
    let ergebnis: Bool?
    let action: () -> Void

    private var flaeche: Color {
        if let ergebnis { return ergebnis ? Stil.richtig : Stil.rot }
        return gewaehlt ? Stil.stufe : Stil.karte
    }

    private var hebtHervor: Bool { gewaehlt && ergebnis == nil }

    var body: some View {
        let form = RoundedRectangle(cornerRadius: Stil.radius, style: .continuous)
        return Button(action: action) {
            Text(word.display)
                .schrift(.wort)
                .foregroundStyle(ergebnis == nil ? Stil.tinte : (ergebnis == true ? Stil.aufRichtig : Stil.aufAkzent))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
                .background(form.fill(flaeche))
                .overlay(form.stroke(hebtHervor ? Stil.tinte : Stil.linie, lineWidth: hebtHervor ? 2 : Stil.strich))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(word.display + ansage)
        .accessibilityAddTraits(gewaehlt ? .isSelected : [])
    }

    /// Farbe allein sagt VoiceOver nichts.
    private var ansage: String {
        guard let ergebnis else { return "" }
        return ", " + (ergebnis ? T("round.right") : T("round.wrong"))
    }
}

/// Bild/Bedeutung → Wort oder Hören → Wort: bis zu vier Antworten, wählen, dann „Prüfen“.
struct WahlAufgabe: View {
    let aufgabe: Uebung
    let bild: UIImage?
    let modus: RundenModus
    let onDone: (Bool) -> Void
    @State private var gewaehlt: UUID?
    @State private var geprueft = false

    private var hoeren: Bool { aufgabe.art == .hoeren }

    var body: some View {
        AufgabenGeruest {
            VStack(spacing: 18) {
                if !hoeren, let bild, let lage = aufgabe.ziel.lage {
                    BildAusschnitt(bild: bild, lage: lage)
                }
                if hoeren {
                    AufgabenFrage(frage: T("round.listen.prompt"))
                    HoerTasten(word: aufgabe.ziel)
                } else {
                    AufgabenFrage(frage: T("round.meaning.question", Lernsprache.name(aufgabe.ziel.language)),
                                  wort: aufgabe.ziel.translation)
                }
            }
        } antwort: {
            VStack(spacing: 10) {
                ForEach(aufgabe.optionen) { option in
                    AntwortStreifen(word: option, gewaehlt: gewaehlt == option.id, ergebnis: ergebnis(option)) {
                        guard !geprueft else { return }
                        Haptics.tick()
                        gewaehlt = option.id
                    }
                }
            }
        } fuss: {
            if geprueft {
                Rueckmeldung(korrekt: gewaehlt == aufgabe.ziel.id, loesung: aufgabe.ziel.display, hinweis: modus.fehlerHinweis) {
                    onDone(gewaehlt == aufgabe.ziel.id)
                }
            } else {
                PruefTaste(aktiv: gewaehlt != nil) { pruefe() }
            }
        }
        .onAppear { if hoeren { sprich() } }
    }

    private func ergebnis(_ option: WordCard) -> Bool? {
        guard geprueft else { return nil }
        if option.id == aufgabe.ziel.id { return true }
        if option.id == gewaehlt { return false }
        return nil
    }

    private func sprich() {
        Aussprache.shared.sprich(aufgabe.ziel.display, sprache: aufgabe.ziel.language)
    }

    private func pruefe() {
        guard let gewaehlt else { return }
        geprueft = true
        if gewaehlt == aufgabe.ziel.id { Haptics.success() } else { Haptics.warning() }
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

/// Bedeutung sehen → Wort selbst tippen (mit oder ohne Artikel; Akzente und Groß/Klein sind egal).
struct TippAufgabe: View {
    let aufgabe: Uebung
    let modus: RundenModus
    let onDone: (Bool) -> Void
    @State private var eingabe = ""
    @State private var geprueft = false
    @FocusState private var fokus: Bool

    private var korrekt: Bool { Eingabe.stimmt(eingabe, aufgabe.ziel) }
    private var leer: Bool { eingabe.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        AufgabenGeruest {
            AufgabenFrage(frage: T("round.type.question", Lernsprache.name(aufgabe.ziel.language)), wort: aufgabe.ziel.translation)
        } antwort: {
            VStack(alignment: .leading, spacing: 8) {
                TextField(T("round.type.placeholder"), text: $eingabe)
                    .schrift(.wort)
                    .foregroundStyle(Stil.tinte)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .submitLabel(.done)
                    .focused($fokus)
                    .disabled(geprueft)
                    .onSubmit { if !leer && !geprueft { pruefe() } }
                    .padding(.horizontal, 18)
                    .frame(minHeight: 64)
                    .wortFlaeche()
                Text(T("round.type.hint")).schrift(.notiz).foregroundStyle(Stil.leise)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } fuss: {
            if geprueft {
                Rueckmeldung(korrekt: korrekt, loesung: aufgabe.ziel.display, hinweis: modus.fehlerHinweis) { onDone(korrekt) }
            } else {
                PruefTaste(aktiv: !leer) { pruefe() }
            }
        }
        .onAppear { fokus = true }
    }

    private func pruefe() {
        fokus = false
        geprueft = true
        if korrekt { Haptics.success() } else { Haptics.warning() }
        Aussprache.shared.sprich(aufgabe.ziel.display, sprache: aufgabe.ziel.language)
    }
}

/// Nachsprechen: Wort sehen und hören, dann sagen. Erkennung nur auf dem iPhone. Gewertet wird nur ein erkanntes Wort;
/// versteht das iPhone etwas anderes, gibt es weitere Versuche oder es geht ohne Wertung weiter (die Erkennung irrt sich
/// bei einzelnen Wörtern zu oft, um daraus einen Fehler zu machen).
struct SprechAufgabe: View {
    let aufgabe: Uebung
    let onDone: (Bool) -> Void
    /// Weiter, ohne dass das Wort zählt.
    let onOhneWertung: () -> Void
    /// Sprechen gerade nicht möglich: auch die weiteren Sprech-Aufgaben der Runde ersetzen.
    let onSkip: () -> Void
    @StateObject private var ohr = Zuhoerer()
    @State private var geschafft = false
    @State private var versucht = false

    var body: some View {
        AufgabenGeruest {
            VStack(spacing: 18) {
                AufgabenFrage(frage: T("round.speak.question"), wort: aufgabe.ziel.display, zusatz: aufgabe.ziel.translation)
                Button {
                    // Während des Zuhörens nicht dazwischenreden.
                    ohr.stopp()
                    Aussprache.shared.sprich(aufgabe.ziel.display, sprache: aufgabe.ziel.language, langsam: true)
                } label: {
                    Label(T("round.listen.play"), systemImage: "speaker.wave.2")
                }
                .buttonStyle(WortRandTaste())
            }
        } antwort: {
            zustand
        } fuss: {
            fuss
        }
        .onChange(of: ohr.erkannt) { _, text in
            guard !geschafft, Eingabe.gesagt(text, aufgabe.ziel) else { return }
            geschafft = true
            ohr.stopp()
            Haptics.success()
        }
        .onChange(of: ohr.lage) { alt, _ in if alt == .hoert { versucht = true } }
        .onDisappear { ohr.beenden() }
    }

    @ViewBuilder
    private var fuss: some View {
        if geschafft {
            Rueckmeldung(korrekt: true) { onDone(true) }
        } else {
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
                        Button(T("round.speak.unscored")) { onOhneWertung() }.buttonStyle(WortLinkTaste())
                    } else {
                        Button(T("round.speak.cant")) { onSkip() }.buttonStyle(WortLinkTaste())
                    }
                }
            }
            .padding(.horizontal, Stil.rand)
            .padding(.vertical, 12)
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
            VStack(spacing: 8) {
                if ohr.lage == .hoert || versucht {
                    Text(statusText).schrift(.notizStark).foregroundStyle(Stil.leise)
                    if !ohr.erkannt.isEmpty {
                        Text(ohr.erkannt).schrift(.wort).foregroundStyle(Stil.tinte)
                    }
                }
                Text(T("round.speak.privacy")).schrift(.notiz).foregroundStyle(Stil.leise)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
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
    let modus: RundenModus
    let onDone: (Bool) -> Void
    /// Indizes der gewählten Kacheln in Reihenfolge.
    @State private var gelegt: [Int] = []
    @State private var geprueft = false

    private var antwort: [String] { gelegt.map { aufgabe.kacheln[$0] } }
    private var korrekt: Bool { Satzkacheln.stimmt(antwort, aufgabe.loesung) }

    var body: some View {
        AufgabenGeruest {
            VStack(spacing: 10) {
                Text(T("round.sentence.prompt")).schrift(.text).foregroundStyle(Stil.leise)
                Text(aufgabe.ziel.exampleTranslation.isEmpty ? aufgabe.ziel.translation : aufgabe.ziel.exampleTranslation)
                    .font(.system(.title2).weight(.semibold))
                    .foregroundStyle(Stil.tinte)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
        } antwort: {
            VStack(alignment: .leading, spacing: 16) {
                // Gelegte Kacheln (antippen nimmt sie zurück).
                FlowLayout(spacing: 8) {
                    ForEach(gelegt, id: \.self) { kachel in
                        kachelKnopf(aufgabe.kacheln[kachel], liegt: true) { gelegt.removeAll { $0 == kachel } }
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, minHeight: 124, alignment: .topLeading)
                .wortFlaeche()
                // Übrige Kacheln.
                FlowLayout(spacing: 8) {
                    ForEach(aufgabe.kacheln.indices.filter { !gelegt.contains($0) }, id: \.self) { kachel in
                        kachelKnopf(aufgabe.kacheln[kachel], liegt: false) { gelegt.append(kachel) }
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
            }
        } fuss: {
            if geprueft {
                Rueckmeldung(korrekt: korrekt, loesung: aufgabe.ziel.example, hinweis: modus.fehlerHinweis) { onDone(korrekt) }
            } else {
                PruefTaste(aktiv: gelegt.count == aufgabe.kacheln.count) {
                    geprueft = true
                    if korrekt { Haptics.success() } else { Haptics.warning() }
                    Aussprache.shared.sprich(aufgabe.ziel.example, sprache: aufgabe.ziel.language)
                }
            }
        }
    }

    private func kachelKnopf(_ text: String, liegt: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text)
                .schrift(.textStark)
                .foregroundStyle(liegt ? Stil.aufKnopf : Stil.tinte)
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background(Capsule(style: .continuous).fill(liegt ? Stil.knopf : Stil.karte))
                .overlay(Capsule(style: .continuous).stroke(liegt ? Color.clear : Stil.linie, lineWidth: Stil.strich))
        }
        .buttonStyle(.plain)
        .disabled(geprueft)
    }
}

/// Vier Paare zuordnen: links die Wörter, rechts die Übersetzungen. Ein Fehler kostet nichts und zählt für kein Wort.
struct PaarAufgabe: View {
    let aufgabe: Uebung
    let onDone: (Bool) -> Void
    @State private var rechts: [WordCard] = []
    @State private var links: UUID?
    @State private var erledigt: Set<UUID> = []
    @State private var fehler = 0
    @State private var falschesPaar: UUID?

    private var fertig: Bool { erledigt.count == aufgabe.optionen.count }

    var body: some View {
        AufgabenGeruest {
            Text(T("round.pairs.prompt"))
                .font(.system(.title2).weight(.semibold))
                .foregroundStyle(Stil.tinte)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
        } antwort: {
            HStack(alignment: .top, spacing: Stil.abstand) {
                VStack(spacing: 10) {
                    ForEach(aufgabe.optionen) { word in
                        paarKnopf(word.display, id: word.id, gewaehlt: links == word.id) {
                            links = word.id
                            Aussprache.shared.sprich(word.display, sprache: word.language)
                        }
                    }
                }
                VStack(spacing: 10) {
                    ForEach(rechts) { word in
                        paarKnopf(word.translation, id: word.id, gewaehlt: false, falsch: falschesPaar == word.id) {
                            pruefe(word.id)
                        }
                    }
                }
            }
        } fuss: {
            if fertig {
                Rueckmeldung(korrekt: true) { onDone(fehler == 0) }
            } else {
                Text(T("round.pairs.hint")).schrift(.notiz).foregroundStyle(Stil.leise)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(Stil.rand)
            }
        }
        .onAppear { if rechts.isEmpty { rechts = aufgabe.optionen.shuffled() } }
    }

    private func pruefe(_ id: UUID) {
        guard let links else { return }
        if links == id {
            erledigt.insert(id)
            self.links = nil
            Haptics.tap()
        } else {
            fehler += 1
            falschesPaar = id
            Haptics.warning()
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 500_000_000)
                falschesPaar = nil
            }
        }
    }

    private func paarKnopf(_ text: String, id: UUID, gewaehlt: Bool, falsch: Bool = false, action: @escaping () -> Void) -> some View {
        let fertigesPaar = erledigt.contains(id)
        let flaeche: Color = fertigesPaar ? Stil.papier : (falsch ? Stil.rot : (gewaehlt ? Stil.stufe : Stil.karte))
        let textFarbe: Color = fertigesPaar ? Stil.leise : (falsch ? Stil.aufAkzent : Stil.tinte)
        return Button(action: action) {
            Text(text)
                .schrift(.textStark)
                .foregroundStyle(textFarbe)
                .multilineTextAlignment(.leading)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
                .wortFlaeche(flaeche, rand: fertigesPaar ? Stil.regel : (gewaehlt ? Stil.tinte : Stil.linie))
        }
        .buttonStyle(.plain)
        .disabled(fertigesPaar)
        .accessibilityAddTraits(gewaehlt ? .isSelected : [])
    }
}
