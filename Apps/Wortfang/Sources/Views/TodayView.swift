import SwiftUI
import PhotoCore

/// „Heute“: ein Satz („8 Wörter fehlen heute.“, neu „Heute 8 Wörter üben.“), das Foto mit den leeren roten Schildern, die Fotos dieser Runde und ein Knopf.
/// Serie, Merkstufen und Reise stehen unter „Ich“.
struct TodayView: View {
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @AppStorage(AppRecipe.minutesKey) private var minuten = 10
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    /// Gewähltes Foto; ohne Wahl das erste, in dem heute etwas fehlt.
    @State private var gewaehlt: UUID?
    /// Neue Gestaltung: gewählter Ort der Runde; `nil` = „Alle“.
    @State private var ort: UUID?
    /// `true`: freiwillige Runde, wenn heute schon alles geschafft ist. Dazu die Wörter des gewählten Orts; leer = die ganze Runde.
    let onRound: (Bool, [UUID]) -> Void
    let onCatch: () -> Void
    let onOpenScene: (SceneEntry) -> Void

    private var gross: Bool { schriftgroesse.isAccessibilitySize }

    private var istNeu: Bool { LookVariant.shown(lookRaw) == .bold }

    var body: some View {
        if istNeu { neu } else { bisher }
    }

    /// Neue Gestaltung: ein Foto bis unter die Uhr, eine Frage am Ding, darunter die weiße Fläche mit Satz, Orten und Knopf (`HeuteFragen`).
    private var neu: some View {
        let probe = HeuteProbe.lies(store.sceneList(language: target), store.stand(language: target, minuten: minuten))
        let stand: Tagesstand = probe.stand
        let geschafft: [GeuebtesFoto] = stand.genug && stand.fertig ? GeuebtesFoto.heute(probe.szenen, tag: store.tag) : []
        // Auswahl und Knopf gehören zusammen: „Alle“ übt die ganze Runde, ein gewählter Ort nur seine Wörter.
        let orte: [HeuteOrt] = HeuteAuswahl.orte(stand.runde, in: probe.szenen)
        let mehrere: Bool = orte.count > 1
        let teil: [UUID] = HeuteAuswahl.teil(orte, ort: ort)
        return GeometryReader { geo in
            HeuteFragen(titel: neuerSatz(stand), neben: nebensatz(stand), szenen: probe.szenen, runde: stand.runde, geschafft: geschafft,
                        vorgabe: probe.vorgabe, ort: $ort, platz: geo.size, uhr: geo.safeAreaInsets.top, onRound: { onRound(false, teil) },
                        onCatch: onCatch, onOpenScene: onOpenScene) {
                knopf(stand, alle: mehrere, teil: teil)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if gross { knopf(stand, alle: mehrere, teil: teil).festerFuss() }
        }
        .wortGrund()
        .onAppear { if ort == nil { ort = probe.ort } }
        // Ort fertig geübt oder ein neuer Tag: Es gilt wieder „Alle“.
        .onChange(of: orte.map(\.id)) { _, neue in
            if let ort, !neue.contains(ort) { self.ort = nil }
        }
        .onChange(of: store.tag) { _, _ in ort = nil }
    }

    /// Sagt, was zu tun ist. „Üben“ statt „wiederholen“: Eine Runde bringt auch ganz neue Wörter.
    private func neuerSatz(_ stand: Tagesstand) -> String {
        if !stand.genug { return T("today.few") }
        return stand.fertig ? T("today.enough") : TN("today.practice", stand.zahl)
    }

    /// Was unter dem Satz der neuen Gestaltung steht: die Dauer, der Ausblick oder was zu tun ist.
    private func nebensatz(_ stand: Tagesstand) -> String {
        if !stand.genug { return T("round.empty") }
        return stand.fertig ? neuerAusblick(stand) : rundenText(stand)
    }

    /// Nach getaner Arbeit genügt ein Satz mit einer Zahl: was morgen kommt, sonst was die Woche bringt.
    private func neuerAusblick(_ stand: Tagesstand) -> String {
        if stand.morgen > 0 { return TN("today.practice.tomorrow", stand.morgen) }
        return stand.woche > 0 ? TN("today.week", stand.woche) : ""
    }

    private var bisher: some View {
        let szenen = store.sceneList(language: target)
        let stand = store.stand(language: target, minuten: minuten)
        let runde = szenen.filter { stand.fehlen(in: $0) > 0 }
        let vorn = szenen.first { $0.id == gewaehlt } ?? vorgabe(runde) ?? runde.first ?? szenen.first
        let bild = vorn.flatMap { store.bild(for: $0) }
        // Zwei Querformate (erster Tag): Unter dem ganzen Foto bliebe viel leer, darum steht das andere Foto der Runde groß darunter.
        let karten = !gross && !stand.fertig && stand.genug && runde.count == 2
            && runde.allSatisfy { Bildfeld.hoechsteHoehe(store.bild(for: $0), breite: 390).isFinite }
        // Heute geübt und fertig: Dann zeigt die Seite alle Fotos des Tages statt eines einzelnen.
        let geschafft: [GeuebtesFoto] = stand.genug && stand.fertig ? GeuebtesFoto.heute(szenen, tag: store.tag) : []
        return GeometryReader { geo in
            if !geschafft.isEmpty {
                fertigeSeite(geschafft, stand: stand, platz: geo.size)
            } else {
                // Querformate stehen ganz da, statt links und rechts angeschnitten zu werden.
                let hoechstens = Bildfeld.hoechsteHoehe(bild, breite: geo.size.width)
                // Größte Schrift: kleineres Foto, damit Name und Zahl darunter ganz über dem festen Knopf stehen.
                let mindestens: CGFloat = karten ? hoechstens : (gross ? 220 : 260)
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        kopf(stand)
                        if let vorn {
                            foto(vorn, stand: stand)
                                .frame(minHeight: min(mindestens, hoechstens),
                                       maxHeight: min(gross ? 220 : .infinity, hoechstens))
                        }
                        if gross {
                            // Ohne eigenen Namen läse sich die erste Zeile der Liste („Im Park, 3 fehlen“) als Unterschrift des Gartens.
                            if let vorn {
                                zeile(vorn, aktiv: true, stand: stand)
                                    .accessibilityElement(children: .combine)
                                    .padding(.horizontal, Stil.rand)
                                    .padding(.top, 10)
                            }
                            zeilen(runde, vorn: vorn, stand: stand).padding(.horizontal, Stil.rand).padding(.top, 10)
                            ruhe(stand).padding(.horizontal, Stil.rand)
                        } else {
                            if stand.fertig || !stand.genug {
                                ruhe(stand).padding(.horizontal, Stil.rand).padding(.top, 16)
                            } else if karten {
                                if let vorn { unterschrift(vorn, stark: true, stand: stand).padding(.horizontal, Stil.rand).padding(.top, 8) }
                                fotoKarten(runde.filter { $0.id != vorn?.id }, stand: stand).padding(.horizontal, Stil.rand).padding(.top, 24)
                            } else {
                                streifen(runde, vorn: vorn, stand: stand).padding(.top, 12)
                            }
                            if !karten, vorn == nil || hoechstens.isFinite { Spacer(minLength: 0) }
                            // Das Foto nimmt, was Titel, Streifen und Knopf übrig lassen.
                            knopf(stand).padding(.horizontal, Stil.rand).padding(.top, 24).padding(.bottom, 20)
                        }
                    }
                    .padding(.bottom, gross ? 20 : 0)
                    .frame(minHeight: geo.size.height, alignment: .top)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            // Größte Schrift: Der Knopf steht fest über der Leiste und ist nie angeschnitten.
            if gross { knopf(stand).festerFuss() }
        }
        .wortGrund()
        .unterUhr()
    }

    // MARK: Für heute geschafft

    /// Titel, was morgen kommt, alle Fotos der heutigen Runden und der Knopf für eine freiwillige.
    private func fertigeSeite(_ fotos: [GeuebtesFoto], stand: Tagesstand, platz: CGSize) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("today.enough"))
                        .schrift(.kopf)
                        .foregroundStyle(Stil.tinte)
                        .accessibilityAddTraits(.isHeader)
                    let danach: String = ausblick(stand)
                    if !danach.isEmpty { Text(danach).schrift(.notiz).foregroundStyle(Stil.leise) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Stil.rand)
                .padding(.top, 5)
                .padding(.bottom, 14)
                GeschaffteFotos(fotos: fotos, seite: platz.height, breite: platz.width, onOpenScene: onOpenScene)
                    // Kein `Spacer` darunter: Er nähme den Fotos die Hälfte des Platzes.
                    .frame(maxHeight: .infinity, alignment: .top)
                if !gross {
                    knopf(stand).padding(.horizontal, Stil.rand).padding(.top, 16).padding(.bottom, 20)
                }
            }
            .padding(.bottom, gross ? 20 : 0)
            .frame(minHeight: platz.height, alignment: .top)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    /// „Morgen fehlen 8.“ „In den nächsten 7 Tagen sind 25 Wörter dran.“
    private func ausblick(_ stand: Tagesstand) -> String {
        var saetze: [String] = []
        if stand.warten > 0 { saetze.append(TN("today.waiting", stand.warten)) }
        if stand.morgen > 0 { saetze.append(TN("today.tomorrow", stand.morgen)) }
        if stand.woche > stand.morgen { saetze.append(TN("today.week", stand.woche)) }
        return saetze.joined(separator: " ")
    }

    /// Nur Bildschirmfotos: `-shotFoto 1` zeigt das zweite Foto der Runde.
    private func vorgabe(_ runde: [SceneEntry]) -> SceneEntry? {
        #if DEBUG
        let stelle = UserDefaults.standard.integer(forKey: "shotFoto")
        if stelle > 0, runde.indices.contains(stelle) { return runde[stelle] }
        #endif
        return nil
    }

    // MARK: Satz

    private func kopf(_ stand: Tagesstand) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(satz(stand))
                .schrift(.kopf)
                .foregroundStyle(Stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if stand.genug, !stand.fertig {
                Text(rundenText(stand)).schrift(.notiz).foregroundStyle(Stil.leise)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, Stil.rand)
        .padding(.top, 5)
        .padding(.bottom, 14)
    }

    /// „Runde 1 von 2 · etwa 5 Minuten“
    private func rundenText(_ stand: Tagesstand) -> String {
        let dauer = TN("today.round.minutes", istNeu ? Tagesziel.minuten(woerter: stand.zahl) : Tagesziel.dauer(woerter: stand.zahl))
        return stand.ziel > 1 ? T("today.round.of", stand.gemacht + 1, stand.ziel) + " · " + dauer : dauer
    }

    private func satz(_ stand: Tagesstand) -> String {
        if !stand.genug { return T("today.few") }
        if !stand.fertig { return TN("today.missing", stand.zahl) }
        return stand.warten > 0 ? T("today.enough") : T("today.none")
    }

    // MARK: Foto

    private func foto(_ szene: SceneEntry, stand: Tagesstand) -> some View {
        let fehlen = stand.fehlen(in: szene)
        // Höchstens drei Lücken tragen ein rotes Schild, die übrigen einen roten Punkt an ihrem Ding; bekannte Wörter stehen weiß daneben.
        // Größte Schrift: nur die Lücken, sonst bliebe vom Foto nichts übrig.
        let gezeigte = szene.words.filter { !gross || stand.fehlt.contains($0.id) }
        let nachbarn = szene.nachbarn(ohne: Set(gezeigte.map(\.id)))
        let teile = Schild.begrenzt(Schild.aus(gezeigte) { stand.fehlt.contains($0.id) ? .leer : .wort })
        // Fehlende Wörter ohne Ding im Foto („morgen“) oder außerhalb des Ausschnitts zählt „+1 außerhalb“ mit: Bild und Zahl passen zusammen.
        let ohneDing = szene.words.filter { stand.fehlt.contains($0.id) && $0.lage == nil }.count
        let zahl = fehlen > 0 ? TN("scene.missing", fehlen) : TN("scene.words", szene.words.count)
        return SzenenFoto(bild: store.bild(for: szene), schilder: teile, ausschnitt: .alle,
                          schrift: Schildschrift.groesse(schriftgroesse), punkt: 12, frei: szene.freieStellen, nachbarn: nachbarn, aussen: .fehlende,
                          ohneDing: ohneDing, ansage: szene.displayTitle + ", " + zahl,
                          onTipp: { tippe($0, szene: szene, stand: stand) })
        .onTapGesture { onOpenScene(szene) }
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onOpenScene(szene) }
    }

    /// Leeres Schild: Runde. Wort: anhören.
    private func tippe(_ id: UUID, szene: SceneEntry, stand: Tagesstand) {
        if stand.fehlt.contains(id) {
            onRound(false, [])
            return
        }
        guard let word = szene.words.first(where: { $0.id == id }) else { return }
        Aussprache.shared.sprich(word.display, sprache: word.language)
    }

    // MARK: Fotos der Runde

    /// Ein Foto je Teil der Runde: zusammen ergeben sie die Zahl im Satz.
    @ViewBuilder
    private func streifen(_ runde: [SceneEntry], vorn: SceneEntry?, stand: Tagesstand) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                ForEach(runde) { szene in
                    if szene.id != runde.first?.id { Spacer(minLength: 8) }
                    reiter(szene, aktiv: szene.id == vorn?.id, stand: stand).fixedSize()
                }
                if runde.count < 3 { Spacer(minLength: 0) }
            }
            .padding(.horizontal, Stil.rand)
            // Etwas enger, dann unter dem kleinen Foto: Bis zu drei Namen („Im Supermarkt“) stehen immer ganz da.
            HStack(spacing: 0) {
                ForEach(runde) { szene in
                    if szene.id != runde.first?.id { Spacer(minLength: 6) }
                    reiter(szene, aktiv: szene.id == vorn?.id, stand: stand, seite: 34).fixedSize()
                }
            }
            .padding(.horizontal, Stil.rand)
            if runde.count <= 3 {
                HStack(alignment: .top, spacing: 8) {
                    ForEach(runde) { szene in
                        reiter(szene, aktiv: szene.id == vorn?.id, stand: stand, gestapelt: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(.horizontal, Stil.rand)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 18) {
                        ForEach(runde) { szene in reiter(szene, aktiv: szene.id == vorn?.id, stand: stand).fixedSize() }
                    }
                    .padding(.horizontal, Stil.rand)
                }
            }
        }
    }

    /// Die übrigen Fotos der Runde (meist eines), so hoch wie der Platz bis zum Knopf. Das Foto oben steht hier nicht noch einmal.
    private func fotoKarten(_ andere: [SceneEntry], stand: Tagesstand) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ForEach(andere) { szene in fotoKarte(szene, stand: stand) }
        }
    }

    private func fotoKarte(_ szene: SceneEntry, stand: Tagesstand) -> some View {
        let form = RoundedRectangle(cornerRadius: Stil.radiusFoto, style: .continuous)
        let luecken = Schild.aus(szene.words.filter { stand.fehlt.contains($0.id) }) { _ in .luecke }
        return Button { waehle(szene) } label: {
            VStack(alignment: .leading, spacing: 8) {
                // Bis zum unteren Rand des Fotos: Was am Boden steht (der blaue Koffer), ist ganz zu sehen.
                // Je Lücke ein roter Punkt, damit „2 fehlen“ auch im Foto steht.
                SzenenFoto(bild: store.bild(for: szene), schilder: luecken, ausschnitt: .mitte(CGPoint(x: 0.5, y: 1), zoom: 1), punkt: 12,
                           nurPunkte: true, aussen: .fehlende, ohneDing: stand.fehlen(in: szene) - luecken.count)
                    .frame(minHeight: 96, maxHeight: .infinity)
                    .clipShape(form)
                unterschrift(szene, stark: false, stand: stand)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    /// Name des Fotos und wie viele Wörter darin fehlen, in einer Zeile.
    private func unterschrift(_ szene: SceneEntry, stark: Bool, stand: Tagesstand) -> some View {
        let fehlen = stand.fehlen(in: szene)
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(szene.displayTitle).schrift(stark ? .notizStark : .notiz).foregroundStyle(Stil.tinte)
            if fehlen > 0 { Text(TN("scene.missing", fehlen)).schrift(.klein).foregroundStyle(Stil.fehltText) }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .accessibilityElement(children: .combine)
    }

    /// Kleines Foto mit Name und Zahl daneben, `gestapelt` darunter.
    private func reiter(_ szene: SceneEntry, aktiv: Bool, stand: Tagesstand, seite: CGFloat = 42, gestapelt: Bool = false) -> some View {
        let anordnung = gestapelt ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: seite < 42 ? 6 : 8))
        return Button { waehle(szene) } label: {
            anordnung {
                SzenenMiniatur(bild: store.bild(for: szene), seite: seite)
                    .padding(4)
                    .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).strokeBorder(aktiv ? Stil.tinte : Color.clear, lineWidth: 2))
                VStack(alignment: .leading, spacing: 0) {
                    Text(szene.displayTitle).schrift(aktiv ? .kleinStark : .klein).foregroundStyle(Stil.tinte)
                    Text(TN("scene.missing", stand.fehlen(in: szene))).schrift(.klein).foregroundStyle(Stil.fehltText)
                }
                .lineLimit(1)
                .minimumScaleFactor(gestapelt ? 0.75 : 1)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(aktiv ? .isSelected : [])
    }

    /// Name des Fotos und seine fehlenden Wörter in großer Schrift, bei Platzmangel untereinander.
    private func zeile(_ szene: SceneEntry, aktiv: Bool, stand: Tagesstand) -> some View {
        let fehlen = stand.fehlen(in: szene)
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                name(szene, aktiv: aktiv).fixedSize()
                Spacer(minLength: 0)
                if fehlen > 0 { Text(TN("scene.missing", fehlen)).schrift(.text).foregroundStyle(Stil.fehltText).fixedSize() }
            }
            VStack(alignment: .leading, spacing: 2) {
                name(szene, aktiv: aktiv)
                if fehlen > 0 { Text(TN("scene.missing", fehlen)).schrift(.text).foregroundStyle(Stil.fehltText) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Größte Schrift: die übrigen Fotos der Runde als Zeilen. Das Foto oben trägt seinen Namen direkt darunter.
    private func zeilen(_ runde: [SceneEntry], vorn: SceneEntry?, stand: Tagesstand) -> some View {
        VStack(spacing: 0) {
            ForEach(runde.filter { $0.id != vorn?.id }) { szene in
                Button { waehle(szene) } label: {
                    zeile(szene, aktiv: false, stand: stand)
                        .padding(.vertical, 12)
                        .overlay(alignment: .top) { Haarlinie() }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func name(_ szene: SceneEntry, aktiv: Bool) -> some View {
        Text(szene.displayTitle).schrift(aktiv ? .textStark : .text).foregroundStyle(Stil.tinte)
    }

    private func waehle(_ szene: SceneEntry) {
        Haptics.tick()
        gewaehlt = szene.id
    }

    // MARK: Nichts zu tun, Knopf

    /// Text unter dem Foto, wenn heute nichts mehr fehlt oder noch Wörter fehlen, um zu beginnen.
    @ViewBuilder
    private func ruhe(_ stand: Tagesstand) -> some View {
        if !stand.genug {
            Text(T("round.empty")).schrift(.text).foregroundStyle(Stil.leise).fixedSize(horizontal: false, vertical: true)
        } else if stand.fertig {
            VStack(alignment: .leading, spacing: 4) {
                if stand.warten > 0 { Text(TN("today.waiting", stand.warten)).schrift(.text).foregroundStyle(Stil.tinte) }
                if stand.morgen > 0 { Text(TN("today.tomorrow", stand.morgen)).schrift(.text).foregroundStyle(Stil.leise) }
                if stand.woche > stand.morgen { Text(TN("today.week", stand.woche)).schrift(.text).foregroundStyle(Stil.leise) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    @ViewBuilder
    private func knopf(_ stand: Tagesstand, alle: Bool = false, teil: [UUID] = []) -> some View {
        if !stand.genug {
            Button(T("today.catch.title"), action: onCatch).buttonStyle(WortTaste())
        } else if stand.fertig {
            // Geschafft ist geschafft: Die weitere Runde ist ein Angebot, kein Auftrag.
            if istNeu {
                Button(T("today.round.again")) { onRound(true, []) }.buttonStyle(WortUmrissTaste())
            } else {
                Button(T("today.round.again")) { onRound(true, []) }.buttonStyle(WortRandTaste())
            }
        } else {
            Button(rundenKnopf(stand, alle: alle, teil: teil)) { onRound(false, teil) }.buttonStyle(WortTaste())
        }
    }

    /// „Alle 8 Wörter üben“: dieselbe Zahl wie im Satz. Mit einem gewählten Ort „3 Wörter üben“: dieselbe Zahl wie auf seiner Taste.
    private func rundenKnopf(_ stand: Tagesstand, alle: Bool, teil: [UUID]) -> String {
        if !teil.isEmpty { return TN("today.round.some", teil.count) }
        return alle ? TN("today.round.all", stand.zahl) : T("today.round.start")
    }
}
