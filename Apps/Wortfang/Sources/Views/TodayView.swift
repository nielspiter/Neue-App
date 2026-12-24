import SwiftUI
import PhotoCore

/// „Heute“: oben Lernsprache und Serie, darunter groß die eigene Szene mit Wortschildern, die Tagesrunde in einem Tipp
/// (eine Zahl, eine Zeile, ein Knopf), die Merktreppe und, solange sie bevorsteht, die Reise.
struct TodayView: View {
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @AppStorage(AppRecipe.minutesKey) private var minuten = 10
    @AppStorage(Reise.ortKey) private var reiseOrt = ""
    @AppStorage(Reise.datumKey) private var reiseDatum: Double = 0
    @ScaledMetric(relativeTo: .largeTitle) private var zahlGroesse: CGFloat = 40
    let onRound: () -> Void
    let onCatch: () -> Void
    let onOpenScene: (SceneEntry) -> Void

    var body: some View {
        let now = store.jetzt
        let szenen = store.sceneList(language: target)
        let words = szenen.flatMap(\.words)
        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                kopf(now)
                if let szene = szenen.first { szenenKarte(szene) }
                runde(words, szenen: szenen, now: now)
                VStack(alignment: .leading, spacing: 10) {
                    Etikett(T("stair.title"))
                    MerktreppeBild(stufen: Merktreppe.stufen(words))
                }
                reise(now)
            }
            .padding(.horizontal, Stil.rand)
            .padding(.vertical, 12)
        }
        .wortGrund()
        .unterUhr()
    }

    // MARK: Kopf

    private func kopf(_ now: Date) -> some View {
        let serie = store.streak(now: now)
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .center) {
                sprachName.fixedSize()
                Spacer(minLength: 12)
                serienAnzeige(serie, now: now).fixedSize()
            }
            VStack(alignment: .leading, spacing: 6) {
                sprachName
                serienAnzeige(serie, now: now)
            }
        }
    }

    private var sprachName: some View {
        Text(Lernsprache.name(target))
            .schrift(.kopf)
            .foregroundStyle(Stil.tinte)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .accessibilityAddTraits(.isHeader)
    }

    private func serienAnzeige(_ serie: Int, now: Date) -> some View {
        HStack(spacing: 10) {
            if serie > 0 {
                Text(TN("today.streak", serie))
                    .schrift(.notizStark)
                    .foregroundStyle(Stil.leise)
                    .lineLimit(1)
            }
            WochenKaestchen(woche: Serie.woche(runden: store.rounds, heute: now), gross: false)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TN("today.streak", serie))
    }

    // MARK: Szene

    private func szenenKarte(_ scene: SceneEntry) -> some View {
        Button { onOpenScene(scene) } label: {
            VStack(spacing: 0) {
                SzenenFoto(bild: store.bild(for: scene), schilder: Schild.aus(scene.words), hoehe: 280)
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        szenenTitel(scene).fixedSize()
                        Spacer(minLength: 8)
                        szenenZahl(scene).fixedSize()
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        szenenTitel(scene)
                        szenenZahl(scene)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
            }
            .clipShape(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous))
            .wortFlaeche()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(scene.displayTitle + ", " + TN("scene.words", scene.words.count))
        .accessibilityAddTraits(.isButton)
    }

    private func szenenTitel(_ scene: SceneEntry) -> some View {
        Text(scene.displayTitle).schrift(.textStark).foregroundStyle(Stil.tinte)
    }

    private func szenenZahl(_ scene: SceneEntry) -> some View {
        Text(TN("scene.words", scene.words.count)).schrift(.notiz).foregroundStyle(Stil.leise)
    }

    // MARK: Tagesrunde

    private func runde(_ words: [WordCard], szenen: [SceneEntry], now: Date) -> some View {
        let umfang = RundenPlan.umfang(words, now: now, vorrang: Reise.vorrang(scenes: szenen, datum: Reise.datum(), now: now))
        let ziel = Tagesziel.runden(minuten: minuten)
        let gemacht = store.roundsToday(now: now)
        let fertig = Tagesziel.erreicht(gemacht: gemacht, ziel: ziel, offen: umfang.faellig)
        let genug = words.filter(\.wiederholbar).count >= RundenPlan.mindestWoerter
        return VStack(alignment: .leading, spacing: 4) {
            Text(fertig ? T("today.done.title") : TN("scene.words", umfang.woerter))
                .font(.system(size: min(zahlGroesse, 60), weight: .semibold))
                .foregroundStyle(Stil.tinte)
                .lineLimit(2)
                .minimumScaleFactor(0.5)
                .accessibilityAddTraits(.isHeader)
            Text(zeile(fertig: fertig, gemacht: gemacht, ziel: ziel, umfang: umfang, words: words, genug: genug, now: now))
                .font(.subheadline)
                .foregroundStyle(Stil.leise)
                .fixedSize(horizontal: false, vertical: true)
            Group {
                if !genug {
                    Button(T("today.catch.title"), action: onCatch).buttonStyle(WortTaste(hoehe: 56))
                } else if fertig {
                    Button(T("today.round.again"), action: onRound).buttonStyle(WortRandTaste())
                } else {
                    Button(T("today.round.start"), action: onRound).buttonStyle(WortTaste(hoehe: 56))
                }
            }
            .padding(.top, 12)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .wortFlaeche()
    }

    private func zeile(fertig: Bool, gemacht: Int, ziel: Int, umfang: RundenUmfang, words: [WordCard], genug: Bool, now: Date) -> String {
        if !genug { return T("round.empty") }
        if fertig {
            let morgen = Planvorschau.zaehle(words, now: now).morgen
            return morgen > 0 ? TN("today.tomorrow", morgen) : T("today.tomorrow.none")
        }
        let dauer = TN("today.minutes", RundenPlan.minuten(aufgaben: umfang.aufgaben))
        return ziel > 1 ? T("today.round.of", gemacht + 1, ziel) + " · " + dauer : dauer
    }

    // MARK: Reise

    @ViewBuilder
    private func reise(_ now: Date) -> some View {
        let datum = Date(timeIntervalSince1970: reiseDatum)
        if reiseDatum > 0 && Reise.stehtAn(datum, now: now) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Image(systemName: "airplane").foregroundStyle(Stil.akzentText).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(reiseOrt.isEmpty ? T("trip.default") : reiseOrt).schrift(.textStark).foregroundStyle(Stil.tinte)
                    Text(datum.local(date: .abbreviated, time: .omitted) + " · " + Reise.restText(datum, now: now))
                        .schrift(.notiz)
                        .foregroundStyle(Stil.leise)
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(16)
            .wortFlaeche()
            .accessibilityElement(children: .combine)
        }
    }
}

/// Zeile einer Szene: Bild, Name, Zahl der Wörter; rechts, was fällig ist.
struct SceneRow: View {
    @Environment(WortSpeicher.self) private var store
    let scene: SceneEntry
    let now: Date
    @ScaledMetric(relativeTo: .body) private var bildSeite: CGFloat = 64

    var body: some View {
        HStack(spacing: 14) {
            SzenenFoto(bild: store.bild(for: scene), schilder: [], hoehe: min(bildSeite, 88))
                .frame(width: min(bildSeite, 88))
                .clipShape(RoundedRectangle(cornerRadius: Stil.radiusKlein, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(scene.displayTitle)
                    .schrift(.textStark)
                    .foregroundStyle(Stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                Text(TN("scene.words", scene.words.count))
                    .schrift(.notiz)
                    .foregroundStyle(Stil.leise)
            }
            Spacer(minLength: 4)
            if let stand {
                Text(stand)
                    .schrift(.notiz)
                    .foregroundStyle(Stil.leise)
                    .multilineTextAlignment(.trailing)
            }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// „2 fällig“, „neu“ (noch kein Wort geübt) oder nichts.
    private var stand: String? {
        let faellig = scene.dueCount(now: now)
        if faellig > 0 { return T("scene.dueShort", faellig) }
        return !scene.words.isEmpty && scene.words.allSatisfy(\.isNew) ? T("scene.new") : nil
    }
}
