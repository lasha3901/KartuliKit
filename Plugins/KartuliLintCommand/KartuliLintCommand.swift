// Command plugin: `swift package kartuli-lint [options] [paths]` checks the package's translations.
// Command plugin: `swift package kartuli-lint [options] [paths]` ამოწმებს პაკეტის თარგმანებს.
//
// Without paths it checks the whole package folder. Options are passed to kartuli-lint as they are.
// გზების გარეშე მთელ პაკეტს ამოწმებს. ოფციები kartuli-lint-ს ისე გადაეცემა, როგორც არის.

import Foundation
import PackagePlugin

@main
struct KartuliLintCommand: CommandPlugin {
    func performCommand(context: PluginContext, arguments: [String]) async throws {
        let tool = try context.tool(named: "kartuli-lint").url
        #if compiler(>=6.1)
        let packageDirectory = context.package.directoryURL
        #else
        let packageDirectory = URL(fileURLWithPath: context.package.directory.string)
        #endif
        var arguments = arguments
        if !arguments.contains(where: { !$0.hasPrefix("-") }) {
            arguments.append(packageDirectory.path)
        }
        let config = packageDirectory.appendingPathComponent(".kartuli-lint.json")
        if !arguments.contains("--config"), FileManager.default.fileExists(atPath: config.path) {
            arguments = ["--config", config.path] + arguments
        }
        let process = Process()
        process.executableURL = tool
        process.arguments = arguments
        try process.run()
        process.waitUntilExit()
        if process.terminationStatus != 0 {
            Diagnostics.error("kartuli-lint found errors (exit code \(process.terminationStatus))")
        }
    }
}
