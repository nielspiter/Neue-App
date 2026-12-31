import SwiftUI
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

/// Unterseiten von „Ich“.
enum IchZiel: Hashable {
    /// Wörter eines Stapels (Stufe ab 0).
    case stapel(Int)
    case sprache(SprachArt)
    case mehr
    case datenblatt
    case einstellungen
}

/// „Ich“: wie viele Wörter sitzen, wie lange jedes pausiert (fünf Stapel aus den eigenen Fotos), die Serie als Woche,
/// darunter die Einstellungen. Sprachen der App, Abo und Daten liegen hinter „Mehr“.
struct ProfileView: View {
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @AppStorage(AppRecipe.minutesKey) private var minutes = 10
    @AppStorage(Erinnerung.enabledKey) private var reminder = false
    @AppStorage(Erinnerung.hourKey) private var reminderHour = 19
    @AppStorage(Erinnerung.minuteKey) private var reminderMinute = 0
    @AppStorage(Reise.ortKey) private var reiseOrt = ""
    @AppStorage(Reise.datumKey) private var reiseDatum: Double = 0
    @State private var pfad = NavigationPath()
    @State private var blatt: Blatt?

    private enum Blatt: String, Identifiable {
        case plan, reise, erinnerung
        var id: String { rawValue }
    }

    var body: some View {
        let words = store.words(language: target)
        let jetzt = store.jetzt
        return NavigationStack(path: $pfad) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    kopf(sitzen: Merktreppe.sitzen(words))
                    Text(T("stair.title")).schrift(.notizStark).foregroundStyle(Stil.tinte)
                        .padding(.top, 18)
                        .padding(.bottom, 12)
                        .accessibilityAddTraits(.isHeader)
                    MerkStapel(stapel: Merktreppe.stapel(words)) { pfad.append(IchZiel.stapel($0)) }
                    serie(jetzt: jetzt).padding(.top, 14)
                    zeilen(jetzt: jetzt).padding(.top, 22)
                }
                .padding(.horizontal, Stil.rand)
                .padding(.top, 5)
                .padding(.bottom, 20)
            }
            .wortGrund()
            .unterUhr()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: IchZiel.self) { ziel in seite(ziel) }
            .navigationDestination(for: UUID.self) { id in SceneDetailView(sceneID: id) }
        }
        .sheet(item: $blatt) { blatt in
            switch blatt {
            case .plan: PlanAendernSheet()
            case .reise: ReiseSheet()
            case .erinnerung: ErinnerungSheet()
            }
        }
    }

    @ViewBuilder
    private func seite(_ ziel: IchZiel) -> some View {
        switch ziel {
        case .stapel(let stufe): StapelView(stufe: stufe)
        case .sprache(let art): SprachWahlView(art: art)
        case .mehr: MehrView()
        case .datenblatt: DatenblattView()
        case .einstellungen:
            CoreSettingsView(onDeleteAllData: { AppDaten.allesLoeschen(store: store) }) { EmptyView() }
                .navigationTitle(T("profile.settings"))
        }
    }

    private func kopf(sitzen: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(sitzen == 0 ? T("me.known.none") : TN("me.known", sitzen))
                .schrift(.kopf)
                .foregroundStyle(Stil.tinte)
                .accessibilityAddTraits(.isHeader)
            Text(T("me.known.explain")).schrift(.notiz).foregroundStyle(Stil.leise)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Serie

    private func serie(jetzt: Date) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(TN("today.streak", store.streak(now: jetzt))).schrift(.zwischen).foregroundStyle(Stil.tinte)
                .accessibilityAddTraits(.isHeader)
            WochenFelder(tage: Serie.letzteSieben(runden: store.rounds, heute: jetzt))
            // Nur wenn es einen freien Tag zu erklären gibt.
            if Serie.freierTagGenutzt(runden: store.rounds, heute: jetzt) {
                Text(T("me.free.used")).schrift(.klein).foregroundStyle(Stil.leise)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Einstellungen

    /// Reise eingetragen und noch nicht vorbei.
    private func reiseText(jetzt: Date) -> String {
        let datum = Date(timeIntervalSince1970: reiseDatum)
        guard reiseDatum > 0, Reise.stehtAn(datum, now: jetzt) else { return T("card.trip.none") }
        let tag = datum.local(.dateTime.day().month(.wide))
        let ort = reiseOrt.trimmingCharacters(in: .whitespacesAndNewlines)
        return ort.isEmpty ? tag : ort + ", " + tag
    }

    private func zeilen(jetzt: Date) -> some View {
        VStack(spacing: 0) {
            NavigationLink(value: IchZiel.sprache(.lern)) { EinstellZeile(titel: T("profile.target"), wert: Lernsprache.name(target)) }
            Button { blatt = .plan } label: { EinstellZeile(titel: T("profile.minutes"), wert: T("q.minutes.value", minutes)) }
            Button { blatt = .reise } label: { EinstellZeile(titel: T("card.trip"), wert: reiseText(jetzt: jetzt)) }
            Button { blatt = .erinnerung } label: {
                EinstellZeile(titel: T("card.reminder"),
                              wert: reminder ? String(format: "%02d:%02d", reminderHour, reminderMinute) : T("card.reminder.off"))
            }
            NavigationLink(value: IchZiel.mehr) { EinstellZeile(titel: T("me.more"), wert: T("me.more.value")) }
        }
        .buttonStyle(.plain)
    }
}

/// Wörter, die gerade gleich lange pausieren.
struct StapelView: View {
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @AppStorage(AppRecipe.minutesKey) private var minuten = 10
    let stufe: Int

    var body: some View {
        let stapel = Merktreppe.stapel(store.words(language: target))
        let woerter = stapel.indices.contains(stufe) ? Register.sortiert(stapel[stufe]) : []
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(TN("scene.words", woerter.count)).schrift(.kopf).foregroundStyle(Stil.tinte)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.bottom, 8)
                WortListe(woerter: woerter, fehlt: store.stand(language: target, minuten: minuten).fehlt)
            }
            .padding(.horizontal, Stil.rand)
            .padding(.bottom, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .wortGrund()
        .navigationTitle(T("stair.pause", TN("stair.days", Merktreppe.tage(stufe: stufe))))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// „Mehr“: Sprachen der App, Abo, Daten und Hilfe.
struct MehrView: View {
    @Environment(CoreServices.self) private var core
    @AppStorage(AppSprache.key) private var language = ""
    @AppStorage(Erklaersprache.key) private var native = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                NavigationLink(value: IchZiel.sprache(.app)) {
                    EinstellZeile(titel: T("me.row.appLanguage"), wert: language.isEmpty ? T("language.system") : AppSprache.nativeName(language))
                }
                NavigationLink(value: IchZiel.sprache(.erklaer)) {
                    EinstellZeile(titel: T("me.row.nativeLanguage"), wert: native.isEmpty ? T("language.system") : AppSprache.nativeName(native))
                }
                if core.purchases.hasAccess {
                    NavigationLink(value: IchZiel.einstellungen) { EinstellZeile(titel: T("contract.label"), wert: T("me.sub.active")) }
                } else {
                    Button { core.isPaywallPresented = true } label: {
                        EinstellZeile(titel: T("contract.label"), wert: TN("me.sub.free", core.gate.freeScansLeft))
                    }
                }
                NavigationLink(value: IchZiel.datenblatt) { EinstellZeile(titel: T("me.row.data"), wert: nil) }
                NavigationLink(value: IchZiel.einstellungen) { EinstellZeile(titel: T("profile.settings"), wert: nil) }
                if LookVariant.isTestBuild { gestaltung }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, Stil.rand)
            .padding(.vertical, 8)
        }
        .wortGrund()
        .navigationTitle(T("me.more"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

private extension MehrView {
    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    var gestaltung: some View {
        let gewaehlt: LookVariant = LookVariant.shown(lookRaw)
        return Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            EinstellZeile(titel: T("look.title"), wert: gewaehlt.title)
        }
    }
}

/// Zeile der Einstellungs-Liste: Name links, Wert rechts in Grau, Pfeil. Lange Texte brechen um.
struct EinstellZeile: View {
    let titel: String
    let wert: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    name.fixedSize()
                    Spacer(minLength: 0)
                    if let wert { angabe(wert).fixedSize() }
                }
                VStack(alignment: .leading, spacing: 2) {
                    name
                    if let wert { angabe(wert) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Stil.leise)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) { Haarlinie() }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var name: some View { Text(titel).schrift(.text).foregroundStyle(Stil.tinte) }
    private func angabe(_ text: String) -> some View { Text(text).schrift(.text).foregroundStyle(Stil.leise) }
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
            .overlay(alignment: .bottom) { Haarlinie() }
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
                .frame(maxWidth: .infinity, alignment: .leading)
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

/// Reise einstellen: Ziel und Abreisedatum (nur auf dem iPhone). Steht unter „Ich“.
struct ReiseSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Reise.ortKey) private var reiseOrt = ""
    @AppStorage(Reise.datumKey) private var reiseDatum: Double = 0
    @State private var ort = ""
    @State private var datum = CoreClock.now
    /// Stand beim Öffnen, sobald die Felder gefüllt sind.
    @State private var anfang: (ort: String, datum: Date)?

    private var geaendert: Bool { anfang.map { $0.ort != ort || $0.datum != datum } ?? false }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("trip.place"), text: $ort)
                    DatePicker(T("trip.date"), selection: $datum, in: CoreClock.now..., displayedComponents: .date)
                        .environment(\.locale, AppSprache.locale)
                        .environment(\.calendar, TextLanguage.calendar)
                } header: {
                    Text(Reise.restText(datum, now: CoreClock.now)).textCase(nil)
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
            // Geänderte Angaben gehen nicht durch ein Wischen verloren; „Abbrechen“ verwirft sie.
            .interactiveDismissDisabled(geaendert)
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
                    datum = TextLanguage.calendar.date(byAdding: .month, value: 1, to: CoreClock.now) ?? CoreClock.now
                }
                anfang = (ort, datum)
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
                        .tint(Stil.richtig)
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
