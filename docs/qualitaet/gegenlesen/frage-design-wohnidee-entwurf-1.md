# Gegenlesen: frage-design-wohnidee-entwurf-1

Stand: 2026-12-14 17:37 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Ergebnis-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Fahrplan-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-MeineRaeume-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Menüleiste-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Profil-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Startseite-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-StilundBudget-L.jpg · geschätzte Kosten: 1.08 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

```json
{
  "name": "Lichtfalte",
  "inspiration": "Gefaltete Papierleuchten, textile Farbmuster und die typografische Gestaltung hochwertiger Einrichtungskataloge der 1960er-Jahre.",
  "text": "Wohnidee soll sich wie eine persönliche Einrichtungsberatung anfühlen, nicht wie eine Sammlung von Bildfiltern. Die gefaltete Pendelleuchte als Signet und die fünfzackige Farbmusterkante verbinden die Wohnwelt mit den konkreten Entscheidungen über Materialien, Anschaffungen und Kosten.",
  "fonts": [
    "Public Sans",
    "Fraunces"
  ],
  "vars": {
    "--bg": "#F6F4FC",
    "--fg": "#211F39",
    "--mute": "#59536E",
    "--ac": "#AC174E",
    "--ac2": "#FFBC79",
    "--card": "#FFFFFF",
    "--line": "#C7C1D8",
    "--tint": "#DED7F7",
    "--onac": "#FFFFFF",
    "--radius": "2px 2px 20px 2px",
    "--font": "'Public Sans', sans-serif",
    "--font-head": "'Fraunces', serif",
    "--mono": "'Public Sans', sans-serif",
    "--hw": "650",
    "--tt": "none",
    "--bw": "1px",
    "--sh": "none",
    "--deco": "polygon(0 0,100% 0,100% 78%,90% 100%,80% 78%,70% 100%,60% 78%,50% 100%,40% 78%,30% 100%,20% 78%,10% 100%,0 78%)"
  }
}
```

**Einordnung:** Sicher sind die Produktvorgaben und die sichtbaren Merkmale der sieben mitgelieferten Bildschirmfotos. Die Verfügbarkeit der beiden Schriftfamilien bei Google Fonts kenne ich aus dem Gedächtnis. Gestaltung, Beispielräume, Fortschritte und Einrichtungskosten sind Entwurfsannahmen beziehungsweise Schätzungen, keine erhobenen Nutzerdaten oder überprüften Marktpreise.

Die zwei Markenzeichen sind die **Plissee-Leuchte** mit ihren unterschiedlich gefärbten Falten und die **fünfzackige Musterkante**. Letztere steht für die fünf Farben eines Einrichtungsvorschlags. Die Schriften und CSS-Variablen werden vom umgebenden Vorschau-Dokument bereitgestellt. Für Zahlen verwende ich Public Sans mit Tabellenziffern statt einer dritten Schriftfamilie.

## 2. Bildschirmentwürfe

### Startseite – A1 – Die erste Einrichtungsberatung

Statt eines Werkzeugrasters zeigt der Einstieg eine einzige Einrichtungssituation, den konkreten Nutzen und eine klare Aufforderung zum Fotografieren.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:48px;left:24px;right:24px;display:flex;align-items:center">
    <svg width="43" height="45" viewBox="0 0 46 48" style="margin-right:9px">
      <path d="M23 0V10" stroke="var(--fg)" stroke-width="2"/>
      <path d="M13 10H33L45 34L36 39L27 34L18 39L9 34L1 39Z" fill="var(--ac)"/>
      <path d="M13 10L9 34L18 39L20 10M26 10L27 34L36 39L33 10" fill="var(--ac2)"/>
      <path d="M19 43H28" stroke="var(--fg)" stroke-width="3"/>
    </svg>
    <strong style="font:var(--hw) 29px/1 var(--font-head)">Wohnidee</strong>
    <span style="margin-left:auto;font-size:13px;text-align:right;color:var(--ac);font-weight:700">3 Vorschläge<br>gratis</span>
  </header>
  <section style="position:absolute;top:124px;left:24px;right:18px">
    <span style="font:var(--hw) 43px/1.04 var(--font-head);letter-spacing:-1.4px">Was passt zu<br>deinem Zimmer?</span>
  </section>
  <svg viewBox="0 0 366 222" width="366" height="222" style="position:absolute;left:24px;top:238px;display:block">
    <path d="M0 0H366V222H0Z" fill="var(--tint)"/>
    <path d="M0 168H366V222H0Z" fill="var(--ac2)"/>
    <path d="M239 0H352V157H239Z" fill="var(--card)"/>
    <path d="M295 0V157M239 75H352" fill="none" stroke="var(--line)" stroke-width="4"/>
    <path d="M230 0H252L246 162H222ZM344 0H366V162H350Z" fill="var(--bg)"/>
    <path d="M32 40H116V113H32Z" fill="var(--fg)"/>
    <path d="M37 45H111V108H37Z" fill="var(--card)"/>
    <circle cx="73" cy="76" r="23" fill="var(--ac2)"/>
    <path d="M48 99L65 64L98 99Z" fill="var(--ac)"/>
    <path d="M15 196L116 164L292 177L242 216H35Z" fill="var(--bg)"/>
    <path d="M45 173V193M179 173V193" stroke="var(--fg)" stroke-width="5"/>
    <path d="M26 114Q26 104 40 104H181Q196 104 196 121V174H26Z" fill="var(--fg)"/>
    <path d="M17 136Q17 129 26 129H43V155H179V129H196Q205 129 205 138V177H17Z" fill="var(--mute)"/>
    <path d="M45 133L77 115L93 146L58 151Z" fill="var(--ac2)"/>
    <path d="M141 118L169 123L163 150L133 144Z" fill="var(--ac)"/>
    <path d="M274 106L318 101L333 135L323 166H277L262 135Z" fill="var(--ac)"/>
    <path d="M274 154L267 181M318 154L326 181" stroke="var(--fg)" stroke-width="4"/>
    <path d="M198 0V42" stroke="var(--fg)" stroke-width="2"/>
    <path d="M181 42H215L235 79L220 86L205 79L190 86L175 79L160 86Z" fill="var(--ac)"/>
    <path d="M181 42L175 79L190 86L193 42M204 42L205 79L220 86L215 42" fill="var(--ac2)"/>
    <path d="M185 183H254M193 183L190 207M246 183L249 207" stroke="var(--fg)" stroke-width="5"/>
  </svg>
  <section style="position:absolute;top:447px;left:24px;display:flex;align-items:end;gap:13px">
    <span style="display:flex;width:130px;height:32px;clip-path:var(--deco)">
      <i style="flex:1;background:var(--fg)"></i><i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--ac2)"></i><i style="flex:1;background:var(--tint)"></i><i style="flex:1;background:var(--card)"></i>
    </span>
    <span style="font-size:13px;color:var(--mute)">Beispiel · Wohnzimmer</span>
  </section>
  <section style="position:absolute;top:505px;left:24px;right:24px;font-size:18px;line-height:1.43">
    Ein Foto genügt. Du siehst, was bleiben kann, was du ändern kannst und was es ungefähr kostet.
  </section>
  <section style="position:absolute;left:24px;right:24px;top:611px">
    <a role="button" style="display:flex;align-items:center;justify-content:center;gap:13px;height:60px;background:var(--ac);color:var(--onac);border-radius:var(--radius);font-weight:700;font-size:18px">
      <svg width="28" height="25" viewBox="0 0 28 25">
        <path d="M2 7H7L10 3H18L21 7H26V22H2Z" stroke="var(--onac)" stroke-width="2" fill="none"/>
        <circle cx="14" cy="14" r="5" stroke="var(--onac)" stroke-width="2" fill="none"/>
      </svg>
      Zimmer fotografieren
    </a>
    <a role="button" style="display:block;padding:15px 0;text-align:center;font-weight:650;text-decoration:underline;text-underline-offset:5px">Vorhandenes Foto auswählen</a>
  </section>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:97px;background:var(--card);border-top:var(--bw) solid var(--line);display:flex;text-align:center;font-size:13px;font-weight:650">
    <span style="flex:1;color:var(--ac);border-top:4px solid var(--ac);padding-top:10px">
      <svg viewBox="0 0 30 28" width="30" height="28" style="display:block;margin:0 auto 4px"><path d="M15 1V6M9 6H21L28 21L22 25L15 21L8 25L2 21Z" fill="none" stroke="var(--ac)" stroke-width="2"/><path d="M12 6L8 25M18 6L22 25" stroke="var(--ac)" stroke-width="2"/></svg>
      Start
    </span>
    <span style="flex:1;padding-top:14px">
      <svg viewBox="0 0 30 28" width="30" height="28" style="display:block;margin:0 auto 4px"><path d="M3 24V5L15 2V21ZM15 2L27 6V25L15 21M8 12H11" fill="none" stroke="var(--fg)" stroke-width="2"/></svg>
      Meine Räume
    </span>
    <span style="flex:1;padding-top:14px">
      <svg viewBox="0 0 30 28" width="30" height="28" style="display:block;margin:0 auto 4px"><path d="M9 8L12 3H19L22 8L19 14H12ZM3 26L7 19L15 17L23 19L27 26Z" fill="none" stroke="var(--fg)" stroke-width="2"/></svg>
      Profil
    </span>
  </nav>
</div>
```

### Startseite – A2 – Das offene Wohnprojekt

Anstelle eines gleichbleibenden Werkzeugkatalogs richtet sich die Startseite an Wiederkehrende und macht den nächsten konkreten Einrichtungsschritt zum Hauptelement.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <section style="position:absolute;top:0;left:0;right:0;height:354px;background:var(--fg);color:var(--card)">
    <header style="position:absolute;top:46px;left:23px;right:23px;display:flex;align-items:center">
      <svg width="36" height="40" viewBox="0 0 46 48" style="margin-right:9px">
        <path d="M23 0V10" stroke="var(--card)" stroke-width="2"/>
        <path d="M13 10H33L45 34L36 39L27 34L18 39L9 34L1 39Z" fill="var(--ac2)"/>
        <path d="M13 10L9 34L18 39L20 10M26 10L27 34L36 39L33 10" fill="var(--ac)"/>
        <path d="M19 43H28" stroke="var(--card)" stroke-width="3"/>
      </svg>
      <span style="font:var(--hw) 27px/1 var(--font-head)">Wohnidee</span>
      <span style="margin-left:auto;display:flex;align-items:center;gap:9px;font-weight:650">Menü
        <svg width="23" height="20" viewBox="0 0 23 20"><path d="M1 3H22M6 10H22M1 17H22" stroke="var(--card)" stroke-width="2.5"/></svg>
      </span>
    </header>
    <span style="position:absolute;top:124px;left:24px;color:var(--ac2);font-weight:700;letter-spacing:1.4px;font-size:12px">DEIN WOHNZIMMER</span>
    <span style="position:absolute;top:154px;left:24px;font:var(--hw) 41px/1.06 var(--font-head);letter-spacing:-1px">Die Leseecke<br>nimmt Form an.</span>
    <svg width="202" height="97" viewBox="0 0 202 97" style="position:absolute;right:0;bottom:0">
      <path d="M105 0H202V97H105Z" fill="var(--tint)"/>
      <path d="M111 0H188V81H111Z" fill="var(--card)"/>
      <path d="M148 0V81M111 41H188" stroke="var(--line)" stroke-width="3"/>
      <path d="M23 73L68 49L139 69L113 97H8Z" fill="var(--mute)"/>
      <path d="M68 26L112 20L134 47L127 73H71L55 45Z" fill="var(--ac)"/>
      <path d="M73 72L68 89M121 72L127 89" stroke="var(--ac2)" stroke-width="4"/>
      <path d="M29 7V77M16 77H42M18 9H40L51 29L42 33L32 29L22 33L8 29Z" fill="var(--ac2)" stroke="var(--ac2)" stroke-width="2"/>
    </svg>
    <span style="position:absolute;left:24px;bottom:29px;font-size:15px">2 von 4 Schritten<br>erledigt</span>
  </section>
  <section style="position:absolute;top:354px;left:24px;width:173px;height:29px;display:flex;clip-path:var(--deco)">
    <i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--ac2)"></i><i style="flex:1;background:var(--tint)"></i><i style="flex:1;background:var(--mute)"></i><i style="flex:1;background:var(--fg)"></i>
  </section>
  <section style="position:absolute;top:412px;left:24px;right:24px">
    <span style="font-size:14px;font-weight:700;color:var(--ac)">ALS NÄCHSTES · 03</span>
    <span style="display:block;margin-top:9px;font:var(--hw) 32px/1.12 var(--font-head)">Teppich auslegen</span>
    <span style="display:block;margin-top:12px;line-height:1.5">Die Vorderbeine des Sessels auf den Teppich stellen. So wirkt die Ecke zusammenhängend.</span>
    <span style="display:flex;justify-content:space-between;align-items:center;margin-top:19px;padding-top:15px;border-top:var(--bw) solid var(--line)">
      <span>Geschätzte Kosten</span>
      <strong style="font:var(--hw) 23px/1 var(--font-head)">140–220 €</strong>
    </span>
    <a role="button" style="display:flex;justify-content:space-between;align-items:center;padding:0 19px;height:55px;background:var(--ac);color:var(--onac);border-radius:var(--radius);margin-top:24px;font-weight:700">
      Fahrplan fortsetzen
      <svg width="26" height="20" viewBox="0 0 26 20"><path d="M1 10H24M15 2L24 10L15 18" fill="none" stroke="var(--onac)" stroke-width="2"/></svg>
    </a>
  </section>
  <section style="position:absolute;left:24px;right:24px;bottom:43px;border-top:2px solid var(--fg);padding-top:17px">
    <span style="display:flex;align-items:center;gap:12px;font-weight:700;font-size:18px">
      <svg width="28" height="27" viewBox="0 0 28 27"><path d="M2 8H7L10 4H18L21 8H26V24H2Z" stroke="var(--fg)" stroke-width="2" fill="none"/><circle cx="14" cy="16" r="5" stroke="var(--fg)" stroke-width="2" fill="none"/></svg>
      Neues Zimmer fotografieren
    </span>
    <span style="display:block;margin:7px 0 0 40px;font-size:14px;color:var(--mute)">Noch 2 Vorschläge gratis</span>
  </section>
</div>
```

### Stil und Budget – A1 – Die Stilberatung

Anstelle eines dreispaltigen Bilderrasters verbindet eine typografische Stilauswahl mit charakteristischen Möbelzeichnungen die Gestaltungsrichtung direkt mit dem verfügbaren Budget.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:49px;left:23px;right:23px;display:flex;justify-content:space-between;align-items:center">
    <span style="display:flex;gap:9px;align-items:center;font-weight:650">
      <svg width="21" height="20" viewBox="0 0 21 20"><path d="M20 10H2L10 2M2 10L10 18" fill="none" stroke="var(--fg)" stroke-width="2"/></svg>
      Foto
    </span>
    <span style="font-size:14px;color:var(--mute)">Wohnzimmer</span>
  </header>
  <section style="position:absolute;top:105px;left:24px;right:24px">
    <span style="font:var(--hw) 37px/1.08 var(--font-head);letter-spacing:-1px">Wie möchtest<br>du wohnen?</span>
    <span style="display:flex;justify-content:space-between;align-items:center;margin-top:29px;padding-bottom:11px">
      <strong>Einrichtungsstil</strong>
      <span style="color:var(--ac);font-size:15px;font-weight:650;text-decoration:underline;text-underline-offset:4px">Alle 16 Stile</span>
    </span>
    <article style="display:flex;align-items:center;background:var(--tint);border-left:5px solid var(--ac);height:89px;padding:0 13px 0 9px">
      <svg width="81" height="64" viewBox="0 0 81 64">
        <path d="M9 43L6 57M67 43L72 57M4 24H74V44H4Z" stroke="var(--fg)" stroke-width="3" fill="var(--ac2)"/>
        <path d="M27 25V44M51 25V44" stroke="var(--fg)" stroke-width="2"/>
        <path d="M51 17L57 6L67 17V24H51Z" fill="var(--ac)"/>
        <path d="M12 16H33V23H12Z" fill="var(--fg)"/>
      </svg>
      <span style="margin-left:8px;flex:1">
        <strong style="font:var(--hw) 21px/1.15 var(--font-head)">Mid-Century</strong>
        <span style="display:block;font-size:13px;margin-top:5px">Holz, klare Linien, Farbe</span>
      </span>
      <svg width="24" height="24" viewBox="0 0 24 24"><path d="M3 12L9 18L21 5" fill="none" stroke="var(--ac)" stroke-width="3"/></svg>
    </article>
    <article style="display:flex;align-items:center;height:70px;padding-left:12px;border-bottom:var(--bw) solid var(--line)">
      <svg width="81" height="54" viewBox="0 0 81 54">
        <path d="M9 38V17Q9 10 18 10H63Q72 10 72 17V38ZM14 38V47M67 38V47" fill="var(--card)" stroke="var(--fg)" stroke-width="2"/>
        <path d="M9 29H72M40 11V29" stroke="var(--line)" stroke-width="2"/>
        <path d="M15 24L21 13L35 20L30 29Z" fill="var(--tint)"/>
      </svg>
      <span style="margin-left:8px;font:var(--hw) 20px/1 var(--font-head)">Skandinavisch</span>
    </article>
    <article style="display:flex;align-items:center;height:70px;padding-left:12px;border-bottom:var(--bw) solid var(--line)">
      <svg width="81" height="54" viewBox="0 0 81 54">
        <path d="M8 32H73M15 32V44M66 32V44" fill="none" stroke="var(--fg)" stroke-width="4"/>
        <path d="M27 14Q19 25 30 31H45Q54 25 47 14Z" fill="var(--ac2)"/>
        <path d="M37 15L31 3M37 15L43 4" stroke="var(--mute)" stroke-width="2"/>
      </svg>
      <span style="margin-left:8px;font:var(--hw) 20px/1 var(--font-head)">Japandi</span>
    </article>
  </section>
  <section style="position:absolute;top:521px;left:24px;right:24px">
    <span style="font:var(--hw) 27px/1.1 var(--font-head)">Dein Budget</span>
    <span style="display:flex;align-items:center;justify-content:space-between;margin-top:13px;border-bottom:2px solid var(--fg);padding-bottom:8px">
      <strong style="font:var(--hw) 38px/1 var(--font-head);font-variant-numeric:tabular-nums">400 €</strong>
      <span style="font-size:15px;font-weight:650;color:var(--ac)">Betrag ändern</span>
    </span>
    <span style="display:block;color:var(--mute);font-size:15px;margin-top:13px;line-height:1.45">Für alle neuen Möbel und Accessoires zusammen. Die Preise sind Schätzungen.</span>
  </section>
  <section style="position:absolute;bottom:37px;left:24px;right:24px">
    <a role="button" style="display:flex;align-items:center;justify-content:space-between;padding:0 20px;height:58px;border-radius:var(--radius);background:var(--ac);color:var(--onac);font-weight:700;font-size:17px">
      Vorschlag erstellen
      <svg width="25" height="20" viewBox="0 0 25 20"><path d="M1 10H23M15 2L23 10L15 18" fill="none" stroke="var(--onac)" stroke-width="2"/></svg>
    </a>
    <span style="display:block;margin-top:10px;text-align:center;color:var(--mute);font-size:13px">Verwendet 1 von 3 Gratisvorschlägen</span>
  </section>
</div>
```

### Stil und Budget – A2 – Erst der finanzielle Rahmen

Der Entwurf beginnt mit der finanziellen Grenze und zeigt anschließend jeweils einen ausführlich erklärten Stil als große Wohnszene statt eines separaten Assistentenschritts mit neun Miniaturen.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:48px;left:24px;right:24px;display:flex;align-items:center;justify-content:space-between">
    <span style="display:flex;gap:9px;align-items:center;font-weight:650">
      <svg width="22" height="20" viewBox="0 0 22 20"><path d="M21 10H2L10 2M2 10L10 18" fill="none" stroke="var(--fg)" stroke-width="2"/></svg>
      Zurück
    </span>
    <span style="font-size:14px">Wohnzimmer</span>
  </header>
  <section style="position:absolute;top:100px;left:0;right:34px;background:var(--tint);padding:24px 24px 22px;border-radius:var(--radius)">
    <span style="font:var(--hw) 25px/1.1 var(--font-head)">Was darf es kosten?</span>
    <span style="display:flex;align-items:end;margin-top:11px;gap:15px">
      <strong style="font:var(--hw) 52px/1 var(--font-head);letter-spacing:-2px">400 €</strong>
      <span style="font-weight:650;color:var(--ac);padding-bottom:5px;text-decoration:underline;text-underline-offset:4px">Eigener Betrag</span>
    </span>
    <span style="display:flex;gap:9px;margin-top:18px;font-weight:650;font-size:15px">
      <span style="padding:9px 15px;border:var(--bw) solid var(--mute)">200 €</span>
      <span style="padding:10px 16px;background:var(--fg);color:var(--card);border-radius:var(--radius)">400 €</span>
      <span style="padding:9px 15px;border:var(--bw) solid var(--mute)">800 €</span>
    </span>
  </section>
  <section style="position:absolute;top:330px;left:24px;right:24px;display:flex;justify-content:space-between;align-items:baseline">
    <strong style="font:var(--hw) 28px/1 var(--font-head)">Dein Wohnstil</strong>
    <span style="font-size:14px;font-weight:650;color:var(--ac);text-decoration:underline;text-underline-offset:4px">Alle 16 ansehen</span>
  </section>
  <svg width="342" height="190" viewBox="0 0 342 190" style="position:absolute;left:24px;top:377px">
    <path d="M0 0H342V190H0Z" fill="var(--ac2)"/>
    <path d="M0 143H342V190H0Z" fill="var(--tint)"/>
    <path d="M0 0H114V143H0Z" fill="var(--card)"/>
    <path d="M54 0V143M0 71H114" stroke="var(--line)" stroke-width="4"/>
    <path d="M133 18H206V86H133Z" fill="var(--fg)"/>
    <path d="M138 23H201V81H138Z" fill="var(--bg)"/>
    <circle cx="170" cy="52" r="22" fill="var(--ac)"/>
    <path d="M107 111H258V143H107Z" fill="var(--fg)"/>
    <path d="M114 144L109 159M251 144L256 159" stroke="var(--fg)" stroke-width="4"/>
    <path d="M157 111V143M209 111V143" stroke="var(--line)" stroke-width="2"/>
    <path d="M151 106L138 89L162 88L158 106Z" fill="var(--ac)"/>
    <path d="M22 160L125 144L284 163L252 187H41Z" fill="var(--card)"/>
    <path d="M24 72L77 62L101 93L90 138H38L15 111Z" fill="var(--ac)"/>
    <path d="M39 136L31 161M84 136L94 161" stroke="var(--fg)" stroke-width="5"/>
    <path d="M272 0V41" stroke="var(--fg)" stroke-width="2"/>
    <path d="M255 41H289L310 78L295 85L280 78L265 85L250 78L235 85Z" fill="var(--fg)"/>
    <path d="M255 41L250 78L265 85L267 41M278 41L280 78L295 85L289 41" fill="var(--tint)"/>
    <path d="M120 155H193M132 155L126 177M181 155L188 177" stroke="var(--mute)" stroke-width="5"/>
  </svg>
  <section style="position:absolute;top:581px;left:24px;right:24px">
    <span style="display:flex;align-items:center;justify-content:space-between">
      <span style="font:var(--hw) 29px/1 var(--font-head)">Mid-Century</span>
      <span style="display:flex;align-items:center;gap:17px">
        <svg width="22" height="24" viewBox="0 0 22 24"><path d="M17 3L5 12L17 21" stroke="var(--fg)" stroke-width="2" fill="none"/></svg>
        <span style="font-size:14px;font-variant-numeric:tabular-nums">3 / 16</span>
        <svg width="22" height="24" viewBox="0 0 22 24"><path d="M5 3L17 12L5 21" stroke="var(--fg)" stroke-width="2" fill="none"/></svg>
      </span>
    </span>
    <span style="display:block;margin-top:12px;line-height:1.5">Warmes Holz, schlanke Möbelfüße und einzelne kräftige Farben.</span>
  </section>
  <section style="position:absolute;bottom:36px;left:24px;right:24px">
    <a role="button" style="display:block;text-align:center;padding:18px 8px;background:var(--ac);color:var(--onac);font-weight:700;font-size:17px;border-radius:var(--radius)">Mit diesem Stil planen</a>
    <span style="display:block;text-align:center;margin-top:11px;color:var(--mute);font-size:13px">1 Gratisvorschlag · Preise geschätzt</span>
  </section>
</div>
```

### Ergebnis – A1 – Der Einrichtungszettel

Das Ergebnis ist ein nachvollziehbarer Einrichtungsplan mit Bestand, Farbkarte, Einzelkosten und Budgetspanne statt eines bildschirmfüllenden Vorher-nachher-Vergleichs.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:48px;left:23px;right:23px;display:flex;justify-content:space-between;align-items:center">
    <span style="display:flex;gap:9px;align-items:center;font-weight:650">
      <svg width="21" height="20" viewBox="0 0 21 20"><path d="M20 10H2L10 2M2 10L10 18" stroke="var(--fg)" stroke-width="2" fill="none"/></svg>
      Ändern
    </span>
    <span style="font-size:14px;color:var(--mute)">Wohnzimmer · Mid-Century</span>
  </header>
  <section style="position:absolute;top:99px;left:24px;right:24px">
    <span style="font:var(--hw) 37px/1.08 var(--font-head);letter-spacing:-1px">Eine Leseecke<br>am Fenster</span>
    <article style="margin-top:20px;padding:12px 0 12px 15px;border-left:4px solid var(--ac)">
      <strong style="font-size:15px;color:var(--ac)">Das bleibt</strong>
      <span style="display:block;margin-top:3px">Sofa, Sessel und Beistelltisch.</span>
    </article>
    <span style="display:block;margin-top:21px;font-size:15px;font-weight:700">Deine fünf Farben</span>
    <span style="display:flex;height:47px;margin-top:9px;clip-path:var(--deco)">
      <i style="flex:1;background:var(--card)"></i><i style="flex:1;background:var(--tint)"></i><i style="flex:1;background:var(--ac2)"></i><i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--fg)"></i>
    </span>
    <span style="display:flex;text-align:center;font-size:12px;margin-top:5px">
      <span style="flex:1">Papier</span><span style="flex:1">Flieder</span><span style="flex:1">Honig</span><span style="flex:1">Beere</span><span style="flex:1">Tinte</span>
    </span>
  </section>
  <section style="position:absolute;top:393px;left:24px;right:24px">
    <span style="display:flex;justify-content:space-between;align-items:baseline;padding-bottom:10px;border-bottom:2px solid var(--fg)">
      <strong style="font:var(--hw) 24px/1.1 var(--font-head)">Vier Änderungen</strong>
      <span style="color:var(--mute);font-size:13px">Schätzung</span>
    </span>
    <article style="display:flex;align-items:center;gap:10px;height:45px;border-bottom:var(--bw) solid var(--line)">
      <strong style="color:var(--ac);font:var(--hw) 19px/1 var(--font-head)">01</strong>
      <span style="flex:1;font-size:15px">Sessel ans Fenster drehen</span>
      <strong style="font-size:15px">0 €</strong>
    </article>
    <article style="display:flex;align-items:center;gap:10px;height:45px;border-bottom:var(--bw) solid var(--line)">
      <strong style="color:var(--ac);font:var(--hw) 19px/1 var(--font-head)">02</strong>
      <span style="flex:1;font-size:15px">Stehleuchte aufstellen</span>
      <strong style="font-size:15px">65–95 €</strong>
    </article>
    <article style="display:flex;align-items:center;gap:10px;height:45px;border-bottom:var(--bw) solid var(--line)">
      <strong style="color:var(--ac);font:var(--hw) 19px/1 var(--font-head)">03</strong>
      <span style="flex:1;font-size:15px">Teppich auslegen</span>
      <strong style="font-size:15px">140–220 €</strong>
    </article>
    <article style="display:flex;align-items:center;gap:10px;height:45px">
      <strong style="color:var(--ac);font:var(--hw) 19px/1 var(--font-head)">04</strong>
      <span style="flex:1;font-size:15px">Zwei Kissen ergänzen</span>
      <strong style="font-size:15px">30–50 €</strong>
    </article>
  </section>
  <section style="position:absolute;top:631px;left:24px;right:24px">
    <span style="display:flex;justify-content:space-between;align-items:baseline">
      <span style="font-weight:650">Gesamtschätzung</span>
      <strong style="font:var(--hw) 27px/1 var(--font-head)">235–365 €</strong>
    </span>
    <span style="display:flex;height:13px;margin-top:13px;background:var(--line)">
      <i style="width:58.75%;background:var(--fg)"></i>
      <i style="width:32.5%;background:var(--ac2)"></i>
    </span>
    <span style="display:flex;justify-content:space-between;color:var(--mute);font-size:13px;margin-top:7px">
      <span>0 €</span><span>Budget: 400 €</span>
    </span>
  </section>
  <a role="button" style="position:absolute;left:24px;right:24px;bottom:38px;background:var(--ac);color:var(--onac);border-radius:var(--radius);height:58px;display:flex;justify-content:space-between;align-items:center;padding:0 20px;font-size:17px;font-weight:700">
    Als Fahrplan übernehmen
    <svg width="25" height="20" viewBox="0 0 25 20"><path d="M1 10H23M15 2L23 10L15 18" fill="none" stroke="var(--onac)" stroke-width="2"/></svg>
  </a>
</div>
```

### Ergebnis – A2 – Die Kostenentscheidung

Während der Marktführer die Qualität eines erzeugten Bildes in den Mittelpunkt stellt, visualisiert diese Variante zuerst die finanzielle Machbarkeit und ordnet die Einrichtungsschritte den Kostenanteilen zu.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <section style="position:absolute;top:0;left:0;right:0;height:302px;background:var(--fg);color:var(--card)">
    <header style="position:absolute;top:48px;left:24px;right:24px;display:flex;align-items:center;justify-content:space-between">
      <span style="display:flex;align-items:center;gap:9px">
        <svg width="21" height="20" viewBox="0 0 21 20"><path d="M20 10H2L10 2M2 10L10 18" fill="none" stroke="var(--card)" stroke-width="2"/></svg>
        Zurück
      </span>
      <span style="font-size:14px;color:var(--tint)">Wohnzimmer</span>
    </header>
    <span style="position:absolute;left:24px;top:99px;font-size:15px;font-weight:650;color:var(--ac2)">Deine Leseecke · geschätzt</span>
    <span style="position:absolute;left:24px;top:126px;font:var(--hw) 48px/1 var(--font-head);letter-spacing:-1.5px">235–365 €</span>
    <span style="position:absolute;left:24px;top:190px;right:24px;font-size:15px">Bis zur Budgetgrenze von 400 € bleiben bei der oberen Schätzung noch 35 €.</span>
    <span style="position:absolute;left:24px;right:24px;top:246px;height:17px;display:flex">
      <i style="width:23.75%;background:var(--ac2)"></i>
      <i style="width:55%;background:var(--tint)"></i>
      <i style="width:12.5%;background:var(--ac)"></i>
      <i style="width:8.75%;background:var(--mute)"></i>
    </span>
    <span style="position:absolute;left:24px;right:24px;top:270px;display:flex;justify-content:space-between;font-size:12px;color:var(--tint)">
      <span>Obere Schätzpreise</span><span>400 €</span>
    </span>
  </section>
  <section style="position:absolute;top:329px;left:24px;right:24px">
    <span style="font:var(--hw) 27px/1.1 var(--font-head)">Das kannst du behalten</span>
    <span style="display:block;margin-top:9px">Sofa, Sessel und Beistelltisch.</span>
    <span style="display:flex;align-items:center;margin-top:17px;gap:11px;padding-bottom:16px;border-bottom:var(--bw) solid var(--line)">
      <strong style="font:var(--hw) 22px/1 var(--font-head);color:var(--ac)">01</strong>
      <span style="flex:1">Sessel ans Fenster drehen</span>
      <strong>0 €</strong>
    </span>
    <span style="display:block;margin-top:21px;font:var(--hw) 25px/1.1 var(--font-head)">Dafür lohnt sich der Kauf</span>
    <article style="display:flex;align-items:center;margin-top:14px;gap:11px">
      <span style="width:6px;height:32px;background:var(--ac2)"></span>
      <strong style="font-size:14px">02</strong>
      <span style="flex:1;font-size:15px">Stehleuchte</span>
      <strong style="font-variant-numeric:tabular-nums">65–95 €</strong>
    </article>
    <article style="display:flex;align-items:center;margin-top:9px;gap:11px">
      <span style="width:6px;height:42px;background:var(--tint)"></span>
      <strong style="font-size:14px">03</strong>
      <span style="flex:1;font-size:15px">Teppich<br><span style="color:var(--mute);font-size:13px">160 × 230 cm</span></span>
      <strong style="font-variant-numeric:tabular-nums">140–220 €</strong>
    </article>
    <article style="display:flex;align-items:center;margin-top:9px;gap:11px">
      <span style="width:6px;height:32px;background:var(--ac)"></span>
      <strong style="font-size:14px">04</strong>
      <span style="flex:1;font-size:15px">Zwei Kissen</span>
      <strong style="font-variant-numeric:tabular-nums">30–50 €</strong>
    </article>
  </section>
  <section style="position:absolute;left:24px;right:24px;top:653px;display:flex;align-items:center;gap:14px">
    <span style="display:flex;width:135px;height:47px;clip-path:var(--deco)">
      <i style="flex:1;background:var(--card)"></i><i style="flex:1;background:var(--tint)"></i><i style="flex:1;background:var(--ac2)"></i><i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--fg)"></i>
    </span>
    <span style="font-size:13px;line-height:1.5"><strong>Farbkarte</strong><br>Papier, Flieder, Honig,<br>Beere und Tinte</span>
  </section>
  <a role="button" style="position:absolute;bottom:38px;left:24px;right:24px;height:58px;background:var(--ac);color:var(--onac);display:flex;align-items:center;justify-content:center;font-weight:700;font-size:17px;border-radius:var(--radius)">Diese vier Schritte übernehmen</a>
</div>
```

### Menüleiste – A1 – Die drei Wohnbereiche

Drei beschriftete Ziele mit eigens gezeichneten Faltensymbolen und einer durchgehenden aktiven Oberkante ersetzen die vier gleichgewichteten Werkzeug- und Entdeckungsbereiche des Marktführers.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:53px;left:24px;right:24px;display:flex;justify-content:space-between;align-items:center">
    <span style="font:var(--hw) 34px/1 var(--font-head)">Meine Räume</span>
    <svg width="32" height="35" viewBox="0 0 46 48">
      <path d="M23 0V10" stroke="var(--fg)" stroke-width="2"/>
      <path d="M13 10H33L45 34L36 39L27 34L18 39L9 34L1 39Z" fill="var(--ac)"/>
      <path d="M13 10L9 34L18 39L20 10M26 10L27 34L36 39L33 10" fill="var(--ac2)"/>
    </svg>
  </header>
  <section style="position:absolute;top:130px;left:24px;right:24px">
    <span style="font-size:13px;letter-spacing:1.2px;font-weight:700;color:var(--ac)">ZULETZT GEÖFFNET</span>
    <span style="display:block;margin-top:9px;font:var(--hw) 30px/1.1 var(--font-head)">Wohnzimmer</span>
    <svg width="342" height="168" viewBox="0 0 342 168" style="display:block;margin-top:17px">
      <path d="M0 0H342V168H0Z" fill="var(--tint)"/>
      <path d="M0 133H342V168H0Z" fill="var(--ac2)"/>
      <path d="M204 0H324V125H204Z" fill="var(--card)"/>
      <path d="M264 0V125M204 60H324" stroke="var(--line)" stroke-width="4"/>
      <path d="M13 70H162V132H13Z" fill="var(--fg)"/>
      <path d="M4 96H24V113H152V96H173V135H4Z" fill="var(--mute)"/>
      <path d="M27 81L52 73L62 107L34 111Z" fill="var(--ac2)"/>
      <path d="M36 135V149M141 135V149" stroke="var(--fg)" stroke-width="4"/>
      <path d="M219 68L264 58L291 92L279 123H235L208 98Z" fill="var(--ac)"/>
      <path d="M235 122L229 146M275 122L281 146" stroke="var(--fg)" stroke-width="4"/>
      <path d="M175 0V28" stroke="var(--fg)" stroke-width="2"/>
      <path d="M159 28H191L208 63L194 69L180 63L166 69L152 63L140 69Z" fill="var(--ac)"/>
      <path d="M159 28L152 63L166 69L170 28M180 28V63L194 69L191 28" fill="var(--ac2)"/>
    </svg>
    <span style="display:flex;justify-content:space-between;align-items:baseline;margin-top:21px">
      <strong>2 von 4 Schritten</strong><span style="color:var(--mute);font-size:14px">400 € Budget</span>
    </span>
    <span style="display:flex;gap:5px;height:9px;margin-top:12px">
      <i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--line)"></i><i style="flex:1;background:var(--line)"></i>
    </span>
    <span style="display:block;margin-top:24px;color:var(--mute);font-size:14px">Als Nächstes</span>
    <strong style="display:block;margin-top:4px;font:var(--hw) 26px/1.1 var(--font-head)">Teppich auslegen</strong>
    <a role="button" style="display:flex;align-items:center;gap:14px;margin-top:20px;color:var(--ac);font-weight:700">
      Zum Fahrplan
      <svg width="25" height="20" viewBox="0 0 25 20"><path d="M1 10H23M15 2L23 10L15 18" fill="none" stroke="var(--ac)" stroke-width="2"/></svg>
    </a>
  </section>
  <section style="position:absolute;left:24px;right:24px;bottom:137px;border-top:var(--bw) solid var(--line);padding-top:18px;display:flex;justify-content:space-between;align-items:center">
    <span style="font-weight:650">Alle drei Räume anzeigen</span>
    <svg width="21" height="20" viewBox="0 0 21 20"><path d="M5 2L15 10L5 18" stroke="var(--fg)" stroke-width="2" fill="none"/></svg>
  </section>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:97px;background:var(--card);border-top:var(--bw) solid var(--line);display:flex;text-align:center;font-size:13px;font-weight:650">
    <span style="flex:1;padding-top:14px">
      <svg viewBox="0 0 30 28" width="30" height="28" style="display:block;margin:0 auto 4px"><path d="M15 1V6M9 6H21L28 21L22 25L15 21L8 25L2 21Z" fill="none" stroke="var(--fg)" stroke-width="2"/><path d="M12 6L8 25M18 6L22 25" stroke="var(--fg)" stroke-width="2"/></svg>
      Start
    </span>
    <span style="flex:1;color:var(--ac);border-top:4px solid var(--ac);padding-top:10px">
      <svg viewBox="0 0 30 28" width="30" height="28" style="display:block;margin:0 auto 4px"><path d="M3 24V5L15 2V21ZM15 2L27 6V25L15 21M8 12H11" fill="none" stroke="var(--ac)" stroke-width="2"/></svg>
      Meine Räume
    </span>
    <span style="flex:1;padding-top:14px">
      <svg viewBox="0 0 30 28" width="30" height="28" style="display:block;margin:0 auto 4px"><path d="M9 8L12 3H19L22 8L19 14H12ZM3 26L7 19L15 17L23 19L27 26Z" fill="none" stroke="var(--fg)" stroke-width="2"/></svg>
      Profil
    </span>
  </nav>
</div>
```

### Menüleiste – A2 – Das ausklappbare Inhaltsverzeichnis

Eine obere Menüleiste öffnet ein typografisches Inhaltsverzeichnis mit direktem Zugriff auf das laufende Wohnprojekt statt einer permanenten unteren Symbolleiste.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <section style="position:absolute;top:0;left:0;right:0;height:580px;background:var(--fg);color:var(--card)">
    <header style="position:absolute;top:46px;left:23px;right:23px;display:flex;align-items:center">
      <svg width="36" height="40" viewBox="0 0 46 48" style="margin-right:9px">
        <path d="M23 0V10" stroke="var(--card)" stroke-width="2"/>
        <path d="M13 10H33L45 34L36 39L27 34L18 39L9 34L1 39Z" fill="var(--ac2)"/>
        <path d="M13 10L9 34L18 39L20 10M26 10L27 34L36 39L33 10" fill="var(--ac)"/>
        <path d="M19 43H28" stroke="var(--card)" stroke-width="3"/>
      </svg>
      <span style="font:var(--hw) 27px/1 var(--font-head)">Wohnidee</span>
      <span style="margin-left:auto;display:flex;align-items:center;gap:9px;font-weight:650">Schließen
        <svg width="23" height="23" viewBox="0 0 23 23"><path d="M3 3L20 20M20 3L3 20" stroke="var(--card)" stroke-width="2"/></svg>
      </span>
    </header>
    <nav style="position:absolute;top:137px;left:24px;right:24px">
      <a role="button" style="display:flex;align-items:center;height:76px;border-bottom:var(--bw) solid var(--mute);color:var(--ac2)">
        <svg width="30" height="30" viewBox="0 0 30 30"><path d="M3 15H26M17 6L26 15L17 24" stroke="var(--ac2)" stroke-width="2.5" fill="none"/></svg>
        <span style="font:var(--hw) 36px/1 var(--font-head);margin-left:13px">Start</span>
        <span style="margin-left:auto;font-size:13px">Hier bist du</span>
      </a>
      <a role="button" style="display:flex;align-items:center;height:83px;border-bottom:var(--bw) solid var(--mute)">
        <span style="font:var(--hw) 35px/1 var(--font-head)">Meine Räume</span>
        <span style="margin-left:auto;color:var(--tint);font-size:16px">3 Räume</span>
      </a>
      <a role="button" style="display:flex;align-items:center;height:83px;border-bottom:var(--bw) solid var(--mute)">
        <span style="font:var(--hw) 35px/1 var(--font-head)">Profil</span>
        <span style="margin-left:auto;color:var(--tint);font-size:14px">Sprache &amp; Abo</span>
      </a>
    </nav>
    <section style="position:absolute;top:423px;left:24px;right:24px">
      <span style="font-size:12px;letter-spacing:1.4px;color:var(--ac2);font-weight:700">DIREKT WEITERMACHEN</span>
      <span style="display:flex;align-items:center;justify-content:space-between;margin-top:13px">
        <strong style="font:var(--hw) 23px/1.15 var(--font-head)">Fahrplan Wohnzimmer</strong>
        <svg width="24" height="20" viewBox="0 0 24 20"><path d="M1 10H22M14 2L22 10L14 18" stroke="var(--card)" fill="none" stroke-width="2"/></svg>
      </span>
      <span style="display:flex;gap:5px;margin-top:17px;width:194px;height:8px">
        <i style="flex:1;background:var(--ac2)"></i><i style="flex:1;background:var(--ac2)"></i><i style="flex:1;background:var(--mute)"></i><i style="flex:1;background:var(--mute)"></i>
      </span>
      <span style="display:block;font-size:14px;color:var(--tint);margin-top:10px">2 von 4 Schritten erledigt</span>
    </section>
  </section>
  <section style="position:absolute;left:0;right:0;top:579px;height:39px;display:flex;clip-path:var(--deco)">
    <i style="flex:1;background:var(--ac2)"></i><i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--tint)"></i><i style="flex:1;background:var(--mute)"></i><i style="flex:1;background:var(--fg)"></i>
  </section>
  <section style="position:absolute;top:662px;left:24px;right:24px">
    <span style="font:var(--hw) 27px/1.1 var(--font-head)">Ein weiteres Zimmer?</span>
    <a role="button" style="display:flex;align-items:center;gap:12px;margin-top:20px;padding:15px 19px;background:var(--ac);color:var(--onac);font-weight:700;border-radius:var(--radius)">
      <svg width="26" height="25" viewBox="0 0 28 25"><path d="M2 7H7L10 3H18L21 7H26V22H2Z" stroke="var(--onac)" stroke-width="2" fill="none"/><circle cx="14" cy="14" r="5" stroke="var(--onac)" stroke-width="2" fill="none"/></svg>
      Zimmer fotografieren
    </a>
    <span style="display:block;margin-top:12px;color:var(--mute);font-size:14px">Noch 2 Vorschläge gratis</span>
  </section>
</div>
```

### Meine Räume – A1 – Das Wohnverzeichnis

Statt einer Galerie gleich großer Ergebnisbilder zeigt ein nach Arbeitsstand gegliedertes Raumverzeichnis die offenen Aufgaben, den Fortschritt und den jeweiligen Kostenrahmen.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:51px;left:24px;right:24px;display:flex;align-items:center;justify-content:space-between">
    <span style="font:var(--hw) 35px/1 var(--font-head);letter-spacing:-1px">Meine Räume</span>
    <span style="display:flex;align-items:center;gap:7px;color:var(--ac);font-weight:700">
      <svg width="19" height="19" viewBox="0 0 19 19"><path d="M1 9.5H18M9.5 1V18" stroke="var(--ac)" stroke-width="2"/></svg>
      Neu
    </span>
  </header>
  <section style="position:absolute;top:119px;left:24px;right:24px">
    <span style="display:flex;align-items:center;gap:12px;font-size:13px;font-weight:700;color:var(--ac);letter-spacing:1.2px">
      IN ARBEIT
      <i style="flex:1;height:1px;background:var(--line)"></i>
      <span style="letter-spacing:0">2 Räume</span>
    </span>
    <article style="margin-top:21px">
      <span style="display:flex;align-items:center;justify-content:space-between">
        <strong style="font:var(--hw) 30px/1.1 var(--font-head)">Wohnzimmer</strong>
        <span style="font-size:14px;font-weight:650">2 von 4</span>
      </span>
      <span style="display:flex;gap:5px;height:12px;margin-top:14px">
        <i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--line)"></i><i style="flex:1;background:var(--line)"></i>
      </span>
      <span style="display:flex;justify-content:space-between;align-items:baseline;margin-top:13px;font-size:15px">
        <span>Geschätzt: <strong>235–365 €</strong></span>
        <span>Budget 400 €</span>
      </span>
      <a role="button" style="display:flex;align-items:center;justify-content:space-between;background:var(--tint);padding:15px 14px;margin-top:18px;border-radius:var(--radius)">
        <span style="font-weight:650">Weiter: Teppich auslegen</span>
        <svg width="24" height="20" viewBox="0 0 24 20"><path d="M1 10H22M14 2L22 10L14 18" stroke="var(--fg)" stroke-width="2" fill="none"/></svg>
      </a>
    </article>
    <article style="margin-top:28px;padding-top:21px;border-top:var(--bw) solid var(--line)">
      <span style="display:flex;align-items:center;justify-content:space-between">
        <strong style="font:var(--hw) 27px/1.1 var(--font-head)">Küche</strong>
        <span style="font-size:14px;font-weight:650">1 von 3</span>
      </span>
      <span style="display:flex;gap:5px;height:10px;margin-top:13px">
        <i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--line)"></i><i style="flex:1;background:var(--line)"></i>
      </span>
      <span style="display:flex;justify-content:space-between;margin-top:13px;font-size:15px">
        <span>Geschätzt: <strong>130–190 €</strong></span><span>Budget 240 €</span>
      </span>
      <span style="display:flex;justify-content:space-between;align-items:center;margin-top:17px;color:var(--ac);font-weight:650">
        Pendelleuchte auswählen
        <svg width="23" height="20" viewBox="0 0 23 20"><path d="M1 10H21M13 2L21 10L13 18" stroke="var(--ac)" stroke-width="2" fill="none"/></svg>
      </span>
    </article>
    <span style="display:flex;align-items:center;gap:12px;margin-top:38px;font-size:13px;font-weight:700;letter-spacing:1.2px;color:var(--mute)">
      ABGESCHLOSSEN
      <i style="flex:1;height:1px;background:var(--line)"></i>
    </span>
    <article style="margin-top:19px">
      <span style="display:flex;align-items:center;justify-content:space-between">
        <strong style="font:var(--hw) 26px/1.1 var(--font-head)">Flur</strong>
        <span style="display:flex;align-items:center;gap:6px;font-size:14px;font-weight:650">
          <svg width="20" height="19" viewBox="0 0 20 19"><path d="M2 9L7 15L18 3" fill="none" stroke="var(--fg)" stroke-width="2.5"/></svg>
          3 von 3
        </span>
      </span>
      <span style="display:flex;justify-content:space-between;margin-top:11px;font-size:15px">
        <span>Geschätzt: <strong>80–110 €</strong></span><span>Budget 150 €</span>
      </span>
    </article>
  </section>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:97px;background:var(--card);border-top:var(--bw) solid var(--line);display:flex;text-align:center;font-size:13px;font-weight:650">
    <span style="flex:1;padding-top:14px">
      <svg viewBox="0 0 30 28" width="30" height="28" style="display:block;margin:0 auto 4px"><path d="M15 1V6M9 6H21L28 21L22 25L15 21L8 25L2 21Z" fill="none" stroke="var(--fg)" stroke-width="2"/><path d="M12 6L8 25M18 6L22 25" stroke="var(--fg)" stroke-width="2"/></svg>
      Start
    </span>
    <span style="flex:1;color:var(--ac);border-top:4px solid var(--ac);padding-top:10px">
      <svg viewBox="0 0 30 28" width="30" height="28" style="display:block;margin:0 auto 4px"><path d="M3 24V5L15 2V21ZM15 2L27 6V25L15 21M8 12H11" fill="none" stroke="var(--ac)" stroke-width="2"/></svg>
      Meine Räume
    </span>
    <span style="flex:1;padding-top:14px">
      <svg viewBox="0 0 30 28" width="30" height="28" style="display:block;margin:0 auto 4px"><path d="M9 8L12 3H19L22 8L19 14H12ZM3 26L7 19L15 17L23 19L27 26Z" fill="none" stroke="var(--fg)" stroke-width="2"/></svg>
      Profil
    </span>
  </nav>
</div>
```

### Meine Räume – A2 – Der Budgetvergleich

An die Stelle der bildbasierten Designsammlung tritt ein raumübergreifender Kostenvergleich mit gemeinsamer Euro-Skala, geschätzten Preisspannen und ablesbarem Arbeitsstand.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:46px;left:23px;right:23px;display:flex;align-items:center">
    <svg width="35" height="39" viewBox="0 0 46 48" style="margin-right:9px">
      <path d="M23 0V10" stroke="var(--fg)" stroke-width="2"/>
      <path d="M13 10H33L45 34L36 39L27 34L18 39L9 34L1 39Z" fill="var(--ac)"/>
      <path d="M13 10L9 34L18 39L20 10M26 10L27 34L36 39L33 10" fill="var(--ac2)"/>
    </svg>
    <span style="font:var(--hw) 26px/1 var(--font-head)">Wohnidee</span>
    <span style="margin-left:auto;display:flex;align-items:center;gap:9px;font-weight:650">Menü
      <svg width="23" height="20" viewBox="0 0 23 20"><path d="M1 3H22M6 10H22M1 17H22" stroke="var(--fg)" stroke-width="2.5"/></svg>
    </span>
  </header>
  <section style="position:absolute;top:116px;left:24px;right:24px">
    <span style="font:var(--hw) 36px/1 var(--font-head)">Meine Räume</span>
    <span style="display:block;margin-top:24px;font-size:15px;font-weight:650">Alle drei Räume zusammen</span>
    <strong style="display:block;margin-top:5px;font:var(--hw) 45px/1.08 var(--font-head);letter-spacing:-1.5px;color:var(--ac)">445–665 €</strong>
    <span style="display:block;margin-top:7px;font-size:15px">Geschätzt bei insgesamt 790 € Budget</span>
  </section>
  <section style="position:absolute;top:294px;left:24px;right:24px">
    <span style="display:flex;align-items:center;gap:14px;font-size:12px;color:var(--mute)">
      <span style="display:flex;align-items:center;gap:5px"><i style="width:15px;height:10px;background:var(--fg)"></i>Untergrenze</span>
      <span style="display:flex;align-items:center;gap:5px"><i style="width:15px;height:10px;background:var(--ac2)"></i>Preisspanne</span>
      <span style="display:flex;align-items:center;gap:5px"><i style="width:3px;height:15px;background:var(--ac)"></i>Budget</span>
    </span>
    <span style="display:flex;justify-content:space-between;margin-top:22px;border-bottom:var(--bw) solid var(--line);padding-bottom:7px;font-size:12px;color:var(--mute);font-variant-numeric:tabular-nums">
      <span>0 €</span><span>100</span><span>200</span><span>300</span><span>400 €</span>
    </span>
    <article style="margin-top:20px">
      <span style="display:flex;align-items:baseline;justify-content:space-between">
        <strong style="font:var(--hw) 24px/1.1 var(--font-head)">Wohnzimmer</strong>
        <span style="font-size:14px;font-weight:650">2 / 4 erledigt</span>
      </span>
      <span style="position:relative;display:flex;height:16px;margin-top:12px;background:var(--tint)">
        <i style="width:58.75%;background:var(--fg)"></i>
        <i style="width:32.5%;background:var(--ac2)"></i>
        <i style="position:absolute;right:0;top:-5px;width:3px;height:26px;background:var(--ac)"></i>
      </span>
      <span style="display:flex;justify-content:space-between;margin-top:10px;font-size:14px"><strong>235–365 €</strong><span>Budget 400 €</span></span>
    </article>
    <article style="margin-top:27px">
      <span style="display:flex;align-items:baseline;justify-content:space-between">
        <strong style="font:var(--hw) 24px/1.1 var(--font-head)">Küche</strong>
        <span style="font-size:14px;font-weight:650">1 / 3 erledigt</span>
      </span>
      <span style="position:relative;display:flex;height:16px;margin-top:12px;background:var(--tint)">
        <i style="width:32.5%;background:var(--fg)"></i>
        <i style="width:15%;background:var(--ac2)"></i>
        <i style="position:absolute;left:60%;top:-5px;width:3px;height:26px;background:var(--ac)"></i>
      </span>
      <span style="display:flex;justify-content:space-between;margin-top:10px;font-size:14px"><strong>130–190 €</strong><span>Budget 240 €</span></span>
    </article>
    <article style="margin-top:27px">
      <span style="display:flex;align-items:baseline;justify-content:space-between">
        <strong style="font:var(--hw) 24px/1.1 var(--font-head)">Flur</strong>
        <span style="font-size:14px;font-weight:650">3 / 3 erledigt</span>
      </span>
      <span style="position:relative;display:flex;height:16px;margin-top:12px;background:var(--tint)">
        <i style="width:20%;background:var(--fg)"></i>
        <i style="width:7.5%;background:var(--ac2)"></i>
        <i style="position:absolute;left:37.5%;top:-5px;width:3px;height:26px;background:var(--ac)"></i>
      </span>
      <span style="display:flex;justify-content:space-between;margin-top:10px;font-size:14px"><strong>80–110 €</strong><span>Budget 150 €</span></span>
    </article>
  </section>
  <section style="position:absolute;bottom:40px;left:24px;right:24px">
    <span style="display:block;font-size:13px;color:var(--mute);margin-bottom:15px">Die Schätzungen sind keine erfassten Ausgaben.</span>
    <a role="button" style="display:flex;align-items:center;justify-content:space-between;padding:0 19px;height:56px;background:var(--ac);color:var(--onac);border-radius:var(--radius);font-weight:700">
      Einen Raum hinzufügen
      <svg width="23" height="23" viewBox="0 0 23 23"><path d="M1 11.5H22M11.5 1V22" stroke="var(--onac)" stroke-width="2"/></svg>
    </a>
  </section>
</div>
```

### Fahrplan – A1 – Die Arbeitsfolge

Statt eines abschließenden Bildes mit Speicher- und Teilen-Knöpfen bietet die Seite eine dauerhaft nutzbare, abhakbare Arbeitsfolge mit konkreten Handgriffen und Einzelkosten.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:48px;left:24px;right:24px;display:flex;align-items:center;justify-content:space-between">
    <span style="display:flex;gap:9px;align-items:center;font-weight:650">
      <svg width="21" height="20" viewBox="0 0 21 20"><path d="M20 10H2L10 2M2 10L10 18" stroke="var(--fg)" stroke-width="2" fill="none"/></svg>
      Meine Räume
    </span>
    <span style="color:var(--ac);font-size:14px;font-weight:650">Vorschlag ansehen</span>
  </header>
  <section style="position:absolute;top:108px;left:24px;right:24px">
    <span style="color:var(--ac);font-size:13px;font-weight:700;letter-spacing:1.4px">FAHRPLAN</span>
    <span style="display:block;margin-top:6px;font:var(--hw) 38px/1.1 var(--font-head);letter-spacing:-1px">Wohnzimmer</span>
    <span style="display:flex;justify-content:space-between;align-items:center;margin-top:22px">
      <strong>2 von 4 erledigt</strong>
      <span style="display:flex;width:146px;gap:5px;height:12px">
        <i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--line)"></i><i style="flex:1;background:var(--line)"></i>
      </span>
    </span>
  </section>
  <section style="position:absolute;top:251px;left:24px;right:24px">
    <i style="position:absolute;left:15px;top:18px;height:347px;width:2px;background:var(--line)"></i>
    <article style="position:relative;display:flex;align-items:start;gap:16px;min-height:83px">
      <span role="checkbox" aria-checked="true" style="width:32px;height:32px;background:var(--fg);display:flex;align-items:center;justify-content:center">
        <svg width="21" height="21" viewBox="0 0 21 21"><path d="M2 10L8 16L19 4" stroke="var(--card)" stroke-width="2.5" fill="none"/></svg>
      </span>
      <span style="flex:1;padding-top:4px">
        <span style="display:flex;justify-content:space-between;gap:10px;font-size:15px">
          <strong style="text-decoration:line-through;color:var(--mute)">Sessel ans Fenster drehen</strong>
          <span>0 €</span>
        </span>
        <span style="display:block;margin-top:6px;font-size:13px;color:var(--mute)">01 · Erledigt</span>
      </span>
    </article>
    <article style="position:relative;display:flex;align-items:start;gap:16px;min-height:83px">
      <span role="checkbox" aria-checked="true" style="width:32px;height:32px;background:var(--fg);display:flex;align-items:center;justify-content:center">
        <svg width="21" height="21" viewBox="0 0 21 21"><path d="M2 10L8 16L19 4" stroke="var(--card)" stroke-width="2.5" fill="none"/></svg>
      </span>
      <span style="flex:1;padding-top:4px">
        <span style="display:flex;justify-content:space-between;gap:6px;font-size:15px">
          <strong style="text-decoration:line-through;color:var(--mute)">Stehleuchte aufstellen</strong>
          <span>65–95 €</span>
        </span>
        <span style="display:block;margin-top:6px;font-size:13px;color:var(--mute)">02 · Erledigt</span>
      </span>
    </article>
    <article style="position:relative;display:flex;align-items:start;gap:16px;min-height:167px">
      <span role="checkbox" aria-checked="false" style="width:28px;height:28px;background:var(--bg);border:2px solid var(--ac)"></span>
      <span style="flex:1;background:var(--tint);padding:14px 15px 17px;border-radius:var(--radius)">
        <span style="display:flex;justify-content:space-between;font-size:13px;font-weight:700;color:var(--ac)">
          <span>03 · JETZT</span><span>140–220 €</span>
        </span>
        <strong style="display:block;margin-top:7px;font:var(--hw) 22px/1.1 var(--font-head)">Teppich auslegen</strong>
        <span style="display:block;margin-top:8px;font-size:15px;line-height:1.4">Vorderbeine des Sessels auf den Teppich stellen. Erst die Größe im Raum prüfen.</span>
      </span>
    </article>
    <article style="position:relative;display:flex;align-items:start;gap:16px">
      <span role="checkbox" aria-checked="false" style="width:28px;height:28px;background:var(--bg);border:2px solid var(--mute)"></span>
      <span style="flex:1;padding-top:4px">
        <span style="display:flex;justify-content:space-between;gap:8px;font-size:15px">
          <strong>Zwei Kissen ergänzen</strong><span>30–50 €</span>
        </span>
        <span style="display:block;margin-top:7px;font-size:14px;color:var(--mute)">04 · Ein Kissen in Beere, eines in Honig.</span>
      </span>
    </article>
  </section>
  <section style="position:absolute;bottom:42px;left:24px;right:24px;padding-top:17px;border-top:2px solid var(--fg)">
    <span style="display:flex;justify-content:space-between;align-items:baseline">
      <strong style="font-size:15px">Gesamtschätzung</strong>
      <strong style="font:var(--hw) 26px/1 var(--font-head)">235–365 €</strong>
    </span>
    <span style="display:flex;justify-content:space-between;align-items:center;margin-top:14px;font-size:14px;color:var(--mute)">
      <span>Budget: 400 €</span>
      <span>Offene Schritte: 170–270 €</span>
    </span>
  </section>
</div>
```

### Fahrplan – A2 – Ein Handgriff nach dem anderen

Die Variante konzentriert sich auf die aktuell auszuführende Aufgabe mit einer sachbezogenen Aufstellskizze und einer großen Erledigt-Aktion anstelle eines fertigen KI-Bildes.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:48px;left:24px;right:24px;display:flex;justify-content:space-between;align-items:center">
    <span style="display:flex;align-items:center;gap:9px;font-weight:650">
      <svg width="21" height="20" viewBox="0 0 21 20"><path d="M20 10H2L10 2M2 10L10 18" stroke="var(--fg)" stroke-width="2" fill="none"/></svg>
      Wohnzimmer
    </span>
    <span style="font-weight:650;font-size:14px;color:var(--ac)">Alle Schritte</span>
  </header>
  <section style="position:absolute;top:105px;left:24px;right:24px">
    <span style="display:flex;gap:5px;align-items:center">
      <i style="flex:1;height:8px;background:var(--fg)"></i>
      <i style="flex:1;height:8px;background:var(--fg)"></i>
      <i style="flex:1;height:16px;background:var(--ac);clip-path:var(--deco)"></i>
      <i style="flex:1;height:8px;background:var(--line)"></i>
    </span>
    <span style="display:flex;justify-content:space-between;align-items:baseline;margin-top:24px">
      <span style="font-size:14px;font-weight:700;color:var(--ac);letter-spacing:1px">SCHRITT 3 VON 4</span>
      <span style="font-size:14px">2 erledigt</span>
    </span>
    <span style="display:block;margin-top:12px;font:var(--hw) 36px/1.06 var(--font-head);letter-spacing:-1px">Teppich auslegen</span>
  </section>
  <svg width="342" height="200" viewBox="0 0 342 200" style="position:absolute;top:232px;left:24px">
    <path d="M0 0H342V200H0Z" fill="var(--tint)"/>
    <path d="M41 82L246 54L309 156L74 185Z" fill="var(--card)"/>
    <path d="M57 88L238 65L291 148L82 173Z" stroke="var(--ac2)" fill="none" stroke-width="5"/>
    <path d="M74 89L71 125M169 80L178 115" stroke="var(--fg)" stroke-width="8"/>
    <path d="M66 29L154 17L194 48L177 91L82 104L48 69Z" fill="var(--ac)"/>
    <path d="M65 45L145 34L169 53L156 74L88 83Z" fill="var(--ac2)"/>
    <path d="M51 64L81 82L168 70L190 48L177 91L82 104L48 69Z" fill="var(--mute)"/>
    <path d="M64 130L72 122L80 130M170 120L178 112L186 120" fill="none" stroke="var(--ac)" stroke-width="3"/>
    <path d="M72 125L93 151H173L178 115" fill="none" stroke="var(--ac)" stroke-width="2"/>
    <path d="M233 33L277 27L291 45L247 51Z" fill="var(--fg)"/>
    <path d="M240 48V79M283 44V72" stroke="var(--fg)" stroke-width="4"/>
    <path d="M213 160L294 150" stroke="var(--mute)" stroke-width="2"/>
  </svg>
  <section style="position:absolute;top:449px;left:24px;right:24px">
    <span style="display:block;font:var(--hw) 23px/1.15 var(--font-head)">Die Vorderbeine gehören drauf.</span>
    <span style="display:block;margin-top:10px;line-height:1.5">Lege den Teppich so unter den Sessel, dass beide Vorderbeine darauf stehen. Prüfe vorher, ob 160 × 230 cm passen.</span>
    <span style="display:flex;align-items:baseline;justify-content:space-between;margin-top:21px;padding-top:14px;border-top:var(--bw) solid var(--line)">
      <span>Geschätzter Preis</span>
      <strong style="font:var(--hw) 27px/1 var(--font-head)">140–220 €</strong>
    </span>
  </section>
  <a role="button" style="position:absolute;top:634px;left:24px;right:24px;height:60px;background:var(--ac);color:var(--onac);border-radius:var(--radius);display:flex;align-items:center;justify-content:center;gap:13px;font-size:18px;font-weight:700">
    <svg width="26" height="24" viewBox="0 0 26 24"><path d="M2 12L10 20L24 4" fill="none" stroke="var(--onac)" stroke-width="3"/></svg>
    Schritt erledigt
  </a>
  <section style="position:absolute;left:24px;right:24px;bottom:45px;padding-top:17px;border-top:var(--bw) solid var(--line)">
    <span style="display:block;font-size:13px;font-weight:700;color:var(--mute)">DANACH · SCHRITT 4</span>
    <span style="display:flex;justify-content:space-between;align-items:center;margin-top:7px">
      <strong style="font:var(--hw) 21px/1.2 var(--font-head)">Zwei Kissen ergänzen</strong>
      <span style="font-size:15px">30–50 €</span>
    </span>
  </section>
</div>
```

### Profil – A1 – Das transparente Kontoblatt

Statt eines dominanten PRO-Werbebanners stehen die tatsächlich verbleibenden Gratisvorschläge, beide vollständigen Abopreise und die Datennutzung gleichberechtigt auf einem übersichtlichen Kontoblatt.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:52px;left:24px;right:24px;display:flex;align-items:center;justify-content:space-between">
    <span style="font:var(--hw) 36px/1 var(--font-head)">Dein Profil</span>
    <svg width="36" height="40" viewBox="0 0 46 48">
      <path d="M23 0V10" stroke="var(--fg)" stroke-width="2"/>
      <path d="M13 10H33L45 34L36 39L27 34L18 39L9 34L1 39Z" fill="var(--ac)"/>
      <path d="M13 10L9 34L18 39L20 10M26 10L27 34L36 39L33 10" fill="var(--ac2)"/>
    </svg>
  </header>
  <section style="position:absolute;top:117px;left:24px;right:24px">
    <span style="display:flex;justify-content:space-between;align-items:center">
      <strong style="font:var(--hw) 25px/1.1 var(--font-head)">Noch 2 gratis</strong>
      <span style="display:flex;gap:5px;width:110px;height:31px">
        <svg width="34" height="31" viewBox="0 0 34 31"><path d="M0 0H34V24L17 31L0 24Z" fill="var(--line)"/><path d="M8 13L15 20L26 7" stroke="var(--fg)" stroke-width="2.5" fill="none"/></svg>
        <svg width="34" height="31" viewBox="0 0 34 31"><path d="M0 0H34V24L17 31L0 24Z" fill="var(--ac)"/></svg>
        <svg width="34" height="31" viewBox="0 0 34 31"><path d="M0 0H34V24L17 31L0 24Z" fill="var(--ac)"/></svg>
      </span>
    </span>
    <span style="display:block;margin-top:9px;font-size:15px;color:var(--mute)">1 von 3 Gratisvorschlägen verwendet</span>
  </section>
  <section style="position:absolute;top:211px;left:0;right:0;padding:20px 24px 22px;background:var(--tint)">
    <strong style="font:var(--hw) 24px/1.1 var(--font-head)">Weitere Vorschläge im Abo</strong>
    <span style="display:flex;margin-top:20px;align-items:start">
      <span style="flex:1">
        <strong style="display:block;font:var(--hw) 28px/1 var(--font-head)">29,99 €</strong>
        <span style="display:block;margin-top:6px;font-size:14px">pro Jahr</span>
      </span>
      <span style="flex:1;border-left:var(--bw) solid var(--mute);padding-left:22px">
        <strong style="display:block;font:var(--hw) 28px/1 var(--font-head)">5,99 €</strong>
        <span style="display:block;margin-top:6px;font-size:14px">pro Monat</span>
      </span>
    </span>
    <a role="button" style="display:flex;justify-content:space-between;align-items:center;height:48px;margin-top:18px;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:0 16px;font-weight:700">
      Abos vergleichen
      <svg width="23" height="20" viewBox="0 0 23 20"><path d="M1 10H21M13 2L21 10L13 18" fill="none" stroke="var(--onac)" stroke-width="2"/></svg>
    </a>
  </section>
  <section style="position:absolute;top:441px;left:24px;right:24px">
    <span style="display:flex;align-items:center;justify-content:space-between;padding-bottom:15px;border-bottom:var(--bw) solid var(--line)">
      <strong>Sprache</strong>
      <span style="display:flex;align-items:center;gap:10px">
        Deutsch · 8 Sprachen
        <svg width="13" height="18" viewBox="0 0 13 18"><path d="M2 2L10 9L2 16" fill="none" stroke="var(--fg)" stroke-width="2"/></svg>
      </span>
    </span>
    <span style="display:flex;justify-content:space-between;margin-top:16px;font-size:14px;font-weight:650;color:var(--ac)">
      <span>Käufe wiederherstellen</span>
      <span>Abo verwalten</span>
    </span>
    <section style="margin-top:25px">
      <strong style="font:var(--hw) 22px/1.1 var(--font-head)">Deine Fotos und Räume</strong>
      <span style="display:block;font-size:15px;line-height:1.45;margin-top:9px">Dein Foto wird nur zur Auswertung übertragen und nicht gespeichert. Deine Räume bleiben auf diesem iPhone.</span>
    </section>
    <span style="display:flex;gap:20px;margin-top:19px;font-size:14px;font-weight:650;text-decoration:underline;text-underline-offset:4px">
      <span>Datenschutz</span><span>Nutzungsbedingungen</span>
    </span>
  </section>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:97px;background:var(--card);border-top:var(--bw) solid var(--line);display:flex;text-align:center;font-size:13px;font-weight:650">
    <span style="flex:1;padding-top:14px">
      <svg viewBox="0 0 30 28" width="30" height="28" style="display:block;margin:0 auto 4px"><path d="M15 1V6M9 6H21L28 21L22 25L15 21L8 25L2 21Z" fill="none" stroke="var(--fg)" stroke-width="2"/><path d="M12 6L8 25M18 6L22 25" stroke="var(--fg)" stroke-width="2"/></svg>
      Start
    </span>
    <span style="flex:1;padding-top:14px">
      <svg viewBox="0 0 30 28" width="30" height="28" style="display:block;margin:0 auto 4px"><path d="M3 24V5L15 2V21ZM15 2L27 6V25L15 21M8 12H11" fill="none" stroke="var(--fg)" stroke-width="2"/></svg>
      Meine Räume
    </span>
    <span style="flex:1;color:var(--ac);border-top:4px solid var(--ac);padding-top:10px">
      <svg viewBox="0 0 30 28" width="30" height="28" style="display:block;margin:0 auto 4px"><path d="M9 8L12 3H19L22 8L19 14H12ZM3 26L7 19L15 17L23 19L27 26Z" fill="none" stroke="var(--ac)" stroke-width="2"/></svg>
      Profil
    </span>
  </nav>
</div>
```

### Profil – A2 – Privatsphäre zuerst

Der Einstieg erklärt mit einem eigenen Datenflussdiagramm die Verarbeitung des Wohnungsfotos, bevor eine sachliche Tarifgegenüberstellung das werbliche PRO-Banner des Marktführers ersetzt.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:46px;left:23px;right:23px;display:flex;align-items:center">
    <svg width="35" height="39" viewBox="0 0 46 48" style="margin-right:9px">
      <path d="M23 0V10" stroke="var(--fg)" stroke-width="2"/>
      <path d="M13 10H33L45 34L36 39L27 34L18 39L9 34L1 39Z" fill="var(--ac)"/>
      <path d="M13 10L9 34L18 39L20 10M26 10L27 34L36 39L33 10" fill="var(--ac2)"/>
    </svg>
    <span style="font:var(--hw) 26px/1 var(--font-head)">Wohnidee</span>
    <span style="margin-left:auto;display:flex;align-items:center;gap:9px;font-weight:650">Menü
      <svg width="23" height="20" viewBox="0 0 23 20"><path d="M1 3H22M6 10H22M1 17H22" stroke="var(--fg)" stroke-width="2.5"/></svg>
    </span>
  </header>
  <section style="position:absolute;top:112px;left:24px;right:24px;display:flex;align-items:baseline;justify-content:space-between">
    <span style="font:var(--hw) 35px/1 var(--font-head)">Profil</span>
    <span style="display:flex;align-items:center;gap:8px;font-size:14px;font-weight:650;color:var(--ac)">Deutsch · 8 Sprachen
      <svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 2L8 9L15 2" stroke="var(--ac)" stroke-width="2" fill="none"/></svg>
    </span>
  </section>
  <section style="position:absolute;top:173px;left:0;right:0;height:238px;background:var(--fg);color:var(--card)">
    <span style="position:absolute;top:21px;left:24px;font:var(--hw) 25px/1.1 var(--font-head)">Was passiert mit dem Foto?</span>
    <svg width="342" height="78" viewBox="0 0 342 78" style="position:absolute;left:24px;top:65px">
      <path d="M7 14H70V60H7Z" fill="var(--tint)"/>
      <path d="M15 48L30 29L44 44L53 36L63 49Z" fill="var(--ac)"/>
      <circle cx="52" cy="26" r="7" fill="var(--ac2)"/>
      <path d="M81 37H121M111 29L121 37L111 45" fill="none" stroke="var(--card)" stroke-width="2"/>
      <path d="M142 14H195V59H142Z" stroke="var(--ac2)" stroke-width="2" fill="none"/>
      <path d="M150 25H186M150 36H177M150 47H183" stroke="var(--ac2)" stroke-width="3"/>
      <path d="M209 37H249M239 29L249 37L239 45" stroke="var(--card)" stroke-width="2" fill="none"/>
      <path d="M277 4H320V70H277Z" stroke="var(--tint)" stroke-width="3" fill="none"/>
      <path d="M284 13H313V55H284Z" fill="var(--tint)"/>
      <path d="M290 25H307M290 33H305M290 41H301" stroke="var(--fg)" stroke-width="2"/>
      <path d="M294 62H303" stroke="var(--ac2)" stroke-width="3"/>
    </svg>
    <span style="position:absolute;top:145px;left:24px;right:24px;display:flex;justify-content:space-between;align-items:start;font-size:13px;font-weight:650">
      <span style="width:79px;text-align:center">Dein Foto</span>
      <span style="width:110px;text-align:center">Auswertung</span>
      <span style="width:88px;text-align:center">Dein iPhone</span>
    </span>
    <span style="position:absolute;top:179px;left:24px;right:24px;font-size:14px;line-height:1.45;color:var(--tint)">Das Foto wird nur zur Auswertung übertragen, nicht gespeichert. Deine Räume bleiben lokal.</span>
  </section>
  <section style="position:absolute;top:439px;left:24px;right:24px">
    <span style="display:flex;align-items:baseline;justify-content:space-between">
      <strong style="font:var(--hw) 27px/1.1 var(--font-head)">Dein Zugang</strong>
      <span style="font-weight:700;font-size:14px;color:var(--ac)">2 von 3 gratis übrig</span>
    </span>
    <span style="display:block;margin-top:12px;font-size:15px;line-height:1.45">Für weitere Einrichtungsvorschläge kannst du ein Abo wählen.</span>
    <article style="display:flex;align-items:center;justify-content:space-between;margin-top:18px;padding:13px 0;border-top:2px solid var(--fg)">
      <span style="font-size:17px;font-weight:650">Jahresabo</span>
      <span><strong style="font:var(--hw) 24px/1 var(--font-head)">29,99 €</strong><span style="font-size:14px"> / Jahr</span></span>
    </article>
    <article style="display:flex;align-items:center;justify-content:space-between;padding:13px 0;border-top:var(--bw) solid var(--line);border-bottom:var(--bw) solid var(--line)">
      <span style="font-size:17px;font-weight:650">Monatsabo</span>
      <span><strong style="font:var(--hw) 24px/1 var(--font-head)">5,99 €</strong><span style="font-size:14px"> / Monat</span></span>
    </article>
    <a role="button" style="display:flex;align-items:center;justify-content:space-between;padding:0 17px;height:51px;margin-top:16px;background:var(--ac);color:var(--onac);border-radius:var(--radius);font-weight:700">
      Tarifdetails ansehen
      <svg width="23" height="20" viewBox="0 0 23 20"><path d="M1 10H21M13 2L21 10L13 18" stroke="var(--onac)" stroke-width="2" fill="none"/></svg>
    </a>
  </section>
  <footer style="position:absolute;bottom:36px;left:24px;right:24px;font-size:14px">
    <span style="display:flex;justify-content:space-between;font-weight:650;color:var(--ac)">
      <span>Käufe wiederherstellen</span><span>Abo verwalten</span>
    </span>
    <span style="display:flex;justify-content:space-between;margin-top:16px;padding-top:12px;border-top:var(--bw) solid var(--line);text-decoration:underline;text-underline-offset:4px">
      <span>Datenschutz</span><span>Nutzungsbedingungen</span>
    </span>
  </footer>
</div>
```
