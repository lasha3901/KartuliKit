// KartuliDates against the shared cases in rules/tests/dates.
// KartuliDates საერთო ტესტებით rules/tests/dates-იდან.

import { describe, test } from "node:test";
import assert from "node:assert/strict";
import {
    kartuliDuration, kartuliFormatted, kartuliMonth, kartuliRelative, kartuliTime, kartuliWeekday, monthName,
    weekdayName, type KartuliDateStyle, type KartuliDurationStyle, type KartuliMonth, type KartuliMonthForm,
    type KartuliWeekday, type KartuliWeekdayForm,
} from "../src/dates/index.js";
import type { KartuliNumberStyle } from "../src/numbers/index.js";
import { cases, everyCaseFileIsUsed, label } from "./support.js";

/**
 * The moment of a local time "yyyy-MM-dd HH:mm[:ss]" in `timeZone`.
 * ადგილობრივი დროის („yyyy-MM-dd HH:mm[:ss]“) მომენტი `timeZone`-ში.
 */
function localDate(text: string, timeZone: string): Date {
    const [y, mo, d, h, mi, s] = text.split(/[- :]/).map(Number) as number[];
    const wanted = Date.UTC(y!, mo! - 1, d!, h!, mi!, s ?? 0);
    const formatter = new Intl.DateTimeFormat("en-US", {
        timeZone, hourCycle: "h23", year: "numeric", month: "numeric", day: "numeric",
        hour: "numeric", minute: "numeric", second: "numeric",
    });
    let guess = wanted;
    for (let i = 0; i < 3; i++) {
        const p: Record<string, number> = {};
        for (const part of formatter.formatToParts(new Date(guess))) p[part.type] = Number(part.value);
        const shown = Date.UTC(p.year!, p.month! - 1, p.day!, p.hour! % 24, p.minute!, p.second!);
        guess += wanted - shown;
    }
    return new Date(guess);
}

describe("monthName", () => {
    for (const c of cases("dates", "month-name", "monthName")) {
        test(label(c), () => {
            assert.equal(monthName(c.input as KartuliMonth, c.options!.form as KartuliMonthForm), c.expected);
        });
    }
});

describe("weekdayName", () => {
    for (const c of cases("dates", "weekday-name", "weekdayName")) {
        test(label(c), () => {
            assert.equal(weekdayName(c.input as KartuliWeekday, c.options!.form as KartuliWeekdayForm), c.expected);
        });
    }
});

describe("kartuliFormatted", () => {
    for (const c of cases("dates", "format-date", "formatDate")) {
        test(label(c), () => {
            const { timeZone } = c.input;
            const style = c.options?.style as KartuliDateStyle | undefined;
            const options = { timeZone, ...(style ? { style } : {}), includesTime: c.options?.includesTime === true };
            assert.equal(kartuliFormatted(localDate(c.input.date, timeZone), options), c.expected);
        });
    }
});

describe("kartuliTime", () => {
    for (const c of cases("dates", "format-time", "formatTime")) {
        test(label(c), () => {
            assert.equal(kartuliTime(localDate(c.input.date, c.input.timeZone), { timeZone: c.input.timeZone }), c.expected);
        });
    }
});

describe("kartuliRelative", () => {
    for (const c of cases("dates", "relative-time", "relativeTime")) {
        test(label(c), () => {
            const { timeZone } = c.input;
            const numbers = c.options?.numbers as KartuliNumberStyle | undefined;
            const text = kartuliRelative(localDate(c.input.date, timeZone), {
                to: localDate(c.input.reference, timeZone), timeZone, ...(numbers ? { numbers } : {}),
            });
            assert.equal(text, c.expected);
        });
    }
});

describe("kartuliDuration", () => {
    for (const c of cases("dates", "duration", "duration")) {
        test(label(c), () => {
            const style = c.options?.style as KartuliDurationStyle | undefined;
            assert.equal(kartuliDuration(c.input, style ? { style } : {}), c.expected);
        });
    }
});

// JS-only checks. / მხოლოდ JS-ის შემოწმებები.
describe("kartuliMonth, kartuliWeekday", () => {
    test("in a time zone", () => {
        // 2026-11-30 22:30 UTC is 2026-12-01 02:30 in Tbilisi (UTC+4), a Tuesday.
        const date = new Date(Date.UTC(2026, 10, 30, 22, 30));
        assert.equal(kartuliMonth(date, { timeZone: "Asia/Tbilisi" }), "december");
        assert.equal(kartuliWeekday(date, { timeZone: "Asia/Tbilisi" }), "tuesday");
        assert.equal(kartuliMonth(date, { timeZone: "UTC" }), "november");
        assert.equal(kartuliWeekday(date, { timeZone: "UTC" }), "monday");
    });
});

everyCaseFileIsUsed("dates");
