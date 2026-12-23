import SwiftUI
import SwiftData
import PhotoCore

/// Rücksende-Wächter (SOLL.md V1): Summe „noch offen“, je Rücksendung Frist, abgeschickt, Erstattung erwartet, Betrag.
struct ReturnsView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Query(sort: \ReturnCase.createdAt, order: .reverse) private var cases: [ReturnCase]
    @State private var editing: ReturnCase?

    private var open: [ReturnCase] { cases.filter { $0.phase != .done } }
    private var done: [ReturnCase] { cases.filter { $0.phase == .done } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    sumCard
                    if cases.isEmpty {
                        EmptyHint(text: T("returns.empty.text"), button: T("returns.add")) { add() }
                    }
                    if !open.isEmpty {
                        GroupHeader(title: T("returns.open"))
                        ForEach(open) { r in row(r) }
                    }
                    if !done.isEmpty {
                        GroupHeader(title: T("returns.done"))
                        ForEach(done) { r in row(r) }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
            .background(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $editing) { r in ReturnEditor(existing: r) }
        }
    }

    /// Titel, dann das Geld, das noch kommt, darunter, was noch zurück muss.
    private var sumCard: some View {
        let pending = Ledger.refundPendingSum(cases), toSend = Ledger.toSendSum(cases)
        return VStack(alignment: .leading, spacing: 6) {
            Text(T(cases.isEmpty ? "returns.empty.title" : "tab.returns")).font(Typo.head(32)).foregroundStyle(Palette.ink)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .padding(.bottom, cases.isEmpty ? 0 : 10)
                .accessibilityAddTraits(.isHeader)
            if pending > 0 {
                Text(T("returns.sum.pending", pending.money())).font(Typo.value(28)).foregroundStyle(Palette.ink)
            }
            if toSend > 0 {
                Text(T("returns.sum.send", toSend.money())).font(pending > 0 ? Typo.text(17) : Typo.value(28))
                    .foregroundStyle(pending > 0 ? Palette.muted : Palette.ink)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 22)
        .accessibilityElement(children: .combine)
    }

    private func row(_ r: ReturnCase) -> some View {
        Button { editing = r } label: { ReturnRow(item: r) }
            .buttonStyle(.plain)
            .contextMenu {
                Button(role: .destructive) { context.delete(r); try? context.save() } label: {
                    Label(T("action.delete"), systemImage: "trash")
                }
            }
    }

    private func add() {
        guard Ledger.canAddReturn(openCount: open.count, hasAccess: core.purchases.hasAccess) else {
            Kasse.shared.offen = true
            return
        }
        nav.addReturn = true
        nav.showAdd = true
    }
}

/// Eine Rücksendung: Name und Betrag, eine Linie mit drei Punkten (zurück, unterwegs, Geld) und nur der nächste Schritt in Worten.
struct ReturnRow: View {
    let item: ReturnCase

    /// Nächster Schritt mit genau einem Datum; ohne bekanntes Datum steht keines da.
    static func text(_ item: ReturnCase, now: Date = .now) -> String {
        switch Ledger.nextStep(item, now: now) {
        case .sendBy(let d): return T("returns.next.send", d.shortDay)
        case .sendLate(let d): return T("returns.next.sendLate", d.shortDay)
        case .checkRefund(let d): return T("returns.next.refund", d.shortDay)
        case .refundLate: return T("returns.next.refundLate")
        case .setDeadline: return T("returns.next.setDeadline")
        case .none: return item.refundedAt.map { T("returns.done.on", $0.shortDay) } ?? T("returns.next.waiting")
        }
    }

    private var late: Bool {
        switch Ledger.nextStep(item) {
        case .sendLate, .refundLate: return true
        default: return false
        }
    }

    /// Erledigte Punkte: abgeschickt, unterwegs zum Shop, Geld da.
    private var reached: Int { item.phase == .done ? 3 : item.phase == .waitingRefund ? 2 : 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top) { name; Spacer(minLength: 12); amount.fixedSize() }
                VStack(alignment: .leading, spacing: 2) { name; amount }
            }
            HStack(spacing: 0) {
                ForEach(0..<3, id: \.self) { i in
                    if i > 0 { Rectangle().fill(i < reached ? Palette.accent : Palette.slipEdge).frame(height: 2) }
                    Circle().fill(i < reached ? Palette.accent : Palette.paper).frame(width: 8, height: 8)
                        .overlay(Circle().stroke(i < reached ? Palette.accent : Palette.muted, lineWidth: 1.5))
                }
            }
            .padding(.vertical, 4)
            .accessibilityHidden(true)
            Text(Self.text(item)).font(Typo.text(15, item.phase == .done ? .regular : .semibold))
                .foregroundStyle(late ? Palette.bad : item.phase == .done ? Palette.muted : Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 14)
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var name: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(item.title).font(Typo.text(16, .bold)).foregroundStyle(Palette.ink)
            if !item.shop.isEmpty { Text(item.shop).font(Typo.text(13, .regular)).foregroundStyle(Palette.muted) }
        }
    }

    private var amount: some View {
        Text(item.amount.money(item.currency)).font(Typo.value(20)).foregroundStyle(Palette.ink)
    }
}

/// Neue oder bestehende Rücksendung bearbeiten.
struct ReturnEditor: View {
    let existing: ReturnCase?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var shop = ""
    @State private var amount = ""
    @State private var hasReturnBy = true
    @State private var returnBy = Calendar.current.date(byAdding: .day, value: 14, to: .now) ?? .now
    @State private var sent = false
    @State private var sentAt = Date()
    @State private var refundBy = Ledger.defaultRefundBy(sentAt: .now)
    @State private var refunded = false
    @State private var number = ""
    @State private var loaded = false

    private var ready: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty }
    /// Rücksendefrist als Löcher, solange noch nichts abgeschickt ist.
    private var holes: DayHoles? {
        hasReturnBy && !sent ? DayHoles.make(start: existing?.createdAt ?? .now, deadline: returnBy) : nil
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T(existing == nil ? "returns.new" : "returns.edit")).font(Typo.head(34)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                        .accessibilityAddTraits(.isHeader)
                    SlipFrame(holes: holes) { goods } stub: { deadline }.padding(.top, 18)
                    if hasReturnBy, !sent, ReminderPlanner.returnDate(returnBy) == nil { note(T("remind.tooLate")).padding(.top, 10) }
                    sentPart.padding(.top, 16)
                }
                .padding(.horizontal, 20).padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.paper)
            .tint(Palette.accent)
            .safeAreaInset(edge: .bottom) {
                Button(T("action.save"), action: save)
                    .buttonStyle(PinkButtonStyle())
                    .disabled(!ready)
                    .accessibilityIdentifier("saveReturn")
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    .padding(.horizontal, 20).padding(.vertical, 10)
                    .background(Palette.paper)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("action.cancel")) { dismiss() } } }
            .onAppear(perform: load)
        }
    }

    /// Oben auf dem Schein: was, wo und wie viel.
    private var goods: some View {
        VStack(alignment: .leading, spacing: 0) {
            ClearField(T("returns.field.title"), text: $title).font(Typo.text(17)).foregroundStyle(Palette.ink)
                .frame(minHeight: 56).accessibilityIdentifier("returnTitle")
            Rectangle().fill(Palette.line).frame(height: 1)
            ClearField(T("returns.field.shop"), text: $shop).font(Typo.text(17)).foregroundStyle(Palette.ink).frame(minHeight: 56)
            Rectangle().fill(Palette.line).frame(height: 1)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                TextField(T("returns.field.amount"), text: $amount, prompt: Text(MoneyInput.zero).foregroundStyle(Palette.muted))
                    .keyboardType(.decimalPad)
                    .accessibilityIdentifier("returnAmount")
                Text(verbatim: "€").foregroundStyle(Palette.muted).accessibilityHidden(true)
            }
            .font(Typo.value(34)).foregroundStyle(Palette.ink)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .frame(minHeight: 76)
        }
        .padding(.horizontal, 20).padding(.top, 4).padding(.bottom, 8)
    }

    /// Unter der Lochlinie: bis wann es zurück muss.
    private var deadline: some View {
        FlexRow(spacing: 8) {
            if hasReturnBy {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("returns.step.by")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                    if !sent, let line = Self.daysText(returnBy) { Text(line).font(Typo.text(13)).foregroundStyle(Palette.muted) }
                }
                FlexGap()
                HStack(spacing: 0) {
                    DatePicker(T("returns.step.by"), selection: $returnBy, displayedComponents: .date).labelsHidden()
                    Button { hasReturnBy = false } label: {
                        Image(systemName: "xmark").font(.system(size: 13, weight: .semibold)).foregroundStyle(Palette.muted)
                            .frame(width: 40, height: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain).accessibilityLabel(T("action.remove"))
                    .padding(.trailing, -12)
                }
            } else {
                Button { hasReturnBy = true } label: {
                    Text(T("returns.next.setDeadline")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.accent)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20).padding(.top, 14).padding(.bottom, 12)
    }

    static func daysText(_ date: Date, now: Date = .now) -> String? {
        let days = Ledger.daysUntil(date, from: now)
        return days < 0 ? nil : days == 0 ? T("slip.today") : days == 1 ? T("slip.day") : T("slip.days", days)
    }

    @ViewBuilder private var sentPart: some View {
        VStack(alignment: .leading, spacing: 0) {
            LineRow { Toggle(T("returns.field.sent"), isOn: $sent.animation()).foregroundStyle(Palette.ink) }
            if sent {
                dateRow(T("returns.step.sent"), $sentAt)
                    .onChange(of: sentAt) { _, new in refundBy = Ledger.defaultRefundBy(sentAt: new) }
                LineRow { ClearField(T("returns.field.number"), text: $number).textInputAutocapitalization(.characters).foregroundStyle(Palette.ink) }
                dateRow(T("returns.field.refundBy"), $refundBy)
                LineRow { Toggle(T("returns.field.refunded"), isOn: $refunded).foregroundStyle(Palette.ink) }
                note(T("returns.footer")).padding(.top, 8)
            }
        }
    }

    private func dateRow(_ label: String, _ date: Binding<Date>) -> some View {
        LineRow {
            Text(label).foregroundStyle(Palette.ink)
            FlexGap()
            DatePicker(label, selection: date, displayedComponents: .date).labelsHidden()
        }
    }

    private func note(_ text: String) -> some View {
        Text(text).font(Typo.text(13)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        guard let r = existing else { return }
        title = r.title; shop = r.shop; amount = MoneyInput.text(r.amount)
        hasReturnBy = r.returnBy != nil
        if let d = r.returnBy { returnBy = d }
        sent = r.sentAt != nil
        if let d = r.sentAt { sentAt = d }
        if let d = r.refundBy { refundBy = d }
        refunded = r.refundedAt != nil
        number = r.number
    }

    private func save() {
        let r = existing ?? ReturnCase(title: title)
        r.title = title.trimmingCharacters(in: .whitespaces)
        r.shop = shop.trimmingCharacters(in: .whitespaces)
        r.amount = MoneyInput.value(amount) ?? 0
        r.returnBy = hasReturnBy ? returnBy : nil
        r.sentAt = sent ? sentAt : nil
        r.refundBy = sent ? refundBy : nil
        r.refundedAt = sent && refunded ? (r.refundedAt ?? .now) : nil
        r.number = Carriers.normalize(number)
        r.carrierID = Carriers.detect(r.number).first?.id ?? ""
        if existing == nil { context.insert(r) }
        try? context.save()
        Haptics.success()
        Task { await ReminderPlanner.askAndRefresh(context) }
        dismiss()
    }
}
