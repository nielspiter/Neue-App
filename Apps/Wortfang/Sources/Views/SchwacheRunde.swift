import SwiftUI
import PhotoCore

/// Abschluss einer Runde, in der höchstens die Hälfte auf Anhieb saß (neue Gestaltung): genau die Wörter, die morgen wiederkommen,
/// zum Ansehen und Anhören, und als erster Knopf die freiwillige Wiederholung.
struct SchwacheRunde: View {
    let fehler: [WordCard]
    let neuSitzend: Int
    let richtig: Int
    let gesamt: Int
    let stand: Tagesstand
    /// Nur ein Ort der Tagesrunde.
    var teil = false
    let onExtra: () -> Void
    let onClose: () -> Void

    /// Ab wann eine Runde als schwach gilt.
    nonisolated static func gilt(richtig: Int, gesamt: Int) -> Bool { gesamt > 0 && richtig * 2 <= gesamt }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(TN("round.weak.title", fehler.count)).schrift(.kopf).foregroundStyle(Stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: 2) {
                    absatz(T("round.done.score", richtig, gesamt))
                    if neuSitzend > 0 { absatz(TN("round.done.known", neuSitzend)) }
                    if teil {
                        if stand.zahl > 0 { absatz(TN("round.part.left", stand.zahl)) }
                    } else if !stand.fertig { absatz(T("round.done.more", stand.gemacht, stand.ziel)) }
                }
                .padding(.top, 6)
                WortKacheln(woerter: fehler, spalten: 3) { word in
                    bild(word)
                } text: { word in
                    VStack(alignment: .leading, spacing: 1) {
                        Text(word.display.gesetzt).schrift(.textStark).foregroundStyle(Stil.tinte)
                        Text(word.translation.gesetzt).schrift(.notiz).foregroundStyle(Stil.leise)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityElement(children: .combine)
                }
                .padding(.top, 22)
            }
            .padding(.horizontal, Stil.rand)
            .padding(.top, 5)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 2) {
                Button(TN("round.extra.link", fehler.count), action: onExtra).buttonStyle(WortTaste())
                Button(T("round.done.close"), action: onClose).buttonStyle(WortLinkTaste())
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
            .festerFuss()
        }
    }

    /// Antippen spricht das Wort.
    private func bild(_ word: WordCard) -> some View {
        Button { Aussprache.shared.sprich(word.display, sprache: word.language) } label: {
            WortAusschnitt(word: word)
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: "speaker.wave.2")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Stil.schildSchrift)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(Color.white))
                        .padding(6)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("word.speak.a11y", word.display.gesetzt))
    }

    private func absatz(_ text: String) -> some View {
        Text(text).schrift(.text).foregroundStyle(Stil.leise).fixedSize(horizontal: false, vertical: true)
    }
}
