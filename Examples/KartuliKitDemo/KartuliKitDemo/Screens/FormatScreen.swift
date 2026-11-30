// KartuliFormat: prices „1 234.50 ₾“ and phone numbers „+995 555 12 34 56“.
// KartuliFormat: ფასები „1 234.50 ₾“ და ტელეფონის ნომრები „+995 555 12 34 56“.

import KartuliFormat
import KartuliNumbers
import SwiftUI

struct FormatScreen: View {
    @State private var amountText = "1234.50"
    @State private var currency = Money.Currency.lari
    @State private var alwaysShowsMinor = false
    @State private var phoneText = "555-12-34-56"

    var body: some View {
        let phone = KartuliPhoneNumber(phoneText)
        Form {
            DemoSection("ფასი") {
                InputField(title: "თანხა", text: $amountText)
                    #if os(iOS)
                    .keyboardType(.numbersAndPunctuation)
                    #endif
                Picker("ვალუტა", selection: $currency) {
                    ForEach(Money.Currency.allCases, id: \.self) { Text($0.symbol).tag($0) }
                }
                .pickerStyle(.segmented)
                Toggle("alwaysShowsMinor", isOn: $alwaysShowsMinor).font(.callout.monospaced())
                if let money = Money(parsing: amountText, currency: currency) {
                    ResultRow("kartuliFormatted()", money.kartuliFormatted(alwaysShowsMinor: alwaysShowsMinor))
                    ResultRow("kartuliWords()", money.kartuliWords())
                } else {
                    Text("მაგალითად 1234.50").foregroundStyle(.secondary)
                }
            }
            DemoSection("ტელეფონის ნომერი") {
                InputField(title: "ნომერი", text: $phoneText)
                    #if os(iOS)
                    .keyboardType(.phonePad)
                    #endif
                if let phone {
                    ResultRow("formatted()", phone.formatted())
                    ResultRow("formatted(.local)", phone.formatted(.local))
                    ResultRow("e164", phone.e164)
                    ResultRow("kind", ".\(String(describing: phone.kind))")
                    ResultRow("areaCode", phone.areaCode)
                } else {
                    ResultRow("KartuliPhoneNumber(_:)", "nil")
                }
            }
            DemoSection("მაგალითები") {
                ForEach(["+995 555 12 34 56", "032 2 12 34 56", "0422 27 12 34", "995555123456"], id: \.self) { sample in
                    Button(sample) { phoneText = sample }
                }
            }
        }
        .demoForm()
    }
}

#Preview { NavigationStack { FormatScreen() } }
