// KartuliKit for Kotlin: one library (JVM bytecode 1.8, works on Android), zero runtime dependencies.
// KartuliKit Kotlin-ისთვის: ერთი ბიბლიოთეკა (JVM 1.8 bytecode, მუშაობს Android-ზე), runtime dependency-ების გარეშე.

import com.vanniktech.maven.publish.JavadocJar
import com.vanniktech.maven.publish.KotlinJvm
import com.vanniktech.maven.publish.SonatypeHost
import org.jetbrains.kotlin.gradle.dsl.JvmTarget
import org.jetbrains.kotlin.gradle.dsl.KotlinVersion

plugins {
    kotlin("jvm") version "2.1.21"
    id("com.vanniktech.maven.publish") version "0.30.0"
}

group = "com.lashasoft"
version = "1.0.0"

kotlin {
    explicitApi()
    // Usable from projects on Kotlin 1.9 and newer. / გამოიყენება Kotlin 1.9 და უფრო ახალ პროექტებში.
    coreLibrariesVersion = "1.9.24"
    compilerOptions {
        apiVersion.set(KotlinVersion.KOTLIN_1_9)
        languageVersion.set(KotlinVersion.KOTLIN_1_9)
        jvmTarget.set(JvmTarget.JVM_1_8)
        freeCompilerArgs.add("-Xjdk-release=1.8")
    }
}

java {
    sourceCompatibility = JavaVersion.VERSION_1_8
    targetCompatibility = JavaVersion.VERSION_1_8
}

// Maven Central (central.sonatype.com): `./gradlew publishAndReleaseToMavenCentral`, run by
// .github/workflows/kotlin-publish.yml with the secrets in Lasha's to-do list. `./gradlew publishToMavenLocal` needs no keys.
// Maven Central: `./gradlew publishAndReleaseToMavenCentral`, უშვებს .github/workflows/kotlin-publish.yml.
mavenPublishing {
    configure(KotlinJvm(javadocJar = JavadocJar.Empty(), sourcesJar = true))
    publishToMavenCentral(SonatypeHost.CENTRAL_PORTAL)
    if (providers.gradleProperty("signingInMemoryKey").isPresent) signAllPublications()
    coordinates("com.lashasoft", "kartulikit", version.toString())
    pom {
        name.set("KartuliKit")
        description.set(
            "Georgian language support for Kotlin and Android: scripts, Mtavruli, romanization, numbers in words, " +
                "dates, grammar, search. Same rules and tests as the KartuliKit Swift package.",
        )
        inceptionYear.set("2026")
        url.set("https://kartulikit.lashasoft.com")
        licenses {
            license {
                name.set("Apache-2.0")
                url.set("https://www.apache.org/licenses/LICENSE-2.0.txt")
                distribution.set("repo")
            }
        }
        developers {
            developer {
                id.set("lasha3901")
                name.set("Lasha Gogsadze")
                url.set("https://github.com/lasha3901")
            }
        }
        scm {
            url.set("https://github.com/lasha3901/KartuliKit")
            connection.set("scm:git:https://github.com/lasha3901/KartuliKit.git")
            developerConnection.set("scm:git:ssh://git@github.com/lasha3901/KartuliKit.git")
        }
    }
}

dependencies {
    // Tests only: JUnit and a JSON reader for rules/tests. / მხოლოდ ტესტებისთვის: JUnit და JSON rules/tests-ისთვის.
    testImplementation(kotlin("test"))
    testImplementation("org.junit.jupiter:junit-jupiter:5.11.4")
    testImplementation("org.jetbrains.kotlinx:kotlinx-serialization-json:1.7.3")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}

tasks.test {
    useJUnitPlatform()
    // Tests read the shared cases from rules/tests. / ტესტები საერთო ტესტებს rules/tests-იდან კითხულობს.
    systemProperty("kartulikit.rules", rootDir.resolve("../rules").absolutePath)
    inputs.dir("../rules").withPropertyName("rules")
    testLogging {
        events("failed")
        showStandardStreams = false
        exceptionFormat = org.gradle.api.tasks.testing.logging.TestExceptionFormat.FULL
    }
}

// Shared rule tables / საერთო წესების ცხრილები
//
// `./gradlew generateRules` writes `src/main/kotlin/<module>/SharedRules.generated.kt` from
// `../rules/data/<module>/*.json` for every module that already has a folder in `src/main/kotlin`.
// `./gradlew checkGeneratedRules` (part of `check`) fails if a generated file is out of date.
// The library never reads JSON at run time.
//
// `./gradlew generateRules` წერს `src/main/kotlin/<module>/SharedRules.generated.kt`-ს
// `../rules/data/<module>/*.json`-იდან იმ მოდულებისთვის, რომლებსაც `src/main/kotlin`-ში საქაღალდე აქვს.
// `./gradlew checkGeneratedRules` (`check`-ის ნაწილი) ჩავარდება, თუ გენერირებული ფაილი ძველია.
// ბიბლიოთეკა JSON-ს გაშვებისას არ კითხულობს.

/** Kotlin source for one JSON value. / ერთი JSON მნიშვნელობის Kotlin კოდი. */
fun kotlinLiteral(value: Any?, indent: String = ""): String {
    val inner = "$indent    "
    fun isPlain(v: Any?) = v !is Map<*, *> && v !is List<*>
    return when (value) {
        null -> "null"
        is String -> kotlinString(value)
        is Boolean -> value.toString()
        is java.math.BigDecimal -> "${value.toDouble()}"
        is Number -> value.toLong().let { if (it in Int.MIN_VALUE..Int.MAX_VALUE) "$it" else "${it}L" }
        is List<*> -> when {
            value.isEmpty() -> "listOf<Any?>()"
            value.all(::isPlain) -> value.joinToString(", ", "listOf(", ")") { kotlinLiteral(it) }
            value.all { it is List<*> && it.all(::isPlain) } ->
                value.joinToString(",\n", "listOf(\n", "\n$indent)") { inner + kotlinLiteral(it) }
            else -> value.joinToString(",\n", "listOf(\n", "\n$indent)") { inner + kotlinLiteral(it, inner) }
        }
        is Map<*, *> -> if (value.isEmpty()) "mapOf<String, Any?>()" else value.entries.joinToString(
            ",\n", "mapOf(\n", "\n$indent)",
        ) { (k, v) -> "$inner${kotlinString(k as String)} to ${kotlinLiteral(v, inner)}" }
        else -> error("Unsupported JSON value: $value")
    }
}

/** A Kotlin string literal; invisible characters as `\uXXXX`. / Kotlin-ის სტრიქონი; უხილავი სიმბოლოები `\uXXXX`-ით. */
fun kotlinString(text: String): String = buildString {
    append('"')
    for (c in text) {
        when {
            c == '"' -> append("\\\"")
            c == '\\' -> append("\\\\")
            c == '$' -> append("\\$")
            c == '\n' -> append("\\n")
            c.code < 0x20 || Character.getType(c) == Character.FORMAT.toInt() || c.isWhitespace() && c != ' ' ||
                c == ' ' || c == ' ' -> append("\\u%04X".format(c.code))
            else -> append(c)
        }
    }
    append('"')
}

/** `keyboard-georgian-qwerty` → `keyboardGeorgianQwerty` */
fun camelCase(name: String) = Regex("-([a-z0-9])").replace(name) { it.groupValues[1].uppercase() }

fun generatedRules(module: String, dataDir: File): String = buildString {
    appendLine("// Generated from rules/data/$module/*.json by kotlin/build.gradle.kts (generateRules).")
    appendLine("// Do not edit: change the JSON and run `./gradlew generateRules` in kotlin/.")
    appendLine("// გენერირებულია kotlin/build.gradle.kts-ით (generateRules). არ შეცვალო: შეცვალე JSON და გაუშვი `./gradlew generateRules`.")
    appendLine()
    appendLine("package com.lashasoft.kartulikit.$module")
    appendLine()
    appendLine("internal object SharedRules {")
    for (file in dataDir.listFiles { f -> f.name.endsWith(".json") }!!.sortedBy { it.name }) {
        @Suppress("UNCHECKED_CAST")
        val json = groovy.json.JsonSlurper().parse(file, "UTF-8") as Map<String, Any?>
        val description = json["description"] as Map<*, *>
        val table = json.filterKeys { it != "description" && it != "source" }
        appendLine("    /**")
        appendLine("     * ${description["en"]}")
        appendLine("     * ${description["ka"]}")
        appendLine("     * Source / წყარო: ${json["source"]}")
        appendLine("     */")
        appendLine("    val ${camelCase(file.name.removeSuffix(".json"))}: Map<String, Any?> = ${kotlinLiteral(table, "    ")}")
        appendLine()
    }
    appendLine("}")
}.replace("\n\n}\n", "\n}\n")

/** Generated file → expected content. / გენერირებული ფაილი → სწორი შიგთავსი. */
fun allGeneratedRules(): Map<File, String> {
    val dataRoot = rootDir.resolve("../rules/data")
    val sourceRoot = projectDir.resolve("src/main/kotlin")
    return dataRoot.listFiles { f -> f.isDirectory }!!.sortedBy { it.name }
        .filter { sourceRoot.resolve(it.name).isDirectory }
        .associate { sourceRoot.resolve("${it.name}/SharedRules.generated.kt") to generatedRules(it.name, it) } +
        // The separate dictionary artifact (subproject dictionary/). / ცალკე ლექსიკონის artifact.
        mapOf(
            projectDir.resolve("dictionary/src/main/kotlin/dictionary/SharedRules.generated.kt") to
                generatedRules("dictionary", dataRoot.resolve("dictionary")),
        )
}

tasks.register("generateRules") {
    group = "kartulikit"
    description = "Writes src/main/kotlin/<module>/SharedRules.generated.kt from ../rules/data."
    doLast {
        for ((file, content) in allGeneratedRules()) {
            if (!file.exists() || file.readText() != content) {
                file.writeText(content)
                println("wrote $file")
            }
        }
    }
}

val checkGeneratedRules = tasks.register("checkGeneratedRules") {
    group = "verification"
    description = "Fails if a SharedRules.generated.kt file is out of date."
    inputs.dir("../rules/data")
    doLast {
        val stale = allGeneratedRules().filter { (file, content) -> !file.exists() || file.readText() != content }.keys
        if (stale.isNotEmpty()) {
            throw GradleException("Out of date (run ./gradlew generateRules) / ძველია:\n${stale.joinToString("\n")}")
        }
    }
}

tasks.check { dependsOn(checkGeneratedRules) }
