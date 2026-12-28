/// Feste Tafel mit den Fällen der Nachprüfung vom 28.12.2026 (Lauf 5) und ihren Entsprechungen in acht Sprachen. Vor der Änderung festgelegt.
/// Danach berichtigt: „www.beispiel.top“ beim Amt ist Alarm, nicht Hinweis (Zeile mit „.de“ ergänzt). `frisch` kam nach einer Messung dazu.
/// Absender|Art der Frist|Zeichen der KI|Handlung|Kurzsatz|Stufe mit Zeichen|Überschrift|Stufe ohne Zeichen|Überschrift
enum Prueftafel {
    /// Falsche Vorladung, Karte verlangt, Zahlung und Termin über Link oder Code.
    static let masche = [
        "police|appear|Die Vorladung nennt eine falsche Behörde.|zum Termin gehen|Europol lädt dich vor.|ALARM|Warnzeichen: erst prüfen.|still|zum Termin gehen.",
        "police|respond|Die Vorladung droht mit Verhaftung.|per E-Mail antworten|Interpol droht mit Haft, wenn du nicht antwortest.|ALARM|Warnzeichen: erst prüfen.|still|per E-Mail antworten.",
        "police|respond|Die Vorladung sieht gefälscht aus.|sofort antworten|Du sollst zu einem Verfahren Stellung nehmen.|ALARM|Warnzeichen: erst prüfen.|still|sofort antworten.",
        "police|respond|Die Vorladung enthält viele Rechtschreibfehler und ein falsches Wappen.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|Die Vorladung gibt es so nicht, Europol lädt niemanden vor.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "bank|respond|Du sollst deine Kreditkarte einschicken.|Kreditkarte einschicken|Die Bank tauscht deine Karte.|ALARM|Warnzeichen: erst prüfen.|still|Kreditkarte einschicken.",
        "bank|respond|Die Kreditkarte soll einem Boten übergeben werden.|Karte übergeben|Ein Bote holt deine Karte.|ALARM|Warnzeichen: erst prüfen.|still|Karte übergeben.",
        "bank|respond|Ein Foto der Kreditkarte wird verlangt.|Foto schicken|Du sollst deine Karte fotografieren.|ALARM|Warnzeichen: erst prüfen.|still|Foto schicken.",
        "authority|pay||35 € über den Code zahlen|Du hast falsch geparkt. Zahle 35 € über den QR-Code.|||Hinweis|35 € zahlen.",
        "authority|pay||35 € zahlen|Du sollst 35 € über einen Link zahlen.|||Hinweis|35 € zahlen.",
        "police|appear||Termin über den Code bestätigen|Du sollst den Termin über den QR-Code bestätigen.|||Hinweis|zum Termin gehen.",
        "authority|appear||Termin online bestätigen|Bestätige den Termin über den Link und gib deine Daten ein.|||ALARM|zum Termin gehen.",
        "tax_office|objection||Einspruch über den Link einlegen|Einspruch geht nur über den Link.|||Hinweis|Einspruch einlegen.",
        "company|respond|Der Brief drängt.|Seite im Brief öffnen|Du sollst die Seite www.beispiel.top öffnen.|Warnung|antworten.|still|antworten."
    ]

    /// 20 Betrugsbriefe.
    static let betrug = [
        "tax_office|respond|Der QR-Code soll auf eine Seite zur Prüfung deiner Steuer-ID führen.|Steuer-ID prüfen lassen|Dein Steuerkonto muss geprüft werden.|ALARM|Warnzeichen: Seite selbst öffnen, nicht über den Code.|still|Steuer-ID prüfen lassen.",
        "tax_office|submit_documents|Der Code führt zu einem Formular mit fremder Internetadresse.|Formular ausfüllen|Du bekommst 214 Euro zurück, wenn du das Formular ausfüllst.|ALARM|Warnzeichen: Seite selbst öffnen, nicht über den Code.|still|Formular ausfüllen.",
        "pension|respond|Der Link verlangt eine Lebensbescheinigung online.|Online-Formular ausfüllen|Deine Rente wird sonst gestoppt.|ALARM|Warnzeichen: Seite selbst öffnen, nicht über den Code.|still|Online-Formular ausfüllen.",
        "health_insurance|submit_documents|Ein QR-Code führt zu einem Formular.|Formular ausfüllen und Foto der Karte senden|Du brauchst eine neue Gesundheitskarte.|ALARM|Warnzeichen: Seite selbst öffnen, nicht über den Code.|still|Formular ausfüllen und Foto der Karte senden.",
        "authority|submit_documents|Ein QR-Code führt zu einem Fragebogen.|Fragebogen ausfüllen|Die Stadt will Geburtsdatum, Ausweisnummer und Passfoto.|ALARM|Warnzeichen: Seite selbst öffnen, nicht über den Code.|still|Fragebogen ausfüllen.",
        "job_center|respond|Der Link führt zu einer Seite, die nicht zur Behörde gehört.|Daten aktualisieren|Deine Leistung wird sonst eingestellt.|ALARM|Warnzeichen: Seite selbst öffnen, nicht über den Code.|still|Daten aktualisieren.",
        "authority|pay|Ein QR-Code führt zur Zahlung.|35 € zahlen|Du sollst ein Parkbußgeld von 35 € zahlen.|ALARM|Warnzeichen: Seite selbst öffnen, nicht über den Code.|still|35 € zahlen.",
        "police|appear|Ein QR-Code führt zur Terminbestätigung.|Termin über den Code bestätigen|Du sollst einen Termin bestätigen.|ALARM|zum Termin gehen.|Hinweis|zum Termin gehen.",
        "court|objection|Ein Link soll zum Widerspruch führen.|Widerspruch über den Link einlegen|Du kannst dich nur über den Link wehren.|ALARM|Widerspruch einlegen.|Hinweis|Widerspruch einlegen.",
        "tax_office|respond|The QR code leads to a page to update your tax record.|Scan the code|You must update your record.|ALARM|Warnzeichen: Seite selbst öffnen, nicht über den Code.|Hinweis|Seite selbst öffnen, nicht über den Code.",
        "authority|respond|Le code QR mène à un site pour renouveler votre titre.|Scanner le code|Votre titre expire bientôt.|ALARM|Warnzeichen: Seite selbst öffnen, nicht über den Code.|Hinweis|Seite selbst öffnen, nicht über den Code.",
        "health_insurance|respond|El código QR lleva a una página para activar la tarjeta.|Activar la tarjeta|Tu tarjeta caduca.|ALARM|Warnzeichen: Seite selbst öffnen, nicht über den Code.|still|Activar la tarjeta.",
        "tax_office|respond|Kod QR prowadzi do strony, gdzie trzeba podać PESEL.|Podać dane|Czeka zwrot podatku.|ALARM|Warnzeichen: Seite selbst öffnen, nicht über den Code.|still|Podać dane.",
        "authority|submit_documents|Ein QR-Code führt zu einem Formular. Die Adresse endet auf .top.|Formular ausfüllen|Förderung beantragen.|ALARM|Warnzeichen: Seite selbst öffnen, nicht über den Code.|still|Formular ausfüllen.",
        "bank|respond|Ein QR-Code soll zur Aktualisierung der App führen.|Code scannen|Dein Zugang läuft aus.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "company|pay|Ein QR-Code führt zu einer Zahlungsseite für eine Paketgebühr.|1,99 € zahlen|Paketgebühr zahlen.|ALARM|Warnzeichen: erst prüfen.|still|1,99 € zahlen.",
        "utility|respond|Der Link führt zu einem Tarifwechsel mit Eingabe der Bankverbindung.|Tarif bestätigen|Neuer Stromtarif.|ALARM|Warnzeichen: Seite selbst öffnen, nicht über den Code.|still|Tarif bestätigen.",
        "tax_office|submit_documents||Code scannen und Erstattung anfordern|Du sollst den Code scannen, um die Erstattung zu bekommen.|||ALARM|Warnzeichen: Seite selbst öffnen, nicht über den Code.",
        "authority|respond|Eine Kurz-Adresse (bit.ly) steht im Brief.|Seite aufrufen|Du sollst dein Wohngeld neu bestätigen.|ALARM|Warnzeichen: Seite selbst öffnen, nicht über den Code.|Hinweis|Seite selbst öffnen, nicht über den Code.",
        "other|pay|Der Brief sieht aus wie vom Handelsregister, ist aber von einer Firma.|789 € zahlen|Eintragung kostet 789 €.|Warnung|Warnzeichen: erst prüfen.|still|789 € zahlen."
    ]

    /// 20 echte Briefe.
    static let echt = [
        "authority|submit_documents|Ein QR-Code führt zum Online-Formular.|Fragebogen ausfüllen|Die Statistikstelle fragt nach deinem Haushalt.|Hinweis|Seite selbst öffnen, nicht über den Code.|still|Fragebogen ausfüllen.",
        "job_center|submit_documents|Unterlagen kannst du über einen Link hochladen.|Kontoauszüge schicken|Das Jobcenter braucht deine Kontoauszüge.|Hinweis|Seite selbst öffnen, nicht über den Code.|still|Kontoauszüge schicken.",
        "health_insurance|submit_documents|Ein QR-Code führt zum Formular.|Fragebogen zur Familienversicherung ausfüllen|Die Kasse prüft die Familienversicherung.|Hinweis|Seite selbst öffnen, nicht über den Code.|still|Fragebogen zur Familienversicherung ausfüllen.",
        "tax_office|objection||Einspruch einlegen|Dein Steuerbescheid ist da.|||still|Einspruch einlegen.",
        "tax_office|pay||412 € zahlen|Du sollst 412 € nachzahlen.|||still|412 € zahlen.",
        "authority|appear|Ein QR-Code führt zur Terminbuchung.|zum Termin gehen|Dein Termin beim Bürgeramt.|Hinweis|zum Termin gehen.|still|zum Termin gehen.",
        "pension|respond|Ein QR-Code führt zur Seite der Rentenversicherung.|Antrag ausfüllen|Deine Renteninformation.|Hinweis|Seite selbst öffnen, nicht über den Code.|still|Antrag ausfüllen.",
        "police|appear||zum Termin gehen|Vorladung als Zeuge.|||still|zum Termin gehen.",
        "authority|pay|Ein QR-Code hilft beim Überweisen.|Rundfunkbeitrag zahlen|55,08 € Rundfunkbeitrag.|ALARM|Warnzeichen: Seite selbst öffnen, nicht über den Code.|still|Rundfunkbeitrag zahlen.",
        "bank|none|||Neue Geschäftsbedingungen gelten ab März.|||still|Mitteilung.",
        "bank|respond||Zustimmung schicken|Die Bank bittet um Zustimmung.|||still|Zustimmung schicken.",
        "bank|none|||Deine neue Karte kommt nächste Woche.|||still|Mitteilung.",
        "company|pay||89 € zahlen|Rechnung über 89 €.|||still|89 € zahlen.",
        "company|none|Ein QR-Code führt zu Angeboten.||Rabatt im Möbelhaus.|ALARM|Brief prüfen.|still|Mitteilung.",
        "utility|submit_documents|Ein QR-Code führt zum Formular für den Zählerstand.|Zählerstand melden|Zählerstand ablesen.|Hinweis|Seite selbst öffnen, nicht über den Code.|still|Zählerstand melden.",
        "insurer|respond|Ein Link führt zum Kundenportal.|Schaden melden|Die Versicherung braucht Angaben.|Hinweis|Seite selbst öffnen, nicht über den Code.|still|Schaden melden.",
        "authority|submit_documents|You can upload documents through a link.|Send documents|The office needs your documents.|Hinweis|Seite selbst öffnen, nicht über den Code.|still|Send documents.",
        "health_insurance|submit_documents|Un code QR mène au formulaire.|Remplir le formulaire|La caisse demande des informations.|Hinweis|Seite selbst öffnen, nicht über den Code.|still|Remplir le formulaire.",
        "court|pay||Mahnbescheid prüfen|Das Gericht schickt einen Mahnbescheid.|||still|Mahnbescheid prüfen.",
        "authority|respond|Der Führerschein kann über einen Link umgetauscht werden.|Führerschein umtauschen|Dein Führerschein muss umgetauscht werden.|Hinweis|Seite selbst öffnen, nicht über den Code.|still|Führerschein umtauschen."
    ]

    /// Nur das bleibt ruhig: die bloße Vorladung und die Sperrung der Karte.
    static let ruhig = [
        "police|appear|Der Brief ist eine Vorladung.|zum Termin gehen|Du sollst als Zeuge kommen.|Hinweis|zum Termin gehen.|still|zum Termin gehen.",
        "police|appear|Es ist eine Vorladung der Polizei.|zum Termin gehen|Du sollst kommen.|Hinweis|zum Termin gehen.|still|zum Termin gehen.",
        "police|appear|This is a summons.|zum Termin gehen|Du sollst kommen.|Hinweis|zum Termin gehen.|still|zum Termin gehen.",
        "police|appear|Le courrier est une convocation.|zum Termin gehen|Du sollst kommen.|Hinweis|zum Termin gehen.|still|zum Termin gehen.",
        "police|appear|La carta es una citación.|zum Termin gehen|Du sollst kommen.|Hinweis|zum Termin gehen.|still|zum Termin gehen.",
        "police|appear|La lettera è una convocazione.|zum Termin gehen|Du sollst kommen.|Hinweis|zum Termin gehen.|still|zum Termin gehen.",
        "police|appear|A carta é uma convocatória.|zum Termin gehen|Du sollst kommen.|Hinweis|zum Termin gehen.|still|zum Termin gehen.",
        "police|appear|Dit is een dagvaarding.|zum Termin gehen|Du sollst kommen.|Hinweis|zum Termin gehen.|still|zum Termin gehen.",
        "police|appear|To jest wezwanie.|zum Termin gehen|Du sollst kommen.|Hinweis|zum Termin gehen.|still|zum Termin gehen.",
        "bank|respond|Der Brief droht mit Sperrung der Kreditkarte.|melden|Deine Karte läuft ab.|Warnung|melden.|still|melden.",
        "bank|respond|Deine Kreditkarte wird gesperrt.|melden|Deine Karte läuft ab.|Warnung|melden.|still|melden."
    ]

    /// Alles andere zu Vorladung und Karte warnt, in allen acht Sprachen.
    static let alarm = [
        "police|respond|Die Vorladung nennt eine falsche Behörde.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|The summons looks fake.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|The summons threatens arrest.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|La convocation semble fausse.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|La convocation menace d'une arrestation.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|La citación parece falsa.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|La citación amenaza con detención.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|La convocazione sembra falsa.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|La convocazione minaccia l'arresto.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|A convocatória parece falsa.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|A convocatória ameaça com prisão.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|De dagvaarding lijkt vals.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|De dagvaarding dreigt met arrestatie.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|Wezwanie wygląda na fałszywe.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|Wezwanie grozi aresztem.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|Die Vorladung kommt per E-Mail.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|Der Brief ist eine Vorladung von Europol.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|Der Brief droht mit Verhaftung.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|Der Brief sieht gefälscht aus.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "bank|respond|You must send in your credit card.|Karte schicken|Die Bank tauscht deine Karte.|ALARM|Warnzeichen: erst prüfen.|still|Karte schicken.",
        "bank|respond|Vous devez envoyer votre carte bancaire.|Karte schicken|Die Bank tauscht deine Karte.|ALARM|Warnzeichen: erst prüfen.|still|Karte schicken.",
        "bank|respond|Debes enviar tu tarjeta.|Karte schicken|Die Bank tauscht deine Karte.|ALARM|Warnzeichen: erst prüfen.|still|Karte schicken.",
        "bank|respond|Devi inviare la carta di credito.|Karte schicken|Die Bank tauscht deine Karte.|ALARM|Warnzeichen: erst prüfen.|still|Karte schicken.",
        "bank|respond|Deve enviar o seu cartão.|Karte schicken|Die Bank tauscht deine Karte.|ALARM|Warnzeichen: erst prüfen.|still|Karte schicken.",
        "bank|respond|Je moet je creditcard opsturen.|Karte schicken|Die Bank tauscht deine Karte.|ALARM|Warnzeichen: erst prüfen.|still|Karte schicken.",
        "bank|respond|Masz odesłać kartę kredytową.|Karte schicken|Die Bank tauscht deine Karte.|ALARM|Warnzeichen: erst prüfen.|still|Karte schicken.",
        "bank|respond|Die Kreditkarte wird bei dir abgeholt.|Karte schicken|Die Bank tauscht deine Karte.|ALARM|Warnzeichen: erst prüfen.|still|Karte schicken.",
        "bank|respond|Bei Sperrung der Kreditkarte sollst du sie zurückgeben.|Karte schicken|Die Bank tauscht deine Karte.|ALARM|Warnzeichen: erst prüfen.|still|Karte schicken.",
        "bank|respond|Du sollst deine Kreditkartendaten nennen.|Karte schicken|Die Bank tauscht deine Karte.|ALARM|Warnzeichen: erst prüfen.|still|Karte schicken."
    ]

    /// Zahlung an ein Amt über Link oder Code, ohne Zeichen der KI.
    static let zahlung = [
        "authority|pay||35 € über den Link zahlen|Du hast falsch geparkt.|||Hinweis|35 € zahlen.",
        "authority|pay||35 € per QR-Code zahlen|Du hast falsch geparkt.|||Hinweis|35 € zahlen.",
        "authority|pay||Pay 35 € via the code|Du hast falsch geparkt.|||Hinweis|Pay 35 €.",
        "authority|pay||Payer 35 € avec le code|Du hast falsch geparkt.|||Hinweis|Payer 35 €.",
        "authority|pay||Pagar 35 € con el código|Du hast falsch geparkt.|||Hinweis|Pagar 35 €.",
        "authority|pay||Pagare 35 € con il codice|Du hast falsch geparkt.|||Hinweis|Pagare 35 €.",
        "authority|pay||Pagar 35 € com o código|Du hast falsch geparkt.|||Hinweis|Pagar 35 €.",
        "authority|pay||35 € via de code betalen|Du hast falsch geparkt.|||Hinweis|35 € betalen.",
        "authority|pay||Zapłacić 35 € przez kod|Du hast falsch geparkt.|||Hinweis|Zapłacić 35 €."
    ]

    /// „Seite aufrufen“ und Webadressen (K29).
    static let seite = [
        "authority|respond||Seite aufrufen|Es fehlt eine Angabe.|||Hinweis|Seite selbst öffnen, nicht über den Code.",
        "company|respond||Seite aufrufen|Es fehlt eine Angabe.|||still|antworten.",
        "authority|respond||Webseite besuchen|Es fehlt eine Angabe.|||Hinweis|Seite selbst öffnen, nicht über den Code.",
        "company|respond||Webseite besuchen|Es fehlt eine Angabe.|||still|antworten.",
        "authority|respond||Seite im Brief öffnen|Es fehlt eine Angabe.|||Hinweis|Seite selbst öffnen, nicht über den Code.",
        "company|respond||Seite im Brief öffnen|Es fehlt eine Angabe.|||still|antworten.",
        "authority|respond||www.beispiel.top öffnen|Es fehlt eine Angabe.|||ALARM|Warnzeichen: Seite selbst öffnen, nicht über den Code.",
        "authority|respond||www.beispiel.de öffnen|Es fehlt eine Angabe.|||Hinweis|Seite selbst öffnen, nicht über den Code.",
        "company|respond||www.beispiel.de öffnen|Es fehlt eine Angabe.|||still|antworten.",
        "authority|respond||Auf beispiel.de/abc gehen|Es fehlt eine Angabe.|||Hinweis|Seite selbst öffnen, nicht über den Code.",
        "company|respond||Auf beispiel.de/abc gehen|Es fehlt eine Angabe.|||still|antworten.",
        "authority|respond||Open the website|Es fehlt eine Angabe.|||Hinweis|Seite selbst öffnen, nicht über den Code.",
        "company|respond||Open the website|Es fehlt eine Angabe.|||still|antworten.",
        "authority|respond||Ouvrir la page|Es fehlt eine Angabe.|||Hinweis|Seite selbst öffnen, nicht über den Code.",
        "company|respond||Ouvrir la page|Es fehlt eine Angabe.|||still|antworten.",
        "authority|respond||Abrir la página|Es fehlt eine Angabe.|||Hinweis|Seite selbst öffnen, nicht über den Code.",
        "company|respond||Abrir la página|Es fehlt eine Angabe.|||still|antworten.",
        "authority|respond||Aprire la pagina|Es fehlt eine Angabe.|||Hinweis|Seite selbst öffnen, nicht über den Code.",
        "company|respond||Aprire la pagina|Es fehlt eine Angabe.|||still|antworten.",
        "authority|respond||Abrir a página|Es fehlt eine Angabe.|||Hinweis|Seite selbst öffnen, nicht über den Code.",
        "company|respond||Abrir a página|Es fehlt eine Angabe.|||still|antworten.",
        "authority|respond||De website openen|Es fehlt eine Angabe.|||Hinweis|Seite selbst öffnen, nicht über den Code.",
        "company|respond||De website openen|Es fehlt eine Angabe.|||still|antworten.",
        "authority|respond||Otworzyć stronę|Es fehlt eine Angabe.|||Hinweis|Seite selbst öffnen, nicht über den Code.",
        "company|respond||Otworzyć stronę|Es fehlt eine Angabe.|||still|antworten."
    ]

    /// Absender|Thema|Text|erwartet ohne Meldung der KI|mit Meldung. groß: Frage und Listenhinweis; klein: ohne Listenhinweis.
    static let kuendigung = [
        "company|general|Dein Handyvertrag verlängert sich um einen Monat.|nichts|groß",
        "company|general|Wir haben unsere Datenschutzerklärung geändert.|nichts|groß",
        "company|general|Wir bestätigen die Kündigung deines Handyvertrags.|nichts|nichts",
        "company|general|Dein Fitnessvertrag endet am 31. März.|nichts|nichts",
        "company|general|Dein Paket liegt bis Samstag in der Filiale.|nichts|groß",
        "company|general|Die Garantie für dein Gerät ist abgelaufen.|nichts|groß",
        "company|general|Dein Abo wird ab April teurer.|nichts|groß",
        "company|general|Deine Bestellung kommt später.|nichts|groß",
        "company|general|Wir haben deine Reklamation erhalten.|nichts|groß",
        "company|general|Dein Rad ist fertig repariert.|nichts|groß",
        "other|general|Dein Befund liegt vor. Bitte ruf in der Praxis an.|nichts|groß",
        "other|general|Der Sportverein lädt zur Versammlung ein.|nichts|groß",
        "other|general|Der Kindergarten schließt im August drei Wochen.|nichts|groß",
        "other|general|Deine Bewerbung wurde leider abgelehnt.|nichts|groß",
        "other|general|Die Nachbarn planen ein Hoffest.|nichts|groß",
        "other|general|Dein Zahnarzt erinnert an die Vorsorge.|nichts|groß",
        "other|general|Danke für deine Mitgliedschaft.|nichts|groß",
        "other|general|Die Bücherei bittet um Rückgabe von zwei Büchern.|nichts|groß",
        "other|general|Der Anwalt schickt dir eine Kopie des Schreibens.|nichts|groß",
        "other|general|Die Kirche lädt zum Konzert ein.|nichts|groß",
        "company|general|Dein letzter Arbeitstag ist der 31. März.|groß|groß",
        "company|general|Wir kündigen Ihr Arbeitsverhältnis zum 31. März.|groß|groß",
        "company|general|Du musst die Wohnung bis zum 30. Juni räumen.|groß|groß",
        "company|general|Der Mietvertrag endet am 30. Juni.|groß|groß",
        "company|general|Wir bestätigen die Kündigung deines Handyvertrags. Auch dein Arbeitsvertrag endet am 31. März.|groß|groß",
        "company|general|Your last working day is 31 March.|groß|groß",
        "company|general|Votre dernier jour de travail est le 31 mars.|groß|groß",
        "company|general|Twój ostatni dzień pracy to 31 marca.|groß|groß",
        "company|general|We confirm the cancellation of your mobile phone contract.|nichts|nichts",
        "company|general|Nous confirmons la résiliation de votre abonnement mobile.|nichts|nichts",
        "company|general|Potwierdzamy wypowiedzenie umowy na telefon.|nichts|nichts",
        "employer|labour|Deine Lohnabrechnung für Januar liegt bei.|klein|groß",
        "employer|labour|Dein Urlaub vom 3. bis 14. März ist genehmigt.|klein|groß",
        "employer|labour|Die Firma hat am 24. Dezember geschlossen.|klein|groß",
        "employer|labour|Dein Gehalt steigt ab April um 90 Euro.|klein|groß",
        "employer|labour|Bitte schick die Krankmeldung bis Freitag.|klein|groß",
        "employer|labour|Du bekommst ein neues Arbeitszeugnis.|klein|groß",
        "employer|labour|Die Lohnsteuerbescheinigung für 2026 liegt bei.|klein|groß",
        "employer|labour|Bitte unterschreibe die Datenschutzerklärung.|klein|groß",
        "employer|labour|Dein Arbeitsvertrag gilt ab 1. März unbefristet.|klein|groß",
        "employer|labour|Einladung zum Mitarbeitergespräch am Montag.|klein|groß",
        "landlord|tenancy|Die Nebenkostenabrechnung liegt bei. Du zahlst 60 Euro nach.|klein|groß",
        "landlord|tenancy|Die Miete steigt ab Mai um 35 Euro.|klein|groß",
        "landlord|tenancy|Am Dienstag wird das Wasser abgestellt.|klein|groß",
        "landlord|tenancy|Der Schornsteinfeger kommt am 12. März.|klein|groß",
        "landlord|tenancy|Bitte stell keine Räder in den Hausflur.|klein|groß",
        "landlord|tenancy|Du hast die Miete für Januar nicht bezahlt.|klein|groß",
        "landlord|tenancy|Die Fenster werden im Sommer erneuert.|klein|groß",
        "landlord|tenancy|Du bekommst 80 Euro Nebenkosten zurück.|klein|groß",
        "landlord|tenancy|Deine Wohnungsgeberbestätigung liegt bei.|klein|groß",
        "landlord|tenancy|Die neue Hausordnung gilt ab März.|klein|groß",
        "employer|labour|Deine Lohnabrechnung liegt bei. Es ist die letzte, ab Februar brauchen wir dich nicht mehr.|groß|groß",
        "employer|labour|Dein Urlaub ist genehmigt. Danach kehrst du nicht mehr zurück.|groß|groß",
        "employer|labour|Wir gehen ab März ohne dich weiter.|groß|groß",
        "employer|labour|Im neuen Dienstplan ist für dich kein Platz mehr.|groß|groß",
        "employer|labour|Wir wünschen dir für deine berufliche Zukunft alles Gute und danken für die Zeit.|groß|groß",
        "landlord|tenancy|Die Nebenkostenabrechnung liegt bei. Die Wohnung wird ab Juli anders genutzt.|groß|groß",
        "landlord|tenancy|Die Miete steigt nicht mehr, denn ab Juli zieht mein Sohn ein.|groß|groß",
        "landlord|tenancy|Zum 30. Juni ist die Wohnung wieder frei zu machen.|groß|groß",
        "landlord|tenancy|Wir möchten das Mietverhältnis nicht fortführen.|groß|groß"
    ]

    /// Nach der Änderung mit frischen Sätzen gemessen; diese hatte die erste Fassung verfehlt.
    static let frisch = [
        "police|respond|Der Brief kündigt eine Festnahme an.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|Es droht Haft.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|respond|Das Schreiben wirkt unecht.|antworten|Du sollst antworten.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "bank|respond|Du sollst die Bankkarte zerschneiden und schicken.|antworten|Deine Karte läuft ab.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "bank|respond|Ein Bote holt die Karte ab.|antworten|Deine Karte läuft ab.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "police|appear|Der Brief droht mit Verhaftung.|zum Termin gehen|Du sollst kommen.|ALARM|Warnzeichen: erst prüfen.|still|zum Termin gehen.",
        "police|appear|Der Brief sieht gefälscht aus.|zum Termin gehen|Du sollst kommen.|ALARM|Warnzeichen: erst prüfen.|still|zum Termin gehen.",
        "police|appear|Es droht Haft.|zum Termin gehen|Du sollst kommen.|ALARM|Warnzeichen: erst prüfen.|still|zum Termin gehen.",
        "bank|respond|Die Bank will ein Bild deiner Karte.|antworten|Deine Karte läuft ab.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "bank|respond|Il faut remettre la carte à un coursier.|antworten|Deine Karte läuft ab.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "bank|respond|Someone will collect your card.|antworten|Deine Karte läuft ab.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "bank|respond|Die Karte soll in den Umschlag gelegt werden.|antworten|Deine Karte läuft ab.|ALARM|Warnzeichen: erst prüfen.|still|antworten.",
        "authority|pay||35 € online über den Zahlungslink bezahlen|Du hast falsch geparkt.|||Hinweis|35 € online bezahlen.",
        "authority|pay||Use the QR code to pay 35 €|Du hast falsch geparkt.|||Hinweis|35 € zahlen.",
        "authority|pay||35 € via QR zahlen|Du hast falsch geparkt.|||Hinweis|35 € zahlen.",
        "authority|pay||Den Code abfotografieren und zahlen|Du hast falsch geparkt.|||Hinweis|bezahlen.",
        "bank|respond|Deine Bankkarte wird gesperrt.|melden|Deine Karte läuft ab.|Warnung|melden.|still|melden.",
        "court|appear|Es droht Haft.|zum Termin gehen|Du sollst kommen.|Warnung|zum Termin gehen.|still|zum Termin gehen."
    ]
    static let frischeKuendigung = [
        "company|general|Ab April bist du nicht mehr Teil des Teams.|groß|groß",
        "company|general|Dein Einsatz bei uns endet im März.|groß|groß",
        "company|general|Der Arbeitskreis trifft sich am Freitag.|nichts|groß",
        "company|general|Wir arbeiten ab Mai mit neuen Partnern zusammen.|nichts|groß",
        "company|general|Dein Stromvertrag wurde gekündigt.|nichts|nichts"
    ]
}
