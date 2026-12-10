package com.neojou.myants.ui

import de.fabmax.kool.util.Color

/** Resolved look of the scrollbar and the scroll area behind it (pure, unit-tested). #121, Artist #115 §6. */
data class ScrollVisual(
    val bar: Color,
    val barHover: Color,
    val track: Color,
    val trackHover: Color,
    /** Scroll area background. */
    val area: Color,
)

fun scrollVisual(): ScrollVisual {
    val k = Color("#219EBC")
    return ScrollVisual(k, k, k, k, Color("#143D52"))
}
