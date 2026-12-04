// KartuliSearch: Latin or Georgian queries, the wrong keyboard layout, prefixes and typos.
// KartuliSearch: ლათინური ან ქართული მოთხოვნა, არასწორი განლაგება, დასაწყისი და შეცდომები.

import KartuliSearch
import SwiftUI

struct SearchScreen: View {
    private enum Typos: String, CaseIterable, Identifiable {
        case none, automatic, one, two
        var id: Self { self }
        var label: String {
            switch self {
            case .none: ".none"
            case .automatic: ".automatic"
            case .one: ".maximum(1)"
            case .two: ".maximum(2)"
            }
        }
        var tolerance: KartuliSearch.TypoTolerance {
            switch self {
            case .none: .none
            case .automatic: .automatic
            case .one: .maximum(1)
            case .two: .maximum(2)
            }
        }
    }

    /// Sample texts to search in. / ტექსტები ძებნისთვის.
    private static let items = [
        "ბაღდათი", "თბილისი", "ქუთაისი", "ბათუმი", "რუსთავი", "გორი", "ზუგდიდი", "ფოთი", "ხაშური", "სამტრედია",
        "ზესტაფონი", "თელავი", "ახალციხე", "ოზურგეთი", "ქობულეთი", "წყალტუბო", "მცხეთა", "სიღნაღი",
        "ბორჯომი", "ყვარელი", "ჭიათურა", "ბაგრატის ტაძარი", "გელათის მონასტერი", "სვეტიცხოველი",
        "ჯვრის მონასტერი", "ვარძია", "ნარიყალა", "უფლისციხე", "შოთა რუსთაველის გამზირი",
    ]

    @State private var query = "bag"
    @State private var matchesPrefix = true
    @State private var typos = Typos.automatic

    private var configuredSearch: KartuliSearch {
        KartuliSearch(options: .init(matchesPrefix: matchesPrefix, typoTolerance: typos.tolerance))
    }

    var body: some View {
        let search = configuredSearch
        let results = Self.items.kartuliSearch(query, using: search) { $0 }
        Form {
            DemoSection("საძიებო ტექსტი") {
                InputField(title: "მაგალითად baghdati, wyaltubo, ბაგრატ", text: $query)
                ResultRow("key(for: query)", search.key(for: query))
                Toggle("matchesPrefix", isOn: $matchesPrefix).font(.callout.monospaced())
                Picker("typoTolerance", selection: $typos) {
                    ForEach(Typos.allCases) { Text($0.label).tag($0) }
                }
                .font(.callout.monospaced())
            }
            DemoSection("ნაპოვნია: \(results.count)") {
                ForEach(results, id: \.self) { item in
                    LabeledContent {
                        if let score = search.score(query, in: item) {
                            Text(score, format: .number.precision(.fractionLength(2)))
                                .monospacedDigit()
                        }
                    } label: {
                        Text(item)
                    }
                }
            }
        }
        .demoForm()
    }
}

#Preview { NavigationStack { SearchScreen() } }
