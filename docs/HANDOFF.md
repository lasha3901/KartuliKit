# KartuliKit - handoff / გადაცემა (2026-11-29)

## Status / სტატუსი

- 4 modules, 46 tests, all passing on Linux (Swift 6.0). / 4 მოდული, 46 ტესტი, ყველა გადის Linux-ზე.
- **Not yet verified on macOS / iOS.** The SwiftUI code (`Sources/KartuliCasing/SwiftUI+Casing.swift`) has never been
  compiled. First thing to do: `swift build && swift test` on the Mac and the iOS Simulator build from CI.
  **macOS-ზე და iOS-ზე ჯერ არ შემოწმებულა.** SwiftUI კოდი ჯერ არ დაკომპილირებულა - ეს პირველი ნაბიჯია.
- Git: `main` with 4 commits (author: Lasha Gogsadze `8994116+lasha3901@users.noreply.github.com`). No remote yet.

| Module | Status |
|---|---|
| KartuliCore | ✅ done for v0.1 |
| KartuliCasing | ✅ done, SwiftUI part unverified on Apple platforms |
| KartuliTranslit | ✅ romanization + keyboard layout; informal translit postponed |
| KartuliNumbers | ✅ words, ordinals, money, alphabetic numerals; karagma missing |

## Push to GitHub / GitHub-ზე ატვირთვა

```sh
tar xzf KartuliKit-v0.1-draft.tar.gz && cd KartuliKit
git remote add origin git@github.com:lasha3901/KartuliKit.git
git push -u origin main
```

## Next steps for v0.1 / შემდეგი ნაბიჯები v0.1-ისთვის

1. Build and test on macOS; fix anything the SwiftUI code or Xcode 16 complains about. Check CI is green.
   macOS-ზე build და ტესტები; CI მწვანე უნდა იყოს.
2. Answer the open questions below and update code + tests. / ღია კითხვებზე პასუხი და კოდის განახლება.
3. DocC: add a `.docc` catalog per module with a short article (English + Georgian). / DocC კატალოგი თითოეულ მოდულს.
4. Optional for v0.1: `KartuliCasing` - check how `.textCase(.uppercase)` behaves in a real app (List section header,
   `Button` styles) and add a small demo/preview. / რეალურ აპში შემოწმება.
5. Tag `0.1.0` and add a GitHub release. / `0.1.0` tag და release.

## Open questions / ღია კითხვები (from docs/API-v0.1.md)

- **C1.** Uppercasing default `.preserve`, `.mtavruli` for headings - correct? / სწორია?
- **C2.** Khutsuri keeps Unicode casing (Nuskhuri ↔ Asomtavruli)? / ხუცური Unicode-ის რეგისტრით?
- **N5c.** Karagma (titlo) character and placement - Lasha is researching. / ქარაგმის სიმბოლო - Lasha მოიძიებს.
- **N6.** Add ტრილიონი (10¹²)? Max is now 999 999 999 999. / ტრილიონი დავამატოთ?
- **T3 ⚠️.** Archaic-letter romanization values are provisional - verify later. / არქაული ასოები - გადასამოწმებელი.

## Later / შემდეგ (v0.2+)

- Informal Latin → Georgian: needs a base Georgian word list with an Apache-2.0-compatible license, to rank
  candidates (`kudi` → ქუდი / კუდი). / საჭიროა სიტყვების ბაზა თავსებადი ლიცენზიით.
- v0.2: KartuliSearch, KartuliTypography, `kartuli-lint` CLI. Lasha will give the starting glossary rules.
- v0.3: KartuliDates, KartuliFormat, lint build plugin. v0.4: KartuliGrammar. v1.0: stable API, DocC, KartuliUI.
