// Loads the shared test cases from rules/tests (tests only, never in the package).
// კითხულობს საერთო ტესტებს rules/tests-იდან (მხოლოდ ტესტებისთვის, პაკეტში არ შედის).

import { readFileSync, readdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { test } from "node:test";
import assert from "node:assert/strict";

// .build/test/support.js → repository root / რეპოზიტორიის ფესვი
const testsRoot = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "..", "rules", "tests");

export interface Case {
    input: any;
    expected: any;
    options?: Record<string, any>;
    provisional?: boolean;
    note?: string;
}

const loaded = new Map<string, Set<string>>();

/**
 * The cases of `rules/tests/<module>/<file>.json`; `function` must match.
 * `rules/tests/<module>/<file>.json`-ის ტესტები; `function` უნდა ემთხვეოდეს.
 */
export function cases(module: string, file: string, functionName: string): Case[] {
    const json = JSON.parse(readFileSync(join(testsRoot, module, `${file}.json`), "utf8"));
    assert.equal(json.function, functionName, `${module}/${file}.json`);
    if (!loaded.has(module)) loaded.set(module, new Set());
    loaded.get(module)!.add(`${file}.json`);
    return json.cases;
}

/** A readable test name. / ტესტის გასაგები სახელი. */
export function label(c: Case): string {
    const options = c.options ? ` ${JSON.stringify(c.options)}` : "";
    return `${JSON.stringify(c.input)}${options} → ${JSON.stringify(c.expected)}${c.provisional ? " ⚠️" : ""}`;
}

/**
 * Call last in a module's test file: every shared case file of the module must be used.
 * გამოიძახე მოდულის ტესტების ბოლოს: მოდულის ყველა საერთო ფაილი უნდა იყოს გამოყენებული.
 */
export function everyCaseFileIsUsed(module: string): void {
    test(`every rules/tests/${module} file is used`, () => {
        const all = readdirSync(join(testsRoot, module)).filter((f) => f.endsWith(".json")).sort();
        assert.deepEqual([...(loaded.get(module) ?? [])].sort(), all);
    });
}
