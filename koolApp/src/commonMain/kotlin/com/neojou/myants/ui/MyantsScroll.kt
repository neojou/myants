package com.neojou.myants.ui

import de.fabmax.kool.modules.ui2.*
import de.fabmax.kool.util.Color

/** Resolved look of the scrollbar and the scroll area behind it (pure, unit-tested). #121, Artist #115 §6. */
data class ScrollVisual(
    /** Bar at rest: `outlineStrong` over `surfaceVariant`, the same `#78777C` as the Slider's unfilled track. */
    val bar: Color,
    val barHover: Color,
    val track: Color,
    val trackHover: Color,
    /** Scroll area background: fully transparent, so the panel's `surfaceRaised` shows through. */
    val area: Color,
)

fun scrollVisual(): ScrollVisual {
    val c = MyantsTheme.colors
    return ScrollVisual(
        bar = MyantsTheme.over(c.outlineStrong, c.surfaceVariant),
        barHover = c.onSurfaceVar,
        track = c.outline.withAlpha(0f),
        trackHover = c.outline,
        area = c.surfaceRaised.withAlpha(0f),
    )
}

/**
 * Vertical scroll area in [MyantsTheme] colors (#121). Replaces kool's [ScrollArea], whose base is `#143D52`
 * and whose bar is `#219EBC`. The base is transparent so Params sliders sit on the panel (X4: unfilled track
 * 3.20 day / 3.86 night against the real background instead of 2.60 on `#143D52`).
 */
fun UiScope.MyantsScrollArea(height: Dimension, block: ScrollPaneScope.() -> Unit) {
    val v = scrollVisual()
    ScrollArea(
        height = height,
        withHorizontalScrollbar = false,
        containerModifier = { it.backgroundColor(v.area) },
        vScrollbarModifier = {
            it.colors(barColor = v.bar, hoverColor = v.barHover, trackColor = v.track, trackHoverColor = v.trackHover)
        },
        block = block,
    )
}

private fun ScrollbarModifier.colors(barColor: Color, hoverColor: Color, trackColor: Color, trackHoverColor: Color) {
    this.barColor = barColor
    this.hoverColor = hoverColor
    this.trackColor = trackColor
    this.trackHoverColor = trackHoverColor
}
