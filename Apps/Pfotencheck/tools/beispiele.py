#!/usr/bin/env python3
"""Beispiel-Antworten (Demo-Modus, Bildschirmfotos) in acht Sprachen: Resources/<sprache>.lproj/DemoCheck.json und DemoFood.json.
Aufruf im App-Ordner: python3 tools/beispiele.py"""
import json
import pathlib

CHECK = {'de': ['Gerötete Stelle an der Lefze', 'Die Stelle ist klein und nicht offen. Bleibt sie, sollte sie in den nächsten Tagen eine Praxis ansehen.',
        ['Kleine rote Stelle am Rand der Lefze.', 'Sie ist nicht offen und blutet nicht.', 'Keine deutliche Schwellung zu sehen.'],
        [('Kleine Verletzung', 'Zum Beispiel durch ein Stöckchen, einen Knochen oder Spielzeug.'),
         ('Gereizte Schleimhaut', 'Futter, Näpfe oder Pflanzen können die Lefze reizen.'),
         ('Entzündung durch Zahnstein', 'Kranke Zähne können das Gewebe daneben mit entzünden.')],
        ['Die Stelle eitert, blutet oder wächst schnell.', 'Dein Hund frisst nicht mehr.'],
        ['Gib weiches Futter und lass Stöckchen und harte Kauartikel weg.', 'Trage nichts auf und drücke nicht an der Stelle.'],
        ['Seit wann ist die Stelle da?', 'Müssen die Zähne untersucht werden?', 'Hängt es mit Futter oder Spielzeug zusammen?'], 'Schmerz zeigt ein Foto nicht.'],
 'en': ['Red spot on the lip', 'The spot is small and not open. If it stays, a vet should look at it in the next few days.',
        ['Small red spot on the edge of the lip.', 'It isn’t open and isn’t bleeding.', 'No clear swelling visible.'],
        [('Small injury', 'For example from a stick, a bone or a toy.'), ('Irritated lining of the mouth', 'Food, bowls or plants can irritate the lip.'),
         ('Inflammation from tartar', 'Diseased teeth can inflame the tissue next to them.')],
        ['The spot oozes pus, bleeds or grows quickly.', 'Your dog stops eating.'],
        ['Give soft food and leave out sticks and hard chews.', 'Don’t put anything on it and don’t press on it.'],
        ['How long has the spot been there?', 'Do the teeth need checking?', 'Could food or a toy be the cause?'], 'A photo doesn’t show pain.'],
 'fr': ['Zone rouge sur la babine', 'La zone est petite et non ouverte. Si elle persiste, un vétérinaire devrait l’examiner dans les prochains jours.',
        ['Petite zone rouge au bord de la babine.', 'Elle n’est pas ouverte et ne saigne pas.', 'Pas de gonflement net visible.'],
        [('Petite blessure', 'Par exemple à cause d’un bâton, d’un os ou d’un jouet.'),
         ('Muqueuse irritée', 'La nourriture, les gamelles ou des plantes peuvent irriter la babine.'),
         ('Inflammation due au tartre', 'Des dents malades peuvent enflammer les tissus voisins.')],
        ['La zone suppure, saigne ou grandit vite.', 'Votre chien ne mange plus.'],
        ['Donnez une nourriture molle, sans bâtons ni friandises dures à mâcher.', 'N’appliquez rien et n’appuyez pas sur la zone.'],
        ['Depuis quand la zone est-elle là ?', 'Faut-il examiner les dents ?', 'La nourriture ou un jouet peuvent-ils en être la cause ?'],
        'Une photo ne montre pas la douleur.'],
 'es': ['Zona enrojecida en el labio', 'La zona es pequeña y no está abierta. Si sigue ahí, conviene que la vea un veterinario en los próximos días.',
        ['Pequeña zona roja en el borde del labio.', 'No está abierta ni sangra.', 'No se ve una hinchazón clara.'],
        [('Pequeña herida', 'Por ejemplo, por un palo, un hueso o un juguete.'), ('Mucosa irritada', 'La comida, los comederos o las plantas pueden irritar el labio.'),
         ('Inflamación por sarro', 'Los dientes enfermos pueden inflamar el tejido de al lado.')],
        ['La zona supura, sangra o crece rápido.', 'Tu perro deja de comer.'],
        ['Dale comida blanda y evita palos y mordedores duros.', 'No apliques nada ni aprietes la zona.'],
        ['¿Desde cuándo está ahí?', '¿Hay que revisar los dientes?', '¿Puede deberse a la comida o a un juguete?'], 'Una foto no muestra el dolor.'],
 'it': ['Zona arrossata sul labbro', 'La zona è piccola e non aperta. Se resta, conviene farla vedere al veterinario nei prossimi giorni.',
        ['Piccola zona rossa sul bordo del labbro.', 'Non è aperta e non sanguina.', 'Nessun gonfiore evidente.'],
        [('Piccola ferita', 'Per esempio per un bastoncino, un osso o un giocattolo.'), ('Mucosa irritata', 'Cibo, ciotole o piante possono irritare il labbro.'),
         ('Infiammazione da tartaro', 'I denti malati possono infiammare il tessuto vicino.')],
        ['La zona fa pus, sanguina o cresce in fretta.', 'Il tuo cane non mangia più.'],
        ['Dai cibo morbido ed evita bastoncini e masticativi duri.', 'Non applicare nulla e non premere sulla zona.'],
        ['Da quanto tempo c’è?', 'Bisogna controllare i denti?', 'Può dipendere dal cibo o da un giocattolo?'], 'Una foto non mostra il dolore.'],
 'pt': ['Zona vermelha no lábio', 'A zona é pequena e não está aberta. Se continuar, um veterinário deve vê-la nos próximos dias.',
        ['Pequena zona vermelha na borda do lábio.', 'Não está aberta nem sangra.', 'Não se vê um inchaço claro.'],
        [('Pequena ferida', 'Por exemplo, por causa de um pau, um osso ou um brinquedo.'), ('Mucosa irritada', 'A comida, as taças ou plantas podem irritar o lábio.'),
         ('Inflamação por tártaro', 'Dentes doentes podem inflamar o tecido ao lado.')],
        ['A zona tem pus, sangra ou cresce depressa.', 'O seu cão deixa de comer.'],
        ['Dê comida mole e evite paus e mastigáveis duros.', 'Não aplique nada nem carregue na zona.'],
        ['Há quanto tempo está lá?', 'É preciso ver os dentes?', 'Pode ser da comida ou de um brinquedo?'], 'Uma fotografia não mostra a dor.'],
 'nl': ['Rode plek op de lip', 'De plek is klein en niet open. Blijft hij, laat er dan de komende dagen een dierenarts naar kijken.',
        ['Kleine rode plek aan de rand van de lip.', 'Hij is niet open en bloedt niet.', 'Geen duidelijke zwelling te zien.'],
        [('Klein wondje', 'Bijvoorbeeld door een stok, een bot of speelgoed.'), ('Geïrriteerd slijmvlies', 'Voer, bakjes of planten kunnen de lip irriteren.'),
         ('Ontsteking door tandsteen', 'Zieke tanden kunnen het weefsel ernaast laten ontsteken.')],
        ['De plek ettert, bloedt of groeit snel.', 'Je hond eet niet meer.'],
        ['Geef zacht voer en laat stokken en harde kauwsnacks weg.', 'Smeer er niets op en druk niet op de plek.'],
        ['Sinds wanneer zit de plek er?', 'Moeten de tanden worden nagekeken?', 'Kan het door voer of speelgoed komen?'], 'Een foto laat geen pijn zien.'],
 'pl': ['Zaczerwienione miejsce na wardze', 'Miejsce jest małe i nie jest otwarte. Jeśli nie zniknie, w najbliższych dniach powinien je obejrzeć weterynarz.',
        ['Małe czerwone miejsce na brzegu wargi.', 'Nie jest otwarte i nie krwawi.', 'Nie widać wyraźnego obrzęku.'],
        [('Drobna rana', 'Na przykład od patyka, kości lub zabawki.'), ('Podrażniona śluzówka', 'Karma, miski lub rośliny mogą podrażniać wargę.'),
         ('Stan zapalny od kamienia nazębnego', 'Chore zęby mogą wywołać stan zapalny obok.')],
        ['Miejsce ropieje, krwawi lub szybko rośnie.', 'Twój pies przestaje jeść.'],
        ['Podawaj miękką karmę i odstaw patyki oraz twarde gryzaki.', 'Niczego nie nakładaj i nie uciskaj tego miejsca.'],
        ['Od kiedy to jest?', 'Czy trzeba zbadać zęby?', 'Czy przyczyną może być karma lub zabawka?'], 'Zdjęcie nie pokazuje bólu.']}

FOOD = {
    "de": ["Haferkekse mit Rosinen", ["Haferflocken", "Weizenmehl", "Zucker", "Rosinen", "Butter", "Salz"], "Rosinen",
           "Rosinen können bei Hunden die Nieren schädigen.", "Die Kekse enthalten Rosinen."],
    "en": ["Oat cookies with raisins", ["rolled oats", "wheat flour", "sugar", "raisins", "butter", "salt"], "raisins",
           "Raisins can damage a dog’s kidneys.", "The cookies contain raisins."],
    "fr": ["Biscuits à l’avoine et aux raisins secs", ["flocons d’avoine", "farine de blé", "sucre", "raisins secs", "beurre", "sel"], "raisins secs",
           "Les raisins secs peuvent abîmer les reins du chien.", "Les biscuits contiennent des raisins secs."],
    "es": ["Galletas de avena con pasas", ["copos de avena", "harina de trigo", "azúcar", "pasas", "mantequilla", "sal"], "pasas",
           "Las pasas pueden dañar los riñones del perro.", "Las galletas llevan pasas."],
    "it": ["Biscotti d’avena con uvetta", ["fiocchi d’avena", "farina di frumento", "zucchero", "uvetta", "burro", "sale"], "uvetta",
           "L’uvetta può danneggiare i reni del cane.", "I biscotti contengono uvetta."],
    "pt": ["Bolachas de aveia com passas", ["flocos de aveia", "farinha de trigo", "açúcar", "passas", "manteiga", "sal"], "passas",
           "As passas podem afetar os rins do cão.", "As bolachas contêm passas."],
    "nl": ["Haverkoekjes met rozijnen", ["havervlokken", "tarwebloem", "suiker", "rozijnen", "boter", "zout"], "rozijnen",
           "Rozijnen kunnen de nieren van een hond beschadigen.", "De koekjes bevatten rozijnen."],
    "pl": ["Ciastka owsiane z rodzynkami", ["płatki owsiane", "mąka pszenna", "cukier", "rodzynki", "masło", "sól"], "rodzynki",
           "Rodzynki mogą uszkodzić nerki psa.", "Ciastka zawierają rodzynki."],
}

if __name__ == "__main__":
    ziel = pathlib.Path(__file__).resolve().parent.parent / "Resources"
    for sprache, (kopf, grund, zu_sehen, ursachen, warnung, bis, fragen, sicher) in CHECK.items():
        stufen = ["likely", "possible", "less_likely"]
        antwort = {
            "is_animal": True, "species_seen": "dog", "area_seen": "mouth", "photo_quality": "good", "urgency": "soon",
            "urgency_reason": grund, "headline": kopf, "observations": zu_sehen,
            "possible_causes": [{"name": n, "likelihood": s, "explanation": e} for (n, e), s in zip(ursachen, stufen)],
            "warning_signs": warnung, "until_vet": bis, "vet_questions": fragen, "follow_up_days": 3,
            "body_condition": {"score": 0, "summary": ""}, "note": "", "confidence": "medium", "confidence_reason": sicher,
        }
        produkt, zutaten, gift, warum, kurz = FOOD[sprache]
        futter = {
            "is_readable": True, "product": produkt, "item_type": "human_food", "ingredients_read": zutaten,
            "dangers": [{"ingredient": gift, "why": warum, "urgency": "emergency"}], "verdict": "dangerous", "summary": kurz, "note": "",
        }
        ordner = ziel / f"{sprache}.lproj"
        for name, inhalt in (("DemoCheck.json", antwort), ("DemoFood.json", futter)):
            (ordner / name).write_text(json.dumps(inhalt, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("Beispiele geschrieben")
