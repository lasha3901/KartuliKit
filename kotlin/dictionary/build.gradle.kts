// kartulikit-dictionary for Kotlin: chat-style Latin → Georgian with a word list (separate artifact, D4).
// kartulikit-dictionary Kotlin-ისთვის: ჩატის ლათინური → ქართული სიტყვების სიით (ცალკე artifact, D4).

import com.vanniktech.maven.publish.JavadocJar
import com.vanniktech.maven.publish.KotlinJvm
import com.vanniktech.maven.publish.SonatypeHost
import org.jetbrains.kotlin.gradle.dsl.JvmTarget
import org.jetbrains.kotlin.gradle.dsl.KotlinVersion

plugins {
    kotlin("jvm")
    id("com.vanniktech.maven.publish")
}

group = "com.lashasoft"
version = "0.1.0"

kotlin {
    explicitApi()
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

// The word list and NOTICE go into the jar from the shared rules/ (never copied by hand).
// სიტყვების სია და NOTICE jar-ში საერთო rules/-იდან შედის (ხელით არ კოპირდება).
tasks.processResources {
    from(rootDir.resolve("../rules/data/dictionary")) {
        include("words.tsv")
        into("com/lashasoft/kartulikit/dictionary")
    }
    from(rootDir.resolve("../NOTICE")) { into("META-INF") }
    from(rootDir.resolve("../LICENSE")) { into("META-INF") }
}

mavenPublishing {
    configure(KotlinJvm(javadocJar = JavadocJar.Empty(), sourcesJar = true))
    publishToMavenCentral(SonatypeHost.CENTRAL_PORTAL)
    if (providers.gradleProperty("signingInMemoryKey").isPresent) signAllPublications()
    coordinates("com.lashasoft", "kartulikit-dictionary", version.toString())
    pom {
        name.set("KartuliKit Dictionary")
        description.set(
            "Chat-style Latin → Georgian with a word list of ~200k forms and frequencies (kudi → ქუდი). " +
                "Optional companion of com.lashasoft:kartulikit. Word list: Hunspell ka (MIT; Crúbadán CC BY 4.0) " +
                "and Irakli's frequency list (MIT), see META-INF/NOTICE.",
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
    testImplementation(kotlin("test"))
    testImplementation("org.junit.jupiter:junit-jupiter:5.11.4")
    testImplementation("org.jetbrains.kotlinx:kotlinx-serialization-json:1.7.3")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}

tasks.test {
    useJUnitPlatform()
    systemProperty("kartulikit.rules", rootDir.resolve("../rules").absolutePath)
    inputs.dir("../../rules").withPropertyName("rules")
    testLogging {
        events("failed")
        exceptionFormat = org.gradle.api.tasks.testing.logging.TestExceptionFormat.FULL
    }
}
