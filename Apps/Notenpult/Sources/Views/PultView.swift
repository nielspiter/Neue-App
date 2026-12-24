import SwiftUI
import PhotoCore

/// Ziel einer Übe-Einheit.
struct PracticeTarget: Identifiable, Equatable {
    let id = UUID()
    let pieceID: UUID
    let sectionID: UUID?
}

/// Start: das heutige Stück auf dem Pult. Titel, das heutige Tempo groß, Band, Leiter, „Üben“.
struct PultView: View {
    @Environment(PieceStore.self) private var store
    @Environment(\.nav) private var nav
    @AppStorage(AppRecipe.minutesKey) private var goal = 20
    @State private var focusID: UUID?
    @State private var showDate = false
    @Environment(\.dynamicTypeSize) private var typeSize
    private var large: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(spacing: 0) {
            page
            // Bei sehr großer Schrift steht der Hauptknopf fest über der Menüleiste, sonst wäre er erst nach dem Rollen zu sehen.
            if large, let piece = store.todayPiece, let section = focus(piece) {
                practiceButton(piece, section).pultMargins().padding(.vertical, 8)
            }
        }
        .pultBackground()
        .sheet(isPresented: $showDate) {
            if let piece = store.todayPiece { PerformanceDateSheet(pieceID: piece.id) }
        }
    }

    private func practiceButton(_ piece: Piece, _ section: PieceSection) -> some View {
        Button { nav.practice(PracticeTarget(pieceID: piece.id, sectionID: section.id)) } label: { Text(Self.practiceTitle(section)) }
            .buttonStyle(.pult)
            .pultLargeLabel()
            .accessibilityIdentifier("practice")
    }

    /// „Takte 9–15 üben“: Der Knopf sagt, was gleich drankommt.
    static func practiceTitle(_ section: PieceSection) -> String {
        section.fromBar == section.toBar ? T("pult.practice.bar", section.fromBar) : T("pult.practice.bars", section.fromBar, section.toBar)
    }

    private var page: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let piece = store.todayPiece {
                        content(piece, height: geo.size.height)
                    } else {
                        header(nil)
                        empty
                    }
                }
                .pultMargins()
                .padding(.top, 8)
                .padding(.bottom, 28)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func focus(_ piece: Piece) -> PieceSection? {
        piece.section(focusID) ?? piece.nextSection ?? piece.sections.first
    }

    @ViewBuilder
    private func content(_ piece: Piece, height: CGFloat) -> some View {
        let section = focus(piece)
        header(piece)
        if let section {
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: "\(section.state.currentBpm)")
                    .font(large ? Stil.figure(fixed: 88) : Stil.figure(size: 96))
                    .foregroundStyle(Stil.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .padding(.vertical, -10)
                if piece.nextSection == nil && focusID == nil {
                    Text(T("pult.line.done")).font(Stil.text(.body)).foregroundStyle(Stil.muted)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    // Was drankommt, dann was die Zahl bedeutet und wohin es geht.
                    Text(section.title).font(Stil.text(.body)).foregroundStyle(Stil.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("metronome.unit") + " · " + T("ladder.target", piece.targetBpm)).font(Stil.text(.subheadline)).foregroundStyle(Stil.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 2)
                }
            }
            .padding(.top, 14)
            .accessibilityElement(children: .combine)
            SectionBand(piece: piece, selected: section.id) { focusID = $0.id }
                .padding(.top, 22)
            if !large {
                LadderStaff(ladder: piece.ladder(for: section), state: section.state, height: min(200, max(120, height * 0.27 - (height < 600 ? 20 : 0))))
                    .padding(.top, 6)
                practiceButton(piece, section).padding(.top, 14)
            }
        } else {
            Text(T("pult.line.empty")).font(Stil.text(.body)).foregroundStyle(Stil.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 20)
            Button(T("piece.sections.edit")) { nav.edit(piece) }.buttonStyle(.pult).padding(.top, 16)
        }
        below(piece).padding(.top, 18)
    }

    /// Titel in einer Zeile; bei mehreren Stücken ein Menü zum Wechseln. Rechts das Profil.
    private func header(_ piece: Piece?) -> some View {
        HStack(alignment: .center, spacing: 8) {
            if let piece {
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
                    } label: { title(piece, chevron: true) }
                        .accessibilityHint(T("pult.switch"))
                } else {
                    Button { nav.open(piece) } label: { title(piece, chevron: false) }.buttonStyle(.plain)
                }
            }
            Spacer(minLength: 8)
            Button { nav.profile() } label: {
                Image(systemName: "person").font(.system(size: 20, weight: .regular)).foregroundStyle(Stil.ink)
                    .frame(width: 44, height: 44, alignment: .trailing)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("tab.profile"))
            .accessibilityIdentifier("profile")
        }
    }

    private func title(_ piece: Piece, chevron: Bool) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            HStack(spacing: 6) {
                Text(piece.headline).font(Stil.title(.title3)).foregroundStyle(Stil.ink).lineLimit(large ? 3 : 2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                if chevron { Image(systemName: "chevron.down").font(.system(size: 12, weight: .semibold)).foregroundStyle(Stil.muted) }
            }
            if !large, piece.isExample || !piece.composer.isEmpty {
                Text(piece.isExample ? T("pult.example.line") : piece.composer).font(Stil.text(.footnote)).foregroundStyle(Stil.muted).lineLimit(1)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .contentShape(Rectangle())
    }

    /// Unter dem Knopf: heute geübt und der Auftritt.
    private func below(_ piece: Piece) -> some View {
        let minutes = DiaryMath.minutes(store.sessions, on: store.today)
        return VStack(spacing: 0) {
            Button { nav.show(.diary) } label: {
                PultRow {
                    Text(T("pult.minutes")).font(Stil.text(.body)).foregroundStyle(Stil.ink)
                } value: {
                    Text(minutes >= goal ? T("pult.minutes.done", minutes) : T("pult.minutes.value", minutes, goal))
                        .font(Stil.text(.body)).foregroundStyle(Stil.muted)
                }
            }
            .buttonStyle(.plain)
            Hairline()
            Button {
                if piece.performanceDate == nil { showDate = true } else { nav.open(piece) }
            } label: {
                PultRow {
                    Text(T("pult.performance")).font(Stil.text(.body)).foregroundStyle(Stil.ink)
                } value: {
                    Text(performance(piece)).font(Stil.text(.body)).foregroundStyle(piece.performanceDate == nil ? Stil.accent : Stil.muted)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private func performance(_ piece: Piece) -> String {
        guard let date = piece.performanceDate else { return T("piece.performance.none") }
        let today = Calendar.current.startOfDay(for: store.today)
        if Calendar.current.startOfDay(for: date) < today { return T("pult.performance.past", date.local(.dateTime.day().month(.wide))) }
        return PracticePlan.dayText(PracticePlan.daysLeft(until: date, from: store.today))
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 14) {
            LadderSketch(height: 210)
            PultTitle(T("pult.empty.title"))
            Text(T("pult.empty.text")).font(Stil.text(.body)).foregroundStyle(Stil.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("pieces.add")) { nav.add() }.buttonStyle(.pult).padding(.top, 10)
        }
        .padding(.top, 10)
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

/// Kopfzeile eines Stücks: „C-Dur · 4/4 · Ziel 120 · 38 Takte“.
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
        return parts.joined(separator: " · ")
    }
}

/// Auftrittsdatum setzen oder entfernen.
struct PerformanceDateSheet: View {
    @Environment(PieceStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let pieceID: UUID
    @State private var date = Calendar.current.date(byAdding: .day, value: 14, to: CoreClock.now) ?? CoreClock.now

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SheetHead(action: T("common.save"), onClose: { dismiss() }) {
                store.setPerformance(date, for: pieceID)
                dismiss()
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    PultTitle(T("date.sheet.title"), style: .title2)
                    Text(T("date.sheet.text")).font(Stil.text(.subheadline)).foregroundStyle(Stil.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    DatePicker(T("date.sheet.label"), selection: $date, in: Calendar.current.startOfDay(for: store.today)..., displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .tint(Stil.accentFill)
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    if store.piece(pieceID)?.performanceDate != nil {
                        Button(T("date.sheet.remove")) {
                            store.setPerformance(nil, for: pieceID)
                            dismiss()
                        }
                        .buttonStyle(.pultLink)
                    }
                }
                .pultMargins()
                .padding(.bottom, 20)
            }
        }
        .pultBackground()
        .presentationDetents([.large])
        .onAppear {
            if let existing = store.piece(pieceID)?.performanceDate, existing >= Calendar.current.startOfDay(for: store.today) { date = existing }
        }
    }
}
