import SwiftUI
import PhotoCore

/// Persönlicher Plan nach dem Fragebogen: dasselbe Frühstück in der gewählten Sprache, darunter, was die Schilder bedeuten
/// (weiß = gelernt wird, rot = fehlt heute, Ring = sitzt), und was gratis ist.
struct PlanView: View {
    let answers: OnboardingAnswers
    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @Environment(CoreServices.self) private var core

    private var target: String {
        let code = answers["target"] ?? Lernsprache.standard
        return AppSprache.supported.contains(code) ? code : Lernsprache.standard
    }

    private var minutes: Int { answers.int("minutes") ?? 10 }
    private var gross: Bool { schriftgroesse.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("plan.title", Lernsprache.name(target))).schrift(.kopf).foregroundStyle(Stil.tinte)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("me.minutes.daily", minutes) + ". " + TN("plan.rounds", Tagesziel.runden(minuten: minutes)))
                        .schrift(.text)
                        .foregroundStyle(Stil.leise)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Stil.rand)
                .padding(.top, 5)
                .padding(.bottom, 14)
                BeispielFoto(szene: "fruehstueck", zustand: ["uovo": .wort, "piatto": .wort, "forchetta": .leer], sprache: target,
                             ausschnitt: .mitte(CGPoint(x: 0.5, y: 0.6), zoom: 1), schrift: Schildschrift.groesse(schriftgroesse))
                    // Größte Schrift: Das Foto gibt nach, damit der erste Schritt ganz zu sehen ist.
                    .frame(height: gross ? 180 : 250)
                VStack(alignment: .leading, spacing: 0) {
                    schritt(.wort, T("plan.step1.title"), T("plan.step1.body"))
                    Haarlinie()
                    schritt(.leer, T("plan.step2.title"), T("plan.step2.body"))
                    Haarlinie()
                    schritt(.richtig, T("plan.step3.title"), T("plan.step3.body"))
                    Text(T("paywall.free")).schrift(.notiz).foregroundStyle(Stil.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 6)
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .padding(.horizontal, Stil.rand)
                .padding(.top, 8)
            }
            .padding(.bottom, 20)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            // Auch in der größten Schrift gleich zu sehen.
            VStack(spacing: 0) {
                Button(T("plan.photo")) {
                    core.wantsImmediateScan = true
                    onContinue()
                }
                .buttonStyle(WortTaste())
                Button(T("plan.start"), action: onContinue).buttonStyle(WortLinkTaste())
            }
            .festerFuss()
        }
        .wortGrund()
        .unterUhr()
    }

    /// Dasselbe Ei wie im Foto darüber.
    private var beispielWort: String {
        let form = BeispielSzenen.szene("fruehstueck")?.woerter.first { $0.id == "uovo" }?.f[target] ?? []
        return form.count >= 2 ? WordCard.join(form[0], form[1]).gesetzt : ""
    }

    private func schritt(_ zustand: SchildZustand, _ titel: String, _ text: String) -> some View {
        let anordnung = gross
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 14))
        return anordnung {
            SchildZeichen(zustand: zustand, wort: beispielWort).frame(width: gross ? nil : 72)
            VStack(alignment: .leading, spacing: 2) {
                Text(titel).schrift(.textStark).foregroundStyle(Stil.tinte)
                Text(text).schrift(.notiz).foregroundStyle(Stil.leise)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Ein Schild ohne Foto, als Erklärung neben einem Satz: weiß mit Wort, rot und leer oder weiß mit Haken.
struct SchildZeichen: View {
    let zustand: SchildZustand
    let wort: String

    var body: some View {
        let form = RoundedRectangle(cornerRadius: 7, style: .continuous)
        Group {
            switch zustand {
            case .leer:
                form.fill(Stil.fehlt)
                    .frame(width: 64, height: 30)
                    .overlay(alignment: .bottom) { Capsule().fill(Color.white).frame(width: 42, height: 2).padding(.bottom, 8) }
            default:
                HStack(spacing: 4) {
                    Text(wort)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Stil.schildSchrift)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    if zustand == .richtig {
                        Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundStyle(Stil.schildHaken)
                    }
                }
                    .padding(.horizontal, 8)
                    .frame(minWidth: 64, minHeight: 30)
                    .background(form.fill(Color.white))
                    .overlay(form.strokeBorder(Stil.rahmen, lineWidth: 1))
            }
        }
        .accessibilityHidden(true)
    }
}
