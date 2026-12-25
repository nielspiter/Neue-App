import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import PhotoCore

/// Versicherung: Abgleich mit der Summe, Wertsachen-Grenze, Export, Sicherung und Schadensfall.
/// Alles wird auf dem Gerät gerechnet; die Faustwerte stehen mit Quelle dabei.
struct CheckView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Room.createdAt) private var rooms: [Room]
        @AppStorage(Household.insuredKey) private var insured: Double = 0

    @State private var insuredText = ""
    @State private var shared: SharedFile?
    @State private var showClaim = false
    @State private var importing = false
    @State private var showReport = false
    @State private var report = Export.Options()
    @State private var message: String?
    @State private var previewed: SharedFile?

    private var check: SumComparison {
        SumComparison(totals: Totals(items: rooms.flatMap(\.items)), insuredSum: insured)
    }

    var body: some View {
        NavigationStack {
            List {
                compareSection
                claimSection
                exportSection
                valuablesSection
            }
            .contentMargins(.bottom, 24, for: .scrollContent)
            // Hier wird nichts fotografiert: kein schwebender Knopf über Export und Sicherung.
            .hidesShellScanButton()
            .navigationTitle(T("tab.check"))
            .shareSheet($shared)
            .pdfPreview($previewed)
            .sheet(isPresented: $showReport) {
                NavigationStack {
                    Form {
                        Picker(T("report.group"), selection: $report.grouping) {
                            ForEach(Export.Options.Grouping.allCases) { Text($0.title).tag($0) }
                        }
                        .pickerStyle(.inline)
                        Section {
                            Toggle(T("report.large"), isOn: $report.largePhotos)
                            Toggle(T("report.all"), isOn: $report.allPhotos)
                            Toggle(T("report.receipts"), isOn: $report.receipts)
                        }
                    }
                    .navigationTitle(T("report.title"))
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button(T("common.cancel")) { showReport = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button(T("report.create")) {
                                showReport = false
                                let url = Export.writePDF(kind: .inventory, sections: Export.sections(rooms: rooms, grouping: report.grouping),
                                                          check: check, options: report)
                                // Erst das Blatt schließen, dann ansehen und teilen.
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { preview(url) }
                            }
                        }
                    }
                }
                .presentationDetents([.medium, .large])
            }
            .sheet(isPresented: $showClaim) {
                NavigationStack { ClaimView() }
            }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.data, .json]) { result in
                restore(result)
            }
            .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
                Button(T("common.ok"), role: .cancel) {}
            }
            .onAppear {
                insuredText = insured > 0 ? Amount.grouped(insured) : ""
                badges.evaluate("checked", when: insured > 0 && !check.totals.all.isZero)
                // Nur für automatische Bildschirmfotos: `-openClaim YES` oder `-showReport YES`.
                if UserDefaults.standard.bool(forKey: "openClaim") { showClaim = true }
                if UserDefaults.standard.bool(forKey: "showReport") {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        preview(Export.writePDF(kind: .inventory, sections: Export.sections(rooms: rooms, grouping: .room), check: check))
                    }
                }
            }
        }
    }

    /// Liste und Versicherungssumme nebeneinander, ohne Urteil: ob die Summe reicht, entscheidet der Vertrag.
    private var compareSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 10) {
                KeyValueRow(T("check.listed"), value: check.totals.allText, systemImage: "list.bullet.rectangle")
                if let open = check.totals.openNote {
                    Text(open).font(theme.font(.footnote)).foregroundStyle(.orange)
                }
                HStack {
                    Label(T("check.insured.field"), systemImage: "shield.lefthalf.filled")
                    Spacer()
                    TextField(T("plan.check.unknown"), text: $insuredText)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 130)
                    Text("€").foregroundStyle(.secondary)
                }
                .onChange(of: insuredText) { _, text in insured = Amount.parse(text) ?? 0 }
                if check.isAvailable {
                    ShareBar(value: check.coverage, tint: theme.accent)
                    Text(T("check.coverage", "\(Int((check.coverage * 100).rounded()))"))
                        .font(theme.font(.footnote, weight: .semibold))
                }
                Text(T("check.noverdict")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 6)
        } header: {
            Text(T("check.compare"))
        } footer: {
            Text(T("check.inputs.footer"))
        }
    }

    private var valuablesSection: some View {
        Section {
            KeyValueRow(T("check.valuables.listed"), value: check.totals.valuables.isZero ? "–" : check.totals.valuables.text, systemImage: "diamond.fill")
            if check.totals.valuableHints > 0 {
                Text(T("check.valuables.hints", "\(check.totals.valuableHints)"))
                    .font(theme.font(.footnote)).foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if insured > 0, !check.totals.valuables.isZero {
                Text(T("check.valuables.share", "\(Int((check.valuablesShare * 100).rounded()))"))
                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } header: {
            Text(T("check.valuables"))
        } footer: {
            Text(T("check.valuables.footer"))
        }
    }

    private var claimSection: some View {
        Section {
            Button { showClaim = true } label: {
                Label(T("claim.open"), systemImage: "exclamationmark.triangle.fill")
                    .font(theme.font(.body, weight: .semibold))
            }
        } footer: {
            Text(T("claim.open.footer"))
        }
    }

    private var exportSection: some View {
        Section {
            Button {
                showReport = true
            } label: {
                Label(T("export.pdf"), systemImage: "doc.richtext")
            }
            Button {
                share(Export.writeCSV(sections: Export.sections(rooms: rooms)))
            } label: {
                Label(T("export.csv"), systemImage: "tablecells")
            }
            Button {
                share(Export.writePhotoArchive(sections: Export.sections(rooms: rooms)))
            } label: {
                Label(T("export.zip"), systemImage: "photo.on.rectangle.angled")
            }
            Button {
                share(BackupFile.write(rooms: rooms))
            } label: {
                Label(T("export.backup"), systemImage: "externaldrive.fill.badge.checkmark")
            }
            Button { importing = true } label: {
                Label(T("export.restore"), systemImage: "arrow.down.doc")
            }
            if let last = BackupFile.lastBackup {
                Text(T("export.last", last.formatted(date: .abbreviated, time: .omitted)))
                    .font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            if let auto = AutoBackup.last {
                Text(T("export.auto", auto.formatted(date: .abbreviated, time: .shortened)))
                    .font(theme.font(.caption)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } header: {
            Text(T("export.title"))
        } footer: {
            Text(T("export.footer"))
        }
    }

    private func share(_ url: URL?) {
        guard let url else {
            message = T("export.failed")
            return
        }
        shared = SharedFile(url: url)
        badges.evaluate("exported", when: true)
    }

    private func preview(_ url: URL?) {
        guard let url else {
            message = T("export.failed")
            return
        }
        previewed = SharedFile(url: url)
        badges.evaluate("exported", when: true)
    }

    private func restore(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else { return }
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        do {
            let data = try Data(contentsOf: url)
            let file = try BackupFile.decode(data)
            let added = file.restore(into: context, existing: rooms)
            message = T("export.restored", "\(added.added)", "\(added.updated)")
            if insured > 0 { insuredText = Amount.grouped(insured) }
        } catch BackupFile.Failure.newerVersion {
            message = T("export.restore.newer")
        } catch {
            message = T("export.restore.failed")
        }
    }
}
