import SwiftUI
import SwiftData
import PhotoCore

/// Maßstab der Dose, wenn es keine Grenze gibt: immer etwas größer als das Gegessene, damit nichts hinausragt.
enum BoxScale {
    static func open(_ total: Double) -> Double { max(total, 100) * 1.25 }
}

/// Kann die App gerade auswerten? Ohne Adresse des Vermittlers gibt es kein Ergebnis, auch kein Beispiel als eigenes.
enum Availability {
    static func canAnalyze(hasAddress: Bool, isDemo: Bool) -> Bool { hasAddress || isDemo }

    /// Das Beispiel-Ergebnis gibt es nur für automatische Bildschirmfotos.
    static func demoResult(isShot: Bool, load: () -> Data?) -> Data? { isShot ? load() : nil }
}

extension LabelValues {
    /// Was sich nicht mit den Kohlenhydraten verträgt, z. B. „23 g Zuckeralkohole“.
    func partsText(factor: Double) -> String {
        [(minusFiber, T("macro.fiber")), (max(sugarAlcohols, erythritol, 0), T("label.polyols.all")), (minusAllulose, T("label.allulose"))]
            .filter { $0.0 > 0 }.map { T("unit.g", ($0.0 * factor).fine) + " " + $0.1 }.joined(separator: " + ")
    }

    /// Rechenweg in einer Zeile: „26 − 23 : 2 (Maltit) = 14,5 g“.
    func steps(name: String?) -> String {
        var text = carbs.fine
        if minusFiber > 0 { text += " − \(minusFiber.fine) (\(T("macro.fiber")))" }
        if minusErythritol > 0 { text += " − \(minusErythritol.fine) (\(T("label.erythritol")))" }
        if otherSugarAlcohols > 0 {
            let known = (name ?? "").trimmingCharacters(in: .whitespaces)
            // Neben Erythrit nennt die KI nur einen Namen; der gehört dann nicht sicher zum Rest.
            let title = known.isEmpty || minusErythritol > 0 ? T("label.polyols") : known
            text += " − \(otherSugarAlcohols.fine) : 2 (\(title))"
        }
        if minusAllulose > 0 { text += " − \(minusAllulose.fine) (\(T("label.allulose")))" }
        return text + " = " + T("unit.g", net.fine)
    }
}

extension KetoMeal {
    /// Betrag in einer Zeile: Schätzungen ganz mit „≈“, abgelesene und eigene Werte mit einer Nachkommastelle.
    var netText: String { isEstimate ? T("unit.g.approx", netCarbs.whole) : T("unit.g", netCarbs.fine) }
}

extension ModelContext {
    /// Speichern; `false`, wenn es nicht ging. Dann ist auch die Änderung zurückgenommen.
    @MainActor
    func commit() -> Bool { Storage.commit(save: { try save() }, undo: { rollback() }) }
}

extension View {
    func saveFailedAlert(_ isPresented: Binding<Bool>) -> some View {
        alert(T("save.failed.title"), isPresented: isPresented) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("save.failed"))
        }
    }
}

/// Statt Kamera oder Beschreiben, solange keine Auswertung eingerichtet ist.
struct UnavailableView: View {
    let onManual: () -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Spacer()
                Button(action: onClose) { RoundGlyph(systemImage: "xmark") }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.close"))
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    PageTitle(T("off.title"))
                    Text(T("off.body")).font(.body).foregroundStyle(Tone.text)
                    Button(T("manual.title"), action: onManual).buttonStyle(MainButtonStyle()).padding(.top, 10)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, Metric.margin)
        .padding(.top, 8)
        .pageGround()
    }
}

/// Wartezeit bei einer beschriebenen Mahlzeit. „Abbrechen“ führt zurück zum Satz, nicht in die Kamera.
struct EstimatingView: View {
    let text: String
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            ProgressView().controlSize(.large).tint(Tone.ink)
            Text(T("scan.step.2")).font(.title3.weight(.semibold)).foregroundStyle(Tone.text)
            Text(text).font(.body).foregroundStyle(Tone.mute).lineLimit(4).multilineTextAlignment(.center)
            Spacer()
            Button(T("common.cancel"), action: onCancel).buttonStyle(SoftButtonStyle())
        }
        .padding(.horizontal, Metric.margin)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Tone.ground.ignoresSafeArea())
    }
}
