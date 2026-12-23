package com.neojou.myants.ui

import java.io.File
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

/** #136 A revision: population and queen-age rows pack symbols right after the digits, inside a fixed-width container. */
class HudTightLayoutTest {
    private val uiDir = listOf(
        File("src/commonMain/kotlin/com/neojou/myants/ui"),
        File("koolApp/src/commonMain/kotlin/com/neojou/myants/ui"),
    ).first { it.isDirectory }

    private val hud = File(uiDir, "HudPanel.kt").readText()

    @Test
    fun packedTextsFollowTheDigitsDirectly() {
        for (lang in UiLanguage.entries) {
            val vs = L10n.string(UiText.VERSUS, lang)
            assertEquals("36 (18 $vs 18)", HudLayout.popSplitText("36", "18", "18", lang), "$lang split")
            val w = L10n.string(UiText.WORKERS, lang)
            val s = L10n.string(UiText.SOLDIERS, lang)
            assertEquals("18 ($w:17 $s:1)", HudLayout.popSingleText("18", "17", "1", lang), "$lang single")
            val m = L10n.string(UiText.UNIT_MIN, lang)
            val sec = L10n.string(UiText.UNIT_SEC, lang)
            assertEquals("0$m 09$sec", HudLayout.queenText("0", "9", lang), "$lang queen")
            assertEquals("12$m 33$sec", HudLayout.queenText("12", "33", lang), "$lang queen")
        }
        assertEquals("36 (18 對 18)", HudLayout.popSplitText("36", "18", "18", UiLanguage.ZH_TW))
        assertEquals("18 (工:17 兵:1)", HudLayout.popSingleText("18", "17", "1", UiLanguage.ZH_TW))
        assertEquals("0分 09秒", HudLayout.queenText("0", "9", UiLanguage.ZH_TW))
    }

    @Test
    fun containerWidthIsTheOldReservedWidthOfThatRow() {
        // digit slot 11 px; text width = 1 px per character, so the sums are easy to check
        val digit = 11f
        val text: (String) -> Float = { it.length.toFloat() }
        for (lang in UiLanguage.entries) {
            val vs = L10n.string(UiText.VERSUS, lang)
            // old split row: 3 × POP(5) slots + " (" + " vs " + ")"
            assertEquals(3 * 5 * digit + " (".length + " $vs ".length + ")".length,
                HudLayout.popSplitContainerWidth(lang, digit, text), "$lang split")
            val w = L10n.string(UiText.WORKERS, lang)
            val s = L10n.string(UiText.SOLDIERS, lang)
            assertEquals(3 * 5 * digit + " ($w:".length + " $s:".length + ")".length,
                HudLayout.popSingleContainerWidth(lang, digit, text), "$lang single")
            val m = L10n.string(UiText.UNIT_MIN, lang)
            val sec = L10n.string(UiText.UNIT_SEC, lang)
            // old queen row: QUEEN_MIN(4) + "m " + QUEEN_SEC(2) + "s"
            assertEquals(4 * digit + "$m ".length + 2 * digit + sec.length,
                HudLayout.queenContainerWidth(lang, digit, text), "$lang queen")
        }
    }

    @Test
    fun populationAndQueenRowsUseTheFixedContainerAndNoFixedDigitSlots() {
        assertTrue("hudTight(" in hud, "no fixed-width tight container")
        assertTrue("HudLayout.popSplitContainerWidth" in hud && "HudLayout.popSingleContainerWidth" in hud &&
            "HudLayout.queenContainerWidth" in hud, "container width is not the old reserved width")
        assertTrue("hudPackedDigits(" in hud, "inner numbers are not drawn at natural width")
        assertFalse("hudDigits(hud.colonyA" in hud || "hudDigits(hud.workers" in hud || "hudDigits(hud.queenMin" in hud,
            "population/queen rows still put inner numbers in fixed digit slots")
        // fps, protein, sugar keep their fixed left-aligned slots
        assertTrue("hudDigits(hud.fpsDigits.use(), HudSlots.FPS)" in hud)
        assertTrue("hudDigits(hud.proteinDigits.use(), HudSlots.STOCK)" in hud)
        assertTrue("hudDigits(hud.sugarDigits.use(), HudSlots.STOCK)" in hud)
        // value column left edge: every row still goes through hudRow with the measured label column
        assertEquals(6, Regex("hudRow\\(UiText\\.").findAll(hud).count())
    }

    @Test
    fun hudPanelDrawsThePackedPiecesFromHudLayout() {
        // QE mutations E (extra space before the separator), F (population total back in a 5-digit slot),
        // H (space between minutes and the minute unit) must fail here.
        assertTrue("HudLayout.popSplitPieces(" in hud, "split population row is not built from HudLayout.popSplitPieces")
        assertTrue("HudLayout.popSinglePieces(" in hud, "single population row is not built from HudLayout.popSinglePieces")
        assertTrue("HudLayout.queenPieces(" in hud, "queen row is not built from HudLayout.queenPieces")
        assertTrue("hudPackedPieces(" in hud, "pieces are not drawn by hudPackedPieces")
        assertFalse("hudDigits(hud.popDigits" in hud, "population total is back in a fixed digit slot")
        for (lang in UiLanguage.entries) {
            val vs = L10n.string(UiText.VERSUS, lang)
            val split = HudLayout.popSplitPieces("36", "18", "18", lang)
            assertEquals(listOf("36", " (", "18", " $vs ", "18", ")"), split.map { it.text }, "$lang split pieces")
            assertEquals(listOf(true, false, true, false, true, false), split.map { it.digits }, "$lang split digit flags")
            assertEquals(HudLayout.popSplitText("36", "18", "18", lang), split.joinToString("") { it.text })
            val w = L10n.string(UiText.WORKERS, lang)
            val so = L10n.string(UiText.SOLDIERS, lang)
            val single = HudLayout.popSinglePieces("18", "17", "1", lang)
            assertEquals(listOf("18", " ($w:", "17", " $so:", "1", ")"), single.map { it.text }, "$lang single pieces")
            assertEquals(HudLayout.popSingleText("18", "17", "1", lang), single.joinToString("") { it.text })
            val m = L10n.string(UiText.UNIT_MIN, lang)
            val sec = L10n.string(UiText.UNIT_SEC, lang)
            val queen = HudLayout.queenPieces("0", "9", lang)
            assertEquals(listOf("0", m, " ", "09", sec), queen.map { it.text }, "$lang queen pieces")
            assertEquals(listOf(true, false, false, true, false), queen.map { it.digits }, "$lang queen digit flags")
            assertEquals(HudLayout.queenText("0", "9", lang), queen.joinToString("") { it.text })
        }
    }

    /** Bodies of the three hudTight containers in HudPanel, whitespace-normalised. */
    private fun tightBodies(): List<String> {
        val out = mutableListOf<String>()
        var i = hud.indexOf("hudTight(HudLayout")
        while (i >= 0) {
            val open = hud.indexOf('{', i)
            var depth = 0
            var j = open
            while (true) {
                if (hud[j] == '{') depth++
                if (hud[j] == '}') depth--
                if (depth == 0) break
                j++
            }
            out += hud.substring(open + 1, j).replace(Regex("\\s+"), " ").trim()
            i = hud.indexOf("hudTight(HudLayout", j)
        }
        return out
    }

    @Test
    fun eachTightContainerDrawsOnlyItsHudLayoutPieces() {
        // Panel-side insertions (extra Text(" ") or a fixed digit slot next to the pieces) change the body.
        val bodies = tightBodies()
        assertEquals(3, bodies.size, "expected split, single and queen containers")
        assertTrue(bodies[0].startsWith("hudPackedPieces(HudLayout.popSplitPieces(") , "split container: " + bodies[0])
        assertTrue(bodies[1].startsWith("hudPackedPieces(HudLayout.popSinglePieces("), "single container: " + bodies[1])
        assertTrue(bodies[2].startsWith("hudPackedPieces(HudLayout.queenPieces("), "queen container: " + bodies[2])
        for (b in bodies) {
            assertTrue(b.endsWith(")") && b.count { it == '(' } == b.count { it == ')' }, "extra drawing in container: " + b)
            assertFalse("Text(" in b || "hudDigits(" in b || "hudPackedDigits(" in b, "container draws something besides its pieces: " + b)
        }
        val drawer = hud.substring(hud.indexOf("private fun UiScope.hudPackedPieces"))
            .let { it.substring(0, it.indexOf("\n" + "\n")) }.replace(Regex("\\s+"), " ")
        assertTrue("if (piece.digits) {" in drawer && "hudPackedDigits(piece.text)" in drawer && "Text(piece.text) { }" in drawer,
            "hudPackedPieces must draw each piece text unchanged: " + drawer)
        assertFalse('"' in drawer, "hudPackedPieces adds literal text: " + drawer)
    }
}
