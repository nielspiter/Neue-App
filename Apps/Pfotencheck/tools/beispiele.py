#!/usr/bin/env python3
"""Beispiel-Antworten (Demo-Modus, Bildschirmfotos) in acht Sprachen: Resources/<sprache>.lproj/DemoCheck.json und DemoFood.json.
Aufruf im App-Ordner: python3 tools/beispiele.py"""
import json
import pathlib

CHECK = {
    "de": ["Gerötete, leicht schuppige Stelle an der Flanke",
           "Die Stelle ist klein, trocken und nicht offen. Bleibt sie, sollte sie sich in den nächsten Tagen jemand ansehen.",
           ["Etwa münzgroße, rosa gerötete Stelle mit kurzem, dünnem Fell.", "Am Rand feine helle Schuppen, nichts ist offen oder nass.", "Keine Schwellung zu sehen."],
           [("Gereizte Haut durch Kratzen oder Lecken", "Kommt oft nach Juckreiz vor, zum Beispiel durch Flöhe oder trockene Haut."),
            ("Allergie", "Futter oder Umwelt können die Haut an einzelnen Stellen reizen."),
            ("Pilze oder Bakterien", "Sieht ähnlich aus, lässt sich aber nur in der Praxis sicher feststellen.")],
           ["Die Stelle wird nass, eitert oder riecht.", "Sie wird schnell größer oder es kommen neue dazu.", "Dein Hund leckt ununterbrochen oder wirkt matt."],
           ["Verhindere Lecken und Kratzen, zum Beispiel mit einem Body oder Halskragen.", "Halte die Stelle sauber und trocken und trage nichts auf."],
           ["Seit wann ist die Stelle da, und kratzt er sich öfter?", "Gab es neues Futter, ein neues Shampoo oder hohes Gras?", "Ist eine Untersuchung der Haut sinnvoll?"],
           "Juckreiz und Schmerz zeigt ein Foto nicht."],
    "en": ["Red, slightly flaky patch on the flank",
           "The patch is small, dry and not open. If it stays, have it looked at in the next few days.",
           ["A pink patch about the size of a coin with short, thin fur.", "Fine pale flakes at the edge, nothing open or wet.", "No swelling visible."],
           [("Skin irritated by scratching or licking", "Often follows itching, for example from fleas or dry skin."),
            ("Allergy", "Food or surroundings can irritate the skin in single spots."),
            ("Fungi or bacteria", "Looks similar but can only be confirmed at the vet’s.")],
           ["The patch becomes wet, oozes pus or smells.", "It grows quickly or new ones appear.", "Your dog licks constantly or seems listless."],
           ["Prevent licking and scratching, for example with a body suit or cone.", "Keep the patch clean and dry and don’t put anything on it."],
           ["How long has the patch been there, and does he scratch more often?", "Has there been new food, a new shampoo or long grass?", "Does it make sense to test the skin?"],
           "A photo doesn’t show itching or pain."],
    "fr": ["Zone rouge et légèrement squameuse sur le flanc",
           "La zone est petite, sèche et non ouverte. Si elle persiste, faites-la examiner dans les prochains jours.",
           ["Zone rosée de la taille d’une pièce, avec des poils courts et clairsemés.", "Fines pellicules claires au bord, rien d’ouvert ni d’humide.", "Aucun gonflement visible."],
           [("Peau irritée par le grattage ou le léchage", "Suit souvent des démangeaisons, par exemple dues aux puces ou à une peau sèche."),
            ("Allergie", "L’alimentation ou l’environnement peuvent irriter la peau par endroits."),
            ("Champignons ou bactéries", "L’aspect est proche, seul le vétérinaire peut le confirmer.")],
           ["La zone devient humide, suppure ou sent mauvais.", "Elle s’étend vite ou d’autres apparaissent.", "Votre chien se lèche sans arrêt ou semble abattu."],
           ["Empêchez le léchage et le grattage, par exemple avec un body ou une collerette.", "Gardez la zone propre et sèche, sans rien appliquer."],
           ["Depuis quand la zone est-elle là, et se gratte-t-il plus souvent ?", "Y a-t-il eu un nouvel aliment, un nouveau shampoing ou des herbes hautes ?", "Un examen de la peau est-il utile ?"],
           "Une photo ne montre ni démangeaison ni douleur."],
    "es": ["Zona roja y algo descamada en el costado",
           "La zona es pequeña, seca y no está abierta. Si sigue ahí, conviene que la vean en los próximos días.",
           ["Zona rosada del tamaño de una moneda, con pelo corto y escaso.", "Escamas finas y claras en el borde, nada abierto ni húmedo.", "No se ve hinchazón."],
           [("Piel irritada por rascarse o lamerse", "Suele venir después del picor, por ejemplo por pulgas o piel seca."),
            ("Alergia", "La comida o el entorno pueden irritar la piel en algunos puntos."),
            ("Hongos o bacterias", "Se parece, pero solo el veterinario puede confirmarlo.")],
           ["La zona se humedece, supura o huele.", "Crece deprisa o aparecen otras.", "Tu perro se lame sin parar o está decaído."],
           ["Evita que se lama o se rasque, por ejemplo con un body o un collar isabelino.", "Mantén la zona limpia y seca y no apliques nada."],
           ["¿Desde cuándo está la zona y se rasca más a menudo?", "¿Ha habido comida nueva, un champú nuevo o hierba alta?", "¿Tiene sentido hacer una prueba de la piel?"],
           "Una foto no muestra el picor ni el dolor."],
    "it": ["Zona arrossata e un po’ squamosa sul fianco",
           "La zona è piccola, asciutta e non aperta. Se resta, falla vedere nei prossimi giorni.",
           ["Zona rosata grande come una moneta, con pelo corto e rado.", "Squame sottili e chiare sul bordo, niente di aperto o umido.", "Nessun gonfiore visibile."],
           [("Pelle irritata da graffi o leccamenti", "Spesso segue il prurito, per esempio per pulci o pelle secca."),
            ("Allergia", "Cibo o ambiente possono irritare la pelle in singoli punti."),
            ("Funghi o batteri", "L’aspetto è simile, ma solo il veterinario può confermarlo.")],
           ["La zona diventa umida, fa pus o ha cattivo odore.", "Si allarga in fretta o ne compaiono altre.", "Il cane si lecca di continuo o sembra abbattuto."],
           ["Evita che si lecchi o si gratti, per esempio con un body o un collare.", "Tieni la zona pulita e asciutta e non applicare nulla."],
           ["Da quando c’è la zona e si gratta più spesso?", "C’è stato cibo nuovo, uno shampoo nuovo o erba alta?", "Ha senso un esame della pelle?"],
           "Una foto non mostra prurito né dolore."],
    "pt": ["Zona vermelha e ligeiramente escamosa no flanco",
           "A zona é pequena, seca e não está aberta. Se continuar, deve ser vista nos próximos dias.",
           ["Zona rosada do tamanho de uma moeda, com pelo curto e ralo.", "Escamas finas e claras na borda, nada aberto nem húmido.", "Não se vê inchaço."],
           [("Pele irritada por coçar ou lamber", "Costuma surgir depois da comichão, por exemplo por pulgas ou pele seca."),
            ("Alergia", "A comida ou o ambiente podem irritar a pele em certos pontos."),
            ("Fungos ou bactérias", "É parecido, mas só o veterinário pode confirmar.")],
           ["A zona fica húmida, com pus ou com cheiro.", "Cresce depressa ou aparecem outras.", "O cão lambe-se sem parar ou parece abatido."],
           ["Evite que lamba ou coce, por exemplo com um body ou um colar.", "Mantenha a zona limpa e seca e não aplique nada."],
           ["Desde quando existe a zona e coça-se mais vezes?", "Houve comida nova, um champô novo ou erva alta?", "Faz sentido um exame à pele?"],
           "Uma fotografia não mostra comichão nem dor."],
    "nl": ["Rode, licht schilferige plek op de flank",
           "De plek is klein, droog en niet open. Blijft hij, laat er dan de komende dagen iemand naar kijken.",
           ["Roze plek ter grootte van een munt, met kort, dun haar.", "Fijne lichte schilfers aan de rand, niets open of nat.", "Geen zwelling te zien."],
           [("Huid geïrriteerd door krabben of likken", "Komt vaak na jeuk, bijvoorbeeld door vlooien of droge huid."),
            ("Allergie", "Voer of omgeving kan de huid op enkele plekken irriteren."),
            ("Schimmels of bacteriën", "Ziet er hetzelfde uit, maar alleen de dierenarts kan het vaststellen.")],
           ["De plek wordt nat, ettert of ruikt.", "Hij wordt snel groter of er komen nieuwe bij.", "Je hond likt voortdurend of lijkt futloos."],
           ["Voorkom likken en krabben, bijvoorbeeld met een pakje of een kap.", "Houd de plek schoon en droog en smeer er niets op."],
           ["Sinds wanneer zit de plek er, en krabt hij vaker?", "Was er nieuw voer, een nieuwe shampoo of hoog gras?", "Is een onderzoek van de huid zinvol?"],
           "Jeuk en pijn zie je niet op een foto."],
    "pl": ["Zaczerwienione, lekko łuszczące się miejsce na boku",
           "Miejsce jest małe, suche i nie ma rany. Jeśli nie zniknie, niech ktoś je obejrzy w najbliższych dniach.",
           ["Różowe miejsce wielkości monety, z krótką, rzadką sierścią.", "Na brzegu drobne jasne łuski, nic nie jest otwarte ani mokre.", "Nie widać obrzęku."],
           [("Skóra podrażniona drapaniem lub lizaniem", "Często pojawia się po świądzie, na przykład przez pchły lub suchą skórę."),
            ("Alergia", "Karma lub otoczenie mogą miejscami podrażniać skórę."),
            ("Grzyby lub bakterie", "Wygląda podobnie, ale pewność da tylko badanie w lecznicy.")],
           ["Miejsce robi się mokre, ropieje lub pachnie.", "Szybko się powiększa lub pojawiają się nowe.", "Pies ciągle się liże lub jest osowiały."],
           ["Nie pozwól lizać ani drapać, pomoże ubranko lub kołnierz.", "Utrzymuj miejsce czyste i suche, niczym go nie smaruj."],
           ["Od kiedy jest to miejsce i czy pies częściej się drapie?", "Czy była nowa karma, nowy szampon lub wysoka trawa?", "Czy warto zbadać skórę?"],
           "Zdjęcie nie pokazuje świądu ani bólu."],
}

# Produkt, Zutaten, Gift, Grund, Zusammenfassung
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
            "is_animal": True, "species_seen": "dog", "area_seen": "skin", "photo_quality": "good", "urgency": "soon",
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
