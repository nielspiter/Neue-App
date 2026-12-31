import SwiftUI
import SwiftData
import Speech
import StoreKit
import PhotoCore

/// Profil: groß die Dauer aller Gespräche, darunter leiser ihr Bild: je Gespräch ein Balken mit seinem Tag, kräftig nur der gewählte,
/// von ihm führt der Faden zu seinem Namen (`TalkBars`). Dann eine
/// kurze Liste: Speicher und Datenblatt, Abo, Sprachen, Teilen und die Frage nach dem Einverständnis; darunter Rechtliches als Wörter und ganz unten Löschen.
/// Eigene Seite statt `CoreSettingsView`, weil deren Datenschutz-Block von Fotos und einem KI-Dienst spricht
/// (Wunsch an den Kern in APP.md).
struct ProfileView: View {
    @Binding var path: NavigationPath
    @Environment(\.openPlus) private var openPlus
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var conversations: [Conversation]
    @AppStorage("wortlaut.language") private var language = ""
    @AppStorage(AppLanguageChoice.storageKey) private var appLanguage = ""
    @AppStorage(ConsentNote.key) private var consentEachTime = true
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var options = ExportOptions.saved
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var restoreMessage: String?
    @State private var bytes: Int64 = 0

    private typealias P = AppRecipe.Palette
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    var body: some View {
        ScrollViewReader { proxy in
            List {
                Text(T("me.title")).paperTitle().plainRow(top: 12, bottom: 12)
                overview.plainRow(bottom: conversations.isEmpty ? 10 : 32)
                if isBold { boldSettings } else {
                    storage
                    settings
                    backupNote
                }
                Color.clear.frame(height: 14).accessibilityHidden(true).plainRow()
                legal
                // Gefährliche Aktion räumlich abgesetzt, mit Rückfrage.
                Button { confirmDelete = true } label: {
                    Text(T("me.delete")).font(.body).foregroundStyle(P.danger)
                        .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("me.delete")
                .plainRow(top: 14, bottom: 12)
                .id("end")
                if LookVariant.isTestBuild { lookSwitch }
            }
            // Nur für Bildschirmfotos: `-shotEnd YES` zeigt das Ende der Seite, `-shotSheet deleteAll` die Rückfrage.
            .task {
                let defaults = UserDefaults.standard
                guard defaults.bool(forKey: "shotEnd") || defaults.string(forKey: "shotSheet") == "deleteAll" else { return }
                try? await Task.sleep(for: .milliseconds(500))
                proxy.scrollTo("end", anchor: .bottom)
                if defaults.string(forKey: "shotSheet") == "deleteAll" { confirmDelete = true }
            }
        }
        .listStyle(.plain)
        .environment(\.defaultMinListRowHeight, 1)
        .scrollContentBackground(.hidden)
        .background(P.paper)
        .coversStatusBar()
        .manageSubscriptionsSheet(isPresented: $showManage)
        .onAppear {
            bytes = UserDefaults.standard.bool(forKey: "seedDemo") ? DemoData.bytes(of: conversations) : Storage.usedBytes()
            options = .saved
        }
        .confirmationDialog(T("me.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("me.delete.confirm"), role: .destructive) { deleteAll() }
        } message: {
            Text(T("me.delete.body"))
        }
        .alert(restoreMessage ?? "", isPresented: Binding(get: { restoreMessage != nil }, set: { if !$0 { restoreMessage = nil } })) {
            Button(T("common.ok")) {}
        }
    }

    // MARK: Überblick

    private var overview: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !conversations.isEmpty {
                let total = conversations.reduce(0) { $0 + $1.duration }
                DurationLabel(seconds: total, size: isBold ? 46 : 64, style: .largeTitle)
                    .tracking(-1)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .padding(.leading, -2)
                Text(conversations.count == 1 ? T("me.total.one") : T("me.total", conversations.count))
                    .font(.body).foregroundStyle(P.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !talks.isEmpty { TalkBars(talks: talks, height: isBold ? 56 : 80) { path.append($0) }.padding(.top, 20) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Belegter Speicher und Datenblatt als erste Zeile der Liste.
    private var storage: some View {
        row(T("me.used", ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)), value: T("me.datasheet.open")) {
            path.append(Route.dataSheet)
        }
    }

    /// Die letzten Gespräche, ältestes links.
    private var talks: [Conversation] {
        Array(conversations.sorted { $0.createdAt < $1.createdAt }.suffix(TalkBars.most))
    }

    // MARK: Liste

    @ViewBuilder private var settings: some View {
        plusRow
        appLanguageRow
        recognitionRow
        sharingRow
        consentRows
    }

    /// Neue Gestaltung: dieselben Zeilen in drei Gruppen, jede mit ihrem Namen und Luft davor.
    @ViewBuilder private var boldSettings: some View {
        groupTitle(T("me.group.app"), top: 0)
        plusRow
        appLanguageRow
        sharingRow
        groupTitle(T("me.group.recording"))
        recognitionRow
        consentRows
        groupTitle(T("me.group.data"))
        storage
        backupNote
    }

    private func groupTitle(_ text: String, top: CGFloat = 28) -> some View {
        Text(text).font(.subheadline.weight(.semibold)).foregroundStyle(P.muted)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .plainRow(top: top, bottom: 2)
    }

    private var backupNote: some View {
        Text(T("me.backup")).font(.subheadline).foregroundStyle(P.muted)
            .fixedSize(horizontal: false, vertical: true)
            .plainRow(top: 8, bottom: 8)
    }

    @ViewBuilder private var plusRow: some View {
        let hasPlus = core.purchases.hasPlus || DemoData.showsPlus
        if hasPlus {
            row(T("me.plus"), value: T("me.plus.active")) { showManage = true }.accessibilityHint(T("me.manage"))
        } else {
            freeWeek
        }
    }

    private var appLanguageRow: some View {
        Menu {
            Picker(T("me.appLanguage"), selection: $appLanguage) {
                Text(T("me.appLanguage.system")).tag("")
                ForEach(AppLanguageChoice.codes, id: \.self) { code in
                    Text(AppLanguageChoice.ownName(code)).tag(code)
                }
            }
        } label: {
            rowLabel(T("me.appLanguage"), detail: nil, symbol: "chevron.up.chevron.down",
                     value: AppLanguageChoice.chosen.isEmpty ? T("me.appLanguage.system") : AppLanguageChoice.ownName(AppLanguageChoice.chosen))
        }
        .plainRow()
    }

    private var recognitionRow: some View {
        row(T("me.language"), value: Self.shortLanguageName(recognitionLanguage)) { path.append(Route.recognitionLanguage) }
    }

    private var sharingRow: some View {
        row(T("me.export"), value: options.speakers ? T("me.export.speakersOn") : T("me.export.speakersOff")) { path.append(Route.sharing) }
    }

    @ViewBuilder private var consentRows: some View {
        Toggle(isOn: $consentEachTime) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("me.consent")).font(.body).foregroundStyle(P.ink)
                Text(AppLanguageChoice.quoted(T("consent.title"))).font(.footnote).foregroundStyle(P.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .tint(P.toggle)
        // Der Schalter des Systems zeichnet rechts wenige Punkte über seinen Rahmen hinaus.
        .padding(.trailing, 4)
        .padding(.vertical, 12)
        .frame(minHeight: 66)
        .overlay(alignment: .bottom) { line }
        .plainRow()
        // Eine Rechtsfolge gehört nicht ins Kleingedruckte: 15 Punkt wie die übrigen Hinweise, in lesbarem Grau, aber ohne die Liste zu beschweren.
        Text(T("me.consent.footer")).font(.subheadline).foregroundStyle(P.muted)
            .fixedSize(horizontal: false, vertical: true)
            .plainRow(top: 12, bottom: 12)
    }

    /// Nur in Testversionen: zwischen der bisherigen und der neuen Gestaltung wechseln.
    private var lookSwitch: some View {
        Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            rowLabel(T("look.title"), detail: nil, symbol: "chevron.up.chevron.down", value: LookVariant.shown(lookRaw).title)
        }
        .plainRow(bottom: 12)
    }

    /// Ohne Abo: je Gratis-Gespräch dieser Woche ein Stück, dunkel = schon aufgenommen.
    private var freeWeek: some View {
        let dates = Allowance.counted(conversations.map(\.countedAt), logged: Allowance.logged())
        let left = Allowance.leftThisWeek(dates: dates, now: AppClock.now)
        return Button { openPlus() } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Text(T("me.plus")).font(.body).foregroundStyle(P.ink).frame(maxWidth: .infinity, alignment: .leading)
                    Text(T("me.try")).font(.body.weight(.semibold)).foregroundStyle(P.ink)
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(P.muted).iconSize()
                        .frame(width: 16)
                        .accessibilityHidden(true)
                }
                HStack(spacing: 3) {
                    ForEach(0..<Allowance.freePerWeek, id: \.self) { index in
                        RoundedRectangle(cornerRadius: 3.5).fill(index < Allowance.freePerWeek - left ? P.ink : P.voice3).frame(height: 12)
                    }
                }
                .accessibilityHidden(true)
                Text(left > 1 ? T("home.left", left) : left == 1 ? T("home.left.one") : T("home.left.none"))
                    .font(.subheadline).foregroundStyle(P.muted)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 14)
            .overlay(alignment: .bottom) { line }
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
        .plainRow()
    }

    /// Selten gebraucht, deshalb als Wörter statt als vier weitere Zeilen.
    @ViewBuilder private var legal: some View {
        ChipLayout(spacing: 22, rowSpacing: 0) {
            word(T("me.restore")) {
                Task { restoreMessage = PlusPlan.restoreMessage(await core.purchases.restorePurchases()) }
            }
            if let support = core.config.legal.support { word(T("me.support")) { openURL(support) } }
            word(T("me.privacy")) { openURL(core.config.legal.privacy) }
            word(T("me.terms")) { openURL(core.config.legal.terms) }
        }
        .plainRow()
        smallPrint(T("me.footer", Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"))
    }

    private func word(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(P.ink)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        // Mehrere Knöpfe in einer Listenzeile: Ohne eigenen Stil löste jeder Tipp alle aus.
        .buttonStyle(.plain)
    }

    private func row(_ title: String, detail: String? = nil, symbol: String? = "chevron.right", value: String? = nil,
                     action: @escaping () -> Void) -> some View {
        Button(action: action) { rowLabel(title, detail: detail, symbol: symbol, value: value) }
            .buttonStyle(.plain)
            .plainRow()
    }

    /// Links das Wort, rechts der jetzige Wert; bei sehr großer Schrift untereinander.
    private func rowLabel(_ title: String, detail: String?, symbol: String?, value: String?) -> some View {
        let layout = typeSize >= .xxxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 14))
        return HStack(spacing: 8) {
            layout {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.body).foregroundStyle(P.ink)
                    if let detail { Text(detail).font(.footnote).foregroundStyle(P.muted) }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                if let value { Text(value).font(.body).foregroundStyle(P.muted).multilineTextAlignment(.leading) }
            }
            if let symbol {
                Image(systemName: symbol).font(.footnote.weight(.semibold)).foregroundStyle(P.muted).iconSize()
                    .frame(width: 16)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 10)
        .frame(minHeight: detail == nil ? 54 : 66)
        .overlay(alignment: .bottom) { line }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var line: some View { Rectangle().fill(P.line).frame(height: 1) }

    private func smallPrint(_ text: String) -> some View {
        Text(text).font(.footnote).foregroundStyle(P.muted)
            .fixedSize(horizontal: false, vertical: true)
            .plainRow(top: 12, bottom: 12)
    }

    private var recognitionLanguage: String { language.isEmpty ? Recorder.preferredLanguage : language }

    static let languages = ["de-DE", "de-AT", "de-CH", "en-GB", "en-US", "fr-FR", "es-ES", "it-IT",
                            "pt-PT", "nl-NL", "pl-PL", "tr-TR"]

    static func languageName(_ code: String) -> String {
        AppLanguageChoice.locale.localizedString(forIdentifier: code) ?? code
    }

    /// Kurz für die Zeile unter „Ich“: „Deutsch“ (das Land steht in der Auswahl).
    static func shortLanguageName(_ code: String) -> String {
        AppLanguageChoice.locale.localizedString(forLanguageCode: String(code.prefix(2)))?.capitalized(with: AppLanguageChoice.locale) ?? code
    }

    static func isOnDevice(_ code: String) -> Bool {
        SFSpeechRecognizer(locale: Locale(identifier: code))?.supportsOnDeviceRecognition ?? false
    }

    /// Schließt erst alle offenen Abschriften, löscht dann wirklich alles und sagt, ob es gelungen ist.
    private func deleteAll() {
        NotificationCenter.default.post(name: Player.stopAll, object: nil)
        NotificationCenter.default.post(name: Removal.willDelete, object: nil)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            let done = Removal.deleteEverything(context: context)
            NotificationCenter.default.post(name: RecentSearches.didChange, object: nil)
            bytes = Storage.usedBytes()
            restoreMessage = done ? T("me.delete.done") : T("me.delete.failed")
        }
    }
}

/// Wie lange in einem Gespräch wer sprach, in Sekunden (reine Rechnung).
struct TalkShare: Identifiable, Equatable {
    let id: UUID
    var others: Double = 0
    var me: Double = 0
    /// Ohne Namen.
    var unknown: Double = 0

    init(_ band: Band, id: UUID = UUID()) {
        self.id = id
        for span in band.spans {
            let length = max(0, span.end - span.start)
            switch span.voice {
            case .first, .third: others += length
            case .me: me += length
            case .unknown: unknown += length
            }
        }
    }
}

/// Das Bild des Profils: je Gespräch ein Balken, so lang wie gesprochen wurde. Über der Linie die anderen, darunter „Ich“, in den
/// Farben des Streifens; ohne Namen liegt er grau auf der Linie. Unter jedem Balken steht sein Tag, bei
/// mehreren am selben Tag auch die Uhrzeit. Ein Tipp wählt einen Balken: Der
/// Faden führt von ihm zum Namen des Gesprächs und wer wie lange sprach; ein Tipp darauf öffnet es. Gewählt ist zuerst das neueste.
struct TalkBars: View {
    let talks: [Conversation]
    /// Höhe des Bilds; in der neuen Gestaltung flacher.
    var height: CGFloat = 80
    let onOpen: (Conversation) -> Void
    @State private var chosen: UUID?
    /// Mehr passten nur mit Tagen kleiner als 11 Punkt nebeneinander.
    static let most = 6
    private static let gap: CGFloat = 8
    /// Höhe des Bogens zwischen den Tagen und dem Namen.
    private static let bend: CGFloat = 20
    /// Höhe einer Zeile unter den Balken.
    private static let dayLine: CGFloat = 16
    private typealias P = AppRecipe.Palette

    var body: some View {
        let shares = talks.map { TalkShare(BandCache.band(for: $0), id: $0.id) }
        let index = talks.firstIndex { $0.id == chosen } ?? talks.count - 1
        return VStack(alignment: .leading, spacing: 0) {
            Canvas { context, size in Self.draw(shares, chosen: index, in: context, size: size) }
                .frame(height: height)
                .accessibilityHidden(true)
            days(index).padding(.top, 6)
            if talks.indices.contains(index) { name(talks[index], share: shares[index], index: index) }
        }
        // Die Tippfläche eines Balkens reicht über seine ganze Höhe.
        .overlay(alignment: .top) { keys(index) }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Wenige Gespräche werden keine breiten Klötze.
    private static func barWidth(_ count: Int, in width: CGFloat) -> CGFloat {
        let places = CGFloat(max(count, 6))
        return max(1, (width - (places - 1) * gap) / places)
    }

    /// Mitte eines Balkens.
    nonisolated static func middle(of index: Int, count: Int, in width: CGFloat) -> CGFloat {
        let places = CGFloat(max(count, 6))
        let bar = max(1, (width - (places - 1) * 8) / places)
        return CGFloat(index) * (bar + 8) + bar / 2
    }

    /// Welche Gespräche den Tag mit einem anderen teilen: Dort steht die Uhrzeit dabei.
    nonisolated static func sharesDay(_ dates: [Date], calendar: Calendar = TextLanguage.calendar) -> [Bool] {
        dates.map { date in dates.filter { calendar.isDate($0, inSameDayAs: date) }.count > 1 }
    }

    /// „17. Dez.“ unter jedem Balken, der gewählte kräftig.
    private func days(_ selected: Int) -> some View {
        let shared = Self.sharesDay(talks.map(\.createdAt))
        return HStack(alignment: .top, spacing: Self.gap) {
            ForEach(Array(talks.enumerated()), id: \.element.id) { index, talk in
                VStack(spacing: 0) {
                    Text(PlusPlan.shortDay(talk.createdAt)).frame(height: Self.dayLine)
                    if shared[index] { Text(DayText.time(talk.createdAt)).frame(height: Self.dayLine) }
                }
                .font(.footnote.weight(index == selected ? .semibold : .regular)).monospacedDigit()
                .foregroundStyle(index == selected ? P.ink : P.muted)
                .lineLimit(1).minimumScaleFactor(0.85)
                .frame(maxWidth: .infinity)
            }
            // Dieselben Plätze wie die Balken.
            ForEach(talks.count..<max(talks.count, 6), id: \.self) { _ in Color.clear.frame(maxWidth: .infinity, maxHeight: 1) }
        }
        .dynamicTypeSize(...DynamicTypeSize.large)
        .accessibilityHidden(true)
    }

    private func keys(_ selected: Int) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(talks.enumerated()), id: \.element.id) { index, talk in
                Button { Haptics.tick(); chosen = talk.id } label: { Color.clear.contentShape(Rectangle()) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(talk.title + ", " + DayText.row(talk.createdAt, now: AppClock.now) + ", " + DurationText.full(talk.duration))
                    .accessibilityAddTraits(index == selected ? .isSelected : [])
            }
            ForEach(talks.count..<max(talks.count, 6), id: \.self) { _ in Color.clear.allowsHitTesting(false) }
        }
        .frame(height: height + 26)
        .padding(.horizontal, -Self.gap / 2)
    }

    /// Der gewählte Balken in Worten; zugleich die Legende der Farben.
    private func name(_ talk: Conversation, share: TalkShare, index: Int) -> some View {
        Button { onOpen(talk) } label: {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(talk.title).font(.body.weight(.semibold)).foregroundStyle(P.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    ChipLayout(spacing: 16, rowSpacing: 2) {
                        if share.others > 0 { key(.first, T("me.bars.others"), share.others) }
                        if share.me > 0 { key(.me, T("speaker.me"), share.me) }
                        if share.unknown > 0 { key(.unknown, T("home.unnamed"), share.unknown) }
                    }
                    .quietText()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(P.muted).iconSize()
                    .frame(width: 16)
                    .accessibilityHidden(true)
            }
            .padding(.leading, ThreadPath.indent)
            .padding(.top, Self.bend + 8)
            .frame(minHeight: 44)
            .background { thread(index) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private func thread(_ index: Int) -> some View {
        let shared = Self.sharesDay(talks.map(\.createdAt))
        // Haben nur andere Balken eine zweite Zeile, beginnt der Faden trotzdem direkt unter dem eigenen Tag.
        let lift: CGFloat = shared.contains(true) && !shared[index] ? Self.dayLine : 0
        return Canvas { context, size in
            let start = CGPoint(x: Self.middle(of: index, count: talks.count, in: size.width), y: 2)
            let path = ThreadPath.path(from: start, turn: lift + Self.bend - 4, to: size.height - 3)
            context.stroke(path, with: .color(P.muted), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
        }
        .padding(.top, -lift)
    }

    private func key(_ voice: Band.Voice, _ name: String, _ seconds: Double) -> some View {
        HStack(spacing: 7) {
            RoundedRectangle(cornerRadius: 3).fill(ConversationBand.color(voice)).frame(width: 16, height: 9)
            Text(name + " " + DurationText.full(seconds)).font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
        }
    }

    private static func draw(_ talks: [TalkShare], chosen: Int, in context: GraphicsContext, size: CGSize) {
        // Ohne Namen zählt je zur Hälfte nach oben und unten.
        let above = talks.map { $0.others + $0.unknown / 2 }.max() ?? 0, below = talks.map { $0.me + $0.unknown / 2 }.max() ?? 0
        guard above + below > 0 else { return }
        let scale = (size.height - 3) / CGFloat(above + below)
        let line = CGFloat(above) * scale + 1.5
        let width = barWidth(talks.count, in: size.width)
        context.fill(Path(CGRect(x: 0, y: line - 0.75, width: size.width, height: 1.5)), with: .color(P.line))
        for (index, talk) in talks.enumerated() {
            let x = CGFloat(index) * (width + gap)
            func bar(_ y: CGFloat, _ height: CGFloat, _ voice: Band.Voice) {
                let rect = CGRect(x: x, y: y, width: width, height: height)
                // Nur das gewählte Gespräch kräftig: Sonst sähe man zuerst die Balken der anderen.
                let color = ConversationBand.color(voice).opacity(index == chosen ? 1 : 0.55)
                context.fill(Path(roundedRect: rect, cornerRadius: min(4, height / 2)), with: .color(color))
            }
            let half = CGFloat(talk.unknown / 2) * scale
            if talk.unknown > 0 { bar(line - max(3, half), max(6, half * 2), .unknown) }
            if talk.others > 0 {
                let length = max(6, CGFloat(talk.others) * scale)
                bar(line - half - 1 - length, length, .first)
            }
            if talk.me > 0 { bar(line + half + 1, max(6, CGFloat(talk.me) * scale), .me) }
        }
    }
}

/// Datenblatt: was gespeichert und was übertragen wird (Pflicht nach Projekt-Regel).
struct DataSheetView: View {
    private typealias P = AppRecipe.Palette

    var body: some View {
        List {
            block(T("data.stored"), [T("data.stored.audio"), T("data.stored.text"), T("data.stored.settings"), T("data.stored.count")])
            block(T("data.sent"), [T("data.sent.nothing")])
            block(T("data.backup"), [T("data.backup.body")])
            block(T("data.speech"), [T("data.speech.body")])
            block(T("data.share"), [T("data.share.body")])
        }
        .listStyle(.plain)
        .environment(\.defaultMinListRowHeight, 1)
        .scrollContentBackground(.hidden)
        .background(P.paper)
        .navigationTitle(T("me.datasheet"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(P.paper, for: .navigationBar)
    }

    /// Überschrift, darunter die Sätze mit Haarlinien dazwischen, wie auf den übrigen Seiten.
    @ViewBuilder
    private func block(_ title: String, _ lines: [String]) -> some View {
        Text(title).paperHeading()
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .plainRow(top: 22, bottom: 2)
        ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
            VStack(alignment: .leading, spacing: 0) {
                if index > 0 { Rectangle().fill(P.line).frame(height: 1) }
                Text(line).font(.body).foregroundStyle(P.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 10)
            }
            .plainRow()
        }
    }
}

/// Teilen-Einstellungen: oben, wie der geteilte Text aussieht, darunter die zwei Schalter, die ihn ändern.
struct ExportSettingsView: View {
    @State private var options = ExportOptions.saved
    @State private var sample = Array(DemoData.appointment().prefix(3))
    private typealias P = AppRecipe.Palette

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("me.export.preview")).font(.subheadline).foregroundStyle(P.muted)
                    .fixedSize(horizontal: false, vertical: true)
                preview.padding(.top, 10).padding(.bottom, 14)
                toggle(T("me.export.speakers"), $options.speakers)
                toggle(T("me.export.timestamps"), $options.timestamps)
            }
            .padding(.horizontal, AppRecipe.margin)
            .padding(.vertical, 16)
        }
        .pageText()
        .background(P.paper.ignoresSafeArea())
        .navigationTitle(T("me.export"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(P.paper, for: .navigationBar)
        .onChange(of: options) { _, value in value.save() }
    }

    /// Dieselben Kopfzeilen wie in der geteilten Datei (`Exporter.label`).
    private var preview: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(sample) { segment in
                let label = Exporter.label(segment, options: options)
                (Text(label.isEmpty ? "" : label + ": ").fontWeight(.semibold) + Text(segment.text))
                    .font(.body).monospacedDigit().foregroundStyle(P.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .paperCard(padding: 18)
        .accessibilityElement(children: .combine)
    }

    private func toggle(_ title: String, _ isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) { Text(title).font(.body).foregroundStyle(P.ink).fixedSize(horizontal: false, vertical: true) }
            .tint(P.toggle)
            .padding(.trailing, 4)
            .padding(.vertical, 12)
            .overlay(alignment: .bottom) { Rectangle().fill(P.line).frame(height: 1) }
    }
}

/// Sprache der Erkennung wählen. Kann das iPhone sie noch nicht ohne Internet, steht hier, wie sie geladen wird;
/// ab iOS 26 geht das direkt in der App (geladen wird nur das Sprachpaket von Apple, Ton wird nie gesendet).
struct RecognitionLanguageView: View {
    @AppStorage("wortlaut.language") private var language = ""
    @State private var pack = SpeechPack()
    private var selection: String { language.isEmpty ? Recorder.preferredLanguage : language }

    private typealias P = AppRecipe.Palette

    var body: some View {
        List {
            if !pack.worksOffline || pack.isOffered || pack.state == .ready {
                Section {
                    if !pack.worksOffline {
                        Text(T("me.language.notOnDevice")).font(.subheadline).foregroundStyle(P.ink)
                    }
                    if pack.isOffered {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(T("pack.title")).font(.headline).foregroundStyle(P.ink)
                            Text(T("pack.body")).font(.subheadline).foregroundStyle(P.muted)
                            SpeechPackButton(pack: pack)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                    } else if pack.state == .ready {
                        Text(T("pack.done")).font(.subheadline).foregroundStyle(P.ink)
                    }
                }
                .listRowBackground(P.card)
            }
            Section {
                ForEach(ProfileView.languages, id: \.self) { code in
                    Button { language = code } label: {
                        HStack {
                            Text(ProfileView.languageName(code)).foregroundStyle(P.ink)
                            Spacer()
                            if code == selection { Image(systemName: "checkmark").fontWeight(.semibold).foregroundStyle(P.ink) }
                        }
                    }
                    .accessibilityAddTraits(code == selection ? AccessibilityTraits.isSelected : AccessibilityTraits())
                }
            }
            .listRowBackground(P.card)
        }
        .scrollContentBackground(.hidden)
        .background(P.paper)
        .navigationTitle(T("me.language"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(P.paper, for: .navigationBar)
        .task(id: selection) { await pack.check(selection) }
    }
}
