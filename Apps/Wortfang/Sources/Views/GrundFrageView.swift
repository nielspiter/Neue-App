import SwiftUI
import PhotoCore

/// Zweite Frage: Wofür lernst du? Aufgebaut wie die Sprachfrage: ein Foto mit einem Schild, darunter fünf gleich hohe Zeilen.
/// Ein Tipp genügt, dann geht es mit den Fragen des Kerns weiter.
struct GrundFrageView: View {
    /// Zuvor gewählte Antwort (nach „Zurück“).
    let bisher: String?
    /// Gewählte Lernsprache für das Schild im Foto.
    let sprache: String
    let onWahl: (String) -> Void
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @State private var gewaehlt: String?
    @State private var unterwegs = false

    /// Gilt nur, solange der Fragebogen läuft. „learn.“: „Alle Daten löschen“ nimmt den Schlüssel mit.
    nonisolated static let storageKey = "learn.reasonAsked"
    private static let wortID = "bahnhof.koffer"
    private static let schildID = UUID()
    /// „la maleta“, „der Koffer“ … je Lernsprache.
    private static let formen: [String: [String]] = {
        let woerter = Startpaket.laden()?.scenes.flatMap(\.words) ?? []
        return woerter.first { $0.id == wortID }?.f ?? [:]
    }()

    init(bisher: String?, sprache: String, onWahl: @escaping (String) -> Void) {
        self.bisher = bisher
        self.sprache = sprache
        self.onWahl = onWahl
        _gewaehlt = State(initialValue: bisher)
    }

    private var gross: Bool { schriftgroesse.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("q.reason.title")).schrift(.kopf).foregroundStyle(Stil.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.horizontal, Stil.rand)
                        // Platz für den Zurück-Knopf darüber.
                        .padding(.top, 62)
                        .padding(.bottom, 14)
                    foto.frame(minHeight: gross ? 150 : 200, maxHeight: gross ? 170 : 320)
                    VStack(spacing: 0) {
                        ForEach(AppRecipe.gruende) { grund in zeile(grund) }
                    }
                    .padding(.horizontal, Stil.rand)
                    .padding(.top, 6)
                    .padding(.bottom, 12)
                }
                .frame(minHeight: geo.size.height, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .wortGrund()
        .unterUhr()
    }

    /// Der Koffer am Bahnsteig mit seinem Wort in der eben gewählten Sprache.
    private var foto: some View {
        let lage = StartBild.lage(Self.wortID) ?? CGPoint(x: 0.5, y: 0.8)
        let umfang = StartBild.umfang(Self.wortID) ?? CGSize(width: 0.15, height: 0.3)
        let text = SprachFrageView.beispiel(Self.formen[sprache])
        let schilder = text.isEmpty ? [] : [Schild(id: Self.schildID, text: text, lage: lage, umfang: umfang, zustand: .wort)]
        return SzenenFoto(bild: StartBild.bild("bahnhof"), schilder: schilder,
                          ausschnitt: .mitte(CGPoint(x: 0.42, y: 0.75), zoom: 1), schrift: gross ? 24 : 19)
    }

    private func zeile(_ grund: OnboardingOption) -> some View {
        let aktiv = gewaehlt == grund.id
        return Button { waehle(grund.id) } label: {
            HStack(spacing: 14) {
                Image(systemName: grund.systemImage ?? "circle")
                    .font(.system(size: 22))
                    .frame(width: 30)
                    .accessibilityHidden(true)
                Text(grund.title).schrift(.textStark)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if aktiv { Image(systemName: "checkmark").font(.system(size: 17, weight: .semibold)).accessibilityHidden(true) }
            }
            .foregroundStyle(Stil.tinte)
            .frame(minHeight: 64)
            .overlay(alignment: .bottom) { if grund.id != AppRecipe.gruende.last?.id { Haarlinie() } }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(aktiv ? .isSelected : [])
    }

    private func waehle(_ id: String) {
        guard !unterwegs else { return }
        unterwegs = true
        Haptics.tick()
        withAnimation(.easeInOut(duration: Motion.select)) { gewaehlt = id }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 300_000_000)
            onWahl(id)
        }
    }
}
