import SwiftUI
import PhotoCore

/// Erste Frage: Welche Sprache? Ein Apfel mit seinem Schild, darunter acht ruhige Zeilen, in jeder heißt der Apfel anders.
/// Ein Tipp genügt: Das Wort erscheint im Schild, dann geht es weiter. Die übrigen Fragen stellt der Kern.
struct SprachFrageView: View {
    /// Zuvor gewählte Sprache (nach „Zurück“).
    let bisher: String?
    let onWahl: (String) -> Void
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @State private var gewaehlt: String?
    @State private var unterwegs = false

    /// Gilt nur, solange der Fragebogen läuft. „learn.“: „Alle Daten löschen“ nimmt den Schlüssel mit.
    nonisolated static let storageKey = "learn.languageAsked"
    private static let wortID = "supermarkt.apfel"
    private static let formen: [String: [String]] = {
        let woerter = Startpaket.laden()?.scenes.flatMap(\.words) ?? []
        return woerter.first { $0.id == wortID }?.f ?? [:]
    }()

    init(bisher: String?, onWahl: @escaping (String) -> Void) {
        self.bisher = bisher
        self.onWahl = onWahl
        _gewaehlt = State(initialValue: bisher)
    }

    private var gross: Bool { schriftgroesse.isAccessibilitySize }

    /// „la mela“, „der Apfel“, „jabłko“.
    nonisolated static func beispiel(_ form: [String]?) -> String {
        guard let form, form.count >= 2 else { return "" }
        return WordCard.join(form[0], form[1]).gesetzt
    }

    private func wort(_ code: String) -> String { Self.beispiel(Self.formen[code]) }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("q.target.title")).schrift(.kopf).foregroundStyle(Stil.tinte)
                            .accessibilityAddTraits(.isHeader)
                        Text(T("q.target.sub")).schrift(.notiz).foregroundStyle(Stil.leise)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Stil.rand)
                    .padding(.top, 5)
                    .padding(.bottom, 14)
                    foto.frame(minHeight: 150, maxHeight: gross ? 170 : 300)
                    VStack(spacing: 0) {
                        ForEach(AppSprache.supported, id: \.self) { code in zeile(code) }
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

    /// Leere Lücke, bis eine Sprache gewählt ist.
    private var foto: some View {
        let lage = StartBild.lage(Self.wortID) ?? CGPoint(x: 0.5, y: 0.5)
        let umfang = StartBild.umfang(Self.wortID) ?? CGSize(width: 0.1, height: 0.1)
        let text = wort(gewaehlt ?? Lernsprache.standard)
        let zustand: SchildZustand = gewaehlt == nil ? .leer : .wort
        let schild = Schild(id: Self.schildID, text: text, lage: lage, umfang: umfang, zustand: zustand)
        return SzenenFoto(bild: StartBild.bild("supermarkt"), schilder: [schild],
                          ausschnitt: .mitte(CGPoint(x: lage.x, y: lage.y - 0.05), zoom: 1.35), schrift: gross ? 24 : 19,
                          nachbarn: Self.nachbarn)
    }

    private static let schildID = UUID()

    /// Milch, Brot und Käse daneben: Das Schild des Apfels liegt nicht darauf.
    private static let nachbarn: [CGRect] = {
        let andere = StartBild.lagen.filter { $0.key.hasPrefix("supermarkt.") && $0.key != wortID && $0.value.count == 4 }
        return andere.values.map { CGRect(x: $0[0] - $0[2] / 2, y: $0[1] - $0[3] / 2, width: $0[2], height: $0[3]) }
    }()

    private func zeile(_ code: String) -> some View {
        let aktiv = gewaehlt == code
        return Button { waehle(code) } label: {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    name(code).fixedSize()
                    Spacer(minLength: 0)
                    beispielText(code, aktiv: aktiv).fixedSize()
                }
                VStack(alignment: .leading, spacing: 2) {
                    name(code)
                    beispielText(code, aktiv: aktiv)
                }
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(minHeight: 47)
            .overlay(alignment: .bottom) { if code != AppSprache.supported.last { Haarlinie() } }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Lernsprache.name(code) + ", " + AppSprache.nativeName(code))
        .accessibilityAddTraits(aktiv ? .isSelected : [])
    }

    private func name(_ code: String) -> some View {
        Text(Lernsprache.name(code)).schrift(.textStark).foregroundStyle(Stil.tinte)
    }

    private func beispielText(_ code: String, aktiv: Bool) -> some View {
        Text(wort(code)).schrift(aktiv ? .textStark : .text).foregroundStyle(aktiv ? Stil.tinte : Stil.leise)
    }

    private func waehle(_ code: String) {
        guard !unterwegs else { return }
        unterwegs = true
        Haptics.tick()
        withAnimation(.easeInOut(duration: Motion.select)) { gewaehlt = code }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 450_000_000)
            onWahl(code)
        }
    }
}
