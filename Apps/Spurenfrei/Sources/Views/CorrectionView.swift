import SwiftUI
import PhotoCore

/// Gelesenen Text berichtigen: eine Zutat pro Zeile, dazu der Spuren-Satz. Danach prüft das iPhone neu,
/// ohne neues Foto und ohne KI.
struct CorrectionView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let photo: UIImage?
    let analysis: AllergenAnalysis
    let onSave: (AllergenAnalysis) -> Void

    @State private var text = ""
    @State private var traces = ""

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
            }
            .navigationTitle(T("correct.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("correct.save")) {
                        onSave(analysis.corrected(text: text, traces: traces))
                        Haptics.success()
                        dismiss()
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                text = analysis.ingredientText
                traces = analysis.tracesStatement
            }
        }
    }
}
