// Generated from rules/data/typography/*.json by js/scripts/generate-rules.mjs.
// Do not edit: change the JSON and run `npm run generate` in js/.
// გენერირებულია js/scripts/generate-rules.mjs-ით. არ შეცვალო: შეცვალე JSON და გაუშვი `npm run generate`.

/**
 * Georgian quotes: „ opens and “ closes, nested quotes too. These pairs are replaced when their content has a Georgian letter; single quotes '…' are never touched.
 * ქართული ბრჭყალები: „ იხსნება, “ იხურება, ჩადგმულიც იგივე წყვილით. ეს წყვილები იცვლება, თუ შიგთავსში ქართული ასოა; ერთმაგი '…' არასდროს იცვლება.
 * Source / წყარო: Lasha 2026-11-29
 */
export const quotes = {
  "open": "„",
  "close": "“",
  "replaced": [
    {
      "name": "straight",
      "open": "\"",
      "close": "\""
    },
    {
      "name": "curly",
      "open": "“",
      "close": "”"
    },
    {
      "name": "angle",
      "open": "«",
      "close": "»"
    }
  ],
  "untouched": ["'"]
} as const;
