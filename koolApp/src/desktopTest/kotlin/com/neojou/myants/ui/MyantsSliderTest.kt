package com.neojou.myants.ui

import de.fabmax.kool.util.Color
import kotlin.math.abs
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/** #115 S1–S4: Slider states against the Artist table (issuecomment-7341426391 §4, §5). */
class MyantsSliderTest {
    private val c = MyantsTheme.colors

    private fun v(hovered: Boolean = false, dragging: Boolean = false, enabled: Boolean = true) =
        sliderVisual(hovered, dragging, enabled)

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

    private val toolbarBg = MyantsTheme.over(c.surface, Color("#806C5D"))

    @Test
    fun s1_restColors() {
        val x = v()
        assertRgb("#6750A4", x.trackActive, "filled track")
        assertRgb("#78777C", x.track, "unfilled track (outlineStrong over surfaceVariant)")
        assertRgb("#EADDFF", x.knob, "knob")
    }

    @Test
    fun s2_contrast() {
        val x = v()
        assertTrue(MyantsTheme.contrast(x.knob, x.trackActive) >= 3.0, "knob vs filled (5.00)")
        assertTrue(MyantsTheme.contrast(x.knob, x.track) >= 3.0, "knob vs unfilled (3.45)")
        assertTrue(MyantsTheme.contrast(x.knob, toolbarBg) >= 3.0, "knob vs toolbar (10.98)")
        assertTrue(MyantsTheme.contrast(x.track, toolbarBg) >= 3.0, "unfilled track vs toolbar (3.18)")
    }

    @Test
    fun s4_hoverMakesTheKnobWhite() {
        val x = v(hovered = true)
        assertRgb("#FFFFFF", x.knob, "hover knob")
        assertEquals(v().trackActive, x.trackActive)
        assertEquals(v().track, x.track)
    }

    @Test
    fun s4_draggingLiftsTheFilledTrack() {
        val x = v(hovered = true, dragging = true)
        assertRgb("#FFFFFF", x.knob, "dragging knob")
        assertRgb("#7761AF", x.trackActive, "dragging filled track (primary + primaryHover)")
        assertEquals(v().track, x.track)
        // The knob has to keep ≥3:1 against the lifted track.
        assertTrue(MyantsTheme.contrast(x.knob, x.trackActive) >= 3.0, "dragging knob vs filled")
    }

    @Test
    fun disabledUsesDisabledTokens() {
        val x = v(hovered = true, dragging = true, enabled = false)
        assertEquals(c.onSurfaceDisabled, x.trackActive)
        assertEquals(c.outline, x.track)
        assertEquals(c.onSurfaceDisabled, x.knob)
    }
}
