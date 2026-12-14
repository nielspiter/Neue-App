import SwiftUI
import PhotoCore

/// „Ich“ (Entwurf Ich V2, Platz 1): oben der Lernausweis (Lernsprache, Niveau, Anlass, Abreise, Minuten je Tag,
/// Erinnerung), darunter die Serie als 7 Kästchen der Woche mit dem freien Tag, dann die Sprache der App direkt sichtbar
/// („Wie das iPhone“ + 8 Sprachen in zwei Spalten), das Datenblatt, Abo und die Einstellungen des Kerns.
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @AppStorage(AppSprache.key) private var language = ""
    @AppStorage(AppRecipe.minutesKey) private var minutes = 10
    @AppStorage(AppRecipe.levelKey) private var level = "beginner"
    @AppStorage(AppRecipe.reasonKey) private var reason = ""
    @AppStorage(Erinnerung.enabledKey) private var reminder = false
    @AppStorage(Erinnerung.hourKey) private var reminderHour = 19
    @AppStorage(Erinnerung.minuteKey) private var reminderMinute = 0
    @AppStorage(Reise.ortKey) private var reiseOrt = ""
    @AppStorage(Reise.datumKey) private var reiseDatum: Double = 0
    @State private var zeigeReise = false
    @State private var zeigeErinnerung = false

    private static let niveaus = ["beginner", "basics", "good"]
    private static let anlaesse = ["travel", "move", "partner", "job", "fun"]

    private static func niveauName(_ code: String) -> String {
        switch code {
        case "basics": return T("q.level.basics")
        case "good": return T("q.level.good")
        default: return T("q.level.beginner")
        }
    }

    private static func anlassName(_ code: String) -> String {
        switch code {
        case "travel": return T("q.reason.travel")
        case "move": return T("q.reason.move")
        case "partner": return T("q.reason.partner")
        case "job": return T("q.reason.job")
        default: return T("q.reason.fun")
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    SeitenKopf(titel: T("tab.me"))
                    ausweis
                    serie
                    appSprache
                    datenblatt
                    abo
                }
                .padding(.horizontal, Stil.rand)
                .padding(.vertical, 12)
            }
            .wortGrund()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $zeigeReise) { ReiseSheet() }
            .sheet(isPresented: $zeigeErinnerung) { ErinnerungSheet() }
        }
    }

    // MARK: Lernausweis

    private var ausweis: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Menu {
                    Picker(T("profile.target"), selection: $target) {
                        ForEach(AppSprache.supported, id: \.self) { code in
                            Text(Lernsprache.name(code)).tag(code)
                        }
                    }
                } label: { feld(T("card.learn"), Lernsprache.name(target)) }
                trenner
                Menu {
                    Picker(T("card.level"), selection: $level) {
                        ForEach(Self.niveaus, id: \.self) { code in
                            Text(Self.niveauName(code)).tag(code)
                        }
                    }
                } label: { feld(T("card.level"), Self.niveauName(level)) }
            }
            querStrich
            HStack(spacing: 0) {
                Menu {
                    Picker(T("card.reason"), selection: $reason) {
                        ForEach(Self.anlaesse, id: \.self) { code in
                            Text(Self.anlassName(code)).tag(code)
                        }
                    }
                } label: { feld(T("card.reason"), Self.anlaesse.contains(reason) ? Self.anlassName(reason) : "–") }
                trenner
                Button { zeigeReise = true } label: {
                    feld(T("card.trip"), reiseDatum > 0
                         ? Date(timeIntervalSince1970: reiseDatum).local(date: .numeric, time: .omitted)
                         : T("card.trip.none"))
                }
                .buttonStyle(.plain)
            }
            querStrich
            HStack(spacing: 0) {
                Menu {
                    Picker(T("profile.minutes"), selection: $minutes) {
                        ForEach([5, 10, 15, 20], id: \.self) { value in
                            Text(T("q.minutes.value", value)).tag(value)
                        }
                    }
                } label: { feld(T("card.minutes"), T("q.minutes.value", minutes)) }
                trenner
                Button { zeigeErinnerung = true } label: {
                    feld(T("card.reminder"), reminder ? String(format: "%02d:%02d", reminderHour, reminderMinute) : T("card.reminder.off"))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 5)
        .wortBlock()
    }

    private func feld(_ titel: String, _ wert: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Etikett(titel)
            Text(wert)
                .schrift(.textStark)
                .foregroundStyle(Stil.tinte)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var trenner: some View {
        Rectangle().fill(Stil.regel).frame(width: Stil.haar)
    }

    private var querStrich: some View {
        Rectangle().fill(Stil.regel).frame(height: Stil.haar)
    }

    // MARK: Serie

    private var serie: some View {
        let zahl = store.streak(now: CoreClock.now)
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Etikett(T("card.streak", zahl))
                Spacer(minLength: 8)
                Etikett(T("card.freeDay"))
            }
            WochenKaestchen(woche: Serie.woche(runden: store.rounds, heute: CoreClock.now))
            Text(T("profile.learn.footer", zahl))
                .schrift(.notiz)
                .foregroundStyle(Stil.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Sprache der App

    private var appSprache: some View {
        VStack(alignment: .leading, spacing: 6) {
            Etikett(T("profile.section.language"))
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)], spacing: 0) {
                sprachKnopf("", T("language.system"))
                ForEach(AppSprache.supported, id: \.self) { code in
                    sprachKnopf(code, AppSprache.nativeName(code))
                }
            }
            Text(T("profile.language.footer"))
                .schrift(.notiz)
                .foregroundStyle(Stil.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func sprachKnopf(_ code: String, _ name: String) -> some View {
        let aktiv = language == code
        return Button {
            Haptics.tick()
            language = code
        } label: {
            HStack(spacing: 10) {
                Rectangle()
                    .fill(Stil.karte)
                    .frame(width: 18, height: 18)
                    .overlay(Rectangle().stroke(Stil.linie, lineWidth: Stil.strich))
                    .overlay { if aktiv { Rectangle().fill(Stil.tinte).frame(width: 8, height: 8) } }
                Text(name).schrift(.text).foregroundStyle(Stil.tinte).lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 9)
            .overlay(alignment: .bottom) { Rectangle().fill(Stil.regel).frame(height: Stil.haar) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(aktiv ? .isSelected : [])
    }

    // MARK: Datenblatt und Abo

    private var datenblatt: some View {
        VStack(alignment: .leading, spacing: 8) {
            Etikett(T("profile.section.data"))
            Text(T("datasheet.short")).schrift(.notiz).foregroundStyle(Stil.leise)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 6) {
                Text(T("datasheet.leaves")).schrift(.textStark).foregroundStyle(Stil.tinte)
                Text(T("datasheet.leaves.body")).schrift(.notiz).foregroundStyle(Stil.leise)
                Text(T("datasheet.stays")).schrift(.textStark).foregroundStyle(Stil.tinte).padding(.top, 4)
                Text(T("datasheet.stays.body")).schrift(.notiz).foregroundStyle(Stil.leise)
                Text(T("datasheet.device")).schrift(.textStark).foregroundStyle(Stil.tinte).padding(.top, 4)
                Text(T("datasheet.device.body")).schrift(.notiz).foregroundStyle(Stil.leise)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(Stil.abstand)
            .frame(maxWidth: .infinity, alignment: .leading)
            .wortFlaeche()
        }
    }

    private var abo: some View {
        VStack(alignment: .leading, spacing: 8) {
            Etikett(T("profile.section.sub"))
            if core.purchases.hasAccess {
                Text(T("profile.sub.active")).schrift(.textStark).foregroundStyle(Stil.akzentText)
            } else {
                Button(T("profile.sub.get")) { core.isPaywallPresented = true }
                    .buttonStyle(WortRandTaste())
                Text(T("profile.sub.free", core.gate.freeScansLeft))
                    .schrift(.notiz)
                    .foregroundStyle(Stil.leise)
                    .fixedSize(horizontal: false, vertical: true)
            }
            NavigationLink {
                CoreSettingsView(onDeleteAllData: { store.deleteAll() }) { EmptyView() }
                    .navigationTitle(T("profile.settings"))
            } label: {
                HStack {
                    Text(T("profile.settings")).schrift(.textStark).foregroundStyle(Stil.tinte)
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(Stil.leise).accessibilityHidden(true)
                }
                .padding(.horizontal, 12)
                .frame(minHeight: 48)
                .wortFlaeche()
            }
            .buttonStyle(.plain)
        }
    }
}

/// Reise einstellen: Ziel und Abreisedatum (nur auf dem iPhone). Zeigt den Reise-Streifen auf „Heute“.
struct ReiseSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Reise.ortKey) private var reiseOrt = ""
    @AppStorage(Reise.datumKey) private var reiseDatum: Double = 0
    @State private var ort = ""
    @State private var datum = Date()

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("trip.place"), text: $ort)
                    DatePicker(T("trip.date"), selection: $datum, in: Date()..., displayedComponents: .date)
                        .environment(\.locale, AppSprache.locale)
                } footer: {
                    Text(T("trip.footer"))
                }
                if reiseDatum > 0 {
                    Section {
                        Button(T("trip.remove"), role: .destructive) {
                            reiseDatum = 0
                            reiseOrt = ""
                            dismiss()
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .wortGrund()
            .navigationTitle(T("card.trip"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        reiseOrt = ort.trimmingCharacters(in: .whitespacesAndNewlines)
                        reiseDatum = Calendar.current.startOfDay(for: datum).timeIntervalSince1970
                        dismiss()
                    }
                }
            }
            .onAppear {
                ort = reiseOrt
                if reiseDatum > 0 {
                    datum = max(Date(timeIntervalSince1970: reiseDatum), Date())
                } else {
                    datum = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date()
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

/// Tägliche Erinnerung ein- und ausschalten, Uhrzeit wählen (lokal auf dem iPhone).
struct ErinnerungSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Erinnerung.enabledKey) private var reminder = false
    @AppStorage(Erinnerung.hourKey) private var reminderHour = 19
    @AppStorage(Erinnerung.minuteKey) private var reminderMinute = 0

    private var reminderTime: Binding<Date> {
        Binding(
            get: { Calendar.current.date(bySettingHour: reminderHour, minute: reminderMinute, second: 0, of: .now) ?? .now },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                reminderHour = parts.hour ?? 19
                reminderMinute = parts.minute ?? 0
                Erinnerung.planen()
            }
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle(T("profile.reminder"), isOn: $reminder)
                        .tint(Stil.akzent)
                        .onChange(of: reminder) { _, on in
                            if on {
                                Task {
                                    let allowed = await Reminders.requestPermission()
                                    if !allowed { reminder = false }
                                    Erinnerung.planen()
                                }
                            } else {
                                Erinnerung.planen()
                            }
                        }
                    if reminder {
                        DatePicker(T("profile.reminder.time"), selection: reminderTime, displayedComponents: .hourAndMinute)
                    }
                } footer: {
                    Text(T("reminder.footer"))
                }
            }
            .scrollContentBackground(.hidden)
            .wortGrund()
            .navigationTitle(T("card.reminder"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("round.done.close")) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

/// Tägliche Erinnerung an die Runde (lokal auf dem iPhone, ohne Schuld-Sätze, SOLL Abschnitt 8).
enum Erinnerung {
    static let id = "wortfang.daily"
    static let enabledKey = "reminder.enabled"
    static let hourKey = "reminder.hour"
    static let minuteKey = "reminder.minute"

    static func planen(defaults: UserDefaults = .standard) {
        Reminders.cancel([id])
        guard defaults.bool(forKey: enabledKey) else { return }
        let hour = defaults.object(forKey: hourKey) as? Int ?? 19
        let minute = defaults.object(forKey: minuteKey) as? Int ?? 0
        let title = T("reminder.title")
        let body = T("reminder.body")
        Task { await Reminders.scheduleDaily(id: id, hour: hour, minute: minute, title: title, body: body) }
    }
}
