// Generated from rules/data/search/*.json by js/scripts/generate-rules.mjs.
// Do not edit: change the JSON and run `npm run generate` in js/.
// გენერირებულია js/scripts/generate-rules.mjs-ით. არ შეცვალო: შეცვალე JSON და გაუშვი `npm run generate`.

/**
 * Search keys are lowercase Latin (National System without apostrophes), so aspirate/ejective pairs match each other (თ=ტ, ქ=კ, ფ=პ, ჩ=ჭ, ც=წ). A Latin query is read left to right: a two-letter digraph (case-insensitive) first, then the single character exactly, then its lowercase; each gives alternative key fragments, from the Georgian keyboard layout (with Shift) and informal habits x=ხ, g=ღ, dj=ჯ, y=ყ, w=წ/ჭ. Georgian letters are romanized; apostrophes are skipped; anything else is lowercased. At most maxVariants keys per query word.
 * საძიებო გასაღებები lowercase ლათინურია (ეროვნული სისტემა აპოსტროფების გარეშე), ამიტომ მკვეთრი და ფშვინვიერი ერთმანეთს ემთხვევა (თ=ტ, ქ=კ, ფ=პ, ჩ=ჭ, ც=წ). ლათინური მოთხოვნა მარცხნიდან იკითხება: ჯერ ორასოიანი (რეგისტრის გარეშე), მერე ზუსტად ერთი სიმბოლო, მერე მისი lowercase; თითოეული იძლევა გასაღების ვარიანტებს ქართული განლაგებიდან (Shift-ითაც) და ჩვევებიდან x=ხ, g=ღ, dj=ჯ, y=ყ, w=წ/ჭ. ქართული ასოები რომანიზდება; აპოსტროფები გამოიტოვება; დანარჩენი lowercase ხდება. მაქსიმუმ maxVariants გასაღები ერთ სიტყვაზე.
 * Source / წყარო: Lasha 2026-11-29
 */
export const queryLetters = {
  "digraphs": {
    "ch": ["ch"],
    "sh": ["sh"],
    "kh": ["kh"],
    "gh": ["gh"],
    "ts": ["ts"],
    "dz": ["dz"],
    "zh": ["zh"],
    "dj": ["j"]
  },
  "singles": {
    "a": ["a"],
    "b": ["b"],
    "c": ["ts"],
    "d": ["d"],
    "e": ["e"],
    "f": ["p"],
    "g": ["g", "gh"],
    "h": ["h"],
    "i": ["i"],
    "j": ["j"],
    "k": ["k"],
    "l": ["l"],
    "m": ["m"],
    "n": ["n"],
    "o": ["o"],
    "p": ["p"],
    "q": ["q", "k"],
    "r": ["r"],
    "s": ["s"],
    "t": ["t"],
    "u": ["u"],
    "v": ["v"],
    "w": ["ts", "ch"],
    "x": ["kh"],
    "y": ["q"],
    "z": ["z"],
    "R": ["gh", "r"],
    "W": ["ch", "ts"],
    "T": ["t"],
    "S": ["sh", "s"],
    "J": ["zh", "j"],
    "Z": ["dz", "z"],
    "C": ["ch", "ts"]
  },
  "maxVariants": 64
} as const;

/**
 * Scores (0...1) for one query word against one text word; the best text word counts, and a multi-word query scores the average (every word must match). typo: base - step × typos. Typos forgiven by query word length (automatic): the first row whose minLength fits.
 * ქულები (0...1) მოთხოვნის ერთი სიტყვისთვის ტექსტის ერთ სიტყვასთან; ითვლება საუკეთესო, მრავალსიტყვიანი მოთხოვნისთვის საშუალო (ყველა სიტყვა უნდა დაემთხვეს). typo: base - step × შეცდომები. ნაპატიები შეცდომები მოთხოვნის სიტყვის სიგრძით (automatic): პირველი რიგი, რომლის minLength ერგება.
 * Source / წყარო: Lasha 2026-11-29, 2026-11-30 (S1)
 */
export const scoring = {
  "exact": 1,
  "prefix": 0.9,
  "wordForm": 0.85,
  "typo": {
    "base": 0.8,
    "step": 0.1
  },
  "typoInPrefix": {
    "base": 0.7,
    "step": 0.1
  },
  "automaticTypos": [
    {
      "minLength": 8,
      "typos": 2
    },
    {
      "minLength": 4,
      "typos": 1
    },
    {
      "minLength": 0,
      "typos": 0
    }
  ]
} as const;
