import SwiftUI
import PhotoCore

/// Die gelesene Zutatenliste, Zeile für Zeile. Eigene Treffer liegen randlos auf der Beeren-Fläche, mit dem Grund darunter.
/// So lässt sich jede Zeile mit der Packung vergleichen und falsch Gelesenes berichtigen.
struct IngredientsPage: View {
    let analysis: AllergenAnalysis
    let profile: AllergyProfile
    let photos: [UIImage]
    let changes: [RecipeChange]?
    let since: String
    let verdict: Verdict
    let onCorrect: (() -> Void)?

    var body: some View {
        let notes = IngredientNote.list(analysis, profile: profile)
        Page {
            VStack(alignment: .leading, spacing: 4) {
                Big(T("list.title"), 34).accessibilityAddTraits(.isHeader)
                Text(status).font(.subheadline).foregroundStyle(Palette.soft).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, sideMargin)
            .padding(.top, 8)
            .padding(.bottom, 16)
            ForEach(notes) { note in row(note) }
            if analysis.listReadable != .full && analysis.kind == .label {
                MissingLines().padding(.horizontal, sideMargin).padding(.vertical, 12)
            }
            traces
            VStack(alignment: .leading, spacing: 16) {
                Text(T("report.matching", AllergenTable.stand)).font(.footnote).foregroundStyle(Palette.soft)
                if let onCorrect { Button(T("report.correct"), action: onCorrect).buttonStyle(.textLink) }
                ForEach(verdict.hits.filter { !$0.fromText }) { hit in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(hit.short + "?").font(.body.weight(.semibold))
                        Text(hit.reason).font(.subheadline)
                    }
                }
                HairLine()
                ReportNotes(analysis: analysis, profile: profile, verdict: verdict, changes: changes, since: since, photos: photos)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, sideMargin)
            .padding(.top, 20)
        }
        .pageBar(onBerry: false)
    }

    private var status: String {
        let count = analysis.ingredients.count
        switch analysis.listReadable {
        case .full: return count == 1 ? T("report.read.full.one") : T("report.read.full", count)
        case .partial: return T("report.read.partial")
        case .none: return T("report.read.none")
        }
    }

    private func row(_ note: IngredientNote) -> some View {
        let mine = !note.own.isEmpty
        let details = note.own + note.possible + (note.others.isEmpty ? [] : [note.others.joined(separator: ", ")])
        return VStack(alignment: .leading, spacing: 2) {
            Text(note.ingredient.text).font(.body.weight(mine || !note.possible.isEmpty ? .semibold : .regular))
            if let translation = note.ingredient.shownTranslation { Text(translation).font(.subheadline) }
            if !details.isEmpty {
                Text(details.joined(separator: ". "))
                    .font(.subheadline)
                    .foregroundStyle(mine ? Color.white : (note.possible.isEmpty ? Palette.soft : Palette.ink))
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(mine ? Color.white : Palette.ink)
        .padding(.horizontal, sideMargin)
        .padding(.vertical, mine ? 12 : 9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(mine ? Palette.berry : Color.clear)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var traces: some View {
        let original = analysis.tracesOriginal.isEmpty ? analysis.tracesStatement : analysis.tracesOriginal
        if !original.isEmpty {
            VStack(alignment: .leading, spacing: 2) {
                Text(original).font(.body.weight(verdict.traces.isEmpty ? .regular : .semibold)).keepsCrumbsAway()
                if Matching.key(original) != Matching.key(analysis.tracesStatement), !analysis.tracesStatement.isEmpty {
                    Text(analysis.tracesStatement).font(.subheadline).keepsCrumbsAway()
                }
                if !verdict.traces.isEmpty {
                    Text(T("list.belongs", verdict.traces.map(\.short).joined(separator: ", ")))
                        .font(.subheadline)
                        .foregroundStyle(Palette.soft)
                        .keepsCrumbsAway()
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, sideMargin)
            .padding(.top, 28)
            .padding(.bottom, 12)
            .crumbsBehind(Crumbs.Recipe(fall: 70, seed: 21, cell: 9, keep: 1.6, drop: 8, loose: 0.35), shown: !verdict.traces.isEmpty)
        }
    }
}
