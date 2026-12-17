package com.neojou.myants.ui

import de.fabmax.kool.util.Color
import java.io.File
import kotlin.math.abs
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

/** #133: ComboBox popup marks the selected item with a left bar (Artist issuecomment-7797187248). */
class ComboBoxSelectedItemTest {
    private val c = MyantsTheme.colors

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

    @Test
    fun normalItemHasNoBar() {
        val v = comboItemVisual(selected = false, hovered = false)
        assertNull(v.background, "normal item shows the popup background")
        assertEquals(c.onSurface, v.text)
        assertFalse(v.showBar)
    }

    @Test
    fun hoveredOtherItemKeepsHoverLookWithoutBar() {
        val v = comboItemVisual(selected = false, hovered = true)
        assertEquals(c.primary, v.background)
        assertEquals(c.primaryContainer, v.text)
        assertFalse(v.showBar, "P5: hovered non-selected item has no bar")
    }

    @Test
    fun selectedItemKeepsColorsAndGetsBar() {
        val v = comboItemVisual(selected = true, hovered = false)
        assertNull(v.background, "P3: selected item background unchanged")
        assertEquals(c.onSurface, v.text, "P3: selected item text unchanged")
        assertTrue(v.showBar, "P1: selected item has a bar")
        assertEquals(c.primaryContainer, v.bar)
        assertRgb("#EADDFF", v.bar, "bar")
    }

    @Test
    fun selectedHoveredItemKeepsHoverLookAndBar() {
        val v = comboItemVisual(selected = true, hovered = true)
        assertEquals(c.primary, v.background)
        assertEquals(c.primaryContainer, v.text)
        assertTrue(v.showBar, "P4: bar stays on selected + hover")
        assertEquals(c.primaryContainer, v.bar)
    }

    @Test
    fun contrastMeetsArtistTable() {
        val popup = comboBoxVisual().popupBackground
        val sel = comboItemVisual(selected = true, hovered = false)
        val selHover = comboItemVisual(selected = true, hovered = true)
        assertTrue(MyantsTheme.contrast(sel.text, popup) >= 4.5, "selected text 15.04")
        assertEquals(15.04, MyantsTheme.contrast(sel.text, popup), 0.01, "contrast")
        assertTrue(MyantsTheme.contrast(selHover.text, selHover.background!!) >= 4.5, "selected+hover text 5.00")
        assertTrue(MyantsTheme.contrast(sel.bar, popup) >= 3.0, "bar on popup 13.54")
        assertEquals(13.54, MyantsTheme.contrast(sel.bar, popup), 0.01, "contrast")
        assertTrue(MyantsTheme.contrast(selHover.bar, selHover.background!!) >= 3.0, "bar on hover 5.00")
        assertEquals(5.00, MyantsTheme.contrast(selHover.bar, selHover.background!!), 0.01, "contrast")
    }

    @Test
    fun barGeometryFollowsSpec() {
        assertEquals(3f, COMBO_SELECTED_BAR_WIDTH.value)
        assertEquals(16f, COMBO_SELECTED_BAR_HEIGHT.value)
        assertEquals(3f, COMBO_SELECTED_BAR_INSET.value)
        assertEquals(1.5f, COMBO_SELECTED_BAR_RADIUS.value)
    }

    private val comboSrc = listOf(
        File("src/commonMain/kotlin/com/neojou/myants/ui/MyantsComboBox.kt"),
        File("koolApp/src/commonMain/kotlin/com/neojou/myants/ui/MyantsComboBox.kt"),
    ).first { it.isFile }.readText()

    @Test
    fun popupUsesSelectedIndexAndItemVisual() {
        assertTrue(comboSrc.contains("comboItemVisual("), "popup decides item look via comboItemVisual")
        assertTrue(comboSrc.contains("combo.selectedIndex"), "popup reads the selected index")
    }

    /** P10: the bar must not swallow clicks; kool only consumes a click on a node that has an onClick callback. */
    @Test
    fun barDoesNotHandleClicksAndItemClickSelects() {
        val bar = comboSrc.substringAfter("private fun UiScope.comboSelectedBar").substringBefore("\n}")
        assertTrue(comboSrc.contains("private fun UiScope.comboSelectedBar"), "bar is its own small composable")
        assertFalse(bar.contains("onClick"), "bar has no click handler")
        assertFalse(bar.contains("onPointer"), "bar has no pointer handler")
        val popup = comboSrc.substringAfter("private fun UiScope.comboPopup").substringBefore("private fun UiScope.comboSelectedBar")
        assertTrue(popup.contains("onClick {"), "item click")
        assertTrue(popup.contains("combo.onItemSelected?.invoke(i)"), "click selects the item")
        assertTrue(popup.contains("popup.hide()"), "click closes the popup")
    }

    @Test
    fun noNewHardcodedColors() {
        assertFalse(Regex("""Color\("#""").containsMatchIn(comboSrc), "no new Color(\"#...\") in MyantsComboBox.kt")
    }
}
