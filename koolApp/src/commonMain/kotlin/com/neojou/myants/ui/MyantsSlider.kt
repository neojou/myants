package com.neojou.myants.ui

import de.fabmax.kool.util.Color

/** STUB (red commit, #115): real colors arrive in the green commit. */
data class SliderVisual(val knob: Color, val track: Color, val trackActive: Color)

fun sliderVisual(hovered: Boolean, dragging: Boolean, enabled: Boolean): SliderVisual {
    val c = MyantsTheme.colors
    return SliderVisual(c.surface, c.surface, c.surface)
}
