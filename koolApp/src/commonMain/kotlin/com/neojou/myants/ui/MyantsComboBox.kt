package com.neojou.myants.ui

import de.fabmax.kool.util.Color

/** Resolved look of a [MyantsComboBox] (pure, unit-tested). ART_DIRECTION: ComboBox (#121, Artist #115 §6). */
data class ComboBoxVisual(
    val textBackground: Color,
    val textBackgroundHover: Color,
    val text: Color,
    val expander: Color,
    val expanderHover: Color,
    val expanderArrow: Color,
    val popupBackground: Color,
    val popupText: Color,
    val popupHover: Color,
    val popupHoverText: Color,
    val popupBorder: Color,
    /** 1dp frame around the field. */
    val frame: Color,
)

fun comboBoxVisual(): ComboBoxVisual {
    val k = Color("#286474")
    return ComboBoxVisual(k, k, k, k, k, k, k, k, k, k, k, k)
}
