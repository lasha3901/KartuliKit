// KartuliNumbers: numbers and ordinals in words, money, alphabetic numerals.
// KartuliNumbers: რიცხვები და რიგობითები სიტყვებით, თანხა, ანბანური რიცხვები.

import KartuliNumbers
import SwiftUI

struct NumbersScreen: View {
    @State private var numberText = "1984"
    @State private var amountText = "5.30"
    @State private var currency = KartuliMoney.Currency.lari
    @State private var includeZeroMajor = false
    @State private var includeZeroMinor = false

    private var number: Int? { Int(numberText.filter { !$0.isWhitespace }) }
    private var money: KartuliMoney? { KartuliMoney(parsing: amountText, currency: currency) }

    var body: some View {
        Form {
            DemoSection("რიცხვი") {
                InputField(title: "მთელი რიცხვი", text: $numberText)
                    #if os(iOS)
                    .keyboardType(.numbersAndPunctuation)
                    #endif
                if let number {
                    ResultRow("kartuliWords", number.kartuliWords)
                    ResultRow("kartuliOrdinalWords", number.kartuliOrdinalWords)
                    ResultRow("kartuliOrdinalShort", number.kartuliOrdinalShort)
                    ResultRow("kartuliAlphabeticNumeral()", number.kartuliAlphabeticNumeral())
                    ResultRow("kartuliAlphabeticNumeral(.asomtavruli)", number.kartuliAlphabeticNumeral(.asomtavruli))
                } else {
                    Text("შეიყვანე მთელი რიცხვი").foregroundStyle(.secondary)
                }
            }
            DemoSection("თანხა სიტყვებით") {
                InputField(title: "თანხა", text: $amountText)
                    #if os(iOS)
                    .keyboardType(.numbersAndPunctuation)
                    #endif
                Picker("ვალუტა", selection: $currency) {
                    ForEach(KartuliMoney.Currency.allCases, id: \.self) { currency in
                        Text(currency.majorUnitName).tag(currency)
                    }
                }
                .pickerStyle(.segmented)
                Toggle("includeZeroMajor", isOn: $includeZeroMajor).font(.callout.monospaced())
                Toggle("includeZeroMinor", isOn: $includeZeroMinor).font(.callout.monospaced())
                if let money {
                    ResultRow(
                        "words(includeZeroMajor:includeZeroMinor:)",
                        money.words(includeZeroMajor: includeZeroMajor, includeZeroMinor: includeZeroMinor)
                    )
                } else {
                    Text("მაგალითად 5.30").foregroundStyle(.secondary)
                }
            }
        }
        .demoForm()
    }
}

extension KartuliMoney {
    /// Reads "5.30", "5,30", "-12", "1 234.5" into minor units, or `nil`.
    /// კითხულობს „5.30“, „5,30“, „-12“, „1 234.5“ წვრილ ერთეულებად, ან `nil`.
    init?(parsing text: String, currency: Currency) {
        var text = text.filter { !$0.isWhitespace }.replacingOccurrences(of: ",", with: ".")
        let negative = text.hasPrefix("-")
        if negative { text.removeFirst() }
        let parts = text.split(separator: ".", omittingEmptySubsequences: false)
        guard (1...2).contains(parts.count), let major = Int(parts[0].isEmpty ? "0" : parts[0]) else { return nil }
        var minor = 0
        if parts.count == 2 {
            let digits = parts[1]
            guard digits.count <= 2, digits.allSatisfy({ $0.isASCII && $0.isNumber }), let value = Int(digits.isEmpty ? "0" : digits) else { return nil }
            minor = digits.count == 1 ? value * 10 : value
        }
        let total = major.multipliedReportingOverflow(by: 100)
        guard !total.overflow else { return nil }
        self.init(minorUnits: (total.partialValue + minor) * (negative ? -1 : 1), currency: currency)
    }
}

#Preview { NavigationStack { NumbersScreen() } }
