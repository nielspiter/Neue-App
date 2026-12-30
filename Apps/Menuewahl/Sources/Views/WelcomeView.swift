import SwiftUI
import PhotoCore

/// Begrüßung: aus der Karte wird dein Satz.
struct WelcomeView: View {
    @Environment(\.dynamicTypeSize) private var schriftgrad
    let onNext: () -> Void

    var body: some View {
        GeometryReader { geo in
            let ganz = geo.size.height + geo.safeAreaInsets.top + geo.safeAreaInsets.bottom
            let voll = schriftgrad.isAccessibilitySize ? 250 : min(520, ganz * 0.6)
            let faktor = voll / 520
            // In größter Schrift beginnt das Tuch unter der Statusleiste: Oben fällt nur leeres Tuch weg, höchstens bis kurz vor die Karte.
            // Sonst läuft es bis zum oberen Rand des Bildschirms.
            let versatz = schriftgrad.isAccessibilitySize ? min(geo.safeAreaInsets.top, 60 * faktor) : 0
            let hoehe = voll - versatz
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Tischtuch()
                        .overlay(alignment: .top) {
                            if !schriftgrad.isAccessibilitySize { statusruhe(geo.safeAreaInsets.top) }
                        }
                        .overlay(alignment: .top) {
                            Beispieltisch(seite: .einstieg)
                                .scaleEffect(faktor, anchor: .top)
                                .offset(y: -versatz)
                                .frame(height: hoehe, alignment: .top)
                        }
                        .frame(height: hoehe)
                        .clipped()
                    texte
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .ignoresSafeArea(edges: schriftgrad.isAccessibilitySize ? [] : .top)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(T("common.next"), action: onNext)
                .buttonStyle(.primary)
                .padding(.horizontal, 24)
                .padding(.vertical, 10)
                .background(Farbe.grund.ignoresSafeArea(edges: .bottom))
                .accessibilityIdentifier("welcome.next")
        }
        .seitengrund()
    }

    /// Hinter Uhr und Akku ist das Tuch glatt, die Linien beginnen weich darunter.
    private func statusruhe(_ oben: CGFloat) -> some View {
        VStack(spacing: 0) {
            Farbe.tuch.frame(height: max(oben, 0))
            LinearGradient(colors: [Farbe.tuch, Farbe.tuch.opacity(0)], startPoint: .top, endPoint: .bottom).frame(height: 24)
        }
        .accessibilityHidden(true)
    }

    private var texte: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("q.welcome.title"))
                .schrift(34, .semibold, .largeTitle)
                .foregroundStyle(Farbe.tinte)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Text(T("q.welcome.sub")).font(.body).foregroundStyle(Farbe.tinte)
            Text(T("q.welcome.free")).font(.subheadline).foregroundStyle(Farbe.neben)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 24)
        .padding(.vertical, 22)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// „Was ist dir beim Essengehen wichtig?“: drei Teller auf dem Tisch, einer davon ist deiner.
struct GoalWelcomeView: View {
    @Environment(\.dynamicTypeSize) private var schriftgrad
    @Environment(\.accessibilityReduceMotion) private var wenigBewegung
    @State private var goal = OnboardingStore.load()["goal"].flatMap(DinerGoal.init(rawValue:))
    let onNext: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Seitentitel(titel: T("q.goal.title"), satz: schriftgrad.isAccessibilitySize ? nil : T("q.goal.sub"))
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 20)
                if schriftgrad.isAccessibilitySize {
                    liste.padding(.horizontal, 24)
                } else {
                    tisch
                    Text(goal?.subtitle ?? T("q.goal.pick"))
                        .font(.body)
                        .foregroundStyle(goal == nil ? Farbe.neben : Farbe.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .topLeading)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 20)
                        .accessibilityHidden(true)
                }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(T("common.next"), action: weiter)
                .buttonStyle(.primary)
                .disabled(goal == nil)
                .padding(.horizontal, 24)
                .padding(.vertical, 10)
                .background(Farbe.grund.ignoresSafeArea(edges: .bottom))
        }
        .seitengrund()
    }

    /// Mitte und Größe je Teller auf 393 pt Breite.
    private func platz(_ ziel: DinerGoal) -> (x: CGFloat, y: CGFloat) {
        switch ziel {
        case .lighter: return (108, 92)
        case .muscle: return (292, 178)
        case .balanced: return (112, 268)
        }
    }

    private var tisch: some View {
        GeometryReader { geo in
            let faktor = geo.size.width / 393
            ZStack {
                Tischtuch()
                if let goal {
                    Besteck(durchmesser: 148).position(x: platz(goal).x * faktor, y: platz(goal).y)
                }
                ForEach(DinerGoal.allCases) { ziel in
                    teller(ziel).position(x: platz(ziel).x * faktor, y: platz(ziel).y)
                }
            }
        }
        .frame(height: 360)
        .clipped()
    }

    private func teller(_ ziel: DinerGoal) -> some View {
        Button { waehle(ziel) } label: {
            Teller(durchmesser: 148, gewaehlt: ziel == goal) {
                VStack(spacing: 3) {
                    Tellertext(text: ziel.title, groesse: 17, breite: 112)
                    Text(ziel.shortReason)
                        .font(.system(size: 13))
                        .foregroundStyle(Farbe.grauAufWeiss)
                        .lineLimit(1)
                        // Nie unter 11 Punkt.
                        .minimumScaleFactor(0.85)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(ziel.title + ". " + ziel.subtitle)
        .accessibilityAddTraits(ziel == goal ? .isSelected : [])
    }

    /// In größter Schrift als Liste, damit jede Erklärung ganz zu lesen ist.
    private var liste: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(DinerGoal.allCases) { ziel in
                Haarlinie()
                Button { waehle(ziel) } label: {
                    HStack(alignment: .top, spacing: 14) {
                        Wahlkreis(an: ziel == goal)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(ziel.title).font(.body.weight(.semibold)).foregroundStyle(Farbe.tinte)
                            Text(ziel.subtitle).font(.body).foregroundStyle(Farbe.neben)
                        }
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(ziel == goal ? .isSelected : [])
            }
        }
    }

    private func waehle(_ ziel: DinerGoal) {
        Haptics.tick()
        withAnimation(wenigBewegung ? nil : Animation.easeInOut(duration: 0.3)) { goal = ziel }
    }

    private func weiter() {
        guard let goal else { return }
        var answers = OnboardingStore.load()
        answers["goal"] = goal.rawValue
        OnboardingStore.save(answers)
        onNext()
    }
}
