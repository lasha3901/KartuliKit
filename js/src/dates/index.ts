// KartuliDates: month and weekday forms, „2026 წლის 30 ნოემბერი“, 24-hour time, relative time, durations.
// KartuliDates: თვეებისა და კვირის დღეების ფორმები, თარიღი, 24-საათიანი დრო, ფარდობითი დრო, ხანგრძლივობა.
//
// Time zones use the built-in Intl API, so they work in browsers and in Node.js.
// დროის სარტყლები ჩაშენებულ Intl API-ს იყენებს, ამიტომ ბრაუზერშიც და Node.js-შიც მუშაობს.

import { kartuliWords, type KartuliNumberStyle } from "../numbers/index.js";
import { duration, months, relativeTime, weekdays } from "./rules.generated.js";

/** A month, `"january"` ... `"december"`. / თვე. */
export type KartuliMonth = (typeof months.months)[number]["id"];

/** All months, January first. / ყველა თვე, იანვრიდან. */
export const kartuliMonthCases: readonly KartuliMonth[] = months.months.map((m) => m.id);

/**
 * A month form: nominative (ნოემბერი), genitive (ნოემბრის), dative (ნოემბერს), inside (ნოემბერში),
 * until (ნოემბრამდე), from (ნოემბრიდან).
 * თვის ფორმა: სახელობითი, ნათესაობითი, მიცემითი, -ში, -მდე, -დან.
 */
export type KartuliMonthForm = "nominative" | "genitive" | "dative" | "inside" | "until" | "from";

/**
 * The name of `month` in `form`.
 * `month`-ის სახელი `form` ფორმაში.
 *
 * ```ts
 * monthName("november") // "ნოემბერი"
 * monthName("november", "inside") // "ნოემბერში"
 * ```
 */
export function monthName(month: KartuliMonth, form: KartuliMonthForm = "nominative"): string {
    return months.months.find((m) => m.id === month)![form];
}

/** A weekday, `"sunday"` ... `"saturday"`. / კვირის დღე. */
export type KartuliWeekday = (typeof weekdays.weekdays)[number]["id"];

/** All weekdays, Sunday first (as in JavaScript's `getDay()`). / ყველა დღე, კვირიდან (როგორც `getDay()`). */
export const kartuliWeekdayCases: readonly KartuliWeekday[] = weekdays.weekdays.map((w) => w.id);

/**
 * A weekday form: nominative (კვირა), genitive (კვირის), dative (კვირას), recurring (კვირაობით),
 * until (კვირამდე), from (კვირიდან). There is no -ში form.
 * კვირის დღის ფორმა; -ში ფორმა არ არის.
 */
export type KartuliWeekdayForm = "nominative" | "genitive" | "dative" | "recurring" | "until" | "from";

/**
 * The name of `weekday` in `form`.
 * `weekday`-ის სახელი `form` ფორმაში.
 *
 * ```ts
 * weekdayName("sunday", "recurring") // "კვირაობით"
 * ```
 */
export function weekdayName(weekday: KartuliWeekday, form: KartuliWeekdayForm = "nominative"): string {
    return weekdays.weekdays.find((w) => w.id === weekday)![form];
}

/** A time zone option: an IANA name (`"Asia/Tbilisi"`); the default is the device's. / დროის სარტყელი. */
export interface KartuliTimeZoneOptions {
    timeZone?: string;
}

interface LocalParts { year: number; month: number; day: number; hour: number; minute: number; weekday: number }

const formatters = new Map<string, Intl.DateTimeFormat>();
const weekdayIndex: Readonly<Record<string, number>> = { Sun: 0, Mon: 1, Tue: 2, Wed: 3, Thu: 4, Fri: 5, Sat: 6 };

/** The calendar parts of `date` in `timeZone`. / `date`-ის ნაწილები `timeZone`-ში. */
function localParts(date: Date, timeZone: string | undefined): LocalParts {
    const key = timeZone ?? "";
    let formatter = formatters.get(key);
    if (formatter === undefined) {
        formatter = new Intl.DateTimeFormat("en-US", {
            timeZone, calendar: "gregory", numberingSystem: "latn", hourCycle: "h23", era: "short",
            year: "numeric", month: "numeric", day: "numeric", hour: "numeric", minute: "numeric", weekday: "short",
        });
        formatters.set(key, formatter);
    }
    const parts: Record<string, string> = {};
    for (const part of formatter.formatToParts(date)) parts[part.type] = part.value;
    const year = Number(parts.year);
    return {
        year: parts.era === "BC" || parts.era === "B" ? 1 - year : year,
        month: Number(parts.month),
        day: Number(parts.day),
        hour: Number(parts.hour) % 24,
        minute: Number(parts.minute),
        weekday: weekdayIndex[parts.weekday!] ?? 0,
    };
}

const twoDigits = (value: number) => String(value).padStart(2, "0");

/**
 * The month of `date`. / `date`-ის თვე.
 */
export function kartuliMonth(date: Date, options: KartuliTimeZoneOptions = {}): KartuliMonth {
    return kartuliMonthCases[localParts(date, options.timeZone).month - 1]!;
}

/**
 * The weekday of `date`. / `date`-ის კვირის დღე.
 */
export function kartuliWeekday(date: Date, options: KartuliTimeZoneOptions = {}): KartuliWeekday {
    return kartuliWeekdayCases[localParts(date, options.timeZone).weekday]!;
}

/**
 * The 24-hour time of `date`, `HH:mm`, no AM/PM: „09:05“.
 * `date`-ის 24-საათიანი დრო, `HH:mm`, AM/PM-ის გარეშე: „09:05“.
 */
export function kartuliTime(date: Date, options: KartuliTimeZoneOptions = {}): string {
    const parts = localParts(date, options.timeZone);
    return `${twoDigits(parts.hour)}:${twoDigits(parts.minute)}`;
}

/**
 * `"long"` („2026 წლის 30 ნოემბერი“, default) or `"dayMonthYear"` („30 ნოემბერი, 2026“).
 * `"long"` (ნაგულისხმევი) ან `"dayMonthYear"`.
 */
export type KartuliDateStyle = "long" | "dayMonthYear";

/**
 * `date` as a Georgian date, with the time after a comma if `includesTime` is `true`.
 * `date` ქართულ თარიღად; `includesTime`-ით დრო მძიმის შემდეგ.
 *
 * ```ts
 * kartuliFormatted(date) // "2026 წლის 30 ნოემბერი"
 * kartuliFormatted(date, { style: "dayMonthYear" }) // "30 ნოემბერი, 2026"
 * kartuliFormatted(date, { includesTime: true }) // "2026 წლის 30 ნოემბერი, 14:30"
 * ```
 */
export function kartuliFormatted(
    date: Date,
    options: { style?: KartuliDateStyle; includesTime?: boolean } & KartuliTimeZoneOptions = {},
): string {
    const parts = localParts(date, options.timeZone);
    const month = monthName(kartuliMonthCases[parts.month - 1]!);
    let text = (options.style ?? "long") === "long"
        ? `${parts.year} წლის ${parts.day} ${month}`
        : `${parts.day} ${month}, ${parts.year}`;
    if (options.includesTime) text += `, ${twoDigits(parts.hour)}:${twoDigits(parts.minute)}`;
    return text;
}

// Calendar arithmetic on plain dates, like Foundation's Calendar: adding months keeps the day,
// or uses the last day of a shorter month.
// კალენდარული გამოთვლა უბრალო თარიღებზე, როგორც Foundation-ის Calendar-ში: თვის დამატება დღეს ინარჩუნებს,
// ან უფრო მოკლე თვის ბოლო დღეს იღებს.
interface PlainDate { year: number; month: number; day: number }

const daysInMonth = (year: number, month: number) => new Date(Date.UTC(year, month, 0)).getUTCDate();
const dayNumber = (d: PlainDate) => Date.UTC(d.year, d.month - 1, d.day) / 86_400_000;
const compare = (a: PlainDate, b: PlainDate) => dayNumber(a) - dayNumber(b);

function addMonths(d: PlainDate, count: number): PlainDate {
    const index = d.year * 12 + (d.month - 1) + count;
    const year = Math.floor(index / 12), month = (index % 12) + 1;
    return { year, month, day: Math.min(d.day, daysInMonth(year, month)) };
}

/** Whole years, then whole months from `from` to `to` (`from` ≤ `to`). / სრული წლები, მერე სრული თვეები. */
function yearsAndMonths(from: PlainDate, to: PlainDate): { years: number; months: number } {
    let total = (to.year - from.year) * 12 + (to.month - from.month);
    while (total > 0 && compare(addMonths(from, total), to) > 0) total--;
    return { years: Math.floor(total / 12), months: total % 12 };
}

/**
 * How long before or after `to` (default: now) `date` is: „5 წუთის წინ“, „ხვალ“, „2 წელიწადში“.
 * Under 24 hours minutes and hours count; from 24 hours calendar days in `timeZone`. With `numbers: "words"`
 * numbers are words, and in the future a number word drops its final ი („ორ წელიწადში“).
 * რამდენი ხნით ადრე ან გვიან არის `date` `to`-სთან (ნაგულისხმევად - ახლა) შედარებით. 24 საათამდე წუთები და
 * საათები ითვლება; 24 საათიდან კალენდარული დღეები. `numbers: "words"`-ით რიცხვები სიტყვებია, მომავალში
 * რიცხვის სიტყვას ბოლო ი ეკვეცება („ორ წელიწადში“).
 */
export function kartuliRelative(
    date: Date,
    options: { to?: Date; numbers?: KartuliNumberStyle } & KartuliTimeZoneOptions = {},
): string {
    const reference = options.to ?? new Date();
    const seconds = (date.getTime() - reference.getTime()) / 1000;
    const past = seconds < 0;
    const distance = Math.abs(seconds);
    const number = (value: number): string => {
        const words = options.numbers === "words" ? kartuliWords(value) : undefined;
        if (words === undefined) return String(value);
        // Future: the number loses its final ი before -ში. / მომავალი: -ში-ს წინ ბოლო ი ეკვეცება.
        return !past && words.endsWith("ი") ? words.slice(0, -1) : words;
    };
    const phrase = (value: number, unit: { past: string; future: string }) =>
        `${number(value)} ${past ? `${unit.past} ${relativeTime.ago}` : unit.future}`;
    const pick = (pair: { past: string; future: string }) => (past ? pair.past : pair.future);

    if (distance < 60) return pick(relativeTime.underAMinute);
    if (distance < 3600) return phrase(Math.floor(distance / 60), relativeTime.units.minute);
    if (distance < 86_400) return phrase(Math.floor(distance / 3600), relativeTime.units.hour);

    const a = localParts(past ? date : reference, options.timeZone);
    const b = localParts(past ? reference : date, options.timeZone);
    const { years, months: monthCount } = yearsAndMonths(a, b);
    if (years >= 1) return phrase(years, relativeTime.units.year);
    if (monthCount >= 1) return phrase(monthCount, relativeTime.units.month);
    const days = Math.max(1, Math.round(dayNumber(b) - dayNumber(a)));
    if (days === 1) return pick(relativeTime.oneDay);
    if (days === 2) return pick(relativeTime.twoDays);
    if (days < 7) return phrase(days, relativeTime.units.day);
    return phrase(Math.floor(days / 7), relativeTime.units.week);
}

/**
 * `"full"` („1 საათი, 5 წუთი და 30 წამი“, default) or `"short"` („1 სთ 5 წთ 30 წმ“).
 * `"full"` (ნაგულისხმევი) ან `"short"`.
 */
export type KartuliDurationStyle = "full" | "short";

/**
 * `seconds` as days, hours, minutes and seconds; zero parts are left out, the sign and fractions are dropped.
 * `seconds` დღეებად, საათებად, წუთებად და წამებად; ნულოვანი ნაწილები, ნიშანი და წილადი გამოტოვებულია.
 *
 * ```ts
 * kartuliDuration(3930) // "1 საათი, 5 წუთი და 30 წამი"
 * kartuliDuration(3930, { style: "short" }) // "1 სთ 5 წთ 30 წმ"
 * ```
 */
export function kartuliDuration(seconds: number, options: { style?: KartuliDurationStyle } = {}): string {
    let rest = Number.isFinite(seconds) ? Math.floor(Math.abs(seconds)) : 0;
    const units = duration.units.map((unit) => {
        const value = Math.floor(rest / unit.seconds);
        rest %= unit.seconds;
        return { value, full: unit.full, short: unit.short };
    });
    let parts = units.filter((u) => u.value > 0);
    if (parts.length === 0) parts = [units[units.length - 1]!];
    if (options.style === "short") return parts.map((u) => `${u.value} ${u.short}`).join(" ");
    const words = parts.map((u) => `${u.value} ${u.full}`);
    if (words.length === 1) return words[0]!;
    return `${words.slice(0, -1).join(", ")} ${duration.joiner} ${words[words.length - 1]}`;
}
