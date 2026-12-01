// swift-tools-version: 6.0
// A tiny package that uses KartuliLintPlugin. CI builds it to check the plugin.
// პატარა პაკეტი, რომელიც KartuliLintPlugin-ს იყენებს. CI მას plugin-ის შესამოწმებლად აშენებს.
import PackageDescription

let package = Package(
    name: "LintPluginSample",
    defaultLocalization: "en",
    platforms: [.iOS(.v15), .macOS(.v12)],
    dependencies: [.package(path: "../../..")],
    targets: [
        .target(
            name: "Sample",
            resources: [.process("Resources")],
            plugins: [.plugin(name: "KartuliLintPlugin", package: "KartuliKit")]
        ),
    ]
)
