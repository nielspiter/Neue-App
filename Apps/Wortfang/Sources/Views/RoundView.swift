import SwiftUI
import PhotoCore

/// Tagesrunde: 10 bis 15 Aufgaben aus fälligen Wörtern. Ein Fehler holt das Wort am Ende der Runde noch einmal
/// (die Übung wird länger), nie eine Sperre. Schließen geht jederzeit; Beantwortetes ist schon gespeichert.
struct RoundView: View {
    @Environment(WortSpeicher.self) private var store
    @Environment(CoreServices.self) private var core
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    let onClose: () -> Void

    @State private var aufgaben: [Uebung] = []
    @State private var index = 0
    @State private var richtig = 0
    @State private var bewertet: Set<UUID> = []
    @State private var wiederholt: Set<UUID> = []
    @State private var fertig = false
    @State private var serie = 0

    var body: some View {
        VStack(spacing: 0) {
            kopf
            if fertig {
                abschluss
            } else if index < aufgaben.count {
                let aufgabe = aufgaben[index]
                Group {
                    switch aufgabe.art {
                    case .satz:
                        SatzAufgabe(aufgabe: aufgabe, onDone: weiter)
                    case .paare:
                        PaarAufgabe(aufgabe: aufgabe, onDone: weiter)
                    case .bedeutung, .hoeren:
                        WahlAufgabe(aufgabe: aufgabe, onDone: weiter)
                    }
                }
                .id(aufgabe.id)
                .transition(.opacity)
            } else {
                Spacer()
                Text(T("round.empty")).textRole(.body).foregroundStyle(Stil.leise).padding(Stil.rand)
                Spacer()
            }
        }
        .wortGrund()
        .onAppear(perform: starten)
        .onDisappear { Aussprache.shared.stopp() }
    }

    /// Schließen-Knopf und Zähler „3 / 12“ (Aufbau-Variante counter).
    private var kopf: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Stil.tinte)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("common.close"))
            Spacer()
            if !fertig && !aufgaben.isEmpty {
                Text(T("round.counter", min(index + 1, aufgaben.count), aufgaben.count))
                    .textRole(.bodyStrong)
                    .foregroundStyle(Stil.leise)
                    .monospacedDigit()
            }
            Spacer()
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, 8)
    }

    private var abschluss: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.section) {
            Spacer()
            Text(T("round.done.title")).textRole(.title).foregroundStyle(Stil.tinte)
            Text(T("round.done.score", richtig, bewertet.count)).textRole(.body).foregroundStyle(Stil.tinte)
            Text(serie == 1 ? T("today.streak.one") : T("today.streak", serie))
                .textRole(.bodyStrong)
                .foregroundStyle(Stil.signal)
            Text(T("round.done.plan")).textRole(.note).foregroundStyle(Stil.leise)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
            Button(T("round.done.close"), action: onClose).buttonStyle(WortTaste())
        }
        .padding(Stil.rand)
    }

    private func starten() {
        guard aufgaben.isEmpty else { return }
        let words = store.words(language: target)
        aufgaben = RundenPlan.baue(words: words, alle: words, now: CoreClock.now)
    }

    /// Antwort übernehmen und zur nächsten Aufgabe. Nur die erste Antwort je Wort zählt für den Plan.
    private func weiter(_ korrekt: Bool) {
        guard index < aufgaben.count else { return }
        let aufgabe = aufgaben[index]
        let geuebt = aufgabe.art == .paare ? aufgabe.optionen : [aufgabe.ziel]
        for word in geuebt where !bewertet.contains(word.id) {
            bewertet.insert(word.id)
            if korrekt { richtig += 1 }
            store.answer(word.id, correct: korrekt)
        }
        // Fehler: das Wort kommt am Ende noch einmal (einmal je Wort), als Wahl-Aufgabe.
        if !korrekt && aufgabe.art != .paare && !wiederholt.contains(aufgabe.ziel.id) {
            wiederholt.insert(aufgabe.ziel.id)
            var rng = SystemRandomNumberGenerator()
            let words = store.words(language: target)
            aufgaben.append(RundenPlan.aufgabe(.bedeutung, aufgabe.ziel, vorrat: words, wiederholung: true, rng: &rng))
        }
        if index + 1 < aufgaben.count {
            withAnimation(.easeInOut(duration: Motion.select)) { index += 1 }
        } else {
            store.finishRound()
            serie = store.streak()
            core.notePositiveMoment()
            Haptics.success()
            withAnimation(.easeInOut(duration: Motion.select)) { fertig = true }
        }
    }
}

/// Rückmeldung unter einer Aufgabe mit „Weiter“.
struct Rueckmeldung: View {
    let korrekt: Bool
    let loesung: String
    let onWeiter: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(korrekt ? T("round.right") : T("round.wrong"),
                  systemImage: korrekt ? "checkmark.circle.fill" : "arrow.uturn.backward.circle")
                .textRole(.bodyStrong)
                .foregroundStyle(korrekt ? Stil.richtig : Stil.falsch)
            if !korrekt {
                Text(T("round.solution", loesung)).textRole(.body).foregroundStyle(Stil.tinte)
                Text(T("round.again")).textRole(.note).foregroundStyle(Stil.leise)
            }
            Button(T("round.next"), action: onWeiter).buttonStyle(WortTaste())
        }
        .padding(Stil.rand)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Stil.karte.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Stil.linie).frame(height: 1) }
    }
}

/// Bedeutung → Wort oder Hören → Wort: vier Kacheln, eine richtig.
struct WahlAufgabe: View {
    let aufgabe: Uebung
    let onDone: (Bool) -> Void
    @State private var gewaehlt: UUID?

    private var hoeren: Bool { aufgabe.art == .hoeren }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    Text(hoeren ? T("round.listen.prompt") : T("round.meaning.prompt"))
                        .textRole(.note)
                        .foregroundStyle(Stil.leise)
                    if hoeren {
                        HStack(spacing: Stil.abstand) {
                            Button { sprich(langsam: false) } label: {
                                Label(T("round.listen.play"), systemImage: "speaker.wave.2.fill")
                            }
                            .buttonStyle(WortTaste())
                            Button { sprich(langsam: true) } label: {
                                Label(T("round.listen.slow"), systemImage: "tortoise")
                            }
                            .buttonStyle(WortRandTaste())
                        }
                    } else {
                        Text(aufgabe.ziel.translation)
                            .textRole(.title)
                            .foregroundStyle(Stil.tinte)
                            .fixedSize(horizontal: false, vertical: true)
                        if aufgabe.istWiederholung {
                            Text(T("round.repeat")).textRole(.note).foregroundStyle(Stil.signal)
                        }
                    }
                    VStack(spacing: 8) {
                        ForEach(aufgabe.optionen) { option in
                            Button { waehle(option) } label: {
                                Text(option.display)
                                    .textRole(.body)
                                    .foregroundStyle(Stil.tinte)
                                    .frame(maxWidth: .infinity, minHeight: Stil.kachelHoehe, alignment: .leading)
                                    .padding(.horizontal, Stil.rand)
                                    .wortFlaeche(farbe(option))
                            }
                            .buttonStyle(.plain)
                            .disabled(gewaehlt != nil)
                        }
                    }
                }
                .padding(Stil.rand)
            }
            if let gewaehlt {
                Rueckmeldung(korrekt: gewaehlt == aufgabe.ziel.id, loesung: aufgabe.ziel.display) {
                    onDone(gewaehlt == aufgabe.ziel.id)
                }
            }
        }
        .onAppear { if hoeren { sprich(langsam: false) } }
    }

    private func sprich(langsam: Bool) {
        Aussprache.shared.sprich(aufgabe.ziel.display, sprache: aufgabe.ziel.language, langsam: langsam)
    }

    private func waehle(_ option: WordCard) {
        gewaehlt = option.id
        if option.id == aufgabe.ziel.id { Haptics.success() } else { Haptics.warning() }
        // Nach der Antwort das richtige Wort einmal hören.
        Aussprache.shared.sprich(aufgabe.ziel.display, sprache: aufgabe.ziel.language)
    }

    private func farbe(_ option: WordCard) -> Color {
        guard let gewaehlt else { return Stil.karte }
        if option.id == aufgabe.ziel.id { return Stil.richtig.opacity(0.18) }
        if option.id == gewaehlt { return Stil.falsch.opacity(0.15) }
        return Stil.karte
    }
}

/// Satz aus Kacheln legen: Übersetzung oben, Kacheln antippen, „Prüfen“.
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
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    Text(T("round.sentence.prompt")).textRole(.note).foregroundStyle(Stil.leise)
                    Text(aufgabe.ziel.exampleTranslation.isEmpty ? aufgabe.ziel.translation : aufgabe.ziel.exampleTranslation)
                        .textRole(.bodyStrong)
                        .foregroundStyle(Stil.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                    // Gelegte Kacheln (antippen nimmt sie zurück).
                    FlowLayout(spacing: 8) {
                        ForEach(Array(gelegt.enumerated()), id: \.offset) { position, kachel in
                            kachelKnopf(aufgabe.kacheln[kachel], aktiv: !geprueft) {
                                gelegt.remove(at: position)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
                    .padding(Stil.abstand)
                    .overlay(alignment: .bottom) { Rectangle().fill(Stil.linie).frame(height: 1) }
                    // Übrige Kacheln.
                    FlowLayout(spacing: 8) {
                        ForEach(Array(aufgabe.kacheln.enumerated()), id: \.offset) { kachel, text in
                            if !gelegt.contains(kachel) {
                                kachelKnopf(text, aktiv: !geprueft) { gelegt.append(kachel) }
                            }
                        }
                    }
                    if !geprueft {
                        Button(T("round.check")) {
                            geprueft = true
                            if korrekt { Haptics.success() } else { Haptics.warning() }
                            Aussprache.shared.sprich(aufgabe.ziel.example, sprache: aufgabe.ziel.language)
                        }
                        .buttonStyle(WortTaste(aktiv: gelegt.count == aufgabe.kacheln.count))
                        .disabled(gelegt.count != aufgabe.kacheln.count)
                    }
                }
                .padding(Stil.rand)
            }
            if geprueft {
                Rueckmeldung(korrekt: korrekt, loesung: aufgabe.ziel.example) { onDone(korrekt) }
            }
        }
    }

    private func kachelKnopf(_ text: String, aktiv: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text)
                .textRole(.body)
                .foregroundStyle(Stil.tinte)
                .padding(.horizontal, 12)
                .frame(minHeight: 44)
                .wortFlaeche()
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
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    Text(T("round.pairs.prompt")).textRole(.note).foregroundStyle(Stil.leise)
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
                                paarKnopf(word.translation, id: word.id, gewaehlt: falschesPaar == word.id) {
                                    pruefe(word.id)
                                }
                            }
                        }
                    }
                }
                .padding(Stil.rand)
            }
            if fertig {
                Rueckmeldung(korrekt: fehler == 0, loesung: aufgabe.optionen.map { "\($0.display) = \($0.translation)" }.joined(separator: ", ")) {
                    onDone(fehler == 0)
                }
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

    private func paarKnopf(_ text: String, id: UUID, gewaehlt: Bool, action: @escaping () -> Void) -> some View {
        let fertigesPaar = erledigt.contains(id)
        return Button(action: action) {
            Text(text)
                .textRole(.body)
                .foregroundStyle(fertigesPaar ? Stil.leise : Stil.tinte)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity, minHeight: Stil.kachelHoehe, alignment: .leading)
                .wortFlaeche(fertigesPaar ? Stil.papier : (gewaehlt ? Stil.hauch : Stil.karte))
        }
        .buttonStyle(.plain)
        .disabled(fertigesPaar)
    }
}
