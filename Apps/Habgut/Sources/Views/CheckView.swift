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
    @AppStorage(Household.areaKey) private var area: Double = 0
    @AppStorage(Household.insuredKey) private var insured: Double = 0

    @State private var insuredText = ""
    @State private var shared: SharedFile?
    @State private var showClaim = false
    @State private var importing = false
    @State private var message: String?

    private var check: InsuranceCheck {
        InsuranceCheck(totals: Totals(items: rooms.flatMap(\.items)), insuredSum: insured, livingArea: area)
    }

    var body: some View {
        NavigationStack {
            List {
                statusSection
                inputSection
                valuablesSection
                claimSection
                exportSection
            }
            .navigationTitle(T("tab.check"))
            .shareSheet($shared)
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
                insuredText = insured > 0 ? Amount.format(insured) : ""
                badges.evaluate("checked", when: insured > 0 && !check.totals.all.isZero)
            }
        }
    }

    private var statusSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 10) {
                Label(check.status.title, systemImage: check.status.symbol)
                    .font(theme.heading(.title3))
                    .foregroundStyle(statusColor)
                Text(T("check.listed", check.totals.all.text)).font(theme.font(.body, weight: .semibold))
                if insured > 0 {
                    Text(T("check.insured", Euro.euro(insured))).font(theme.font(.body))
                    ShareBar(value: check.coverage, tint: statusColor)
                    Text(T("check.coverage", "\(Int((check.coverage * 100).rounded()))"))
                        .font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                Text(check.status.detail).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if let payout = check.payout() {
                    Text(T("check.payout", Euro.euro(payout))).font(theme.font(.footnote))
                        .fixedSize(horizontal: false, vertical: true)
                }
                if check.status == .under || check.status == .borderline {
                    Text(T("check.suggest", Euro.euro(check.suggestedSum))).font(theme.font(.footnote, weight: .semibold))
                }
                Text(T("check.incomplete")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 6)
        } footer: {
            Text(T("source.warentest"))
        }
    }

    private var statusColor: Color {
        switch check.status {
        case .ok: return theme.accent
        case .borderline: return theme.accentSecondary
        case .under: return .red
        case .unknown: return .secondary
        }
    }

    private var inputSection: some View {
        Section {
            Stepper(value: $area, in: 0...500, step: 5) {
                KeyValueRow(T("check.area"), value: area > 0 ? "\(area.whole) m²" : T("plan.check.unknown"))
            }
            HStack {
                Text(T("check.insured.field"))
                Spacer()
                TextField(T("plan.check.unknown"), text: $insuredText)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 130)
                Text("€").foregroundStyle(.secondary)
            }
            .onChange(of: insuredText) { _, text in insured = Amount.parse(text) ?? 0 }
            if area > 0 {
                KeyValueRow(T("check.flat", area.whole), value: Euro.euro(check.flatRate))
                if check.belowFlatRate {
                    Text(T("check.flat.below")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        } header: {
            Text(T("check.inputs"))
        } footer: {
            Text(T("check.inputs.footer"))
        }
    }

    private var valuablesSection: some View {
        Section {
            KeyValueRow(T("check.valuables.listed"), value: check.totals.valuables.isZero ? "–" : check.totals.valuables.text, systemImage: "diamond.fill")
            if insured > 0 {
                KeyValueRow(T("check.valuables.limit"), value: Euro.euro(check.valuablesLimit))
                ShareBar(value: check.valuablesLimit > 0 ? check.totals.valuables.high / check.valuablesLimit : 0,
                         tint: check.valuablesOverLimit ? .red : theme.accent)
                    .padding(.vertical, 4)
                Text(check.valuablesOverLimit ? T("check.valuables.over") : T("check.valuables.ok"))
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
                share(Export.writePDF(kind: .inventory, sections: Export.sections(rooms: rooms), check: check))
            } label: {
                Label(T("export.pdf"), systemImage: "doc.richtext")
            }
            Button {
                share(Export.writeCSV(sections: Export.sections(rooms: rooms)))
            } label: {
                Label(T("export.csv"), systemImage: "tablecells")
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

    private func restore(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else { return }
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        do {
            let data = try Data(contentsOf: url)
            let file = try BackupFile.decode(data)
            let added = file.restore(into: context, existing: rooms)
            message = T("export.restored", "\(added)")
            if insured > 0 { insuredText = Amount.format(insured) }
        } catch BackupFile.Failure.newerVersion {
            message = T("export.restore.newer")
        } catch {
            message = T("export.restore.failed")
        }
    }
}
