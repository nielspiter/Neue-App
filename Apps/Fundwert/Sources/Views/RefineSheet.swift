import SwiftUI
import PhotoCore

/// Eigene Angaben zum Stück in vier Feldern. Gespeichert und mitgeschickt wird eine Zeile („Marke …: Krone; Material: Porzellan“);
/// beim nächsten Öffnen kommt jede Angabe wieder in ihr Feld, auch wenn die App inzwischen eine andere Sprache zeigt.
struct OwnerFacts: Equatable {
    var mark = ""
    var material = ""
    var size = ""
    var history = ""

    init(mark: String = "", material: String = "", size: String = "", history: String = "") {
        self.mark = mark
        self.material = material
        self.size = size
        self.history = history
    }

    private static let keys = ["refine.mark", "refine.material", "refine.size", "refine.history"]

    /// Steht in den Feldern etwas anderes als gesichert?
    static func geaendert(_ eingabe: String, gegen gesichert: String) -> Bool {
        !eingabe.isEmpty && eingabe != OwnerFacts(parsing: gesichert).text
    }

    var text: String {
        zip(Self.keys, [mark, material, size, history]).compactMap { key, value -> String? in
            let clean = value.trimmingCharacters(in: .whitespacesAndNewlines)
            return clean.isEmpty ? nil : "\(T(key)): \(clean)"
        }.joined(separator: "; ")
    }

    init(parsing text: String) {
        self.init()
        // Beschriftungen aller Sprachen, damit alte Angaben nach einem Sprachwechsel lesbar bleiben.
        let labels: [(label: String, field: Int)] = FundLanguage.options.flatMap { option -> [(label: String, field: Int)] in
            let bundle = BundleCache.shared.bundle(for: option.id)
            return Self.keys.enumerated().map { index, key in
                (label: bundle.localizedString(forKey: key, value: nil, table: nil) + ": ", field: index)
            }
        }
        var fields = ["", "", "", ""]
        var current = 3
        for part in text.components(separatedBy: "; ") {
            var rest = part
            var found = false
            // Frühere Fassungen haben Beschriftungen ineinander geschachtelt („Herkunft: Marke: Krone“): Es zählt die innerste.
            while let match = labels.first(where: { rest.hasPrefix($0.label) }) {
                rest = String(rest.dropFirst(match.label.count))
                current = match.field
                found = true
            }
            guard !rest.isEmpty, !(found && fields[current] == rest) else { continue }
            fields[current] += fields[current].isEmpty ? rest : "; " + rest
        }
        mark = fields[0]
        material = fields[1]
        size = fields[2]
        history = fields[3]
    }
}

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
    @State private var showPaywall = false
    @State private var errorText: String?

    private var facts: String { OwnerFacts(mark: mark, material: material, size: size, history: history).text }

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
                    Section { StatusPunkt(text: errorText, color: Inv.bad) }
                }
                Section {} footer: { Text(T("refine.footer")) }
            }
            .scrollContentBackground(.hidden)
            .background(Inv.paper.ignoresSafeArea())
            .safeAreaInset(edge: .bottom) {
                KnopfLeiste {
                    Button(isWorking ? T("refine.working") : T("refine.run")) { Task { await run() } }
                        .buttonStyle(.haupt)
                        .disabled((facts.isEmpty && !find.beispiel) || isWorking || find.photo == nil)
                }
            }
            .navigationTitle(T("refine.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() }.disabled(isWorking) }
            }
            // Begonnene Angaben gehen nicht durch Wegwischen verloren; „Abbrechen“ bleibt.
            .interactiveDismissDisabled(isWorking || OwnerFacts.geaendert(facts, gegen: find.ownerFacts))
            // Hier im Blatt zeigen: Aus dem Ergebnis heraus läge die Bezahlseite der App sonst unsichtbar hinter dem Ergebnis.
            .fullScreenCover(isPresented: $showPaywall) {
                FundPaywall { showPaywall = false }.environment(core)
            }
            .onAppear(perform: prefill)
        }
    }

    private func prefill() {
        guard mark.isEmpty, material.isEmpty, size.isEmpty, history.isEmpty else { return }
        let saved = OwnerFacts(parsing: find.ownerFacts)
        mark = saved.mark
        material = saved.material
        size = saved.size
        history = saved.history
    }

    private func run() async {
        // Ohne KI-Dienst nichts überschreiben und nichts zählen.
        guard !core.analysis.isDemo else {
            errorText = T("core.error.notConfigured")
            return
        }
        guard core.gate.canScan else {
            showPaywall = true
            return
        }
        if let message = FairUse.blockedMessage(core) {
            errorText = message
            return
        }
        let images = find.sendefotos
        guard !images.isEmpty else { return }
        isWorking = true
        errorText = nil
        defer { isWorking = false }
        let context: [String: String] = facts.isEmpty ? [:] : ["owner_facts": facts]
        do {
            let result = try await core.analysis.analyze(AntiqueAnalysis.self, imagesJPEG: images, context: context)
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
