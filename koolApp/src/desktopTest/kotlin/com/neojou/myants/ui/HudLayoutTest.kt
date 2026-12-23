package com.neojou.myants.ui

import java.io.File
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

/** #136: HUD is a label column + value column; numbers left-aligned in fixed slots; protein/sugar on two rows; seconds two digits. */
class HudLayoutTest {
    private val uiDir = listOf(
        File("src/commonMain/kotlin/com/neojou/myants/ui"),
        File("koolApp/src/commonMain/kotlin/com/neojou/myants/ui"),
    ).first { it.isDirectory }

    private val hud = File(uiDir, "HudPanel.kt").readText()

    @Test
    fun labelColumnWidthIsTheWidestLabelWithColonPerLanguage() {
        for (lang in UiLanguage.entries) {
            val labels = HudLayout.labelKeys.map { HudLayout.label(it, lang) }
            assertEquals(5, labels.size, "$lang")
            assertTrue(labels.all { it.endsWith(":") && !it.endsWith(" ") }, "$lang $labels")
            val widths = labels.mapIndexed { i, _ -> (i + 1) * 10f }.toMutableList()
            widths[2] = 99f
            assertEquals(99f, HudLayout.labelColumnWidth(lang) { s -> widths[labels.indexOf(s)] }, "$lang")
        }
        assertEquals("蟻后年齡:", HudLayout.label(UiText.QUEEN_AGE, UiLanguage.ZH_TW))
        assertEquals("フレームレート:", HudLayout.label(UiText.HUD_FPS, UiLanguage.JA))
        assertEquals("Königinnenalter:", HudLayout.label(UiText.QUEEN_AGE, UiLanguage.DE))
    }

    @Test
    fun queenSecondsAlwaysShowTwoDigits() {
        assertEquals("00", HudLayout.queenSeconds("0"))
        assertEquals("05", HudLayout.queenSeconds("5"))
        assertEquals("33", HudLayout.queenSeconds("33"))
        assertEquals("59", HudLayout.queenSeconds("59"))
    }

    @Test
    fun hudNumbersAreLeftAlignedInTheirFixedSlots() {
        assertFalse("AlignmentX.End" in hud, "HUD still right-aligns numbers")
        assertTrue("AlignmentX.Start" in hud)
        // slot widths unchanged
        assertEquals(4, HudSlots.FPS)
        assertEquals(5, HudSlots.POP)
        assertEquals(6, HudSlots.STOCK)
        assertEquals(4, HudSlots.QUEEN_MIN)
        assertEquals(2, HudSlots.QUEEN_SEC)
        assertEquals(28, HudSlots.MANY)
    }

    @Test
    fun proteinAndSugarAreTwoRowsWithoutABar() {
        assertFalse(" | " in hud, "protein and sugar still share a row separated by |")
        assertTrue("hudLabel(UiText.PROTEIN" in hud || "UiText.PROTEIN" in hud)
        assertTrue("UiText.SUGAR" in hud)
    }

    @Test
    fun hudUsesAMeasuredLabelColumnAndTheGroupGap() {
        assertTrue("HudLayout.labelColumnWidth" in hud, "label column width is not measured")
        assertTrue("gapGroup" in hud, "no 6dp gap between label and value columns")
        assertTrue("HudLayout.queenPieces(" in hud && "queenSeconds(seconds)" in File(uiDir, "HudLayout.kt").readText(), "seconds are not padded to two digits")
    }
}
