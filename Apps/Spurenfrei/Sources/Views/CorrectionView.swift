import SwiftUI
import PhotoCore

/// Gelesenen Text berichtigen: eine Zutat pro Zeile, dazu der Spuren-Satz. Danach prüft das iPhone neu,
/// ohne neues Foto und ohne KI. Die Liste gilt nur als ganz gelesen, wenn der Nutzer das ausdrücklich bestätigt.
struct CorrectionView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let photo: UIImage?
    let analysis: AllergenAnalysis
    /// `false`: Es ließ sich nicht sichern. Das Blatt bleibt mit dem Getippten offen.
    let onSave: (AllergenAnalysis) -> Bool

    @State private var text = ""
    @State private var traces = ""
    @State private var checkedWhole = false
    @State private var notSaved = false

    /// Schon etwas geändert? Dann geht es nicht still verloren (`keepsDraft`). Getestet.
    static func hasDraft(_ analysis: AllergenAnalysis, text: String, traces: String, checkedWhole: Bool) -> Bool {
        checkedWhole || text != analysis.ingredientText || traces != analysis.tracesForEditing
    }

    var body: some View {
        NavigationStack {
            Form {
                if let photo {
                    Section {
                        Image(uiImage: photo)
                            .resizable().scaledToFit()
                            .frame(maxHeight: 220)
                            .frame(maxWidth: .infinity)
                            .accessibilityHidden(true)
                    } footer: {
                        Text(T("correct.photo"))
                    }
                }
                Section {
                    TextEditor(text: $text)
                        .frame(minHeight: 200)
                        .font(theme.font(.body))
                } header: {
                    Text(T("correct.ingredients"))
                } footer: {
                    Text(T("correct.ingredients.footer"))
                }
                Section(T("correct.traces")) {
                    TextField(T("correct.traces.placeholder"), text: $traces, axis: .vertical)
                }
                Section {
                    Toggle(T("correct.whole"), isOn: $checkedWhole)
                } footer: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("correct.whole.footer"))
                        if analysis.correctionNeedsCare(appLanguage: AllergenAnalysis.appLanguage) {
                            Text(T("correct.foreign.footer"))
                        }
                    }
                }
            }
            .navigationTitle(T("correct.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("correct.save")) {
                        let new = analysis.corrected(text: text, traces: traces, checkedWhole: checkedWhole)
                        guard onSave(new) else {
                            notSaved = true
                            return
                        }
                        Haptics.success()
                        dismiss()
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .keepsDraft(Self.hasDraft(analysis, text: text, traces: traces, checkedWhole: checkedWhole))
            .saveAlert($notSaved)
            .onAppear {
                text = analysis.ingredientText
                // Lauf 6 (M7): ohne Übersetzung das Original, damit ein gelesener Spuren-Satz nie leer im Feld steht.
                traces = analysis.tracesForEditing
                checkedWhole = false
            }
        }
    }
}
