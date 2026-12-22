import SwiftUI
import PhotoCore

/// Eigenes Wissen eintragen (Marke, Stempel, Material, Maße, Herkunft) und das Stück neu einschätzen lassen.
/// Nutzt das gespeicherte Foto und die Belegfotos; es wird kein neues Foto gebraucht.
struct RefineSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(CoreServices.self) private var core
    @Bindable var find: Find
    let onSaved: () -> Void

    @State private var mark = ""
    @State private var material = ""
    @State private var size = ""
    @State private var history = ""
    @State private var isWorking = false
    @State private var errorText: String?

    private var facts: String {
        [(T("refine.mark"), mark), (T("refine.material"), material), (T("refine.size"), size), (T("refine.history"), history)]
            .filter { !$0.1.trimmingCharacters(in: .whitespaces).isEmpty }
            .map { "\($0.0): \($0.1.trimmingCharacters(in: .whitespaces))" }
            .joined(separator: "; ")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(T("refine.lead")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                        .listRowBackground(Color.clear).listRowInsets(EdgeInsets())
                }
                Section(T("refine.mark")) {
                    TextField(T("refine.mark.placeholder"), text: $mark, axis: .vertical).listRowBackground(Inv.card)
                }
                Section(T("refine.material")) {
                    TextField(T("refine.material.placeholder"), text: $material).listRowBackground(Inv.card)
                }
                Section(T("refine.size")) {
                    TextField(T("refine.size.placeholder"), text: $size).listRowBackground(Inv.card)
                }
                Section(T("refine.history")) {
                    TextField(T("refine.history.placeholder"), text: $history, axis: .vertical).listRowBackground(Inv.card)
                }
                if let errorText {
                    Section { StatusPunkt(text: errorText, color: Inv.warn) }
                }
                Section {} footer: { Text(T("refine.footer")) }
            }
            .scrollContentBackground(.hidden)
            .background(Inv.paper.ignoresSafeArea())
            .safeAreaInset(edge: .bottom) {
                KnopfLeiste {
                    Button(isWorking ? T("refine.working") : T("refine.run")) { Task { await run() } }
                        .buttonStyle(.primary)
                        .disabled(facts.isEmpty || isWorking || find.photo == nil)
                }
            }
            .navigationTitle(T("refine.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() }.disabled(isWorking) }
            }
            .interactiveDismissDisabled(isWorking)
            .onAppear(perform: prefill)
        }
    }

    private func prefill() {
        guard mark.isEmpty, material.isEmpty, size.isEmpty, history.isEmpty else { return }
        history = find.ownerFacts
    }

    private func run() async {
        guard core.gate.canScan else {
            dismiss()
            core.isPaywallPresented = true
            return
        }
        if let message = FairUse.blockedMessage(core) {
            errorText = message
            return
        }
        guard let photo = find.photo else { return }
        isWorking = true
        errorText = nil
        defer { isWorking = false }
        let images = [photo] + find.evidence.sorted { $0.key < $1.key }.map(\.value).prefix(3)
        let context: [String: String] = ["owner_facts": facts]
        do {
            let result = try await core.analysis.analyze(AntiqueAnalysis.self, imagesJPEG: Array(images), context: context)
            guard result.isUsable else {
                errorText = result.note.isEmpty ? T("refine.unusable") : result.note
                return
            }
            FairUse.recordIfSubscribed(core)
            find.apply(Valuation.stabilized(result))
            find.ownerFacts = facts
            Haptics.success()
            onSaved()
            dismiss()
        } catch {
            errorText = (error as? LocalizedError)?.errorDescription ?? T("refine.failed")
        }
    }
}
