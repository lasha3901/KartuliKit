// KartuliKit: Georgian language support for JavaScript and TypeScript.
// KartuliKit: ქართული ენის მხარდაჭერა JavaScript-ისა და TypeScript-ისთვის.
//
// Every module can also be imported on its own: `import { kartuliConverted } from "kartulikit/core"`.
// თითოეული მოდული ცალკეც შემოდის: `import { kartuliConverted } from "kartulikit/core"`.

export {
    type KartuliScript,
    type KartuliNormalizationOption,
    kartuliScriptCases,
    isGeorgian,
    kartuliScript,
    isGeorgianLetter,
    kartuliScripts,
    dominantKartuliScript,
    containsGeorgian,
    kartuliMixedScriptWords,
    kartuliConverted,
    kartuliNormalizationDefault,
    kartuliNormalized,
} from "./core/index.js";
export { type KartuliUppercasing, kartuliUppercased, containsMtavruli } from "./casing/index.js";
export {
    type KartuliEjectiveMark,
    type KartuliRomanization,
    type KartuliLayoutConversion,
    kartuliRomanizationNational,
    kartuliRomanizationNationalWithApostrophes,
    latin,
    kartuliRomanized,
    kartuliKeyboardLayoutFixed,
} from "./translit/index.js";
