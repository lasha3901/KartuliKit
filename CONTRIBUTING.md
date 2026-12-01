# Contributing / წვლილის შეტანა

Thank you for helping! / მადლობა დახმარებისთვის!

## Language rules / ენობრივი წესები

- Rules, tables and examples live in shared JSON in [`rules/`](rules/README.md), used by every language port.
  Change the JSON, then run `swift run --package-path swift/Tools/RulesGenerator rules-generator`.
  წესები, ცხრილები და მაგალითები საერთო JSON-შია ([`rules/`](rules/README.md)), ყველა ენის ვერსიისთვის.
  შეცვალე JSON, მერე გაუშვი `swift run --package-path swift/Tools/RulesGenerator rules-generator`.
- Every rule needs test cases in `rules/tests` with **real Georgian examples**. / ყველა წესს სჭირდება ტესტი `rules/tests`-ში **რეალური მაგალითებით**.
- Add a source when you can (dictionary, standard, decree). / თუ შეიძლება, მიუთითე წყარო (ლექსიკონი, სტანდარტი, ბრძანებულება).
- Rules are reviewed by a native speaker before merge. / წესებს merge-მდე ქართულენოვანი ამოწმებს.
- In Georgian text use a short hyphen with spaces ( - ), not an em dash (—), and „ასეთ“ quotes.
  ქართულ ტექსტში გამოიყენე მოკლე დეფისი ( - ), არა em dash (—), და „ასეთი“ ბრჭყალები.

## Code / კოდი

- Swift 6 language mode, no dependencies. / Swift 6, dependency-ების გარეშე.
- Public API has DocC comments in English and Georgian. / საჯარო API-ს აქვს DocC კომენტარი ორ ენაზე.
- Tests use Swift Testing (`import Testing`). / ტესტები Swift Testing-ით.
- Run `swift test` before opening a pull request. / pull request-მდე გაუშვი `swift test`.
