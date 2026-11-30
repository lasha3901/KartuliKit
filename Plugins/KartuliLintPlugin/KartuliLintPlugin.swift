// Build plugin: runs kartuli-lint on a target's Georgian translations, so warnings and errors show in Xcode.
// Build plugin: kartuli-lint-ს უშვებს target-ის ქართულ თარგმანებზე, რომ შეცდომები Xcode-ში გამოჩნდეს.
//
// Checks every .xcstrings file and every ka.lproj/*.strings file of the target. Uses .kartuli-lint.json from
// the target folder, or else from the package / project root. Placeholder errors fail the build.
// ამოწმებს target-ის ყველა .xcstrings და ka.lproj/*.strings ფაილს. კონფიგურაციას იღებს .kartuli-lint.json-იდან
// target-ის საქაღალდეში, ან პაკეტის / პროექტის ძირში. placeholder-ების შეცდომა build-ს აჩერებს.

import Foundation
import PackagePlugin

@main
struct KartuliLintPlugin: BuildToolPlugin {
    func createBuildCommands(context: PluginContext, target: Target) async throws -> [Command] {
        guard let target = target as? SourceModuleTarget else { return [] }
        let files = target.sourceFiles.map(\.url)
        // `directoryURL` needs tools version 6.1; the package uses 6.0, so read the `Path`.
        // `directoryURL`-ს tools 6.1 სჭირდება; პაკეტი 6.0-ზეა, ამიტომ `Path`-ს ვკითხულობთ.
        let configs = [URL(fileURLWithPath: target.directory.string), URL(fileURLWithPath: context.package.directory.string)]
        return try Self.commands(
            tool: context.tool(named: "kartuli-lint").url,
            files: files,
            configCandidates: configs,
            workDirectory: context.pluginWorkDirectoryURL,
            name: target.name
        )
    }

    /// One lint command over the localization files, with a stamp file as output so it reruns only when they change.
    static func commands(tool: URL, files: [URL], configCandidates: [URL], workDirectory: URL, name: String) -> [Command] {
        let localizations = files.filter { url in
            switch url.pathExtension {
            case "xcstrings": return true
            case "strings": return url.deletingLastPathComponent().lastPathComponent == "ka.lproj"
            default: return false
            }
        }
        guard !localizations.isEmpty else { return [] }
        var arguments: [String] = []
        var inputs = localizations
        if let config = configCandidates
            .map({ $0.appendingPathComponent(".kartuli-lint.json") })
            .first(where: { FileManager.default.fileExists(atPath: $0.path) }) {
            arguments += ["--config", config.path]
            inputs.append(config)
        }
        let stamp = workDirectory.appendingPathComponent("kartuli-lint-\(name).stamp")
        arguments += ["--stamp", stamp.path]
        arguments += localizations.map(\.path)
        return [.buildCommand(
            displayName: "kartuli-lint \(name)",
            executable: tool,
            arguments: arguments,
            inputFiles: inputs,
            outputFiles: [stamp]
        )]
    }
}

#if canImport(XcodeProjectPlugin)
import XcodeProjectPlugin

extension KartuliLintPlugin: XcodeBuildToolPlugin {
    func createBuildCommands(context: XcodePluginContext, target: XcodeTarget) throws -> [Command] {
        let files = target.inputFiles.map(\.url)
        let root = URL(fileURLWithPath: context.xcodeProject.directory.string)
        return try Self.commands(
            tool: context.tool(named: "kartuli-lint").url,
            files: files,
            configCandidates: [root],
            workDirectory: context.pluginWorkDirectoryURL,
            name: target.displayName
        )
    }
}
#endif
