// Generated from rules/data/dictionary/informal-letters.json by js/dictionary/scripts/generate.mjs.
// Do not edit: change the data and run `npm run generate` in js/dictionary/.
// გენერირებულია js/dictionary/scripts/generate.mjs-ით. არ შეცვალო: შეცვალე მონაცემები და გაუშვი `npm run generate`.

/**
 * Informal (chat) Latin → Georgian letters. Same letters as search (query-letters.json, D1) plus tch=ჭ. Multi-letter units match case-insensitively; a single character is looked up exactly, then in lowercase. The first letter of each list is used for words that are not in the word list (D2: t→თ, k→ქ, p→პ, ch→ჩ, ts→ც, tch→ჭ, f→ფ); other first letters follow the Georgian keyboard layout.
 * ჩატის ლათინური → ქართული ასოები. იგივე ასოები, რაც ძებნაში (query-letters.json, D1), პლუს tch=ჭ. რამდენიმეასოიანი ერთეულები რეგისტრის გარეშე ემთხვევა; ერთი სიმბოლო ჯერ ზუსტად, მერე lowercase-ით. თითოეული სიის პირველი ასო გამოიყენება სიტყვებისთვის, რომლებიც სიაში არ არის (D2: t→თ, k→ქ, p→პ, ch→ჩ, ts→ც, tch→ჭ, f→ფ); დანარჩენი პირველი ასოები ქართული განლაგებიდანაა.
 * Source / წყარო: Lasha 2026-11-29 (search letters), 2026-12-01 (D1, D2)
 */
export const informalLetters: { readonly units: Readonly<Record<string, readonly string[]>>; readonly singles: Readonly<Record<string, readonly string[]>> } = {
  units: {
    "tch": ["ჭ"],
    "ch": ["ჩ", "ჭ"],
    "sh": ["შ"],
    "kh": ["ხ"],
    "gh": ["ღ"],
    "ts": ["ც", "წ"],
    "dz": ["ძ"],
    "zh": ["ჟ"],
    "dj": ["ჯ"],
  },
  singles: {
    "a": ["ა"],
    "b": ["ბ"],
    "c": ["ც", "წ"],
    "d": ["დ"],
    "e": ["ე"],
    "f": ["ფ", "პ"],
    "g": ["გ", "ღ"],
    "h": ["ჰ"],
    "i": ["ი"],
    "j": ["ჯ"],
    "k": ["ქ", "კ"],
    "l": ["ლ"],
    "m": ["მ"],
    "n": ["ნ"],
    "o": ["ო"],
    "p": ["პ", "ფ"],
    "q": ["ყ", "ქ", "კ"],
    "r": ["რ"],
    "s": ["ს"],
    "t": ["თ", "ტ"],
    "u": ["უ"],
    "v": ["ვ"],
    "w": ["წ", "ც", "ჭ", "ჩ"],
    "x": ["ხ"],
    "y": ["ყ"],
    "z": ["ზ"],
    "C": ["ჩ", "ჭ", "ც", "წ"],
    "J": ["ჟ", "ჯ"],
    "R": ["ღ", "რ"],
    "S": ["შ", "ს"],
    "T": ["თ", "ტ"],
    "W": ["ჭ", "ჩ", "წ", "ც"],
    "Z": ["ძ", "ზ"],
  },
};
