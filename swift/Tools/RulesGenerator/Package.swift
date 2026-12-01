// swift-tools-version: 6.0
// Generates the Swift tables of KartuliKit from the shared JSON in `rules/data`.
// KartuliKit-ის Swift ცხრილებს `rules/data`-ს საერთო JSON-იდან აგენერირებს.
//
//   swift run --package-path swift/Tools/RulesGenerator rules-generator          # write / ჩაწერა
//   swift run --package-path swift/Tools/RulesGenerator rules-generator --check  # CI: fail if out of date
import PackageDescription

let package = Package(
    name: "RulesGenerator",
    platforms: [.macOS(.v12)],
    products: [.executable(name: "rules-generator", targets: ["RulesGenerator"])],
    targets: [.executableTarget(name: "RulesGenerator")],
    swiftLanguageModes: [.v6]
)
