import SwiftUI
import PhotoCore

/// Einordnen – Platz 1 „Vorschlag mit Begründung“ (`entwuerfe/bilder/einordnen-5.jpg`).
/// Eine offene Fahrt pro Blatt: Zweck groß mit Grund („weil: …“), Angaben fürs Finanzamt zum Ändern,
/// unten in Daumenhöhe „Stimmt so“ und die beiden anderen Zwecke; Wischen geht auch. Danach öffnet die nächste offene Fahrt.
struct ClassifyView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var currentID: UUID
    @State private var draft: Trip
    @State private var total: Int = 0
    @State private var done = 0
    @State private var showEditor = false
    @State private var drag: CGFloat = 0
    @FocusState private var focus: Field?

    private enum Field: Hashable { case to, reason, partner }

    init(first: Trip) {
        _currentID = State(initialValue: first.id)
        _draft = State(initialValue: first)
    }

    var body: some View {
        let suggested = store.suggestion(for: draft).purpose
        let basis = store.suggestionBasis(for: draft)
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    WegHeader(title: T("classify.title")) {
                        HStack(spacing: 6) {
                            Text(T("classify.count", min(done + 1, max(total, 1)), max(total, 1)))
                                .weg(.note).monospacedDigit().foregroundStyle(W.mute)
                            Button { dismiss() } label: { WegIcon(kind: .close, size: 20).foregroundStyle(W.fg) }
                                .buttonStyle(.plain)
                                .frame(minWidth: 44, minHeight: 44)
                                .accessibilityLabel(T("common.close"))
                        }
                    }
                    proposal(suggested: suggested, basis: basis)
                        .offset(x: drag)
                        .simultaneousGesture(swipe)
                    Button { showEditor = true } label: {
                        Text(T("classify.allDetails")).weg(.bodyStrong).underline().foregroundStyle(W.fg)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 12)
                .padding(.top, 16)
                .padding(.bottom, 12)
            }
            .scrollDismissesKeyboard(.interactively)
            actions(suggested: suggested)
        }
        .wegScreen()
        .onAppear(perform: start)
        .sheet(isPresented: $showEditor) {
            TripEditorView(mode: .classify(currentTrip ?? draft))
        }
        .onChange(of: store.openTrips.map(\.id)) { _, ids in
            // Woanders eingeordnet (z. B. im ganzen Formular): weiter mit der nächsten offenen Fahrt.
            if !ids.contains(currentID) { advance() }
        }
    }

    private var currentTrip: Trip? { store.openTrips.first { $0.id == currentID } }

    // MARK: Vorschlag

    private func proposal(suggested: Purpose, basis: SuggestionBasis) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(TripText.when(draft)).weg(.note).foregroundStyle(W.mute)
                Spacer(minLength: 8)
                DueBadge(trip: draft)
            }
            Text(routeLine).weg(.rowTitle).monospacedDigit().foregroundStyle(W.fg)
            Text(T(suggested.titleKey)).weg(.hero).foregroundStyle(W.fg)
                .accessibilityLabel(T("classify.purpose.a11y", T(suggested.titleKey)))
            HStack(spacing: 8) {
                Rectangle().fill(W.ac).frame(width: 4)
                Text(T("classify.because", BasisText.long(basis))).weg(.body).foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .fixedSize(horizontal: false, vertical: true)
            Text(T("classify.tax")).weg(.label).foregroundStyle(W.fg).padding(.top, 4)
            VStack(spacing: 0) {
                field(.to, T("classify.field.to"), text: $draft.to, required: suggested == .business)
                if suggested == .business {
                    WegRule(dashed: true)
                    field(.reason, T("classify.field.reason"), text: $draft.reason, required: true)
                    WegRule(dashed: true)
                    field(.partner, T("classify.field.partner"), text: $draft.partner, required: true)
                }
            }
            .overlay(alignment: .top) { WegRule(dashed: true) }
        }
        .padding(14)
        .wegFrame()
    }

    private var routeLine: String {
        let route = TripText.route(draft)
        return draft.distance > 0 ? T("classify.route", route, draft.distance.kmShort) : route
    }

    private func field(_ id: Field, _ title: String, text: Binding<String>, required: Bool) -> some View {
        let missing = required && text.wrappedValue.trimmed.isEmpty
        return HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(title).weg(.note).foregroundStyle(W.mute)
                .frame(minWidth: 64, alignment: .leading)
            TextField(T("classify.field.empty"), text: text)
                .font(W.font(.bodyStrong))
                .foregroundStyle(W.fg)
                .focused($focus, equals: id)
                .submitLabel(.done)
            if missing {
                Text(T("classify.missing")).weg(.noteStrong)
                    .padding(.horizontal, 4)
                    .foregroundStyle(W.onAc2)
                    .background(W.ac2)
            }
            Button { focus = id } label: { WegIcon(kind: .pencil, size: 16, lineWidth: 1.8).foregroundStyle(W.fg) }
                .buttonStyle(.plain)
                .frame(minWidth: 32, minHeight: 32)
                .accessibilityLabel(T("classify.edit.a11y", title))
        }
        .padding(.vertical, 6)
    }

    // MARK: Knöpfe unten

    private func actions(suggested: Purpose) -> some View {
        let others = Purpose.allCases.filter { $0 != suggested }
        return VStack(spacing: 8) {
            Button { confirm(suggested) } label: {
                Text(T("classify.ok"))
                    .weg(.button)
                    .multilineTextAlignment(.center)
            }
            .buttonStyle(WegButtonStyle(kind: .sign))
            HStack(spacing: 8) {
                ForEach(others) { purpose in
                    Button { confirm(purpose) } label: {
                        Text(T(purpose.titleKey)).weg(.bodyStrong).multilineTextAlignment(.center)
                    }
                    .buttonStyle(WegButtonStyle(kind: .frame, compact: true))
                }
            }
            Text(T("classify.swipeHint")).weg(.note).foregroundStyle(W.mute).multilineTextAlignment(.center)
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(W.bg)
    }

    private var swipe: some Gesture {
        DragGesture(minimumDistance: 24)
            .onChanged { value in
                if abs(value.translation.width) > abs(value.translation.height) { drag = value.translation.width }
            }
            .onEnded { value in
                let width = value.translation.width
                withAnimation(.easeOut(duration: 0.2)) { drag = 0 }
                if width > 110 { confirm(.business) } else if width < -110 { confirm(.privat) }
            }
    }

    // MARK: Ablauf

    private func start() {
        total = store.openTrips.count
        done = 0
        prefill()
    }

    /// Vorschlag übernehmen, solange die Fahrt noch keinen Zweck hat (wie im ganzen Formular).
    private func prefill() {
        guard draft.purpose == nil else { return }
        let suggestion = store.suggestion(for: draft)
        if draft.reason.isEmpty { draft.reason = suggestion.reason }
        if draft.partner.isEmpty { draft.partner = suggestion.partner }
    }

    private func confirm(_ purpose: Purpose) {
        guard let original = currentTrip else { advance(); return }
        focus = nil
        var next = draft
        next.purpose = purpose
        if purpose != .business {
            // Reisezweck und Partner gehören nur zu geschäftlichen Fahrten; Vorschlagswerte nicht mitnehmen.
            next.reason = original.reason
            next.partner = original.partner
        }
        next.classifiedTime = Date().timeIntervalSince1970
        if store.update(next, reason: T("reason.classified")) {
            Haptics.success()
            done += 1
            advance()
        }
    }

    private func advance() {
        guard let next = store.openTrips.first else {
            dismiss()
            return
        }
        currentID = next.id
        draft = next
        prefill()
    }
}
