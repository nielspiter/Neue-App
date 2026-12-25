import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import PhotoCore

/// Versicherung: wie viel der Summe schon erfasst ist, dann melden, teilen, sichern.
/// Alles wird auf dem iPhone gerechnet; ob die Summe reicht, sagt Habgut bewusst nicht.
struct CheckView: View {
    @Environment(\.modelContext) private var context
    @Environment(ClaimBook.self) private var claim
    @Query(sort: \Room.createdAt) private var rooms: [Room]
    @AppStorage(Household.insuredKey) private var insured: Double = 0
    @Binding var showClaim: Bool
    let onValuables: () -> Void

    @State private var editSum = false
    @State private var sumText = ""
    @State private var shared: SharedFile?
    @State private var previewed: SharedFile?
    @State private var showReport = false
    @State private var wantsPreview: URL?
    @State private var importing = false
    @State private var incoming: BackupFile?
    @State private var message: String?
    @State private var lastBackup = BackupFile.lastBackup

    private var check: SumComparison {
        SumComparison(totals: Totals(items: rooms.flatMap(\.items)), insuredSum: insured)
    }

    var body: some View {
        page
            .toolbar(.hidden, for: .navigationBar)
            .planPage()
            .shareSheet($shared) { url in
                // Als gesichert zählt nur die vollständige Datei, nicht ein PDF.
                if url.pathExtension == BackupFile.fileExtension {
                    BackupFile.noteSaved()
                    lastBackup = BackupFile.lastBackup
                }
            }
            .pdfPreview($previewed)
            .sheet(isPresented: $showReport, onDismiss: openPreview) {
                ReportSheet { options in
                    wantsPreview = Export.writePDF(kind: .inventory, sections: Export.sections(rooms: rooms, grouping: options.grouping),
                                                   check: check, options: options)
                    if wantsPreview == nil { message = T("export.failed") }
                }
            }
            .sheet(isPresented: $showClaim) { NavigationStack { ClaimView() } }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.data, .json]) { read($0) }
            .alert(T("check.insured.field"), isPresented: $editSum) {
                TextField("45.000", text: $sumText).keyboardType(.numberPad)
                Button(T("common.save")) { insured = Amount.parse(sumText) ?? 0 }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("check.insured.help"))
            }
            .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
                Button(T("common.ok"), role: .cancel) {}
            }
            .confirmationDialog(T("restore.title"), isPresented: Binding(get: { incoming != nil }, set: { if !$0 { incoming = nil } }),
                                titleVisibility: .visible, presenting: incoming) { file in
                Button(T("restore.new")) { apply(file, overwriting: false) }
                Button(T("restore.all"), role: .destructive) { apply(file, overwriting: true) }
            } message: { file in
                let change = file.preview(existing: rooms)
                Text(T("restore.message", "\(change.added)", "\(change.updated)", file.createdAt.longText))
            }
            .onAppear(perform: appear)
    }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                head
                Text(T("check.noverdict")).font(.footnote).foregroundStyle(Tone.mute).padding(.top, 12)
                rows.padding(.top, 24)
                PartTitle(T("backup.title")).padding(.top, 34)
                Text(T("backup.body")).font(.callout).foregroundStyle(Tone.mute).padding(.top, 6).padding(.bottom, 12)
                backup
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
    }

    /// Eine Zahl: was von der Versicherungssumme schon in der Liste steht.
    private var head: some View {
        let now = self.check
        return VStack(alignment: .leading, spacing: 14) {
            HeadNumber(above: now.totals.isApproximate ? T("check.head.about") : T("check.head"),
                       number: now.totals.all.isZero ? Euro.euro(0) : now.totals.all.headline(approximate: now.totals.isApproximate),
                       below: insured > 0 ? T("check.of", Euro.euro(insured)) : T("check.nosum"))
            if insured > 0 {
                ShareBar(value: now.coverage)
                if now.isAvailable {
                    Text(T("check.coverage", now.percentText)).font(.callout).foregroundStyle(Tone.ink)
                }
            }
            if let open = now.totals.openNote {
                Text(open).font(.callout).foregroundStyle(Tone.warn)
            }
        }
    }

    private var rows: some View {
        let valuables = check.totals.valuables
        return VStack(spacing: 0) {
            LineRow(title: T("check.insured.field"), value: insured > 0 ? Euro.euro(insured) : T("check.enter")) {
                sumText = insured > 0 ? Amount.grouped(insured) : ""
                editSum = true
            }
            .accessibilityIdentifier("check.sum")
            if !valuables.isZero {
                LineRow(title: T("check.valuables"), detail: valuablesDetail, value: valuables.compact(approximate: true), action: onValuables)
            }
            LineRow(title: claim.draft == nil ? T("claim.open") : T("home.claim"), detail: T("claim.open.d"), tint: Tone.hit) { showClaim = true }
                .accessibilityIdentifier("check.claim")
            LineRow(title: T("export.pdf"), detail: T("export.pdf.d")) { showReport = true }
                .accessibilityIdentifier("check.report")
            LineRow(title: T("export.csv"), symbol: "square.and.arrow.up") {
                share(Export.writeCSV(sections: Export.sections(rooms: rooms)))
            }
            LineRow(title: T("export.zip"), symbol: "square.and.arrow.up") {
                share(Export.writePhotoArchive(sections: Export.sections(rooms: rooms)))
            }
        }
    }

    private var valuablesDetail: String {
        insured > 0 ? T("check.valuables.share", "\(Int((check.valuablesShare * 100).rounded()))") : T("check.valuables.d")
    }

    private var backup: some View {
        VStack(alignment: .leading, spacing: 0) {
            LineRow(title: T("export.backup"), detail: lastBackup.map { T("export.last", $0.shortText) } ?? T("export.never"),
                    symbol: "square.and.arrow.up") { share(BackupFile.write(rooms: rooms)) }
                .accessibilityIdentifier("check.backup")
            LineRow(title: T("export.restore")) { importing = true }
            Rule()
            if let auto = AutoBackup.last {
                Text(T("export.auto", auto.shortText)).font(.footnote).foregroundStyle(Tone.mute).padding(.top, 12)
            }
        }
    }

    private func appear() {
        lastBackup = BackupFile.lastBackup
        // Nur für automatische Bildschirmfotos: `-openClaim YES` oder `-showReport YES`.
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

    private func share(_ url: URL?) {
        if let url { shared = SharedFile(url: url) } else { message = T("export.failed") }
    }

    private func read(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else { return }
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        do {
            let file = try BackupFile.decode(Data(contentsOf: url))
            // Nur nachfragen, wenn etwas auf dem iPhone überschrieben würde.
            if file.preview(existing: rooms).updated > 0 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { incoming = file }
            } else {
                apply(file, overwriting: false)
            }
        } catch BackupFile.Failure.newerVersion {
            message = T("export.restore.newer")
        } catch {
            message = T("export.restore.failed")
        }
    }

    private func apply(_ file: BackupFile, overwriting: Bool) {
        let done = file.restore(into: context, existing: rooms, overwriting: overwriting)
        if claim.draft == nil, let saved = file.claim { claim.set(saved) }
        ChangeLog.note()
        RoomSetup.refreshReminders(context)
        message = T("export.restored", "\(done.added)", "\(done.updated)")
    }
}

extension SumComparison {
    /// Anteil als Zahl; auch ein kleiner Anteil ist mehr als 0.
    var percentText: String {
        let percent = coverage * 100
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
                .listRowBackground(Tone.room)
            }
            .scrollContentBackground(.hidden)
            .background(Tone.page.ignoresSafeArea())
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
