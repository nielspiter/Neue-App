import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`) für zwei Sackgassen: „Keine Zutatenliste erkannt“ und „nicht im Lexikon“.

/// Höchstens drei nummerierte Schritte.
struct ZKSteps: View {
    let items: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text("\(index + 1)").font(ZKStyle.text(14, weight: .semibold))
                        .frame(minWidth: ZKStyle.scaled(24), minHeight: ZKStyle.scaled(24))
                        .background(ZKStyle.soft, in: Circle())
                    Text(item).font(ZKStyle.text(17))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .foregroundStyle(ZKStyle.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Das Foto zeigt keine Zutatenliste: eigenes Foto klein, darunter groß, wie eine Liste aussieht, dann was zu tun ist.
struct NoIngredientListView: View {
    let image: UIImage
    /// Hinweis der Auswertung zum Foto; leer = keiner.
    let tip: String
    /// Es sollte der Rest einer angefangenen Prüfung sein.
    let isRest: Bool
    let onRetake: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    private var big: Bool { typeSize.isAccessibilitySize }

    /// Beim Rest wäre „die ganze Liste“ falsch.
    static func steps(isRest: Bool) -> [String] {
        isRest ? [T("none.rest"), T("scan.tip.2")] : [T("none.turn"), T("scan.tip.1"), T("scan.tip.2")]
    }

    var body: some View {
        GeometryReader { geo in
            page(isSmall: geo.size.height < 620)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { if !big { footer.padding(.horizontal, ZKStyle.margin).padding(.vertical, 8).background(ZKStyle.page) } }
    }

    private func page(isSmall: Bool) -> some View {
        WholeBlocksScroll {
            title.padding(.horizontal, ZKStyle.margin).padding(.top, 6)
            ownPhoto.padding(.horizontal, ZKStyle.margin).padding(.top, isSmall ? 12 : 16)
            example(isSmall: isSmall).padding(.horizontal, ZKStyle.margin).padding(.top, isSmall ? 12 : 18)
            ZKSteps(items: Self.steps(isRest: isRest)).padding(.horizontal, ZKStyle.margin).padding(.top, isSmall ? 14 : 18)
                .padding(.bottom, 12)
            // Größte Schrift: Der Knopf läuft mit, statt den halben Bildschirm zu verdecken.
            if big { footer.padding(.horizontal, ZKStyle.margin).padding(.vertical, 12) }
        }
    }

    private var title: some View {
        let text = T("result.none.title")
        let size: CGFloat = ZKStyle.fitting(text, size: 34, largest: 56, width: ZKStyle.contentWidth)
        return Text(text).font(.system(size: size, weight: .semibold)).tracking(-0.6).foregroundStyle(ZKStyle.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private var ownPhoto: some View {
        HStack(alignment: .center, spacing: 14) {
            if !big {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: 72, height: 72)
                    .background(ZKStyle.tile)
                    .clipShape(RoundedRectangle(cornerRadius: ZKStyle.smallCorner, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: ZKStyle.smallCorner, style: .continuous).strokeBorder(ZKStyle.line, lineWidth: 1))
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(T("none.own")).font(ZKStyle.text(17, weight: .semibold))
                Text(tip.isEmpty ? T("none.own.d") : tip).font(ZKStyle.text(17))
            }
            .foregroundStyle(ZKStyle.ink)
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func example(isSmall: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("none.example")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
            LabelPhoto(verdict: .fits, spoken: nil, lines: isSmall ? 3 : nil)
        }
    }

    private var footer: some View {
        VStack(spacing: 10) {
            Text(T("none.free")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: onRetake) {
                Label(T("result.none.retake"), systemImage: "camera").labelStyle(.titleAndIcon)
            }
            .buttonStyle(ZKBlockButtonStyle(kind: .camera))
        }
        .frame(maxWidth: .infinity)
    }
}

/// Steht nicht im Lexikon: das Wort im Strich für „fraglich“, denn so gilt es auch bei einer Prüfung, und der Weg weiter.
struct NotInLexiconView: View {
    let query: String
    let onScan: () -> Void

    /// Sehr langes Getipptes wird gekürzt, der Strich bleibt bei wenigen Zeilen.
    static func shown(_ query: String, limit: Int = 28) -> String {
        let text: String = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return text.count > limit ? String(text.prefix(limit)) + "…" : text
    }

    private var isSmall: Bool { UIScreen.main.bounds.height < 700 }

    var body: some View {
        VStack(alignment: .leading, spacing: isSmall ? 12 : 16) {
            MarkerHero(title: Self.shown(query), field: T("lex.none.field"), verdict: .unclear, size: isSmall ? 32 : 40, largest: 60)
            Text(T("lex.none.title")).font(ZKStyle.text(20, weight: .semibold)).foregroundStyle(ZKStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            ZKSteps(items: [T("lex.none.spelling"), T("lex.none.photo"), T("plan.step.clarify.d")])
            Button(action: onScan) {
                Label(T("home.frame.tap"), systemImage: "camera").labelStyle(.titleAndIcon)
            }
            .buttonStyle(ZKBlockButtonStyle(kind: .camera))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
