// KartuliTypography against the shared cases in rules/tests/typography.
// KartuliTypography საერთო ტესტებით rules/tests/typography-იდან.

package com.lashasoft.kartulikit

import com.lashasoft.kartulikit.typography.KartuliTypographyIssue
import com.lashasoft.kartulikit.typography.KartuliTypographyOption
import com.lashasoft.kartulikit.typography.kartuliQuoted
import com.lashasoft.kartulikit.typography.kartuliTypographyFixed
import com.lashasoft.kartulikit.typography.kartuliTypographyIssues
import com.lashasoft.kartulikit.typography.kartuliWordCount
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import kotlin.test.assertEquals

class TypographyTest {
    private val files = CaseFiles("typography")
    private val fix = files.load("fix", "typographyFixed")
    private val issues = files.load("issues", "typographyIssues")
    private val quoted = files.load("quoted", "quoted")
    private val wordCount = files.load("word-count", "wordCount")

    @TestFactory
    fun kartuliTypographyFixed() = fix.tests { c ->
        val options = if (c.optionBool("quotes") == false) emptySet() else KartuliTypographyOption.DEFAULT
        assertEquals(c.expected.string, c.input.string.kartuliTypographyFixed(options))
    }

    @TestFactory
    fun kartuliTypographyIssues() = issues.tests { c ->
        val expected = c.expected.jsonArray.map { it.jsonObject }.map { issue ->
            KartuliTypographyIssue(
                KartuliTypographyIssue.Kind.valueOf(constantName(issue.getValue("kind").string)),
                issue.getValue("offset").int,
                issue.getValue("found").string,
                issue.getValue("suggestion").stringOrNull,
            )
        }
        assertEquals(expected, c.input.string.kartuliTypographyIssues)
    }

    @TestFactory
    fun kartuliQuoted() = quoted.tests { c -> assertEquals(c.expected.string, c.input.string.kartuliQuoted()) }

    @TestFactory
    fun kartuliWordCount() = wordCount.tests { c -> assertEquals(c.expected.int, c.input.string.kartuliWordCount) }

    @Test
    fun everyCaseFileIsUsed() = files.assertAllUsed()

    // Kotlin-only: offsets count user-perceived characters. / მხოლოდ Kotlin: პოზიცია ხილულ სიმბოლოებს ითვლის.
    @Test
    fun offsetsCountAnEmojiWithAModifierAsOneCharacter() {
        assertEquals(listOf(2, 7), "👍🏽 \"მამა\"".kartuliTypographyIssues.map { it.offset })
    }
}
