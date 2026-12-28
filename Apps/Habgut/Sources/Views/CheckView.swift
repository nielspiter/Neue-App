import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import PhotoCore

/// Versicherung: die Liste neben der Versicherungssumme, dann Offenes, Schaden und Wertsachen. Hauptknopf ist die Liste als PDF.
/// Sicherung, Tabelle und Fotos liegen eine Ebene tiefer (`FilesView`).
/// Alles wird auf dem iPhone gerechnet; ob die Summe reicht, sagt Habgut bewusst nicht.
struct CheckView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(ClaimBook.self) private var claim
    @Query(sort: \Room.createdAt) private var rooms: [Room]
    @AppStorage(Household.insuredKey) private var insured: Double = 0
    @Binding var showClaim: Bool
    let onCheckList: () -> Void
    let onValuables: () -> Void

    @State private var editSum = false
    @State private var sumText = ""
    @State private var previewed: SharedFile?
    @State private var showReport = false
    @State private var wantsPreview: URL?
    @State private var showFiles = false
    @State private var filesShown = false
    @State private var message: String?
    @State private var lastBackup = BackupFile.lastBackup

    private var check: SumComparison {
        SumComparison(totals: Totals(items: rooms.flatMap(\.items)), insuredSum: insured)
    }

    var body: some View {
        page
            .toolbar(.hidden, for: .navigationBar)
            .planPage()
            .navigationDestination(isPresented: $showFiles) { FilesView() }
            .pdfPreview($previewed)
            .sheet(isPresented: $showReport, onDismiss: openPreview) {
                ReportSheet { options in
                    wantsPreview = Export.writePDF(kind: .inventory, sections: Export.sections(rooms: rooms, grouping: options.grouping),
                                                   check: check, options: options)
                    if wantsPreview == nil { message = T("export.failed") }
                }
            }
            .sheet(isPresented: $showClaim) { NavigationStack { ClaimView() } }
            .alert(T("check.insured.field"), isPresented: $editSum) {
                TextField("45.000", text: $sumText).keyboardType(.numberPad)
                Button(T("common.save")) {
                    insured = Amount.parse(sumText) ?? 0
                    // Die Summe gehört zur Sicherung.
                    ChangeLog.note()
                }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("check.insured.help"))
            }
            .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
                Button(T("common.ok"), role: .cancel) {}
            }
            .onAppear(perform: appear)
    }

    private var big: Bool { typeSize.isAccessibilitySize }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                head
                if big { reportButton.padding(.top, 20) }
                rows.padding(.top, big ? 24 : 12)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, PageGrid.side)
            .padding(.top, PageGrid.top)
            .padding(.bottom, 24)
        }
        .bottomAction(isShown: !big) { reportButton }
    }

    private var reportButton: some View {
        Button { showReport = true } label: { ActionLabel(text: T("check.report"), symbol: "square.and.arrow.up") }
            .buttonStyle(MainButton())
            // Eine leere Liste ergäbe ein leeres PDF.
            .disabled(rooms.allSatisfy { $0.items.isEmpty })
            .accessibilityIdentifier("check.report")
    }

    /// Die Liste als Spanne neben der Versicherungssumme, ohne Urteil.
    private var head: some View {
        let now = self.check
        return VStack(alignment: .leading, spacing: 0) {
            HeadNumber(above: now.totals.isApproximate ? T("check.head.about") : T("check.head"),
                       number: now.totals.all.isZero ? Euro.euro(0) : now.totals.headline)
            if insured > 0 {
                ShareBar(low: now.share(now.totals.all.low), high: now.coverage).padding(.top, big ? 20 : 14)
                scale(now)
            }
            HStack(alignment: .center, spacing: 14) {
                Text(T("check.noverdict")).font(.subheadline).foregroundStyle(Tone.mute)
                    .frame(maxWidth: .infinity, alignment: .leading)
                // Worum es bei der Zahl geht: die eigene Wohnung. Bei sehr großer Schrift braucht der Satz die ganze Breite.
                if !big, !rooms.isEmpty { SmallPlan(rooms: rooms.map { PlanRoom(room: $0) }) }
            }
            .padding(.top, big ? 14 : 10)
        }
    }

    private func scale(_ now: SumComparison) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .top, spacing: 8))
        return layout {
            legend(now).padding(.top, big ? 6 : 12)
            if !big { Spacer(minLength: 0) }
            Button(action: enterSum) {
                Text(T("check.insured", Euro.euro(insured))).fontWeight(.semibold).foregroundStyle(Tone.line)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressDim())
            .accessibilityHint(T("check.insured.field"))
            .accessibilityIdentifier("check.sum")
        }
        .font(.subheadline).foregroundStyle(Tone.mute)
    }

    /// Was die zwei Farben im Balken heißen.
    @ViewBuilder private func legend(_ now: SumComparison) -> some View {
        if now.totals.isApproximate {
            VStack(alignment: .leading, spacing: 4) {
                legendLine(Tone.line, T("check.low", now.lowPercentText))
                legendLine(ShareBar.upper, T("check.high", now.percentText))
            }
        } else {
            legendLine(Tone.line, T("check.share", now.percentText))
        }
    }

    private func legendLine(_ color: Color, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Circle().fill(color).frame(width: 10, height: 10).accessibilityHidden(true)
            Text(text)
        }
    }

    private func enterSum() {
        sumText = insured > 0 ? Amount.grouped(insured) : ""
        editSum = true
    }

    private var rows: some View {
        let totals = check.totals
        return VStack(spacing: 0) {
            if insured <= 0 {
                LineRow(title: T("check.insured.field"), value: T("check.enter"), action: enterSum)
                    .accessibilityIdentifier("check.sum")
            }
            if totals.checkCount > 0 {
                LineRow(title: T("home.check", totals.checkCount), action: onCheckList)
                    .accessibilityIdentifier("check.open")
            }
            LineRow(title: claim.draft == nil ? T("claim.open") : T("home.claim"), detail: claim.draft == nil ? T("claim.open.d") : T("home.claim.d"),
                    tint: Tone.hit) { showClaim = true }
                .accessibilityIdentifier("check.claim")
            if !totals.valuables.isZero {
                LineRow(title: T("check.valuables"), detail: T("check.valuables.d"), value: totals.valuables.compact(approximate: false), action: onValuables)
            }
            LineRow(title: T("files.title"), detail: lastBackup.map { T("export.last", $0.shortText) } ?? T("export.never")) { showFiles = true }
                .accessibilityIdentifier("check.files")
            Rule()
        }
    }

    private func appear() {
        lastBackup = BackupFile.lastBackup
        // Nur für automatische Bildschirmfotos: `-openClaim YES`, `-openFiles YES` oder `-showReport YES`.
        if UserDefaults.standard.bool(forKey: "openFiles"), !filesShown {
            filesShown = true
            showFiles = true
        }
        if UserDefaults.standard.bool(forKey: "openClaim") { showClaim = true }
        if UserDefaults.standard.bool(forKey: "showReport"), previewed == nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                let sections = Export.sections(rooms: rooms, grouping: .room)
                if let url = Export.writePDF(kind: .inventory, sections: sections, check: check) { previewed = SharedFile(url: url) }
            }
        }
    }

    /// Erst das Blatt schließen, dann ansehen und teilen.
    private func openPreview() {
        guard let url = wantsPreview else { return }
        wantsPreview = nil
        previewed = SharedFile(url: url)
    }
}

/// Sicherung und Ausgaben: die vollständige Datei, Tabelle, Fotos und das Zurückholen.
struct FilesView: View {
    @Environment(\.modelContext) private var context
    @Environment(ClaimBook.self) private var claim
    @Query(sort: \Room.createdAt) private var rooms: [Room]
    @State private var shared: SharedFile?
    @State private var importing = false
    @State private var incoming: BackupFile?
    @State private var message: String?
    @State private var lastBackup = BackupFile.lastBackup

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(T("files.title"))
                Text(T("backup.body")).font(.body).foregroundStyle(Tone.mute).padding(.top, 8)
                rows.padding(.top, 20)
                if let auto = AutoBackup.last {
                    Text(T("export.auto", auto.shortText)).font(.footnote).foregroundStyle(Tone.mute).padding(.top, 14)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, PageGrid.side)
            .padding(.bottom, 24)
        }
        .background(Tone.page.ignoresSafeArea())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .shareSheet($shared) { url in
            // Als gesichert zählt nur die vollständige Datei, nicht Tabelle oder Fotos.
            if url.pathExtension == BackupFile.fileExtension {
                BackupFile.noteSaved()
                lastBackup = BackupFile.lastBackup
            }
        }
        .onAppear {
            // Nur für automatische Bildschirmfotos: `-shotRestore YES` zeigt die Rückfrage mit einer etwas älteren Sicherung.
            guard UserDefaults.standard.bool(forKey: "shotRestore") else { return }
            var file = BackupFile.make(rooms: rooms, livingArea: 0, insuredSum: 0)
            for index in file.rooms.indices {
                if file.rooms[index].photos != nil { file.rooms[index].photos = [Data([1])] }
                if !file.rooms[index].items.isEmpty { file.rooms[index].items[0].note = "–" }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { incoming = file }
        }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.data, .json]) { read($0) }
        .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button(T("common.ok"), role: .cancel) {}
        }
        .confirmationDialog(T("restore.title"), isPresented: Binding(get: { incoming != nil }, set: { if !$0 { incoming = nil } }),
                            titleVisibility: .visible, presenting: incoming) { file in
            Button(T("restore.new")) { apply(file, overwriting: false) }
            Button(T("restore.all"), role: .destructive) { apply(file, overwriting: true) }
        } message: { file in
            Text(file.question(existing: rooms))
        }
    }

    private var rows: some View {
        VStack(spacing: 0) {
            LineRow(title: T("export.backup"), detail: lastBackup.map { T("export.last", $0.shortText) } ?? T("export.never"),
                    symbol: "square.and.arrow.up") { share(BackupFile.write(rooms: rooms)) }
                .accessibilityIdentifier("check.backup")
            LineRow(title: T("export.restore")) { importing = true }
            LineRow(title: T("export.csv"), symbol: "square.and.arrow.up") {
                share(Export.writeCSV(sections: Export.sections(rooms: rooms)))
            }
            LineRow(title: T("export.zip"), symbol: "square.and.arrow.up") {
                share(Export.writePhotoArchive(sections: Export.sections(rooms: rooms)))
            }
            Rule()
        }
    }

    private func share(_ url: URL?) {
        if let url { shared = SharedFile(url: url) } else { message = T("export.failed") }
    }

    private func read(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else { return }
        do {
            let file = try BackupFile.open(url)
            // Nur nachfragen, wenn etwas auf dem iPhone überschrieben würde.
            let change = file.preview(existing: rooms)
            if change.updated > 0 || change.other {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { incoming = file }
            } else {
                apply(file, overwriting: false)
            }
        } catch {
            message = BackupFile.message(for: error)
        }
    }

    private func apply(_ file: BackupFile, overwriting: Bool) {
        let done = file.restore(into: context, existing: rooms, overwriting: overwriting)
        guard done.saved else {
            message = T("restore.unsaved")
            return
        }
        if overwriting || claim.draft == nil, let saved = file.claim { claim.set(saved) }
        ChangeLog.note()
        RoomSetup.refreshReminders(context)
        message = T("export.restored", "\(done.added)", "\(done.updated)")
    }
}

extension SumComparison {
    /// Anteil als Zahl; auch ein kleiner Anteil ist mehr als 0.
    var percentText: String { Self.percent(coverage) }
    /// Dasselbe für die untere Grenze.
    var lowPercentText: String { Self.percent(share(totals.all.low)) }

    private static func percent(_ share: Double) -> String {
        let percent = share * 100
        return percent > 0 && percent < 1 ? "1" : "\(Int(percent.rounded()))"
    }
}

/// Wie die Liste aussehen soll, bevor das PDF entsteht.
struct ReportSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var options = Export.Options()
    let onCreate: (Export.Options) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    Picker(T("report.group"), selection: $options.grouping) {
                        ForEach(Export.Options.Grouping.allCases) { Text($0.title).tag($0) }
                    }
                    Toggle(T("report.large"), isOn: $options.largePhotos)
                    Toggle(T("report.all"), isOn: $options.allPhotos)
                    Toggle(T("report.receipts"), isOn: $options.receipts)
                }
                .formRow()
            }
            .flushForm()
            .bottomAction {
                Button(T("report.create")) {
                    onCreate(options)
                    dismiss()
                }
                .buttonStyle(MainButton())
                .accessibilityIdentifier("report.create")
            }
            .navigationTitle(T("export.pdf"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
        .tint(Tone.line)
        .presentationDetents([.medium, .large])
    }
}
