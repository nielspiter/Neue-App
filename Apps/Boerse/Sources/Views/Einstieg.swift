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
    }

    private var begruessung: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("q.welcome.title"))
                    .font(s.titelGross)
                    .foregroundStyle(s.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(T("q.welcome.line"))
                    .font(s.text)
                    .foregroundStyle(s.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                WillkommensBild().padding(.top, Geraet.klein ? 16 : 28)
                // Belego zeigt sofort, was es kann: Frage und Antwort zum markierten Betrag.
                Text(T("glossary.own.fee.q", Beispielbeleg.gebuehr.geldImmer))
                    .font(stil.kopf)
                    .foregroundStyle(s.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                    .nebenbei()
                    .padding(.top, 20)
                Text(T("q.welcome.answer"))
                    .font(s.text)
                    .foregroundStyle(s.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, 20)
            .padding(.top, Geraet.klein ? 8 : 32)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 12) {
                Text(preisHinweis)
                    .font(s.klein)
                    .foregroundStyle(s.leise)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Button(action: weiter) {
                    Text(T("q.finish"))
                        .font(s.textStark)
                        .foregroundStyle(s.aufAkzent)
                        .frame(maxWidth: .infinity, minHeight: schriftgroesse.isAccessibilitySize ? 84 : 58)
                        .background(s.akzent, in: RoundedRectangle(cornerRadius: s.knopfRadius, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("einstiegWeiter")
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(s.grund.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { if schriftgroesse.isAccessibilitySize { Rectangle().fill(s.linie).frame(height: 1) } }
        }
    }

    /// Der Preis steht schon hier, nicht erst auf der Bezahlseite.
    private var preisHinweis: String {
        guard let jahr = Tarif.alle(core.purchases).first else { return T("onb.price.none") }
        return jahr.testTage > 0 ? T("onb.price.trial", jahr.testTage, jahr.preis, jahr.zeitraum) : T("onb.price", jahr.preis, jahr.zeitraum)
    }

    @ViewBuilder
    private func frage(_ frage: OnboardingQuestion) -> some View {
        HStack {
            Button { seite -= 1 } label: {
                Image(systemName: "chevron.left").font(.system(size: 18, weight: .medium)).foregroundStyle(s.tinte).frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("pay.back"))
            Spacer()
        }
        .padding(.horizontal, 8)
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(frage.title)
                    .font(s.titel)
                    .foregroundStyle(s.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if let zusatz = frage.subtitle {
                    Text(zusatz).font(s.text).foregroundStyle(s.leise).fixedSize(horizontal: false, vertical: true)
                }
                if case .choice(let optionen) = frage.kind {
                    VStack(spacing: 0) {
                        ForEach(optionen) { option in
                            Button { waehle(option.id, frage.id) } label: { zeile(option.title, an: antworten[frage.id] == option.id) }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(antworten[frage.id] == option.id ? .isSelected : [])
                        }
                    }
                    .padding(.top, 12)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
    }

    private func zeile(_ titel: String, an: Bool) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Text(titel).font(s.text).foregroundStyle(s.tinte).multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Image(systemName: an ? "checkmark" : "chevron.right").font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(an ? s.akzent : s.leise)
            }
            .padding(.vertical, 8)
            .frame(minHeight: 56)
            Rectangle().fill(s.linie).frame(height: 1)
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
        .fullScreenCover(isPresented: $kasse.offen) {
            Bezahlseite { kasse.offen = false }
                .environment(core)
        }
        .mitUhr()
    }
}
