# Pakuno – Vorstellung (Stand 17.12.2026)

**Pakuno** ist eine Paket-App für alle, die viel bestellen und zurückschicken. Sie zeigt auf einen Blick, **was heute kommt**,
**was abgeholt werden muss** und **wo noch Geld aus einer Rücksendung fehlt**. Kein Konto, keine Werbung.

Aussehen ansehen: https://claude.ai/artifact/9g6QJHjatFsMKWmnQCo28S · Warum jede Entscheidung so fiel und welche Alternativen
bereitliegen: [`BEGRUENDUNG.md`](BEGRUENDUNG.md) · Entscheidungsweg: `koordination/entscheidungen/paket.md` (Zweig cznay1).

## Was die App kann
- **Paket hinzufügen in 3 Tipps:** Plus antippen, Etikett scannen oder Nummer aus der Versandmail einfügen, speichern. Den Paketdienst
  erkennt die App an der Nummer (DHL, Deutsche Post, Hermes, DPD, GLS, UPS, FedEx, Amazon, Post AT/CH, PostNL, weltweit über 17TRACK).
  Passt eine Nummer zu mehreren Diensten, **fragt** sie nach, statt zu raten.
- **Start „Sendungen“:** heute erwartete Pakete zuerst, darunter das Wochenband, dann „Abholen“, „Unterwegs“, „Problem“, Archiv.
- **Sendung:** woher der Stand kommt und wann („von dir eingetragen“ oder „laut DHL“), Termin nur als Tag oder „Termin unbekannt“ –
  nie erfundene Uhrzeiten. Stand per Fingertipp (auch „Zustellversuch“, „Verzögert“), „Beim Paketdienst ansehen“, „Als erhalten markieren“.
- **Abholen:** großer Abholcode, Ort, Frist mit Datum; Antippen zeigt den Code im Vollbild mit voller Helligkeit, „Abgeholt“ direkt dort.
- **Retouren (Rücksende-Wächter):** zwei Summen („noch zurückzuschicken“, „Erstattung ausstehend“), je Rücksendung der nächste Schritt.
- **Erinnerungen** an Liefertag, Abholfrist, Rücksendefrist und Erstattung – einzeln abschaltbar, nur auf dem iPhone geplant.
- **8 Sprachen** (DE, EN, FR, ES, IT, PT, NL, PL) mit eigener Sprachauswahl, hell/dunkel.
- **Preis (Vorschlag):** gratis bis 5 offene Sendungen und 2 Rücksendungen; Plus 9,99 €/Jahr oder 1,99 €/Monat, 7 Tage gratis, kein Wochenabo.

## Wichtigste Entscheidungen (Details und Alternativen in `BEGRUENDUNG.md`)
| Frage | Entscheidung | Alternativen |
| --- | --- | --- |
| Name | Pakuno (international) | Stampo, Paqo, Colibox |
| Design | „Leicht“: weiß, ein Akzent Pakuno-Pink | Briefmarke, Kontrast-Violett, Astras Entwürfe |
| Symbol | weißes P mit Statuspunkt auf Pink | Astra B–D, alter Würfel |
| Status | vom Nutzer oder Paketdienst, nie geraten; automatische Abfrage später | sofort DHL-Schnittstelle (Schlüssel nötig) |
| Datenweg | alles nur auf dem iPhone; Sendungsnummer geht nur bei „Beim Paketdienst ansehen“ hinaus | — |

## Stand
- **TestFlight: Build 256** (18.12.2026) – in der TestFlight-App auf dem iPhone installierbar.
- Gebaut und geprüft: alle Bildschirme, Tests grün (letzter Prüflauf 49831650012).
- **TestFlight:** Lauf 50087337101 (17.12.) hat die App fertig gebaut; das Hochladen scheiterte nur, weil bei Apple noch **kein App-Eintrag**
  existiert. Sobald er angelegt ist (3 Minuten, `koordination/FUER_NIELS_AM_ENDE.md` → paket), lädt der Chat sofort hoch.
- Offen bis zur Veröffentlichung: Abos anlegen, Markenprüfung „Pakuno“, Anbieterdaten auf der Datenschutzseite,
  echte Bildschirmfotos, Ihr Ja zum Einreichen.
