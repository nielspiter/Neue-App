/**
 * Pfotencheck nennt nie ein Mittel und nie eine Dosis. Die Anleitung verbietet es der KI; dieser Nachschritt streicht Sätze, die es
 * trotzdem tun. Die App prüft auf dem iPhone noch einmal (`Sources/NoAdvice.swift`).
 */
const DOSE = /\d+([.,]\d+)?\s*(mg|mcg|µg|ml|milligram|millilit|tropfen|drops|gouttes|gotas|gocce|druppels|kropl|tablet|comprim|compress|pastill|ie\b|iu\b)/i;
/** „2 Tropfen Blut im Urin“ ist eine Beobachtung, keine Dosis. */
const BLOOD_DROPS = /\d+ *(tropfen|drops?|gouttes?|gotas?|gocce|goccia|druppels?|krople|kropli) (of |de |di )?(blut|blood|sang|sangre|sangue|bloed|krwi)/gi;
/** Namen von Mitteln: fallen immer weg, auch in einer Warnung oder neben dem Wort „Vergiftung“. */
const DRUG = new RegExp(
  [
    "paracetamol|acetaminophen|ibuprof|ibuflam|nurofen|\\bibus?\\b|aspirin|aspiryn|acetylsal|diclofenac|diklofenak|voltaren|naprox|ketoprofen|doliprane|tachipirin|dafalgan|panadol|tylenol|advil|tramadol|codein|nimesulid",
    "prednisolon|[ck]ortison|hydro[ck]ort|dexameth|betameth|amoxi[cz]il|doxycyclin|metronidazol|enrofloxacin|metacam|meloxicam|rimadyl|carprofen|novalgin|metamizol|previcox|onsior|galliprant|gabapentin|buprenorphin",
    "butylscopolamin|buscopan|cetirizin|diphenhydramin|benadryl|loratadin|fenistil|omeprazol|famotidin|ranitidin|pantoprazol|loperamid|imodium|maropitant|cerenia|vomex|dimenhydrin|iberogast|apoquel|cytopoint|furosemid",
    "vetmedin|pimobendan|insulin|frontline|bravecto|nexgard|simparica|advantix|advocate|seresto|fipronil|permethrin|ivermectin|milbemax|milbemycin|drontal|panacur|fenbendazol|praziquantel|bepanth|betaisodona|octenisept",
    "chlorhexidin|povidon|peroxid|teebaum|tea tree|kamillentee|aktivkohle|kohletablett|medizinalkohle|\\bkohle\\b|charcoal|charbon acti[fv]|carbon activ|carbone attiv|carvao ativad|actieve kool|\\bnorit|weg(iel|la) aktywn",
    "zinkoxid|zinksalbe|zinc oxide|oxyde de zinc|oxido de zinc|ossido di zinco|tlenek cynku",
  ].join("|"),
);
/** „insulinpflichtig“ ist eine Eigenschaft des Tiers, „Advocate for your pet“ am Satzanfang heißt „sich einsetzen für“; beides nennt kein Mittel. */
const NOT_A_DRUG = /insulin[a-z]{0,2}[ -]?(pflicht|abhang|mangel|resist|depend|dipend|defic|afhank|zalez)|(^|to |[.] )advocate for (your|them|him|her)\b/g;
/** Gattungen: nur in einer Warnung oder als Grund einer Vergiftung erlaubt. */
const CLASS = /schmerzmittel|schmerztablett|schmerzgel|painkiller|pain killer|antidouleur|analges|antidolorific|pijnstiller|przeciwbolow|antibioti|salbe|ointment|pommade|pomada|pomata|zalf|\bmasc\b|augentropfen|eye drops|ohrentropfen|ear drops/;
/** Erbrechen auslösen ist gefährlich und nie ein Rat. */
const VOMIT = /mach erbrechen|erbrechen (mit|aus|herbei)|zum erbrechen|induce vomit|make (him|her|it) vomit|fai(re|tes) vomir|provoca(r)? el vomito|hacer vomitar|(indurre|provoca) il vomito|far vomitare|provo(car|que) o vomito|fazer vomitar|laa?t(en)? braken|braken op|wywola[jc] wymiot/;
const NO = /^(kein|keine|keinen|keinerlei|nicht|nie|niemals|ohne|no|not|dont|never|without|pas|jamais|aucun|aucune|sans|nunca|ningun|sin|non|mai|nessun|senza|nao|nenhum|sem|geen|niet|nooit|zonder|zadnych|bez)$/;
/** „Zögere nicht, …“, „nicht nur …“ verbieten nichts. */
const NO_BAN = /\b(zoger|nur|only|hesit|seulement|solo|dud|esit|aarzel|alleen|tylko|wahaj)/;
const POISONED = /\b(vergift|giftig|gefress|verschluck|poison|toxi|ate\b|eaten|swallow|ingest|avale|intoxi|empoison|veneno|envenen|ingeri|comid|comeu|velen|avvelen|tossic|mangiat|gegeten|ingeslikt|zatru|otru|zjad|trujac|schadig|damage)/;
/** Klingt nach einem Rat: Dann hilft auch das Wort „Vergiftung“ nicht. */
const GIVING = /\b(gib\b|gebt|geben|gabe|verabreich|trag|auftrag|nimm|verwend|hilf|linder|give|apply|administ|use\b|help|reliev|donne|appliqu|utilis|aide|soulag|dale|aplic|usa\b|ayud|alivi|dai\b|applic|somminist|aiut|ajud|geef|geven|smeer|gebruik|podaj|podac|naloz|stosuj|pomaga|pomoz)/;

const fold = (text: string): string =>
  text.toLowerCase().replace(/ß/g, "ss").replace(/ł/g, "l").replace(/œ/g, "oe").replace(/n[’']t/g, "nt").normalize("NFD").replace(/[\u0300-\u036f]/g, "");

export const hasDose = (text: string): boolean => DOSE.test(fold(text).replace(BLOOD_DROPS, " ")) || /\d\s*[µμ]g/i.test(text);

/**
 * Muss der Satz weg? Dosen und die Namen von Mitteln fallen immer weg, auch in einer Warnung. Eine Gattung ist nur erlaubt, um davor zu
 * warnen („Gib keine Schmerzmittel für Menschen“) oder als Grund („Vergiftung durch Schmerzmittel“), „Erbrechen auslösen“ nur als Warnung.
 */
export const namesMedicine = (text: string): boolean => {
  if (hasDose(text)) return true;
  const plain = fold(text);
  if (DRUG.test(plain.replace(NOT_A_DRUG, " ").replace(/[^a-z0-9]+/g, " "))) return true;
  const isReason = POISONED.test(plain) && !GIVING.test(plain);
  return plain
    .split(/[.,;:!?\n()]| (?:und|aber|sondern|and|but|et|mais|y|pero|sino|e|ma|mas|en|maar|i|ale|lecz) /)
    .some((clause) => {
      const isBanned = clause.split(/[^a-z0-9]+/).some((word) => NO.test(word)) && !NO_BAN.test(clause);
      if (VOMIT.test(clause)) return !isBanned;
      const at = clause.search(CLASS);
      if (at < 0 || isReason) return false;
      // Die Verneinung steht dicht davor; „Gib Schmerzmittel, wenn es nicht besser wird“ bleibt ein Rat.
      const before = clause.slice(0, at).split(/[^a-z0-9]+/).filter(Boolean).slice(-4);
      return !(isBanned && before.some((word) => NO.test(word)));
    });
};

/** Leert Textfelder und kürzt Listen um Einträge, auf die `bad` zutrifft. Andere Felder bleiben unverändert. */
export function dropText(raw: unknown, fields: string[], bad: (text: string) => boolean): unknown {
  if (typeof raw !== "object" || raw === null) return raw;
  const out: Record<string, unknown> = { ...(raw as Record<string, unknown>) };
  for (const field of fields) {
    const value = out[field];
    if (typeof value === "string" && bad(value)) out[field] = "";
    if (Array.isArray(value)) {
      out[field] = value.filter((entry) => !bad(typeof entry === "string" ? entry : Object.values(entry as object).join(" ")));
    }
  }
  return out;
}
