import SwiftUI
import UIKit
import PhotoCore

/// „Betrugs-Check“: Bildschirmfoto, Foto oder eingefügter Text einer Nachricht → Stempel mit Gründen und Schritten.
struct ScamView: View {
    @Environment(CoreServices.self) private var core
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @AppStorage(Prefs.scamDraft) private var draft = ""
    @State private var images: [UIImage] = []
    @FocusState private var typing: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Look.gap) {
                Text(T("scam.intro"))
                    .font(Look.lead)
                    .foregroundStyle(Look.ink)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: Look.tight) {
                    Text(T("scam.photo"))
                        .font(Look.sectionTitle)
                        .foregroundStyle(Look.ink)
                    Text(T("scam.photo.sub"))
                        .font(Look.small)
                        .foregroundStyle(Look.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    PhotoInput(images: $images, cameraTitle: T("photo.camera"), libraryTitle: T("scam.screenshot"))
                }

                VStack(alignment: .leading, spacing: Look.tight) {
                    Text(T("scam.text"))
                        .font(Look.sectionTitle)
                        .foregroundStyle(Look.ink)
                    TextField(T("scam.text.placeholder"), text: $draft, axis: .vertical)
                        .font(Look.lead)
                        .foregroundStyle(Look.ink)
                        .lineLimit(3...10)
                        .focused($typing)
                        .padding(12)
                        .background(Look.field, in: RoundedRectangle(cornerRadius: Look.radius))
                        .overlay(RoundedRectangle(cornerRadius: Look.radius).stroke(Look.rule, lineWidth: Look.border))
                    // Einfügen ohne Rückfrage des Systems: Apples Einfügen-Knopf.
                    PasteButton(payloadType: String.self) { strings in
                        if let text = strings.first { draft = text }
                    }
                    .labelStyle(.titleOnly)
                    .frame(minHeight: 50)
                }

                Button(T("scam.check")) { check() }
                    .buttonStyle(.word)
                    .disabled(asker.isWorking || (draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && images.isEmpty))

                if asker.isWorking { WorkingLine() }
                if let message = asker.errorMessage { NoticeLine(text: message) }

                Text(T("scam.never"))
                    .font(Look.bodyStrong)
                    .foregroundStyle(Look.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .boxed()

                recentChecks
            }
            .padding(.horizontal, Look.gutter)
            .padding(.bottom, Look.gap * 2)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    @ViewBuilder
    private var recentChecks: some View {
        let recent = Array(store.notes.filter { $0.mode == .scam }.prefix(3))
        if !recent.isEmpty {
            VStack(alignment: .leading, spacing: Look.tight) {
                Text(T("scam.recent"))
                    .font(Look.sectionTitle)
                    .foregroundStyle(Look.ink)
                ForEach(recent) { zettel in
                    NoteRow(zettel: zettel) { asker.path = [.note(zettel.id)] }
                }
            }
            .padding(.top, Look.gap)
        }
    }

    private func check() {
        typing = false
        let request = AskRequest(mode: .scam, text: draft, images: PhotoInput.jpegs(images))
        asker.ask(request, core: core, store: store) {
            draft = ""
            images = []
        }
    }
}

/// Stempel „Vorsicht / Unklar / Wohl harmlos“: dicker Rahmen, leicht schräg, Wort statt Ring oder Ampel-Symbol.
struct VerdictStamp: View {
    let verdict: ScamVerdict

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(Self.title(verdict))
                .font(Look.stamp)
                .textCase(.uppercase)
            Text(Self.subtitle(verdict))
                .font(Look.bodyStrong)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Self.color(verdict))
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .overlay(RoundedRectangle(cornerRadius: Look.radius).stroke(Self.color(verdict), lineWidth: Look.border * 2))
        .rotationEffect(.degrees(Look.stampTilt))
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }

    static func title(_ verdict: ScamVerdict) -> String {
        switch verdict {
        case .caution: return T("stamp.caution")
        case .likelyHarmless: return T("stamp.harmless")
        case .unclear, .none: return T("stamp.unclear")
        }
    }

    static func subtitle(_ verdict: ScamVerdict) -> String {
        switch verdict {
        case .caution: return T("stamp.caution.sub")
        case .likelyHarmless: return T("stamp.harmless.sub")
        case .unclear, .none: return T("stamp.unclear.sub")
        }
    }

    static func color(_ verdict: ScamVerdict) -> Color {
        switch verdict {
        case .caution: return Look.caution
        case .likelyHarmless: return Look.harmless
        case .unclear, .none: return Look.unclear
        }
    }
}
