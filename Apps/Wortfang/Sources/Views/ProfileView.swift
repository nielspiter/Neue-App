import SwiftUI
import StoreKit
import PhotoCore

/// Namen für Niveau und Anlass (Fragebogen-Antworten), gemeinsam für „Ich“ und „Plan ändern“.
enum LernZiel {
    static let niveaus = ["beginner", "basics", "good"]
    static let anlaesse = ["travel", "move", "partner", "job", "fun"]

    static func niveauName(_ code: String) -> String {
        switch code {
        case "basics": return T("q.level.basics")
        case "good": return T("q.level.good")
        default: return T("q.level.beginner")
        }
    }

    static func anlassName(_ code: String) -> String {
        switch code {
        case "travel": return T("q.reason.travel")
        case "move": return T("q.reason.move")
        case "partner": return T("q.reason.partner")
        case "job": return T("q.reason.job")
        default: return T("q.reason.fun")
        }
    }
}

/// „Ich“ (Astra 6-a „Persönlicher Reiseplan“, im Prägeband-Stil gebaut): oben groß das Lernziel („Ich lerne Italienisch für
/// Bologna“ mit Datums-Band und „Plan ändern“), darunter die Serie als Wochenstreifen mit dem Satz zum freien Tag,
/// dann die Einstellungen als Liste. Sprachen je auf eigener Unterseite; App-Sprache und Erklärsprache getrennt (Astra P0 Nr. 3).
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @AppStorage(AppSprache.key) private var language = ""
    @AppStorage(Erklaersprache.key) private var native = ""
    @AppStorage(AppRecipe.minutesKey) private var minutes = 10
    @AppStorage(AppRecipe.levelKey) private var level = "beginner"
    @AppStorage(AppRecipe.reasonKey) private var reason = ""
    @AppStorage(Erinnerung.enabledKey) private var reminder = false
    @AppStorage(Erinnerung.hourKey) private var reminderHour = 19
    @AppStorage(Erinnerung.minuteKey) private var reminderMinute = 0
    @AppStorage(Reise.ortKey) private var reiseOrt = ""
    @AppStorage(Reise.datumKey) private var reiseDatum: Double = 0
    @State private var zeigePlan = false
    @State private var zeigeErinnerung = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    kopf
                    ziel
                    Rectangle().fill(Stil.linie).frame(height: Stil.strich)
                    serie
                    Rectangle().fill(Stil.linie).frame(height: Stil.strich)
                    einstellungen
                }
                .padding(.horizontal, Stil.rand)
                .padding(.vertical, 12)
            }
            .wortGrund()
            .unterUhr()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $zeigePlan) { PlanAendernSheet() }
            .sheet(isPresented: $zeigeErinnerung) { ErinnerungSheet() }
        }
    }

    // MARK: Lernziel

    private var kopf: some View {
        HStack(alignment: .lastTextBaseline) {
            Text(T("tab.me"))
                .schrift(.kopf)
                .foregroundStyle(Stil.tinte)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            Button(T("me.plan.change")) { zeigePlan = true }
                .buttonStyle(WortLinkTaste())
        }
    }

    /// Reise eingetragen und noch nicht vorbei.
    private var reiseSteht: Bool {
        reiseDatum > 0 && Reise.stehtAn(Date(timeIntervalSince1970: reiseDatum), now: store.jetzt)
    }

    private var ort: String { !reiseSteht ? "" : reiseOrt.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var ziel: some View {
        VStack(alignment: .leading, spacing: 6) {
            Etikett(ort.isEmpty ? T("me.goal.learn") : T("me.goal.for", Lernsprache.name(target)))
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 10) {
                    zielName
                    Spacer(minLength: 4)
                    datumsBand
                }
                VStack(alignment: .leading, spacing: 6) {
                    zielName
                    datumsBand
                }
            }
            Text(zielZeile)
                .schrift(.text)
                .foregroundStyle(Stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
            if reiseSteht {
                Text(Reise.restText(Date(timeIntervalSince1970: reiseDatum), now: store.jetzt))
                    .schrift(.notiz)
                    .foregroundStyle(Stil.leise)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var zielName: some View {
        Text(ort.isEmpty ? Lernsprache.name(target) : ort)
            .schrift(.kopf)
            .foregroundStyle(Stil.tinte)
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var datumsBand: some View {
        if reiseSteht {
            Etikett(Date(timeIntervalSince1970: reiseDatum).local(date: .abbreviated, time: .omitted))
        }
    }

    /// „Reise · Grundlagen · 4 Minuten täglich“
    private var zielZeile: String {
        var teile: [String] = []
        if LernZiel.anlaesse.contains(reason) { teile.append(LernZiel.anlassName(reason)) }
        teile.append(LernZiel.niveauName(level))
        teile.append(T("me.minutes.daily", minutes))
        return teile.joined(separator: " · ")
    }

    // MARK: Serie

    private var serie: some View {
        let jetzt = store.jetzt
        let zahl = store.streak(now: jetzt)
        let freiGenutzt = Serie.freierTagGenutzt(runden: store.rounds, heute: jetzt)
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .lastTextBaseline) {
                Text(TN("me.streak.title", zahl))
                    .schrift(.titel)
                    .foregroundStyle(Stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Etikett(T("me.week"))
            }
            WochenKaestchen(woche: Serie.woche(runden: store.rounds, heute: jetzt))
            Text(freiGenutzt ? T("me.free.used") : T("me.free.open"))
                .schrift(.text)
                .foregroundStyle(Stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("me.free.explain"))
                .schrift(.notiz)
                .foregroundStyle(Stil.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Einstellungen

    private var einstellungen: some View {
        VStack(alignment: .leading, spacing: 4) {
            Etikett(T("me.settings"))
            VStack(spacing: 0) {
                NavigationLink { SprachWahlView(art: .app) } label: {
                    EinstellZeile(titel: T("me.row.appLanguage"), wert: language.isEmpty ? T("language.system") : AppSprache.nativeName(language))
                }
                .buttonStyle(.plain)
                NavigationLink { SprachWahlView(art: .erklaer) } label: {
                    EinstellZeile(titel: T("me.row.nativeLanguage"), wert: native.isEmpty ? T("language.system") : AppSprache.nativeName(native))
                }
                .buttonStyle(.plain)
                NavigationLink { SprachWahlView(art: .lern) } label: {
                    EinstellZeile(titel: T("profile.target"), wert: Lernsprache.name(target))
                }
                .buttonStyle(.plain)
                Button { zeigeErinnerung = true } label: {
                    EinstellZeile(titel: T("card.reminder"),
                                  wert: reminder ? String(format: "%02d:%02d", reminderHour, reminderMinute) : T("card.reminder.off"))
                }
                .buttonStyle(.plain)
                NavigationLink { DatenblattView() } label: {
                    EinstellZeile(titel: T("me.row.data"), wert: nil)
                }
                .buttonStyle(.plain)
                NavigationLink { VertragView() } label: {
                    EinstellZeile(titel: T("me.row.sub"),
                                  wert: core.purchases.hasAccess ? T("me.sub.active") : TN("me.sub.free", core.gate.freeScansLeft))
                }
                .buttonStyle(.plain)
                NavigationLink {
                    CoreSettingsView(onDeleteAllData: { AppDaten.allesLoeschen(store: store) }) { EmptyView() }
                        .navigationTitle(T("profile.settings"))
                } label: {
                    EinstellZeile(titel: T("profile.settings"), wert: nil)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Zeile der Einstellungs-Liste: Name links, Wert rechts in Grau, Pfeil. Lange Texte brechen um.
struct EinstellZeile: View {
    let titel: String
    let wert: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(titel)
                .schrift(.text)
                .foregroundStyle(Stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            if let wert {
                Text(wert)
                    .schrift(.text)
                    .foregroundStyle(Stil.leise)
                    .multilineTextAlignment(.trailing)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Stil.leise)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { Rectangle().fill(Stil.regel).frame(height: Stil.haar) }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Welche Sprache eine Unterseite wählt.
enum SprachArt {
    /// Sprache der Bedienung.
    case app
    /// Erklärsprache (Muttersprache): Übersetzungen und Erklärungen.
    case erklaer
    /// Lernsprache.
    case lern
}

/// Sprachwahl als eigene Unterseite (aus Astra 6-b): eine Wahl, „Wie das iPhone“ + 8 Sprachen (Lernsprache: 8).
struct SprachWahlView: View {
    @Environment(WortSpeicher.self) private var store
    @AppStorage(AppSprache.key) private var appSprache = ""
    @AppStorage(Erklaersprache.key) private var erklaer = ""
    @AppStorage(Lernsprache.key) private var lern = Lernsprache.standard
    let art: SprachArt

    private var optionen: [String] {
        switch art {
        case .lern: return AppSprache.supported
        case .app: return [""] + AppSprache.supported
        // Die Lernsprache erklärt sich nicht selbst.
        case .erklaer: return [""] + AppSprache.supported.filter { $0 != lern }
        }
    }

    private var gewaehlt: String {
        switch art {
        case .app: return appSprache
        case .erklaer: return erklaer
        case .lern: return lern
        }
    }

    private var titel: String {
        switch art {
        case .app: return T("me.row.appLanguage")
        case .erklaer: return T("me.row.nativeLanguage")
        case .lern: return T("profile.target")
        }
    }

    private var erklaerung: String {
        switch art {
        case .app: return T("language.app.footer")
        case .erklaer: return T("language.native.footer")
        case .lern: return T("language.learn.footer")
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(erklaerung)
                    .schrift(.notiz)
                    .foregroundStyle(Stil.leise)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(spacing: 0) {
                    ForEach(optionen, id: \.self) { code in
                        knopf(code)
                    }
                }
            }
            .padding(.horizontal, Stil.rand)
            .padding(.vertical, 12)
        }
        .wortGrund()
        .navigationTitle(titel)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func name(_ code: String) -> String {
        if code.isEmpty { return T("language.system") }
        return art == .lern ? Lernsprache.name(code) : AppSprache.nativeName(code)
    }

    private func zusatz(_ code: String) -> String {
        if code.isEmpty {
            let jetzt = Erklaersprache.aufloesen(gewaehlt: "", bevorzugt: Locale.preferredLanguages,
                                                 lernsprache: art == .erklaer ? lern : nil)
            return AppSprache.nativeName(jetzt)
        }
        return art == .lern ? AppSprache.nativeName(code) : Lernsprache.name(code)
    }

    private func knopf(_ code: String) -> some View {
        let aktiv = gewaehlt == code
        return Button {
            Haptics.tick()
            waehle(code)
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: aktiv ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(aktiv ? Stil.tinte : Stil.leise)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 1) {
                    Text(name(code)).schrift(aktiv ? .textStark : .text).foregroundStyle(Stil.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(zusatz(code)).schrift(.notiz).foregroundStyle(Stil.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 10)
            .overlay(alignment: .bottom) { Rectangle().fill(Stil.regel).frame(height: Stil.haar) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(aktiv ? .isSelected : [])
    }

    private func waehle(_ code: String) {
        switch art {
        case .app:
            // Erst die Texte des Kerns umstellen, dann den Wert setzen, der alles neu zeichnet.
            AppSprache.anwenden(code)
            appSprache = code
            Erinnerung.planen(geuebtHeute: store.roundsToday() > 0)
        case .erklaer:
            erklaer = code
            store.uebersetzeStartpaket(native: {
                Erklaersprache.aufloesen(gewaehlt: code, bevorzugt: Locale.preferredLanguages, lernsprache: $0)
            })
        case .lern:
            lern = code
        }
    }
}

/// „Fotos und Datenschutz“: was übertragen wird, was hier bleibt, Aussprache (Datenblatt der App).
struct DatenblattView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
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
                Text(T("datasheet.withdraw")).schrift(.notiz).foregroundStyle(Stil.leise)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Stil.rand)
            .padding(.vertical, 12)
        }
        .wortGrund()
        .navigationTitle(T("me.row.data"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Lernziel ändern: Anlass, Niveau, Minuten je Tag und Reise (nur auf dem iPhone).
struct PlanAendernSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(AppRecipe.minutesKey) private var minutes = 10
    @AppStorage(AppRecipe.levelKey) private var level = "beginner"
    @AppStorage(AppRecipe.reasonKey) private var reason = ""
    @AppStorage(Reise.ortKey) private var reiseOrt = ""
    @AppStorage(Reise.datumKey) private var reiseDatum: Double = 0
    @State private var zeigeReise = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(T("card.reason"), selection: $reason) {
                        ForEach(LernZiel.anlaesse, id: \.self) { code in
                            Text(LernZiel.anlassName(code)).tag(code)
                        }
                    }
                    Picker(T("card.level"), selection: $level) {
                        ForEach(LernZiel.niveaus, id: \.self) { code in
                            Text(LernZiel.niveauName(code)).tag(code)
                        }
                    }
                    Picker(T("profile.minutes"), selection: $minutes) {
                        ForEach([5, 10, 15, 20], id: \.self) { value in
                            Text(T("q.minutes.value", value)).tag(value)
                        }
                    }
                } header: {
                    Text(T("me.plan.goal"))
                }
                Section {
                    Button {
                        zeigeReise = true
                    } label: {
                        HStack {
                            Text(T("card.trip")).foregroundStyle(Stil.tinte)
                            Spacer()
                            Text(reiseText).foregroundStyle(Stil.leise).multilineTextAlignment(.trailing)
                        }
                    }
                } footer: {
                    Text(T("trip.footer"))
                }
            }
            .scrollContentBackground(.hidden)
            .wortGrund()
            .navigationTitle(T("me.plan.change"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("round.done.close")) { dismiss() }
                }
            }
            .sheet(isPresented: $zeigeReise) { ReiseSheet() }
        }
    }

    private var reiseText: String {
        guard reiseDatum > 0 else { return T("card.trip.none") }
        let datum = Date(timeIntervalSince1970: reiseDatum).local(date: .numeric, time: .omitted)
        let ort = reiseOrt.trimmingCharacters(in: .whitespacesAndNewlines)
        return ort.isEmpty ? datum : ort + " · " + datum
    }
}

/// Reise einstellen: Ziel und Abreisedatum (nur auf dem iPhone). Zeigt den Reise-Streifen auf „Heute“.
struct ReiseSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Reise.ortKey) private var reiseOrt = ""
    @AppStorage(Reise.datumKey) private var reiseDatum: Double = 0
    @State private var ort = ""
    @State private var datum = CoreClock.now

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("trip.place"), text: $ort)
                    DatePicker(T("trip.date"), selection: $datum, in: CoreClock.now..., displayedComponents: .date)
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
                        reiseDatum = Reise.speicherwert(datum)
                        dismiss()
                    }
                }
            }
            .onAppear {
                ort = reiseOrt
                if reiseDatum > 0 {
                    datum = max(Date(timeIntervalSince1970: reiseDatum), CoreClock.now)
                } else {
                    datum = Calendar.current.date(byAdding: .month, value: 1, to: CoreClock.now) ?? CoreClock.now
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

/// Tägliche Erinnerung ein- und ausschalten, Uhrzeit wählen (lokal auf dem iPhone).
struct ErinnerungSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Erinnerung.enabledKey) private var reminder = false
    @AppStorage(Erinnerung.hourKey) private var reminderHour = 19
    @AppStorage(Erinnerung.minuteKey) private var reminderMinute = 0
    /// Mitteilungen sind in den iPhone-Einstellungen aus: sagen, statt still nichts zu schicken.
    @State private var verweigert = false

    private var reminderTime: Binding<Date> {
        Binding(
            get: { Calendar.current.date(bySettingHour: reminderHour, minute: reminderMinute, second: 0, of: .now) ?? .now },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                reminderHour = parts.hour ?? 19
                reminderMinute = parts.minute ?? 0
                planen()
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
                            if on { erlauben() } else { planen() }
                        }
                    if reminder {
                        DatePicker(T("profile.reminder.time"), selection: reminderTime, displayedComponents: .hourAndMinute)
                            .environment(\.locale, AppSprache.locale)
                    }
                } footer: {
                    Text(T("reminder.footer"))
                }
                if verweigert {
                    Section {
                        Text(T("reminder.denied")).foregroundStyle(Stil.tinte)
                        Button(T("reminder.openSettings")) {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        }
                    }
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
        .presentationDetents([.medium, .large])
        .task {
            // Später in den iPhone-Einstellungen abgeschaltet: der Schalter hier wäre sonst ein leeres Versprechen.
            if reminder { verweigert = await !Reminders.isAuthorized() }
        }
    }

    private func erlauben() {
        Task { @MainActor in
            let erlaubt = await Reminders.requestPermission()
            verweigert = !erlaubt
            if erlaubt { planen() } else { reminder = false }
        }
    }

    private func planen() { Erinnerung.planen(geuebtHeute: store.roundsToday() > 0) }
}
