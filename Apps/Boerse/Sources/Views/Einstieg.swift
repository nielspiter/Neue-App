import SwiftUI
import PhotoCore

/// Eigener Einstieg: erste Seite zeigt das Markenzeichen der App, danach höchstens wenige Fragen als schlichte Zeilen.
/// Danach geht es im Ablauf des Kerns (`CoreRoot`) weiter.
struct Einstieg: View {
    let fragen: [OnboardingQuestion]
    let onFertig: (OnboardingAnswers) -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @State private var antworten = OnboardingStore.load()
    /// 0 = Begrüßung, ab 1 die Fragen. `-shotQuestion 1` nur für Bildschirmfotos.
    @State private var seite = UserDefaults.standard.integer(forKey: "shotQuestion")

    private let s = KassenStil.app

    var body: some View {
        VStack(spacing: 0) {
            if seite == 0 || seite > fragen.count { begruessung } else { frage(fragen[seite - 1]) }
        }
        .background(s.grund.ignoresSafeArea())
        .fotoBreite()
    }

    @ViewBuilder
    private var begruessung: some View {
        if schriftgroesse.isAccessibilitySize { grosseBegruessung } else { normaleBegruessung }
    }

    /// Sehr große Schrift: Name, Titel, Beleg und Frage passen ohne Rollen über den Fuß; was nicht mehr ganz passt, beginnt erst darunter.
    private var grosseBegruessung: some View {
        VStack(spacing: 0) {
            BlockSeite {
                Group {
                    AppName().padding(.top, 8).padding(.bottom, Geraet.klein ? 4 : 20)
                    Titel(T("q.welcome.title"), rang: Geraet.klein ? .abschnitt : .seite)
                    Text(T("q.welcome.line"))
                        .font(s.text)
                        .foregroundStyle(s.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .nebenbei()
                        .padding(.top, 8)
                    MusterBeleg().padding(.top, 12)
                    Text(T("q.welcome.answer"))
                        .font(s.text)
                        .foregroundStyle(s.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 12)
                        .padding(.bottom, 24)
                }
                .textGrenze()
                .padding(.horizontal, 20)
            }
            fuss.fixedSize(horizontal: false, vertical: true)
        }
    }

    private var normaleBegruessung: some View {
        RollSeite {
            VStack(alignment: .leading, spacing: 0) {
                AppName().padding(.bottom, Geraet.klein ? 10 : 20)
                Titel(T("q.welcome.title"), rang: .gross)
                Text(T("q.welcome.line"))
                    .font(s.text)
                    .foregroundStyle(s.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                // Belego zeigt sofort, was es kann: Das Band führt vom Betrag auf dem Beleg zur Frage, darunter steht die Antwort.
                MusterBeleg().padding(.top, Geraet.klein ? 22 : 32)
                Text(T("q.welcome.answer"))
                    .font(s.text)
                    .foregroundStyle(s.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .textGrenze()
            .padding(.horizontal, 20)
            .padding(.top, Geraet.klein ? 8 : 12)
            .padding(.bottom, Geraet.klein ? 12 : 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) { fuss }
    }

    private var fuss: some View {
        VStack(spacing: 12) {
            Text(preisHinweis)
                .font(s.klein)
                .foregroundStyle(s.leise)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("q.finish"), action: weiter)
                .buttonStyle(HauptTaste())
                .accessibilityIdentifier("einstiegWeiter")
        }
        .seitenFuss(linie: schriftgroesse.isAccessibilitySize)
    }

    /// Der Preis steht schon hier, nicht erst auf der Bezahlseite.
    private var preisHinweis: String {
        guard let jahr = Tarif.alle(core.purchases).first else { return T("onb.price.none") }
        return jahr.testTage > 0 ? T("onb.price.trial", jahr.testTage, jahr.preis, jahr.zeitraum) : T("onb.price", jahr.preis, jahr.zeitraum)
    }

    @ViewBuilder
    private func frage(_ frage: OnboardingQuestion) -> some View {
        HStack {
            Rundknopf(symbol: "chevron.left", ansage: T("pay.back")) { seite -= 1 }
            Spacer()
        }
        .padding(.horizontal, 16)
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Titel(frage.title)
                if let zusatz = frage.subtitle {
                    Text(zusatz).font(s.text).foregroundStyle(s.leise).fixedSize(horizontal: false, vertical: true)
                }
                if case .choice(let optionen) = frage.kind {
                    VStack(spacing: 0) {
                        Linie()
                        ForEach(optionen) { option in
                            Button { waehle(option.id, frage.id) } label: {
                                zeile(option.title, unter: T(frage.id + "." + option.id + ".sub"), an: antworten[frage.id] == option.id)
                            }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(antworten[frage.id] == option.id ? .isSelected : [])
                        }
                    }
                    .padding(.top, 12)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .textGrenze()
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
    }

    /// Antwort mit einem Satz, was dort gezeigt wird.
    private func zeile(_ titel: String, unter: String, an: Bool) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(titel).font(s.text).foregroundStyle(s.tinte)
                    Text(unter).font(s.klein).foregroundStyle(s.leise).nebenbei()
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                if an { Image(systemName: "checkmark").font(.system(size: 14, weight: .semibold)).foregroundStyle(s.akzent) } else { Pfeil() }
            }
            .padding(.vertical, 8)
            .frame(minHeight: 71)
            Linie()
        }
        .contentShape(Rectangle())
    }

    private func waehle(_ antwort: String, _ frage: String) {
        antworten[frage] = antwort
        OnboardingStore.save(antworten)
        weiter()
    }

    private func weiter() {
        if seite < fragen.count { seite += 1 } else {
            OnboardingStore.save(antworten)
            onFertig(antworten)
        }
    }
}

/// Der Name der App mit dem Strich ihres Textmarkers darunter.
struct AppName: View {
    var body: some View {
        Text(verbatim: "Belego").font(stil.reiheStark).foregroundStyle(stil.akzent).nebenbei()
            .background(alignment: .bottom) {
                Markerstrich().fill(stil.markeFlaeche).frame(height: 8).padding(.horizontal, -4).offset(y: 1).accessibilityHidden(true)
            }
            .padding(.leading, 4)
    }
}

/// Wurzel der App: eigener Einstieg, dann der Ablauf des Kerns; die eigene Bezahlseite liegt darüber.
struct AppWurzel<Danach: View>: View {
    let fragen: [OnboardingQuestion]
    let onAntworten: (OnboardingAnswers) -> Void
    @ViewBuilder let danach: () -> Danach

    @Environment(CoreServices.self) private var core
    /// Stand des Einstiegs im Kern: 0 = Fragen, 1 = Plan, 2 = Hauptbereich.
    @AppStorage("core.stage") private var stufe = 0
    @Bindable private var kasse = Kasse.shared

    init(fragen: [OnboardingQuestion], onAntworten: @escaping (OnboardingAnswers) -> Void, @ViewBuilder danach: @escaping () -> Danach) {
        self.fragen = fragen
        self.onAntworten = onAntworten
        self.danach = danach
    }

    var body: some View {
        Group {
            if stufe == 0 {
                Einstieg(fragen: fragen) { antworten in
                    onAntworten(antworten)
                    withAnimation(.easeInOut) { stufe = 1 }
                }
            } else {
                danach()
            }
        }
        // Nur für Bildschirmfotos: `-shotOpen gesperrt` zeigt das Sperrbild, `-shotBreite` einen schmalen Bildschirm.
        .overlay { if Foto.ziel == "gesperrt" { SperrAnsicht() } }
        .fullScreenCover(isPresented: $kasse.offen) {
            Bezahlseite { kasse.offen = false }
                .environment(core)
        }
        .mitUhr()
    }
}
