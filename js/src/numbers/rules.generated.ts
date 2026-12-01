// Generated from rules/data/numbers/*.json by js/scripts/generate-rules.mjs.
// Do not edit: change the JSON and run `npm run generate` in js/.
// გენერირებულია js/scripts/generate-rules.mjs-ით. არ შეცვალო: შეცვალე JSON და გაუშვი `npm run generate`.

/**
 * Old Georgian alphabetic numerals in Mkhedruli: index 0 is 1, 10, 100 or 1000. Values are added: 2026 = ც + კ + ვ. 10 000 is ჵ. No karagma.
 * ძველი ქართული ანბანური რიცხვები მხედრულით: ინდექსი 0 არის 1, 10, 100 ან 1000. მნიშვნელობები იკრიბება: 2026 = ც + კ + ვ. 10 000 არის ჵ. ქარაგმის გარეშე.
 * Source / წყარო: Lasha 2026-11-29
 */
export const alphabeticNumerals = {
  "units": ["ა", "ბ", "გ", "დ", "ე", "ვ", "ზ", "ჱ", "თ"],
  "tens": ["ი", "კ", "ლ", "მ", "ნ", "ჲ", "ო", "პ", "ჟ"],
  "hundreds": ["რ", "ს", "ტ", "ჳ", "ფ", "ქ", "ღ", "ყ", "შ"],
  "thousands": ["ჩ", "ც", "ძ", "წ", "ჭ", "ხ", "ჴ", "ჯ", "ჰ"],
  "tenThousand": "ჵ",
  "range": [1, 10000]
} as const;

/**
 * Words for cardinal and ordinal numbers. Below 100 Georgian counts in twenties: 21 = twenty-stem + და + 1 (ოცდაერთი). A round number takes a final ი (ოცი, ასი, ათასი); before a following number the stem is used (ას ერთი). Ordinals: only the last word changes; a round number is მე + stem + ე (მეოცე, მეასე); after a twenties stem with და, 1 is მეერთე (ოცდამეერთე), otherwise პირველი (ას პირველი); a multiple of a thousand above one is მე + the full multiplier + stem + ე (მეორიათასე).
 * რაოდენობითი და რიგობითი რიცხვების სიტყვები. 100-მდე ოცობითი თვლაა: 21 = ოცეულის ფუძე + და + 1 (ოცდაერთი). მრგვალ რიცხვს ბოლოში ი ემატება (ოცი, ასი, ათასი); მომდევნო რიცხვის წინ ფუძეა (ას ერთი). რიგობითი: იცვლება მხოლოდ ბოლო სიტყვა; მრგვალი რიცხვი: მე + ფუძე + ე (მეოცე, მეასე); ოცეულის შემდეგ (და-თი) 1 არის მეერთე (ოცდამეერთე), სხვაგან პირველი (ას პირველი); ათასის ჯერადი (ერთზე მეტი): მე + სრული მამრავლი + ფუძე + ე (მეორიათასე).
 * Source / წყარო: Lasha 2026-11-29
 */
export const cardinal = {
  "basic": ["ნული", "ერთი", "ორი", "სამი", "ოთხი", "ხუთი", "ექვსი", "შვიდი", "რვა", "ცხრა", "ათი", "თერთმეტი", "თორმეტი", "ცამეტი", "თოთხმეტი", "თხუთმეტი", "თექვსმეტი", "ჩვიდმეტი", "თვრამეტი", "ცხრამეტი"],
  "twentiesStems": ["ოც", "ორმოც", "სამოც", "ოთხმოც"],
  "hundredsStems": ["ას", "ორას", "სამას", "ოთხას", "ხუთას", "ექვსას", "შვიდას", "რვაას", "ცხრაას"],
  "scales": [
    {
      "value": 1000000000000,
      "stem": "ტრილიონ"
    },
    {
      "value": 1000000000,
      "stem": "მილიარდ"
    },
    {
      "value": 1000000,
      "stem": "მილიონ"
    },
    {
      "value": 1000,
      "stem": "ათას"
    }
  ],
  "roundEnding": "ი",
  "twentiesJoiner": "და",
  "minus": "მინუს",
  "maximum": 999999999999999,
  "ordinal": {
    "one": "პირველი",
    "prefix": "მე",
    "suffix": "ე"
  }
} as const;

/**
 * Currency unit words. All have 100 minor units. The noun stays singular after a number (ხუთი ლარი). Parts are joined with და.
 * ვალუტის ერთეულების სახელები. ყველას აქვს 100 წვრილი ერთეული. რიცხვის შემდეგ სახელი მხოლობითშია (ხუთი ლარი). ნაწილები და-თი ერთდება.
 * Source / წყარო: Lasha 2026-11-29
 */
export const money = {
  "joiner": "და",
  "currencies": {
    "lari": {
      "major": "ლარი",
      "minor": "თეთრი"
    },
    "dollar": {
      "major": "დოლარი",
      "minor": "ცენტი"
    },
    "euro": {
      "major": "ევრო",
      "minor": "ცენტი"
    }
  }
} as const;
