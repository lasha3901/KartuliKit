// Generated from rules/data/format/*.json by js/scripts/generate-rules.mjs.
// Do not edit: change the JSON and run `npm run generate` in js/.
// გენერირებულია js/scripts/generate-rules.mjs-ით. არ შეცვალო: შეცვალე JSON და გაუშვი `npm run generate`.

/**
 * Georgian phone numbers: 9 national digits. Mobiles start with 5; landlines with 3 or 4 (area code 32 for Tbilisi, otherwise the first 3 digits). groups: digit counts joined with spaces; never dashes. Local landlines get a leading 0.
 * ქართული ტელეფონის ნომრები: 9 ციფრი. მობილური 5-ით იწყება; სტაციონარული 3-ით ან 4-ით (თბილისის კოდი 32, სხვაგან პირველი 3 ციფრი). groups: ციფრების რაოდენობა, ჰარით გაყოფილი; ტირე არასდროს. ადგილობრივ სტაციონარულს წინ 0 ემატება.
 * Source / წყარო: Lasha 2026-11-30 (F3-F5)
 */
export const phoneNumber = {
  "countryCode": "995",
  "nationalDigits": 9,
  "mobileFirstDigits": ["5"],
  "landlineFirstDigits": ["3", "4"],
  "twoDigitAreaCodes": ["32"],
  "localLandlinePrefix": "0",
  "groups": {
    "mobile": [3, 2, 2, 2],
    "landlineTwoDigitArea": [2, 1, 2, 2, 2],
    "landlineThreeDigitArea": [3, 2, 2, 2]
  },
  "acceptedSeparators": [" ", " ", "(", ")", ".", "-"]
} as const;

/**
 * How prices are written: point before the minor part, no-break space between thousands and before the sign, the sign after the number for every currency.
 * როგორ იწერება ფასი: წვრილი ნაწილის წინ წერტილი, ათასებს შორის და ნიშნის წინ უწყვეტი ჰარი, ნიშანი რიცხვის შემდეგ ყველა ვალუტაში.
 * Source / წყარო: Lasha 2026-11-30 (F1, F2)
 */
export const price = {
  "decimalSeparator": ".",
  "groupSeparator": " ",
  "groupSize": 3,
  "symbolSeparator": " ",
  "symbolPosition": "after",
  "symbols": {
    "lari": "₾",
    "dollar": "$",
    "euro": "€"
  }
} as const;
