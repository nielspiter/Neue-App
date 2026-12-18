import SwiftUI
import PhotoCore

/// Tagesrunde (Entwurf Tagesrunde V2, Platz 1: „Karte aus der eigenen Küche“): Zähler „5/14“ mit Bandleiste,
/// das eigene Foto mit Markierung am Ding, Antwort-Streifen mit Artikel in eigener Spalte, „Prüfen“.
/// Aufgaben im Wechsel: Bild/Bedeutung, Hören, Satz legen, Tippen, Sprechen, dazu Paare.
/// Fehler: kein Abzug, der Zähler läuft nie rückwärts. Falsche Wörter kommen morgen wieder und können nach der Runde
/// freiwillig in einem Extra-Block geübt werden (Astra P0 Nr. 2). Schließen geht jederzeit.
/// Mit `einzelWort`: nur dieses Wort üben („Jetzt üben“ im Lexikon), ohne Einfluss auf Plan und Serie.
struct RoundView: View {
    @Environment(WortSpeicher.self) private var store
    @Environment(CoreServices.self) private var core
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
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
    @State private var serie = 0
    @State private var danachFaellig = 0

    var body: some View {
        VStack(spacing: 0) {
            kopf
            if fertig {
                abschluss
            } else if index < aufgaben.count {
                let aufgabe = aufgaben[index]
                let umfeld = kontext(aufgabe.ziel)
                Group {
                    switch aufgabe.art {
                    case .satz:
                        SatzAufgabe(aufgabe: aufgabe, onDone: weiter)
                    case .paare:
                        PaarAufgabe(aufgabe: aufgabe, onDone: weiter)
                    case .tippen:
                        TippAufgabe(aufgabe: aufgabe, szene: umfeld.szene, onDone: weiter)
                    case .sprechen:
                        SprechAufgabe(aufgabe: aufgabe, onDone: weiter, onSkip: ueberspringen)
                    case .bedeutung, .hoeren:
                        WahlAufgabe(aufgabe: aufgabe, bild: umfeld.bild, szene: umfeld.szene, onDone: weiter)
                    }
                }
                .id(aufgabe.id)
                .transition(.opacity)
            } else {
                Spacer()
                Text(T("round.empty")).schrift(.text).foregroundStyle(Stil.leise).padding(Stil.rand)
                Spacer()
            }
        }
        .wortGrund()
        .onAppear(perform: starten)
        .onDisappear { Aussprache.shared.stopp() }
    }

    /// Schließen, Zähler „5/14“ und Bandleiste mit einem Feld je Aufgabe (erledigt Tinte, offen Blau).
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
                Text(extraModus ? T("round.extra.counter", min(index + 1, aufgaben.count), aufgaben.count)
                     : T("round.counter", min(index + 1, aufgaben.count), aufgaben.count))
                    .schrift(.textStark)
                    .foregroundStyle(Stil.tinte)
                    .monospacedDigit()
                HStack(spacing: 3) {
                    ForEach(0..<aufgaben.count, id: \.self) { feld in
                        Capsule()
                            .fill(feld < index ? Stil.tinte : (feld == index ? Stil.akzent : Stil.linie))
                            .frame(height: 6)
                            .frame(maxWidth: .infinity)
                    }
                }
                .accessibilityHidden(true)
            } else {
                Spacer()
            }
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 6)
    }

    /// Abschluss: Ergebnis, was danach noch fällig ist, und der freiwillige Extra-Block für die Fehler.
    private var abschluss: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Etikett(einzelWort == nil ? T("round.done.label") : T("round.single.label"))
                Text(einzelWort == nil ? T("round.done.title") : T("round.single.title"))
                    .schrift(.kopf)
                    .foregroundStyle(Stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                if einzelWort == nil {
                    Text(T("round.done.score", richtig, bewertet.count)).schrift(.text).foregroundStyle(Stil.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(danachFaellig > 0 ? T("round.done.left", danachFaellig) : T("round.done.allDone"))
                        .schrift(.text)
                        .foregroundStyle(Stil.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 8) {
                        PraegeBand(text: serie == 1 ? T("today.streak.one") : T("today.streak", serie), farbe: Stil.rot)
                        Spacer(minLength: 0)
                    }
                    Text(T("round.done.plan")).schrift(.notiz).foregroundStyle(Stil.leise)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(T("round.single.note")).schrift(.notiz).foregroundStyle(Stil.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !fehler.isEmpty && !extraGemacht && einzelWort == nil {
                    VStack(alignment: .leading, spacing: 8) {
                        Etikett(T("round.extra.label"))
                        Text(T("round.extra.offer", fehler.count)).schrift(.textStark).foregroundStyle(Stil.tinte)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(fehler.map(\.display).joined(separator: " · "))
                            .schrift(.notiz)
                            .foregroundStyle(Stil.leise)
                            .fixedSize(horizontal: false, vertical: true)
                        Button(T("round.extra.start"), action: extraStarten).buttonStyle(WortRandTaste())
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .wortFlaeche()
                } else if extraGemacht {
                    Text(T("round.extra.done")).schrift(.notiz).foregroundStyle(Stil.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button(T("round.done.close"), action: onClose).buttonStyle(WortTaste())
                    .padding(.top, 6)
            }
            .padding(Stil.rand)
        }
    }

    /// Foto und Name der Szene, aus der das Wort stammt.
    private func kontext(_ word: WordCard) -> (bild: UIImage?, szene: String) {
        guard let scene = store.scene(containing: word.id) else { return (nil, "") }
        return (store.photo(for: scene), scene.displayTitle)
    }

    private func starten() {
        guard aufgaben.isEmpty else { return }
        let words = store.words(language: target).filter(\.wiederholbar)
        if let einzelWort {
            var rng = SystemRandomNumberGenerator()
            aufgaben = RundenPlan.einzel(einzelWort, vorrat: words, rng: &rng)
            return
        }
        aufgaben = RundenPlan.baue(words: words, alle: words, now: CoreClock.now,
                                   sprechen: Zuhoerer.moeglich(sprache: target),
                                   vorrang: Reise.vorrang(scenes: store.sceneList(language: target),
                                                          datum: Reise.datum(), now: CoreClock.now))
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
        let geuebt = aufgabe.art == .paare ? aufgabe.optionen : [aufgabe.ziel]
        // Einzel-Übung und Extra-Block zählen nicht für den Plan.
        if einzelWort == nil && !extraModus {
            for word in geuebt where !bewertet.contains(word.id) {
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
        let words = store.words(language: target)
        for stelle in aufgaben.indices where stelle > index && aufgaben[stelle].art == .sprechen {
            let alt = aufgaben[stelle]
            aufgaben[stelle] = RundenPlan.aufgabe(.hoeren, alt.ziel, vorrat: words, wiederholung: alt.istWiederholung, rng: &rng)
        }
        naechste()
    }

    private func naechste() {
        if index + 1 < aufgaben.count {
            withAnimation(.easeInOut(duration: Motion.select)) { index += 1 }
        } else {
            if extraModus {
                extraModus = false
                extraGemacht = true
            } else if einzelWort == nil {
                store.finishRound()
                serie = store.streak()
                danachFaellig = RundenPlan.faelligeZahl(store.words(language: target), now: CoreClock.now)
                core.notePositiveMoment()
            }
            Haptics.success()
            withAnimation(.easeInOut(duration: Motion.select)) { fertig = true }
        }
    }
}

// MARK: - Bausteine der Runde

/// Kopf einer Aufgabe: Etikett (z. B. „BILD → WORT · MEINE KÜCHE“) und die Frage in Staatliches.
struct AufgabenKopf: View {
    let etikett: String
    let frage: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Etikett(etikett)
            Text(frage)
                .schrift(.titel)
                .foregroundStyle(Stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Fußzeile jeder Aufgabe: „Daneben? Kein Abzug – die Karte kommt morgen wieder.“
struct KeinAbzug: View {
    var body: some View {
        Text(T("round.nopenalty"))
            .schrift(.notiz)
            .foregroundStyle(Stil.leise)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
    }
}

/// Rückmeldung unter einer Aufgabe mit „Weiter“.
struct Rueckmeldung: View {
    let korrekt: Bool
    let loesung: String
    let onWeiter: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                PraegeBand(text: korrekt ? T("round.right") : T("round.wrong"), farbe: korrekt ? Stil.richtig : Stil.rot)
                Spacer(minLength: 0)
            }
            if !korrekt {
                Text(T("round.solution", loesung)).schrift(.textStark).foregroundStyle(Stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("round.again")).schrift(.notiz).foregroundStyle(Stil.leise)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(T("round.next"), action: onWeiter).buttonStyle(WortTaste())
        }
        .padding(Stil.rand)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Stil.karte.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Stil.linie).frame(height: Stil.strich) }
    }
}

/// Antwort-Streifen: Artikel in eigener Spalte, Wort groß, Lautsprecher rechts. Gewählt: blau.
struct AntwortStreifen: View {
    let word: WordCard
    let gewaehlt: Bool
    /// Nach dem Prüfen: richtig (grün), falsch gewählt (Graphit, ohne Strafrot), sonst neutral.
    /// Vor dem Prüfen zeigt die Wahl nur Rahmen und zarte Tönung (Blindprüfung 18.12.: gefüllte Akzentfläche wirkte wie „falsch“).
    let ergebnis: Bool?
    let action: () -> Void

    private var flaeche: Color {
        if let ergebnis { return ergebnis ? Stil.richtig : Stil.rot }
        return gewaehlt ? Stil.hauch : Stil.karte
    }

    private var textFarbe: Color {
        ergebnis != nil ? Stil.aufAkzent : Stil.tinte
    }

    var body: some View {
        HStack(spacing: 0) {
            Button(action: action) {
                HStack(spacing: 0) {
                    Text(word.article.isEmpty ? "–" : word.article)
                        .schrift(.textStark)
                        .foregroundStyle(textFarbe)
                        .padding(.horizontal, 6)
                        .frame(minWidth: 56)
                        .frame(maxHeight: .infinity)
                        .overlay(alignment: .trailing) {
                            Rectangle().fill(Stil.linie).frame(width: Stil.strich)
                        }
                    Text(word.lemma)
                        .schrift(.wort)
                        .foregroundStyle(textFarbe)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(word.display)
            .accessibilityAddTraits(gewaehlt ? .isSelected : [])
            Button {
                Aussprache.shared.sprich(word.display, sprache: word.language)
            } label: {
                Image(systemName: "speaker.wave.2")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(textFarbe)
                    .frame(width: 48, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("word.speak.a11y", word.display))
        }
        .frame(minHeight: Stil.kachelHoehe)
        .background(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous).fill(flaeche))
        .overlay(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous).stroke(gewaehlt && ergebnis == nil ? Stil.akzent : Stil.linie, lineWidth: gewaehlt && ergebnis == nil ? 2 : Stil.strich))
    }
}

/// Bild/Bedeutung → Wort oder Hören → Wort: drei bis vier Antwort-Streifen, wählen, dann „Prüfen“.
struct WahlAufgabe: View {
    let aufgabe: Uebung
    let bild: UIImage?
    let szene: String
    let onDone: (Bool) -> Void
    @State private var gewaehlt: UUID?
    @State private var geprueft = false

    private var hoeren: Bool { aufgabe.art == .hoeren }
    /// Mit eigenem Foto und bekannter Lage: „Wie heißt das?“ am markierten Ding.
    private var mitBild: Bool { !hoeren && bild != nil && aufgabe.ziel.lage != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 0) {
                        if mitBild, let bild {
                            FotoMarke(bild: bild, lage: aufgabe.ziel.lage)
                                .background(Stil.fotoGrund)
                                .overlay(alignment: .bottom) { Rectangle().fill(Stil.linie).frame(height: Stil.strich) }
                        }
                        VStack(alignment: .leading, spacing: 10) {
                            AufgabenKopf(etikett: etikett, frage: frage)
                            if hoeren {
                                HStack(spacing: Stil.abstand) {
                                    Button { sprich(langsam: false) } label: {
                                        Label(T("round.listen.play"), systemImage: "speaker.wave.2")
                                    }
                                    .buttonStyle(WortTaste())
                                    Button { sprich(langsam: true) } label: {
                                        Label(T("round.listen.slow"), systemImage: "tortoise")
                                    }
                                    .buttonStyle(WortRandTaste())
                                }
                            } else if !mitBild {
                                PraegeBand(text: aufgabe.ziel.translation, rolle: .bandZahl)
                            }
                            if aufgabe.istWiederholung {
                                Text(T("round.repeat")).schrift(.notizStark).foregroundStyle(Stil.signal)
                            }
                        }
                        .padding(14)
                    }
                    .wortBlock()
                    VStack(spacing: 8) {
                        ForEach(aufgabe.optionen) { option in
                            AntwortStreifen(word: option, gewaehlt: gewaehlt == option.id && !geprueft, ergebnis: ergebnis(option)) {
                                guard !geprueft else { return }
                                Haptics.tick()
                                gewaehlt = option.id
                            }
                        }
                    }
                }
                .padding(.horizontal, Stil.rand)
                .padding(.top, 4)
            }
            if geprueft, let gewaehlt {
                Rueckmeldung(korrekt: gewaehlt == aufgabe.ziel.id, loesung: aufgabe.ziel.display) {
                    onDone(gewaehlt == aufgabe.ziel.id)
                }
            } else {
                VStack(spacing: 8) {
                    Button(T("round.check")) { pruefe() }
                        .buttonStyle(WortTaste(aktiv: gewaehlt != nil))
                        .disabled(gewaehlt == nil)
                    KeinAbzug()
                }
                .padding(Stil.rand)
            }
        }
        .onAppear { if hoeren { sprich(langsam: false) } }
    }

    private var etikett: String {
        let art = hoeren ? T("round.kind.listen") : (mitBild ? T("round.kind.picture") : T("round.kind.meaning"))
        return szene.isEmpty ? art : art + " · " + szene
    }

    private var frage: String {
        if hoeren { return T("round.listen.prompt") }
        return T("round.meaning.question", Lernsprache.name(aufgabe.ziel.language))
    }

    private func ergebnis(_ option: WordCard) -> Bool? {
        guard geprueft else { return nil }
        if option.id == aufgabe.ziel.id { return true }
        if option.id == gewaehlt { return false }
        return nil
    }

    private func sprich(langsam: Bool) {
        Aussprache.shared.sprich(aufgabe.ziel.display, sprache: aufgabe.ziel.language, langsam: langsam)
    }

    private func pruefe() {
        guard let gewaehlt else { return }
        geprueft = true
        if gewaehlt == aufgabe.ziel.id { Haptics.success() } else { Haptics.warning() }
        // Nach der Antwort das richtige Wort einmal hören.
        Aussprache.shared.sprich(aufgabe.ziel.display, sprache: aufgabe.ziel.language)
    }
}

/// Bedeutung sehen → Wort selbst tippen (mit oder ohne Artikel; Akzente und Groß/Klein sind egal).
struct TippAufgabe: View {
    let aufgabe: Uebung
    let szene: String
    let onDone: (Bool) -> Void
    @State private var eingabe = ""
    @State private var geprueft = false
    @FocusState private var fokus: Bool

    private var korrekt: Bool { Eingabe.stimmt(eingabe, aufgabe.ziel) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 10) {
                        AufgabenKopf(etikett: szene.isEmpty ? T("round.kind.type") : T("round.kind.type") + " · " + szene,
                                     frage: T("round.type.question", Lernsprache.name(aufgabe.ziel.language)))
                        PraegeBand(text: aufgabe.ziel.translation, rolle: .bandZahl)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .wortBlock()
                    TextField(T("round.type.placeholder"), text: $eingabe)
                        .schrift(.wort)
                        .foregroundStyle(Stil.tinte)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        .submitLabel(.done)
                        .focused($fokus)
                        .disabled(geprueft)
                        .onSubmit { if !eingabe.isEmpty && !geprueft { pruefe() } }
                        .padding(.horizontal, 14)
                        .frame(minHeight: Stil.kachelHoehe)
                        .wortFlaeche()
                    Text(T("round.type.hint")).schrift(.notiz).foregroundStyle(Stil.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Stil.rand)
                .padding(.top, 4)
            }
            if geprueft {
                Rueckmeldung(korrekt: korrekt, loesung: aufgabe.ziel.display) { onDone(korrekt) }
            } else {
                VStack(spacing: 8) {
                    Button(T("round.check")) { pruefe() }
                        .buttonStyle(WortTaste(aktiv: !eingabe.trimmingCharacters(in: .whitespaces).isEmpty))
                        .disabled(eingabe.trimmingCharacters(in: .whitespaces).isEmpty)
                    KeinAbzug()
                }
                .padding(Stil.rand)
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

/// Nachsprechen: Wort sehen und hören, dann sagen. Erkennung nur auf dem iPhone; ohne Erlaubnis oder Erkennung
/// lässt sich die Aufgabe ohne Wertung überspringen.
struct SprechAufgabe: View {
    let aufgabe: Uebung
    let onDone: (Bool) -> Void
    let onSkip: () -> Void
    @StateObject private var ohr = Zuhoerer()
    @State private var geprueft = false

    private var korrekt: Bool { Eingabe.gesagt(ohr.erkannt, aufgabe.ziel) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 10) {
                        AufgabenKopf(etikett: T("round.kind.speak"), frage: T("round.speak.question"))
                        PraegeBand(text: aufgabe.ziel.display, rolle: .bandZahl)
                        Text(aufgabe.ziel.translation).schrift(.text).foregroundStyle(Stil.leise)
                        Button {
                            Aussprache.shared.sprich(aufgabe.ziel.display, sprache: aufgabe.ziel.language, langsam: true)
                        } label: {
                            Label(T("round.listen.play"), systemImage: "speaker.wave.2")
                        }
                        .buttonStyle(WortRandTaste())
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .wortBlock()
                    zustand
                }
                .padding(.horizontal, Stil.rand)
                .padding(.top, 4)
            }
            if geprueft {
                Rueckmeldung(korrekt: korrekt, loesung: aufgabe.ziel.display) { onDone(korrekt) }
            } else {
                VStack(spacing: 8) {
                    switch ohr.lage {
                    case .keinZugriff, .nichtDa:
                        Button(T("round.speak.skip")) { onSkip() }.buttonStyle(WortTaste())
                    case .hoert:
                        Button(T("round.speak.stop")) { ohr.stopp() }.buttonStyle(WortTaste())
                    case .bereit:
                        if ohr.erkannt.isEmpty {
                            Button {
                                Aussprache.shared.stopp()
                                ohr.start(sprache: aufgabe.ziel.language)
                            } label: {
                                Label(T("round.speak.start"), systemImage: "mic")
                            }
                            .buttonStyle(WortTaste())
                        } else {
                            Button(T("round.check")) { pruefe() }.buttonStyle(WortTaste())
                        }
                    }
                    if ohr.lage == .bereit || ohr.lage == .hoert {
                        Button(T("round.speak.cant")) {
                            ohr.stopp()
                            onSkip()
                        }
                        .buttonStyle(WortLinkTaste())
                    }
                }
                .padding(Stil.rand)
            }
        }
        .onDisappear { ohr.stopp() }
    }

    @ViewBuilder
    private var zustand: some View {
        switch ohr.lage {
        case .keinZugriff:
            Text(T("round.speak.denied")).schrift(.text).foregroundStyle(Stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
        case .nichtDa:
            Text(T("round.speak.unavailable")).schrift(.text).foregroundStyle(Stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
        case .hoert, .bereit:
            VStack(alignment: .leading, spacing: 4) {
                Etikett(ohr.lage == .hoert ? T("round.speak.listening") : T("round.speak.heard"))
                Text(ohr.erkannt.isEmpty ? "…" : ohr.erkannt)
                    .schrift(.wort)
                    .foregroundStyle(Stil.tinte)
                    .frame(maxWidth: .infinity, minHeight: Stil.kachelHoehe, alignment: .leading)
                    .padding(.horizontal, 14)
                    .wortFlaeche()
                Text(T("round.speak.privacy")).schrift(.notiz).foregroundStyle(Stil.leise)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func pruefe() {
        geprueft = true
        if korrekt { Haptics.success() } else { Haptics.warning() }
    }
}

/// Satz aus Prägeband-Kacheln legen: Übersetzung oben, Kacheln antippen, „Prüfen“.
struct SatzAufgabe: View {
    let aufgabe: Uebung
    let onDone: (Bool) -> Void
    /// Indizes der gewählten Kacheln in Reihenfolge.
    @State private var gelegt: [Int] = []
    @State private var geprueft = false

    private var antwort: [String] { gelegt.map { aufgabe.kacheln[$0] } }
    private var korrekt: Bool { Satzkacheln.stimmt(antwort, aufgabe.loesung) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 10) {
                        AufgabenKopf(etikett: T("round.kind.sentence"), frage: T("round.sentence.prompt"))
                        Text(aufgabe.ziel.exampleTranslation.isEmpty ? aufgabe.ziel.translation : aufgabe.ziel.exampleTranslation)
                            .schrift(.textStark)
                            .foregroundStyle(Stil.tinte)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .wortBlock()
                    // Gelegte Kacheln (antippen nimmt sie zurück).
                    FlowLayout(spacing: 8) {
                        ForEach(Array(gelegt.enumerated()), id: \.offset) { position, kachel in
                            kachelKnopf(aufgabe.kacheln[kachel], gelegt: true, aktiv: !geprueft) {
                                gelegt.remove(at: position)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
                    .padding(Stil.abstand)
                    .overlay(alignment: .bottom) { Rectangle().fill(Stil.linie).frame(height: Stil.strich) }
                    // Übrige Kacheln.
                    FlowLayout(spacing: 8) {
                        ForEach(Array(aufgabe.kacheln.enumerated()), id: \.offset) { kachel, text in
                            if !gelegt.contains(kachel) {
                                kachelKnopf(text, gelegt: false, aktiv: !geprueft) { gelegt.append(kachel) }
                            }
                        }
                    }
                }
                .padding(.horizontal, Stil.rand)
                .padding(.top, 4)
            }
            if geprueft {
                Rueckmeldung(korrekt: korrekt, loesung: aufgabe.ziel.example) { onDone(korrekt) }
            } else {
                VStack(spacing: 8) {
                    Button(T("round.check")) {
                        geprueft = true
                        if korrekt { Haptics.success() } else { Haptics.warning() }
                        Aussprache.shared.sprich(aufgabe.ziel.example, sprache: aufgabe.ziel.language)
                    }
                    .buttonStyle(WortTaste(aktiv: gelegt.count == aufgabe.kacheln.count))
                    .disabled(gelegt.count != aufgabe.kacheln.count)
                    KeinAbzug()
                }
                .padding(Stil.rand)
            }
        }
    }

    private func kachelKnopf(_ text: String, gelegt: Bool, aktiv: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text)
                .schrift(.textStark)
                .foregroundStyle(gelegt ? Stil.aufKnopf : Stil.tinte)
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background(BandForm().fill(gelegt ? Stil.knopf : Stil.karte))
                .overlay(BandForm().stroke(Stil.linie, lineWidth: Stil.strich))
        }
        .buttonStyle(.plain)
        .disabled(!aktiv)
    }
}

/// Vier Paare zuordnen: links die Wörter, rechts die Übersetzungen. Ein Fehler kostet nichts, er wird nur gezählt.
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
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    AufgabenKopf(etikett: T("round.kind.pairs"), frage: T("round.pairs.prompt"))
                    HStack(alignment: .top, spacing: Stil.abstand) {
                        VStack(spacing: 8) {
                            ForEach(aufgabe.optionen) { word in
                                paarKnopf(word.display, id: word.id, gewaehlt: links == word.id) {
                                    links = word.id
                                    Aussprache.shared.sprich(word.display, sprache: word.language)
                                }
                            }
                        }
                        VStack(spacing: 8) {
                            ForEach(rechts) { word in
                                paarKnopf(word.translation, id: word.id, gewaehlt: falschesPaar == word.id, falsch: falschesPaar == word.id) {
                                    pruefe(word.id)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, Stil.rand)
                .padding(.top, 4)
            }
            if fertig {
                Rueckmeldung(korrekt: fehler == 0, loesung: aufgabe.optionen.map { "\($0.display) = \($0.translation)" }.joined(separator: ", ")) {
                    onDone(fehler == 0)
                }
            } else {
                KeinAbzug().padding(Stil.rand)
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
            Task {
                try? await Task.sleep(nanoseconds: 500_000_000)
                falschesPaar = nil
            }
        }
    }

    private func paarKnopf(_ text: String, id: UUID, gewaehlt: Bool, falsch: Bool = false, action: @escaping () -> Void) -> some View {
        let fertigesPaar = erledigt.contains(id)
        let flaeche: Color = fertigesPaar ? Stil.papier : (falsch ? Stil.rot : (gewaehlt ? Stil.hauch : Stil.karte))
        let textFarbe: Color = fertigesPaar ? Stil.leise : (falsch ? Stil.aufAkzent : Stil.tinte)
        return Button(action: action) {
            Text(text)
                .schrift(.textStark)
                .foregroundStyle(textFarbe)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity, minHeight: Stil.kachelHoehe, alignment: .leading)
                .wortFlaeche(flaeche, rand: fertigesPaar ? Stil.regel : (gewaehlt ? Stil.akzent : Stil.linie))
        }
        .buttonStyle(.plain)
        .disabled(fertigesPaar)
    }
}
