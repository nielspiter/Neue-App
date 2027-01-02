import SwiftUI
import PhotoCore

/// Ziel einer Übe-Einheit: ein Abschnitt oder das ganze Stück.
struct PracticeTarget: Identifiable, Equatable {
    let id = UUID()
    let pieceID: UUID
    let sectionID: UUID?
    var isWhole = false
}

/// Stand des selbst gewählten Abschnitts. Ohne Ansicht, damit es prüfbar ist.
struct PultFocus: Equatable {
    let id: UUID?
    let status: SectionStatus?
    let passes: Int

    init(_ section: PieceSection?) {
        id = section?.id
        status = section?.state.status
        passes = section?.state.cleanPasses ?? 0
    }

    /// Eben im Zieltempo sauber gespielt; einen schon sauberen Abschnitt nur zu wählen zählt nicht.
    func isDone(since old: PultFocus) -> Bool { id != nil && id == old.id && status == .clean && passes > old.passes }
}

/// Start: das heutige Stück auf dem Pult. Titel mit dem Stand des ganzen Stücks, was drankommt, das Tempo groß, Tempotreppe, ein Knopf. Alles ohne Rollen.
struct PultView: View {
    @Environment(PieceStore.self) private var store
    @Environment(\.nav) private var nav
    @AppStorage(AppRecipe.minutesKey) private var goal = 20
    @State private var focusID: UUID?
    @State private var showDate = false
    @Environment(\.dynamicTypeSize) private var typeSize
    private var large: Bool { typeSize.isAccessibilitySize }
    /// Neue Gestaltung (nur Testversionen): das Stück als Säulen.
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if let piece = store.todayPiece {
                            if isBold, playsAll(piece) {
                                doneContent(piece, width: geo.size.width)
                            } else if isBold, let section = focus(piece) {
                                columnsContent(piece, section, width: geo.size.width)
                            } else {
                                content(piece, geo.size)
                            }
                        } else if isBold {
                            emptySteps
                        } else {
                            empty
                        }
                    }
                    .pultMargins()
                    .frame(maxWidth: .infinity, minHeight: geo.size.height, alignment: .topLeading)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            // Bei sehr großer Schrift steht der Hauptknopf fest über der Menüleiste, sonst wäre er erst nach dem Rollen zu sehen.
                // Die Linie sagt, dass darunter noch etwas kommt.
            if large, let piece = store.todayPiece, let section = focus(piece) {
                mainButton(piece, section).pultMargins().padding(.vertical, 10).pultFooter()
            } else if large, isBold, store.todayPiece == nil {
                scanButton.pultMargins().padding(.vertical, 10).pultFooter()
            }
        }
        .pultBackground()
        .sheet(isPresented: $showDate) {
            if let piece = store.todayPiece { PerformanceDateSheet(pieceID: piece.id) }
        }
        // Der selbst gewählte Abschnitt sitzt: Jetzt schlägt das Pult wieder selbst vor, was drankommt.
        .onChange(of: PultFocus(store.todayPiece?.section(focusID))) { old, new in
            if new.isDone(since: old) { focusID = nil }
        }
    }

    private func focus(_ piece: Piece) -> PieceSection? {
        piece.section(focusID) ?? piece.nextSection ?? piece.sections.first
    }

    /// Alles sauber und kein Abschnitt gewählt: Heute ist das ganze Stück dran.
    private func playsAll(_ piece: Piece) -> Bool { piece.isDone && focusID == nil }

    private func mainButton(_ piece: Piece, _ section: PieceSection) -> some View {
        let all = playsAll(piece)
        return Button { nav.practice(PracticeTarget(pieceID: piece.id, sectionID: section.id, isWhole: all)) } label: {
            Text(all ? T("pult.playAll") : Self.practiceTitle(section)).lineLimit(1)
        }
        .buttonStyle(.pult)
        .pultLargeLabel()
        .accessibilityIdentifier("practice")
    }

    /// „Takte 9–16 üben“: Der Knopf sagt, was gleich drankommt.
    static func practiceTitle(_ section: PieceSection) -> String {
        section.fromBar == section.toBar ? T("pult.practice.bar", section.fromBar) : T("pult.practice.bars", section.fromBar, section.toBar)
    }

    // MARK: Neue Gestaltung

    /// Titel, ein großer Satz mit dem, was noch fehlt, darunter der gewählte Abschnitt, das ganze Stück als Säulen, ein Knopf. Tipps und Noten zum
    /// Abschnitt stehen auf der Übe-Seite.
    @ViewBuilder
    private func columnsContent(_ piece: Piece, _ section: PieceSection, width: CGFloat) -> some View {
        let isSmall = Stil.isSmall
        header(piece, width: width)
        underTitle(piece)
        PultTitle(TempoGap.headline(section.state, target: piece.targetBpm), style: isSmall ? .title3 : .title2)
            .lineLimit(large ? nil : 1)
            .minimumScaleFactor(large ? 1 : 0.75)
            .accessibilityLabel(TempoGap.text(section.state, target: piece.targetBpm))
            .padding(.top, large ? 20 : isSmall ? 6 : 18)
        // Auf dem SE wird der lange Satz darüber kleiner gesetzt; die Zeile bleibt darunter die zweite.
        sectionMenu(piece, section, style: isSmall && !large ? .subheadline : .body, weight: .regular)
        if large {
            PultBalken(piece: piece, selected: section.id) { focusID = $0 }.padding(.top, 20)
            Spacer(minLength: 0)
            below(piece).padding(.top, 8)
        } else {
            PultSaeulen(piece: piece, selected: section.id, width: width) { focusID = $0 }.padding(.top, isSmall ? 8 : 20)
            mainButton(piece, section).padding(.top, isSmall ? 8 : 16)
            foot(piece)
        }
    }

    /// Alles sauber: Die Säulen sind eine Fläche geworden, heute ist das ganze Stück dran.
    @ViewBuilder
    private func doneContent(_ piece: Piece, width: CGFloat) -> some View {
        let isSmall = Stil.isSmall
        header(piece, width: width)
        underTitle(piece)
        TitleBlock(title: T("pult.done.title"), sub: T("pult.done.line"), style: .title2, subStyle: .body).padding(.top, isSmall ? 10 : 22)
        if large {
            Text(PultFertig.text(piece)).stil(.body, .medium).padding(.top, 20)
            PultBalken(piece: piece) { focusID = $0 }.padding(.top, 8)
            Spacer(minLength: 0)
            below(piece).padding(.top, 8)
        } else {
            // Wie die Säulen nimmt die Fläche die ganze Höhe zwischen Text und Knopf.
            PultFertig(piece: piece, width: width) { focusID = $0 }.padding(.top, isSmall ? 0 : 8)
            if let section = focus(piece) { mainButton(piece, section).padding(.top, isSmall ? 8 : 16) }
            foot(piece)
        }
    }

    /// „Beispiel“ oder der Komponist. Wie viele Abschnitte sauber sind, steht an den Säulen.
    @ViewBuilder
    private func underTitle(_ piece: Piece) -> some View {
        let text: String = piece.isExample ? T("pult.example") : large ? "" : piece.composer
        if !text.isEmpty { Text(text).stil(.subheadline, .regular, Stil.muted).lineLimit(large ? 3 : 1) }
    }

    /// Heute geübt und der Auftritt in einer Zeile, so groß, wie sie hineinpasst; passt sie gar nicht, untereinander.
    private func foot(_ piece: Piece) -> some View {
        ViewThatFits(in: .horizontal) {
            footLine(piece, .body)
            footLine(piece, .subheadline)
            VStack(alignment: .leading, spacing: 0) {
                footMinutes(.subheadline)
                footPerformance(piece, .subheadline)
            }
        }
        .padding(.top, Stil.isSmall ? 0 : 6)
        .padding(.bottom, Stil.isSmall ? 0 : 6)
    }

    private func footLine(_ piece: Piece, _ style: Font.TextStyle) -> some View {
        HStack(spacing: 0) {
            footMinutes(style)
            Spacer(minLength: 16)
            footPerformance(piece, style)
        }
    }

    private func footMinutes(_ style: Font.TextStyle) -> some View {
        let minutes = DiaryMath.minutes(store.sessions, on: store.today)
        let text = minutes >= goal ? T("pult.today.done", minutes) : T("pult.today", minutes, goal)
        return Button { nav.show(.diary) } label: { footText(text, style, Stil.ink) }
            .buttonStyle(.plain)
            .accessibilityHint(T("tab.diary"))
            .accessibilityIdentifier("footMinutes")
    }

    private func footPerformance(_ piece: Piece, _ style: Font.TextStyle) -> some View {
        let isSet = piece.performanceDate != nil
        return Button {
            if isSet { nav.open(piece) } else { showDate = true }
        } label: { footText(shortPerformance(piece), style, isSet ? Stil.ink : Stil.accent) }
            .buttonStyle(.plain)
            // Vorgelesen auch das Datum selbst.
            .accessibilityLabel(isSet ? T("pult.performance") + ", " + performance(piece) : T("pult.performance.set"))
            .accessibilityIdentifier("footPerformance")
    }

    private func footText(_ text: String, _ style: Font.TextStyle, _ color: Color) -> some View {
        Text(text).stil(style, .regular, color).lineLimit(1).frame(minHeight: 44).contentShape(Rectangle())
    }

    /// „Auftritt in 41 Tagen“. Das Datum steht beim Stück, dahin führt der Tipp.
    private func shortPerformance(_ piece: Piece) -> String {
        guard let date = piece.performanceDate else { return T("pult.performance.set") }
        let isPast = TextLanguage.calendar.startOfDay(for: date) < TextLanguage.calendar.startOfDay(for: store.today)
        if isPast { return T("pult.performance") + " · " + performance(piece) }
        return T("pult.performance") + " " + PracticePlan.dayText(PracticePlan.daysLeft(until: date, from: store.today))
    }

    /// Leeres Pult: der Weg vom Blatt zum Übeplan in drei Bildern statt einer Treppe ohne Worte.
    @ViewBuilder
    private var emptySteps: some View {
        HStack(alignment: .top, spacing: 12) {
            PultTitle(T("pult.empty.title")).padding(.top, 5)
            Spacer(minLength: 0)
            profileButton
        }
        PultWeg().padding(.top, Stil.isSmall ? 6 : 18)
        Spacer(minLength: 12)
        if !large { scanButton }
        blankButton
    }

    // MARK: Bisherige Gestaltung

    @ViewBuilder
    private func content(_ piece: Piece, _ size: CGSize) -> some View {
        header(piece, width: size.width)
        if !piece.sections.isEmpty {
            // Oben das ganze Stück mit dem ersten Takt je Abschnitt, darunter nur, was heute drankommt.
            SectionBand(piece: piece, selected: playsAll(piece) ? nil : focus(piece)?.id, thickness: 6) { focusID = $0.id }.padding(.top, 10)
        }
        let sub = line(piece)
        if !sub.isEmpty { Text(sub).stil(.subheadline, .regular, Stil.muted).lineLimit(large ? 2 : 1).padding(.top, piece.sections.isEmpty ? 0 : 8) }
        if let section = focus(piece) {
            let all = playsAll(piece)
            if all {
                TitleBlock(title: T("pult.done.title"), sub: T("pult.done.line"), style: .title2, subStyle: .body).padding(.top, 28)
            } else {
                sectionMenu(piece, section).padding(.top, large ? 24 : Stil.isSmall ? 18 : 28)
                number(piece, section).padding(.top, 4)
                // Hohes iPhone: Der Rat zu diesen Takten steht, wo sonst nur Leere über der Treppe wäre.
                if !large, size.height > 720, !section.tip.isEmpty {
                    Text(section.tip).stil(.subheadline, .regular, Stil.muted).lineLimit(3).padding(.top, 8)
                }
            }
            if !large {
                LadderStaff(ladder: piece.ladder(for: section), state: section.state, noteHeight: Stil.isSmall ? 46 : 58)
                    .frame(minHeight: 100, maxHeight: .infinity)
                    .padding(.top, 4)
                mainButton(piece, section).padding(.top, 14)
            } else if !all {
                // Flach, ohne Beschriftung: Start und Ziel stehen schon in Worten darüber.
                LadderStaff(ladder: piece.ladder(for: section), state: section.state, showsLabels: false).frame(height: 56).padding(.top, 12)
            }
        } else {
            Text(T("pult.line.empty")).stil(.body, .regular, Stil.muted).padding(.top, 20)
            Button(T("piece.sections.edit")) { nav.edit(piece) }.buttonStyle(.pult).padding(.top, 16)
            Spacer(minLength: 0)
        }
        below(piece).padding(.top, 8).padding(.bottom, large ? 0 : 6)
    }

    /// Was drankommt; antippen wählt einen anderen Abschnitt.
    @ViewBuilder
    private func sectionMenu(_ piece: Piece, _ section: PieceSection, style: Font.TextStyle = .title3, weight: Font.Weight = .medium) -> some View {
        // Einen fertigen Abschnitt gewählt, obwohl alles sauber ist: Hier geht es zurück zum ganzen Stück.
        if piece.sections.count > 1 || piece.isDone {
            Menu {
                if piece.isDone { Button(T("pult.playAll")) { focusID = nil } }
                ForEach(piece.sections) { other in
                    Button { focusID = other.id } label: {
                        if other.id == section.id { Label(other.title, systemImage: "checkmark") } else { Text(other.title) }
                    }
                }
            } label: {
                HStack(alignment: .lastTextBaseline, spacing: 6) {
                    SectionName(section.title, style: style, weight: weight)
                    Pfeil(art: .menu)
                }
                .contentShape(Rectangle().inset(by: -9))
            }
            .accessibilityHint(T("piece.sections"))
            .accessibilityIdentifier("sectionMenu")
        } else {
            SectionName(section.title, style: style, weight: weight)
        }
    }

    private func number(_ piece: Piece, _ section: PieceSection) -> some View {
        let size: CGFloat = large ? 88 : Stil.isSmall ? 76 : 96
        let bpm = section.state.currentBpm
        return Group {
            if large {
                VStack(alignment: .leading, spacing: 0) {
                    figure(bpm, size).frame(height: 84)
                    Text(T("metronome.unit")).stil(.subheadline, .regular, Stil.muted)
                    Text(T("ladder.target", piece.targetBpm)).stil(.subheadline, .regular, Stil.muted)
                }
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    figure(bpm, size)
                    Text(T("metronome.unit")).stil(.body, .regular, Stil.muted).lineLimit(1)
                }
                .frame(height: (size * 0.95).rounded())
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("a11y.bpm", bpm) + ", " + T("ladder.target", piece.targetBpm))
    }

    /// Drei Punkte nach links: Dann beginnt die Ziffer sichtbar an der Textkante.
    private func figure(_ value: Int, _ size: CGFloat) -> some View {
        Text(verbatim: "\(value)").font(Stil.figure(size)).tracking(-0.02 * size).foregroundStyle(Stil.ink).lineLimit(1).fixedSize().padding(.leading, -3)
    }

    /// Titel, bei mehreren Stücken ein Menü zum Wechseln. Rechts das Profil. Länger als zwei Zeilen: kleiner und gekürzt, der Pfeil
    /// steht dann fest daneben.
    private func header(_ piece: Piece, width: CGFloat) -> some View {
        let isLong = !large && TextFit.lines(piece.headline, 28, width: width - 48 - 36 - (store.pieces.count > 1 ? 24 : 0)) > 2
        return HStack(alignment: .top, spacing: 6) {
            if store.pieces.count > 1 {
                Menu {
                    ForEach(store.pieces) { other in
                        Button {
                            store.select(other.id)
                            focusID = nil
                        } label: {
                            if other.id == piece.id { Label(other.displayTitle, systemImage: "checkmark") } else { Text(other.displayTitle) }
                        }
                    }
                } label: { title(piece, isLong: isLong, hasMenu: true) }
                    .accessibilityHint(T("pult.switch"))
            } else {
                Button { nav.open(piece) } label: { title(piece, isLong: isLong, hasMenu: false) }.buttonStyle(.plain)
            }
            Spacer(minLength: 0)
            profileButton
        }
        .frame(minHeight: 44, alignment: .top)
    }

    /// „1 von 4 Abschnitten sauber · Beispiel“. Bei größter Schrift zählt der Platz; den Komponisten nennt „Stücke“ weiter.
    private func line(_ piece: Piece) -> String {
        let count = piece.sections.isEmpty ? "" : T("counts.clean", piece.count(.clean), piece.sections.count)
        return [count, large ? "" : piece.isExample ? T("pult.example") : piece.composer].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    private func title(_ piece: Piece, isLong: Bool, hasMenu: Bool) -> some View {
        HStack(alignment: isLong ? .firstTextBaseline : .lastTextBaseline, spacing: 6) {
            PultTitle(piece.headline, style: isLong ? .title2 : .title)
                .lineLimit(large ? 3 : 2)
                .multilineTextAlignment(.leading)
            if isLong { Spacer(minLength: 0) }
            if hasMenu { Pfeil(art: .menu) }
        }
        .padding(.top, isLong ? 8 : 5)
        .contentShape(Rectangle())
    }

    private var profileButton: some View {
        Button { nav.profile() } label: {
            Image(systemName: "person").font(.system(size: 20, weight: .regular)).foregroundStyle(Stil.ink)
                .frame(width: 44, height: 44, alignment: .trailing)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.leading, -20)
        .accessibilityLabel(T("tab.profile"))
        .accessibilityIdentifier("profile")
    }

    /// Direkt über der Menüleiste: heute geübt und der Auftritt.
    private func below(_ piece: Piece) -> some View {
        let minutes = DiaryMath.minutes(store.sessions, on: store.today)
        return VStack(spacing: 0) {
            Button { nav.show(.diary) } label: {
                PultRow {
                    Text(T("pult.minutes")).stil()
                } value: {
                    Text(minutes >= goal ? T("pult.minutes.done", minutes) : T("pult.minutes.value", minutes, goal)).stil(.body, .regular, Stil.muted)
                }
            }
            .buttonStyle(.plain)
            Hairline()
            Button {
                if piece.performanceDate == nil { showDate = true } else { nav.open(piece) }
            } label: {
                PultRow {
                    Text(T("pult.performance")).stil()
                } value: {
                    Text(performance(piece)).stil(.body, .regular, piece.performanceDate == nil ? Stil.accent : Stil.muted)
                }
            }
            .buttonStyle(.plain)
        }
        .multilineTextAlignment(.leading)
    }

    /// „3. Feb., in 41 Tagen“, kurz davor „heute“ und „morgen“.
    private func performance(_ piece: Piece) -> String {
        guard let date = piece.performanceDate else { return T("piece.performance.none") }
        let day = date.local(.dateTime.day().month(.abbreviated))
        let today = TextLanguage.calendar.startOfDay(for: store.today)
        if TextLanguage.calendar.startOfDay(for: date) < today { return T("pult.performance.past", day) }
        let left = PracticePlan.daysLeft(until: date, from: store.today)
        return left < 2 ? PracticePlan.dayText(left) : day + ", " + PracticePlan.dayText(left)
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                PultTitle(T("pult.empty.title")).padding(.top, 5)
                Spacer(minLength: 0)
                profileButton
            }
            Text(T("pult.empty.text")).stil(.body, .regular, Stil.muted)
            if !large {
                LadderSketch(noteHeight: 64, climbs: false).frame(minHeight: 140, maxHeight: .infinity).padding(.top, Stil.isSmall ? 28 : 54).padding(.bottom, Stil.isSmall ? 14 : 28)
            } else {
                Spacer(minLength: 24)
            }
            scanButton.padding(.top, 14)
            blankButton
        }
    }

    private var scanButton: some View {
        Button { nav.scan() } label: { if large { Text(T("scan.button")).lineLimit(2) } else { IconText(title: T("scan.button"), symbol: "camera") } }
            .buttonStyle(.pult)
            .pultLargeLabel()
            .accessibilityIdentifier("emptyScan")
    }

    private var blankButton: some View {
        Button(T("add.manual")) { nav.blank() }
            .buttonStyle(.pultLink)
            .pultLargeLabel()
            .accessibilityIdentifier("emptyBlank")
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
            .padding(.bottom, Stil.isSmall ? 4 : 12)
    }
}

extension PracticePlan {
    /// „heute“, „morgen“, „in 12 Tagen“.
    static func dayText(_ days: Int) -> String {
        switch days {
        case 0: return T("days.today")
        case 1: return T("days.tomorrow")
        default: return T("days.in", days)
        }
    }
}

/// Kopfzeile eines Stücks: „C-Dur · 4/4 · Ziel 120 · 32 Takte“.
enum PieceFacts {
    static func line(_ piece: Piece) -> String {
        var parts: [String] = []
        if !piece.key.isEmpty { parts.append(piece.key) }
        if !piece.timeSignature.isEmpty { parts.append(piece.timeSignature) }
        parts.append(T("ladder.target", piece.targetBpm))
        // Nur wenn das Tempo eine andere Note zählt, als die Taktart erwarten lässt.
        if let unit = piece.clickUnit, [.dottedQuarter, .dottedHalf].contains(unit) || Meter.clicks(piece.timeSignature, unit: unit) != Meter.beats(piece.timeSignature) {
            parts.append(unit.title)
        }
        if piece.totalBars > 0 { parts.append(T("piece.bars", piece.totalBars)) }
        return parts.map { $0.replacingOccurrences(of: " ", with: "\u{00A0}") }.joined(separator: " · ")
    }
}

/// Auftrittsdatum setzen oder entfernen.
struct PerformanceDateSheet: View {
    @Environment(PieceStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let pieceID: UUID
    @State private var date = TextLanguage.calendar.date(byAdding: .day, value: 14, to: CoreClock.now) ?? CoreClock.now

    var body: some View {
        PultSheet(action: T("common.save"), onClose: { dismiss() }, onAction: {
            store.setPerformance(date, for: pieceID)
            dismiss()
        }) {
            VStack(alignment: .leading, spacing: 12) {
                TitleBlock(title: T("date.sheet.title"), sub: T("date.sheet.text"), subStyle: .body)
                DatePicker(T("date.sheet.label"), selection: $date, in: TextLanguage.calendar.startOfDay(for: store.today)..., displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .tint(Stil.accentFill)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                if store.piece(pieceID)?.performanceDate != nil {
                    Button(T("date.sheet.remove")) {
                        store.setPerformance(nil, for: pieceID)
                        dismiss()
                    }
                    .buttonStyle(PultLinkStyle(color: Stil.muted))
                }
            }
        }
        .onAppear {
            if let existing = store.piece(pieceID)?.performanceDate, existing >= TextLanguage.calendar.startOfDay(for: store.today) { date = existing }
        }
    }
}
