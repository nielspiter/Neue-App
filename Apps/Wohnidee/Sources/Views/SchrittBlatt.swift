import SwiftUI
import UIKit
import PhotoCore

/// Ein Schritt zum Ansehen: worauf es ankommt, Suchwörter zum Kopieren, eigene Maße und Notizen. „Bearbeiten“ öffnet alles andere.
struct SchrittBlatt: View {
    let target: StepTarget
    let onChange: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var note: String
    @State private var isEditing = false
    @State private var isCopied = false
    /// Der Schritt wurde im Bearbeiten gelöscht: nichts mehr speichern, seine Nummer gehört jetzt dem nächsten.
    @State private var isGone = false

    init(target: StepTarget, onChange: @escaping () -> Void) {
        self.target = target
        self.onChange = onChange
        _note = State(initialValue: SchrittBlatt.change(target)?.note ?? "")
    }

    private static func change(_ target: StepTarget) -> InteriorProposal.Change? {
        guard let index = target.index, let changes = target.room.proposal?.changes, changes.indices.contains(index) else { return nil }
        return changes[index]
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                RundKnopf(symbol: "xmark", label: coreText("common.close")) { dismiss() }
                Spacer(minLength: 12)
                Button(T("step.change")) {
                    saveNote()
                    isEditing = true
                }
                .font(Grundriss.body)
                .foregroundStyle(Grundriss.ink)
                .frame(minHeight: PremiumMetrics.tapTarget)
                .buttonStyle(.plain)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .accessibilityIdentifier("step.change")
            }
            .padding(.horizontal, Grundriss.gutter)
            .padding(.top, 16)
            .padding(.bottom, 8)
            ScrollView {
                if !isGone, let change = Self.change(target) { page(change) }
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .grundrissScreen()
        .onDisappear(perform: saveNote)
        .sheet(isPresented: $isEditing) {
            StepEditor(target: target, onDone: edited, onDelete: {
                isGone = true
                dismiss()
            })
        }
    }

    private func page(_ change: InteriorProposal.Change) -> some View {
        VStack(alignment: .leading, spacing: 28) {
            VStack(alignment: .leading, spacing: 6) {
                GrundrissTitle(title: change.title)
                Text(price(change)).font(Grundriss.body).foregroundStyle(Grundriss.mute)
            }
            VStack(alignment: .leading, spacing: 6) {
                if !change.detail.isEmpty {
                    Abschnitt(T("step.look"))
                    Text(change.detail).font(Grundriss.body)
                }
                Text(change.facts).font(Grundriss.note).foregroundStyle(Grundriss.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            if change.isPurchase { search(change.title) }
            VStack(alignment: .leading, spacing: 8) {
                Abschnitt(T("step.own"))
                TextField(T("step.own.placeholder"), text: $note, axis: .vertical)
                    .font(Grundriss.body)
                    .lineLimit(1...6)
                    .padding(16)
                    .frame(minHeight: 54)
                    .grundrissBox()
                    .accessibilityLabel(T("step.own"))
                    .accessibilityIdentifier("step.own")
            }
        }
        .padding(.horizontal, Grundriss.gutter)
        .padding(.top, 8)
        .padding(.bottom, PremiumMetrics.section)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func price(_ change: InteriorProposal.Change) -> String {
        if let paid = change.paid { return T("step.paid.v", paid.euro) }
        return change.isPurchase ? T("step.estimated", change.priceText) : change.priceText
    }

    /// Die App öffnet selbst keinen Shop: Die Wörter gehen nur in die Zwischenablage.
    private func search(_ words: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Abschnitt(T("step.search"))
            AdaptiveRow(alignment: .center, spacing: 12) {
                Text(words).font(Grundriss.body).textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button {
                    UIPasteboard.general.string = words
                    Haptics.success()
                    isCopied = true
                } label: {
                    Text(isCopied ? T("step.copied") : T("step.copy")).font(Grundriss.strong)
                        .frame(minHeight: PremiumMetrics.tapTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .fixedSize()
                .accessibilityIdentifier("step.copy")
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .grundrissBox()
            Text(T("step.search.d")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func edited() {
        note = Self.change(target)?.note ?? ""
        isCopied = false
        onChange()
    }

    private func saveNote() {
        guard !isGone, let index = target.index, var change = Self.change(target) else { return }
        let clean = note.trimmingCharacters(in: .whitespacesAndNewlines)
        guard clean != change.note ?? "" else { return }
        change.note = clean.isEmpty ? nil : clean
        target.room.replaceStep(at: index, with: change)
        onChange()
    }
}

/// Kommt beim Abhaken, wenn der Schritt etwas kostet: einmal nach dem bezahlten Preis fragen. Das Feld darf leer bleiben.
struct BezahltBlatt: View {
    let target: StepTarget
    /// Nach dem Festhalten; erst hier wird abgehakt. Abbrechen lässt alles, wie es war.
    let onDone: () -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var amount = ""

    private var change: InteriorProposal.Change? {
        guard let index = target.index, let changes = target.room.proposal?.changes, changes.indices.contains(index) else { return nil }
        return changes[index]
    }

    var body: some View {
        VStack(spacing: 0) {
            Kopfleiste(leading: .init(title: T("common.cancel")) { dismiss() }).padding(.top, 16)
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    GrundrissTitle(title: T("paid.title"), font: Grundriss.name)
                    if let change {
                        Text(T("paid.d", change.title, change.priceText)).font(Grundriss.body).foregroundStyle(Grundriss.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    HStack(spacing: 8) {
                        TextField("", text: $amount)
                            .keyboardType(.numberPad)
                            .accessibilityLabel(T("paid.title"))
                            .accessibilityIdentifier("paid.amount")
                        Text("€").foregroundStyle(Grundriss.mute).accessibilityHidden(true)
                    }
                    .font(.custom(Grundriss.regularFont, size: 34, relativeTo: .title))
                    .padding(.horizontal, 16)
                    .frame(minHeight: 72)
                    .grundrissBox()
                    .padding(.top, 12)
                    Text(T("paid.optional")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.top, 4)
                .frame(maxWidth: .infinity, alignment: .leading)
                .rollEnde()
                .padding(.bottom, 12)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .festerFuss {
            Button(T("plan.tick")) {
                if let index = target.index { target.room.recordPrice(StepEditor.amount(amount), at: index) }
                dismiss()
                onDone()
            }
            .buttonStyle(.grundrissDone)
            .accessibilityIdentifier("paid.done")
        }
        .grundrissScreen()
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.medium, .large])
        .onAppear { if UserDefaults.standard.string(forKey: "shotStart") == "bezahlt" { amount = "240" } }
    }
}
