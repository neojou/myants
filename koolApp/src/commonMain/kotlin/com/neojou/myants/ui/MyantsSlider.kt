package com.neojou.myants.ui

import de.fabmax.kool.modules.ui2.*
import de.fabmax.kool.util.Color

/** Resolved look of a [MyantsSlider] for a given state (pure, unit-tested). ART_DIRECTION: Slider states (#115). */
data class SliderVisual(
    val knob: Color,
    /** Unfilled track. */
    val track: Color,
    /** Filled track (from the minimum to the knob). */
    val trackActive: Color,
)

/**
 * @param hovered pointer over the slider (optional S4: knob turns white).
 * @param dragging a drag is in progress (optional S4: filled track lifts by [MyantsTheme.colors.primaryHover]).
 * @param enabled disabled colors are translucent tokens meant to sit over the panel; no slider is disabled today.
 */
fun sliderVisual(hovered: Boolean, dragging: Boolean, enabled: Boolean): SliderVisual {
    val c = MyantsTheme.colors
    if (!enabled) return SliderVisual(knob = c.onSurfaceDisabled, track = c.outline, trackActive = c.onSurfaceDisabled)
    val active = if (dragging) MyantsTheme.over(c.primaryHover, c.primary) else c.primary
    return SliderVisual(
        knob = if (hovered || dragging) c.onPrimary else c.primaryContainer,
        track = MyantsTheme.over(c.outlineStrong, c.surfaceVariant),
        trackActive = active,
    )
}

/**
 * Slider in [MyantsTheme] colors (#115). Replaces kool's [Slider], whose defaults are orange/cyan.
 * Track height and knob size stay kool's. Hover and drag state are tracked here because kool 0.19 has none.
 *
 * @param layout runs on the slider scope, e.g. `modifier.width(Grow.Std)`.
 */
fun UiScope.MyantsSlider(
    value: Float,
    min: Float,
    max: Float,
    layout: SliderScope.() -> Unit = {},
    onChange: (Float) -> Unit,
) {
    val hovered = remember { mutableStateOf(false) }
    val dragging = remember { mutableStateOf(false) }
    val v = sliderVisual(hovered.use(), dragging.use(), enabled = true)
    Slider(value, min, max) {
        layout()
        modifier
            .colors(knobColor = v.knob, trackColor = v.track, trackColorActive = v.trackActive)
            .onEnter { hovered.set(true) }
            .onExit { hovered.set(false) }
            .onChange {
                dragging.set(true)
                onChange(it)
            }
            .onChangeEnd { dragging.set(false) }
    }
}
