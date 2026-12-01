// KartuliFormat: prices „1 234.50 ₾“ and Georgian phone numbers „+995 555 12 34 56“.
// KartuliFormat: ფასები „1 234.50 ₾“ და ქართული ტელეფონის ნომრები „+995 555 12 34 56“.

import type { KartuliCurrency, KartuliInteger, KartuliMoney } from "../numbers/index.js";
import { phoneNumber, price } from "./rules.generated.js";

/**
 * The sign of a currency: ₾, $, €. / ვალუტის ნიშანი: ₾, $, €.
 */
export function currencySymbol(currency: KartuliCurrency): string {
    return price.symbols[currency];
}

/**
 * `n` with thousands separated by a no-break space (U+00A0): „1 234 567“.
 * `n` ათასებით, უწყვეტი ჰარით (U+00A0) გაყოფილი: „1 234 567“.
 */
export function kartuliGrouped(n: KartuliInteger): string {
    const negative = n < 0;
    const digits = (negative ? -BigInt(n) : BigInt(n)).toString();
    let result = "";
    for (let i = 0; i < digits.length; i++) {
        if (i > 0 && (digits.length - i) % price.groupSize === 0) result += price.groupSeparator;
        result += digits[i];
    }
    return (negative ? "-" : "") + result;
}

/**
 * `money` as a price: „1 234.50 ₾“ (point, no-break spaces, sign after). A whole amount has no minor part
 * („5 ₾“) unless `alwaysShowsMinor` is `true` („5.00 ₾“).
 * `money` ფასად: „1 234.50 ₾“ (წერტილი, უწყვეტი ჰარები, ნიშანი ბოლოს). მთელ თანხას წვრილი ნაწილი
 * არ აქვს („5 ₾“), თუ `alwaysShowsMinor` არ არის `true` („5.00 ₾“).
 *
 * ```ts
 * formatted(new KartuliMoney(1234, 50, "lari")) // "1 234.50 ₾"
 * formatted(new KartuliMoney(5, 0, "lari"), { alwaysShowsMinor: true }) // "5.00 ₾"
 * ```
 */
export function formatted(money: KartuliMoney, options: { alwaysShowsMinor?: boolean } = {}): string {
    let text = (money.minorUnits < 0 ? "-" : "") + kartuliGrouped(money.major);
    if (money.minor !== 0 || options.alwaysShowsMinor) {
        text += price.decimalSeparator + String(money.minor).padStart(2, "0");
    }
    return text + price.symbolSeparator + currencySymbol(money.currency);
}

/** `"mobile"` or `"landline"`. / მობილური ან სტაციონარული. */
export type KartuliPhoneNumberKind = "mobile" | "landline";

/**
 * `"international"` („+995 555 12 34 56“) or `"local"` („555 12 34 56“, „032 2 12 34 56“).
 * საერთაშორისო ან ადგილობრივი ფორმა.
 */
export type KartuliPhoneNumberStyle = "international" | "local";

const separators: ReadonlySet<string> = new Set(phoneNumber.acceptedSeparators);
const country = phoneNumber.countryCode;

/**
 * A Georgian phone number (9 national digits). Input may have +995, 995 or 00995, spaces, no-break spaces,
 * dashes, brackets and dots; output never has dashes.
 * ქართული ტელეფონის ნომერი (9 ციფრი). input-ში შეიძლება იყოს +995, 995 ან 00995, ჰარები, უწყვეტი ჰარები,
 * ტირეები, ფრჩხილები და წერტილები; გამოსავალში ტირე არასდროს არის.
 *
 * ```ts
 * KartuliPhoneNumber.parse("555-12-34-56")?.formatted() // "+995 555 12 34 56"
 * KartuliPhoneNumber.parse("0322123456")?.formatted("local") // "032 2 12 34 56"
 * ```
 */
export class KartuliPhoneNumber {
    /** The 9 national digits: „555123456“. / 9 ეროვნული ციფრი. */
    readonly nationalNumber: string;
    readonly kind: KartuliPhoneNumberKind;
    /** „32“ for Tbilisi, otherwise 3 digits; `null` for mobiles. / თბილისისთვის „32“; მობილურს `null`. */
    readonly areaCode: string | null;

    private constructor(nationalNumber: string, kind: KartuliPhoneNumberKind, areaCode: string | null) {
        this.nationalNumber = nationalNumber;
        this.kind = kind;
        this.areaCode = areaCode;
    }

    /**
     * Reads `text` as a Georgian phone number, or `undefined` if it is not one.
     * კითხულობს `text`-ს ქართულ ტელეფონის ნომრად, ან `undefined`, თუ ასეთი არ არის.
     */
    static parse(text: string): KartuliPhoneNumber | undefined {
        let digits = "";
        let sawPlus = false;
        for (const character of text) {
            if (character >= "0" && character <= "9") digits += character;
            else if (character === "+" && digits === "" && !sawPlus) sawPlus = true;
            else if (!separators.has(character)) return undefined;
        }
        if (digits.startsWith("00" + country)) {
            if (sawPlus) return undefined;
            digits = digits.slice(2 + country.length);
        } else if (digits.startsWith(country) && digits.length === country.length + phoneNumber.nationalDigits) {
            digits = digits.slice(country.length);
        } else if (sawPlus) {
            return undefined;
        }
        const prefix = phoneNumber.localLandlinePrefix;
        const landline: readonly string[] = phoneNumber.landlineFirstDigits;
        if (digits.length === phoneNumber.nationalDigits + prefix.length && digits.startsWith(prefix)
            && landline.includes(digits[prefix.length]!)) {
            digits = digits.slice(prefix.length);
        }
        if (digits.length !== phoneNumber.nationalDigits) return undefined;
        const first = digits[0]!;
        if ((phoneNumber.mobileFirstDigits as readonly string[]).includes(first)) {
            return new KartuliPhoneNumber(digits, "mobile", null);
        }
        if (landline.includes(first)) {
            const two = phoneNumber.twoDigitAreaCodes.find((code) => digits.startsWith(code));
            return new KartuliPhoneNumber(digits, "landline", two ?? digits.slice(0, 3));
        }
        return undefined;
    }

    /**
     * The number with spaces, never dashes. / ნომერი ჰარებით, ტირეების გარეშე.
     */
    formatted(style: KartuliPhoneNumberStyle = "international"): string {
        const sizes = this.kind === "mobile"
            ? phoneNumber.groups.mobile
            : this.areaCode?.length === 2
                ? phoneNumber.groups.landlineTwoDigitArea
                : phoneNumber.groups.landlineThreeDigitArea;
        const groups: string[] = [];
        let index = 0;
        for (const size of sizes) {
            groups.push(this.nationalNumber.slice(index, index + size));
            index += size;
        }
        const body = groups.join(" ");
        if (style === "international") return `+${country} ${body}`;
        return this.kind === "landline" ? phoneNumber.localLandlinePrefix + body : body;
    }

    /** „+995555123456“: for links (`tel:`) and APIs. / ბმულებისა (`tel:`) და API-სთვის. */
    get e164(): string {
        return `+${country}${this.nationalNumber}`;
    }

    toString(): string {
        return this.formatted();
    }
}
