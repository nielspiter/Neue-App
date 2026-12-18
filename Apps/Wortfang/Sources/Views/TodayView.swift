import SwiftUI
import PhotoCore

/// „Heute“ (Entwurf Heute V2, Platz 1): Kopf mit Datum, Lernsprache und Serie als 7 Kästchen; die Tagesrunde oben in
/// einem Tipp; die Merktreppe als Fortschrittsbild; eigene Foto-Szenen mit Wort-Etiketten; der Reise-Streifen.
struct TodayView: View {
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @AppStorage(Reise.ortKey) private var reiseOrt = ""
    @AppStorage(Reise.datumKey) private var reiseDatum: Double = 0
    let onRound: () -> Void
    let onCatch: () -> Void
    let onOpenScene: (SceneEntry) -> Void

    private var now: Date { CoreClock.now }
    private var words: [WordCard] { store.words(language: target) }
    private var due: Int { RundenPlan.faelligeZahl(words, now: now) }
    private var doneToday: Bool { store.roundDoneToday(now: now) }
    private var ownScenes: [SceneEntry] { store.sceneList(language: target).filter { !$0.isStarter } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                kopf
                runde
                VStack(alignment: .leading, spacing: 6) {
                    Etikett(T("stair.label", words.count))
                    MerktreppeBild(stufen: Merktreppe.stufen(words), faellig: due)
                }
                szenen
                reise
            }
            .padding(.horizontal, Stil.rand)
            .padding(.vertical, 12)
        }
        .wortGrund()
    }

    // MARK: Kopf

    private var kopf: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
                Etikett(now.local(.dateTime.weekday(.abbreviated).day().month(.twoDigits)) + " · " + Lernsprache.name(target))
                Text(verbatim: AppRecipe.config.displayName)
                    .schrift(.titel)
                    .foregroundStyle(Stil.tinte)
                    .accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength: 8)
            let serie = store.streak(now: now)
            VStack(alignment: .trailing, spacing: 4) {
                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    Text("\(serie)")
                        .schrift(.bandZahl)
                        .foregroundStyle(Stil.tinte)
                    Etikett(serie == 1 ? T("today.streak.day") : T("today.streak.days"))
                }
                WochenKaestchen(woche: Serie.woche(runden: store.rounds, heute: now), gross: false)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(serie == 1 ? T("today.streak.one") : T("today.streak", serie))
        }
    }

    // MARK: Tagesrunde

    /// Die Runde: groß, mit einem Tipp startbar (SOLL P2: höchstens 2 Tipps ab Start).
    /// Runde und fällige Wörter ehrlich getrennt (Astra P0 Nr. 2): „Runde: 14 Aufgaben“ und „danach noch 17 fällig, ohne Strafe“.
    private var runde: some View {
        let umfang = RundenPlan.umfang(words, now: now,
                                       vorrang: Reise.vorrang(scenes: store.sceneList(language: target),
                                                              datum: Reise.datum(), now: now))
        return VStack(alignment: .leading, spacing: 6) {
            Etikett(T("today.round.label"))
            Text(doneToday ? T("today.round.done") : T("today.round.size", umfang.aufgaben))
                .schrift(.kopf)
                .foregroundStyle(Stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
            if !doneToday {
                Text(umfang.faelligDanach > 0 ? T("today.round.after", umfang.faelligDanach) : T("today.round.afterNone"))
                    .schrift(.textStark)
                    .foregroundStyle(Stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
            } else if umfang.faellig > 0 {
                Text(T("today.round.stillDue", umfang.faellig))
                    .schrift(.textStark)
                    .foregroundStyle(Stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(doneToday ? T("today.round.doneSub") : rundenText(anzahl: umfang.aufgaben))
                .schrift(.notiz)
                .foregroundStyle(Stil.leise)
                .fixedSize(horizontal: false, vertical: true)
            if umfang.wartenAufPruefung > 0 {
                Text(T("today.round.review", umfang.wartenAufPruefung))
                    .schrift(.notiz)
                    .foregroundStyle(Stil.signal)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Color.clear.frame(height: 6)
            Button(action: onRound) {
                Text(doneToday ? T("today.round.again") : T("today.round.start"))
            }
            .buttonStyle(WortTaste(aktiv: words.count >= 4))
            .disabled(words.count < 4)
        }
        .padding(.horizontal, 14)
        .padding(.top, 17)
        .padding(.bottom, 14)
        .wortBlock()
    }

    /// „aus „Meine Küche“ und „Bar Centrale“ · ca. 4 Min. · ohne Strafpunkte“
    private func rundenText(anzahl: Int) -> String {
        var teile: [String] = []
        let quellen: [String] = store.sceneList(language: target)
            .map { ($0.displayTitle, $0.dueCount(now: now)) }
            .filter { $0.1 > 0 }
            .sorted { $0.1 > $1.1 }
            .prefix(2)
            .map { $0.0 }
        if quellen.count == 2 {
            teile.append(T("today.round.from2", quellen[0], quellen[1]))
        } else if let eine = quellen.first {
            teile.append(T("today.round.from1", eine))
        }
        teile.append(T("today.round.minutes", RundenPlan.minuten(aufgaben: anzahl)))
        teile.append(T("today.round.nopenalty"))
        return teile.joined(separator: " · ")
    }

    // MARK: Eigene Szenen

    @ViewBuilder
    private var szenen: some View {
        VStack(alignment: .leading, spacing: 8) {
            Etikett(T("today.scenes"))
            if ownScenes.isEmpty {
                Button(action: onCatch) {
                    HStack(spacing: Stil.abstand) {
                        Image(systemName: "viewfinder")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(Stil.tinte)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("today.catch.title")).schrift(.textStark).foregroundStyle(Stil.tinte)
                            Text(T("today.catch.sub")).schrift(.notiz).foregroundStyle(Stil.leise)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(Stil.abstand)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .overlay(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous).strokeBorder(Stil.leise.opacity(0.5), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5])))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else {
                HStack(spacing: 8) {
                    ForEach(ownScenes.prefix(2)) { scene in
                        Button { onOpenScene(scene) } label: { szenenKachel(scene) }
                            .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func szenenKachel(_ scene: SceneEntry) -> some View {
        VStack(spacing: 0) {
            SzenenFoto(bild: store.photo(for: scene),
                       woerter: scene.words.map { (text: $0.display, lage: $0.lage) })
            Text(scene.displayTitle + " · \(scene.words.count)")
                .schrift(.notizStark)
                .foregroundStyle(Stil.tinte)
                .lineLimit(2)
                .padding(.horizontal, 6)
                .padding(.vertical, 4)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Stil.karte)
                .overlay(alignment: .top) { Rectangle().fill(Stil.linie).frame(height: Stil.strich) }
        }
        .clipShape(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous).stroke(Stil.linie, lineWidth: Stil.strich))
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(scene.displayTitle + ", " + T("scene.words", scene.words.count))
        .accessibilityAddTraits(.isButton)
    }

    // MARK: Reise

    @ViewBuilder
    private var reise: some View {
        if reiseDatum > 0 {
            let datum = Date(timeIntervalSince1970: reiseDatum)
            let tage = Reise.tageBis(datum, now: now)
            HStack(spacing: 0) {
                Text(reiseOrt.isEmpty ? T("trip.default") : reiseOrt)
                    .schrift(.band)
                    .foregroundStyle(Stil.papier)
                    .lineLimit(1)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Stil.tinte))
                    .padding(6)
                Text(datum.local(date: .numeric, time: .omitted) + " · " + T("trip.left", tage))
                    .schrift(.notizStark)
                    .foregroundStyle(Stil.tinte)
                    .lineLimit(2)
                    .padding(.horizontal, 10)
                Spacer(minLength: 0)
            }
            .overlay(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous).strokeBorder(Stil.leise.opacity(0.5), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5])))
            .accessibilityElement(children: .combine)
        }
    }
}

/// Zeile einer Szene im Anlassindex (Astra 4-b im Prägeband-Stil): Vorschaubild, Name fett, darunter Herkunft
/// („Eigenes Foto · 7 Wörter“ oder „Startpaket · il menù, il conto …“), rechts die fälligen Wörter und ein Pfeil.
struct SceneRow: View {
    @Environment(WortSpeicher.self) private var store
    let scene: SceneEntry
    let now: Date

    var body: some View {
        let faellig = scene.dueCount(now: now)
        HStack(spacing: Stil.abstand) {
            Group {
                if let photo = store.photo(for: scene) {
                    Color.clear.background { Image(uiImage: photo).resizable().scaledToFill() }
                } else {
                    Stil.fotoGrund.overlay {
                        Image(systemName: scene.symbol)
                            .font(.body)
                            .foregroundStyle(Stil.tinte)
                    }
                }
            }
            .frame(width: 56, height: 44)
            .clipShape(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous).stroke(Stil.linie, lineWidth: Stil.strich))
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(scene.displayTitle)
                    .schrift(.textStark)
                    .foregroundStyle(Stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                Text(unterzeile)
                    .schrift(.notiz)
                    .foregroundStyle(Stil.leise)
                    .lineLimit(2)
            }
            Spacer(minLength: 4)
            if faellig > 0 {
                Text(T("scene.dueShort", faellig))
                    .schrift(.notizStark)
                    .foregroundStyle(Stil.akzentText)
                    .multilineTextAlignment(.trailing)
            }
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Stil.leise)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var unterzeile: String {
        var teile: [String] = []
        if scene.isStarter {
            teile.append(T("scenes.kind.starter"))
            let beispiele = scene.words.prefix(2).map(\.display).joined(separator: ", ")
            teile.append(scene.words.count > 2 ? beispiele + " …" : beispiele)
        } else {
            teile.append(T("scenes.kind.own"))
            teile.append(T("scene.words", scene.words.count))
        }
        if scene.trip == true { teile.append(T("scenes.tab.trip")) }
        return teile.joined(separator: " · ")
    }
}
