// Loads the shared test cases from rules/tests (tests only, never in the library).
// კითხულობს საერთო ტესტებს rules/tests-იდან (მხოლოდ ტესტებისთვის, ბიბლიოთეკაში არ შედის).

package com.lashasoft.kartulikit

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.booleanOrNull
import kotlinx.serialization.json.int
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.long
import org.junit.jupiter.api.DynamicTest
import java.io.File
import kotlin.test.assertEquals

/** The repository's rules/ folder (set by build.gradle.kts). / რეპოზიტორიის rules/ საქაღალდე. */
val rulesRoot = File(System.getProperty("kartulikit.rules") ?: "../rules")

/** One shared test case. / ერთი საერთო ტესტი. */
class Case(val json: JsonObject) {
    val input: JsonElement get() = json.getValue("input")
    val expected: JsonElement get() = json.getValue("expected")
    val options: JsonObject? get() = json["options"]?.jsonObject
    val provisional: Boolean get() = json["provisional"]?.jsonPrimitive?.booleanOrNull == true

    /** A readable test name. / ტესტის გასაგები სახელი. */
    val label: String
        get() = "$input${options?.let { " $it" } ?: ""} → $expected${if (provisional) " ⚠️" else ""}"

    fun option(name: String): JsonElement? = options?.get(name)?.takeUnless { it is JsonNull }
    fun optionString(name: String): String? = option(name)?.jsonPrimitive?.content
    fun optionBool(name: String): Boolean? = option(name)?.jsonPrimitive?.boolean
    fun optionInt(name: String): Int? = option(name)?.jsonPrimitive?.int
}

val JsonElement.string: String get() = jsonPrimitive.content
val JsonElement.stringOrNull: String? get() = if (this is JsonNull) null else jsonPrimitive.content
val JsonElement.int: Int get() = jsonPrimitive.int
val JsonElement.long: Long get() = jsonPrimitive.long
val JsonElement.bool: Boolean get() = jsonPrimitive.boolean
val JsonElement.strings: List<String> get() = jsonArray.map { it.jsonPrimitive.content }

/**
 * The case files of one module. Create it as a property of the test class and load every file in
 * properties too, so [assertAllUsed] sees them all.
 * ერთი მოდულის ტესტების ფაილები. შექმენი ტესტის კლასის property-დ და ყველა ფაილი property-ებშივე ჩატვირთე,
 * რომ [assertAllUsed]-მა ყველა დაინახოს.
 */
class CaseFiles(private val module: String) {
    private val used = sortedSetOf<String>()

    /**
     * The cases of `rules/tests/<module>/<file>.json`; `function` must match.
     * `rules/tests/<module>/<file>.json`-ის ტესტები; `function` უნდა ემთხვეოდეს.
     */
    fun load(file: String, function: String): List<Case> {
        val json = Json.parseToJsonElement(File(rulesRoot, "tests/$module/$file.json").readText()).jsonObject
        assertEquals(function, json.getValue("function").string, "$module/$file.json")
        used.add("$file.json")
        return json.getValue("cases").jsonArray.map { Case(it.jsonObject) }
    }

    /** Every shared case file of the module must be used. / მოდულის ყველა საერთო ფაილი უნდა იყოს გამოყენებული. */
    fun assertAllUsed() {
        val all = File(rulesRoot, "tests/$module").list()!!.filter { it.endsWith(".json") }.sorted()
        assertEquals(all, used.toList(), "rules/tests/$module")
    }
}

/** One dynamic test per case. / თითო dynamic test თითო შემთხვევაზე. */
fun List<Case>.tests(body: (Case) -> Unit): List<DynamicTest> =
    map { case -> DynamicTest.dynamicTest(case.label) { body(case) } }

/** A JSON value as plain Kotlin (String, Long, Double, Boolean, List, Map, null). / JSON მარტივ Kotlin-ად. */
fun JsonElement.plain(): Any? = when (this) {
    is JsonNull -> null
    is JsonArray -> map { it.plain() }
    is JsonObject -> mapValues { it.value.plain() }
    is JsonPrimitive -> if (isString) content else content.toBooleanStrictOrNull() ?: content.toLongOrNull() ?: content.toDouble()
}
