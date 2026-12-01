# KartuliKit for Kotlin (JVM and Android)

**Georgian language support for Android and the JVM.** The Kotlin port of the
[KartuliKit](https://github.com/lasha3901/KartuliKit) Swift package: same rules, same names, same tests.

**ქართული ენის მხარდაჭერა Android-ისა და JVM-ისთვის.** [ქართული სექცია ↓](#ქართულად)

> [!WARNING]
> **Work in progress, not on Maven Central yet.** Ported so far: Core, Casing, Translit, Numbers.
>
> **მუშაობა მიმდინარეობს, Maven Central-ზე ჯერ არ არის.** ჯერ გადმოტანილია: Core, Casing, Translit, Numbers.

- Kotlin/JVM library, Java 8 bytecode: works on Android (minSdk 21) and any JVM
- **Zero runtime dependencies** (only the Kotlin standard library)
- One artifact `com.lashasoft:kartulikit`, one package per module: `com.lashasoft.kartulikit.core`, `.casing` ...
- Every language rule passes the shared test cases in [`rules/tests`](../rules/tests), like the Swift package
- Apache-2.0

## Usage

```kotlin
import com.lashasoft.kartulikit.core.*
import com.lashasoft.kartulikit.casing.*
import com.lashasoft.kartulikit.translit.*
import com.lashasoft.kartulikit.numbers.*

"ᲗᲑᲘᲚᲘᲡᲘ".kartuliConverted(to = KartuliScript.MKHEDRULI)       // "თბილისი"
"ᲗᲑᲘᲚᲘ​ᲡᲘ".kartuliNormalized()                             // "თბილისი"
"iPhone-ის ეკრანი".containsGeorgian                             // true
"თბილისი და ქუთaისი".kartuliMixedScriptWords                    // ["ქუთaისი"]
"Save შენახვა".kartuliUppercased()                              // "SAVE ᲨᲔᲜᲐᲮᲕᲐ"
"iPhone-ის ეკრანი".kartuliUppercased(georgian = KartuliUppercasing.PRESERVE) // "IPHONE-ის ეკრანი"
"წყალტუბო".kartuliRomanized()                                   // "tsqaltubo"
"წყალტუბო".kartuliRomanized(KartuliRomanization.NATIONAL_WITH_APOSTROPHES) // "ts'q'alt'ubo"
"ᲗᲑᲘᲚᲘᲡᲘ".kartuliRomanized()                                    // "TBILISI"
"saqarTvelo".kartuliKeyboardLayoutFixed(KartuliLayoutConversion.LATIN_TO_GEORGIAN) // "საქართველო"
1985.kartuliWords                                               // "ათას ცხრაას ოთხმოცდახუთი"
21.kartuliOrdinalWords                                          // "ოცდამეერთე"
21.kartuliOrdinalShort                                          // "21-ე"
2026.kartuliAlphabeticNumeral()                                 // "ცკვ"
KartuliMoney(5, 30, KartuliMoney.Currency.LARI).words()         // "ხუთი ლარი და ოცდაათი თეთრი"
```

Names follow the Swift 1.0 API: Swift members on `String` or `Int` are Kotlin extensions with the same name
(`"თბილისი".kartuliRomanized()`), Swift argument labels are named parameters, and Swift enum cases are
Kotlin enum constants in upper case (`.mkhedruli` → `KartuliScript.MKHEDRULI`).

Mkhedruli → Mtavruli in `kartuliUppercased()` is done by KartuliKit itself, so it works on every Android version.
The built-in `lowercase()` turns Mtavruli into Mkhedruli on Android 9+ (Unicode 11); on older versions use
`kartuliNormalized()`.

## Development

```sh
cd kotlin
./gradlew check            # generated tables up to date + tests
./gradlew generateRules    # after changing ../rules/data/*.json
```

Rule tables in `src/main/kotlin/<module>/SharedRules.generated.kt` are generated from [`rules/data`](../rules/data):
change the JSON, never the generated file. Tests read [`rules/tests`](../rules/tests) and fail if a case file of
a ported module is not used.

## ქართულად

KartuliKit-ის Kotlin ვერსია Android-ისა და JVM-ისთვის: იგივე წესები, იგივე სახელები და იგივე ტესტები, რაც Swift
პაკეტში. runtime-ზე დამოკიდებულება არ აქვს (მხოლოდ Kotlin-ის სტანდარტული ბიბლიოთეკა), მუშაობს Android-ზე
(minSdk 21) და ნებისმიერ JVM-ზე.

- სახელები Swift 1.0-ისაა: `"თბილისი".kartuliRomanized()`, `21.kartuliWords()`.
- წესების ცხრილები `rules/data/*.json`-იდან გენერირდება (`./gradlew generateRules`); გენერირებულ ფაილს ხელით ნუ შეცვლი.
- ტესტები `rules/tests/*.json`-ს კითხულობს: `./gradlew check`.
- Maven Central-ზე (`com.lashasoft:kartulikit`) გამოქვეყნდება, როცა ყველა მოდული გადმოვა.
