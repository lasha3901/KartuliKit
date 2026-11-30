# Changelog

## Unreleased (0.1.0)

- `KartuliCore`: script detection, mixed-script words, Mtavruli/Khutsuri → Mkhedruli, normalization.
- `KartuliCasing`: `kartuliUppercased(georgian:)`, SwiftUI `KartuliText` and `.georgianUppercasing(_:)`.
- `KartuliTranslit`: National romanization (2002), without apostrophes by default (`.nationalWithApostrophes` adds them); Georgian QWERTY layout conversion (macOS and iOS). Archaic letters romanized by pronunciation (provisional), Khutsuri like Mkhedruli.
- `KartuliNumbers`: cardinal words (vigesimal), ordinals (words and short form), money (lari, dollar, euro; zero parts omitted by default), alphabetic numerals (Mkhedruli, Asomtavruli).
- `KartuliCore`: `mkhedruliToAsomtavruli()`.
