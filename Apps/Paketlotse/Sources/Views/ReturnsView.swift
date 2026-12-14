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
                    ScreenTitle(title: T("tab.returns"))
                    sumCard
                    if cases.isEmpty {
                        EmptyHint(symbol: "arrow.uturn.backward.circle", title: T("returns.empty.title"),
                                  text: T("returns.empty.text"), button: T("returns.add")) { add() }
                    }
                    if !open.isEmpty {
                        GroupHeader(title: T("returns.open"), count: open.count, tint: Palette.signal)
                        ForEach(open) { r in row(r) }
                    }
                    if !done.isEmpty {
                        GroupHeader(title: T("returns.done"), count: done.count)
                        ForEach(done) { r in row(r).opacity(0.75) }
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

    private var sumCard: some View {
        let sum = Ledger.openSum(cases)
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("returns.openSum")).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.onAccent.opacity(0.85))
            Text(sum.money()).font(.system(size: 40, weight: .heavy)).foregroundStyle(Palette.onAccent)
                .accessibilityIdentifier("openSum")
            Text(T("returns.openSum.detail", open.count)).font(.footnote).foregroundStyle(Palette.onAccent.opacity(0.85))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(LinearGradient(colors: [Palette.accent, Palette.accent2], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 16, style: .continuous))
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
            core.isPaywallPresented = true
            return
        }
        nav.addReturn = true
        nav.showAdd = true
    }
}

/// Eine Rücksendung: Stufen „Frist · Abgeschickt · Geld da“ mit Daten.
struct ReturnRow: View {
    let item: ReturnCase

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title).font(.headline).lineLimit(1)
                    if !item.shop.isEmpty { Text(item.shop).font(.caption).foregroundStyle(Palette.muted) }
                }
                Spacer()
                Text(item.amount.money(item.currency)).font(.headline.monospacedDigit())
                    .foregroundStyle(item.phase == .done ? Palette.good : .primary)
            }
            HStack(spacing: 6) {
                step(T("returns.step.by"), item.returnBy, done: item.sentAt != nil, warn: item.phase == .toSend)
                step(T("returns.step.sent"), item.sentAt, done: item.sentAt != nil)
                step(T("returns.step.refund"), item.refundedAt ?? item.refundBy, done: item.refundedAt != nil,
                     warn: item.phase == .waitingRefund)
            }
        }
        .padding(14)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Palette.line, lineWidth: 1))
        .accessibilityElement(children: .combine)
    }

    private func step(_ label: String, _ date: Date?, done: Bool, warn: Bool = false) -> some View {
        let late = warn && (date.map { Ledger.daysUntil($0) < 0 } ?? false)
        return VStack(alignment: .leading, spacing: 3) {
            Capsule().fill(done ? Palette.good : (warn ? Palette.signal : Palette.line)).frame(height: 4)
            Text(label).font(.caption2.weight(.semibold)).foregroundStyle(Palette.muted)
            Text(date?.shortDay ?? "—").font(.caption.weight(.semibold))
                .foregroundStyle(late ? Palette.bad : .primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Neue oder bestehende Rücksendung bearbeiten.
struct ReturnEditor: View {
    let existing: ReturnCase?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var shop = ""
    @State private var amount: Double = 0
    @State private var hasReturnBy = true
    @State private var returnBy = Calendar.current.date(byAdding: .day, value: 14, to: .now) ?? .now
    @State private var sent = false
    @State private var sentAt = Date()
    @State private var refundBy = Ledger.defaultRefundBy(sentAt: .now)
    @State private var refunded = false
    @State private var number = ""
    @State private var loaded = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("returns.field.title"), text: $title)
                    TextField(T("returns.field.shop"), text: $shop)
                    TextField(T("returns.field.amount"), value: $amount, format: .number.precision(.fractionLength(2)))
                        .keyboardType(.decimalPad)
                }
                Section {
                    Toggle(T("returns.field.hasBy"), isOn: $hasReturnBy)
                    if hasReturnBy { DatePicker(T("returns.step.by"), selection: $returnBy, displayedComponents: .date) }
                }
                Section {
                    Toggle(T("returns.field.sent"), isOn: $sent.animation())
                    if sent {
                        DatePicker(T("returns.step.sent"), selection: $sentAt, displayedComponents: .date)
                            .onChange(of: sentAt) { _, new in refundBy = Ledger.defaultRefundBy(sentAt: new) }
                        TextField(T("returns.field.number"), text: $number)
                            .font(.body.monospaced()).textInputAutocapitalization(.characters)
                        DatePicker(T("returns.field.refundBy"), selection: $refundBy, displayedComponents: .date)
                        Toggle(T("returns.field.refunded"), isOn: $refunded)
                    }
                } footer: {
                    Text(T("returns.footer"))
                }
            }
            .navigationTitle(existing == nil ? T("returns.add") : T("returns.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("action.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("action.save"), action: save).bold()
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear(perform: load)
        }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        guard let r = existing else { return }
        title = r.title; shop = r.shop; amount = r.amount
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
        r.amount = max(0, amount)
        r.returnBy = hasReturnBy ? returnBy : nil
        r.sentAt = sent ? sentAt : nil
        r.refundBy = sent ? refundBy : nil
        r.refundedAt = sent && refunded ? (r.refundedAt ?? .now) : nil
        r.number = Carriers.normalize(number)
        r.carrierID = Carriers.detect(r.number).first?.id ?? ""
        if existing == nil { context.insert(r) }
        try? context.save()
        Haptics.success()
        Task { _ = await Reminders.requestPermission() }
        dismiss()
    }
}
