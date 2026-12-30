import SwiftUI
import PhotoCore

/// Strecke und Zeiten von Hand eintragen oder ändern, dazu freiwillig der Reisetag. Uhrzeiten wie auf der Buchung, also in Ortszeit.
/// Grün ist alles, was sich hier ändern lässt; halbfett steht, was zum Speichern noch fehlt. Nur die Flugzeit rechnet die App selbst.
struct ManualFlightView: View {
    @State var draft: FlightDraft
    /// (Nummer, Gesamtzahl) bei mehreren Strecken.
    let step: (Int, Int)?
    /// Bestehender Flug oder Bordkarte: Nummer und Tag lassen sich hier noch ändern.
    var showsNumber = false
    /// `false`: Es ließ sich nicht sichern. Dann bleibt das Blatt mit allem Getippten offen.
    let onSave: (FlightDraft) -> Bool
    /// Jede Änderung, damit sie einen Abbruch der App übersteht (`HeldEntry`).
    var onEdit: ((FlightDraft) -> Void)? = nil
    @State private var isSaved = false
    @State private var failed = false
    @State private var discards = false
    /// So sah es beim Öffnen aus.
    @State private var opened: FlightDraft?
    @State private var picking: Side?
    @FocusState private var time: TimeSlot?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    enum Side: String, Identifiable {
        case from, to
        var id: String { rawValue }
    }

    #if DEBUG
    @Environment(AppNav.self) private var nav
    #endif

    enum TimeSlot: String, CaseIterable { case departure, arrival, leave, boarding }

    /// Wischen darf nichts Getipptes und nichts Gescanntes verwerfen; dafür gibt es „Abbrechen“.
    static func holdsInput(_ draft: FlightDraft, opened: FlightDraft?) -> Bool { draft.fromPass || isTyped(draft, opened: opened) }

    /// „Abbrechen“ fragt nur, wenn Getipptes verloren ginge.
    static func isTyped(_ draft: FlightDraft, opened: FlightDraft?) -> Bool { draft.isRestored || (opened.map { $0 != draft } ?? false) }

    private var title: String {
        let number = FlightNumber.normalize(draft.number)
        return number.isEmpty ? T("add.manual") : FlightNumber.display(number)
    }

    private var day: String { draft.day.shortDay(in: nil) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HeadInScroll(head: head)
                if draft.fromPass {
                    Text(T("manual.fromPass")).schrift(.t15).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
                }
                route.padding(.top, 16)
                travelDay
            }
            .rand().padding(.bottom, 24).underHead()
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        .scrollDismissesKeyboard(.interactively)
        .pinnedHead(head)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Foot(ground: Palette.sheet) {
                if let blocked = draft.blocked {
                    Text(blocked).schrift(.t13).foregroundStyle(Palette.ink).multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true).padding(.bottom, 10).accessibilityHidden(true)
                }
                Button(T("action.save")) {
                    // Ein zweiter Tipp, während das Blatt schließt, trägt nicht noch einmal ein.
                    guard !isSaved else { return }
                    guard onSave(draft) else { failed = true; return }
                    isSaved = true
                    dismiss()
                }
                .buttonStyle(BlockButtonStyle())
                .disabled(!draft.isValid)
                .accessibilityHint(draft.blocked ?? "")
                .accessibilityIdentifier("saveFlight")
            }
        }
        .sheetLook()
        .onAppear { if opened == nil { opened = draft } }
        .onChange(of: draft) { _, new in onEdit?(new) }
        .saveAlert($failed)
        .confirmationDialog(T("draft.title"), isPresented: $discards, titleVisibility: .visible) {
            Button(T("draft.discard"), role: .destructive) { dismiss() }
            Button(T("draft.keep"), role: .cancel) {}
        }
        #if DEBUG
        .task {
            guard ShotTime.isShot, UserDefaults.standard.string(forKey: "shotQuery") != nil else { return }
            for i in 1..<9 where !nav.sheetSeen {
                try? await Task.sleep(for: .milliseconds(700))
                picking = .to
                try? await Task.sleep(for: .milliseconds(1200 * i))
                if !nav.sheetSeen { picking = nil }
            }
        }
        #endif
        .onChange(of: time) { old, _ in if let old { settle(old) } }
        .interactiveDismissDisabled(Self.holdsInput(draft, opened: opened))
        .sheet(item: $picking) { side in
            AirportPicker(title: T(side == .from ? "manual.from" : "manual.to"), code: side == .from ? $draft.from : $draft.to)
                #if DEBUG
                .onAppear { nav.sheetSeen = true }
                #endif
        }
    }

    private var head: SheetHead {
        SheetHead(title: title, sub: step.map { T("manual.step", $0.0, $0.1) } ?? day, button: T("action.cancel")) {
            if Self.isTyped(draft, opened: opened) { discards = true } else { dismiss() }
        }
    }

    private var route: some View {
        VStack(alignment: .leading, spacing: 0) {
            if showsNumber || draft.fromPass {
                FieldRow(label: T("add.number"), text: $draft.number, hint: T("add.number.hint"), id: "manualNumber")
                Row(T("add.day"), stacks: true) { MomentPart(text: day, label: T("add.day"), date: $draft.day, what: .date) }
            }
            airportRow(.from, T("manual.from"), code: draft.from)
            timeRow(.departure, Airports.find(draft.from).map { T("manual.departIn", $0.city) } ?? T("detail.departure"), needed: true)
            airportRow(.to, T("manual.to"), code: draft.to)
            timeRow(.arrival, Airports.find(draft.to).map { T("manual.arriveIn", $0.city) } ?? T("detail.arrival"), needed: true)
            if let t = draft.times() {
                Row(T("detail.duration"), muted: true, stacks: true) {
                    RowText(text: Int(t.arrival.timeIntervalSince(t.departure) / 60).hoursMinutes, color: Palette.muted)
                }
                .accessibilityElement(children: .combine)
            }
            FieldRow(label: T("detail.seat"), text: $draft.seat, id: "seat")
            Line()
            Note(text: T("manual.short") + (showsNumber ? " " + T("manual.delayHint") : ""))
        }
    }

    private var travelDay: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(text: T("edit.day"))
            timeRow(.leave, T("edit.leave"), needed: false)
            timeRow(.boarding, T("edit.boarding"), needed: false)
            FieldRow(label: T("detail.gate"), text: $draft.gate, id: "gate")
            FieldRow(label: T("detail.terminal"), text: $draft.terminal, id: "terminal")
            FieldRow(label: T("detail.booking"), text: $draft.bookingCode, id: "booking")
            Line()
            Note(text: T("edit.dayFooter"))
        }
    }

    // MARK: Flughafen

    private func airportRow(_ side: Side, _ label: String, code: String) -> some View {
        Button { picking = side } label: {
            Row(label, stacks: true) {
                if let a = Airports.find(code) {
                    RowText(text: "\(a.city) (\(a.iata))", color: Palette.accent)
                } else {
                    HStack(spacing: 8) {
                        // Kürzel von der Bordkarte, das die Tabelle nicht kennt: sagen statt still leeren.
                        if !code.isEmpty { RowText(text: T("manual.unknownAirport", code), color: Palette.danger) }
                        Text(T("action.choose")).schrift(.t17b).foregroundStyle(Palette.accent)
                    }
                }
            }
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(side == .from ? "pickFrom" : "pickTo")
    }

    // MARK: Uhrzeit

    private func text(_ slot: TimeSlot) -> Binding<String> {
        switch slot {
        case .departure: return $draft.depText
        case .arrival: return $draft.arrText
        case .leave: return $draft.leaveText
        case .boarding: return $draft.boardingText
        }
    }

    /// Fehlt eine Zeit, steht rechts „Eintragen“, halbfett bei einer Pflichtzeit. Antippen der Zeile öffnet das Feld leer; nie steht dort eine
    /// vorgeschlagene Zeit.
    private func timeRow(_ slot: TimeSlot, _ label: String, needed: Bool) -> some View {
        let value = text(slot), open = time == slot, empty = ClockTime(value.wrappedValue) == nil
        return Row(label, stacks: true) {
            ZStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing) {
                TextField(label, text: value, prompt: Text(verbatim: ""))
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                    .schrift(.t17).foregroundStyle(Palette.accent)
                    .focused($time, equals: slot)
                    .opacity(open || !empty ? 1 : 0.02)
                    .onChange(of: value.wrappedValue) { _, new in
                        let pretty = ClockTime.pretty(new)
                        if pretty != new { value.wrappedValue = pretty }
                    }
                    .accessibilityIdentifier(slot.rawValue + "Time")
                if !open, empty {
                    Text(T("action.enter")).schrift(needed ? .t17b : .t17).foregroundStyle(Palette.accent)
                        .allowsHitTesting(false).accessibilityHidden(true)
                }
            }
            .frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : 130)
        }
        .onTapGesture { time = slot }
    }

    /// Beim Verlassen: „650“ wird „06:50“, Unvollständiges ist wieder leer.
    private func settle(_ slot: TimeSlot) { text(slot).wrappedValue = ClockTime.settled(text(slot).wrappedValue) }
}

/// Flughafen suchen: Stadt, Name oder Kürzel.
struct AirportPicker: View {
    let title: String
    @Binding var code: String
    @State private var query = ""
    @FocusState private var focused: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SheetHead(title: title, button: T("action.cancel")) { dismiss() }
            HStack(spacing: 10) {
                Icon(.search, size: 20).foregroundStyle(Palette.muted)
                TextField(T("manual.search"), text: $query, prompt: Text(T("manual.search")).foregroundStyle(Palette.placeholder))
                    .schrift(.t17).foregroundStyle(Palette.ink)
                    .autocorrectionDisabled().focused($focused).submitLabel(.search)
                    .accessibilityIdentifier("airportQuery")
            }
            .padding(.horizontal, 14).frame(minHeight: 48)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .padding(.top, 16)
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(Airports.search(query)) { airport in
                        Button {
                            code = airport.iata
                            dismiss()
                        } label: { row(airport) }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(airport.iata == code ? .isSelected : [])
                    }
                    Line()
                }
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .padding(.top, 12)
        }
        .rand()
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .sheetLook()
        #if DEBUG
        .onAppear { if ShotTime.isShot { query = UserDefaults.standard.string(forKey: "shotQuery") ?? "" } else { focused = true } }
        #else
        .onAppear { focused = true }
        #endif
    }

    private func row(_ airport: Airport) -> some View {
        Row {
            VStack(alignment: .leading, spacing: 0) {
                RowText(text: airport.city)
                if !airport.name.isEmpty { Text(airport.name).schrift(.t13).foregroundStyle(Palette.muted).multilineTextAlignment(.leading) }
            }
        } value: {
            HStack(spacing: 8) {
                if airport.iata == code { Icon(.check, size: 20, weight: 2.2).foregroundStyle(Palette.accent) }
                Text(airport.iata).schrift(.t17b).foregroundStyle(Palette.muted)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
