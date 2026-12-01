// Generated from rules/data/translit/*.json by js/scripts/generate-rules.mjs.
// Do not edit: change the JSON and run `npm run generate` in js/.
// გენერირებულია js/scripts/generate-rules.mjs-ით. არ შეცვალო: შეცვალე JSON და გაუშვი `npm run generate`.

/**
 * Standard Georgian phonetic layout on US QWERTY, the same on macOS and iOS. Shift + a key without its own entry in 'shifted' types the unshifted letter.
 * სტანდარტული ქართული ფონეტიკური განლაგება US QWERTY-ზე, ერთნაირი macOS-ზე და iOS-ზე. Shift + კლავიში, რომელიც 'shifted'-ში არ არის, Shift-ის გარეშე ასოს კრეფს.
 * Source / წყარო: Lasha 2026-11-29
 */
export const keyboardGeorgianQwerty = {
  "unshifted": {
    "a": "ა",
    "b": "ბ",
    "c": "ც",
    "d": "დ",
    "e": "ე",
    "f": "ფ",
    "g": "გ",
    "h": "ჰ",
    "i": "ი",
    "j": "ჯ",
    "k": "კ",
    "l": "ლ",
    "m": "მ",
    "n": "ნ",
    "o": "ო",
    "p": "პ",
    "q": "ქ",
    "r": "რ",
    "s": "ს",
    "t": "ტ",
    "u": "უ",
    "v": "ვ",
    "w": "წ",
    "x": "ხ",
    "y": "ყ",
    "z": "ზ"
  },
  "shifted": {
    "W": "ჭ",
    "R": "ღ",
    "T": "თ",
    "S": "შ",
    "J": "ჟ",
    "Z": "ძ",
    "C": "ჩ"
  }
} as const;

/**
 * National System of romanization (2002). Ejective letters get a mark only when the ejectiveMark option asks for it.
 * ეროვნული რომანიზაციის სისტემა (2002). მკვეთრებს ნიშანი მხოლოდ ejectiveMark პარამეტრით ემატება.
 * Source / წყარო: National System 2002; confirmed by Lasha 2026-11-29
 */
export const romanization = {
  "ejectiveMarks": {
    "none": "",
    "apostrophe": "'",
    "typographicApostrophe": "’"
  },
  "defaultEjectiveMark": "none",
  "letters": [
    {
      "georgian": "ა",
      "latin": "a"
    },
    {
      "georgian": "ბ",
      "latin": "b"
    },
    {
      "georgian": "გ",
      "latin": "g"
    },
    {
      "georgian": "დ",
      "latin": "d"
    },
    {
      "georgian": "ე",
      "latin": "e"
    },
    {
      "georgian": "ვ",
      "latin": "v"
    },
    {
      "georgian": "ზ",
      "latin": "z"
    },
    {
      "georgian": "თ",
      "latin": "t"
    },
    {
      "georgian": "ი",
      "latin": "i"
    },
    {
      "georgian": "კ",
      "latin": "k",
      "ejective": true
    },
    {
      "georgian": "ლ",
      "latin": "l"
    },
    {
      "georgian": "მ",
      "latin": "m"
    },
    {
      "georgian": "ნ",
      "latin": "n"
    },
    {
      "georgian": "ო",
      "latin": "o"
    },
    {
      "georgian": "პ",
      "latin": "p",
      "ejective": true
    },
    {
      "georgian": "ჟ",
      "latin": "zh"
    },
    {
      "georgian": "რ",
      "latin": "r"
    },
    {
      "georgian": "ს",
      "latin": "s"
    },
    {
      "georgian": "ტ",
      "latin": "t",
      "ejective": true
    },
    {
      "georgian": "უ",
      "latin": "u"
    },
    {
      "georgian": "ფ",
      "latin": "p"
    },
    {
      "georgian": "ქ",
      "latin": "k"
    },
    {
      "georgian": "ღ",
      "latin": "gh"
    },
    {
      "georgian": "ყ",
      "latin": "q",
      "ejective": true
    },
    {
      "georgian": "შ",
      "latin": "sh"
    },
    {
      "georgian": "ჩ",
      "latin": "ch"
    },
    {
      "georgian": "ც",
      "latin": "ts"
    },
    {
      "georgian": "ძ",
      "latin": "dz"
    },
    {
      "georgian": "წ",
      "latin": "ts",
      "ejective": true
    },
    {
      "georgian": "ჭ",
      "latin": "ch",
      "ejective": true
    },
    {
      "georgian": "ხ",
      "latin": "kh"
    },
    {
      "georgian": "ჯ",
      "latin": "j"
    },
    {
      "georgian": "ჰ",
      "latin": "h"
    }
  ],
  "archaic": [
    {
      "georgian": "ჱ",
      "latin": "ey",
      "name": "he",
      "provisional": true
    },
    {
      "georgian": "ჲ",
      "latin": "y",
      "name": "hie",
      "provisional": true
    },
    {
      "georgian": "ჳ",
      "latin": "w",
      "name": "vie",
      "provisional": true
    },
    {
      "georgian": "ჴ",
      "latin": "q",
      "name": "har",
      "provisional": true
    },
    {
      "georgian": "ჵ",
      "latin": "o",
      "name": "hoe",
      "provisional": true
    },
    {
      "georgian": "ჶ",
      "latin": "f",
      "name": "fi",
      "provisional": true
    },
    {
      "georgian": "ჷ",
      "latin": "e",
      "name": "yn",
      "provisional": true
    },
    {
      "georgian": "ჸ",
      "latin": "",
      "name": "elifi",
      "provisional": true
    },
    {
      "georgian": "ჹ",
      "latin": "g",
      "name": "turned gan",
      "provisional": true
    },
    {
      "georgian": "ჺ",
      "latin": "",
      "name": "ain",
      "provisional": true
    },
    {
      "georgian": "ჽ",
      "latin": "",
      "name": "aen",
      "provisional": true
    },
    {
      "georgian": "ჾ",
      "latin": "",
      "name": "hard sign",
      "provisional": true
    },
    {
      "georgian": "ჿ",
      "latin": "",
      "name": "labial sign",
      "provisional": true
    },
    {
      "georgian": "ჼ",
      "latin": "n",
      "name": "modifier letter nar",
      "provisional": true
    }
  ],
  "otherScripts": {
    "mtavruli": "romanize the Mkhedruli equivalent, then uppercase the Latin",
    "asomtavruli": "romanize the Mkhedruli equivalent",
    "nuskhuri": "romanize the Mkhedruli equivalent"
  }
} as const;
