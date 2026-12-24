package com.neojou.myants.ui

import de.fabmax.kool.util.Color
import kotlin.math.abs
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

/** #115 C1–C6: Checkbox states against the Artist table (issuecomment-7341426391 §3, §5). */
class MyantsCheckboxTest {
    private val c = MyantsTheme.colors

    private fun v(on: Boolean = false, enabled: Boolean = true, hovered: Boolean = false, pressed: Boolean = false) =
        checkboxVisual(on, enabled, hovered, pressed)

    private fun hex(color: Color): String {
        fun b(x: Float) = (x * 255f + 0.5f).toInt().coerceIn(0, 255)
        return "#%02X%02X%02X".format(b(color.r), b(color.g), b(color.b))
    }

    /** Within ±1 per channel of the spec hex. */
    private fun assertRgb(expected: String, actual: Color, what: String) {
        val e = Color(expected)
        for ((n, x, y) in listOf(Triple("r", e.r, actual.r), Triple("g", e.g, actual.g), Triple("b", e.b, actual.b))) {
            assertTrue(abs(x * 255f - y * 255f) <= 1.0f, "$what $n: want $expected got ${hex(actual)}")
        }
    }

    /** Opaque HUD toolbar background the Artist measured (#31292B): surface α0.72 over the nest view #806C5D. */
    private val toolbarBg = MyantsTheme.over(c.surface, Color("#806C5D"))

    @Test
    fun c1_offRestBoxAndBorder() {
        val x = v()
        assertRgb("#2A2730", x.box, "off rest box")
        assertRgb("#2A2730", x.background, "off rest background")
        assertRgb("#78777C", x.border, "off rest border (outlineStrong over surfaceVariant)")
        assertTrue(MyantsTheme.contrast(x.border, toolbarBg) >= 3.0, "border vs toolbar >= 3.0")
        assertEquals(0f, x.outline.a, "off has a transparent outline, so nothing jumps when it turns on")
    }

    @Test
    fun c2_onRestBoxMarkAndOutline() {
        val x = v(on = true)
        assertRgb("#6750A4", x.box, "on rest box")
        assertRgb("#6750A4", x.fill, "on rest fill")
        assertEquals(c.onPrimary, x.mark)
        assertEquals(c.primaryContainer, x.outline)
        assertTrue(MyantsTheme.contrast(x.mark, x.box) >= 4.5, "mark vs box >= 4.5 (6.44)")
        assertTrue(MyantsTheme.contrast(x.outline, toolbarBg) >= 3.0, "outline vs toolbar >= 3.0 (10.98)")
    }

    @Test
    fun c3_onAndOffDifferWithoutHue() {
        // Greyscale cue: the on state has a white mark and a light outline, the off state has neither.
        val on = v(on = true)
        val off = v()
        assertTrue(on.outline.a > 0f && off.outline.a == 0f, "outline only when on")
        assertTrue(MyantsTheme.contrast(on.mark, on.box) >= 3.0, "mark readable on the box without color")
        assertTrue(MyantsTheme.contrast(on.outline, toolbarBg) >= 3.0, "outline readable without color")
    }

    @Test
    fun c4_offHoverAndPressed() {
        assertRgb("#413D49", v(hovered = true).box, "off hover box")
        assertRgb("#504B59", v(hovered = true, pressed = true).box, "off pressed box")
        assertRgb("#78777C", v(hovered = true).border, "off hover border same as rest")
        assertEquals(0f, v(hovered = true).outline.a)
    }

    @Test
    fun c4_onHoverAndPressed() {
        assertRgb("#7761AF", v(on = true, hovered = true).box, "on hover box")
        assertRgb("#4F378B", v(on = true, hovered = true, pressed = true).box, "on pressed box")
        assertTrue(MyantsTheme.contrast(c.onPrimary, v(on = true, hovered = true).box) >= 4.5, "mark on hover (5.11)")
        assertTrue(MyantsTheme.contrast(c.onPrimary, v(on = true, pressed = true).box) >= 4.5, "mark on pressed (9.33)")
        assertEquals(c.primaryContainer, v(on = true, hovered = true).outline)
    }

    @Test
    fun c4_hoverOnOnlyTouchesTheCurrentState() {
        // While off, the on-fill (used by kool for the cross-fade) stays at the on rest color, and the reverse.
        assertRgb("#6750A4", v(on = false, hovered = true).fill, "off+hover keeps on fill at rest")
        assertRgb("#2A2730", v(on = true, hovered = true).background, "on+hover keeps off background at rest")
    }

    @Test
    fun c5_disabledShowsAsOffWithoutFill() {
        for (on in listOf(false, true)) {
            val x = v(on = on, enabled = false, hovered = true, pressed = true)
            assertEquals(0f, x.background.a, "disabled has no fill (on=$on)")
            assertEquals(0f, x.fill.a, "disabled has no on fill (on=$on)")
            assertEquals(c.outline, x.border)
            assertEquals(0f, x.outline.a)
            assertEquals(0f, x.mark.a)
            assertEquals(c.onSurfaceDisabled, x.label)
            assertTrue(!x.clickable)
        }
    }

    @Test
    fun c6_enabledLabelIsLeftToTheSurface() {
        // #122 owns the label color. #115 must not touch it while enabled.
        assertNull(v().label)
        assertNull(v(on = true, hovered = true).label)
        assertTrue(v().clickable)
    }

    @Test
    fun noHardCodedPaletteInProductionVisual() {
        // Derived colors come from MyantsTheme.over, so editing a token moves the checkbox with it.
        assertEquals(MyantsTheme.over(c.primaryHover, c.surfaceVariant), v(hovered = true).box)
        assertEquals(MyantsTheme.over(c.primaryHover, c.primary), v(on = true, hovered = true).box)
    }
}
