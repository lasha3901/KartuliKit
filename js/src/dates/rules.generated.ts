// Generated from rules/data/dates/*.json by js/scripts/generate-rules.mjs.
// Do not edit: change the JSON and run `npm run generate` in js/.
// გენერირებულია js/scripts/generate-rules.mjs-ით. არ შეცვალო: შეცვალე JSON და გაუშვი `npm run generate`.

/**
 * Duration units, largest first. Full style: '1 საათი, 5 წუთი და 30 წამი'; short style: '1 სთ 5 წთ 30 წმ'. The noun stays singular after a number.
 * ხანგრძლივობის ერთეულები, უდიდესიდან. სრული: „1 საათი, 5 წუთი და 30 წამი“; მოკლე: „1 სთ 5 წთ 30 წმ“. რიცხვის შემდეგ სახელი მხოლობითშია.
 * Source / წყარო: Lasha 2026-11-30 (D5)
 */
export const duration = {
  "joiner": "და",
  "units": [
    {
      "id": "day",
      "seconds": 86400,
      "full": "დღე",
      "short": "დღ"
    },
    {
      "id": "hour",
      "seconds": 3600,
      "full": "საათი",
      "short": "სთ"
    },
    {
      "id": "minute",
      "seconds": 60,
      "full": "წუთი",
      "short": "წთ"
    },
    {
      "id": "second",
      "seconds": 1,
      "full": "წამი",
      "short": "წმ"
    }
  ]
} as const;

/**
 * Month names, January first, in the forms an app needs. Vowel-losing stems are listed, never guessed.
 * თვეების სახელები, იანვრიდან, იმ ფორმებში, რაც აპს სჭირდება. ხმოვანდაკარგული ფუძეები ჩამოწერილია და არა გამოცნობილი.
 * Source / წყარო: Lasha 2026-11-30 (D2)
 */
export const months = {
  "months": [
    {
      "id": "january",
      "nominative": "იანვარი",
      "genitive": "იანვრის",
      "dative": "იანვარს",
      "inside": "იანვარში",
      "until": "იანვრამდე",
      "from": "იანვრიდან"
    },
    {
      "id": "february",
      "nominative": "თებერვალი",
      "genitive": "თებერვლის",
      "dative": "თებერვალს",
      "inside": "თებერვალში",
      "until": "თებერვლამდე",
      "from": "თებერვლიდან"
    },
    {
      "id": "march",
      "nominative": "მარტი",
      "genitive": "მარტის",
      "dative": "მარტს",
      "inside": "მარტში",
      "until": "მარტამდე",
      "from": "მარტიდან"
    },
    {
      "id": "april",
      "nominative": "აპრილი",
      "genitive": "აპრილის",
      "dative": "აპრილს",
      "inside": "აპრილში",
      "until": "აპრილამდე",
      "from": "აპრილიდან"
    },
    {
      "id": "may",
      "nominative": "მაისი",
      "genitive": "მაისის",
      "dative": "მაისს",
      "inside": "მაისში",
      "until": "მაისამდე",
      "from": "მაისიდან"
    },
    {
      "id": "june",
      "nominative": "ივნისი",
      "genitive": "ივნისის",
      "dative": "ივნისს",
      "inside": "ივნისში",
      "until": "ივნისამდე",
      "from": "ივნისიდან"
    },
    {
      "id": "july",
      "nominative": "ივლისი",
      "genitive": "ივლისის",
      "dative": "ივლისს",
      "inside": "ივლისში",
      "until": "ივლისამდე",
      "from": "ივლისიდან"
    },
    {
      "id": "august",
      "nominative": "აგვისტო",
      "genitive": "აგვისტოს",
      "dative": "აგვისტოს",
      "inside": "აგვისტოში",
      "until": "აგვისტომდე",
      "from": "აგვისტოდან"
    },
    {
      "id": "september",
      "nominative": "სექტემბერი",
      "genitive": "სექტემბრის",
      "dative": "სექტემბერს",
      "inside": "სექტემბერში",
      "until": "სექტემბრამდე",
      "from": "სექტემბრიდან"
    },
    {
      "id": "october",
      "nominative": "ოქტომბერი",
      "genitive": "ოქტომბრის",
      "dative": "ოქტომბერს",
      "inside": "ოქტომბერში",
      "until": "ოქტომბრამდე",
      "from": "ოქტომბრიდან"
    },
    {
      "id": "november",
      "nominative": "ნოემბერი",
      "genitive": "ნოემბრის",
      "dative": "ნოემბერს",
      "inside": "ნოემბერში",
      "until": "ნოემბრამდე",
      "from": "ნოემბრიდან"
    },
    {
      "id": "december",
      "nominative": "დეკემბერი",
      "genitive": "დეკემბრის",
      "dative": "დეკემბერს",
      "inside": "დეკემბერში",
      "until": "დეკემბრამდე",
      "from": "დეკემბრიდან"
    }
  ]
} as const;

/**
 * Words for relative time. A number phrase is '<number> <past> წინ' or '<number> <future>'. Under 24 hours minutes and hours count; from 24 hours calendar days; 3-6 days are days, 7+ days are weeks (days / 7); then months, then years.
 * ფარდობითი დროის სიტყვები. რიცხვიანი ფრაზა: '<რიცხვი> <past> წინ' ან '<რიცხვი> <future>'. 24 საათამდე წუთები და საათები ითვლება; 24 საათიდან კალენდარული დღეები; 3-6 დღე - დღეები, 7+ დღე - კვირები (დღეები / 7); მერე თვეები, მერე წლები.
 * Source / წყარო: Lasha 2026-11-30 (D4)
 */
export const relativeTime = {
  "ago": "წინ",
  "underAMinute": {
    "past": "ახლახან",
    "future": "ახლავე"
  },
  "oneDay": {
    "past": "გუშინ",
    "future": "ხვალ"
  },
  "twoDays": {
    "past": "გუშინწინ",
    "future": "ზეგ"
  },
  "units": {
    "minute": {
      "past": "წუთის",
      "future": "წუთში"
    },
    "hour": {
      "past": "საათის",
      "future": "საათში"
    },
    "day": {
      "past": "დღის",
      "future": "დღეში"
    },
    "week": {
      "past": "კვირის",
      "future": "კვირაში"
    },
    "month": {
      "past": "თვის",
      "future": "თვეში"
    },
    "year": {
      "past": "წლის",
      "future": "წელიწადში"
    }
  }
} as const;

/**
 * Weekday names, Sunday first (as in Apple's Calendar), in the forms an app needs. Weekdays have no -ში form.
 * კვირის დღეები, კვირიდან (როგორც Apple-ის Calendar-ში), იმ ფორმებში, რაც აპს სჭირდება. -ში ფორმა არ აქვს.
 * Source / წყარო: Lasha 2026-11-30 (D3)
 */
export const weekdays = {
  "weekdays": [
    {
      "id": "sunday",
      "nominative": "კვირა",
      "genitive": "კვირის",
      "dative": "კვირას",
      "recurring": "კვირაობით",
      "until": "კვირამდე",
      "from": "კვირიდან"
    },
    {
      "id": "monday",
      "nominative": "ორშაბათი",
      "genitive": "ორშაბათის",
      "dative": "ორშაბათს",
      "recurring": "ორშაბათობით",
      "until": "ორშაბათამდე",
      "from": "ორშაბათიდან"
    },
    {
      "id": "tuesday",
      "nominative": "სამშაბათი",
      "genitive": "სამშაბათის",
      "dative": "სამშაბათს",
      "recurring": "სამშაბათობით",
      "until": "სამშაბათამდე",
      "from": "სამშაბათიდან"
    },
    {
      "id": "wednesday",
      "nominative": "ოთხშაბათი",
      "genitive": "ოთხშაბათის",
      "dative": "ოთხშაბათს",
      "recurring": "ოთხშაბათობით",
      "until": "ოთხშაბათამდე",
      "from": "ოთხშაბათიდან"
    },
    {
      "id": "thursday",
      "nominative": "ხუთშაბათი",
      "genitive": "ხუთშაბათის",
      "dative": "ხუთშაბათს",
      "recurring": "ხუთშაბათობით",
      "until": "ხუთშაბათამდე",
      "from": "ხუთშაბათიდან"
    },
    {
      "id": "friday",
      "nominative": "პარასკევი",
      "genitive": "პარასკევის",
      "dative": "პარასკევს",
      "recurring": "პარასკევობით",
      "until": "პარასკევამდე",
      "from": "პარასკევიდან"
    },
    {
      "id": "saturday",
      "nominative": "შაბათი",
      "genitive": "შაბათის",
      "dative": "შაბათს",
      "recurring": "შაბათობით",
      "until": "შაბათამდე",
      "from": "შაბათიდან"
    }
  ]
} as const;
