package com.neojou.myants.ui

import de.fabmax.kool.util.Color

/** STUB (red commit, #115): real colors arrive in the green commit. */
data class CheckboxVisual(
    val background: Color,
    val fill: Color,
    val border: Color,
    val mark: Color,
    val outline: Color,
    val label: Color?,
    val clickable: Boolean,
) {
    val box: Color get() = background
}

fun checkboxVisual(on: Boolean, enabled: Boolean, hovered: Boolean, pressed: Boolean): CheckboxVisual {
    val c = MyantsTheme.colors
    return CheckboxVisual(c.surface, c.surface, c.surface, c.surface, c.surface, null, true)
}
