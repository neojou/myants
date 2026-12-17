package com.neojou.myants.ui

import de.fabmax.kool.modules.ui2.Colors
import de.fabmax.kool.util.Color
import java.io.File
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/** #122: every UI surface draws default text in MyantsTheme onSurface instead of kool's #DCF7FF. */
class GlobalTextOnSurfaceTest {
    private val c = MyantsTheme.colors

    private val uiDir = listOf(
        File("src/commonMain/kotlin/com/neojou/myants/ui"),
        File("koolApp/src/commonMain/kotlin/com/neojou/myants/ui"),
    ).first { it.isDirectory }

    private val commonDir = uiDir.parentFile.parentFile

    private fun sourceFiles(): List<File> =
        commonDir.walkTopDown().filter { it.isFile && it.extension == "kt" }.toList()

    @Test
    fun koolDefaultTextColorIsTheCyanThisIssueRemoves() {
        assertEquals(Color("#DCF7FF"), Colors.darkColors().onBackground)
    }

    @Test
    fun surfaceColorsUseOnSurfaceForDefaultText() {
        val themed = myantsSurfaceColors(Colors.darkColors())
        assertEquals(c.onSurface, themed.onBackground)
        assertEquals(Color("#EEEEEE"), themed.onBackground)
    }

    @Test
    fun surfaceColorsKeepEveryOtherKoolColor() {
        val base = Colors.darkColors()
        val themed = myantsSurfaceColors(base)
        assertEquals(base.copy(onBackground = c.onSurface), themed)
    }

    /** Artist #115 §2 base colors measured headless: toolbar, panel day median, panel night median. */
    @Test
    fun onSurfaceContrastOnToolbarAndPanelBases() {
        val bases = mapOf(
            "toolbar" to Color("#31292B"),
            "panel day" to Color("#2F292D"),
            "panel night" to Color("#211C24"),
        )
        for ((name, bg) in bases) {
            val ratio = MyantsTheme.contrast(myantsSurfaceColors(Colors.darkColors()).onBackground, bg)
            println("CONTRAST122 onSurface/$name=%.2f".format(ratio))
            assertTrue(ratio >= 4.5, "onSurface on $name: $ratio")
        }
        assertEquals(12.21, MyantsTheme.contrast(c.onSurface, Color("#31292B")), 0.02)
        assertEquals(12.26, MyantsTheme.contrast(c.onSurface, Color("#2F292D")), 0.02)
        assertEquals(14.41, MyantsTheme.contrast(c.onSurface, Color("#211C24")), 0.02)
    }

    @Test
    fun everySurfaceAppliesTheMyantsTheme() {
        val created = Regex("""addPanelSurface\(""")
        val files = sourceFiles().filter { created.containsMatchIn(it.readText()) }
        assertTrue(files.size >= 7, "expected the UI surface files, found ${files.map { it.name }}")
        for (f in files) {
            val text = f.readText()
            val n = created.findAll(text).count()
            val applied = Regex("""applyControlRadius\(\)""").findAll(text).count()
            assertTrue(applied >= n, "${f.name}: $n surfaces but $applied applyControlRadius() calls")
        }
    }

    @Test
    fun applyControlRadiusSetsSurfaceColors() {
        val theme = File(uiDir, "Theme.kt").readText()
        val body = theme.substringAfter("fun UiSurface.applyControlRadius()")
        assertTrue("colors = myantsSurfaceColors(colors)" in body, "applyControlRadius must set surface colors")
    }

    @Test
    fun noSourceHardcodesTheKoolCyanText() {
        // Comments may name the old kool default; only code counts.
        fun isComment(line: String) = line.trim().let { it.startsWith("//") || it.startsWith("*") || it.startsWith("/*") }
        val main = sourceFiles().filter { "/commonMain/" in it.invariantSeparatorsPath }
        assertTrue(main.isNotEmpty())
        val hits = main.filter { f -> f.readLines().any { !isComment(it) && Regex("dcf7ff", RegexOption.IGNORE_CASE).containsMatchIn(it) } }
        assertTrue(hits.isEmpty(), "hardcoded #DCF7FF in ${hits.map { it.name }}")
    }

    /** Production code only: text that sets its own color uses theme tokens, never kool's colors.onBackground. */
    @Test
    fun noTextReadsKoolOnBackgroundDirectly() {
        val hits = sourceFiles().filter { "/commonMain/" in it.invariantSeparatorsPath }.flatMap { f ->
            f.readLines().withIndex()
                .filter { Regex("""\bonBackground\b""").containsMatchIn(it.value) && f.name != "Theme.kt" }
                .map { "${f.name}:${it.index + 1}" }
        }
        assertTrue(hits.isEmpty(), "reads kool onBackground at $hits")
    }
}
