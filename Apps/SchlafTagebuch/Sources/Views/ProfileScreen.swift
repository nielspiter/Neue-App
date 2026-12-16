import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// „Ich“ (Nachtdruck, Platz 1 Claude-6-1): Schlafprotokoll als Dokument oben, dann Wecker, Abo und Daten, Sprache, Hilfe.
/// Linien statt Karten, keine Symbole vor den Zeilen.
/// Eigene Liste statt `CoreSettingsView`, weil dessen Datenschutz-Teil eine Foto- und KI-Übertragung beschreibt,
/// die es in Nachtbuch nicht gibt.
struct ProfileScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(AlarmSettings.snoozeKey) private var snooze = 9
    @AppStorage(AlarmSettings.reminderKey) private var reminder = false
    @AppStorage(AlarmSettings.reminderHourKey) private var reminderHour = 22
    @AppStorage(AlarmSettings.reminderMinuteKey) private var reminderMinute = 45
    @AppStorage(AppSprache.key) private var language = ""
    @State private var showAlarm = false
    @State private var protocolURL: URL?
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var restoreMessage: String?
    /// Plan und Verlängerung des laufenden Abos, z. B. „Jährlich · verlängert sich am 23. Dezember 2027“.
    @State private var subscriptionLine: String?
    @Environment(\.openURL) private var openURL

    private var finishedFacts: [NightFacts] { nights.filter { $0.wakeTime != nil }.map(\.facts) }

    private var reminderTime: Binding<Date> {
        Binding(
            get: { Calendar.current.date(bySettingHour: reminderHour, minute: reminderMinute, second: 0, of: .now) ?? .now },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                reminderHour = parts.hour ?? 22
                reminderMinute = parts.minute ?? 45
                scheduleReminder()
            }
        )
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("profile.pdf.kicker")).font(Typo.label).foregroundStyle(Palette.muted)
                        Text(T("profile.pdf.title")).font(Typo.title(24))
                        Text(T("profile.pdf.footer")).font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.muted)
                        Rectangle().fill(Palette.line).frame(height: 1).padding(.vertical, 4)
                        Group {
                            if core.purchases.hasAccess {
                                if let protocolURL {
                                    ShareLink(item: protocolURL) {
                                        Text(T("profile.pdf.share")).font(Typo.text(17, bold: true)).foregroundStyle(Palette.accentInk)
                                    }
                                } else {
                                    Text(T("profile.pdf.empty")).foregroundStyle(Palette.muted)
                                }
                            } else {
                                Button { core.isPaywallPresented = true } label: {
                                    Text(T("profile.pdf.locked")).font(Typo.text(17, bold: true)).foregroundStyle(Palette.accentInk)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .frame(minHeight: 44)
                    }
                    .padding(16)
                    .background(Palette.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Palette.line, lineWidth: 1))
                    .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                    .listRowBackground(Palette.ground)
                    .listRowSeparator(.hidden)
                }
                .listRowBackground(Palette.ground)
                Section {
                    Button { showAlarm = true } label: {
                        row("alarm", T("profile.alarm"), T("profile.alarm.value", SleepMath.clockText(minutesOfDay: hour * 60 + minute),
                                                              window == 0 ? T("window.off.short") : T("window.minutes", window)))
                    }
                    Button { showAlarm = true } label: {
                        row("bell", T("settings.sound"), T("settings.sound.name"))
                    }
                    Button { showAlarm = true } label: {
                        row("zzz", T("profile.snooze"), T("profile.snooze.value", snooze))
                    }
                    Toggle(isOn: $reminder) {
                        Label(T("profile.reminder"), systemImage: "moon.zzz")
                    }
                    .onChange(of: reminder) { _, _ in scheduleReminder() }
                    if reminder {
                        DatePicker(T("profile.reminder.time"), selection: reminderTime, displayedComponents: .hourAndMinute)
                    }
                } header: {
                    SectionLabel(T("profile.section.alarm"))
                }
                .listRowBackground(Palette.ground)
                Section {
                    if core.purchases.isPremium {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("profile.sub.active")).foregroundStyle(Palette.mint)
                            if let subscriptionLine {
                                Text(subscriptionLine).font(.footnote).foregroundStyle(Palette.muted)
                            }
                        }
                        .task { await loadSubscriptionLine() }
                    } else {
                        Button { core.isPaywallPresented = true } label: {
                            Label(T("profile.sub.get"), systemImage: "moon.stars")
                        }
                    }
                    Button { showManage = true } label: {
                        Label(T("profile.sub.manage"), systemImage: "creditcard")
                    }
                    Button {
                        Task {
                            let ok = await core.purchases.restore()
                            restoreMessage = ok ? T("profile.restore.ok") : T("profile.restore.none")
                        }
                    } label: {
                        Label(T("profile.restore"), systemImage: "arrow.clockwise")
                    }
                } header: {
                    SectionLabel(T("profile.section.sub"))
                } footer: {
                    Text(T("profile.sub.footer"))
                }
                .listRowBackground(Palette.ground)
                Section {
                    Picker(selection: $language) {
                        Text(T("language.system")).tag("")
                        ForEach(AppSprache.supported, id: \.self) { code in
                            Text(AppSprache.nativeName(code)).tag(code)
                        }
                    } label: {
                        Label(T("profile.section.language"), systemImage: "globe")
                    }
                } header: {
                    SectionLabel(T("profile.section.language"))
                } footer: {
                    Text(T("profile.language.footer"))
                }
                .listRowBackground(Palette.ground)
                Section {
                    Label(T("profile.private"), systemImage: "lock.shield")
                        .foregroundStyle(.secondary)
                    Button { openURL(core.config.legal.privacy) } label: {
                        Label(T("profile.privacy"), systemImage: "hand.raised")
                    }
                    Button { openURL(core.config.legal.terms) } label: {
                        Label(T("profile.terms"), systemImage: "doc.plaintext")
                    }
                    if let support = core.config.legal.support {
                        Button { openURL(support) } label: {
                            Label(T("profile.help"), systemImage: "questionmark.circle")
                        }
                    }
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Label(T("profile.delete"), systemImage: "trash")
                    }
                } header: {
                    SectionLabel(T("profile.section.privacy"))
                } footer: {
                    Text(T("profile.disclaimer"))
                }
                .listRowBackground(Palette.ground)
            }
            .listStyle(.plain)
            .labelStyle(.titleOnly)
            .font(Typo.body)
            .foregroundStyle(Palette.ink)
            .tint(Palette.mint)
            .listRowBackground(Palette.ground)
            .listRowSeparatorTint(Palette.line)
            .scrollContentBackground(.hidden)
            .background(Palette.ground)
            .safeAreaInset(edge: .top) {
                SerifTitle(T("tab.me"), style: .title)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 22).padding(.top, 12).padding(.bottom, 4)
                    .background(Palette.ground)
            }
            .manageSubscriptionsSheet(isPresented: $showManage)
            .confirmationDialog(T("profile.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("profile.delete"), role: .destructive, action: deleteAll)
            }
            .alert(restoreMessage ?? "", isPresented: Binding(get: { restoreMessage != nil }, set: { if !$0 { restoreMessage = nil } })) {
                Button(T("common.done")) { restoreMessage = nil }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .sheet(isPresented: $showAlarm) { AlarmSettingsSheet() }
        .onAppear(perform: makeProtocol)
        .onChange(of: nights.count) { _, _ in makeProtocol() }
    }

    private func row(_ symbol: String, _ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(Palette.ink)
            Spacer()
            Text(value).monospacedDigit().foregroundStyle(Palette.muted)
        }
    }

    private func makeProtocol() {
        let facts = finishedFacts
        protocolURL = facts.isEmpty ? nil : SleepProtocol.file(facts)
    }

    private func scheduleReminder() {
        let id = "nacht.reminder"
        guard reminder else {
            Reminders.cancel([id])
            return
        }
        Task {
            _ = await Reminders.requestPermission()
            await Reminders.scheduleDaily(id: id, hour: reminderHour, minute: reminderMinute,
                                          title: T("reminder.title"), body: T("reminder.body"))
        }
    }

    private func deleteAll() {
        try? context.delete(model: Night.self)
        try? context.save()
        Reminders.cancel(["nacht.reminder"])
        AlarmEngine.cancelBackup()
    }

    /// Liest aus StoreKit, welches Abo läuft und ob es sich verlängert (ehrliche Angabe statt nur „aktiv“).
    private func loadSubscriptionLine() async {
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result,
                  transaction.productType == .autoRenewable,
                  let expires = transaction.expirationDate else { continue }
            let plan = transaction.productID == core.purchases.config.yearlyID ? T("profile.sub.yearly") : T("profile.sub.monthly")
            var renews = true
            if let product = core.purchases.products.first(where: { $0.id == transaction.productID }),
               let status = try? await product.subscription?.status.first,
               case .verified(let info) = status.renewalInfo {
                renews = info.willAutoRenew
            }
            let date = expires.local(date: .long, time: .omitted)
            subscriptionLine = renews ? T("profile.sub.renews", plan, date) : T("profile.sub.ends", plan, date)
            return
        }
    }
}
