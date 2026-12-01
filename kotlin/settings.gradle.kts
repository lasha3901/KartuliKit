// KartuliKit for Kotlin (JVM and Android). / KartuliKit Kotlin-ისთვის (JVM და Android).
rootProject.name = "kartulikit"

dependencyResolutionManagement {
    repositories {
        mavenCentral()
    }
}

// Optional word list, published separately as com.lashasoft:kartulikit-dictionary (D4).
// არასავალდებულო სიტყვების სია, ცალკე: com.lashasoft:kartulikit-dictionary (D4).
include(":dictionary")
