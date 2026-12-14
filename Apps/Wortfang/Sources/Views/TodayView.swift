import SwiftUI
import PhotoCore

/// „Heute“: Serie, die Tagesrunde mit einem Tipp, der Karteikasten (Fortschrittsbild) und die letzten eigenen Szenen.
struct TodayView: View {
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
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
            VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                kopf
                runde
                Karteikasten(faecher: Wiederholung.faecher(words))
                fangen
                if !ownScenes.isEmpty { letzteSzenen }
            }
            .padding(.horizontal, Stil.rand)
            .padding(.vertical, Stil.rand)
        }
        .wortGrund()
    }

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("today.title"))
                .textRole(.title)
                .foregroundStyle(Stil.tinte)
            HStack(spacing: 6) {
                Text(Lernsprache.name(target))
                Text("·").accessibilityHidden(true)
                let serie = store.streak(now: now)
                Text(serie == 1 ? T("today.streak.one") : T("today.streak", serie))
                    .foregroundStyle(serie > 0 ? Stil.signal : Stil.leise)
            }
            .textRole(.note)
            .foregroundStyle(Stil.leise)
        }
    }

    /// Die Runde: groß, mit einem Tipp startbar (SOLL P2: höchstens 2 Tipps ab Start).
    private var runde: some View {
        VStack(alignment: .leading, spacing: Stil.abstand) {
            Text(doneToday ? T("today.round.done") : T("today.round.title"))
                .textRole(.bodyStrong)
                .foregroundStyle(Stil.tinte)
            Text(doneToday ? T("today.round.doneSub") : rundenText)
                .textRole(.body)
                .foregroundStyle(Stil.leise)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: onRound) {
                Text(doneToday ? T("today.round.again") : T("today.round.start"))
            }
            .buttonStyle(WortTaste())
            .disabled(words.count < 4)
            Text(T("today.round.nopenalty"))
                .textRole(.note)
                .foregroundStyle(Stil.leise)
        }
        .padding(Stil.rand)
        .wortFlaeche()
    }

    private var rundenText: String {
        let anzahl = RundenPlan.auswahl(words, now: now).count
        return due > 0 ? T("today.round.sub", anzahl, due) : T("today.round.subNew", anzahl)
    }

    private var fangen: some View {
        Button(action: onCatch) {
            HStack(spacing: Stil.abstand) {
                Image(systemName: "camera.viewfinder")
                    .font(.title2)
                    .foregroundStyle(Stil.akzent)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("today.catch.title")).textRole(.bodyStrong).foregroundStyle(Stil.tinte)
                    Text(T("today.catch.sub")).textRole(.note).foregroundStyle(Stil.leise)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(Stil.leise).accessibilityHidden(true)
            }
            .padding(Stil.rand)
            .frame(maxWidth: .infinity, alignment: .leading)
            .wortFlaeche()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var letzteSzenen: some View {
        VStack(alignment: .leading, spacing: Stil.abstand) {
            Text(T("today.recent")).textRole(.bodyStrong).foregroundStyle(Stil.tinte)
            ForEach(ownScenes.prefix(3)) { scene in
                Button { onOpenScene(scene) } label: {
                    SceneRow(scene: scene, now: now)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Fortschrittsbild statt Ring (SOLL Abschnitt 12): fünf Fächer eines Karteikastens, je Fach ein Stapel Karten.
/// Links die frischen Wörter (morgen wieder dran), rechts die sicheren (in 30 Tagen).
struct Karteikasten: View {
    let faecher: [Int]

    private var groesster: Int { max(faecher.max() ?? 0, 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: Stil.abstand) {
            Text(T("box.title")).textRole(.bodyStrong).foregroundStyle(Stil.tinte)
            HStack(alignment: .bottom, spacing: 6) {
                ForEach(Array(faecher.enumerated()), id: \.offset) { index, zahl in
                    VStack(spacing: 6) {
                        Text("\(zahl)")
                            .textRole(.bodyStrong)
                            .foregroundStyle(zahl > 0 ? Stil.tinte : Stil.leise)
                        stapel(zahl: zahl, fach: index)
                        Text(index == 0 ? T("box.day.one") : T("box.days", Wiederholung.abstaende[index]))
                            .font(.caption2)
                            .foregroundStyle(Stil.leise)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(T("box.a11y", zahl, Wiederholung.abstaende[index]))
                }
            }
            Text(T("box.caption"))
                .textRole(.note)
                .foregroundStyle(Stil.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Stil.rand)
        .wortFlaeche()
    }

    /// Bis zu 10 Kartenkanten übereinander, Höhe nach Anzahl; leeres Fach als gestrichelter Boden.
    private func stapel(zahl: Int, fach: Int) -> some View {
        let kanten = zahl == 0 ? 0 : max(1, Int((Double(zahl) / Double(groesster) * 10).rounded()))
        return VStack(spacing: 3) {
            ForEach(0..<kanten, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(fach == Wiederholung.letztesFach ? Stil.akzent : Stil.akzent.opacity(0.35 + 0.12 * Double(fach)))
                    .frame(height: 5)
            }
        }
        .frame(height: 80, alignment: .bottom)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Stil.linie).frame(height: 1)
        }
        .padding(.horizontal, 6)
    }
}

/// Zeile einer Szene (Foto oder Symbol, Titel, Zahl der Wörter, fällig).
struct SceneRow: View {
    @Environment(WortSpeicher.self) private var store
    let scene: SceneEntry
    let now: Date

    var body: some View {
        HStack(spacing: Stil.abstand) {
            Group {
                if let photo = store.photo(for: scene) {
                    Image(uiImage: photo).resizable().scaledToFill()
                } else {
                    Image(systemName: scene.symbol)
                        .font(.title3)
                        .foregroundStyle(Stil.akzent)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Stil.hauch)
                }
            }
            .frame(width: 52, height: 52)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(scene.displayTitle).textRole(.bodyStrong).foregroundStyle(Stil.tinte).lineLimit(1)
                Text(scene.words.prefix(3).map(\.display).joined(separator: " · "))
                    .textRole(.note)
                    .foregroundStyle(Stil.leise)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 2) {
                Text(T("scene.words", scene.words.count)).textRole(.note).foregroundStyle(Stil.leise)
                let faellig = scene.dueCount(now: now)
                if faellig > 0 {
                    Text(T("scene.due", faellig)).textRole(.note).foregroundStyle(Stil.signal)
                }
            }
        }
        .padding(Stil.abstand)
        .frame(maxWidth: .infinity, alignment: .leading)
        .wortFlaeche()
        .contentShape(Rectangle())
    }
}
