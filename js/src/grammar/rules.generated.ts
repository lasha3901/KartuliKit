// Generated from rules/data/grammar/*.json by js/scripts/generate-rules.mjs.
// Do not edit: change the JSON and run `npm run generate` in js/.
// გენერირებულია js/scripts/generate-rules.mjs-ით. არ შეცვალო: შეცვალე JSON და გაუშვი `npm run generate`.

/**
 * An adjective (or number word) before a noun. Only words ending in ი change; words ending in another vowel never change. No syncope. The plural does not change the adjective. Each adjective of a phrase agrees. base: word or stem (without the final ი).
 * ზედსართავი (ან რიცხვითი სახელი) არსებითის წინ. იცვლება მხოლოდ ი-ზე დაბოლოებული; სხვა ხმოვანზე დაბოლოებული არასდროს. კვეცა არ ხდება. მრავლობითი ზედსართავს არ ცვლის. ფრაზის ყოველი ზედსართავი ეთანხმება. base: word ან stem (ბოლო ი-ს გარეშე).
 * Source / წყარო: Lasha 2026-11-30 (A1-A3)
 */
export const adjectives = {
  "changingFinalLetter": "ი",
  "forms": {
    "nominative": {
      "base": "word",
      "ending": ""
    },
    "ergative": {
      "base": "stem",
      "ending": "მა"
    },
    "dative": {
      "base": "stem",
      "ending": ""
    },
    "genitive": {
      "base": "word",
      "ending": ""
    },
    "instrumental": {
      "base": "word",
      "ending": ""
    },
    "adverbial": {
      "base": "stem",
      "ending": ""
    },
    "inside": {
      "base": "stem",
      "ending": ""
    },
    "on": {
      "base": "stem",
      "ending": ""
    },
    "at": {
      "base": "stem",
      "ending": ""
    },
    "from": {
      "base": "word",
      "ending": ""
    },
    "until": {
      "base": "stem",
      "ending": ""
    },
    "for": {
      "base": "word",
      "ending": ""
    }
  }
} as const;

/**
 * Finding possible noun stems of a word form, for search. Remove one ending (longest list first, every match is a candidate), then the plural marker, then optionally one dropped final vowel; map a syncopated stem back to the full stem (from nouns.json knownStems: the nominative without its final ი). Keep stems of at least minimumStemLength letters.
 * სიტყვის ფორმის შესაძლო ფუძეები, ძებნისთვის. მოიშორე ერთი დაბოლოება (ყოველი დამთხვევა კანდიდატია), მერე მრავლობითის ნიშანი, მერე, სურვილისამებრ, ერთი ბოლო ხმოვანი; შეკვეცილი ფუძე სრულზე დააბრუნე (nouns.json knownStems: სახელობითი ბოლო ი-ს გარეშე). დატოვე მინიმუმ minimumStemLength ასოიანი ფუძეები.
 * Source / წყარო: Lasha 2026-11-30 (G8, S1-S4)
 */
export const nounStems = {
  "formEndings": ["ისთვის", "სთვის", "იდან", "ამდე", "სთან", "თან", "დან", "მდე", "ში", "ზე", "ის", "ით", "თი", "ად", "მა", "დ", "მ", "ს", "ი"],
  "pluralMarker": "ებ",
  "droppedFinalVowels": ["ა", "ე", "ი"],
  "minimumStemLength": 3
} as const;

/**
 * Noun forms (cases without the vocative, and postpositions). A noun's class is chosen by its last letter; a word ending in anything else (Latin, digits) is attached with a hyphen. Each form is base + ending, where base is: word (the whole nominative), stem (the word without its final vowel), vowelStem (the syncopated stem if known, otherwise stem). Stems that lose a vowel are never guessed: only knownStems or a stem given by the app.
 * სახელის ფორმები (ბრუნვები წოდებითის გარეშე და თანდებულები). კლასი ბოლო ასოთი ირჩევა; სხვა ბოლოსიანი სიტყვა (ლათინური, ციფრები) დეფისით მიებმება. ყოველი ფორმა არის base + ending, სადაც base: word (მთელი სახელობითი), stem (სიტყვა ბოლო ხმოვნის გარეშე), vowelStem (შეკვეცილი ფუძე, თუ ცნობილია, სხვაგან stem). კვეცა არასდროს გამოიცნობა: მხოლოდ knownStems ან აპის მიცემული ფუძე.
 * Source / წყარო: Lasha 2026-11-30 (G1-G7, PR #13 review)
 */
export const nouns = {
  "forms": ["nominative", "ergative", "dative", "genitive", "instrumental", "adverbial", "inside", "on", "at", "from", "until", "for"],
  "classes": [
    {
      "id": "i",
      "finalLetters": ["ი"],
      "plural": {
        "base": "vowelStem",
        "ending": "ები"
      },
      "forms": {
        "nominative": {
          "base": "word",
          "ending": ""
        },
        "ergative": {
          "base": "stem",
          "ending": "მა"
        },
        "dative": {
          "base": "stem",
          "ending": "ს"
        },
        "genitive": {
          "base": "vowelStem",
          "ending": "ის"
        },
        "instrumental": {
          "base": "vowelStem",
          "ending": "ით"
        },
        "adverbial": {
          "base": "vowelStem",
          "ending": "ად"
        },
        "inside": {
          "base": "stem",
          "ending": "ში"
        },
        "on": {
          "base": "stem",
          "ending": "ზე"
        },
        "at": {
          "base": "stem",
          "ending": "თან"
        },
        "from": {
          "base": "vowelStem",
          "ending": "იდან"
        },
        "until": {
          "base": "vowelStem",
          "ending": "ამდე"
        },
        "for": {
          "base": "vowelStem",
          "ending": "ისთვის"
        }
      }
    },
    {
      "id": "a",
      "finalLetters": ["ა"],
      "plural": {
        "base": "vowelStem",
        "ending": "ები"
      },
      "forms": {
        "nominative": {
          "base": "word",
          "ending": ""
        },
        "ergative": {
          "base": "word",
          "ending": "მ"
        },
        "dative": {
          "base": "word",
          "ending": "ს"
        },
        "genitive": {
          "base": "vowelStem",
          "ending": "ის"
        },
        "instrumental": {
          "base": "vowelStem",
          "ending": "ით"
        },
        "adverbial": {
          "base": "word",
          "ending": "დ"
        },
        "inside": {
          "base": "word",
          "ending": "ში"
        },
        "on": {
          "base": "word",
          "ending": "ზე"
        },
        "at": {
          "base": "word",
          "ending": "სთან"
        },
        "from": {
          "base": "vowelStem",
          "ending": "იდან"
        },
        "until": {
          "base": "word",
          "ending": "მდე"
        },
        "for": {
          "base": "vowelStem",
          "ending": "ისთვის"
        }
      }
    },
    {
      "id": "e",
      "finalLetters": ["ე"],
      "plural": {
        "base": "word",
        "ending": "ები"
      },
      "forms": {
        "nominative": {
          "base": "word",
          "ending": ""
        },
        "ergative": {
          "base": "word",
          "ending": "მ"
        },
        "dative": {
          "base": "word",
          "ending": "ს"
        },
        "genitive": {
          "base": "vowelStem",
          "ending": "ის"
        },
        "instrumental": {
          "base": "vowelStem",
          "ending": "ით"
        },
        "adverbial": {
          "base": "word",
          "ending": "დ"
        },
        "inside": {
          "base": "word",
          "ending": "ში"
        },
        "on": {
          "base": "word",
          "ending": "ზე"
        },
        "at": {
          "base": "word",
          "ending": "სთან"
        },
        "from": {
          "base": "vowelStem",
          "ending": "იდან"
        },
        "until": {
          "base": "word",
          "ending": "მდე"
        },
        "for": {
          "base": "vowelStem",
          "ending": "ისთვის"
        }
      }
    },
    {
      "id": "ou",
      "finalLetters": ["ო", "უ"],
      "plural": {
        "base": "word",
        "ending": "ები"
      },
      "forms": {
        "nominative": {
          "base": "word",
          "ending": ""
        },
        "ergative": {
          "base": "word",
          "ending": "მ"
        },
        "dative": {
          "base": "word",
          "ending": "ს"
        },
        "genitive": {
          "base": "word",
          "ending": "ს"
        },
        "instrumental": {
          "base": "word",
          "ending": "თი"
        },
        "adverbial": {
          "base": "word",
          "ending": "დ"
        },
        "inside": {
          "base": "word",
          "ending": "ში"
        },
        "on": {
          "base": "word",
          "ending": "ზე"
        },
        "at": {
          "base": "word",
          "ending": "სთან"
        },
        "from": {
          "base": "word",
          "ending": "დან"
        },
        "until": {
          "base": "word",
          "ending": "მდე"
        },
        "for": {
          "base": "word",
          "ending": "სთვის"
        }
      }
    }
  ],
  "attached": {
    "separator": "-",
    "plural": "ები",
    "endings": {
      "nominative": "",
      "ergative": "მა",
      "dative": "ს",
      "genitive": "ის",
      "instrumental": "ით",
      "adverbial": "ად",
      "inside": "ში",
      "on": "ზე",
      "at": "თან",
      "from": "იდან",
      "until": "ამდე",
      "for": "ისთვის"
    }
  },
  "knownStems": {
    "იანვარი": "იანვრ",
    "თებერვალი": "თებერვლ",
    "სექტემბერი": "სექტემბრ",
    "ოქტომბერი": "ოქტომბრ",
    "ნოემბერი": "ნოემბრ",
    "დეკემბერი": "დეკემბრ"
  }
} as const;
