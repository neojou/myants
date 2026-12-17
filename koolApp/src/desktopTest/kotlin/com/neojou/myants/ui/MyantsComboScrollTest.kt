package com.neojou.myants.ui

import de.fabmax.kool.util.Color
import java.io.File
import kotlin.math.abs
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

/** #121 X1–X4: ComboBox, ScrollArea and scrollbar colors against Artist #115 §6 (issuecomment-7341426391). */
class MyantsComboScrollTest {
    private val c = MyantsTheme.colors
    private val combo = comboBoxVisual()
    private val scroll = scrollVisual()

    private fun hex(color: Color): String {
        fun b(x: Float) = (x * 255f + 0.5f).toInt().coerceIn(0, 255)
        return "#%02X%02X%02X".format(b(color.r), b(color.g), b(color.b))
    }

    private fun assertRgb(expected: String, actual: Color, what: String) {
        val e = Color(expected)
        for ((n, x, y) in listOf(Triple("r", e.r, actual.r), Triple("g", e.g, actual.g), Triple("b", e.b, actual.b))) {
            assertTrue(abs(x * 255f - y * 255f) <= 1.0f, "$what $n: want $expected got ${hex(actual)}")
        }
    }

    /** Panel base medians measured by Artist (#115 §2, headless). */
    private val panelDay = Color("#2F292D")
    private val panelNight = Color("#211C24")

    @Test
    fun x1_comboFieldColors() {
        assertEquals(c.surfaceVariant, combo.textBackground)
        assertEquals(MyantsTheme.over(c.primaryHover, c.surfaceVariant), combo.textBackgroundHover)
        assertRgb("#413D49", combo.textBackgroundHover, "field hover")
        assertEquals(c.onSurface, combo.text)
        assertEquals(c.onSurface, combo.expanderArrow)
        assertEquals(combo.textBackground, combo.expander)
        assertEquals(combo.textBackgroundHover, combo.expanderHover)
        assertEquals(c.outlineStrong, combo.frame)
    }

    @Test
    fun x1_comboTextContrast() {
        assertTrue(MyantsTheme.contrast(combo.text, combo.textBackground) >= 4.5, "field text (12.65)")
        assertTrue(MyantsTheme.contrast(combo.text, combo.textBackgroundHover) >= 4.5, "field text hover (9.12)")
        assertTrue(MyantsTheme.contrast(combo.expanderArrow, combo.expander) >= 4.5, "arrow")
        assertTrue(MyantsTheme.contrast(combo.expanderArrow, combo.expanderHover) >= 4.5, "arrow hover")
    }

    @Test
    fun x2_popupColors() {
        assertEquals(1f, combo.popupBackground.a, "popup background is opaque")
        assertRgb(hex(c.surfaceRaised), combo.popupBackground, "popup background keeps the surfaceRaised rgb")
        assertEquals(c.primary, combo.popupHover)
        assertEquals(c.primaryContainer, combo.popupHoverText)
        assertEquals(c.onSurface, combo.popupText)
        assertEquals(1f, combo.popupBorder.a, "popup border is opaque")
        assertEquals(MyantsTheme.over(c.outlineStrong, combo.popupBackground), combo.popupBorder)
    }

    @Test
    fun x3_popupTextContrast() {
        assertTrue(MyantsTheme.contrast(combo.popupText, combo.popupBackground) >= 4.5, "item text")
        assertTrue(MyantsTheme.contrast(combo.popupHoverText, combo.popupHover) >= 4.5, "hover item text (5.00)")
    }

    @Test
    fun noKoolDefaultCyanInAnyColor() {
        val banned = listOf("#286474", "#219EBC", "#143D52")
        val all = listOf(
            combo.textBackground, combo.textBackgroundHover, combo.text, combo.expander, combo.expanderHover,
            combo.expanderArrow, combo.popupBackground, combo.popupText, combo.popupHover, combo.popupHoverText,
            combo.popupBorder, scroll.bar, scroll.barHover, scroll.track, scroll.trackHover, scroll.area,
        )
        for (color in all) {
            // Fully transparent colors draw nothing, so their rgb does not show.
            if (color.a == 0f) continue
            assertFalse(hex(color) in banned, "${hex(color)} is a kool default")
        }
    }

    @Test
    fun scrollAreaIsTransparentSoSurfaceRaisedShowsThrough() {
        assertEquals(0f, scroll.area.a)
    }

    @Test
    fun scrollbarColors() {
        assertRgb("#78777C", scroll.bar, "bar (outlineStrong over surfaceVariant)")
        assertEquals(c.onSurfaceVar, scroll.barHover)
        assertEquals(0f, scroll.track.a)
        assertEquals(c.outline, scroll.trackHover)
    }

    @Test
    fun scrollbarBarIsVisibleAgainstThePanel() {
        assertTrue(MyantsTheme.contrast(scroll.bar, panelDay) >= 3.0, "bar vs day panel")
        assertTrue(MyantsTheme.contrast(scroll.bar, panelNight) >= 3.0, "bar vs night panel")
        assertTrue(MyantsTheme.contrast(scroll.barHover, panelDay) >= 3.0, "bar hover vs day panel")
    }

    /** X4: Params slider unfilled track against the real background, now that the ScrollArea is transparent. */
    @Test
    fun x4_sliderUnfilledTrackVsPanelBackground() {
        val track = sliderVisual(hovered = false, dragging = false, enabled = true).track
        assertTrue(MyantsTheme.contrast(track, panelDay) >= 3.0, "day ${MyantsTheme.contrast(track, panelDay)} (Artist 3.20)")
        assertTrue(MyantsTheme.contrast(track, panelNight) >= 3.0, "night ${MyantsTheme.contrast(track, panelNight)} (Artist 3.86)")
        // The old kool ScrollArea base would have kept it under 3:1 (Artist measured 2.60 in #124).
        assertTrue(MyantsTheme.contrast(track, Color("#143D52")) < 3.0, "old base #143D52")
    }

    private val panelsDir = listOf(
        File("src/commonMain/kotlin/com/neojou/myants/ui/panels"),
        File("koolApp/src/commonMain/kotlin/com/neojou/myants/ui/panels"),
    ).first { it.isDirectory }

    @Test
    fun panelsUseTheWrappersNotKoolDefaults() {
        val raw = Regex("""(?<![A-Za-z])(ComboBox|ScrollArea)\s*[({]""")
        for (f in panelsDir.listFiles()!!.filter { it.extension == "kt" }) {
            val hits = f.readLines().withIndex().filter { raw.containsMatchIn(it.value) }
            assertTrue(hits.isEmpty(), "${f.name} uses kool defaults at lines ${hits.map { it.index + 1 }}")
        }
    }
}
