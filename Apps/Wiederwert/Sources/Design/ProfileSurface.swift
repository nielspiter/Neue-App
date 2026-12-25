import SwiftUI

// Paket WW-0043: die eigenen Abschnitte von Wiederwert im Profil (Preis-Orientierung, Ladenhüter-Erinnerung, Versand ...)
// in der nahen Fassung. Gleiche Werte wie Ergebnis und Stapel (`SurfaceStyle`), keine neuen Zahlen.
// Der Kern (`CoreSettingsView`) bleibt unverändert; hier wird nur gestaltet, was Wiederwert selbst hineinreicht.
// Ist `NewSurface.isOn` aus, bleibt die bisherige Oberfläche.

/// Reine Maße der Profil-Zeilen, je Zustand des Schalters (testbar ohne Oberfläche).
enum ProfileSurface {
    /// Innenabstand oben und unten je Zeile: bisher `nil` (Standard der Liste), neu 4 um den 44 pt hohen Inhalt.
    static func rowVerticalInset(on: Bool) -> CGFloat? { on ? 4 : nil }

    /// Innenabstand links und rechts je Zeile: bisher `nil`, neu der Seitenrand.
    static func rowHorizontalInset(on: Bool) -> CGFloat? { on ? 20 : nil }

    /// Abstand zwischen Titel und Erklärzeile: bisher 4, neu die kleine Stufe.
    static func noteSpacing(on: Bool) -> CGFloat { on ? 0 : 4 }

    /// Schrift der Zeilen: bisher Standard (`nil`), neu groß (`.body`, wächst mit der Schriftgröße des Geräts).
    static func titleFont(on: Bool) -> Font? { on ? .body : nil }

    /// Schrift der Erklärzeile: in beiden Fassungen `.footnote` = Rolle „Zusatz“ (13 normal). WW-0060 (Leitfaden Frage 15):
    /// vorher in der nahen Fassung `.subheadline` (15), keine der vier Textrollen; lesbar bleibt sie über die Farbe der nahen Fassung.
    static func noteFont(on: Bool) -> Font { .footnote }

    /// Farbe der Erklärzeile: bisher `Color.quietText`, neu Nebentext der nahen Fassung.
    static func noteColor(on: Bool) -> Color { on ? SurfaceStyle.current.secondaryText.color : Color.quietText }
}

private struct ProfileRowModifier: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if NewSurface.isOn {
            let style = SurfaceStyle.current
            content
                .font(ProfileSurface.titleFont(on: true))
                .foregroundStyle(style.primaryText.color)
                .tint(style.toggleOn.color)
                .frame(minHeight: 44)
                .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 4, trailing: 20))
                .listRowBackground(Color.clear)
                .listRowSeparatorTint(style.cardBorder.color)
        } else {
            content
        }
    }
}

extension View {
    /// Zeile im Profil: bisher unverändert, in der nahen Fassung Karte, Abstände und große Schrift.
    func profileRow() -> some View { modifier(ProfileRowModifier()) }
}

/// Überschrift eines Abschnitts im Profil: 17 halbfett in Tinte statt der grauen Listen-Überschrift; Fußzeile 13.
struct ProfileHeader: View {
    let title: String
    /// Als gewöhnliche Zeile der Liste (erste Überschrift unter „Profil“).
    var row = false

    var body: some View {
        if NewSurface.isOn, row {
            Text(title).font(.body.weight(.semibold)).foregroundStyle(SurfaceStyle.current.primaryText.color)
                .accessibilityAddTraits(.isHeader)
                .listRowInsets(EdgeInsets(top: 13, leading: 20, bottom: 6, trailing: 20))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
        } else if NewSurface.isOn {
            // Die Überschrift bleibt beim Rollen oben stehen; mit eigenem Grund scheinen die Zeilen darunter nicht durch.
            Text(title).font(.body.weight(.semibold)).foregroundStyle(SurfaceStyle.current.primaryText.color).textCase(nil)
                .padding(EdgeInsets(top: 12, leading: 20, bottom: 6, trailing: 20))
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(uiColor: .systemBackground))
                .listRowInsets(EdgeInsets())
        } else {
            Text(title).foregroundStyle(Color.quietText)
        }
    }
}

struct ProfileFooter: View {
    let text: String

    var body: some View {
        if NewSurface.isOn {
            Text(text).font(.footnote).foregroundStyle(SurfaceStyle.current.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .listRowInsets(EdgeInsets(top: 10, leading: 20, bottom: 12, trailing: 20))
        } else {
            Text(text)
        }
    }
}

/// Titel mit Erklärzeile für einen Schalter im Profil.
struct ProfileToggleLabel: View {
    let title: String
    let note: String
    /// Stempel neben dem Namen (Design Platz 1 Profil: „verbunden“ als Stempel), nur im Grundstil mit eigenen Schriften.
    var stamp: String? = nil

    var body: some View {
        let on = NewSurface.isOn
        VStack(alignment: .leading, spacing: ProfileSurface.noteSpacing(on: on)) {
            if let stamp, on, SurfaceStyle.current.ownFonts {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(title)
                    ProfileStamp(text: stamp)
                }
            } else {
                Text(title)
            }
            Text(note).font(ProfileSurface.noteFont(on: on)).foregroundStyle(ProfileSurface.noteColor(on: on))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Stempel wie mit dem Auszeichner aufgedrückt: Großbuchstaben in der Zahlenschrift, Rahmen in Akzentfarbe, leicht schräg.
struct ProfileStamp: View {
    let text: String

    var body: some View {
        let style = SurfaceStyle.current
        Text(text.uppercased())
            .font(WWFont.figure(12, relativeTo: .caption))
            .foregroundStyle(style.accentText.color)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .overlay(RoundedRectangle(cornerRadius: 2).strokeBorder(style.accentText.color, lineWidth: 1.5))
            .rotationEffect(.degrees(-6))
            .accessibilityHidden(true)
    }
}
