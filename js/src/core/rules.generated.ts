// Generated from rules/data/core/*.json by js/scripts/generate-rules.mjs.
// Do not edit: change the JSON and run `npm run generate` in js/.
// გენერირებულია js/scripts/generate-rules.mjs-ით. არ შეცვალო: შეცვალე JSON და გაუშვი `npm run generate`.

/**
 * Unicode ranges of the scripts KartuliKit tells apart (inclusive, hex). Mtavruli is the uppercase of Mkhedruli (Unicode 11); Asomtavruli and Nuskhuri (Khutsuri) are an uppercase/lowercase pair. U+10FB (paragraph separator) and U+10FC (modifier letter nar) have no script here. Latin and Cyrillic count only alphabetic characters in their ranges. invisibles: removed by normalization.
 * იმ დამწერლობების Unicode დიაპაზონები, რომლებსაც KartuliKit არჩევს (ჩათვლით, hex). მთავრული მხედრულის uppercase-ია (Unicode 11); ასომთავრული და ნუსხური (ხუცური) uppercase/lowercase წყვილია. U+10FB (აბზაცის გამყოფი) და U+10FC (ნარის ნიშანი) აქ დამწერლობა არ აქვს. ლათინური და კირილიცა მხოლოდ ასოებს ითვლის თავის დიაპაზონში. invisibles: ნორმალიზაცია შლის.
 * Source / წყარო: Unicode 15
 */
export const scripts = {
  "scripts": {
    "mkhedruli": [["10D0", "10FA"], ["10FD", "10FF"]],
    "mtavruli": [["1C90", "1CBA"], ["1CBD", "1CBF"]],
    "asomtavruli": [["10A0", "10C5"], ["10C7", "10C7"], ["10CD", "10CD"]],
    "nuskhuri": [["2D00", "2D25"], ["2D27", "2D27"], ["2D2D", "2D2D"]],
    "latin": [["0041", "005A"], ["0061", "007A"], ["00C0", "00D6"], ["00D8", "00F6"], ["00F8", "024F"], ["1E00", "1EFF"], ["FF21", "FF3A"], ["FF41", "FF5A"]],
    "cyrillic": [["0400", "052F"], ["1C80", "1C88"], ["2DE0", "2DFF"], ["A640", "A69F"]]
  },
  "invisibles": ["200B", "200C", "200D", "2060", "FEFF", "00AD"]
} as const;
